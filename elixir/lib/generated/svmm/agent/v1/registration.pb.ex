defmodule Svmm.Agent.V1.Registration.ConnectionType do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.Registration.ConnectionType",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :CONNECTION_TYPE_UNSPECIFIED, 0
  field :CONNECTION_TYPE_SYSTEM, 1
  field :CONNECTION_TYPE_SESSION, 2
end

defmodule Svmm.Agent.V1.Registration.LibvirtStatus do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.Registration.LibvirtStatus",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :LIBVIRT_STATUS_UNSPECIFIED, 0
  field :LIBVIRT_STATUS_OK, 1
  field :LIBVIRT_STATUS_UNAVAILABLE, 2
end

defmodule Svmm.Agent.V1.Registration do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.Registration",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :connection_type, 1,
    type: Svmm.Agent.V1.Registration.ConnectionType,
    json_name: "connectionType",
    enum: true

  field :user, 2, type: :string
  field :agent_version, 3, type: :string, json_name: "agentVersion"
  field :host, 4, type: Svmm.Agent.V1.HostHardware

  field :libvirt_status, 5,
    type: Svmm.Agent.V1.Registration.LibvirtStatus,
    json_name: "libvirtStatus",
    enum: true

  field :libvirt_error, 6, type: :string, json_name: "libvirtError"
  field :capabilities, 7, type: Svmm.Agent.V1.HostCapabilities
  field :proto_version, 8, type: :string, json_name: "protoVersion"
  field :supported_commands, 9, repeated: true, type: :string, json_name: "supportedCommands"
end

defmodule Svmm.Agent.V1.HostHardware do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostHardware",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :uuid, 1, type: :string
  field :hostname, 2, type: :string
  field :os, 3, type: Svmm.Agent.V1.OperatingSystem
  field :cpu_model, 4, type: :string, json_name: "cpuModel"
  field :cpu_count, 5, type: :uint32, json_name: "cpuCount"
  field :memory_bytes, 6, type: :uint64, json_name: "memoryBytes"
  field :nics, 7, repeated: true, type: Svmm.Agent.V1.NetworkInterface
  field :cpu_generation, 8, type: :string, json_name: "cpuGeneration"
  field :cpu_vendor, 9, type: :string, json_name: "cpuVendor"
end

defmodule Svmm.Agent.V1.OperatingSystem do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.OperatingSystem",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :version, 2, type: :string
  field :kernel, 3, type: :string
  field :id, 4, type: :string
  field :version_id, 5, type: :string, json_name: "versionId"
end

defmodule Svmm.Agent.V1.NetworkInterface do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.NetworkInterface",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :mac, 2, type: :string
  field :link_up, 3, type: :bool, json_name: "linkUp"
  field :addresses, 4, repeated: true, type: :string
end

defmodule Svmm.Agent.V1.HostCapabilities do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.HostCapabilities",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :libvirt_version, 1, type: :string, json_name: "libvirtVersion"
  field :hypervisor_type, 2, type: :string, json_name: "hypervisorType"
  field :hypervisor_version, 3, type: :string, json_name: "hypervisorVersion"
  field :hardware_virtualization, 4, type: :bool, json_name: "hardwareVirtualization"
  field :max_vcpus, 5, type: :uint32, json_name: "maxVcpus"
  field :guest_architectures, 6, repeated: true, type: :string, json_name: "guestArchitectures"
  field :available_tools, 7, repeated: true, type: :string, json_name: "availableTools"
  field :domain, 8, type: Svmm.Agent.V1.DomainCapabilities
  field :domain_error, 9, type: :string, json_name: "domainError"
  field :guests, 10, repeated: true, type: Svmm.Agent.V1.DomainCapabilities

  field :guest_machines, 11,
    repeated: true,
    type: Svmm.Agent.V1.GuestMachines,
    json_name: "guestMachines"

  field :tuned_profile, 12, type: :string, json_name: "tunedProfile"
  field :image_formats, 13, repeated: true, type: :string, json_name: "imageFormats"
  field :vhostmd, 14, type: Svmm.Agent.V1.Vhostmd
end

defmodule Svmm.Agent.V1.Vhostmd do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.Vhostmd",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :installed, 1, type: :bool
  field :active, 2, type: :bool
  field :virtio_transport, 3, type: :bool, json_name: "virtioTransport"
  field :channel_path, 4, type: :string, json_name: "channelPath"
  field :libvirt_channel_dir, 5, type: :string, json_name: "libvirtChannelDir"
end

defmodule Svmm.Agent.V1.GuestMachines do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.GuestMachines",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :arch, 1, type: :string
  field :default_machine, 2, type: :string, json_name: "defaultMachine"
  field :machines, 3, repeated: true, type: :string
end

defmodule Svmm.Agent.V1.DomainCapabilities do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.DomainCapabilities",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :arch, 1, type: :string
  field :machine, 2, type: :string
  field :max_vcpus, 3, type: :uint32, json_name: "maxVcpus"
  field :uefi, 4, type: :bool
  field :firmware_values, 5, repeated: true, type: :string, json_name: "firmwareValues"
  field :cpu_models, 6, repeated: true, type: :string, json_name: "cpuModels"
  field :cpu_host_model, 7, type: :string, json_name: "cpuHostModel"
  field :disk_bus_types, 8, repeated: true, type: :string, json_name: "diskBusTypes"
  field :spice, 9, type: :bool
  field :vnc, 10, type: :bool
  field :tpm, 11, type: :bool
  field :interface_backends, 12, repeated: true, type: :string, json_name: "interfaceBackends"
  field :disk_snapshot, 13, type: :bool, json_name: "diskSnapshot"
  field :external_snapshot, 14, type: :bool, json_name: "externalSnapshot"
  field :disk_devices, 15, repeated: true, type: :string, json_name: "diskDevices"
  field :disk_models, 16, repeated: true, type: :string, json_name: "diskModels"
  field :filesystem, 17, proto3_optional: true, type: :bool
  field :filesystem_drivers, 18, repeated: true, type: :string, json_name: "filesystemDrivers"

  field :memory_backing_sources, 19,
    repeated: true,
    type: :string,
    json_name: "memoryBackingSources"
end
