defmodule Svmm.Agent.V1.ChangeDiskCommand.Op do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.ChangeDiskCommand.Op",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :OP_UNSPECIFIED, 0
  field :OP_ADD, 1
  field :OP_EDIT, 2
  field :OP_REMOVE, 3
end

defmodule Svmm.Agent.V1.ChangeDiskCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.ChangeDiskCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :vm_uuid, 1, type: :string, json_name: "vmUuid"
  field :op, 2, type: Svmm.Agent.V1.ChangeDiskCommand.Op, enum: true
  field :target, 3, type: :string
  field :pool, 4, type: :string
  field :volume, 5, type: :string
  field :path, 6, type: :string
  field :size_bytes, 7, type: :uint64, json_name: "sizeBytes"
  field :format, 8, type: :string
  field :bus, 9, type: :string
  field :cache, 10, type: :string
  field :discard, 11, type: :string
  field :io, 12, type: :string
  field :readonly, 13, proto3_optional: true, type: :bool
  field :shareable, 14, proto3_optional: true, type: :bool
  field :delete_image, 15, type: :bool, json_name: "deleteImage"
end
