defmodule Svmm.Agent.V1.ResumeVmCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ResumeVmCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
end
