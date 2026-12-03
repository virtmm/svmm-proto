defmodule Svmm.Agent.V1.AgentService.Service do
  @moduledoc false

  use GRPC.Service, name: "svmm.agent.v1.AgentService", protoc_gen_elixir_version: "0.17.1"

  rpc :Connect, stream(Io.Cloudevents.V1.CloudEvent), stream(Io.Cloudevents.V1.CloudEvent)

  rpc :ConsoleTunnel, stream(Svmm.Agent.V1.ConsoleFrame), stream(Svmm.Agent.V1.ConsoleFrame)
end

defmodule Svmm.Agent.V1.AgentService.Stub do
  @moduledoc false

  use GRPC.Stub, service: Svmm.Agent.V1.AgentService.Service
end
