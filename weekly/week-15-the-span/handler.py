import json
from datetime import datetime, timedelta, timezone

EPOCH = datetime(1970, 1, 1, tzinfo=timezone.utc)

# CHECK against the sample output rows: casing/spelling of kind
OTLP_KIND = {1: "INTERNAL", 2: "SERVER", 3: "CLIENT", 4: "PRODUCER", 5: "CONSUMER"}
CENSUS_KIND = {1: "SERVER", 2: "CLIENT"}
HEALTH_PATHS = {"/health", "/healthz", "/healthcheck", "/health/live", "/health/ready",
                "/ready", "/readyz", "/live", "/livez", "/ping", "/_health"}


def first(d, *keys):
    for k in keys:
        if d.get(k) not in (None, ""):
            return d[k]
    return None


def flat(x):
    """Tags as a dict, from a dict or a list of {key, value}."""
    if isinstance(x, dict):
        return x
    out = {}
    for t in x if isinstance(x, list) else []:
        if isinstance(t, dict) and "key" in t:
            v = t.get("value", t.get("vStr", t.get("vBool", t.get("vLong"))))
            if isinstance(v, dict):
                v = next(iter(v.values()), None)
            out[t["key"]] = v
    return out


def to_ns(v):
    """Epoch s/ms/us/ns or ISO string -> integer nanoseconds."""
    if v in (None, "") or isinstance(v, bool):
        return None
    try:
        if isinstance(v, str) and not v.replace(".", "", 1).isdigit():
            s = v.strip().replace("Z", "+00:00")
            frac = 0
            if "." in s:
                head, tail = s.split(".", 1)
                n = len(tail) - len(tail.lstrip("0123456789"))
                frac = int(tail[:n][:9].ljust(9, "0"))
                s = head + tail[n:]
            dt = datetime.fromisoformat(s)
            if dt.tzinfo is None:
                dt = dt.replace(tzinfo=timezone.utc)
            d = dt - EPOCH
            return (d.days * 86400 + d.seconds) * 10**9 + frac
        x = float(v) if isinstance(v, str) and "." in v else v
        x = int(x) if isinstance(x, str) else x
        if x <= 0:
            return None
        mult = 1 if x > 1e17 else 10**3 if x > 1e14 else 10**6 if x > 1e11 else 10**9
        return int(x * mult) if isinstance(x, int) else int(round(x * mult))
    except (ValueError, TypeError, OverflowError):
        return None


def duration_ns(r, lib):
    for keys, mult in ((("duration_ns", "durationNanos", "duration_nanos", "durationNano", "elapsed_ns"), 1),
                       (("duration_us", "durationMicros", "duration_micros", "elapsed_us"), 10**3),
                       (("duration_ms", "durationMs", "duration_millis", "elapsed_ms"), 10**6),
                       (("duration_s", "duration_seconds", "elapsed_s"), 10**9)):
        v = first(r, *keys)
        if v is not None:
            return float(v) * mult
    v = r.get("duration")
    if v is not None and ("zipkin" in lib or "brave" in lib or "jaeger" in lib
                          or "traceId" in r or "traceID" in r):
        return float(v) * 1000  # Zipkin and Jaeger use microseconds
    return None


def parse(r):
    """Return (span_id, row, is_health) or None if this is not a span."""
    ctx = r.get("context") if isinstance(r.get("context"), dict) else {}
    sid = first(r, "span_id", "spanId", "spanID") or ctx.get("span_id") or ctx.get("spanId")
    if not sid and ("traceId" in r or "trace_id" in r):
        sid = r.get("id")  # Zipkin
    if not sid:
        return None  # metrics and other noise

    tags = {}
    for k in ("attributes", "tags", "meta", "labels"):
        tags.update(flat(r.get(k)))

    start = to_ns(first(r, "start_time", "startTime", "start_time_unix_nano",
                        "startTimeUnixNano", "start_timestamp", "start", "started_at"))
    if start is None:
        looks_like_log = any(k in r for k in ("severity", "level", "body", "message", "msg", "severityText"))
        if looks_like_log:
            return None
        start = to_ns(r.get("timestamp"))
    if start is None:
        return None

    lib = str(first(r, "library", "lib", "instrumentation", "sdk") or "").lower()

    service = first(r, "service", "serviceName", "service_name")
    if isinstance(service, dict):
        service = first(service, "name", "serviceName")
    for k in ("localEndpoint", "process", "resource"):
        if not service and isinstance(r.get(k), dict):
            inner = dict(r[k])
            inner.update(flat(r[k].get("attributes")))
            service = first(inner, "serviceName", "service.name")
    service = service or tags.get("service.name")

    kind = first(r, "kind", "spanKind", "span_kind")
    if kind is None:
        kind = tags.get("span.kind")
    if isinstance(kind, str) and kind.isdigit():
        kind = int(kind)
    if isinstance(kind, int):
        kind = (CENSUS_KIND if "opencensus" in lib else OTLP_KIND).get(kind)
    elif kind:
        kind = str(kind).upper().replace("SPAN_KIND_", "").replace("SPANKIND.", "")
        kind = kind if kind in OTLP_KIND.values() else None

    end = to_ns(first(r, "end_time", "endTime", "end_time_unix_nano",
                      "endTimeUnixNano", "end_timestamp", "end", "ended_at", "finish_time"))
    if end is not None:
        dur = end - start
    else:
        dur = duration_ns(r, lib)
    if dur is not None and dur < 0:
        dur = None

    status = r.get("status_code", r.get("statusCode"))
    if status is None and r.get("status") is not None:
        status = r["status"]
        if isinstance(status, dict):
            status = status.get("code", 0)
    error = None
    flag = r.get("error", tags.get("error"))
    otel_status = tags.get("otel.status_code")
    http = tags.get("http.response.status_code", tags.get("http.status_code"))
    grpc = tags.get("rpc.grpc.status_code")
    if flag is not None:
        # Zipkin: any error tag, even empty, means failed
        error = str(flag).lower() not in ("false", "0", "none")
    elif status is not None:
        s = str(status).upper().replace("STATUS_CODE_", "")
        if "opencensus" in lib:
            error = s not in ("0", "OK")
        else:
            error = s in ("2", "ERROR")
    elif otel_status is not None:
        error = str(otel_status).upper() == "ERROR"
    elif dur is not None:
        try:
            error = (http is not None and int(http) >= 500) or (grpc is not None and int(grpc) != 0)
        except ValueError:
            pass

    path = str(first(tags, "url.path", "http.target", "http.route", "http.path",
                     "http.url", "url.full") or "")
    if "://" in path:
        path = "/" + path.split("://", 1)[1].partition("/")[2]
    path = path.split("?")[0].rstrip("/").lower()
    name = str(first(r, "name", "operationName", "operation_name") or "").lower()
    agent = str(first(tags, "user_agent.original", "http.user_agent") or "").lower()
    health = (path in HEALTH_PATHS or "kube-probe" in agent
              or "grpc.health" in name or "healthcheck" in name
              or (name.split() or [""])[-1].rstrip("/") in HEALTH_PATHS
              or "grpc.health" in str(tags.get("rpc.service", "")).lower())

    trace = first(r, "trace_id", "traceId", "traceID") or ctx.get("trace_id") or ctx.get("traceId")
    started = EPOCH + timedelta(microseconds=start // 1000)
    row = {
        "span_id": str(sid).lower(),
        "trace_id": str(trace).lower() if trace else None,
        "service": service,
        "kind": kind,
        "started_at": started.strftime("%Y-%m-%dT%H:%M:%S.%fZ"),
        "duration_ms": None if dur is None else round(dur / 1e6, 6),
        "error": None if dur is None and not error else error,
    }
    return row["span_id"], row, health


class Handler:
    def __init__(self):
        self.spans = {}      # span_id -> (rank, row)
        self.seen = set()    # exact re-sent lines
        self.health = set()

    def process(self, raw: str) -> list[dict]:
        h = hash(raw)
        if h in self.seen:
            return []
        self.seen.add(h)
        try:
            doc = json.loads(raw)
        except (ValueError, TypeError):
            return []
        if isinstance(doc, dict) and isinstance(doc.get("spans"), list):
            doc = doc["spans"]
        for r in doc if isinstance(doc, list) else [doc]:
            if not isinstance(r, dict):
                continue
            try:
                out = parse(r)
            except (ValueError, TypeError, OverflowError, AttributeError):
                continue
            if not out:
                continue
            sid, row, health = out
            if health:
                self.health.add(sid)
                continue
            # SERVER beats other sides; ended beats unended; ties: latest wins
            rank = (row["kind"] == "SERVER", row["duration_ms"] is not None)
            old = self.spans.get(sid)
            if old is None or rank >= old[0]:
                self.spans[sid] = (rank, row)
        return []

    def finalize(self) -> list[dict]:
        return [row for sid, (_, row) in self.spans.items() if sid not in self.health]
