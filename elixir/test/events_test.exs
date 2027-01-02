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

  alias Svmm.Agent.V1.{HostHardware, NetworkInterface, Registration, Vm, VmSyncComplete}

  defp wire(ev), do: ev |> CloudEvent.encode() |> CloudEvent.decode()

  test "registration round-trips" do
    reg = %Registration{
      connection_type: :CONNECTION_TYPE_SESSION,
      user: "alice",
      agent_version: "0.2.0",
      host: %HostHardware{
        uuid: "host-1",
        hostname: "kvm1",
        cpu_count: 16,
        memory_bytes: 64 * 1024 * 1024 * 1024,
        nics: [%NetworkInterface{name: "eno1", link_up: true, addresses: ["10.0.0.2/24"]}]
      }
    }

    ev = Events.new_registration("svmm-agent/a", reg)
    assert ev.type == Events.type_registration()
    assert {:ok, ^reg} = ev |> wire() |> Events.parse_registration()
  end

  test "vm round-trips and sets the subject" do
    vm = %Vm{change: :CHANGE_ADDED, uuid: "vm-1", name: "web", state: :STATE_RUNNING, xml: "<d/>"}
    ev = Events.new_vm("svmm-agent/a", vm)

    assert %{attr: {:ce_string, "vm-1"}} = ev.attributes["subject"]
    assert {:ok, ^vm} = ev |> wire() |> Events.parse_vm()
  end

  test "vm_sync_complete round-trips" do
    ev = Events.new_vm_sync_complete("svmm-agent/a", ["a", "b"])

    assert {:ok, %VmSyncComplete{vm_uuids: ["a", "b"]}} =
             ev |> wire() |> Events.parse_vm_sync_complete()
  end

  test "vm_usage round-trips" do
    sample = %Svmm.Agent.V1.VmUsage.Sample{
      vm_uuid: "a",
      vcpus: 2,
      cpu_time_ns: 7,
      memory_used_known: true
    }

    ev = Events.new_vm_usage("svmm-agent/a", [sample])

    assert {:ok, %{samples: [%{vm_uuid: "a", cpu_time_ns: 7}]}} =
             ev |> wire() |> Events.parse_vm_usage()

    assert {:error, {:unexpected_type, "x"}} = Events.parse_vm_usage(%CloudEvent{type: "x"})
  end

  test "host_usage round-trips" do
    usage = %Svmm.Agent.V1.HostUsage{cpu_total_ns: 9, cpu_idle_ns: 4, memory_available_bytes: 7}
    ev = Events.new_host_usage("svmm-agent/a", usage)

    assert {:ok, %{cpu_total_ns: 9, cpu_idle_ns: 4, memory_available_bytes: 7}} =
             ev |> wire() |> Events.parse_host_usage()

    assert {:error, {:unexpected_type, "x"}} = Events.parse_host_usage(%CloudEvent{type: "x"})
  end

  test "host_resources round-trips" do
    res = %Svmm.Agent.V1.HostResources{
      networks: [%Svmm.Agent.V1.HostResources.Network{name: "default", active: true}],
      pools: [%Svmm.Agent.V1.HostResources.StoragePool{name: "images", capacity_bytes: 9}]
    }

    ev = Events.new_host_resources("svmm-agent/a", res)

    assert {:ok, %{networks: [%{name: "default"}], pools: [%{capacity_bytes: 9}]}} =
             ev |> wire() |> Events.parse_host_resources()

    assert {:error, {:unexpected_type, "x"}} = Events.parse_host_resources(%CloudEvent{type: "x"})
  end

  test "disk, filesystem and volume commands round-trip" do
    disk = %Svmm.Agent.V1.ChangeDiskCommand{
      vm_uuid: "u",
      op: :OP_ADD,
      pool: "p",
      size_bytes: 5,
      readonly: true
    }

    fs = %Svmm.Agent.V1.ChangeFilesystemCommand{
      vm_uuid: "u",
      op: :OP_ADD,
      source_dir: "/srv",
      target: "t"
    }

    vol = %Svmm.Agent.V1.ChangeVolumeCommand{
      op: :OP_RESIZE,
      pool: "p",
      name: "n",
      capacity_bytes: 9
    }

    assert {:ok, %{size_bytes: 5, readonly: true}} =
             "id1" |> Events.new_change_disk(disk) |> wire() |> Events.parse_change_disk()

    assert {:ok, %{target: "t"}} =
             "id2"
             |> Events.new_change_filesystem(fs)
             |> wire()
             |> Events.parse_change_filesystem()

    assert {:ok, %{capacity_bytes: 9}} =
             "id3" |> Events.new_change_volume(vol) |> wire() |> Events.parse_change_volume()

    for parse <- [
          &Events.parse_change_disk/1,
          &Events.parse_change_filesystem/1,
          &Events.parse_change_volume/1
        ] do
      assert {:error, {:unexpected_type, "x"}} = parse.(%CloudEvent{type: "x"})
    end
  end

  test "delete_vm can ask for the snapshot files" do
    cmd = %Svmm.Agent.V1.DeleteVmCommand{
      vm_uuid: "u",
      remove_paths: ["/a"],
      remove_snapshot_files: true
    }

    assert {:ok, %{vm_uuid: "u", remove_snapshot_files: true, remove_paths: ["/a"]}} =
             "id1" |> Events.new_delete_vm_with(cmd) |> wire() |> Events.parse_delete_vm()
  end

  test "clone_vm round trip" do
    cmd = %Svmm.Agent.V1.CloneVmCommand{source_uuid: "u1", name: "copy", uuid: "u2", pool: "fast"}

    assert {:ok, %{source_uuid: "u1", name: "copy", uuid: "u2", pool: "fast"}} =
             "id1" |> Events.new_clone_vm(cmd) |> wire() |> Events.parse_clone_vm()

    assert {:error, {:unexpected_type, "x"}} = Events.parse_clone_vm(%CloudEvent{type: "x"})
  end

  test "host_resources carries devices and interfaces" do
    res = %Svmm.Agent.V1.HostResources{
      devices: [%Svmm.Agent.V1.HostResources.NodeDevice{address: "0000:01:00.0", iommu_group: 14}],
      interfaces: [
        %Svmm.Agent.V1.HostResources.HostInterface{name: "br0", kind: "bridge", mtu: 1500}
      ]
    }

    assert {:ok, %{devices: [%{iommu_group: 14}], interfaces: [%{kind: "bridge"}]}} =
             "svmm-agent/a"
             |> Events.new_host_resources(res)
             |> wire()
             |> Events.parse_host_resources()
  end

  test "connection_state round-trips and the registration carries the proto version" do
    fp = "sha256:" <> String.duplicate("ab", 32)

    ev =
      Events.new_connection_state("svmm-server", %Svmm.Agent.V1.ConnectionState{
        state: :STATE_PENDING,
        message: "waiting for an administrator to approve this host",
        server_version: "0.10.0",
        server_proto_version: Events.proto_version(),
        agent_key_fingerprint: fp
      })

    assert ev.type == "io.svmm.server.connection_state.v1"
    assert ev.source == "svmm-server"

    assert {:ok,
            %{state: :STATE_PENDING, agent_key_fingerprint: ^fp, server_proto_version: "0.14.0"}} =
             ev |> wire() |> Events.parse_connection_state()

    assert {:error, {:unexpected_type, "x"}} =
             Events.parse_connection_state(%CloudEvent{type: "x"})

    reg =
      Events.new_registration("svmm-agent/a", %Svmm.Agent.V1.Registration{
        agent_version: "0.10.0",
        proto_version: "0.14.0",
        supported_commands: ["io.svmm.command.start_vm.v1", "io.svmm.command.clone_vm.v1"]
      })

    assert {:ok,
            %{proto_version: "0.14.0", supported_commands: [_, "io.svmm.command.clone_vm.v1"]}} =
             reg |> wire() |> Events.parse_registration()
  end

  test "goodbye and vm_snapshots round-trip" do
    ev =
      Events.new_goodbye("svmm-agent/a", %Svmm.Agent.V1.Goodbye{
        reason: :REASON_REBOOT,
        expected_seconds: 120
      })

    assert {:ok, %{reason: :REASON_REBOOT, expected_seconds: 120}} =
             ev |> wire() |> Events.parse_goodbye()

    assert {:error, {:unexpected_type, "x"}} = Events.parse_goodbye(%CloudEvent{type: "x"})

    snaps = %Svmm.Agent.V1.VmSnapshots{
      vm_uuid: "u",
      snapshots: [
        %Svmm.Agent.V1.VmSnapshots.Snapshot{name: "s1", current: true, kind: "internal"}
      ]
    }

    ev = Events.new_vm_snapshots("svmm-agent/a", snaps)
    assert %{"subject" => %{attr: {:ce_string, "u"}}} = ev.attributes

    assert {:ok, %{snapshots: [%{name: "s1", current: true}]}} =
             ev |> wire() |> Events.parse_vm_snapshots()

    assert {:error, {:unexpected_type, "x"}} = Events.parse_vm_snapshots(%CloudEvent{type: "x"})
  end

  test "vm_addresses round-trips" do
    res = %Svmm.Agent.V1.VmAddresses{
      vms: [
        %Svmm.Agent.V1.VmAddresses.Vm{
          vm_uuid: "u",
          interfaces: [
            %Svmm.Agent.V1.VmAddresses.Interface{
              mac: "52:54:00:00:00:01",
              addresses: [
                %Svmm.Agent.V1.VmAddresses.Address{
                  ip: "192.168.122.5",
                  prefix: 24,
                  source: "lease"
                }
              ]
            }
          ]
        }
      ]
    }

    ev = Events.new_vm_addresses("svmm-agent/a", res)

    assert {:ok,
            %{vms: [%{interfaces: [%{addresses: [%{ip: "192.168.122.5", source: "lease"}]}]}]}} =
             ev |> wire() |> Events.parse_vm_addresses()

    assert {:error, {:unexpected_type, "x"}} = Events.parse_vm_addresses(%CloudEvent{type: "x"})
  end

  test "parsers reject other types and missing data" do
    other = %CloudEvent{type: "x"}
    assert {:error, {:unexpected_type, "x"}} = Events.parse_registration(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_vm(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_vm_sync_complete(other)
    assert {:error, :no_proto_data} = Events.parse_vm(%CloudEvent{type: Events.type_vm()})
  end

  alias Svmm.Agent.V1.CommandProgress
  alias Svmm.Agent.V1.CommandResult

  test "commands round-trip and use the caller's id" do
    for {ev, parser} <- [
          {Events.new_ping("c1", "hi"), &Events.parse_ping/1},
          {Events.new_start_vm("c1", "vm-1"), &Events.parse_start_vm/1},
          {Events.new_stop_vm("c1", "vm-1", true), &Events.parse_stop_vm/1},
          {Events.new_reboot_vm("c1", "vm-1"), &Events.parse_reboot_vm/1},
          {Events.new_pause_vm("c1", "vm-1"), &Events.parse_pause_vm/1},
          {Events.new_resume_vm("c1", "vm-1"), &Events.parse_resume_vm/1},
          {Events.new_open_console("c1", "vm-1", "key"), &Events.parse_open_console/1},
          {Events.new_full_refresh("c1"), &Events.parse_full_refresh/1}
        ] do
      assert ev.id == "c1"
      assert ev.source == "svmm-server"
      assert {:ok, _payload} = ev |> wire() |> parser.()
    end

    assert {:ok, %{echo: "hi"}} = "c1" |> Events.new_ping("hi") |> wire() |> Events.parse_ping()

    assert {:ok, %{vm_uuid: "vm-1", force: true}} =
             "c1" |> Events.new_stop_vm("vm-1", true) |> wire() |> Events.parse_stop_vm()
  end

  test "open_console carries the VM, kind and session key" do
    assert {:ok, %{vm_uuid: "vm-1", kind: :KIND_VNC, session_key: "key"}} =
             "c1"
             |> Events.new_open_console("vm-1", "key")
             |> wire()
             |> Events.parse_open_console()
  end

  test "open_console can ask for the serial console" do
    assert {:ok, %{kind: :KIND_SERIAL}} =
             "c1"
             |> Events.new_open_console("vm-1", "key", :serial)
             |> wire()
             |> Events.parse_open_console()
  end

  test "define_vm and create_vm carry their payload" do
    assert {:ok, %{xml: "<domain/>", start: true}} =
             "c1" |> Events.new_define_vm("<domain/>", true) |> wire() |> Events.parse_define_vm()

    spec = %Svmm.Agent.V1.VmSpec{
      name: "web1",
      memory_bytes: 1_073_741_824,
      vcpus: 2,
      firmware: :FIRMWARE_UEFI,
      disk: %Svmm.Agent.V1.VmSpec.Disk{kind: :KIND_NEW_QCOW2, size_bytes: 10_737_418_240},
      source: %Svmm.Agent.V1.VmSpec.InstallSource{kind: :KIND_ISO, path: "/isos/a.iso"},
      vnc: true
    }

    assert {:ok, %{start: false, spec: %{name: "web1", vcpus: 2, vnc: true} = got}} =
             "c1" |> Events.new_create_vm(spec, false) |> wire() |> Events.parse_create_vm()

    assert got.disk.kind == :KIND_NEW_QCOW2
    assert got.source.path == "/isos/a.iso"
  end

  test "create_network and network_action carry their payload" do
    cmd = %Svmm.Agent.V1.CreateNetworkCommand{
      name: "lab",
      mode: :MODE_NAT,
      address: "192.168.150.1/24",
      dhcp: true,
      autostart: true
    }

    assert {:ok, %{name: "lab", mode: :MODE_NAT, dhcp: true, autostart: true, start: false}} =
             "c1" |> Events.new_create_network(cmd) |> wire() |> Events.parse_create_network()

    assert {:ok, %{name: "lab", action: :ACTION_STOP}} =
             "c2"
             |> Events.new_network_action("lab", :ACTION_STOP)
             |> wire()
             |> Events.parse_network_action()

    assert {:error, {:unexpected_type, _}} =
             "c3"
             |> Events.new_network_action("lab", :ACTION_STOP)
             |> wire()
             |> Events.parse_create_network()
  end

  test "pool and interface commands carry their payload" do
    cp = %Svmm.Agent.V1.CreatePoolCommand{name: "p", type: :TYPE_DIR, target_path: "/srv/p"}

    assert {:ok, %{name: "p", type: :TYPE_DIR, target_path: "/srv/p"}} =
             "c1" |> Events.new_create_pool(cp) |> wire() |> Events.parse_create_pool()

    assert {:ok, %{name: "p", action: :ACTION_DELETE, delete_volumes: true}} =
             "c2"
             |> Events.new_pool_action("p", :ACTION_DELETE, true)
             |> wire()
             |> Events.parse_pool_action()

    ci = %Svmm.Agent.V1.ChangeInterfaceCommand{
      vm_uuid: "u1",
      op: :OP_ADD,
      mac: "52:54:00:00:00:01"
    }

    assert {:ok, %{vm_uuid: "u1", op: :OP_ADD}} =
             "c3" |> Events.new_change_interface(ci) |> wire() |> Events.parse_change_interface()

    assert {:error, {:unexpected_type, _}} =
             "c4" |> Events.new_change_interface(ci) |> wire() |> Events.parse_create_pool()
  end

  test "command result carries the correlation id" do
    result = %CommandResult{
      status: :STATUS_ERROR,
      error_code: :ERROR_CODE_NOT_FOUND,
      message: "no such vm",
      data: %{"k" => "v"}
    }

    ev = Events.new_command_result("svmm-agent/a", "cmd-123", result)
    assert Events.correlation_id(ev) == "cmd-123"
    assert {:ok, ^result} = ev |> wire() |> Events.parse_command_result()
    assert ev |> wire() |> Events.correlation_id() == "cmd-123"
    assert Events.correlation_id(%CloudEvent{}) == nil
  end

  test "command progress carries the correlation id and a percent that can be unset" do
    progress = %CommandProgress{
      step: "copying",
      message: "disk 1 of 2",
      percent: 40,
      bytes_done: 4_294_967_296,
      bytes_total: 10_737_418_240,
      step_index: 1,
      step_count: 2
    }

    ev = Events.new_command_progress("svmm-agent/a", "cmd-9", progress)
    assert Events.correlation_id(ev) == "cmd-9"
    assert ev.type == Events.type_command_progress()
    assert {:ok, ^progress} = ev |> wire() |> Events.parse_command_progress()

    unknown = %CommandProgress{step: "waiting"}

    assert {:ok, %CommandProgress{percent: nil}} =
             "svmm-agent/a"
             |> Events.new_command_progress("cmd-9", unknown)
             |> wire()
             |> Events.parse_command_progress()

    assert {:error, {:unexpected_type, "x"}} =
             Events.parse_command_progress(%CloudEvent{type: "x"})
  end

  test "command parsers reject other types" do
    other = %CloudEvent{type: "x"}
    assert {:error, {:unexpected_type, "x"}} = Events.parse_ping(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_start_vm(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_stop_vm(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_reboot_vm(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_pause_vm(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_resume_vm(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_open_console(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_define_vm(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_create_vm(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_full_refresh(other)
    assert {:error, {:unexpected_type, "x"}} = Events.parse_command_result(other)
  end

  test "type accessors" do
    assert Events.type_ping() == "io.svmm.command.ping.v1"
    assert Events.type_start_vm() == "io.svmm.command.start_vm.v1"
    assert Events.type_stop_vm() == "io.svmm.command.stop_vm.v1"
    assert Events.type_reboot_vm() == "io.svmm.command.reboot_vm.v1"
    assert Events.type_pause_vm() == "io.svmm.command.pause_vm.v1"
    assert Events.type_resume_vm() == "io.svmm.command.resume_vm.v1"
    assert Events.type_full_refresh() == "io.svmm.command.full_refresh.v1"
    assert Events.type_command_result() == "io.svmm.command.result.v1"
  end

  test "volume and media commands and the pool volumes report" do
    assert {:ok, %{pool: "images"}} =
             "c1" |> Events.new_list_volumes("images") |> Events.parse_list_volumes()

    assert {:ok, %{pool: "images", name: "a"}} =
             "c1" |> Events.new_delete_volume("images", "a") |> Events.parse_delete_volume()

    assert {:ok, %{vm_uuid: "u", target: "sda", path: ""}} =
             "c1" |> Events.new_change_media("u", "sda", "") |> Events.parse_change_media()

    report = %Svmm.Agent.V1.PoolVolumes{pool: "images", truncated: true}

    assert {:ok, %{pool: "images", truncated: true}} =
             "svmm-agent/a1" |> Events.new_pool_volumes(report) |> Events.parse_pool_volumes()

    assert {:error, _} = "c1" |> Events.new_list_volumes("images") |> Events.parse_change_media()
  end

  test "autostart and snapshot commands round-trip" do
    alias Svmm.Agent.V1

    assert {:ok, %{vm_uuid: "u", autostart: true}} =
             "c1"
             |> Events.new_set_autostart(%V1.SetAutostartCommand{vm_uuid: "u", autostart: true})
             |> wire()
             |> Events.parse_set_autostart()

    assert {:ok, %{require_shutoff: true, remove_nvram: true, remove_snapshot_metadata: true}} =
             "c2"
             |> Events.new_undefine_vm(%V1.UndefineVmCommand{
               vm_uuid: "u",
               require_shutoff: true,
               remove_nvram: true,
               remove_snapshot_metadata: true
             })
             |> wire()
             |> Events.parse_undefine_vm()

    assert {:ok, %{kind: :KIND_EXTERNAL, memory: true, quiesce: true}} =
             "c3"
             |> Events.new_create_snapshot(%V1.CreateSnapshotCommand{
               vm_uuid: "u",
               name: "s",
               kind: :KIND_EXTERNAL,
               memory: true,
               quiesce: true
             })
             |> wire()
             |> Events.parse_create_snapshot()

    assert {:ok, %{start: true, force: true}} =
             "c4"
             |> Events.new_revert_snapshot(%V1.RevertSnapshotCommand{
               vm_uuid: "u",
               name: "s",
               start: true,
               force: true
             })
             |> wire()
             |> Events.parse_revert_snapshot()

    assert {:ok, %{with_children: true, metadata_only: true}} =
             "c5"
             |> Events.new_delete_snapshot(%V1.DeleteSnapshotCommand{
               vm_uuid: "u",
               name: "s",
               with_children: true,
               metadata_only: true
             })
             |> wire()
             |> Events.parse_delete_snapshot()

    for parse <- [
          &Events.parse_set_autostart/1,
          &Events.parse_undefine_vm/1,
          &Events.parse_create_snapshot/1,
          &Events.parse_revert_snapshot/1,
          &Events.parse_delete_snapshot/1
        ] do
      assert {:error, {:unexpected_type, "x"}} = parse.(%CloudEvent{type: "x"})
    end
  end

  test "change_vm_settings keeps unset fields unset" do
    alias Svmm.Agent.V1

    cmd = %V1.ChangeVmSettingsCommand{
      vm_uuid: "u",
      name: "renamed",
      memory_bytes: 2_147_483_648,
      boot_order: %V1.ChangeVmSettingsCommand.BootOrder{devices: ["cdrom", "hd"]},
      tuning: %V1.VmSpec.Tuning{hugepage_kib: 1_048_576, vhostmd: true}
    }

    assert {:ok, parsed} =
             "c1"
             |> Events.new_change_vm_settings(cmd)
             |> wire()
             |> Events.parse_change_vm_settings()

    assert parsed.name == "renamed" and parsed.memory_bytes == 2_147_483_648
    assert parsed.vcpus == nil and parsed.firmware == nil and parsed.secure_boot == nil
    assert parsed.boot_order.devices == ["cdrom", "hd"]
    assert parsed.tuning.hugepage_kib == 1_048_576 and parsed.tuning.vhostmd

    other = "c2" |> Events.new_set_autostart(%V1.SetAutostartCommand{vm_uuid: "u"}) |> wire()
    assert {:error, _} = Events.parse_change_vm_settings(other)
  end
end
