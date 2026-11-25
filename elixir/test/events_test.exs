defmodule SvmmProto.EventsTest do
  use ExUnit.Case, async: true

  alias Io.Cloudevents.V1.CloudEvent
  alias SvmmProto.Events

  test "heartbeat round-trips through the wire format" do
    now = ~U[2026-01-02 03:04:05.000000Z]
    ev = Events.new_heartbeat("svmm-agent/host-1", "0.1.0", now)

    assert ev.spec_version == "1.0"
    assert ev.type == "io.svmm.agent.heartbeat.v1"
    assert ev.source == "svmm-agent/host-1"
    assert ev.id =~ ~r/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/

    decoded = ev |> CloudEvent.encode() |> CloudEvent.decode()
    assert {:ok, hb} = Events.parse_heartbeat(decoded)
    assert hb.agent_version == "0.1.0"
    assert hb.sent_at.seconds == DateTime.to_unix(now)
  end

  test "parse_heartbeat rejects other types" do
    assert {:error, {:unexpected_type, "x"}} = Events.parse_heartbeat(%CloudEvent{type: "x"})
  end
end
