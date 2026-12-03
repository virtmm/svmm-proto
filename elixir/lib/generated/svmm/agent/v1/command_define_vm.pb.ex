defmodule Svmm.Agent.V1.DefineVmCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.DefineVmCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :xml, 1, type: :string
  field :start, 2, type: :bool
end
