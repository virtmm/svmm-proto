defmodule Svmm.Agent.V1.VmSyncComplete do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmSyncComplete",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuids, 1, repeated: true, type: :string, json_name: "vmUuids"
end
