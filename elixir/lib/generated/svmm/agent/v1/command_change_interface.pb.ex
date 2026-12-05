defmodule Svmm.Agent.V1.ChangeInterfaceCommand.Op do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.ChangeInterfaceCommand.Op",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :OP_UNSPECIFIED, 0
  field :OP_ADD, 1
  field :OP_EDIT, 2
  field :OP_REMOVE, 3
  field :OP_SET_LINK, 4
end

defmodule Svmm.Agent.V1.ChangeInterfaceCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ChangeInterfaceCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :op, 2, type: Svmm.Agent.V1.ChangeInterfaceCommand.Op, enum: true
  field :mac, 3, type: :string
  field :new_mac, 4, type: :string, json_name: "newMac"
  field :type, 5, type: :string
  field :source, 6, type: :string
  field :model, 7, type: :string
  field :link_up, 8, type: :bool, json_name: "linkUp"
end
