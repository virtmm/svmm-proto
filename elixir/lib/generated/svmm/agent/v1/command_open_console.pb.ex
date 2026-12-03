defmodule Svmm.Agent.V1.OpenConsoleCommand.Kind do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.OpenConsoleCommand.Kind",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :KIND_UNSPECIFIED, 0
  field :KIND_VNC, 1
  field :KIND_SERIAL, 2
end

defmodule Svmm.Agent.V1.OpenConsoleCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.OpenConsoleCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :kind, 2, type: Svmm.Agent.V1.OpenConsoleCommand.Kind, enum: true
  field :session_key, 3, type: :string, json_name: "sessionKey"
end
