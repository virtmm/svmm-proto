defmodule Svmm.Agent.V1.ConsoleFrame do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ConsoleFrame",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :session_key, 1, type: :string, json_name: "sessionKey"
  field :data, 2, type: :bytes
end
