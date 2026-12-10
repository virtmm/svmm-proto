defmodule Svmm.Agent.V1.RevertSnapshotCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.RevertSnapshotCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :name, 2, type: :string
  field :start, 3, type: :bool
  field :force, 4, type: :bool
end
