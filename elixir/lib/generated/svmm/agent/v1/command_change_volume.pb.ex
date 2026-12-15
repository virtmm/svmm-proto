defmodule Svmm.Agent.V1.ChangeVolumeCommand.Op do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.ChangeVolumeCommand.Op",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :OP_UNSPECIFIED, 0
  field :OP_CREATE, 1
  field :OP_RESIZE, 2
  field :OP_CLONE, 3
  field :OP_DOWNLOAD, 4
end

defmodule Svmm.Agent.V1.ChangeVolumeCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ChangeVolumeCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :op, 1, type: Svmm.Agent.V1.ChangeVolumeCommand.Op, enum: true
  field :pool, 2, type: :string
  field :name, 3, type: :string
  field :format, 4, type: :string
  field :capacity_bytes, 5, type: :uint64, json_name: "capacityBytes"
  field :backing, 6, type: :string
  field :new_name, 7, type: :string, json_name: "newName"
  field :new_pool, 8, type: :string, json_name: "newPool"
  field :url, 9, type: :string
  field :sha256, 10, type: :string
  field :max_bytes, 11, type: :uint64, json_name: "maxBytes"
end
