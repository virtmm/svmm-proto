defmodule Svmm.Agent.V1.ChangeFilesystemCommand.Op do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.ChangeFilesystemCommand.Op",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :OP_UNSPECIFIED, 0
  field :OP_ADD, 1
  field :OP_REMOVE, 2
end

defmodule Svmm.Agent.V1.ChangeFilesystemCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ChangeFilesystemCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :op, 2, type: Svmm.Agent.V1.ChangeFilesystemCommand.Op, enum: true
  field :source_dir, 3, type: :string, json_name: "sourceDir"
  field :target, 4, type: :string
  field :readonly, 5, type: :bool
end
