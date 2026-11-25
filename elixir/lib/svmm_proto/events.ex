defmodule SvmmProto.Events do
  @moduledoc """
  Builds and parses the CloudEvents carried on the SVMM agent stream.

  Hand-written; the protobuf modules live in `lib/generated`.
  """

  alias Io.Cloudevents.V1.CloudEvent
  alias Svmm.Agent.V1.Heartbeat

  @spec_version "1.0"
  @type_heartbeat "io.svmm.agent.heartbeat.v1"

  @doc "CloudEvents spec version used on the wire."
  @spec spec_version() :: String.t()
  def spec_version, do: @spec_version

  @doc "Event type of a heartbeat."
  @spec type_heartbeat() :: String.t()
  def type_heartbeat, do: @type_heartbeat

  @doc "Builds a heartbeat CloudEvent. `source` is `svmm-agent/<agent-id>` for agents."
  @spec new_heartbeat(String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_heartbeat(source, agent_version, %DateTime{} = now \\ DateTime.utc_now()) do
    payload = %Heartbeat{sent_at: to_timestamp(now), agent_version: agent_version}

    %CloudEvent{
      id: uuid4(),
      source: source,
      spec_version: @spec_version,
      type: @type_heartbeat,
      attributes: %{
        "time" => %CloudEvent.CloudEventAttributeValue{attr: {:ce_timestamp, to_timestamp(now)}},
        "datacontenttype" => %CloudEvent.CloudEventAttributeValue{
          attr: {:ce_string, "application/protobuf"}
        }
      },
      data: {:proto_data, Protobuf.Any.pack(payload)}
    }
  end

  @doc "Extracts the heartbeat payload, checking the event type."
  @spec parse_heartbeat(CloudEvent.t()) :: {:ok, Heartbeat.t()} | {:error, term()}
  def parse_heartbeat(%CloudEvent{type: @type_heartbeat, data: {:proto_data, any}}) do
    {:ok, Heartbeat.decode(any.value)}
  rescue
    e -> {:error, e}
  end

  def parse_heartbeat(%CloudEvent{type: @type_heartbeat}), do: {:error, :no_proto_data}
  def parse_heartbeat(%CloudEvent{type: type}), do: {:error, {:unexpected_type, type}}

  defp uuid4 do
    <<a::48, _::4, b::12, _::2, c::62>> = :crypto.strong_rand_bytes(16)
    <<u0::32, u1::16, u2::16, u3::16, u4::48>> = <<a::48, 4::4, b::12, 2::2, c::62>>

    [u0 |> hex(8), u1 |> hex(4), u2 |> hex(4), u3 |> hex(4), u4 |> hex(12)]
    |> Enum.join("-")
  end

  defp hex(n, width),
    do: n |> Integer.to_string(16) |> String.downcase() |> String.pad_leading(width, "0")

  defp to_timestamp(%DateTime{} = dt) do
    us = DateTime.to_unix(dt, :microsecond)
    %Google.Protobuf.Timestamp{seconds: div(us, 1_000_000), nanos: rem(us, 1_000_000) * 1000}
  end
end
