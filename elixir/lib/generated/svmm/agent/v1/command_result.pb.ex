defmodule Svmm.Agent.V1.CommandResult.Status do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.CommandResult.Status",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :STATUS_UNSPECIFIED, 0
  field :STATUS_OK, 1
  field :STATUS_ERROR, 2
end

defmodule Svmm.Agent.V1.CommandResult.ErrorCode do
  @moduledoc false

  use Protobuf,
    enum: true,
    full_name: "svmm.agent.v1.CommandResult.ErrorCode",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :ERROR_CODE_UNSPECIFIED, 0
  field :ERROR_CODE_NOT_FOUND, 1
  field :ERROR_CODE_INVALID_PARAMS, 2
  field :ERROR_CODE_HYPERVISOR_ERROR, 3
  field :ERROR_CODE_UNSUPPORTED, 4
  field :ERROR_CODE_TIMEOUT, 5
  field :ERROR_CODE_INTERNAL, 6
  field :ERROR_CODE_INVALID_STATE, 7
  field :ERROR_CODE_ALREADY_EXISTS, 8
  field :ERROR_CODE_IN_USE, 9
  field :ERROR_CODE_BUSY, 10
  field :ERROR_CODE_NO_SPACE, 11
  field :ERROR_CODE_PERMISSION_DENIED, 12
  field :ERROR_CODE_CANCELLED, 13
end

defmodule Svmm.Agent.V1.CommandResult.DataEntry do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.CommandResult.DataEntry",
    map: true,
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :key, 1, type: :string
  field :value, 2, type: :string
end

defmodule Svmm.Agent.V1.CommandResult do
  @moduledoc false

  use Protobuf,
    full_name: "svmm.agent.v1.CommandResult",
    protoc_gen_elixir_version: "0.17.1",
    syntax: :proto3

  field :status, 1, type: Svmm.Agent.V1.CommandResult.Status, enum: true

  field :error_code, 2,
    type: Svmm.Agent.V1.CommandResult.ErrorCode,
    json_name: "errorCode",
    enum: true

  field :message, 3, type: :string
  field :data, 4, repeated: true, type: Svmm.Agent.V1.CommandResult.DataEntry, map: true
end
