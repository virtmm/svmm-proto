# svmm-proto

The wire contract between the SVMM server (Elixir) and SVMM agents (Go).

Everything on the wire is a [CloudEvent](https://cloudevents.io/) in the
[protobuf format](https://github.com/cloudevents/spec/blob/main/cloudevents/formats/protobuf-format.md),
sent over one bidirectional gRPC stream. Adding a message never changes the gRPC
service. See **[docs/adding-a-message.md](docs/adding-a-message.md)**.

## Messages

| CloudEvent `type` | Direction | Payload (`proto_data`) |
|---|---|---|
| `io.svmm.agent.heartbeat.v1` | agent → server | `svmm.agent.v1.Heartbeat` |

## Layout

```
proto/svmm/agent/v1/            our .proto files (the source of truth)
third_party/cloudevents/        vendored CloudEvents proto (Apache-2.0, unmodified)
gen/go/                         generated Go code (committed)
elixir/                         Elixir package `svmm_proto` (generated code in lib/generated, committed)
events/                         hand-written Go helpers: build and parse events
elixir/lib/svmm_proto/          hand-written Elixir helpers: build and parse events
```

Generated code is committed so consumers do not need `protoc`. Never edit files
under `gen/` or `elixir/lib/generated/`.

## Using it

**Go**

```
go get github.com/propedeutica/svmm-proto@v0.1.0
```

```go
import (
    agentv1 "github.com/propedeutica/svmm-proto/gen/go/svmm/agent/v1"
    "github.com/propedeutica/svmm-proto/events"
)

ev, _ := events.NewHeartbeat("svmm-agent/host-1", "0.1.0", time.Now())
// stream.Send(ev) on an agentv1.AgentServiceClient.Connect stream
```

**Elixir** (`mix.exs`)

```elixir
{:svmm_proto, github: "propedeutica/svmm-proto", sparse: "elixir", tag: "v0.1.0"}
```

```elixir
ev = SvmmProto.Events.new_heartbeat("svmm-agent/host-1", "0.1.0")
{:ok, hb} = SvmmProto.Events.parse_heartbeat(ev)
```

Always pin both sides to a release **tag**, never to `main`.

## Development

Requirements: `protoc` 25+, `protoc-gen-go`, `protoc-gen-go-grpc`, `protoc-gen-elixir`
(`mix escript.install hex protobuf`), Go 1.24+, Elixir 1.15+.

```
make generate      # regenerate Go and Elixir code
make check         # CI: fails if committed generated code is stale
go test ./...      # Go helpers
cd elixir && mix test
```

## Releasing

Tag the repository (`vMAJOR.MINOR.PATCH`). The Go module and the Elixir package are
versioned together by that one tag.

## License

Apache-2.0. `third_party/cloudevents` is © the CloudEvents authors, Apache-2.0.
