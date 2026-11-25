package events_test

import (
	"testing"
	"time"

	"google.golang.org/protobuf/proto"

	cloudeventsv1 "github.com/propedeutica/svmm-proto/gen/go/io/cloudevents/v1"
	"github.com/propedeutica/svmm-proto/events"
)

func TestHeartbeatRoundTrip(t *testing.T) {
	now := time.Date(2026, 1, 2, 3, 4, 5, 0, time.UTC)
	ev, err := events.NewHeartbeat("svmm-agent/host-1", "0.1.0", now)
	if err != nil {
		t.Fatal(err)
	}
	if ev.GetSpecVersion() != "1.0" || ev.GetType() != events.TypeHeartbeat || ev.GetSource() != "svmm-agent/host-1" || ev.GetId() == "" {
		t.Fatalf("bad envelope: %v", ev)
	}

	// Through the wire.
	raw, err := proto.Marshal(ev)
	if err != nil {
		t.Fatal(err)
	}
	got := &cloudeventsv1.CloudEvent{}
	if err := proto.Unmarshal(raw, got); err != nil {
		t.Fatal(err)
	}

	hb, err := events.ParseHeartbeat(got)
	if err != nil {
		t.Fatal(err)
	}
	if hb.GetAgentVersion() != "0.1.0" || !hb.GetSentAt().AsTime().Equal(now) {
		t.Fatalf("bad payload: %v", hb)
	}
}

func TestParseHeartbeatRejectsOtherTypes(t *testing.T) {
	if _, err := events.ParseHeartbeat(&cloudeventsv1.CloudEvent{Type: "io.svmm.agent.other.v1"}); err == nil {
		t.Fatal("expected error for wrong type")
	}
}
