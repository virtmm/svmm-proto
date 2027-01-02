# svmm-proto

The wire contract between the SVMM server (Elixir) and SVMM agents (Go).

Everything on the wire is a [CloudEvent](https://cloudevents.io/) in the
[protobuf format](https://github.com/cloudevents/spec/blob/main/cloudevents/formats/protobuf-format.md),
sent over one bidirectional gRPC stream. Adding a message never changes the gRPC
service. See **[docs/adding-a-message.md](docs/adding-a-message.md)**.

## Messages

| CloudEvent `type` | Direction | Payload (`proto_data`) |
|---|---|---|
| `io.svmm.agent.heartbeat.v1` | agent → server | `svmm.agent.v1.Heartbeat` |
| `io.svmm.agent.registration.v1` | agent → server | `svmm.agent.v1.Registration` (connection type, user, agent version, host hardware, host capabilities, `proto_version`, `supported_commands`). Sent on every (re)connection. |
| `io.svmm.agent.vm.v1` | agent → server | `svmm.agent.v1.Vm` (one VM: state, vCPUs, memory, raw XML; change added/modified/removed). The VM UUID is also the `subject`. |
| `io.svmm.agent.vm_sync_complete.v1` | agent → server | `svmm.agent.v1.VmSyncComplete` (UUIDs of all VMs). Ends a full refresh; the server drops VMs not listed. |
| `io.svmm.agent.vm_usage.v1` | agent → server | `svmm.agent.v1.VmUsage` (one sample per running VM: cumulative vCPU time, memory total and used). Sent every 10 s; counters, not percentages. |
| `io.svmm.agent.host_usage.v1` | agent → server | `svmm.agent.v1.HostUsage` (what the whole host uses, also outside SVMM: cumulative CPU time, total and idle, and memory total and available). Sent every 10 s; counters, not percentages. |
| `io.svmm.agent.host_resources.v1` | agent → server | `svmm.agent.v1.HostResources` (virtual networks and storage pools of the connection with state, the host's PCI devices with IOMMU group and driver, and its own network interfaces). Sent after registering and every minute; each message replaces the last. |
| `io.svmm.agent.vm_addresses.v1` | agent → server | `svmm.agent.v1.VmAddresses` (IP addresses of the running VMs, from the guest agent, DHCP leases and the ARP table, each tagged with its source). Sent every 30 seconds; each message replaces the last. |
| `io.svmm.server.connection_state.v1` | server → agent | `svmm.agent.v1.ConnectionState` (pending, approved or rejected, a message, the server and proto versions, and the key fingerprint the server saw). Sent after registration; a pending agent gets no commands. |
| `io.svmm.agent.goodbye.v1` | agent → server | `svmm.agent.v1.Goodbye` (the agent closes the stream on purpose: reboot, poweroff, maintenance or agent restart, with an optional expected absence). At-most-once; a missing goodbye says nothing. |
| `io.svmm.agent.vm_snapshots.v1` | agent → server | `svmm.agent.v1.VmSnapshots` (every snapshot of one VM, the whole list each time; the subject is the VM UUID). Sent after a full refresh for VMs that have snapshots and when a VM's snapshot count changes. |

### Commands

The server sends a command as a CloudEvent whose `id` is the command id. The agent answers
every command with exactly one `io.svmm.command.result.v1` whose extension attribute
`correlationid` is that id. Delivery is at-most-once: a command that gets no result within the
server's TTL (60 s) is reported as timed out.

| CloudEvent `type` | Direction | Payload (`proto_data`) |
|---|---|---|
| `io.svmm.command.ping.v1` | server → agent | `svmm.agent.v1.PingCommand` (`echo`). The result's `data["echo"]` returns it. |
| `io.svmm.command.start_vm.v1` | server → agent | `svmm.agent.v1.StartVmCommand` (`vm_uuid`). Idempotent. |
| `io.svmm.command.stop_vm.v1` | server → agent | `svmm.agent.v1.StopVmCommand` (`vm_uuid`, `force`). Idempotent. |
| `io.svmm.command.create_network.v1` | server → agent | `svmm.agent.v1.CreateNetworkCommand` (name, mode NAT/isolated/bridge, bridge, address, dhcp, autostart, start). System connection only. |
| `io.svmm.command.clone_vm.v1` | server → agent | `svmm.agent.v1.CloneVmCommand` (source_uuid, name, uuid, pool). Full copy of a shut-off VM on the same host: copies the file disks, new name, UUID and MACs, leaves it shut off. |
| `io.svmm.command.delete_vm.v1` | server → agent | `svmm.agent.v1.DeleteVmCommand` (vm_uuid, remove_storage). Destroys the VM and removes its definition; with `remove_storage`, also the disk images no other VM uses. |
| `io.svmm.command.list_volumes.v1` | server → agent | `ListVolumesCommand` (pool). The agent answers with `pool_volumes`. |
| `io.svmm.command.delete_volume.v1` | server → agent | `DeleteVolumeCommand` (pool, name). Refused while a VM uses the volume. |
| `io.svmm.command.change_media.v1` | server → agent | `ChangeMediaCommand` (vm_uuid, target, path). Inserts an image in a CD-ROM drive; an empty path ejects. |
| `io.svmm.agent.pool_volumes.v1` | agent → server | `PoolVolumes` (pool, volumes, truncated). The volumes of one pool, sent on request. |
| `io.svmm.command.network_action.v1` | server → agent | `svmm.agent.v1.NetworkActionCommand` (name, start/stop/delete/autostart on/off). Delete refuses an active network. |
| `io.svmm.command.create_pool.v1` | server → agent | `CreatePoolCommand` (name, type dir/netfs, target_path, source_host, source_dir, autostart, start). |
| `io.svmm.command.pool_action.v1` | server → agent | `PoolActionCommand` (name, start/stop/delete/autostart on/off/refresh, delete_volumes). Delete refuses a pool that a VM disk uses. |
| `io.svmm.command.change_interface.v1` | server → agent | `ChangeInterfaceCommand` (vm_uuid, op add/edit/remove/set_link, mac, new_mac, type, source, model, link_up). Applied live and to the saved definition. |
| `io.svmm.command.change_disk.v1` | server → agent | `ChangeDiskCommand` (vm_uuid, op add/edit/remove, target, a new or existing volume or a path, format, bus, cache, discard, io, readonly, shareable, delete_image). Add and remove apply live and to the saved definition; edit to the saved definition. |
| `io.svmm.command.change_vm_settings.v1` | server → agent | `ChangeVmSettingsCommand` (vm_uuid; optional name, memory_bytes, vcpus, firmware, secure_boot; boot_order; tuning, which replaces all of the VM's tuning). Edits the saved definition; name and firmware need a shut-off VM. Result data: `vm_uuid`, `name`, `changed`, `notes`. |
| `io.svmm.command.set_autostart.v1` | server → agent | `SetAutostartCommand` (vm_uuid, autostart). Idempotent; a transient domain fails with INVALID_STATE. |
| `io.svmm.command.undefine_vm.v1` | server → agent | `UndefineVmCommand` (vm_uuid, require_shutoff, remove_nvram, remove_snapshot_metadata, remove_managed_save). Removes only the saved definition; disks stay. |
| `io.svmm.command.create_snapshot.v1` | server → agent | `CreateSnapshotCommand` (vm_uuid, name, description, kind internal/external, memory, quiesce). Reports progress; the result data has the name. |
| `io.svmm.command.revert_snapshot.v1` | server → agent | `RevertSnapshotCommand` (vm_uuid, name, start, force). |
| `io.svmm.command.delete_snapshot.v1` | server → agent | `DeleteSnapshotCommand` (vm_uuid, name, with_children, children_only, metadata_only). |
| `io.svmm.command.change_filesystem.v1` | server → agent | `ChangeFilesystemCommand` (vm_uuid, op add/remove, source_dir, target, readonly). A virtiofs share; saved definition only, takes effect at the next start. |
| `io.svmm.command.change_volume.v1` | server → agent | `ChangeVolumeCommand` (op create/resize/clone/download, pool, name, format, capacity_bytes, backing, new_name, new_pool, url, sha256, max_bytes). |
| `io.svmm.command.reboot_vm.v1` | server → agent | `svmm.agent.v1.RebootVmCommand` (`vm_uuid`). Graceful reboot; INVALID_STATE unless running. |
| `io.svmm.command.pause_vm.v1` | server → agent | `svmm.agent.v1.PauseVmCommand` (`vm_uuid`). Idempotent; INVALID_STATE unless running or paused. |
| `io.svmm.command.resume_vm.v1` | server → agent | `svmm.agent.v1.ResumeVmCommand` (`vm_uuid`). Idempotent; INVALID_STATE when shut off. |
| `io.svmm.command.open_console.v1` | server → agent | `svmm.agent.v1.OpenConsoleCommand` (`vm_uuid`, `kind`, `session_key`). OK means the agent will open `AgentService/ConsoleTunnel`. |
| `io.svmm.command.define_vm.v1` | server → agent | `svmm.agent.v1.DefineVmCommand` (`xml`, `start`). Defines the XML as given. The result data has `vm_uuid` and `name`. |
| `io.svmm.command.create_vm.v1` | server → agent | `svmm.agent.v1.CreateVmCommand` (`spec` = `VmSpec`, `start`). The agent builds the XML. Same result data. |
| `io.svmm.command.full_refresh.v1` | server → agent | `svmm.agent.v1.FullRefreshCommand`. After the result the agent resends registration, VMs and sync. |
| `io.svmm.command.result.v1` | agent → server | `svmm.agent.v1.CommandResult` (`status`, `error_code`, `message`, `data`). |
| `io.svmm.command.progress.v1` | agent → server | `svmm.agent.v1.CommandProgress` (`step`, `message`, `percent`, `bytes_done`, `bytes_total`, `step_index`, `step_count`). Optional, any number before the one `command.result`; `correlationid` is the command id. |

## Layout

```
proto/svmm/agent/v1/            our .proto files (the source of truth)
third_party/cloudevents/        vendored CloudEvents proto (Apache-2.0, unmodified)
gen/go/                         generated Go code (committed)
elixir/                         Elixir package `svmm_proto` (generated code in lib/generated, committed)
events/                         hand-written Go helpers: build and parse events
elixir/lib/svmm_proto/          hand-written Elixir helpers: build and parse events
```

Generated code is committed so consumers do not need `protoc`. Never edit files
under `gen/` or `elixir/lib/generated/`.

## Using it

**Go**

```
go get github.com/virtmm/svmm-proto@v0.1.0
```

```go
import (
    agentv1 "github.com/virtmm/svmm-proto/gen/go/svmm/agent/v1"
    "github.com/virtmm/svmm-proto/events"
)

ev, _ := events.NewHeartbeat("svmm-agent/host-1", "0.1.0", time.Now())
// stream.Send(ev) on an agentv1.AgentServiceClient.Connect stream
```

**Elixir** (`mix.exs`)

```elixir
{:svmm_proto, github: "virtmm/svmm-proto", sparse: "elixir", tag: "v0.1.0"}
```

```elixir
ev = SvmmProto.Events.new_heartbeat("svmm-agent/host-1", "0.1.0")
{:ok, hb} = SvmmProto.Events.parse_heartbeat(ev)
```

Always pin both sides to a release **tag**, never to `main`.

## Development

Requirements: `protoc` 25+, `protoc-gen-go`, `protoc-gen-go-grpc`, `protoc-gen-elixir`
(`mix escript.install hex protobuf`), Go 1.24+, Elixir 1.15+.

```
make generate      # regenerate Go and Elixir code
make check         # CI: fails if committed generated code is stale
go test ./...      # Go helpers
cd elixir && mix test
```

## Releasing

Tag the repository (`vMAJOR.MINOR.PATCH`). The Go module and the Elixir package are
versioned together by that one tag. Set `version` in `elixir/mix.exs` to the tag (without the
"v") before you tag: `svmm_proto` reports it as the proto version.

## License

Apache-2.0. `third_party/cloudevents` is © the CloudEvents authors, Apache-2.0.

### Releases

| Tag | What it adds |
|---|---|
| `v0.1.0` | The first release: every message in the repository at that time (registration, VM events, usage, host resources, goodbye, command results and progress, the commands for VMs, disks, NICs, volumes, pools, networks and consoles). |
| `v0.2.0` | `HostHardware.cpu_vendor` (registration field 9), the commands `set_autostart`, `undefine_vm`, `create_snapshot`, `revert_snapshot` and `delete_snapshot`. |
| `v0.3.0` | `VmSpec.Tuning` on `create_vm` (vCPU topology, `vcpupin`, `emulatorpin`, I/O threads, guest NUMA cells with an optional host node, huge pages, locked memory, no balloon, cache passthrough, the vhostmd channel). Additive: older agents ignore it. See [`docs/tuning.md`](docs/tuning.md). |
| `v0.4.0` | `HostCapabilities.vhostmd` (field 14, message `Vhostmd`: installed, active, virtio transport, channel path, libvirt channel directory) and `VmSpec.uuid` (field 12: the VM's identity, written on the domain; the agent refuses to define a VM when a domain with it exists). Additive: older agents ignore the UUID and send no vhostmd report. |
| `v0.5.0` | `ChangeVolumeCommand.OP_DOWNLOAD` with `url` (9), `sha256` (10) and `max_bytes` (11): the agent fetches an image into a file pool, checks its checksum and format, and refuses a qcow2 with a backing or data file. Additive: an older agent answers an unknown op with UNSUPPORTED. |
| `v0.6.0` | `CreatePoolCommand.nfs_version` (8), `owner` (9), `group` (10) and `mode` (11): the NFS protocol version of a `netfs` pool and the ownership and mode of the pool's target directory. Additive: an older agent ignores them (and so uses the mount's own version). |
| `v0.7.0` | `CloneVmCommand` (`io.svmm.command.clone_vm.v1`): full copy of a shut-off VM on its own host. Additive: an older agent answers an unknown command type with UNSUPPORTED. |
| `v0.8.0` | `DeleteVmCommand.remove_snapshot_files` (4): also delete the files the VM's snapshots left (overlays, base images of the deleted disks, memory files). The agent now reverts to and deletes external snapshots itself (shut-off VM; comments of `RevertSnapshotCommand` and `DeleteSnapshotCommand` say how). Additive: an older agent ignores the field. |
| `v0.9.0` | `ChangeVmSettingsCommand` (`change_vm_settings`): rename, memory, vCPUs, firmware, secure boot and boot order of an existing VM. New message, additive. |
| `v0.10.0` | `ChangeVmSettingsCommand.tuning` (`VmSpec.Tuning`): replace a VM's tuning (pinning, topology, NUMA, huge pages, locked memory, balloon, cache passthrough, vhostmd). New field, additive. |
| `v0.11.0` | `VmSpec.host_devices` (13, message `VmSpec.HostDevice`: a PCI address): host PCI devices given to a new VM through VFIO (`<hostdev managed='yes'>`), a whole IOMMU group at a time. New field, but **not safe to ignore**: an older agent would create the VM without the devices, so the server only sends it to agents that support it (svmm-agent 0.6.0 and later). |
| `v0.12.0` | `ChangeVmSettingsCommand.device_boot_order` (9): the boot order of single disks and interfaces (older agents refuse a VM whose order is set on its devices, and ignore this field, so the server only sends it to agents that support it). `HostResources.StoragePool.outside_pool_roots` (13): true when the pool's directory is outside the roots the agent allows for pools it creates, so an operator can see pools defined with `virsh`. Safe to ignore: an older agent never sets it (false means unknown). |
| `v0.13.0` | `HostResources.default_route` (6): the host's IPv4 default route (gateway, interface) and whether the kernel has resolved the next hop (`gateway_resolved`). Nothing is sent to test the internet. Safe to ignore: an older agent never sends it (absent means unknown). |
| `v0.14.0` | `HostUsage` (`io.svmm.agent.host_usage.v1`): CPU and memory use of the whole host, every 10 s. New message, additive: an older server logs the event and drops it, so upgrade the server first. Also `Registration.proto_version` (8: the svmm-proto release the agent was built with) and `supported_commands` (9: the command event types it carries out), and the server message `ConnectionState` (`io.svmm.server.connection_state.v1`: pending, approved or rejected, with versions and the key fingerprint). All additive. |

Adding a field or a message is a minor release; nothing already released changes meaning. The
CI pins `protoc` (37.0) because the generated headers record its version; regenerating with
another `protoc` changes every file, so do that on purpose and in its own change.
