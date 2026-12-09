defmodule Svmm.Agent.V1.Goodbye.Reason do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.Goodbye.Reason",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :REASON_UNSPECIFIED, 0
  field :REASON_REBOOT, 1
  field :REASON_POWEROFF, 2
  field :REASON_MAINTENANCE, 3
  field :REASON_AGENT_RESTART, 4
end

defmodule Svmm.Agent.V1.Goodbye do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.Goodbye",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :reason, 1, type: Svmm.Agent.V1.Goodbye.Reason, enum: true
  field :message, 2, type: :string
  field :expected_seconds, 3, type: :uint32, json_name: "expectedSeconds"
end
