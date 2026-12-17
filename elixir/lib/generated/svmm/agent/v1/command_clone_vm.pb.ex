defmodule Svmm.Agent.V1.CloneVmCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.CloneVmCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :source_uuid, 1, type: :string, json_name: "sourceUuid"
  field :name, 2, type: :string
  field :uuid, 3, type: :string
  field :pool, 4, type: :string
end
