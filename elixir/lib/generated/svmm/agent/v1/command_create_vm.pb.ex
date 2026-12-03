defmodule Svmm.Agent.V1.VmSpec.Firmware do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.VmSpec.Firmware",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :FIRMWARE_UNSPECIFIED, 0
  field :FIRMWARE_BIOS, 1
  field :FIRMWARE_UEFI, 2
end

defmodule Svmm.Agent.V1.VmSpec.Disk.Kind do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.VmSpec.Disk.Kind",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :KIND_UNSPECIFIED, 0
  field :KIND_NEW_QCOW2, 1
  field :KIND_NEW_RAW, 2
  field :KIND_EXISTING, 3
  field :KIND_NONE, 4
end

defmodule Svmm.Agent.V1.VmSpec.InstallSource.Kind do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.VmSpec.InstallSource.Kind",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :KIND_UNSPECIFIED, 0
  field :KIND_NONE, 1
  field :KIND_ISO, 2
  field :KIND_PXE, 3
end

defmodule Svmm.Agent.V1.CreateVmCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.CreateVmCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :spec, 1, type: Svmm.Agent.V1.VmSpec
  field :start, 2, type: :bool
end

defmodule Svmm.Agent.V1.VmSpec.Disk do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmSpec.Disk",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :kind, 1, type: Svmm.Agent.V1.VmSpec.Disk.Kind, enum: true
  field :size_bytes, 2, type: :uint64, json_name: "sizeBytes"
  field :pool, 3, type: :string
  field :path, 4, type: :string
end

defmodule Svmm.Agent.V1.VmSpec.InstallSource do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmSpec.InstallSource",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :kind, 1, type: Svmm.Agent.V1.VmSpec.InstallSource.Kind, enum: true
  field :path, 2, type: :string
end

defmodule Svmm.Agent.V1.VmSpec do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmSpec",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :memory_bytes, 2, type: :uint64, json_name: "memoryBytes"
  field :vcpus, 3, type: :uint32
  field :os_variant, 4, type: :string, json_name: "osVariant"
  field :firmware, 5, type: Svmm.Agent.V1.VmSpec.Firmware, enum: true
  field :disk, 6, type: Svmm.Agent.V1.VmSpec.Disk
  field :source, 7, type: Svmm.Agent.V1.VmSpec.InstallSource
  field :network, 8, type: :string
  field :vnc, 9, type: :bool
  field :serial, 10, type: :bool
end
