defmodule Svmm.Agent.V1.CreateNetworkCommand.Mode do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.CreateNetworkCommand.Mode",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :MODE_UNSPECIFIED, 0
  field :MODE_NAT, 1
  field :MODE_ISOLATED, 2
  field :MODE_BRIDGE, 3
end

defmodule Svmm.Agent.V1.CreateNetworkCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.CreateNetworkCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :mode, 2, type: Svmm.Agent.V1.CreateNetworkCommand.Mode, enum: true
  field :bridge, 3, type: :string
  field :address, 4, type: :string
  field :dhcp, 5, type: :bool
  field :autostart, 6, type: :bool
  field :start, 7, type: :bool
end
