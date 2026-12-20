import json
import re
from datetime import datetime, timezone

WEEK = 7 * 86400


def parse_iso(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00")).timestamp()


def to_epoch(v):
    if v is None:
        return None
    if isinstance(v, (int, float)):
        return float(v) / 1000 if v > 1e11 else float(v)
    try:
        return parse_iso(str(v))
    except ValueError:
        try:
            f = float(v)
            return f / 1000 if f > 1e11 else f
        except ValueError:
            return None


def fmt(ts):
    return datetime.fromtimestamp(ts, tz=timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def parse_query(raw):
    q = raw.split("?", 1)[-1]
    out = {}
    for part in q.split("&"):
        if "=" in part:
            k, v = part.split("=", 1)
            out[k] = v.replace("%3A", ":").replace("%2F", "/").replace("+", " ")
    return out


def norm_name(n):
    if not n:
        return None
    n = str(n).strip()
    n = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", n)  # camelCase -> snake_case
    n = re.sub(r"[^A-Za-z0-9]+", "_", n).strip("_").lower()
    return n or None


def norm_id(v):
    if v is None:
        return None
    v = str(v).strip().lower()
    return v or None


class Handler:
    def __init__(self):
        self.seen = set()
        self.pending = {}  # device_id -> rows still waiting for a user

    def parse(self, raw):
        raw = raw.strip()
        try:
            r = json.loads(raw)
            if isinstance(r, dict):
                return r
        except ValueError:
            pass
        return parse_query(raw)

    def process(self, raw):
        try:
            return self._process(raw)
        except Exception:
            return []

    def _process(self, raw):
        r = self.parse(raw)
        eid = norm_id(r.get("event_id"))
        if not eid or r.get("debug") in (True, "true", "True", "1", 1):
            return []
        if eid in self.seen:
            return []

        received = to_epoch(r.get("received_at"))
        client = to_epoch(r.get("client_ts"))
        sent = to_epoch(r.get("sent_at"))

        # event time = received time minus how long the SDK held the event
        if received is not None and client is not None and sent is not None:
            ts = received - (sent - client)
        else:
            ts = client if client is not None else received

        if ts is not None and received is not None and received - ts > WEEK:
            return []  # SDK drops events after 7 days

        self.seen.add(eid)

        platform = (r.get("platform") or "").strip().lower() or None
        uid = r.get("user_id")
        uid = str(uid).strip() if uid not in (None, "") else None

        row = {
            "event_id": eid,
            "event_name": norm_name(r.get("event")),
            "event_time": fmt(ts) if ts is not None else None,
            "user_id": uid or None,
            "device_id": norm_id(r.get("device_id")),
            "platform": platform,
            "app_version": r.get("app_version"),
        }

        dev = row["device_id"]
        if row["user_id"] is None:
            self.pending.setdefault(dev, []).append(row)
            return []

        out = self.pending.pop(dev, [])
        for p in out:
            p["user_id"] = row["user_id"]
        out.append(row)
        return out

    def finalize(self):
        out = [row for rows in self.pending.values() for row in rows]
        self.pending = {}
        return out
