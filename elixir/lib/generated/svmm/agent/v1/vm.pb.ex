defmodule Svmm.Agent.V1.Vm.Change do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.Vm.Change",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :CHANGE_UNSPECIFIED, 0
  field :CHANGE_ADDED, 1
  field :CHANGE_MODIFIED, 2
  field :CHANGE_REMOVED, 3
end

defmodule Svmm.Agent.V1.Vm.State do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.Vm.State",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :STATE_UNSPECIFIED, 0
  field :STATE_RUNNING, 1
  field :STATE_BLOCKED, 2
  field :STATE_PAUSED, 3
  field :STATE_SHUTDOWN, 4
  field :STATE_SHUTOFF, 5
  field :STATE_CRASHED, 6
  field :STATE_PMSUSPENDED, 7
end

defmodule Svmm.Agent.V1.Vm do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.Vm",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :change, 1, type: Svmm.Agent.V1.Vm.Change, enum: true
  field :uuid, 2, type: :string
  field :name, 3, type: :string
  field :state, 4, type: Svmm.Agent.V1.Vm.State, enum: true
  field :vcpus, 5, type: :uint32
  field :memory_bytes, 6, type: :uint64, json_name: "memoryBytes"
  field :xml, 7, type: :string
  field :observed_at, 8, type: Google.Protobuf.Timestamp, json_name: "observedAt"
  field :autostart, 9, proto3_optional: true, type: :bool
  field :persistent, 10, proto3_optional: true, type: :bool
  field :inactive_xml, 11, type: :string, json_name: "inactiveXml"
  field :max_memory_bytes, 12, type: :uint64, json_name: "maxMemoryBytes"
  field :current_memory_bytes, 13, type: :uint64, json_name: "currentMemoryBytes"
  field :online_vcpus, 14, type: :uint32, json_name: "onlineVcpus"
  field :max_vcpus, 15, type: :uint32, json_name: "maxVcpus"
  field :snapshot_count, 16, type: :uint32, json_name: "snapshotCount"
end
