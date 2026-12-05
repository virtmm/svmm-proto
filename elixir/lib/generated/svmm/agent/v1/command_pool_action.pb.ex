defmodule Svmm.Agent.V1.PoolActionCommand.Action do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.PoolActionCommand.Action",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :ACTION_UNSPECIFIED, 0
  field :ACTION_START, 1
  field :ACTION_STOP, 2
  field :ACTION_DELETE, 3
  field :ACTION_AUTOSTART_ON, 4
  field :ACTION_AUTOSTART_OFF, 5
  field :ACTION_REFRESH, 6
end

defmodule Svmm.Agent.V1.PoolActionCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.PoolActionCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :action, 2, type: Svmm.Agent.V1.PoolActionCommand.Action, enum: true
  field :delete_volumes, 3, type: :bool, json_name: "deleteVolumes"
end
