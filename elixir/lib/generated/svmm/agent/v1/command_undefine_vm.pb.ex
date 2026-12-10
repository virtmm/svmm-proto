defmodule Svmm.Agent.V1.UndefineVmCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.UndefineVmCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :require_shutoff, 2, type: :bool, json_name: "requireShutoff"
  field :remove_nvram, 3, type: :bool, json_name: "removeNvram"
  field :remove_snapshot_metadata, 4, type: :bool, json_name: "removeSnapshotMetadata"
  field :remove_managed_save, 5, type: :bool, json_name: "removeManagedSave"
end
