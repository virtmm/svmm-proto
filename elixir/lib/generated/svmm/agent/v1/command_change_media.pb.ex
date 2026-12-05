defmodule Svmm.Agent.V1.ChangeMediaCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ChangeMediaCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :target, 2, type: :string
  field :path, 3, type: :string
end
