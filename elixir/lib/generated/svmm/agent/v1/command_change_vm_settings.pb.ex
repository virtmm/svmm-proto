defmodule Svmm.Agent.V1.ChangeVmSettingsCommand.BootOrder do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ChangeVmSettingsCommand.BootOrder",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :devices, 1, repeated: true, type: :string
end

defmodule Svmm.Agent.V1.ChangeVmSettingsCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ChangeVmSettingsCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :name, 2, proto3_optional: true, type: :string
  field :memory_bytes, 3, proto3_optional: true, type: :uint64, json_name: "memoryBytes"
  field :vcpus, 4, proto3_optional: true, type: :uint32
  field :firmware, 5, proto3_optional: true, type: Svmm.Agent.V1.VmSpec.Firmware, enum: true
  field :secure_boot, 6, proto3_optional: true, type: :bool, json_name: "secureBoot"

  field :boot_order, 7,
    type: Svmm.Agent.V1.ChangeVmSettingsCommand.BootOrder,
    json_name: "bootOrder"

  field :tuning, 8, type: Svmm.Agent.V1.VmSpec.Tuning
end
