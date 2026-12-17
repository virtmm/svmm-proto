defmodule Svmm.Agent.V1.DeleteVmCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.DeleteVmCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :remove_storage, 2, type: :bool, json_name: "removeStorage"
  field :remove_paths, 3, repeated: true, type: :string, json_name: "removePaths"
  field :remove_snapshot_files, 4, type: :bool, json_name: "removeSnapshotFiles"
end
