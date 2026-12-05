defmodule Svmm.Agent.V1.PoolVolumes.Volume do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.PoolVolumes.Volume",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :path, 2, type: :string
  field :format, 3, type: :string
  field :capacity_bytes, 4, type: :uint64, json_name: "capacityBytes"
  field :allocation_bytes, 5, type: :uint64, json_name: "allocationBytes"
end

defmodule Svmm.Agent.V1.PoolVolumes do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.PoolVolumes",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :pool, 1, type: :string
  field :volumes, 2, repeated: true, type: Svmm.Agent.V1.PoolVolumes.Volume
  field :truncated, 3, type: :bool
end
