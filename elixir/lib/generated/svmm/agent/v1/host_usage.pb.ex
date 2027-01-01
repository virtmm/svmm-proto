defmodule Svmm.Agent.V1.HostUsage do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostUsage",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :observed_at, 1, type: Google.Protobuf.Timestamp, json_name: "observedAt"
  field :cpu_total_ns, 2, type: :uint64, json_name: "cpuTotalNs"
  field :cpu_idle_ns, 3, type: :uint64, json_name: "cpuIdleNs"
  field :memory_total_bytes, 4, type: :uint64, json_name: "memoryTotalBytes"
  field :memory_available_bytes, 5, type: :uint64, json_name: "memoryAvailableBytes"
end
