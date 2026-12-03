defmodule Svmm.Agent.V1.VmUsage.Sample do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmUsage.Sample",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :observed_at, 2, type: Google.Protobuf.Timestamp, json_name: "observedAt"
  field :vcpus, 3, type: :uint32
  field :cpu_time_ns, 4, type: :uint64, json_name: "cpuTimeNs"
  field :memory_total_bytes, 5, type: :uint64, json_name: "memoryTotalBytes"
  field :memory_used_bytes, 6, type: :uint64, json_name: "memoryUsedBytes"
  field :memory_used_known, 7, type: :bool, json_name: "memoryUsedKnown"
end

defmodule Svmm.Agent.V1.VmUsage do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmUsage",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :samples, 1, repeated: true, type: Svmm.Agent.V1.VmUsage.Sample
end
