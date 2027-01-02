defmodule SvmmProto.Events do
  @moduledoc """
  Builds and parses the CloudEvents carried on the SVMM agent stream.

  Hand-written; the protobuf modules live in `lib/generated`.
  """

  alias Io.Cloudevents.V1.CloudEvent

  alias Svmm.Agent.V1.{
    CommandProgress,
    CommandResult,
    FullRefreshCommand,
    Heartbeat,
    CreateVmCommand,
    CreateNetworkCommand,
    ChangeMediaCommand,
    CloneVmCommand,
    DeleteVmCommand,
    DeleteVolumeCommand,
    ListVolumesCommand,
    PoolVolumes,
    NetworkActionCommand,
    CreatePoolCommand,
    PoolActionCommand,
    ChangeInterfaceCommand,
    ChangeDiskCommand,
    DeleteSnapshotCommand,
    RevertSnapshotCommand,
    CreateSnapshotCommand,
    UndefineVmCommand,
    SetAutostartCommand,
    ChangeVmSettingsCommand,
    ChangeFilesystemCommand,
    ChangeVolumeCommand,
    DefineVmCommand,
    OpenConsoleCommand,
    PauseVmCommand,
    PingCommand,
    RebootVmCommand,
    ResumeVmCommand,
    Registration,
    StartVmCommand,
    StopVmCommand,
    Vm,
    VmSyncComplete,
    VmUsage,
    VmAddresses,
    Goodbye,
    ConnectionState,
    VmSnapshots,
    HostResources,
    HostUsage
  }

  @spec_version "1.0"
  @type_heartbeat "io.svmm.agent.heartbeat.v1"
  @type_registration "io.svmm.agent.registration.v1"
  @type_vm "io.svmm.agent.vm.v1"
  @type_vm_sync_complete "io.svmm.agent.vm_sync_complete.v1"
  @type_vm_usage "io.svmm.agent.vm_usage.v1"
  @type_host_usage "io.svmm.agent.host_usage.v1"
  @type_host_resources "io.svmm.agent.host_resources.v1"
  @type_vm_addresses "io.svmm.agent.vm_addresses.v1"
  @type_goodbye "io.svmm.agent.goodbye.v1"
  @type_connection_state "io.svmm.server.connection_state.v1"
  @type_vm_snapshots "io.svmm.agent.vm_snapshots.v1"
  @type_ping "io.svmm.command.ping.v1"
  @type_start_vm "io.svmm.command.start_vm.v1"
  @type_stop_vm "io.svmm.command.stop_vm.v1"
  @type_full_refresh "io.svmm.command.full_refresh.v1"
  @type_reboot_vm "io.svmm.command.reboot_vm.v1"
  @type_pause_vm "io.svmm.command.pause_vm.v1"
  @type_resume_vm "io.svmm.command.resume_vm.v1"
  @type_open_console "io.svmm.command.open_console.v1"
  @type_define_vm "io.svmm.command.define_vm.v1"
  @type_create_vm "io.svmm.command.create_vm.v1"
  @type_create_network "io.svmm.command.create_network.v1"
  @type_network_action "io.svmm.command.network_action.v1"
  @type_delete_vm "io.svmm.command.delete_vm.v1"
  @type_clone_vm "io.svmm.command.clone_vm.v1"
  @type_list_volumes "io.svmm.command.list_volumes.v1"
  @type_delete_volume "io.svmm.command.delete_volume.v1"
  @type_change_media "io.svmm.command.change_media.v1"
  @type_create_pool "io.svmm.command.create_pool.v1"
  @type_pool_action "io.svmm.command.pool_action.v1"
  @type_change_interface "io.svmm.command.change_interface.v1"
  @type_change_disk "io.svmm.command.change_disk.v1"
  @type_delete_snapshot "io.svmm.command.delete_snapshot.v1"
  @type_revert_snapshot "io.svmm.command.revert_snapshot.v1"
  @type_create_snapshot "io.svmm.command.create_snapshot.v1"
  @type_undefine_vm "io.svmm.command.undefine_vm.v1"
  @type_set_autostart "io.svmm.command.set_autostart.v1"
  @type_change_vm_settings "io.svmm.command.change_vm_settings.v1"
  @type_change_filesystem "io.svmm.command.change_filesystem.v1"
  @type_change_volume "io.svmm.command.change_volume.v1"
  @type_pool_volumes "io.svmm.agent.pool_volumes.v1"
  @type_command_result "io.svmm.command.result.v1"
  @type_command_progress "io.svmm.command.progress.v1"
  @server_source "svmm-server"

  @doc "CloudEvents spec version used on the wire."
  @spec spec_version() :: String.t()
  def spec_version, do: @spec_version

  @doc "Event type of a heartbeat."
  @spec type_heartbeat() :: String.t()
  def type_heartbeat, do: @type_heartbeat

  @doc "Event type of a registration."
  @spec type_registration() :: String.t()
  def type_registration, do: @type_registration

  @doc "Event type of a VM change."
  @spec type_vm() :: String.t()
  def type_vm, do: @type_vm

  @doc "Event type that ends a full VM refresh."
  @spec type_vm_sync_complete() :: String.t()
  def type_vm_sync_complete, do: @type_vm_sync_complete

  @spec type_vm_usage() :: String.t()
  def type_vm_usage, do: @type_vm_usage

  @spec type_host_usage() :: String.t()
  def type_host_usage, do: @type_host_usage

  @spec type_host_resources() :: String.t()
  def type_host_resources, do: @type_host_resources

  @spec type_vm_addresses() :: String.t()
  def type_vm_addresses, do: @type_vm_addresses

  @spec type_goodbye() :: String.t()
  def type_goodbye, do: @type_goodbye

  @spec type_vm_snapshots() :: String.t()
  def type_vm_snapshots, do: @type_vm_snapshots

  @doc "Builds a heartbeat CloudEvent. `source` is `svmm-agent/<agent-id>` for agents."
  @spec new_heartbeat(String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_heartbeat(source, agent_version, %DateTime{} = now \\ DateTime.utc_now()) do
    new_event(
      source,
      @type_heartbeat,
      %Heartbeat{sent_at: to_timestamp(now), agent_version: agent_version},
      now
    )
  end

  @doc "Extracts the heartbeat payload, checking the event type."
  @spec parse_heartbeat(CloudEvent.t()) :: {:ok, Heartbeat.t()} | {:error, term()}
  def parse_heartbeat(ev), do: parse(ev, @type_heartbeat, Heartbeat)

  @doc "Builds a registration CloudEvent from a `Svmm.Agent.V1.Registration` struct."
  @spec new_registration(String.t(), Registration.t(), DateTime.t()) :: CloudEvent.t()
  def new_registration(source, %Registration{} = reg, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(source, @type_registration, reg, now)

  @doc "Extracts the registration payload, checking the event type."
  @spec parse_registration(CloudEvent.t()) :: {:ok, Registration.t()} | {:error, term()}
  def parse_registration(ev), do: parse(ev, @type_registration, Registration)

  @doc "Builds a VM CloudEvent. The VM UUID is also set as the CloudEvent subject."
  @spec new_vm(String.t(), Vm.t(), DateTime.t()) :: CloudEvent.t()
  def new_vm(source, %Vm{} = vm, %DateTime{} = now \\ DateTime.utc_now()) do
    ev = new_event(source, @type_vm, vm, now)

    %{
      ev
      | attributes:
          Map.put(ev.attributes, "subject", %CloudEvent.CloudEventAttributeValue{
            attr: {:ce_string, vm.uuid}
          })
    }
  end

  @doc "Extracts the VM payload, checking the event type."
  @spec parse_vm(CloudEvent.t()) :: {:ok, Vm.t()} | {:error, term()}
  def parse_vm(ev), do: parse(ev, @type_vm, Vm)

  @doc "Builds the event that ends a full VM refresh."
  @spec new_vm_sync_complete(String.t(), [String.t()], DateTime.t()) :: CloudEvent.t()
  def new_vm_sync_complete(source, vm_uuids, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(source, @type_vm_sync_complete, %VmSyncComplete{vm_uuids: vm_uuids}, now)

  @doc "Extracts the sync-complete payload, checking the event type."
  @spec parse_vm_sync_complete(CloudEvent.t()) :: {:ok, VmSyncComplete.t()} | {:error, term()}
  def parse_vm_sync_complete(ev), do: parse(ev, @type_vm_sync_complete, VmSyncComplete)

  @doc "Builds the periodic usage report from a list of `Svmm.Agent.V1.VmUsage.Sample`."
  @spec new_vm_usage(String.t(), [struct()], DateTime.t()) :: CloudEvent.t()
  def new_vm_usage(source, samples, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(source, @type_vm_usage, %VmUsage{samples: samples}, now)

  @doc "Extracts the usage payload, checking the event type."
  @spec parse_vm_usage(CloudEvent.t()) :: {:ok, VmUsage.t()} | {:error, term()}
  def parse_vm_usage(ev), do: parse(ev, @type_vm_usage, VmUsage)

  @doc "Builds the report of what the whole host uses from a `Svmm.Agent.V1.HostUsage`."
  @spec new_host_usage(String.t(), struct(), DateTime.t()) :: CloudEvent.t()
  def new_host_usage(source, %HostUsage{} = usage, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(source, @type_host_usage, usage, now)

  @doc "Extracts the host usage payload, checking the event type."
  @spec parse_host_usage(CloudEvent.t()) :: {:ok, HostUsage.t()} | {:error, term()}
  def parse_host_usage(ev), do: parse(ev, @type_host_usage, HostUsage)

  @doc "Builds the report of virtual networks and storage pools from a `Svmm.Agent.V1.HostResources`."
  @spec new_host_resources(String.t(), struct(), DateTime.t()) :: CloudEvent.t()
  def new_host_resources(source, %HostResources{} = res, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(source, @type_host_resources, res, now)

  @doc "Extracts the host resources payload, checking the event type."
  @spec parse_host_resources(CloudEvent.t()) :: {:ok, HostResources.t()} | {:error, term()}
  def parse_host_resources(ev), do: parse(ev, @type_host_resources, HostResources)

  @doc "Builds the report of the IP addresses of the running VMs from a `Svmm.Agent.V1.VmAddresses`."
  @spec new_vm_addresses(String.t(), struct(), DateTime.t()) :: CloudEvent.t()
  def new_vm_addresses(source, %VmAddresses{} = res, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(source, @type_vm_addresses, res, now)

  @doc "Extracts the VM addresses payload, checking the event type."
  @spec parse_vm_addresses(CloudEvent.t()) :: {:ok, VmAddresses.t()} | {:error, term()}
  def parse_vm_addresses(ev), do: parse(ev, @type_vm_addresses, VmAddresses)

  @doc "Builds the announcement that the agent closes the stream on purpose."
  @spec new_goodbye(String.t(), struct(), DateTime.t()) :: CloudEvent.t()
  def new_goodbye(source, %Goodbye{} = g, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(source, @type_goodbye, g, now)

  @doc "Extracts the goodbye payload."
  @spec parse_goodbye(CloudEvent.t()) :: {:ok, Goodbye.t()} | {:error, term()}
  def parse_goodbye(ev), do: parse(ev, @type_goodbye, Goodbye)

  @doc """
  Builds the message with which the server tells an agent where it stands (pending, approved,
  rejected). The source is the server's, `"svmm-server"`.
  """
  @spec new_connection_state(String.t(), struct(), DateTime.t()) :: CloudEvent.t()
  def new_connection_state(
        source,
        %ConnectionState{} = s,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(source, @type_connection_state, s, now)

  @doc "Extracts the connection state payload."
  @spec parse_connection_state(CloudEvent.t()) :: {:ok, ConnectionState.t()} | {:error, term()}
  def parse_connection_state(ev), do: parse(ev, @type_connection_state, ConnectionState)

  @doc """
  The svmm-proto release this package is, for example `"0.14.0"` (no "v"), as
  `Registration.proto_version` and `ConnectionState.server_proto_version` carry it. It is the
  version of `mix.exs`, which is set to the release tag by the release flow.
  """
  @spec proto_version() :: String.t()
  def proto_version do
    case Application.spec(:svmm_proto, :vsn) do
      nil -> "devel"
      vsn -> to_string(vsn)
    end
  end

  @doc "Builds the snapshot list of one VM (the VM UUID is the subject)."
  @spec new_vm_snapshots(String.t(), struct(), DateTime.t()) :: CloudEvent.t()
  def new_vm_snapshots(source, %VmSnapshots{} = s, %DateTime{} = now \\ DateTime.utc_now()) do
    ev = new_event(source, @type_vm_snapshots, s, now)

    %{
      ev
      | attributes:
          Map.put(ev.attributes, "subject", %CloudEvent.CloudEventAttributeValue{
            attr: {:ce_string, s.vm_uuid}
          })
    }
  end

  @doc "Extracts the snapshot list payload."
  @spec parse_vm_snapshots(CloudEvent.t()) :: {:ok, VmSnapshots.t()} | {:error, term()}
  def parse_vm_snapshots(ev), do: parse(ev, @type_vm_snapshots, VmSnapshots)

  # --- Commands (server -> agent) and their result (agent -> server) ---

  @doc "Event type of a ping command."
  @spec type_ping() :: String.t()
  def type_ping, do: @type_ping

  @doc "Event type of a start_vm command."
  @spec type_start_vm() :: String.t()
  def type_start_vm, do: @type_start_vm

  @doc "Event type of a stop_vm command."
  @spec type_stop_vm() :: String.t()
  def type_stop_vm, do: @type_stop_vm

  @doc "Event type of a full_refresh command."
  @spec type_full_refresh() :: String.t()
  def type_full_refresh, do: @type_full_refresh

  @doc "Event type of a command result."
  @spec type_command_result() :: String.t()
  def type_command_result, do: @type_command_result

  @spec type_command_progress() :: String.t()
  def type_command_progress, do: @type_command_progress

  @doc """
  Builds a ping command. The command `id` is chosen by the caller (the server
  tracks it) and becomes the CloudEvent id; the agent answers with it as the
  result's correlation id.
  """
  @spec new_ping(String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_ping(id, echo, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_ping, %PingCommand{echo: echo}, now, id: id)

  @doc "Builds a start_vm command with the given command `id`."
  @spec new_start_vm(String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_start_vm(id, vm_uuid, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_start_vm, %StartVmCommand{vm_uuid: vm_uuid}, now, id: id)

  @doc "Builds a stop_vm command with the given command `id`."
  @spec new_stop_vm(String.t(), String.t(), boolean(), DateTime.t()) :: CloudEvent.t()
  def new_stop_vm(id, vm_uuid, force, %DateTime{} = now \\ DateTime.utc_now()),
    do:
      new_event(
        @server_source,
        @type_stop_vm,
        %StopVmCommand{vm_uuid: vm_uuid, force: force},
        now,
        id: id
      )

  @doc "Builds a full_refresh command with the given command `id`."
  @spec new_full_refresh(String.t(), DateTime.t()) :: CloudEvent.t()
  def new_full_refresh(id, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_full_refresh, %FullRefreshCommand{}, now, id: id)

  @doc "Extracts a ping payload, checking the event type."
  @spec parse_ping(CloudEvent.t()) :: {:ok, PingCommand.t()} | {:error, term()}
  def parse_ping(ev), do: parse(ev, @type_ping, PingCommand)

  @doc "Extracts a start_vm payload, checking the event type."
  @spec parse_start_vm(CloudEvent.t()) :: {:ok, StartVmCommand.t()} | {:error, term()}
  def parse_start_vm(ev), do: parse(ev, @type_start_vm, StartVmCommand)

  @doc "Extracts a stop_vm payload, checking the event type."
  @spec parse_stop_vm(CloudEvent.t()) :: {:ok, StopVmCommand.t()} | {:error, term()}
  def parse_stop_vm(ev), do: parse(ev, @type_stop_vm, StopVmCommand)

  @doc "Extracts a full_refresh payload, checking the event type."
  @spec parse_full_refresh(CloudEvent.t()) :: {:ok, FullRefreshCommand.t()} | {:error, term()}
  def parse_full_refresh(ev), do: parse(ev, @type_full_refresh, FullRefreshCommand)

  @doc "Event type of a reboot_vm command."
  @spec type_reboot_vm() :: String.t()
  def type_reboot_vm, do: @type_reboot_vm

  @doc "Builds a reboot_vm command with the given command `id`."
  @spec new_reboot_vm(String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_reboot_vm(id, vm_uuid, %DateTime{} = now \\ DateTime.utc_now()),
    do:
      new_event(@server_source, @type_reboot_vm, %RebootVmCommand{vm_uuid: vm_uuid}, now, id: id)

  @doc "Extracts a reboot_vm payload, checking the event type."
  @spec parse_reboot_vm(CloudEvent.t()) :: {:ok, RebootVmCommand.t()} | {:error, term()}
  def parse_reboot_vm(ev), do: parse(ev, @type_reboot_vm, RebootVmCommand)

  @doc "Event type of a pause_vm command."
  @spec type_pause_vm() :: String.t()
  def type_pause_vm, do: @type_pause_vm

  @doc "Builds a pause_vm command with the given command `id`."
  @spec new_pause_vm(String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_pause_vm(id, vm_uuid, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_pause_vm, %PauseVmCommand{vm_uuid: vm_uuid}, now, id: id)

  @doc "Extracts a pause_vm payload, checking the event type."
  @spec parse_pause_vm(CloudEvent.t()) :: {:ok, PauseVmCommand.t()} | {:error, term()}
  def parse_pause_vm(ev), do: parse(ev, @type_pause_vm, PauseVmCommand)

  @doc "Event type of a resume_vm command."
  @spec type_resume_vm() :: String.t()
  def type_resume_vm, do: @type_resume_vm

  @doc "Builds a resume_vm command with the given command `id`."
  @spec new_resume_vm(String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_resume_vm(id, vm_uuid, %DateTime{} = now \\ DateTime.utc_now()),
    do:
      new_event(@server_source, @type_resume_vm, %ResumeVmCommand{vm_uuid: vm_uuid}, now, id: id)

  @doc "Extracts a resume_vm payload, checking the event type."
  @spec parse_resume_vm(CloudEvent.t()) :: {:ok, ResumeVmCommand.t()} | {:error, term()}
  def parse_resume_vm(ev), do: parse(ev, @type_resume_vm, ResumeVmCommand)

  @doc "Event type of an open_console command."
  @spec type_open_console() :: String.t()
  def type_open_console, do: @type_open_console

  @doc """
  Builds an open_console command with the given command `id` and tunnel `session_key`.
  `kind` is `:vnc` (default) or `:serial`.
  """
  @spec new_open_console(String.t(), String.t(), String.t(), :vnc | :serial, DateTime.t()) ::
          CloudEvent.t()
  def new_open_console(
        id,
        vm_uuid,
        session_key,
        kind \\ :vnc,
        %DateTime{} = now \\ DateTime.utc_now()
      )
      when kind in [:vnc, :serial],
      do:
        new_event(
          @server_source,
          @type_open_console,
          %OpenConsoleCommand{
            vm_uuid: vm_uuid,
            kind: if(kind == :serial, do: :KIND_SERIAL, else: :KIND_VNC),
            session_key: session_key
          },
          now,
          id: id
        )

  @doc "Extracts an open_console payload, checking the event type."
  @spec parse_open_console(CloudEvent.t()) :: {:ok, OpenConsoleCommand.t()} | {:error, term()}
  def parse_open_console(ev), do: parse(ev, @type_open_console, OpenConsoleCommand)

  @doc "Event type of a define_vm command."
  @spec type_define_vm() :: String.t()
  def type_define_vm, do: @type_define_vm

  @doc "Event type of a create_vm command."
  @spec type_create_vm() :: String.t()
  def type_create_vm, do: @type_create_vm

  @doc "Builds a define_vm command with the given command `id`."
  @spec new_define_vm(String.t(), String.t(), boolean(), DateTime.t()) :: CloudEvent.t()
  def new_define_vm(id, xml, start, %DateTime{} = now \\ DateTime.utc_now()),
    do:
      new_event(@server_source, @type_define_vm, %DefineVmCommand{xml: xml, start: start}, now,
        id: id
      )

  @doc "Extracts a define_vm payload, checking the event type."
  @spec parse_define_vm(CloudEvent.t()) :: {:ok, DefineVmCommand.t()} | {:error, term()}
  def parse_define_vm(ev), do: parse(ev, @type_define_vm, DefineVmCommand)

  @doc "Builds a create_vm command with the given command `id` from a `Svmm.Agent.V1.VmSpec`."
  @spec new_create_vm(String.t(), struct(), boolean(), DateTime.t()) :: CloudEvent.t()
  def new_create_vm(
        id,
        %Svmm.Agent.V1.VmSpec{} = spec,
        start,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do:
        new_event(
          @server_source,
          @type_create_vm,
          %CreateVmCommand{spec: spec, start: start},
          now,
          id: id
        )

  @doc "Extracts a create_vm payload, checking the event type."
  @spec parse_create_vm(CloudEvent.t()) :: {:ok, CreateVmCommand.t()} | {:error, term()}
  def parse_create_vm(ev), do: parse(ev, @type_create_vm, CreateVmCommand)

  @doc "Event type of a create_network command."
  @spec type_create_network() :: String.t()
  def type_create_network, do: @type_create_network

  @doc "Event type of a network_action command."
  @spec type_network_action() :: String.t()
  def type_network_action, do: @type_network_action

  @doc "Builds a create_network command with the given command `id`."
  @spec new_create_network(String.t(), CreateNetworkCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_create_network(
        id,
        %CreateNetworkCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_create_network, cmd, now, id: id)

  @doc "Extracts a create_network payload, checking the event type."
  @spec parse_create_network(CloudEvent.t()) ::
          {:ok, CreateNetworkCommand.t()} | {:error, term()}
  def parse_create_network(ev), do: parse(ev, @type_create_network, CreateNetworkCommand)

  @doc "Builds a network_action command (`:ACTION_START`, `:ACTION_STOP`, ...) with the given `id`."
  @spec new_network_action(String.t(), String.t(), atom(), DateTime.t()) :: CloudEvent.t()
  def new_network_action(id, name, action, %DateTime{} = now \\ DateTime.utc_now()),
    do:
      new_event(
        @server_source,
        @type_network_action,
        %NetworkActionCommand{name: name, action: action},
        now,
        id: id
      )

  @doc "Extracts a network_action payload, checking the event type."
  @spec parse_network_action(CloudEvent.t()) ::
          {:ok, NetworkActionCommand.t()} | {:error, term()}
  def parse_network_action(ev), do: parse(ev, @type_network_action, NetworkActionCommand)

  @doc "Event type of a create_pool command."
  @spec type_create_pool() :: String.t()
  def type_create_pool, do: @type_create_pool

  @doc "Builds a create_pool command with the given command `id`."
  @spec new_create_pool(String.t(), CreatePoolCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_create_pool(id, %CreatePoolCommand{} = cmd, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_create_pool, cmd, now, id: id)

  @doc "Extracts a create_pool payload, checking the event type."
  @spec parse_create_pool(CloudEvent.t()) :: {:ok, CreatePoolCommand.t()} | {:error, term()}
  def parse_create_pool(ev), do: parse(ev, @type_create_pool, CreatePoolCommand)

  @doc "Event type of a pool_action command."
  @spec type_pool_action() :: String.t()
  def type_pool_action, do: @type_pool_action

  @doc "Builds a pool_action command (`:ACTION_START`, `:ACTION_DELETE`, ...) with the given `id`."
  @spec new_pool_action(String.t(), String.t(), atom(), boolean(), DateTime.t()) :: CloudEvent.t()
  def new_pool_action(
        id,
        name,
        action,
        delete_volumes \\ false,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do:
        new_event(
          @server_source,
          @type_pool_action,
          %PoolActionCommand{name: name, action: action, delete_volumes: delete_volumes},
          now,
          id: id
        )

  @doc "Extracts a pool_action payload, checking the event type."
  @spec parse_pool_action(CloudEvent.t()) :: {:ok, PoolActionCommand.t()} | {:error, term()}
  def parse_pool_action(ev), do: parse(ev, @type_pool_action, PoolActionCommand)

  @doc "Event type of a change_interface command."
  @spec type_change_interface() :: String.t()
  def type_change_interface, do: @type_change_interface

  @doc "Builds a change_interface command with the given command `id`."
  @spec new_change_interface(String.t(), ChangeInterfaceCommand.t(), DateTime.t()) ::
          CloudEvent.t()
  def new_change_interface(
        id,
        %ChangeInterfaceCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_change_interface, cmd, now, id: id)

  @doc "Extracts a change_interface payload, checking the event type."
  @spec parse_change_interface(CloudEvent.t()) ::
          {:ok, ChangeInterfaceCommand.t()} | {:error, term()}
  def parse_change_interface(ev), do: parse(ev, @type_change_interface, ChangeInterfaceCommand)

  @doc "Event type of a change_disk command."
  @spec type_change_disk() :: String.t()
  def type_change_disk, do: @type_change_disk

  @doc "Builds a change_disk command with the given command `id`."
  @spec new_change_disk(String.t(), ChangeDiskCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_change_disk(id, %ChangeDiskCommand{} = cmd, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_change_disk, cmd, now, id: id)

  @doc "Extracts a change_disk payload, checking the event type."
  @spec parse_change_disk(CloudEvent.t()) :: {:ok, ChangeDiskCommand.t()} | {:error, term()}
  def parse_change_disk(ev), do: parse(ev, @type_change_disk, ChangeDiskCommand)

  @doc "Event type of a set_autostart command."
  @spec type_set_autostart() :: String.t()
  def type_set_autostart, do: @type_set_autostart

  @doc "Builds a set_autostart command with the given command `id`."
  @spec new_set_autostart(String.t(), SetAutostartCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_set_autostart(
        id,
        %SetAutostartCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_set_autostart, cmd, now, id: id)

  @doc "Extracts a set_autostart payload, checking the event type."
  @spec parse_set_autostart(CloudEvent.t()) :: {:ok, SetAutostartCommand.t()} | {:error, term()}
  def parse_set_autostart(ev), do: parse(ev, @type_set_autostart, SetAutostartCommand)

  @doc "Event type of a change_vm_settings command."
  @spec type_change_vm_settings() :: String.t()
  def type_change_vm_settings, do: @type_change_vm_settings

  @doc "Builds a change_vm_settings command with the given command `id`."
  @spec new_change_vm_settings(String.t(), ChangeVmSettingsCommand.t(), DateTime.t()) ::
          CloudEvent.t()
  def new_change_vm_settings(
        id,
        %ChangeVmSettingsCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_change_vm_settings, cmd, now, id: id)

  @doc "Extracts a change_vm_settings payload, checking the event type."
  @spec parse_change_vm_settings(CloudEvent.t()) ::
          {:ok, ChangeVmSettingsCommand.t()} | {:error, term()}
  def parse_change_vm_settings(ev),
    do: parse(ev, @type_change_vm_settings, ChangeVmSettingsCommand)

  @doc "Event type of a undefine_vm command."
  @spec type_undefine_vm() :: String.t()
  def type_undefine_vm, do: @type_undefine_vm

  @doc "Builds a undefine_vm command with the given command `id`."
  @spec new_undefine_vm(String.t(), UndefineVmCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_undefine_vm(id, %UndefineVmCommand{} = cmd, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_undefine_vm, cmd, now, id: id)

  @doc "Extracts a undefine_vm payload, checking the event type."
  @spec parse_undefine_vm(CloudEvent.t()) :: {:ok, UndefineVmCommand.t()} | {:error, term()}
  def parse_undefine_vm(ev), do: parse(ev, @type_undefine_vm, UndefineVmCommand)

  @doc "Event type of a create_snapshot command."
  @spec type_create_snapshot() :: String.t()
  def type_create_snapshot, do: @type_create_snapshot

  @doc "Builds a create_snapshot command with the given command `id`."
  @spec new_create_snapshot(String.t(), CreateSnapshotCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_create_snapshot(
        id,
        %CreateSnapshotCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_create_snapshot, cmd, now, id: id)

  @doc "Extracts a create_snapshot payload, checking the event type."
  @spec parse_create_snapshot(CloudEvent.t()) ::
          {:ok, CreateSnapshotCommand.t()} | {:error, term()}
  def parse_create_snapshot(ev), do: parse(ev, @type_create_snapshot, CreateSnapshotCommand)

  @doc "Event type of a revert_snapshot command."
  @spec type_revert_snapshot() :: String.t()
  def type_revert_snapshot, do: @type_revert_snapshot

  @doc "Builds a revert_snapshot command with the given command `id`."
  @spec new_revert_snapshot(String.t(), RevertSnapshotCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_revert_snapshot(
        id,
        %RevertSnapshotCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_revert_snapshot, cmd, now, id: id)

  @doc "Extracts a revert_snapshot payload, checking the event type."
  @spec parse_revert_snapshot(CloudEvent.t()) ::
          {:ok, RevertSnapshotCommand.t()} | {:error, term()}
  def parse_revert_snapshot(ev), do: parse(ev, @type_revert_snapshot, RevertSnapshotCommand)

  @doc "Event type of a delete_snapshot command."
  @spec type_delete_snapshot() :: String.t()
  def type_delete_snapshot, do: @type_delete_snapshot

  @doc "Builds a delete_snapshot command with the given command `id`."
  @spec new_delete_snapshot(String.t(), DeleteSnapshotCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_delete_snapshot(
        id,
        %DeleteSnapshotCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_delete_snapshot, cmd, now, id: id)

  @doc "Extracts a delete_snapshot payload, checking the event type."
  @spec parse_delete_snapshot(CloudEvent.t()) ::
          {:ok, DeleteSnapshotCommand.t()} | {:error, term()}
  def parse_delete_snapshot(ev), do: parse(ev, @type_delete_snapshot, DeleteSnapshotCommand)

  @doc "Event type of a change_filesystem command."
  @spec type_change_filesystem() :: String.t()
  def type_change_filesystem, do: @type_change_filesystem

  @doc "Builds a change_filesystem command with the given command `id`."
  @spec new_change_filesystem(String.t(), ChangeFilesystemCommand.t(), DateTime.t()) ::
          CloudEvent.t()
  def new_change_filesystem(
        id,
        %ChangeFilesystemCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_change_filesystem, cmd, now, id: id)

  @doc "Extracts a change_filesystem payload, checking the event type."
  @spec parse_change_filesystem(CloudEvent.t()) ::
          {:ok, ChangeFilesystemCommand.t()} | {:error, term()}
  def parse_change_filesystem(ev), do: parse(ev, @type_change_filesystem, ChangeFilesystemCommand)

  @doc "Event type of a change_volume command."
  @spec type_change_volume() :: String.t()
  def type_change_volume, do: @type_change_volume

  @doc "Builds a change_volume command with the given command `id`."
  @spec new_change_volume(String.t(), ChangeVolumeCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_change_volume(
        id,
        %ChangeVolumeCommand{} = cmd,
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do: new_event(@server_source, @type_change_volume, cmd, now, id: id)

  @doc "Extracts a change_volume payload, checking the event type."
  @spec parse_change_volume(CloudEvent.t()) :: {:ok, ChangeVolumeCommand.t()} | {:error, term()}
  def parse_change_volume(ev), do: parse(ev, @type_change_volume, ChangeVolumeCommand)

  @doc "Event type of a delete_vm command."
  @spec type_delete_vm() :: String.t()
  def type_delete_vm, do: @type_delete_vm

  @doc "Builds a delete_vm command with the given `id`."
  @spec new_delete_vm(String.t(), String.t(), boolean(), [String.t()], DateTime.t()) ::
          CloudEvent.t()
  def new_delete_vm(
        id,
        vm_uuid,
        remove_storage,
        remove_paths \\ [],
        %DateTime{} = now \\ DateTime.utc_now()
      ),
      do:
        new_event(
          @server_source,
          @type_delete_vm,
          %DeleteVmCommand{
            vm_uuid: vm_uuid,
            remove_storage: remove_storage,
            remove_paths: remove_paths
          },
          now,
          id: id
        )

  @doc "Builds a delete_vm command from a full `DeleteVmCommand` payload, with the given `id`."
  @spec new_delete_vm_with(String.t(), DeleteVmCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_delete_vm_with(id, %DeleteVmCommand{} = cmd, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_delete_vm, cmd, now, id: id)

  @doc "Extracts a delete_vm payload, checking the event type."
  @spec parse_delete_vm(CloudEvent.t()) :: {:ok, DeleteVmCommand.t()} | {:error, term()}
  def parse_delete_vm(ev), do: parse(ev, @type_delete_vm, DeleteVmCommand)

  @doc "Event type of a clone_vm command."
  @spec type_clone_vm() :: String.t()
  def type_clone_vm, do: @type_clone_vm

  @doc "Builds a clone_vm command with the given `id`."
  @spec new_clone_vm(String.t(), CloneVmCommand.t(), DateTime.t()) :: CloudEvent.t()
  def new_clone_vm(id, %CloneVmCommand{} = cmd, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(@server_source, @type_clone_vm, cmd, now, id: id)

  @doc "Extracts a clone_vm payload, checking the event type."
  @spec parse_clone_vm(CloudEvent.t()) :: {:ok, CloneVmCommand.t()} | {:error, term()}
  def parse_clone_vm(ev), do: parse(ev, @type_clone_vm, CloneVmCommand)

  @doc "Event type of a list_volumes command."
  @spec type_list_volumes() :: String.t()
  def type_list_volumes, do: @type_list_volumes

  @doc "Builds a list_volumes command with the given `id`."
  @spec new_list_volumes(String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_list_volumes(id, pool, %DateTime{} = now \\ DateTime.utc_now()),
    do:
      new_event(@server_source, @type_list_volumes, %ListVolumesCommand{pool: pool}, now, id: id)

  @doc "Extracts a list_volumes payload, checking the event type."
  @spec parse_list_volumes(CloudEvent.t()) :: {:ok, ListVolumesCommand.t()} | {:error, term()}
  def parse_list_volumes(ev), do: parse(ev, @type_list_volumes, ListVolumesCommand)

  @doc "Event type of a delete_volume command."
  @spec type_delete_volume() :: String.t()
  def type_delete_volume, do: @type_delete_volume

  @doc "Builds a delete_volume command with the given `id`."
  @spec new_delete_volume(String.t(), String.t(), String.t(), DateTime.t()) :: CloudEvent.t()
  def new_delete_volume(id, pool, name, %DateTime{} = now \\ DateTime.utc_now()),
    do:
      new_event(
        @server_source,
        @type_delete_volume,
        %DeleteVolumeCommand{pool: pool, name: name},
        now,
        id: id
      )

  @doc "Extracts a delete_volume payload, checking the event type."
  @spec parse_delete_volume(CloudEvent.t()) :: {:ok, DeleteVolumeCommand.t()} | {:error, term()}
  def parse_delete_volume(ev), do: parse(ev, @type_delete_volume, DeleteVolumeCommand)

  @doc "Event type of a change_media command."
  @spec type_change_media() :: String.t()
  def type_change_media, do: @type_change_media

  @doc "Builds a change_media command with the given `id`; an empty `path` ejects."
  @spec new_change_media(String.t(), String.t(), String.t(), String.t(), DateTime.t()) ::
          CloudEvent.t()
  def new_change_media(id, vm_uuid, target, path, %DateTime{} = now \\ DateTime.utc_now()),
    do:
      new_event(
        @server_source,
        @type_change_media,
        %ChangeMediaCommand{vm_uuid: vm_uuid, target: target, path: path},
        now,
        id: id
      )

  @doc "Extracts a change_media payload, checking the event type."
  @spec parse_change_media(CloudEvent.t()) :: {:ok, ChangeMediaCommand.t()} | {:error, term()}
  def parse_change_media(ev), do: parse(ev, @type_change_media, ChangeMediaCommand)

  @doc "Event type of the pool volumes report."
  @spec type_pool_volumes() :: String.t()
  def type_pool_volumes, do: @type_pool_volumes

  @doc "Builds the report of the volumes of one storage pool."
  @spec new_pool_volumes(String.t(), struct(), DateTime.t()) :: CloudEvent.t()
  def new_pool_volumes(source, %PoolVolumes{} = res, %DateTime{} = now \\ DateTime.utc_now()),
    do: new_event(source, @type_pool_volumes, res, now)

  @doc "Extracts a pool volumes payload, checking the event type."
  @spec parse_pool_volumes(CloudEvent.t()) :: {:ok, PoolVolumes.t()} | {:error, term()}
  def parse_pool_volumes(ev), do: parse(ev, @type_pool_volumes, PoolVolumes)

  @doc "Builds the answer to the command `command_id`;
 the id goes in the `correlationid` attribute."
  @spec new_command_result(String.t(), String.t(), CommandResult.t(), DateTime.t()) ::
          CloudEvent.t()
  def new_command_result(
        source,
        command_id,
        %CommandResult{} = result,
        now \\ DateTime.utc_now()
      ),
      do: new_event(source, @type_command_result, result, now, correlation_id: command_id)

  @doc "Extracts a command result payload, checking the event type."
  @spec parse_command_result(CloudEvent.t()) :: {:ok, CommandResult.t()} | {:error, term()}
  def parse_command_result(ev), do: parse(ev, @type_command_result, CommandResult)

  @doc "Builds a progress report for the command `command_id` (`correlationid`)."
  @spec new_command_progress(String.t(), String.t(), CommandProgress.t(), DateTime.t()) ::
          CloudEvent.t()
  def new_command_progress(
        source,
        command_id,
        %CommandProgress{} = progress,
        now \\ DateTime.utc_now()
      ),
      do: new_event(source, @type_command_progress, progress, now, correlation_id: command_id)

  @doc "Extracts a command progress payload, checking the event type."
  @spec parse_command_progress(CloudEvent.t()) :: {:ok, CommandProgress.t()} | {:error, term()}
  def parse_command_progress(ev), do: parse(ev, @type_command_progress, CommandProgress)

  @doc "The id of the command a result answers (`correlationid`), or nil."
  @spec correlation_id(CloudEvent.t()) :: String.t() | nil
  def correlation_id(%CloudEvent{attributes: attributes}) do
    case Map.get(attributes, "correlationid") do
      %CloudEvent.CloudEventAttributeValue{attr: {:ce_string, id}} -> id
      _ -> nil
    end
  end

  defp new_event(source, type, payload, now, opts \\ []) do
    attributes = %{
      "time" => %CloudEvent.CloudEventAttributeValue{attr: {:ce_timestamp, to_timestamp(now)}},
      "datacontenttype" => %CloudEvent.CloudEventAttributeValue{
        attr: {:ce_string, "application/protobuf"}
      }
    }

    attributes =
      case Keyword.get(opts, :correlation_id) do
        nil ->
          attributes

        id ->
          Map.put(attributes, "correlationid", %CloudEvent.CloudEventAttributeValue{
            attr: {:ce_string, id}
          })
      end

    %CloudEvent{
      id: Keyword.get(opts, :id) || uuid4(),
      source: source,
      spec_version: @spec_version,
      type: type,
      attributes: attributes,
      data: {:proto_data, Protobuf.Any.pack(payload)}
    }
  end

  defp parse(%CloudEvent{type: type, data: {:proto_data, any}}, type, module) do
    {:ok, module.decode(any.value)}
  rescue
    e -> {:error, e}
  end

  defp parse(%CloudEvent{type: type}, type, _module), do: {:error, :no_proto_data}
  defp parse(%CloudEvent{type: other}, _type, _module), do: {:error, {:unexpected_type, other}}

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
