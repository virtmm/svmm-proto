// Package events builds and parses the CloudEvents carried on the SVMM agent
// stream. It is hand-written; the protobuf types live in gen/go.
package events

import (
	"fmt"
	"time"

	"github.com/google/uuid"
	"google.golang.org/protobuf/types/known/anypb"
	"google.golang.org/protobuf/types/known/timestamppb"

	cloudeventsv1 "github.com/propedeutica/svmm-proto/gen/go/io/cloudevents/v1"
	agentv1 "github.com/propedeutica/svmm-proto/gen/go/svmm/agent/v1"
)

// SpecVersion is the CloudEvents specification version used on the wire.
const SpecVersion = "1.0"

// Event types. One constant per message; see docs/adding-a-message.md.
const (
	TypeHeartbeat = "io.svmm.agent.heartbeat.v1"
)

// NewHeartbeat builds a heartbeat event.
func NewHeartbeat(source, agentVersion string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	data, err := anypb.New(&agentv1.Heartbeat{
		SentAt:       timestamppb.New(now),
		AgentVersion: agentVersion,
	})
	if err != nil {
		return nil, err
	}
	return &cloudeventsv1.CloudEvent{
		Id:          uuid.NewString(),
		Source:      source,
		SpecVersion: SpecVersion,
		Type:        TypeHeartbeat,
		Attributes: map[string]*cloudeventsv1.CloudEvent_CloudEventAttributeValue{
			"time": {Attr: &cloudeventsv1.CloudEvent_CloudEventAttributeValue_CeTimestamp{
				CeTimestamp: timestamppb.New(now),
			}},
			"datacontenttype": {Attr: &cloudeventsv1.CloudEvent_CloudEventAttributeValue_CeString{
				CeString: "application/protobuf",
			}},
		},
		Data: &cloudeventsv1.CloudEvent_ProtoData{ProtoData: data},
	}, nil
}

// ParseHeartbeat extracts the heartbeat payload, checking the event type.
func ParseHeartbeat(ev *cloudeventsv1.CloudEvent) (*agentv1.Heartbeat, error) {
	if ev.GetType() != TypeHeartbeat {
		return nil, fmt.Errorf("unexpected event type %q, want %q", ev.GetType(), TypeHeartbeat)
	}
	data := ev.GetProtoData()
	if data == nil {
		return nil, fmt.Errorf("event %s has no proto_data", ev.GetId())
	}
	hb := &agentv1.Heartbeat{}
	if err := data.UnmarshalTo(hb); err != nil {
		return nil, fmt.Errorf("decoding heartbeat: %w", err)
	}
	return hb, nil
}
