# Adding a new message

> The one exception is the console: `AgentService/ConsoleTunnel` carries raw bytes (`ConsoleFrame`) so
> bulk traffic cannot delay commands. Everything else is a CloudEvent as described here.

Every message is a **CloudEvent** whose payload is a protobuf message. The gRPC
service never changes. A new message is: one `.proto` message, one event type name,
and a builder and parser in each language.

## 1. Understand the envelope

CloudEvents attributes as we use them (see the
[spec](https://github.com/cloudevents/spec/blob/main/cloudevents/spec.md)):

| Attribute | Required | What we put in it |
|---|---|---|
| `id` | yes | UUIDv4, unique per `source`. A retry of the same event keeps its `id`. |
| `source` | yes | Who produced the event. Agent: `svmm-agent/<agent-id>`. Server: `svmm-server`. |
| `specversion` | yes | Always `1.0`. |
| `type` | yes | Reverse-DNS name with a version suffix: `io.svmm.<area>.<name>.v<N>`. |
| `time` | recommended | When the event happened (`ce_timestamp`). |
| `datacontenttype` | recommended | `application/protobuf`. |
| `subject` | optional | The thing the event is about, for example a VM UUID. |
| `correlationid` | extension | On a response: the `id` of the command it answers. |

The payload goes in `proto_data` as a `google.protobuf.Any`. Do not use
`binary_data` or `text_data`.

**Rules**
- Identity of the sender is the `source`, not a field in the payload.
- The `type` names the payload message: one `type` ↔ one protobuf message.
- Extension attribute names are lowercase `a-z0-9`, at most 20 characters.

## 2. Naming

| Thing | Example |
|---|---|
| Event type | `io.svmm.agent.heartbeat.v1`, `io.svmm.vm.start.v1`, `io.svmm.vm.start.response.v1` |
| Protobuf message | `Heartbeat`, `StartVm`, `StartVmResponse` |
| File | `proto/svmm/agent/v1/heartbeat.proto` (one message per file when possible) |
| Direction | Stated in the message's comment and in the table in `README.md`. |

## 3. Steps

1. **Define the payload** in `proto/svmm/agent/v1/<name>.proto`, same package
   (`svmm.agent.v1`) and `go_package` as `heartbeat.proto`. Comment every field.
2. **Register the type.**
   - Go: add `TypeXxx = "io.svmm...v1"` in `events/events.go`, plus `NewXxx` and
     `ParseXxx` modelled on `NewHeartbeat` / `ParseHeartbeat`.
   - Elixir: the same in `elixir/lib/svmm_proto/events.ex`.
3. **Generate:** `make generate`. Commit the generated files with your change.
4. **Test both sides:** a round trip (build → marshal → unmarshal → parse) in
   `events/events_test.go` and `elixir/test/events_test.exs`, plus a "wrong type is
   rejected" case.
5. **Document:** add a row to the table in `README.md`.
6. **Open a PR.** CI runs `make check` and both test suites.

## 4. Compatibility rules

Within `...v1` you may only make **additive** changes:

- add new fields with **new field numbers**;
- never reuse or renumber a field; when removing one write `reserved 3; reserved "old_name";`;
- never change a field's type.

Anything else is breaking: create `...v2` as a new `type` and a new message. Servers and
agents keep handling `v1` until every agent is upgraded. Receivers must **ignore**
unknown event types (log and drop) so a newer peer never breaks an older one.

## 5. Example: a `VmStarted` event

```proto
// proto/svmm/agent/v1/vm_started.proto
syntax = "proto3";
package svmm.agent.v1;
option go_package = "github.com/virtmm/svmm-proto/gen/go/svmm/agent/v1;agentv1";

// Data of event type "io.svmm.vm.started.v1" (agent -> server).
// The VM UUID is the CloudEvent `subject`.
message VmStarted {
  string name = 1;
}
```

```go
const TypeVmStarted = "io.svmm.vm.started.v1"
```
