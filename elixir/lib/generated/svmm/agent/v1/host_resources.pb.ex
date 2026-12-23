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
  field :dhcp_start, 10, type: :string, json_name: "dhcpStart"
  field :dhcp_end, 11, type: :string, json_name: "dhcpEnd"
  field :domain, 12, type: :string
  field :ipv6_address, 13, type: :string, json_name: "ipv6Address"

  field :static_hosts, 14,
    repeated: true,
    type: Svmm.Agent.V1.HostResources.HostEntry,
    json_name: "staticHosts"

  field :leases, 15, repeated: true, type: Svmm.Agent.V1.HostResources.Lease
end

defmodule Svmm.Agent.V1.HostResources.HostEntry do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.HostEntry",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :mac, 1, type: :string
  field :name, 2, type: :string
  field :ip, 3, type: :string
end

defmodule Svmm.Agent.V1.HostResources.Lease do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.Lease",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :mac, 1, type: :string
  field :ip, 2, type: :string
  field :hostname, 3, type: :string
  field :expires_at, 4, type: :int64, json_name: "expiresAt"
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
  field :outside_pool_roots, 13, type: :bool, json_name: "outsidePoolRoots"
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
  field :assignable, 12, proto3_optional: true, type: :bool
  field :assignable_reason, 13, type: :string, json_name: "assignableReason"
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

defmodule Svmm.Agent.V1.HostResources.HostTopology do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.HostTopology",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :sockets, 1, type: :uint32
  field :cores_per_socket, 2, type: :uint32, json_name: "coresPerSocket"
  field :threads_per_core, 3, type: :uint32, json_name: "threadsPerCore"
  field :cpu_mhz, 4, type: :uint32, json_name: "cpuMhz"
  field :memory_bytes, 5, type: :uint64, json_name: "memoryBytes"

  field :numa_cells, 6,
    repeated: true,
    type: Svmm.Agent.V1.HostResources.NumaCell,
    json_name: "numaCells"

  field :hugepages, 7, repeated: true, type: Svmm.Agent.V1.HostResources.HugePages
end

defmodule Svmm.Agent.V1.HostResources.NumaCell do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.NumaCell",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :id, 1, type: :uint32
  field :memory_bytes, 2, type: :uint64, json_name: "memoryBytes"
  field :free_bytes, 3, type: :uint64, json_name: "freeBytes"
  field :cpus, 4, repeated: true, type: :uint32
  field :hugepages, 5, repeated: true, type: Svmm.Agent.V1.HostResources.HugePages
  field :distances, 6, repeated: true, type: :uint32
end

defmodule Svmm.Agent.V1.HostResources.DefaultRoute do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.DefaultRoute",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :present, 1, type: :bool
  field :gateway, 2, type: :string
  field :interface, 3, type: :string
  field :gateway_resolved, 4, type: :bool, json_name: "gatewayResolved"
end

defmodule Svmm.Agent.V1.HostResources.HugePages do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostResources.HugePages",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :size_kib, 1, type: :uint64, json_name: "sizeKib"
  field :total, 2, type: :uint64
  field :free, 3, type: :uint64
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
  field :topology, 5, type: Svmm.Agent.V1.HostResources.HostTopology

  field :default_route, 6,
    type: Svmm.Agent.V1.HostResources.DefaultRoute,
    json_name: "defaultRoute"
end
