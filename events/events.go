// Package events builds and parses the CloudEvents carried on the SVMM agent
// stream. It is hand-written; the protobuf types live in gen/go.
package events

import (
	"fmt"
	"time"

	"github.com/google/uuid"
	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/types/known/anypb"
	"google.golang.org/protobuf/types/known/timestamppb"

	cloudeventsv1 "github.com/virtmm/svmm-proto/gen/go/io/cloudevents/v1"
	agentv1 "github.com/virtmm/svmm-proto/gen/go/svmm/agent/v1"
)

// SpecVersion is the CloudEvents specification version used on the wire.
const SpecVersion = "1.0"

// Event types. One constant per message; see docs/adding-a-message.md.
const (
	TypeHeartbeat      = "io.svmm.agent.heartbeat.v1"
	TypeRegistration   = "io.svmm.agent.registration.v1"
	TypeVM             = "io.svmm.agent.vm.v1"
	TypeVMSyncComplete = "io.svmm.agent.vm_sync_complete.v1"
	TypeVMUsage        = "io.svmm.agent.vm_usage.v1"
	TypeHostUsage      = "io.svmm.agent.host_usage.v1"
	TypeHostResources  = "io.svmm.agent.host_resources.v1"
	TypeVMAddresses    = "io.svmm.agent.vm_addresses.v1"
	TypeGoodbye        = "io.svmm.agent.goodbye.v1"
	TypeVMSnapshots    = "io.svmm.agent.vm_snapshots.v1"
	TypePoolVolumes    = "io.svmm.agent.pool_volumes.v1"

	// Messages from the server that are not commands.
	TypeConnectionState = "io.svmm.server.connection_state.v1"

	// Commands (server -> agent) and their result (agent -> server).
	TypePing             = "io.svmm.command.ping.v1"
	TypeStartVM          = "io.svmm.command.start_vm.v1"
	TypeStopVM           = "io.svmm.command.stop_vm.v1"
	TypeFullRefresh      = "io.svmm.command.full_refresh.v1"
	TypeRebootVM         = "io.svmm.command.reboot_vm.v1"
	TypePauseVM          = "io.svmm.command.pause_vm.v1"
	TypeResumeVM         = "io.svmm.command.resume_vm.v1"
	TypeOpenConsole      = "io.svmm.command.open_console.v1"
	TypeDefineVM         = "io.svmm.command.define_vm.v1"
	TypeCreateVM         = "io.svmm.command.create_vm.v1"
	TypeCreateNetwork    = "io.svmm.command.create_network.v1"
	TypeNetworkAction    = "io.svmm.command.network_action.v1"
	TypeDeleteVM         = "io.svmm.command.delete_vm.v1"
	TypeCloneVM          = "io.svmm.command.clone_vm.v1"
	TypeListVolumes      = "io.svmm.command.list_volumes.v1"
	TypeDeleteVolume     = "io.svmm.command.delete_volume.v1"
	TypeChangeMedia      = "io.svmm.command.change_media.v1"
	TypeCreatePool       = "io.svmm.command.create_pool.v1"
	TypePoolAction       = "io.svmm.command.pool_action.v1"
	TypeChangeInterface  = "io.svmm.command.change_interface.v1"
	TypeChangeDisk       = "io.svmm.command.change_disk.v1"
	TypeChangeFilesystem = "io.svmm.command.change_filesystem.v1"
	TypeChangeVolume     = "io.svmm.command.change_volume.v1"
	TypeSetAutostart     = "io.svmm.command.set_autostart.v1"
	TypeChangeVMSettings = "io.svmm.command.change_vm_settings.v1"
	TypeUndefineVM       = "io.svmm.command.undefine_vm.v1"
	TypeCreateSnapshot   = "io.svmm.command.create_snapshot.v1"
	TypeRevertSnapshot   = "io.svmm.command.revert_snapshot.v1"
	TypeDeleteSnapshot   = "io.svmm.command.delete_snapshot.v1"
	TypeCommandResult    = "io.svmm.command.result.v1"
	TypeCommandProgress  = "io.svmm.command.progress.v1"

	// ServerSource is the CloudEvents source of everything the server sends.
	ServerSource = "svmm-server"

	// attrCorrelationID is the CloudEvents extension that links a result to the
	// id of the command it answers.
	attrCorrelationID = "correlationid"
)

// newEvent wraps payload in a CloudEvent of the given type.
func newEvent(source, typ string, payload proto.Message, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	data, err := anypb.New(payload)
	if err != nil {
		return nil, err
	}
	return &cloudeventsv1.CloudEvent{
		Id:          uuid.NewString(),
		Source:      source,
		SpecVersion: SpecVersion,
		Type:        typ,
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

// parse checks the event type and decodes its payload into out.
func parse(ev *cloudeventsv1.CloudEvent, typ string, out proto.Message) error {
	if ev.GetType() != typ {
		return fmt.Errorf("unexpected event type %q, want %q", ev.GetType(), typ)
	}
	data := ev.GetProtoData()
	if data == nil {
		return fmt.Errorf("event %s has no proto_data", ev.GetId())
	}
	if err := data.UnmarshalTo(out); err != nil {
		return fmt.Errorf("decoding %s: %w", typ, err)
	}
	return nil
}

// NewHeartbeat builds a heartbeat event.
func NewHeartbeat(source, agentVersion string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeHeartbeat, &agentv1.Heartbeat{
		SentAt:       timestamppb.New(now),
		AgentVersion: agentVersion,
	}, now)
}

// ParseHeartbeat extracts the heartbeat payload, checking the event type.
func ParseHeartbeat(ev *cloudeventsv1.CloudEvent) (*agentv1.Heartbeat, error) {
	out := &agentv1.Heartbeat{}
	if err := parse(ev, TypeHeartbeat, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewRegistration builds a registration event.
func NewRegistration(source string, reg *agentv1.Registration, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeRegistration, reg, now)
}

// ParseRegistration extracts the registration payload, checking the event type.
func ParseRegistration(ev *cloudeventsv1.CloudEvent) (*agentv1.Registration, error) {
	out := &agentv1.Registration{}
	if err := parse(ev, TypeRegistration, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewVM builds a VM event. The VM UUID is also set as the CloudEvent subject.
func NewVM(source string, vm *agentv1.Vm, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	ev, err := newEvent(source, TypeVM, vm, now)
	if err != nil {
		return nil, err
	}
	ev.Attributes["subject"] = &cloudeventsv1.CloudEvent_CloudEventAttributeValue{
		Attr: &cloudeventsv1.CloudEvent_CloudEventAttributeValue_CeString{CeString: vm.GetUuid()},
	}
	return ev, nil
}

// ParseVM extracts the VM payload, checking the event type.
func ParseVM(ev *cloudeventsv1.CloudEvent) (*agentv1.Vm, error) {
	out := &agentv1.Vm{}
	if err := parse(ev, TypeVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewVMSyncComplete builds the event that ends a full refresh.
func NewVMSyncComplete(source string, vmUUIDs []string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeVMSyncComplete, &agentv1.VmSyncComplete{VmUuids: vmUUIDs}, now)
}

// ParseVMSyncComplete extracts the sync-complete payload, checking the event type.
func ParseVMSyncComplete(ev *cloudeventsv1.CloudEvent) (*agentv1.VmSyncComplete, error) {
	out := &agentv1.VmSyncComplete{}
	if err := parse(ev, TypeVMSyncComplete, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewVMUsage builds the periodic usage report.
func NewVMUsage(source string, samples []*agentv1.VmUsage_Sample, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeVMUsage, &agentv1.VmUsage{Samples: samples}, now)
}

// ParseVMUsage extracts the usage payload, checking the event type.
func ParseVMUsage(ev *cloudeventsv1.CloudEvent) (*agentv1.VmUsage, error) {
	out := &agentv1.VmUsage{}
	if err := parse(ev, TypeVMUsage, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewHostUsage builds the periodic report of what the whole host uses.
func NewHostUsage(source string, usage *agentv1.HostUsage, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeHostUsage, usage, now)
}

// ParseHostUsage extracts the host usage payload, checking the event type.
func ParseHostUsage(ev *cloudeventsv1.CloudEvent) (*agentv1.HostUsage, error) {
	out := &agentv1.HostUsage{}
	if err := parse(ev, TypeHostUsage, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewHostResources builds the report of networks and storage pools.
func NewHostResources(source string, res *agentv1.HostResources, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeHostResources, res, now)
}

// ParseHostResources extracts the host resources payload, checking the event type.
func ParseHostResources(ev *cloudeventsv1.CloudEvent) (*agentv1.HostResources, error) {
	out := &agentv1.HostResources{}
	if err := parse(ev, TypeHostResources, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewVMAddresses builds the report of the IP addresses of the running VMs.
func NewVMAddresses(source string, res *agentv1.VmAddresses, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeVMAddresses, res, now)
}

// ParseVMAddresses extracts the VM addresses payload, checking the event type.
func ParseVMAddresses(ev *cloudeventsv1.CloudEvent) (*agentv1.VmAddresses, error) {
	out := &agentv1.VmAddresses{}
	if err := parse(ev, TypeVMAddresses, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewGoodbye builds the announcement that the agent is closing the stream on purpose.
func NewGoodbye(source string, g *agentv1.Goodbye, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeGoodbye, g, now)
}

// ParseGoodbye extracts the goodbye payload, checking the event type.
func ParseGoodbye(ev *cloudeventsv1.CloudEvent) (*agentv1.Goodbye, error) {
	out := &agentv1.Goodbye{}
	if err := parse(ev, TypeGoodbye, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewConnectionState builds the message with which the server tells an agent where it stands
// (pending, approved, rejected). The source is the server's ("svmm-server").
func NewConnectionState(source string, s *agentv1.ConnectionState, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypeConnectionState, s, now)
}

// ParseConnectionState extracts the connection state payload, checking the event type.
func ParseConnectionState(ev *cloudeventsv1.CloudEvent) (*agentv1.ConnectionState, error) {
	out := &agentv1.ConnectionState{}
	if err := parse(ev, TypeConnectionState, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewVMSnapshots builds the list of the snapshots of one VM. The VM UUID is the subject.
func NewVMSnapshots(source string, s *agentv1.VmSnapshots, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	ev, err := newEvent(source, TypeVMSnapshots, s, now)
	if err != nil {
		return nil, err
	}
	ev.Attributes["subject"] = &cloudeventsv1.CloudEvent_CloudEventAttributeValue{Attr: &cloudeventsv1.CloudEvent_CloudEventAttributeValue_CeString{CeString: s.GetVmUuid()}}
	return ev, nil
}

// ParseVMSnapshots extracts the snapshot list payload, checking the event type.
func ParseVMSnapshots(ev *cloudeventsv1.CloudEvent) (*agentv1.VmSnapshots, error) {
	out := &agentv1.VmSnapshots{}
	if err := parse(ev, TypeVMSnapshots, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewPing builds a ping command. The command id is the returned event's Id.
func NewPing(echo string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypePing, &agentv1.PingCommand{Echo: echo}, now)
}

// ParsePing extracts the ping payload, checking the event type.
func ParsePing(ev *cloudeventsv1.CloudEvent) (*agentv1.PingCommand, error) {
	out := &agentv1.PingCommand{}
	if err := parse(ev, TypePing, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewStartVM builds a start_vm command. The command id is the returned event's Id.
func NewStartVM(vmUUID string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeStartVM, &agentv1.StartVmCommand{VmUuid: vmUUID}, now)
}

// ParseStartVM extracts the start_vm payload, checking the event type.
func ParseStartVM(ev *cloudeventsv1.CloudEvent) (*agentv1.StartVmCommand, error) {
	out := &agentv1.StartVmCommand{}
	if err := parse(ev, TypeStartVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewStopVM builds a stop_vm command. The command id is the returned event's Id.
func NewStopVM(vmUUID string, force bool, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeStopVM, &agentv1.StopVmCommand{VmUuid: vmUUID, Force: force}, now)
}

// ParseStopVM extracts the stop_vm payload, checking the event type.
func ParseStopVM(ev *cloudeventsv1.CloudEvent) (*agentv1.StopVmCommand, error) {
	out := &agentv1.StopVmCommand{}
	if err := parse(ev, TypeStopVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewRebootVM builds a reboot_vm command. The command id is the returned event's Id.
func NewRebootVM(vmUUID string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeRebootVM, &agentv1.RebootVmCommand{VmUuid: vmUUID}, now)
}

// ParseRebootVM extracts the reboot_vm payload, checking the event type.
func ParseRebootVM(ev *cloudeventsv1.CloudEvent) (*agentv1.RebootVmCommand, error) {
	out := &agentv1.RebootVmCommand{}
	if err := parse(ev, TypeRebootVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewPauseVM builds a pause_vm command. The command id is the returned event's Id.
func NewPauseVM(vmUUID string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypePauseVM, &agentv1.PauseVmCommand{VmUuid: vmUUID}, now)
}

// ParsePauseVM extracts the pause_vm payload, checking the event type.
func ParsePauseVM(ev *cloudeventsv1.CloudEvent) (*agentv1.PauseVmCommand, error) {
	out := &agentv1.PauseVmCommand{}
	if err := parse(ev, TypePauseVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewResumeVM builds a resume_vm command. The command id is the returned event's Id.
func NewResumeVM(vmUUID string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeResumeVM, &agentv1.ResumeVmCommand{VmUuid: vmUUID}, now)
}

// ParseResumeVM extracts the resume_vm payload, checking the event type.
func ParseResumeVM(ev *cloudeventsv1.CloudEvent) (*agentv1.ResumeVmCommand, error) {
	out := &agentv1.ResumeVmCommand{}
	if err := parse(ev, TypeResumeVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewOpenConsole builds an open_console command. The command id is the returned event's Id.
func NewOpenConsole(vmUUID string, kind agentv1.OpenConsoleCommand_Kind, sessionKey string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeOpenConsole,
		&agentv1.OpenConsoleCommand{VmUuid: vmUUID, Kind: kind, SessionKey: sessionKey}, now)
}

// ParseOpenConsole extracts the open_console payload, checking the event type.
func ParseOpenConsole(ev *cloudeventsv1.CloudEvent) (*agentv1.OpenConsoleCommand, error) {
	out := &agentv1.OpenConsoleCommand{}
	if err := parse(ev, TypeOpenConsole, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewFullRefresh builds a full_refresh command. The command id is the returned event's Id.
func NewFullRefresh(now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeFullRefresh, &agentv1.FullRefreshCommand{}, now)
}

// ParseFullRefresh checks the event type and decodes the (empty) payload.
func ParseFullRefresh(ev *cloudeventsv1.CloudEvent) (*agentv1.FullRefreshCommand, error) {
	out := &agentv1.FullRefreshCommand{}
	if err := parse(ev, TypeFullRefresh, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewCommandResult builds the answer to the command whose id is commandID. The
// id travels in the `correlationid` extension attribute.
func NewCommandResult(source, commandID string, result *agentv1.CommandResult, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	ev, err := newEvent(source, TypeCommandResult, result, now)
	if err != nil {
		return nil, err
	}
	ev.Attributes[attrCorrelationID] = &cloudeventsv1.CloudEvent_CloudEventAttributeValue{
		Attr: &cloudeventsv1.CloudEvent_CloudEventAttributeValue_CeString{CeString: commandID},
	}
	return ev, nil
}

// ParseCommandResult extracts the result payload, checking the event type.
func ParseCommandResult(ev *cloudeventsv1.CloudEvent) (*agentv1.CommandResult, error) {
	out := &agentv1.CommandResult{}
	if err := parse(ev, TypeCommandResult, out); err != nil {
		return nil, err
	}
	return out, nil
}

// CorrelationID returns the id of the command a result answers, or "" if unset.
func CorrelationID(ev *cloudeventsv1.CloudEvent) string {
	return ev.GetAttributes()[attrCorrelationID].GetCeString()
}

// NewDefineVM builds a define_vm command. The command id is the returned event's Id.
func NewDefineVM(xml string, start bool, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeDefineVM, &agentv1.DefineVmCommand{Xml: xml, Start: start}, now)
}

// ParseDefineVM extracts the define_vm payload, checking the event type.
func ParseDefineVM(ev *cloudeventsv1.CloudEvent) (*agentv1.DefineVmCommand, error) {
	out := &agentv1.DefineVmCommand{}
	if err := parse(ev, TypeDefineVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewCreateVM builds a create_vm command. The command id is the returned event's Id.
func NewCreateVM(spec *agentv1.VmSpec, start bool, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeCreateVM, &agentv1.CreateVmCommand{Spec: spec, Start: start}, now)
}

// ParseCreateVM extracts the create_vm payload, checking the event type.
func ParseCreateVM(ev *cloudeventsv1.CloudEvent) (*agentv1.CreateVmCommand, error) {
	out := &agentv1.CreateVmCommand{}
	if err := parse(ev, TypeCreateVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewCreateNetwork builds a create_network command. The command id is the returned event's Id.
func NewCreateNetwork(cmd *agentv1.CreateNetworkCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeCreateNetwork, cmd, now)
}

// ParseCreateNetwork extracts the create_network payload, checking the event type.
func ParseCreateNetwork(ev *cloudeventsv1.CloudEvent) (*agentv1.CreateNetworkCommand, error) {
	out := &agentv1.CreateNetworkCommand{}
	if err := parse(ev, TypeCreateNetwork, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewNetworkAction builds a network_action command. The command id is the returned event's Id.
func NewNetworkAction(name string, action agentv1.NetworkActionCommand_Action, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeNetworkAction, &agentv1.NetworkActionCommand{Name: name, Action: action}, now)
}

// ParseNetworkAction extracts the network_action payload, checking the event type.
func ParseNetworkAction(ev *cloudeventsv1.CloudEvent) (*agentv1.NetworkActionCommand, error) {
	out := &agentv1.NetworkActionCommand{}
	if err := parse(ev, TypeNetworkAction, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewDeleteVM builds a delete_vm command. The command id is the returned event's Id.
func NewDeleteVM(vmUUID string, removeStorage bool, removePaths []string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeDeleteVM, &agentv1.DeleteVmCommand{VmUuid: vmUUID, RemoveStorage: removeStorage, RemovePaths: removePaths}, now)
}

// NewDeleteVMWith builds a delete_vm command from a full payload (it can ask for the snapshot
// files to be deleted too). The command id is the returned event's Id.
func NewDeleteVMWith(cmd *agentv1.DeleteVmCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeDeleteVM, cmd, now)
}

// ParseDeleteVM extracts the delete_vm payload, checking the event type.
func ParseDeleteVM(ev *cloudeventsv1.CloudEvent) (*agentv1.DeleteVmCommand, error) {
	out := &agentv1.DeleteVmCommand{}
	if err := parse(ev, TypeDeleteVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewCloneVM builds a clone_vm command. The command id is the returned event's Id.
func NewCloneVM(cmd *agentv1.CloneVmCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeCloneVM, cmd, now)
}

// ParseCloneVM extracts the clone_vm payload, checking the event type.
func ParseCloneVM(ev *cloudeventsv1.CloudEvent) (*agentv1.CloneVmCommand, error) {
	out := &agentv1.CloneVmCommand{}
	if err := parse(ev, TypeCloneVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewListVolumes builds a list_volumes command. The command id is the returned event's Id.
func NewListVolumes(pool string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeListVolumes, &agentv1.ListVolumesCommand{Pool: pool}, now)
}

// ParseListVolumes extracts the list_volumes payload, checking the event type.
func ParseListVolumes(ev *cloudeventsv1.CloudEvent) (*agentv1.ListVolumesCommand, error) {
	out := &agentv1.ListVolumesCommand{}
	if err := parse(ev, TypeListVolumes, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewDeleteVolume builds a delete_volume command. The command id is the returned event's Id.
func NewDeleteVolume(pool, name string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeDeleteVolume, &agentv1.DeleteVolumeCommand{Pool: pool, Name: name}, now)
}

// ParseDeleteVolume extracts the delete_volume payload, checking the event type.
func ParseDeleteVolume(ev *cloudeventsv1.CloudEvent) (*agentv1.DeleteVolumeCommand, error) {
	out := &agentv1.DeleteVolumeCommand{}
	if err := parse(ev, TypeDeleteVolume, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewChangeMedia builds a change_media command; an empty path ejects. The command id is the
// returned event's Id.
func NewChangeMedia(vmUUID, target, path string, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeChangeMedia, &agentv1.ChangeMediaCommand{VmUuid: vmUUID, Target: target, Path: path}, now)
}

// ParseChangeMedia extracts the change_media payload, checking the event type.
func ParseChangeMedia(ev *cloudeventsv1.CloudEvent) (*agentv1.ChangeMediaCommand, error) {
	out := &agentv1.ChangeMediaCommand{}
	if err := parse(ev, TypeChangeMedia, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewPoolVolumes builds the report of the volumes of one storage pool.
func NewPoolVolumes(source string, res *agentv1.PoolVolumes, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(source, TypePoolVolumes, res, now)
}

// ParsePoolVolumes extracts the pool volumes payload, checking the event type.
func ParsePoolVolumes(ev *cloudeventsv1.CloudEvent) (*agentv1.PoolVolumes, error) {
	out := &agentv1.PoolVolumes{}
	if err := parse(ev, TypePoolVolumes, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewCreatePool builds a create_pool command. The command id is the returned event's Id.
func NewCreatePool(cmd *agentv1.CreatePoolCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeCreatePool, cmd, now)
}

// ParseCreatePool extracts the create_pool payload, checking the event type.
func ParseCreatePool(ev *cloudeventsv1.CloudEvent) (*agentv1.CreatePoolCommand, error) {
	out := &agentv1.CreatePoolCommand{}
	if err := parse(ev, TypeCreatePool, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewPoolAction builds a pool_action command. The command id is the returned event's Id.
func NewPoolAction(name string, action agentv1.PoolActionCommand_Action, deleteVolumes bool, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypePoolAction, &agentv1.PoolActionCommand{Name: name, Action: action, DeleteVolumes: deleteVolumes}, now)
}

// ParsePoolAction extracts the pool_action payload, checking the event type.
func ParsePoolAction(ev *cloudeventsv1.CloudEvent) (*agentv1.PoolActionCommand, error) {
	out := &agentv1.PoolActionCommand{}
	if err := parse(ev, TypePoolAction, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewChangeInterface builds a change_interface command. The command id is the returned event's Id.
func NewChangeInterface(cmd *agentv1.ChangeInterfaceCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeChangeInterface, cmd, now)
}

// ParseChangeInterface extracts the change_interface payload, checking the event type.
func ParseChangeInterface(ev *cloudeventsv1.CloudEvent) (*agentv1.ChangeInterfaceCommand, error) {
	out := &agentv1.ChangeInterfaceCommand{}
	if err := parse(ev, TypeChangeInterface, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewChangeDisk builds a change_disk command. The command id is the returned event's Id.
func NewChangeDisk(cmd *agentv1.ChangeDiskCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeChangeDisk, cmd, now)
}

// ParseChangeDisk extracts the change_disk payload, checking the event type.
func ParseChangeDisk(ev *cloudeventsv1.CloudEvent) (*agentv1.ChangeDiskCommand, error) {
	out := &agentv1.ChangeDiskCommand{}
	if err := parse(ev, TypeChangeDisk, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewChangeFilesystem builds a change_filesystem command (a virtiofs share).
func NewChangeFilesystem(cmd *agentv1.ChangeFilesystemCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeChangeFilesystem, cmd, now)
}

// ParseChangeFilesystem extracts the change_filesystem payload, checking the event type.
func ParseChangeFilesystem(ev *cloudeventsv1.CloudEvent) (*agentv1.ChangeFilesystemCommand, error) {
	out := &agentv1.ChangeFilesystemCommand{}
	if err := parse(ev, TypeChangeFilesystem, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewChangeVolume builds a change_volume command (create, resize or clone a volume).
func NewChangeVolume(cmd *agentv1.ChangeVolumeCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeChangeVolume, cmd, now)
}

// ParseChangeVolume extracts the change_volume payload, checking the event type.
func ParseChangeVolume(ev *cloudeventsv1.CloudEvent) (*agentv1.ChangeVolumeCommand, error) {
	out := &agentv1.ChangeVolumeCommand{}
	if err := parse(ev, TypeChangeVolume, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewCommandProgress builds a progress report for the command whose id is commandID. It is
// optional information: the command still ends with one CommandResult.
func NewCommandProgress(source, commandID string, progress *agentv1.CommandProgress, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	ev, err := newEvent(source, TypeCommandProgress, progress, now)
	if err != nil {
		return nil, err
	}
	ev.Attributes[attrCorrelationID] = &cloudeventsv1.CloudEvent_CloudEventAttributeValue{
		Attr: &cloudeventsv1.CloudEvent_CloudEventAttributeValue_CeString{CeString: commandID},
	}
	return ev, nil
}

// ParseCommandProgress extracts the progress payload, checking the event type.
func ParseCommandProgress(ev *cloudeventsv1.CloudEvent) (*agentv1.CommandProgress, error) {
	out := &agentv1.CommandProgress{}
	if err := parse(ev, TypeCommandProgress, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewSetAutostart builds a set_autostart command. The command id is the returned event's Id.
func NewSetAutostart(cmd *agentv1.SetAutostartCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeSetAutostart, cmd, now)
}

// ParseSetAutostart extracts the set_autostart payload, checking the event type.
func ParseSetAutostart(ev *cloudeventsv1.CloudEvent) (*agentv1.SetAutostartCommand, error) {
	out := &agentv1.SetAutostartCommand{}
	if err := parse(ev, TypeSetAutostart, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewUndefineVM builds a undefine_vm command. The command id is the returned event's Id.
func NewUndefineVM(cmd *agentv1.UndefineVmCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeUndefineVM, cmd, now)
}

// ParseUndefineVM extracts the undefine_vm payload, checking the event type.
func ParseUndefineVM(ev *cloudeventsv1.CloudEvent) (*agentv1.UndefineVmCommand, error) {
	out := &agentv1.UndefineVmCommand{}
	if err := parse(ev, TypeUndefineVM, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewCreateSnapshot builds a create_snapshot command. The command id is the returned event's Id.
func NewCreateSnapshot(cmd *agentv1.CreateSnapshotCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeCreateSnapshot, cmd, now)
}

// ParseCreateSnapshot extracts the create_snapshot payload, checking the event type.
func ParseCreateSnapshot(ev *cloudeventsv1.CloudEvent) (*agentv1.CreateSnapshotCommand, error) {
	out := &agentv1.CreateSnapshotCommand{}
	if err := parse(ev, TypeCreateSnapshot, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewRevertSnapshot builds a revert_snapshot command. The command id is the returned event's Id.
func NewRevertSnapshot(cmd *agentv1.RevertSnapshotCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeRevertSnapshot, cmd, now)
}

// ParseRevertSnapshot extracts the revert_snapshot payload, checking the event type.
func ParseRevertSnapshot(ev *cloudeventsv1.CloudEvent) (*agentv1.RevertSnapshotCommand, error) {
	out := &agentv1.RevertSnapshotCommand{}
	if err := parse(ev, TypeRevertSnapshot, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewDeleteSnapshot builds a delete_snapshot command. The command id is the returned event's Id.
func NewDeleteSnapshot(cmd *agentv1.DeleteSnapshotCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeDeleteSnapshot, cmd, now)
}

// ParseDeleteSnapshot extracts the delete_snapshot payload, checking the event type.
func ParseDeleteSnapshot(ev *cloudeventsv1.CloudEvent) (*agentv1.DeleteSnapshotCommand, error) {
	out := &agentv1.DeleteSnapshotCommand{}
	if err := parse(ev, TypeDeleteSnapshot, out); err != nil {
		return nil, err
	}
	return out, nil
}

// NewChangeVMSettings builds a change_vm_settings command. The command id is the returned event's Id.
func NewChangeVMSettings(cmd *agentv1.ChangeVmSettingsCommand, now time.Time) (*cloudeventsv1.CloudEvent, error) {
	return newEvent(ServerSource, TypeChangeVMSettings, cmd, now)
}

// ParseChangeVMSettings extracts the change_vm_settings payload, checking the event type.
func ParseChangeVMSettings(ev *cloudeventsv1.CloudEvent) (*agentv1.ChangeVmSettingsCommand, error) {
	out := &agentv1.ChangeVmSettingsCommand{}
	if err := parse(ev, TypeChangeVMSettings, out); err != nil {
		return nil, err
	}
	return out, nil
}
