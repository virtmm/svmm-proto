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
  field :source, 12, type: :string
end

defmodule Svmm.Agent.V1.HostResources.NodeDevice do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.NodeDevice",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :type, 2, type: :string
  field :address, 3, type: :string
  field :vendor_id, 4, type: :string, json_name: "vendorId"
  field :product_id, 5, type: :string, json_name: "productId"
  field :vendor, 6, type: :string
  field :product, 7, type: :string
  field :class, 8, type: :string
  field :iommu_group, 9, type: :int32, json_name: "iommuGroup"
  field :driver, 10, type: :string
  field :numa_node, 11, type: :int32, json_name: "numaNode"
end

defmodule Svmm.Agent.V1.HostResources.HostInterface do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.HostInterface",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :kind, 2, type: :string
  field :mac, 3, type: :string
  field :mtu, 4, type: :uint32
  field :link_up, 5, type: :bool, json_name: "linkUp"
  field :speed_mbps, 6, type: :uint32, json_name: "speedMbps"
  field :addresses, 7, repeated: true, type: :string
  field :master, 8, type: :string
  field :driver, 9, type: :string
end

defmodule Svmm.Agent.V1.HostResources do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :networks, 1, repeated: true, type: Svmm.Agent.V1.HostResources.Network
  field :pools, 2, repeated: true, type: Svmm.Agent.V1.HostResources.StoragePool
  field :devices, 3, repeated: true, type: Svmm.Agent.V1.HostResources.NodeDevice
  field :interfaces, 4, repeated: true, type: Svmm.Agent.V1.HostResources.HostInterface
end
