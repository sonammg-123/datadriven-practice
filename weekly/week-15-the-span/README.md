# Week 15: The Span

*An online store runs on dozens of small services, and each one times its own work. After an outage, the reliability team needs all of it as 1 table.*

[The Gauntlet on DataDriven](https://datadriven.io/community/week-15)

You're a data engineer at an online store that runs on dozens of small services. Each service times every piece of work it does for a request and reports it as a span, 1 JSON line in a shared log. After last Tuesday's outage, the reliability team needs 1 clean row per span to measure how slow each service was and how often it failed. Write the code that turns the log into that table.

## Result

| | |
|---|---|
| Score | 0.6342 |
| Rank | #8 of 16, top 50% |
| Points | +40 |
| Records recovered | 686,742 of 864,431 |
| Work per record | 1.9x median |
| Statements | 167 |
| Scored | 2026-12-27 |

178,637 rows matched no record. Together they cost 357,274 points.

## Columns

| Column | Correct | Wrong | Missed |
|---|---:|---:|---:|
| `trace_id` | 62% | 147,498 | 177,689 |
| `error` | 68% | 16,484 | 258,529 |
| `duration_ms` | 69% | 0 | 266,610 |
| `service` | 74% | 50,460 | 177,689 |
| `kind` | 78% | 0 | 191,578 |
| `span_id` | 79% | 0 | 177,689 |
| `started_at` | 79% | 0 | 177,689 |

## What the stream held

Every condition in the data, ordered by what it cost. "Handled" means its records came through about as well as the rest of the run.

| Condition | Of stream | Recovered | Handled |
|---|---:|---:|:---:|
| A length and no end | 34.0% | 41% | no |
| The kind as a word | 21.9% | 48% | no |
| Times as text | 9.3% | 12% | no |
| Key order changes | 30.0% | 73% | yes |
| The kind kept as a tag | 9.7% | 29% | no |
| A code as text | 11.6% | 33% | no |
| Ids in base 10 | 6.5% | 0% | no |
| A trace id in 2 halves | 6.5% | 0% | no |
| A whole W3C id as the span id | 5.5% | 0% | no |
| The kind counted from 0 | 5.5% | 0% | no |
| Times in millionths | 21.2% | 73% | yes |
| Ids in base 64 | 4.0% | 0% | no |
| The older name for a code | 7.5% | 57% | no |
| A 64 bit trace id | 10.9% | 62% | no |
| A dependency in the name | 2.8% | 0% | no |
| Collector bookkeeping fields | 10.0% | 73% | yes |
| A namespace in the name | 5.8% | 55% | no |
| Ok and Error as words | 3.2% | 36% | no |
| Ids with 0x in front | 1.9% | 0% | no |
| Both ends of a call, 1 id | 8.4% | 69% | no |
| A trace id in 3 parts | 10.3% | 84% | yes |
| Seconds with a fraction | 10.3% | 84% | yes |
| Local work with no kind | 2.1% | 46% | no |
| The code 2 levels down | 5.3% | 84% | yes |
| The same span sent twice | 3.0% | 73% | yes |
| A name never filled in | 1.8% | 58% | no |
| A flag set by the agent | 1.4% | 50% | no |
| An error kept as a tag | 2.6% | 73% | yes |
| Sent while still open | 5.5% | 83% | yes |
| A 404 flagged as an error | 1.0% | 71% | yes |
| Ids with zeros cut off | 0.4% | 36% | no |
| A mark the code overrules | 0.6% | 70% | yes |
| Nanoseconds as a number | 13.3% | 99% | yes |
| A call with no reply | 0.1% | 60% | no |
| A pod's name as the name | 0.2% | 86% | yes |
| The end ahead of the start | 0.1% | 76% | yes |

### Why these happen

**A length and no end.** Several libraries time a span with a stopwatch: they keep a start and a duration and never an end. The duration is in the unit that library uses for the start, microseconds from 1, nanoseconds from another, so the number alone does not say how long the span took.

**The kind as a word.** The documented schema carries the kind as the protocol's number. A generic protobuf printer writes the enum's name, SPAN_KIND_SERVER, the Python exporter writes SpanKind.SERVER, and the older libraries always wrote the bare word.

**Times as text.** Exporters built for people print times as ISO 8601 text. The Python console exporter writes 6 fraction digits, the Go one as many as the value needs, and protobuf's JSON form writes a duration as seconds with an s after it.

**Key order changes.** JSON objects are unordered, and every adapter builds them from a map. Key order carries no meaning and should never be relied on.

**The kind kept as a tag.** The Jaeger clients and the vendor's agent have no kind of their own. Following an older convention they tag the span instead: span.kind is client, server, producer or consumer, among its other attributes.

**A code as text.** In the older model every tag is a string, so a response code arrives as "404". 1 library also leaves it out whenever the response was a 2xx.

**Ids in base 10.** The monitoring vendor's agent holds ids as unsigned 64 bit integers and prints them in base 10. The same 8 bytes that every other library prints as 16 hex characters come out as a number of up to 20 digits, sometimes as a JSON number and sometimes as text.

**A trace id in 2 halves.** The vendor's format was built around 64 bit trace ids. When 128 bit ids arrived, the low half stayed in the trace id field as a base 10 number and the high half went into a tag, _dd.p.tid, as 16 hex characters. The trace id every other service logged is the tag followed by the number.

**A whole W3C id as the span id.** In .NET a span is an Activity, and Activity.Id is not the span id: it is the whole W3C id, a version, the trace id, the span id and the flags with dashes between them. A team that dumped its Activity objects to JSON logged 55 characters where 16 belong. The span id is the third part.

**The kind counted from 0.** The protocol numbers the kinds from 1 and keeps 0 for unspecified. .NET's own ActivityKind counts from 0: Internal 0, Server 1, Client 2. A JSON serializer writes an enum as its number unless told otherwise, so the same team's dump is 1 off the documented scale: its served requests read as internal work, and its calls as served requests.

**Times in millionths.** The older libraries count time in microseconds since 1970, where the documented schema counts nanoseconds. The 2 differ by 3 digits, and a reader that assumes 1 unit puts these spans in 1970.

**Ids in base 64.** An id is bytes in the protobuf model. The protocol's own JSON form writes those bytes as hex, but a generic protobuf JSON printer writes every bytes field as base64, so a team that used the generic printer logs BRWBvzy1XBM= where its neighbours log 051581bf3cb55c13.

**The older name for a code.** The attribute that holds the response code was renamed when the conventions were declared stable: http.status_code became http.response.status_code. Services move over 1 release at a time, so both names are live.

**A 64 bit trace id.** The older libraries start a trace with a 64 bit id, 16 hex characters. A newer service that joins the trace pads it on the left with zeros to make 32, which is the form the table keeps.

**A dependency in the name.** The vendor's agent names a call after what was called: ratings-postgres, ratings-redis, ratings-http-client. The work was done by ratings, which the agent keeps in _dd.base_service.

**Collector bookkeeping fields.** The collector adds its own receive time, batch number and sampling mark. They describe how the span travelled, not the span, and do not belong in the table.

**A namespace in the name.** A service traced only by its mesh sidecar is named by the mesh, and the mesh's default is the workload's label and its namespace with a dot between: tax.shop. The sidecar also tags the span with istio.canonical_service, which is the name the team uses.

**Ok and Error as words.** The status is a number in the protocol and a word everywhere else: STATUS_CODE_ERROR from a protobuf printer, ERROR from the Python exporter, Error from the Go one. A printer that drops default values writes nothing at all for a status that was never set.

**Ids with 0x in front.** The Python SDK's console exporter prints ids the way a debugger would, with 0x in front. It was meant for a terminal, and a team that pipes it into the log ships the prefix with it.

**Both ends of a call, 1 id.** Each side of the call is a line of its own under the same span id, and the 2 can reach the log in either order.

**A trace id in 3 parts.** The cloud agent writes a trace id as a version, 8 hex characters that are the request's start in epoch seconds, and 24 more: 1-6940b3a0-5c0e4f1a9b7d3e2f8a6c4b1d. Without the version and the dashes it is the same 32 characters the other services log.

**Seconds with a fraction.** The cloud agent writes times as floating point seconds. Its Java release prints a number of that size in scientific notation, 1.765807200123E9, which is the same number and still valid JSON.

**Local work with no kind.** In the older libraries a span that crosses no network has no kind at all. In the current model the same span is INTERNAL, which is also what a span is when nothing says otherwise.

**The code 2 levels down.** The cloud agent keeps what it knows about a request in a block of its own: http, then response, then status. The adapter copied the block into the attributes as it was.

**The same span sent twice.** An exporter that gets no acknowledgement in time sends its batch again, and the collector keeps both. The protocol accepts this on purpose: a span twice is better than a span lost.

**A name never filled in.** An SDK that is never told its service's name falls back to unknown_service, with the name of the runtime after a colon. It is a placeholder, and every unnamed Java service in the company shares it.

**A flag set by the agent.** The 2 agents mark failure outside the attributes. The monitoring vendor's writes error: 1 on the span. The cloud provider's has 3 flags: fault for a 5xx, error for a 4xx and throttle for a 429, set the same way on either side of a call.

**An error kept as a tag.** The older libraries have no status. They tag a failed span with error, and the value is whatever was at hand: the response code, a failure's message, the word true, or an empty string beside otel.status_code. The tag's presence is the mark. The exception is code that sets error to false, which says the span did not fail.

**Sent while still open.** The early record and the finished one are 2 lines under 1 span id, seconds or minutes apart, and a retried batch can deliver the early one last.

**A 404 flagged as an error.** A 4xx is the caller's mistake: the service that returned it did its job. 2 of the libraries here flag it on the serving side anyway, 1 by tagging error with the response code and 1 by setting its error flag. Counted as failures, a burst of bad requests looks like an outage of the service that turned them away.

**Ids with zeros cut off.** The old Jaeger clients printed an id as a plain hex number, so an id that starts with a zero comes out 15 characters long. About 1 id in 16 does. Later releases pad, and every receiver is expected to pad what it is given.

**A mark the code overrules.** A library marks a span from what it saw. A framework that turns an exception into a 500 by itself leaves the span unmarked, a client whose stream dies after a 200 marks it failed, and 2 libraries never mark a 4xx on the calling side. The response code is the same on every library, which is why the table goes by it.

**Nanoseconds as a number.** The protocol writes a 64 bit integer as a string, because a JSON number that large loses digits in many readers. An adapter that builds the record from native integers writes a number anyway.

**A call with no reply.** When a call times out or the connection drops, the sidecar has no response code to record and writes 0. It is not a status. The sidecar's own error tag says the call failed.

**A pod's name as the name.** A deployment template that fills the service name from the pod's hostname makes every replica its own service, with a new name at each rollout. The collector stamps the deployment's name on the same span, in k8s.deployment.name.

**The end ahead of the start.** A span's start and end are 2 readings of a wall clock, and a clock that is corrected between them can put the end first. The start is still when the span began; how long it took is not in the record.

Concepts exercised: pyArgs, pyArithmetic, pyBooleanOps, pyBreakContinue, pyClassBasic, pyCsvJson, pyDataTypes, pyDictCreate, pyDictIterate, pyDictMerge, pyDictMethods, pyDictNested, pyDunderMethods, pyExceptionTypes, pyForBasic, pyFuncDef, pyGuardClauses, pyIfElse, pyIterators, pyJsonHandling, pyListComprehension, pyListCreate, pyMathOps, pyModules, pySetOperations, pySets, pySlicing, pyStringBasic, pyStringMethods, pyStringSplitJoin, pyTernary, pyTryExcept, pyTuples, pyTypeConversion, pyTypeHints, pyUnpacking, pyVariables

## Submission

The handler that was graded is in [`handler.py`](./handler.py).
