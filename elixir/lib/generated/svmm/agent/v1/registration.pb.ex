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
