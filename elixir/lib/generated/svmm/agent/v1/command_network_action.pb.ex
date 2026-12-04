defmodule Svmm.Agent.V1.NetworkActionCommand.Action do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.NetworkActionCommand.Action",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :ACTION_UNSPECIFIED, 0
  field :ACTION_START, 1
  field :ACTION_STOP, 2
  field :ACTION_DELETE, 3
  field :ACTION_AUTOSTART_ON, 4
  field :ACTION_AUTOSTART_OFF, 5
end

defmodule Svmm.Agent.V1.NetworkActionCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.NetworkActionCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :action, 2, type: Svmm.Agent.V1.NetworkActionCommand.Action, enum: true
end
