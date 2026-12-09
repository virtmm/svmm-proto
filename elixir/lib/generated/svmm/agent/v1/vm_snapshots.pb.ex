defmodule Svmm.Agent.V1.VmSnapshots.Snapshot do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmSnapshots.Snapshot",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :parent, 2, type: :string
  field :description, 3, type: :string
  field :state, 4, type: :string
  field :created_at, 5, type: Google.Protobuf.Timestamp, json_name: "createdAt"
  field :current, 6, type: :bool
  field :kind, 7, type: :string
  field :memory, 8, type: :bool
end

defmodule Svmm.Agent.V1.VmSnapshots do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmSnapshots",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :snapshots, 2, repeated: true, type: Svmm.Agent.V1.VmSnapshots.Snapshot
end
