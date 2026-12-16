defmodule Svmm.Agent.V1.CreatePoolCommand.Type do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.CreatePoolCommand.Type",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :TYPE_UNSPECIFIED, 0
  field :TYPE_DIR, 1
  field :TYPE_NETFS, 2
end

defmodule Svmm.Agent.V1.CreatePoolCommand do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.CreatePoolCommand",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :name, 1, type: :string
  field :type, 2, type: Svmm.Agent.V1.CreatePoolCommand.Type, enum: true
  field :target_path, 3, type: :string, json_name: "targetPath"
  field :source_host, 4, type: :string, json_name: "sourceHost"
  field :source_dir, 5, type: :string, json_name: "sourceDir"
  field :autostart, 6, type: :bool
  field :start, 7, type: :bool
  field :nfs_version, 8, type: :uint32, json_name: "nfsVersion"
  field :owner, 9, type: :string
  field :group, 10, type: :string
  field :mode, 11, type: :string
end
