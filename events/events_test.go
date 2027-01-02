package events_test

import (
	"strings"
	"testing"
	"time"

	"google.golang.org/protobuf/proto"

	"github.com/virtmm/svmm-proto/events"
	cloudeventsv1 "github.com/virtmm/svmm-proto/gen/go/io/cloudevents/v1"
	agentv1 "github.com/virtmm/svmm-proto/gen/go/svmm/agent/v1"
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

func roundTrip(t *testing.T, ev *cloudeventsv1.CloudEvent) *cloudeventsv1.CloudEvent {
	t.Helper()
	raw, err := proto.Marshal(ev)
	if err != nil {
		t.Fatal(err)
	}
	got := &cloudeventsv1.CloudEvent{}
	if err := proto.Unmarshal(raw, got); err != nil {
		t.Fatal(err)
	}
	return got
}

func TestRegistrationRoundTrip(t *testing.T) {
	now := time.Date(2026, 1, 2, 3, 4, 5, 0, time.UTC)
	reg := &agentv1.Registration{
		ConnectionType: agentv1.Registration_CONNECTION_TYPE_SESSION,
		User:           "alice",
		AgentVersion:   "0.2.0",
		Host: &agentv1.HostHardware{
			Uuid:        "6f1d-host",
			Hostname:    "kvm1",
			Os:          &agentv1.OperatingSystem{Name: "linux", Version: "Fedora 42", Kernel: "6.14.2"},
			CpuModel:    "EPYC",
			CpuCount:    16,
			MemoryBytes: 64 << 30,
			Nics:        []*agentv1.NetworkInterface{{Name: "eno1", Mac: "aa:bb:cc:dd:ee:ff", LinkUp: true, Addresses: []string{"10.0.0.2/24"}}},
		},
	}
	ev, err := events.NewRegistration("svmm-agent/a", reg, now)
	if err != nil {
		t.Fatal(err)
	}
	got, err := events.ParseRegistration(roundTrip(t, ev))
	if err != nil {
		t.Fatal(err)
	}
	if !proto.Equal(got, reg) {
		t.Fatalf("payload differs: %v vs %v", got, reg)
	}
}

func TestVMRoundTripSetsSubject(t *testing.T) {
	now := time.Date(2026, 1, 2, 3, 4, 5, 0, time.UTC)
	vm := &agentv1.Vm{
		Change: agentv1.Vm_CHANGE_ADDED, Uuid: "vm-1", Name: "web", State: agentv1.Vm_STATE_RUNNING,
		Vcpus: 2, MemoryBytes: 2 << 30, Xml: "<domain/>",
	}
	ev, err := events.NewVM("svmm-agent/a", vm, now)
	if err != nil {
		t.Fatal(err)
	}
	if got := ev.GetAttributes()["subject"].GetCeString(); got != "vm-1" {
		t.Fatalf("subject = %q", got)
	}
	got, err := events.ParseVM(roundTrip(t, ev))
	if err != nil {
		t.Fatal(err)
	}
	if !proto.Equal(got, vm) {
		t.Fatalf("payload differs: %v vs %v", got, vm)
	}
}

func TestVMSyncCompleteRoundTrip(t *testing.T) {
	ev, err := events.NewVMSyncComplete("svmm-agent/a", []string{"a", "b"}, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	got, err := events.ParseVMSyncComplete(roundTrip(t, ev))
	if err != nil {
		t.Fatal(err)
	}
	if len(got.GetVmUuids()) != 2 {
		t.Fatalf("uuids = %v", got.GetVmUuids())
	}
}

func TestHostUsageRoundTrip(t *testing.T) {
	ev, err := events.NewHostUsage("svmm-agent/a", &agentv1.HostUsage{CpuTotalNs: 9, CpuIdleNs: 4, MemoryAvailableBytes: 7}, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	got, err := events.ParseHostUsage(roundTrip(t, ev))
	if err != nil {
		t.Fatal(err)
	}
	if got.GetCpuTotalNs() != 9 || got.GetCpuIdleNs() != 4 || got.GetMemoryAvailableBytes() != 7 {
		t.Fatalf("got %v", got)
	}
	if _, err := events.ParseHostUsage(&cloudeventsv1.CloudEvent{Type: events.TypeVMUsage}); err == nil {
		t.Fatal("a wrong type must be rejected")
	}
}

func TestVMUsageRoundTrip(t *testing.T) {
	in := []*agentv1.VmUsage_Sample{{VmUuid: "a", Vcpus: 2, CpuTimeNs: 5, MemoryUsedKnown: true}}
	ev, err := events.NewVMUsage("svmm-agent/a", in, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	got, err := events.ParseVMUsage(roundTrip(t, ev))
	if err != nil {
		t.Fatal(err)
	}
	if s := got.GetSamples(); len(s) != 1 || s[0].GetVmUuid() != "a" || s[0].GetCpuTimeNs() != 5 || !s[0].GetMemoryUsedKnown() {
		t.Fatalf("samples = %v", s)
	}
	if _, err := events.ParseVMUsage(&cloudeventsv1.CloudEvent{Type: events.TypeVM}); err == nil {
		t.Fatal("wrong type accepted")
	}
}

func TestHostResourcesRoundTrip(t *testing.T) {
	in := &agentv1.HostResources{
		Networks: []*agentv1.HostResources_Network{{Name: "default", Active: true, Bridge: "virbr0"}},
		Pools:    []*agentv1.HostResources_StoragePool{{Name: "images", CapacityBytes: 100, VolumeCount: 3}},
	}
	ev, err := events.NewHostResources("svmm-agent/a", in, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	got, err := events.ParseHostResources(roundTrip(t, ev))
	if err != nil {
		t.Fatal(err)
	}
	if n := got.GetNetworks(); len(n) != 1 || n[0].GetBridge() != "virbr0" || got.GetPools()[0].GetVolumeCount() != 3 {
		t.Fatalf("got %v", got)
	}
	if _, err := events.ParseHostResources(&cloudeventsv1.CloudEvent{Type: events.TypeVM}); err == nil {
		t.Fatal("wrong type accepted")
	}
}

func TestParseRejectsWrongTypeAndMissingData(t *testing.T) {
	other := &cloudeventsv1.CloudEvent{Type: "io.svmm.agent.other.v1"}
	if _, err := events.ParseRegistration(other); err == nil {
		t.Error("registration: expected type error")
	}
	if _, err := events.ParseVM(other); err == nil {
		t.Error("vm: expected type error")
	}
	if _, err := events.ParseVMSyncComplete(other); err == nil {
		t.Error("sync: expected type error")
	}
	if _, err := events.ParseVM(&cloudeventsv1.CloudEvent{Type: events.TypeVM}); err == nil {
		t.Error("vm: expected missing data error")
	}
}

func TestCommandsRoundTrip(t *testing.T) {
	now := time.Date(2026, 1, 2, 3, 4, 5, 0, time.UTC)

	ping, _ := events.NewPing("hi", now)
	if ping.GetSource() != events.ServerSource || ping.GetId() == "" {
		t.Fatalf("bad envelope: %v", ping)
	}
	if p, err := events.ParsePing(roundTrip(t, ping)); err != nil || p.GetEcho() != "hi" {
		t.Fatalf("ping = %v, %v", p, err)
	}

	start, _ := events.NewStartVM("vm-1", now)
	if s, err := events.ParseStartVM(roundTrip(t, start)); err != nil || s.GetVmUuid() != "vm-1" {
		t.Fatalf("start = %v, %v", s, err)
	}

	stop, _ := events.NewStopVM("vm-1", true, now)
	if s, err := events.ParseStopVM(roundTrip(t, stop)); err != nil || s.GetVmUuid() != "vm-1" || !s.GetForce() {
		t.Fatalf("stop = %v, %v", s, err)
	}

	reboot, _ := events.NewRebootVM("vm-1", now)
	if r, err := events.ParseRebootVM(roundTrip(t, reboot)); err != nil || r.GetVmUuid() != "vm-1" {
		t.Fatalf("reboot = %v, %v", r, err)
	}
	pause, _ := events.NewPauseVM("vm-1", now)
	if r, err := events.ParsePauseVM(roundTrip(t, pause)); err != nil || r.GetVmUuid() != "vm-1" {
		t.Fatalf("pause = %v, %v", r, err)
	}
	resume, _ := events.NewResumeVM("vm-1", now)
	if r, err := events.ParseResumeVM(roundTrip(t, resume)); err != nil || r.GetVmUuid() != "vm-1" {
		t.Fatalf("resume = %v, %v", r, err)
	}

	oc, _ := events.NewOpenConsole("vm-1", agentv1.OpenConsoleCommand_KIND_VNC, "key-1", now)
	if c, err := events.ParseOpenConsole(roundTrip(t, oc)); err != nil || c.GetVmUuid() != "vm-1" ||
		c.GetKind() != agentv1.OpenConsoleCommand_KIND_VNC || c.GetSessionKey() != "key-1" {
		t.Fatalf("open_console = %v, %v", c, err)
	}

	def, _ := events.NewDefineVM("<domain/>", true, now)
	if d, err := events.ParseDefineVM(roundTrip(t, def)); err != nil || d.GetXml() != "<domain/>" || !d.GetStart() {
		t.Fatalf("define = %v, %v", d, err)
	}

	spec := &agentv1.VmSpec{
		Name: "web1", MemoryBytes: 1 << 30, Vcpus: 2, Firmware: agentv1.VmSpec_FIRMWARE_UEFI,
		Disk:   &agentv1.VmSpec_Disk{Kind: agentv1.VmSpec_Disk_KIND_NEW_QCOW2, SizeBytes: 10 << 30, Pool: "default"},
		Source: &agentv1.VmSpec_InstallSource{Kind: agentv1.VmSpec_InstallSource_KIND_ISO, Path: "/isos/a.iso"},
		Vnc:    true, Serial: true,
	}
	cr, _ := events.NewCreateVM(spec, true, now)
	if c, err := events.ParseCreateVM(roundTrip(t, cr)); err != nil || c.GetSpec().GetName() != "web1" ||
		c.GetSpec().GetDisk().GetSizeBytes() != 10<<30 || c.GetSpec().GetSource().GetPath() != "/isos/a.iso" ||
		!c.GetStart() || !c.GetSpec().GetSerial() {
		t.Fatalf("create = %v, %v", c, err)
	}

	cn, _ := events.NewCreateNetwork(&agentv1.CreateNetworkCommand{
		Name: "lab", Mode: agentv1.CreateNetworkCommand_MODE_NAT, Address: "192.168.150.1/24", Dhcp: true, Autostart: true,
	}, now)
	if c, err := events.ParseCreateNetwork(roundTrip(t, cn)); err != nil || c.GetName() != "lab" ||
		c.GetMode() != agentv1.CreateNetworkCommand_MODE_NAT || c.GetAddress() != "192.168.150.1/24" ||
		!c.GetDhcp() || !c.GetAutostart() || c.GetStart() {
		t.Fatalf("create_network = %v, %v", c, err)
	}

	dv, _ := events.NewDeleteVM("u1", true, []string{"/a"}, now)
	if c, err := events.ParseDeleteVM(roundTrip(t, dv)); err != nil || c.GetVmUuid() != "u1" || !c.GetRemoveStorage() || len(c.GetRemovePaths()) != 1 {
		t.Fatalf("delete_vm = %v, %v", c, err)
	}
	dw, _ := events.NewDeleteVMWith(&agentv1.DeleteVmCommand{VmUuid: "u1", RemovePaths: []string{"/a"}, RemoveSnapshotFiles: true}, now)
	if c, err := events.ParseDeleteVM(roundTrip(t, dw)); err != nil || c.GetVmUuid() != "u1" || !c.GetRemoveSnapshotFiles() {
		t.Fatalf("delete_vm with snapshot files = %v, %v", c, err)
	}
	if _, err := events.ParseDeleteVM(cn); err == nil {
		t.Fatal("a create_network event parsed as delete_vm")
	}

	cv, _ := events.NewCloneVM(&agentv1.CloneVmCommand{SourceUuid: "u1", Name: "copy", Uuid: "u2", Pool: "fast"}, now)
	if c, err := events.ParseCloneVM(roundTrip(t, cv)); err != nil || c.GetSourceUuid() != "u1" || c.GetName() != "copy" ||
		c.GetUuid() != "u2" || c.GetPool() != "fast" {
		t.Fatalf("clone_vm = %v, %v", c, err)
	}
	if _, err := events.ParseCloneVM(cn); err == nil {
		t.Fatal("a create_network event parsed as clone_vm")
	}

	na, _ := events.NewNetworkAction("lab", agentv1.NetworkActionCommand_ACTION_DELETE, now)
	if c, err := events.ParseNetworkAction(roundTrip(t, na)); err != nil || c.GetName() != "lab" ||
		c.GetAction() != agentv1.NetworkActionCommand_ACTION_DELETE {
		t.Fatalf("network_action = %v, %v", c, err)
	}
	if _, err := events.ParseNetworkAction(cn); err == nil {
		t.Fatal("a create_network event parsed as network_action")
	}

	cp, _ := events.NewCreatePool(&agentv1.CreatePoolCommand{Name: "p", Type: agentv1.CreatePoolCommand_TYPE_DIR, TargetPath: "/srv/p"}, now)
	if c, err := events.ParseCreatePool(roundTrip(t, cp)); err != nil || c.GetName() != "p" || c.GetTargetPath() != "/srv/p" {
		t.Fatalf("create_pool = %v, %v", c, err)
	}
	if _, err := events.ParseCreatePool(cn); err == nil {
		t.Fatal("a create_network event parsed as create_pool")
	}
	pa, _ := events.NewPoolAction("p", agentv1.PoolActionCommand_ACTION_DELETE, true, now)
	if c, err := events.ParsePoolAction(roundTrip(t, pa)); err != nil || !c.GetDeleteVolumes() || c.GetAction() != agentv1.PoolActionCommand_ACTION_DELETE {
		t.Fatalf("pool_action = %v, %v", c, err)
	}
	if _, err := events.ParsePoolAction(cn); err == nil {
		t.Fatal("a create_network event parsed as pool_action")
	}
	ci, _ := events.NewChangeInterface(&agentv1.ChangeInterfaceCommand{VmUuid: "u1", Op: agentv1.ChangeInterfaceCommand_OP_ADD, Mac: "52:54:00:00:00:01"}, now)
	if c, err := events.ParseChangeInterface(roundTrip(t, ci)); err != nil || c.GetVmUuid() != "u1" || c.GetOp() != agentv1.ChangeInterfaceCommand_OP_ADD {
		t.Fatalf("change_interface = %v, %v", c, err)
	}
	if _, err := events.ParseChangeInterface(cn); err == nil {
		t.Fatal("a create_network event parsed as change_interface")
	}

	refresh, _ := events.NewFullRefresh(now)
	if _, err := events.ParseFullRefresh(roundTrip(t, refresh)); err != nil {
		t.Fatal(err)
	}
}

func TestCommandResultCarriesCorrelationID(t *testing.T) {
	res := &agentv1.CommandResult{
		Status:    agentv1.CommandResult_STATUS_ERROR,
		ErrorCode: agentv1.CommandResult_ERROR_CODE_NOT_FOUND,
		Message:   "no such vm",
		Data:      map[string]string{"k": "v"},
	}
	ev, err := events.NewCommandResult("svmm-agent/a", "cmd-123", res, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	got := roundTrip(t, ev)
	if events.CorrelationID(got) != "cmd-123" {
		t.Fatalf("correlation id = %q", events.CorrelationID(got))
	}
	parsed, err := events.ParseCommandResult(got)
	if err != nil || !proto.Equal(parsed, res) {
		t.Fatalf("result = %v, %v", parsed, err)
	}
	if events.CorrelationID(&cloudeventsv1.CloudEvent{}) != "" {
		t.Fatal("expected empty correlation id")
	}
}

func TestCommandParsersRejectOtherTypes(t *testing.T) {
	other := &cloudeventsv1.CloudEvent{Type: "io.svmm.agent.other.v1"}
	if _, err := events.ParsePing(other); err == nil {
		t.Error("ping")
	}
	if _, err := events.ParseStartVM(other); err == nil {
		t.Error("start")
	}
	if _, err := events.ParseStopVM(other); err == nil {
		t.Error("stop")
	}
	if _, err := events.ParseRebootVM(other); err == nil {
		t.Error("reboot")
	}
	if _, err := events.ParsePauseVM(other); err == nil {
		t.Error("pause")
	}
	if _, err := events.ParseResumeVM(other); err == nil {
		t.Error("resume")
	}
	if _, err := events.ParseDefineVM(other); err == nil {
		t.Error("define")
	}
	if _, err := events.ParseCreateVM(other); err == nil {
		t.Error("create")
	}
	if _, err := events.ParseOpenConsole(other); err == nil {
		t.Error("open_console")
	}
	if _, err := events.ParseFullRefresh(other); err == nil {
		t.Error("refresh")
	}
	if _, err := events.ParseCommandResult(other); err == nil {
		t.Error("result")
	}
}

func TestVolumeAndMediaEventsRoundTrip(t *testing.T) {
	now := time.Now()

	lv, _ := events.NewListVolumes("images", now)
	if c, err := events.ParseListVolumes(roundTrip(t, lv)); err != nil || c.GetPool() != "images" {
		t.Fatalf("list_volumes = %v, %v", c, err)
	}
	dv, _ := events.NewDeleteVolume("images", "a.qcow2", now)
	if c, err := events.ParseDeleteVolume(roundTrip(t, dv)); err != nil || c.GetName() != "a.qcow2" {
		t.Fatalf("delete_volume = %v, %v", c, err)
	}
	cm, _ := events.NewChangeMedia("u1", "sda", "/isos/a.iso", now)
	if c, err := events.ParseChangeMedia(roundTrip(t, cm)); err != nil || c.GetTarget() != "sda" || c.GetPath() != "/isos/a.iso" {
		t.Fatalf("change_media = %v, %v", c, err)
	}
	if _, err := events.ParseChangeMedia(lv); err == nil {
		t.Fatal("a list_volumes event parsed as change_media")
	}
	pv, _ := events.NewPoolVolumes("svmm-agent/a1", &agentv1.PoolVolumes{
		Pool: "images", Truncated: true,
		Volumes: []*agentv1.PoolVolumes_Volume{{Name: "a.qcow2", Path: "/i/a.qcow2", CapacityBytes: 10}},
	}, now)
	if c, err := events.ParsePoolVolumes(roundTrip(t, pv)); err != nil || !c.GetTruncated() || len(c.GetVolumes()) != 1 {
		t.Fatalf("pool_volumes = %v, %v", c, err)
	}
}

func TestGoodbyeAndSnapshotsRoundTrip(t *testing.T) {
	ev, err := events.NewGoodbye("svmm-agent/a", &agentv1.Goodbye{Reason: agentv1.Goodbye_REASON_REBOOT, ExpectedSeconds: 120}, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	g, err := events.ParseGoodbye(roundTrip(t, ev))
	if err != nil || g.GetReason() != agentv1.Goodbye_REASON_REBOOT || g.GetExpectedSeconds() != 120 {
		t.Fatalf("got %v, %v", g, err)
	}
	if _, err := events.ParseGoodbye(&cloudeventsv1.CloudEvent{Type: events.TypeVM}); err == nil {
		t.Fatal("wrong type accepted")
	}

	snaps := &agentv1.VmSnapshots{VmUuid: "u", Snapshots: []*agentv1.VmSnapshots_Snapshot{{Name: "s1", Current: true, Kind: "internal"}}}
	ev, err = events.NewVMSnapshots("svmm-agent/a", snaps, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	if got := ev.GetAttributes()["subject"].GetCeString(); got != "u" {
		t.Fatalf("subject %q", got)
	}
	s, err := events.ParseVMSnapshots(roundTrip(t, ev))
	if err != nil || s.GetSnapshots()[0].GetName() != "s1" || !s.GetSnapshots()[0].GetCurrent() {
		t.Fatalf("got %v, %v", s, err)
	}
	if _, err := events.ParseVMSnapshots(&cloudeventsv1.CloudEvent{Type: events.TypeVM}); err == nil {
		t.Fatal("wrong type accepted")
	}
}

func TestVMAddressesAndHostDevicesRoundTrip(t *testing.T) {
	in := &agentv1.VmAddresses{Vms: []*agentv1.VmAddresses_Vm{{VmUuid: "u", Interfaces: []*agentv1.VmAddresses_Interface{{
		Mac:       "52:54:00:00:00:01",
		Addresses: []*agentv1.VmAddresses_Address{{Ip: "192.168.122.5", Prefix: 24, Family: "ipv4", Source: "lease"}},
	}}}}}
	ev, err := events.NewVMAddresses("svmm-agent/a", in, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	got, err := events.ParseVMAddresses(roundTrip(t, ev))
	if err != nil {
		t.Fatal(err)
	}
	if a := got.GetVms()[0].GetInterfaces()[0].GetAddresses()[0]; a.GetIp() != "192.168.122.5" || a.GetSource() != "lease" {
		t.Fatalf("got %v", got)
	}
	if _, err := events.ParseVMAddresses(&cloudeventsv1.CloudEvent{Type: events.TypeVM}); err == nil {
		t.Fatal("wrong type accepted")
	}

	res := &agentv1.HostResources{
		Devices:    []*agentv1.HostResources_NodeDevice{{Address: "0000:01:00.0", IommuGroup: 14, Driver: "vfio-pci"}},
		Interfaces: []*agentv1.HostResources_HostInterface{{Name: "br0", Kind: "bridge", Mtu: 1500}},
	}
	rev, err := events.NewHostResources("svmm-agent/a", res, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	back, err := events.ParseHostResources(roundTrip(t, rev))
	if err != nil || back.GetDevices()[0].GetIommuGroup() != 14 || back.GetInterfaces()[0].GetKind() != "bridge" {
		t.Fatalf("got %v err=%v", back, err)
	}
}

func TestDiskFilesystemAndVolumeCommandsRoundTrip(t *testing.T) {
	now := time.Now()
	ro := true
	cd, _ := events.NewChangeDisk(&agentv1.ChangeDiskCommand{VmUuid: "u1", Op: agentv1.ChangeDiskCommand_OP_ADD, Pool: "default", Volume: "d.qcow2", SizeBytes: 1 << 30, Readonly: &ro}, now)
	if c, err := events.ParseChangeDisk(roundTrip(t, cd)); err != nil || c.GetSizeBytes() != 1<<30 || c.Readonly == nil || !c.GetReadonly() {
		t.Fatalf("disk: %v %v", c, err)
	}
	cf, _ := events.NewChangeFilesystem(&agentv1.ChangeFilesystemCommand{VmUuid: "u1", Op: agentv1.ChangeFilesystemCommand_OP_ADD, SourceDir: "/srv", Target: "data"}, now)
	if c, err := events.ParseChangeFilesystem(roundTrip(t, cf)); err != nil || c.GetTarget() != "data" {
		t.Fatalf("filesystem: %v %v", c, err)
	}
	cv, _ := events.NewChangeVolume(&agentv1.ChangeVolumeCommand{Op: agentv1.ChangeVolumeCommand_OP_CLONE, Pool: "p", Name: "a", NewName: "b"}, now)
	if c, err := events.ParseChangeVolume(roundTrip(t, cv)); err != nil || c.GetNewName() != "b" {
		t.Fatalf("volume: %v %v", c, err)
	}
	for _, parse := range []func(*cloudeventsv1.CloudEvent) error{
		func(e *cloudeventsv1.CloudEvent) error { _, err := events.ParseChangeDisk(e); return err },
		func(e *cloudeventsv1.CloudEvent) error { _, err := events.ParseChangeFilesystem(e); return err },
		func(e *cloudeventsv1.CloudEvent) error { _, err := events.ParseChangeVolume(e); return err },
	} {
		if parse(&cloudeventsv1.CloudEvent{Type: events.TypeVM}) == nil {
			t.Fatal("wrong type accepted")
		}
	}
}

func TestCommandProgressCarriesCorrelationIDAndOptionalPercent(t *testing.T) {
	pct := uint32(40)
	prog := &agentv1.CommandProgress{
		Step: "copying", Message: "disk 1 of 2", Percent: &pct,
		BytesDone: 4 << 30, BytesTotal: 10 << 30, StepIndex: 1, StepCount: 2,
	}
	ev, err := events.NewCommandProgress("svmm-agent/a", "cmd-9", prog, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	got := roundTrip(t, ev)
	if events.CorrelationID(got) != "cmd-9" || got.GetType() != events.TypeCommandProgress {
		t.Fatalf("event = %v", got)
	}
	parsed, err := events.ParseCommandProgress(got)
	if err != nil || !proto.Equal(parsed, prog) || parsed.Percent == nil || *parsed.Percent != 40 {
		t.Fatalf("progress = %v, %v", parsed, err)
	}

	// No percent is "unknown", which is different from 0.
	ev, _ = events.NewCommandProgress("svmm-agent/a", "cmd-9", &agentv1.CommandProgress{Step: "waiting"}, time.Now())
	parsed, err = events.ParseCommandProgress(roundTrip(t, ev))
	if err != nil || parsed.Percent != nil {
		t.Fatalf("unknown percent = %v, %v", parsed, err)
	}

	if _, err := events.ParseCommandProgress(&cloudeventsv1.CloudEvent{Type: "io.svmm.other.v1"}); err == nil {
		t.Fatal("wrong type accepted")
	}
}

func TestNewErrorCodesHaveStableNumbers(t *testing.T) {
	// The numbers are part of the wire contract: never change them.
	for code, n := range map[agentv1.CommandResult_ErrorCode]int32{
		agentv1.CommandResult_ERROR_CODE_ALREADY_EXISTS:    8,
		agentv1.CommandResult_ERROR_CODE_IN_USE:            9,
		agentv1.CommandResult_ERROR_CODE_BUSY:              10,
		agentv1.CommandResult_ERROR_CODE_NO_SPACE:          11,
		agentv1.CommandResult_ERROR_CODE_PERMISSION_DENIED: 12,
		agentv1.CommandResult_ERROR_CODE_CANCELLED:         13,
	} {
		if int32(code) != n {
			t.Errorf("%s = %d, want %d", code, int32(code), n)
		}
	}
}

func TestSnapshotAndAutostartCommandsRoundTrip(t *testing.T) {
	now := time.Now()
	other := &cloudeventsv1.CloudEvent{Type: events.TypeVM}

	ev, _ := events.NewSetAutostart(&agentv1.SetAutostartCommand{VmUuid: "u", Autostart: true}, now)
	if c, err := events.ParseSetAutostart(roundTrip(t, ev)); err != nil || !c.GetAutostart() || c.GetVmUuid() != "u" {
		t.Fatalf("set_autostart: %v %v", c, err)
	}
	if _, err := events.ParseSetAutostart(other); err == nil {
		t.Fatal("wrong type accepted")
	}

	ev, _ = events.NewUndefineVM(&agentv1.UndefineVmCommand{VmUuid: "u", RequireShutoff: true, RemoveNvram: true, RemoveSnapshotMetadata: true}, now)
	if c, err := events.ParseUndefineVM(roundTrip(t, ev)); err != nil || !c.GetRequireShutoff() || !c.GetRemoveNvram() || !c.GetRemoveSnapshotMetadata() {
		t.Fatalf("undefine_vm: %v %v", c, err)
	}
	if _, err := events.ParseUndefineVM(other); err == nil {
		t.Fatal("wrong type accepted")
	}

	ev, _ = events.NewCreateSnapshot(&agentv1.CreateSnapshotCommand{VmUuid: "u", Name: "s", Kind: agentv1.CreateSnapshotCommand_KIND_EXTERNAL, Memory: true, Quiesce: true}, now)
	if c, err := events.ParseCreateSnapshot(roundTrip(t, ev)); err != nil || c.GetKind() != agentv1.CreateSnapshotCommand_KIND_EXTERNAL || !c.GetMemory() || !c.GetQuiesce() {
		t.Fatalf("create_snapshot: %v %v", c, err)
	}
	if _, err := events.ParseCreateSnapshot(other); err == nil {
		t.Fatal("wrong type accepted")
	}

	ev, _ = events.NewRevertSnapshot(&agentv1.RevertSnapshotCommand{VmUuid: "u", Name: "s", Start: true, Force: true}, now)
	if c, err := events.ParseRevertSnapshot(roundTrip(t, ev)); err != nil || !c.GetStart() || !c.GetForce() {
		t.Fatalf("revert_snapshot: %v %v", c, err)
	}
	if _, err := events.ParseRevertSnapshot(other); err == nil {
		t.Fatal("wrong type accepted")
	}

	ev, _ = events.NewDeleteSnapshot(&agentv1.DeleteSnapshotCommand{VmUuid: "u", Name: "s", WithChildren: true, MetadataOnly: true}, now)
	if c, err := events.ParseDeleteSnapshot(roundTrip(t, ev)); err != nil || !c.GetWithChildren() || !c.GetMetadataOnly() {
		t.Fatalf("delete_snapshot: %v %v", c, err)
	}
	if _, err := events.ParseDeleteSnapshot(other); err == nil {
		t.Fatal("wrong type accepted")
	}
}

func TestChangeVMSettingsRoundTrip(t *testing.T) {
	now := time.Now()
	name, mem, fw := "renamed", uint64(2<<30), agentv1.VmSpec_FIRMWARE_UEFI
	ev, err := events.NewChangeVMSettings(&agentv1.ChangeVmSettingsCommand{
		VmUuid: "u", Name: &name, MemoryBytes: &mem, Firmware: &fw,
		BootOrder: &agentv1.ChangeVmSettingsCommand_BootOrder{Devices: []string{"cdrom", "hd"}},
		Tuning:    &agentv1.VmSpec_Tuning{HugepageKib: 1048576, Vhostmd: true},
	}, now)
	if err != nil {
		t.Fatal(err)
	}
	c, err := events.ParseChangeVMSettings(roundTrip(t, ev))
	if err != nil || c.GetName() != "renamed" || c.GetMemoryBytes() != 2<<30 || len(c.GetBootOrder().GetDevices()) != 2 {
		t.Fatalf("change_vm_settings: %v %v", c, err)
	}
	if c.GetTuning().GetHugepageKib() != 1048576 || !c.GetTuning().GetVhostmd() {
		t.Fatalf("tuning lost: %v", c.GetTuning())
	}
	// A field that was not set stays unset: that is how "leave it" is told.
	if c.Vcpus != nil {
		t.Fatal("vcpus should be unset")
	}
	other, _ := events.NewHeartbeat("svmm-agent/host-1", "0.1.0", now)
	if _, err := events.ParseChangeVMSettings(other); err == nil {
		t.Fatal("wrong type accepted")
	}
}

func TestConnectionStateRoundTrip(t *testing.T) {
	ev, err := events.NewConnectionState("svmm-server", &agentv1.ConnectionState{
		State:               agentv1.ConnectionState_STATE_PENDING,
		Message:             "waiting for an administrator to approve this host",
		ServerVersion:       "0.10.0",
		ServerProtoVersion:  "0.14.0",
		AgentKeyFingerprint: "sha256:" + strings.Repeat("ab", 32),
	}, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	if ev.GetType() != "io.svmm.server.connection_state.v1" || ev.GetSource() != "svmm-server" {
		t.Fatalf("type=%q source=%q", ev.GetType(), ev.GetSource())
	}
	s, err := events.ParseConnectionState(roundTrip(t, ev))
	if err != nil || s.GetState() != agentv1.ConnectionState_STATE_PENDING || s.GetServerProtoVersion() != "0.14.0" ||
		s.GetAgentKeyFingerprint() != "sha256:"+strings.Repeat("ab", 32) {
		t.Fatalf("parsed %v err=%v", s, err)
	}
	if _, err := events.ParseConnectionState(&cloudeventsv1.CloudEvent{Type: events.TypeVM}); err == nil {
		t.Fatal("a wrong type must be rejected")
	}
}

func TestRegistrationCarriesProtoVersionAndCommands(t *testing.T) {
	ev, err := events.NewRegistration("svmm-agent/a", &agentv1.Registration{
		AgentVersion:      "0.10.0",
		ProtoVersion:      "0.14.0",
		SupportedCommands: []string{events.TypeStartVM, events.TypeCloneVM},
	}, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	r, err := events.ParseRegistration(roundTrip(t, ev))
	if err != nil || r.GetProtoVersion() != "0.14.0" || len(r.GetSupportedCommands()) != 2 ||
		r.GetSupportedCommands()[1] != "io.svmm.command.clone_vm.v1" {
		t.Fatalf("parsed %v err=%v", r, err)
	}
}
