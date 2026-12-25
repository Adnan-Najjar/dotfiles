---
name: incus-ops
description: Manage Incus containers, VMs, profiles, storage pools, networks, and snapshots via the incus CLI. Use when asked to inspect, launch, configure, or troubleshoot Incus instances or when asked to use Docker.
compatibility: Requires incus CLI access on the target host or remote; VMs require KVM virtualization and incus-agent for exec/file commands.
---

# Incus Operations

## Workflow
1. **Verify target scope:** Confirm the active remote, project, and KVM availability before launching or editing (`incus remote list`, `incus project list`, `incus info --resources`).
2. **Inspect first:** Check current state (`incus list`, `incus info <name>`, `incus config show <name>`) before editing profiles, devices, or limits.
3. **Stage first boot configs:** For VMs needing `cloud-init.user-data`, `cloud-init.network-config`, or pre-boot device changes, use `incus init --vm` before `incus start`.
4. **Prefer reversible changes:** Take a snapshot (`incus snapshot create <name> <snap>`) before risky OS, kernel, driver, network, or storage changes.
5. **Apply via CLI:** Report exact commands run plus observed output.
6. **Restore**: After you finish your tests restore the incus machine to its created snapshot.

## Containers & VMs
- **Launch:**
  - Container: `incus launch images:debian/13 <name>`
  - VM: `incus launch images:debian/13 <name> --vm`
- **Pre-boot cloud-init (VM or container):**
  - `incus init images:debian/13 <name> --vm`
  - `incus config set <name> cloud-init.user-data - < cloud-init.yaml`
  - `incus start <name>`
- **Access & debugging:**
  - Agent shell/exec (requires `incus-agent` in VMs): `incus exec <name> -- <cmd>`
  - Serial/boot console (works before agent boots): `incus console <name>`
  - VGA/graphical console (VMs, requires SPICE client): `incus console <name> --type=vga`
- **Files & storage:**
  - Push/pull (VMs require `incus-agent`): `incus file push <src> <name>/<dst>`, `incus file pull <name>/<src> <dst>`
  - Resources & devices: `incus config set <name> limits.cpu=2 limits.memory=2GiB`, `incus config device override <name> root size=40GiB`
- **Snapshots & images:** `incus snapshot create <name> <label>`, `incus publish <name> --alias <tag>`
- **Docker:** User docker inside `cool` VM.

## Guardrails
- Treat `incus exec` and `incus file` failures on VMs as **agent/boot issues first** (check `incus console <name>` and `cloud-init status` inside the guest before assuming the VM is dead).
- Never run `incus delete -f`, `incus storage volume delete`, `incus network delete`, or privileged container flags (`security.privileged=true`) without explicit user confirmation.
- Never paste or print cloud-init secrets, SSH private keys, or trust tokens into responses.
- For GPU, PCI, or passthrough devices on VMs, verify IOMMU/KVM support and snapshot first before attaching.
