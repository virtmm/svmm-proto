defmodule Svmm.Agent.V1.DeleteSnapshotCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.DeleteSnapshotCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :name, 2, type: :string
  field :with_children, 3, type: :bool, json_name: "withChildren"
  field :children_only, 4, type: :bool, json_name: "childrenOnly"
  field :metadata_only, 5, type: :bool, json_name: "metadataOnly"
end
