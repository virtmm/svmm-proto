defmodule Svmm.Agent.V1.PingCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.PingCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :echo, 1, type: :string
end
