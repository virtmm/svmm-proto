# VmSpec.Tuning (v0.3.0)

`CreateVmCommand.spec.tuning` asks for performance and placement settings. Unset means the
defaults: nothing pinned, nothing reserved. The agent builds the libvirt XML itself and refuses
what the host cannot honour; the server does not need to know libvirt.

| Field | Meaning | Domain XML |
|---|---|---|
| `sockets`, `cores`, `threads` | The vCPU topology; all three set, product equal to `vcpus` | `<cpu><topology/></cpu>` |
| `vcpu_pins` | Host CPUs of a vCPU (`vcpu`, `host_cpus` as a libvirt cpuset such as `4-7,12`); a vCPU without an entry floats | `<cputune><vcpupin/>` |
| `emulator_cpus` | Host CPUs of the QEMU emulator threads | `<emulatorpin/>` |
| `iothreads`, `iothread_pins` | Number of I/O threads (at most 64) and the host CPUs of each (ids start at 1) | `<iothreads>`, `<iothreadpin/>` |
| `numa_cells` | Guest NUMA cells: `id` (0, 1, ... in order), `vcpus` (cpuset), `memory_bytes` (whole MiB), optional `host_node` (strict binding to a host node). The cells must hold every vCPU once and their memory must add up to `memory_bytes` | `<cpu><numa><cell/></numa></cpu>`, `<numatune>` for bound cells |
| `hugepage_kib` | Back memory with huge pages: 2048 or 1048576; memory must be a whole number of pages | `<memoryBacking><hugepages/><nosharepages/>` |
| `locked_memory` | Lock the guest's memory in RAM | `<locked/>` and `<memtune><hard_limit>` of the guest plus 1 GiB |
| `no_balloon` | Fixed memory | `<memballoon model='none'/>` |
| `cpu_cache_passthrough` | The guest sees the host's cache topology (KVM hosts only) | `<cache mode='passthrough'/>` |
| `vhostmd` | A virtio-serial UNIX channel `org.github.vhostmd.1` to the host's vhostmd (SAP requires the host metrics) | `<channel type='unix'>` |

Checks the agent makes before it creates the disk: the lists are well formed, a pinned CPU exists
on the host, a bound NUMA node exists, the host offers the huge page size, and, on a *session*
connection, no pinning, huge pages, locked memory or bound cells (they need a system connection).
A host that did not report its topology is only checked for well-formed lists. A failure is
`INVALID_PARAMS` in the command result.

`host_node` is `optional`: unset means "not bound", which is different from node 0.

## Changing it later: `ChangeVmSettingsCommand.tuning` (v0.10.0)

The same message edits an existing VM. Set, it **replaces** all of the VM's tuning (what it leaves
out is removed; an empty `Tuning` removes it); unset leaves the tuning alone. The checks are the
ones above, made against the memory and vCPUs the VM has after the same command, so a command can
change `vcpus` and the topology and pins together. It is saved in the definition for the next
start, in any power state. Things libvirt allows that a `Tuning` cannot say (for example huge pages
for some NUMA nodes only) are dropped when a tuning is sent.

## The host side: `HostCapabilities.vhostmd` (v0.4.0)

An agent on a system connection reports the state of the host's vhostmd so that the server can
keep a VM with `tuning.vhostmd` off a host that cannot serve it: `installed` (the `vhostmd`
program exists, also in `/usr/sbin`), `active` (`systemctl is-active vhostmd`), `virtio_transport`
(the configuration has `<transport>virtio</transport>` uncommented), `channel_path` (the
`<channel_path>` of the configuration, or vhostmd's own default) and `libvirt_channel_dir` (where
libvirt makes the channel sockets on this host; empty when no such directory exists yet). It is
unset on a session connection and on an older agent, which the server reads as "unknown".

## The VM's identity: `VmSpec.uuid` (v0.4.0)

Optional. When set (8-4-4-4-12, any case; the nil UUID is refused) the agent writes it as the
domain's `<uuid>`, which the guest sees as its SMBIOS system UUID, and refuses to define the VM
when a domain with that UUID already exists on the host (`ALREADY_EXISTS`), so it never redefines
one. A malformed UUID is `INVALID_PARAMS`. Empty: libvirt assigns one, as before.
