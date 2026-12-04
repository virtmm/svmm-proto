defmodule Svmm.Agent.V1.HostResources.Network do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.Network",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :uuid, 2, type: :string
  field :active, 3, type: :bool
  field :persistent, 4, type: :bool
  field :autostart, 5, type: :bool
  field :bridge, 6, type: :string
  field :forward_mode, 7, type: :string, json_name: "forwardMode"
  field :address, 8, type: :string
  field :dhcp, 9, type: :bool
end

defmodule Svmm.Agent.V1.HostResources.StoragePool do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.StoragePool",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :uuid, 2, type: :string
  field :active, 3, type: :bool
  field :persistent, 4, type: :bool
  field :autostart, 5, type: :bool
  field :type, 6, type: :string
  field :path, 7, type: :string
  field :capacity_bytes, 8, type: :uint64, json_name: "capacityBytes"
  field :allocation_bytes, 9, type: :uint64, json_name: "allocationBytes"
  field :available_bytes, 10, type: :uint64, json_name: "availableBytes"
  field :volume_count, 11, type: :uint32, json_name: "volumeCount"
end

defmodule Svmm.Agent.V1.HostResources do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :networks, 1, repeated: true, type: Svmm.Agent.V1.HostResources.Network
  field :pools, 2, repeated: true, type: Svmm.Agent.V1.HostResources.StoragePool
end
