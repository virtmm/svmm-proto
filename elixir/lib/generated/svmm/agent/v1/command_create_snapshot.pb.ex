defmodule Svmm.Agent.V1.CreateSnapshotCommand.Kind do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.CreateSnapshotCommand.Kind",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :KIND_UNSPECIFIED, 0
  field :KIND_INTERNAL, 1
  field :KIND_EXTERNAL, 2
end

defmodule Svmm.Agent.V1.CreateSnapshotCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.CreateSnapshotCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :name, 2, type: :string
  field :description, 3, type: :string
  field :kind, 4, type: Svmm.Agent.V1.CreateSnapshotCommand.Kind, enum: true
  field :memory, 5, type: :bool
  field :quiesce, 6, type: :bool
end
