defmodule Svmm.Agent.V1.Heartbeat do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.Heartbeat",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :sent_at, 1, type: Google.Protobuf.Timestamp, json_name: "sentAt"
  field :agent_version, 2, type: :string, json_name: "agentVersion"
end
