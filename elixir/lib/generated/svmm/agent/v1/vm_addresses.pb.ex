defmodule Svmm.Agent.V1.VmAddresses.Address do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmAddresses.Address",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :ip, 1, type: :string
  field :prefix, 2, type: :uint32
  field :family, 3, type: :string
  field :source, 4, type: :string
end

defmodule Svmm.Agent.V1.VmAddresses.Interface do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmAddresses.Interface",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :mac, 2, type: :string
  field :addresses, 3, repeated: true, type: Svmm.Agent.V1.VmAddresses.Address
end

defmodule Svmm.Agent.V1.VmAddresses.Vm do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmAddresses.Vm",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :interfaces, 2, repeated: true, type: Svmm.Agent.V1.VmAddresses.Interface
end

defmodule Svmm.Agent.V1.VmAddresses do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.VmAddresses",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vms, 1, repeated: true, type: Svmm.Agent.V1.VmAddresses.Vm
end
