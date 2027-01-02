defmodule Svmm.Agent.V1.ConnectionState.State do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.ConnectionState.State",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :STATE_UNSPECIFIED, 0
  field :STATE_PENDING, 1
  field :STATE_APPROVED, 2
  field :STATE_REJECTED, 3
end

defmodule Svmm.Agent.V1.ConnectionState do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ConnectionState",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :state, 1, type: Svmm.Agent.V1.ConnectionState.State, enum: true
  field :message, 2, type: :string
  field :server_version, 3, type: :string, json_name: "serverVersion"
  field :server_proto_version, 4, type: :string, json_name: "serverProtoVersion"
  field :agent_key_fingerprint, 5, type: :string, json_name: "agentKeyFingerprint"
end
