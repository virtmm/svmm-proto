defmodule Svmm.Agent.V1.CommandProgress do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.CommandProgress",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :step, 1, type: :string
  field :message, 2, type: :string
  field :percent, 3, proto3_optional: true, type: :uint32
  field :bytes_done, 4, type: :uint64, json_name: "bytesDone"
  field :bytes_total, 5, type: :uint64, json_name: "bytesTotal"
  field :step_index, 6, type: :uint32, json_name: "stepIndex"
  field :step_count, 7, type: :uint32, json_name: "stepCount"
end
