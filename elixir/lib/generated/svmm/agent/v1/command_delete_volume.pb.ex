defmodule Svmm.Agent.V1.DeleteVolumeCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.DeleteVolumeCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :pool, 1, type: :string
  field :name, 2, type: :string
end
