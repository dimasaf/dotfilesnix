# NixOS Homelab Server Roadmap

Turn `homenix`, a single-disk NixOS desktop on a home network, into a personal server. Follow one small project throughout: a notes app with a web API and PostgreSQL. Deploy it by hand, recover its data, then automate delivery from GitHub.

**Start with Phase 00.** Check off a task only after observing the result on the machine. Each phase ends with a checkpoint you should be able to demonstrate and explain.

## Starting point: what the repo declares

| Source | Configuration to verify on the running machine |
| --- | --- |
| [Host](modules/hosts/nixos/homenix.nix) | `homenix` combines the base, server and desktop profiles. The `dom` account has an authorized SSH key. |
| [Server](modules/features/nixos/server.nix) | OpenSSH disables password, keyboard-interactive and root login. The firewall allows SSH on `tailscale0` only. Tailscale, TRIM and ZRAM are enabled; sleep and suspend are disabled. |
| [Base](modules/features/nixos/base.nix) | Weekly Nix garbage collection with a 14-day cutoff, store optimization and a 256 MB system journal limit. |

## Rules for every phase

- Keep SSH and admin dashboards private over Tailscale. Publish only the intended app routes. Check access from another device, not just from the server.
- Use disposable data until a restore succeeds. A NixOS rollback does not restore application data, and a second copy on the same disk does not cover disk failure.
- Keep credentials out of Git, the Nix store, logs and session notes. Redact identifiers and addresses before publishing screenshots or command output.
- Review disk usage, logs and failed services regularly. Schedule updates for `flake.lock` and container images; keep a known-good version and test the app after each change.

## Phase 00 — Know your machine

**Read-only lab.** Establish a baseline before installing anything. Run these on `homenix` with the desktop idle, then compare with a normal work session.

- [x] Identify CPU cores, RAM, swap and ZRAM with `lscpu`, `free -h` and `swapon --show`.
- [x] Map the physical disk to partitions, filesystems and mount points with `lsblk -f`, `findmnt /` and `df -hT`. Identify which filesystem would hold `/srv` and Docker data.
- [x] Inspect interfaces, routes and listening sockets with `ip -br addr`, `ip route` and `ss -lntu`. Distinguish loopback, LAN and Tailscale addresses.
- [x] Check `systemctl --failed`, `systemctl list-units --type=service --state=running` and `uptime`. Record unexpected failures and current load.

**Checkpoint:** Record how much memory and disk space the desktop leaves for the lab. Identify one listening service and explain who should be able to reach it.

## Phase 01 — Linux and server operations

- [x] Trace one service from its systemd unit to its process, user, permissions and logs. Practice diagnosing a failed disposable unit with `systemctl status` and `journalctl -u`.
- [x] Compare active timers, journal usage and sleep settings with the declared baseline. Learn what Nix garbage collection removes and what it leaves behind.
- [x] Walk through the host update workflow: review the incoming changes in `~/dotfiles`, `git pull --ff-only`, then `switch` when ready. Locate the previous boot generation and document how to recover locally.

**Checkpoint:** Diagnose the lab failure from its logs and explain when to restart an app, revert its version or boot an earlier NixOS generation.

## Phase 02 — Networking and private access

- [x] Sketch the path from a laptop to the server. Label the subnet, DHCP lease, gateway, DNS, LAN and WAN. Explain TCP vs UDP and how NAT or CGNAT affects inbound traffic.
- [x] Verify Tailscale connectivity, device permissions and OpenSSH key login. Keep a local console available while testing remote access.
- [x] From the laptop, confirm SSH works over the Tailscale address but not directly over the LAN address. Compare the result with the listening socket and firewall rules.

**Checkpoint:** Explain why a process can listen on all interfaces while only one network can reach it. Distinguish OpenSSH over Tailscale from Tailscale SSH.

## Phase 03 — Docker and Compose

- [x] Enable Docker and Compose through a NixOS feature on `homenix`. Start with `sudo` or rootless Docker; membership in the [rootful Docker group](https://docs.docker.com/engine/install/linux-postinstall/) grants root-level access.
- [x] Create `/srv/notes/` with a versioned `compose.yml` and a local `.env` owned by the operator with mode `0600`. Keep only a secret-free example in Git.
- [x] Run the app locally. Map `127.0.0.1:8080:8080` if it listens on port 8080. Check that the host can reach it and another LAN device cannot. [Published ports](https://docs.docker.com/engine/network/port-publishing/) default to all host interfaces.
- [x] Recreate a container and compare its writable layer, a bind mount and a named volume. Inspect its image, network, logs and restart policy. Run as non-root where supported; avoid privileged mode and Docker socket mounts.
- [x] Set log rotation and inspect `docker system df`. Review what `virtualisation.docker.autoPrune` would remove before enabling it. Keep data volumes and required rollback images out of automated cleanup.

**Checkpoint:** Recreate the app from Compose, show which files survived and explain why. Find its logs without using a dashboard.

## Phase 04 — PostgreSQL and persistent data

- [ ] Connect the API to PostgreSQL by Compose service name on a private network. Give the app its own database role. Do not publish port `5432` or Redis port `6379` to the host.
- [ ] Create a test note through the API. Recreate the database container with its existing volume and read the same note back. Map every persistent mount; Docker-managed volumes are not automatically under `/srv`.
- [ ] Add a database readiness check and handle temporary disconnects. Add Redis only if the app needs a cache, then identify what can be regenerated.

**Checkpoint:** Trace a write from HTTP request to database storage. Explain why persistence across container recreation is not a backup.

## Phase 05 — Backup and recovery

- [ ] Decide how much data loss and downtime are acceptable. Inventory database dumps, uploads, Compose files and the secrets needed to recover. Keep recovery keys accessible without `homenix`.
- [ ] Make a manual `pg_dump` and a consistent copy of application files. Encrypt the backup and copy it off the machine to external storage, Cloudflare R2 or Backblaze B2.
- [ ] Restore from that copy into a separate database and fresh app directory. Point a test instance at the restored data and verify the original note through the API. Leave the source untouched.
- [ ] Record the recovery time and write a restore runbook. Automate the tested steps with a timer and a tool such as `restic`; set retention and repeat the drill periodically.

**Checkpoint:** Recover the note without using the original volume. Only then move on to real data or public access.

## Phase 06 — Reverse proxy and public HTTPS

- [ ] Route a local hostname through Caddy to the app. Trace an HTTP request and response, including the `Host` header, proxy destination and TLS termination points.
- [ ] Compare DNS A and CNAME records. Configure a temporary subdomain in Cloudflare DNS and route it through `cloudflared` to the local proxy without forwarding router ports.
- [ ] Publish only a harmless demo route first. Require authentication for private notes, apply rate limits and review WAF rules. Keep dashboards, databases and SSH off the public tunnel.
- [ ] Test HTTPS from outside the home network. For a domain change, verify DNS, tunnel routes, proxy hostnames, app URLs and authentication callbacks before retiring the old hostname.

**Checkpoint:** Follow one request from public DNS to the container. Show that an unauthenticated visitor cannot read private notes or reach an admin panel.

## Phase 07 — Monitoring and alerts

- [ ] Use Beszel to compare CPU, RAM, disk growth and container usage with the Phase 00 baseline. Set alerts for low disk space and stale backups.
- [ ] Configure Uptime Kuma to check the app's health endpoint and notify Discord or Telegram. Use an independent check outside `homenix` for whole-host or home-network outages.
- [ ] Stop only the demo app, observe the alert, find the cause in the logs and confirm a recovery notification after restarting it.

**Checkpoint:** Distinguish an app failure from a host outage and explain why a monitor on the failed machine cannot report its own downtime.

## Phase 08 — Build a “Mini Vercel”

- [ ] Deploy a versioned image manually from a registry. Check readiness and roll back to the previous image. Plan separately for database migrations that older app versions cannot read.
- [ ] Use GitHub Actions to test, build and publish an image tagged with the commit SHA. Deploy from a trusted branch, check the app and retain the last known-good release.
- [ ] Compare [Dokploy](https://docs.dokploy.com/docs/core/installation) and [Coolify](https://coolify.io/docs/start-with-self-hosted) against that workflow. Check NixOS compatibility, privileged access, build resources and proxy port ownership. Trial one in a separate Linux VM before considering host installation.
- [ ] Connect one repository to the chosen deployment workflow. Add a second self-hosted app only after documenting its data, access policy and recovery procedure.

**Checkpoint:** Push a change, identify the running commit and recover from a failed deployment without exposing the deployment dashboard.

## Phase 09 — Declarative NixOS infrastructure

- [ ] Move one stable service from Compose to a native NixOS module or `virtualisation.oci-containers`. Use the repo's [Dendritic feature pattern](README.md#configuration) and keep one owner per service.
- [ ] Replace a manual secret with `sops-nix` or `agenix`. Verify runtime file ownership, rotate the secret and test key recovery.
- [ ] Practice remote deployment over Tailscale with `nixos-rebuild switch --target-host`. Keep a second session and local recovery access available for network changes.

**Checkpoint:** Recreate the service from the flake, supply its secrets and restore its data. Identify what Git alone cannot reproduce.

## Phase 10 — Advanced infrastructure (optional)

- [ ] Pick one measured problem: build jobs competing with desktop workloads, services needing stronger isolation or a network boundary that is hard to enforce.
- [ ] Test one change in isolation: a VM, a separate build machine or a segmented network. Explore multi-host deployment or clustering only when another host and a concrete requirement justify it.

**Checkpoint:** Compare the result with the baseline, including resource cost and recovery effort. Keep the simpler design if the experiment does not solve the problem.

## Command reference

Add commands here as you run them during each phase, along with what they do and why you used them.

| Phase | Command | Purpose |
| --- | --- | --- |
| Phase 00 | `lscpu` | Show CPU architecture, model, cores, and threads. |
| Phase 00 | `free -h` | Show RAM, cache/buffer, and swap usage in human-readable units. |
| Phase 00 | `swapon --show` | List active swap devices (including ZRAM), their sizes, and usage. |
| Phase 00 | `lsblk -f` | Show disks, partitions, filesystems, labels, and mount points. |
| Phase 00 | `findmnt /` | Show the backing device, filesystem type, and mount options for `/`. |
| Phase 00 | `df -hT` | Show used/available disk space and filesystem type per mount. |
| Phase 00 | `ip -br addr` | List network interfaces, link states, and IP addresses concisely. |
| Phase 00 | `ip route` | Show the routing table, including the default gateway and local subnets. |
| Phase 00 | `ss -lntu` | List listening (`-l`) numeric (`-n`) TCP (`-t`) and UDP (`-u`) sockets. |
| Phase 00 | `systemctl --failed` | Check whether any systemd units are in a failed state. |
| Phase 00 | `systemctl list-units --type=service --state=running` | List all currently active systemd services. |
| Phase 00 | `uptime` | Show system uptime and 1/5/15-minute load averages. |
| Phase 01 | `systemctl status <unit>` | Show unit state, PID, memory, and recent log lines (`exit 3` if inactive/failed). |
| Phase 01 | `systemctl cat <unit>` | Print the full systemd unit definition (and Nix store symlink path). |
| Phase 01 | `ps -o pid,ppid,user,group,stat,cmd -C <proc>` | Inspect running process PID, parent PID, user/group, state, and command. |
| Phase 01 | `command ls -laL <path>` | Bypass shell aliases (`eza`) and show permissions of a symlink's target file. |
| Phase 01 | `journalctl -u <unit> -n 15` | Show the last 15 journal log lines for a specific systemd unit. |
| Phase 01 | `sudo systemd-run --unit=<name> <cmd>` | Run a temporary (transient) systemd service in RAM for testing. |
| Phase 01 | `sudo systemctl reset-failed <unit>` | Clear a failed unit state (and remove a failed transient unit). |
| Phase 01 | `systemctl list-timers --all` | List scheduled systemd timers, last run time, and next trigger. |
| Phase 01 | `journalctl --disk-usage` | Show total disk space currently used by systemd journal logs. |
| Phase 01 | `git fetch origin` | Download latest remote commits without changing local files yet. |
| Phase 01 | `git log HEAD..origin/main --oneline` | Preview incoming commits from `origin/main` before pulling. |
| Phase 01 | `git pull --ff-only` | Safely pull updates only if fast-forward is possible (avoids accidental merges). |
| Phase 01 | `sudo nix-env --list-generations --profile /nix/var/nix/profiles/system` | List all stored NixOS system generations and show which one is `(current)`. |
| Phase 01 | `sudo bootctl list` | List `systemd-boot` menu entries stored in `/boot` (requires `sudo` on NixOS). |
| Phase 01 | `sudo nixos-rebuild switch --rollback` | Roll back the active NixOS system profile to the previous generation. |
| Phase 02 | `nmcli device show <iface>` | Show NetworkManager IP, gateway, DNS, and DHCP details for an interface. |
| Phase 02 | `cat /etc/resolv.conf` | Show active DNS nameservers and search domains (including Tailscale MagicDNS). |
| Phase 02 | `tailscale status` | List peers on the tailnet and their connection states. |
| Phase 02 | `sudo iptables -S nixos-fw` | Print the active NixOS firewall rules in evaluation order. |
| Phase 02 | `tailscale debug prefs` | Inspect local Tailscale daemon settings (e.g. `RunSSH` for Tailscale SSH). |
| Phase 02 | `tailscale ping -c 3 <host>` | Verify Tailscale reachability and check direct WireGuard vs DERP relay latency. |
| Phase 02 | `ssh -v -o ConnectTimeout=5 <user>@<host> exit` | Run a verbose SSH handshake test to inspect target IP, key auth, and firewall drops. |
| Phase 03 | `sudo docker --version` & `sudo docker compose version` | Verify Docker Engine and Compose CLI plugin versions. |
| Phase 03 | `sudo docker info` | Inspect Docker daemon settings (storage driver, logging driver, root dir). |
| Phase 03 | `sudo docker compose up -d --build` | Build images and start Compose services in detached (background) mode. |
| Phase 03 | `sudo docker compose ps` | Show running Compose containers, status, and published port mappings. |
| Phase 03 | `sudo docker compose config` | Validate and render the parsed `compose.yml` before starting containers. |
| Phase 03 | `sudo docker compose images` | Show images used by the current Compose stack and their sizes. |
| Phase 03 | `sudo docker exec <container> id` | Check which UID/GID (non-root user) runs inside a container. |
| Phase 03 | `sudo docker inspect <container>` | Inspect full container metadata (user, restart policy, networks, mounts, privileges). |
| Phase 03 | `sudo docker compose logs --tail=10` | Read recent stdout/stderr logs of the current Compose containers. |
| Phase 03 | `sudo docker compose down` | Stop and remove Compose containers and networks (keeps named volumes unless `-v` is passed). |
| Phase 03 | `sudo docker volume inspect <vol>` | Show where Docker stores a named volume on the host filesystem. |
| Phase 03 | `sudo journalctl CONTAINER_NAME=<name>` | Read container logs from `systemd-journald` across recreated container IDs. |
| Phase 03 | `sudo docker system df` (`-v`) | Inspect Docker disk usage across images, containers, volumes, and build cache. |
| Phase 03 | `systemctl cat docker-prune.service` | Verify the exact `docker system prune` flags generated by NixOS `autoPrune`. |

## End-of-session journal

Close each session with a short entry, even if a phase is unfinished. Use the same experiment for the summary, key takeaways and optional blog post.

- **Summary:** What question did I start with? What did I change or observe on `homenix`? What remains unverified?
- **Key takeaways:** Explain one concept in my own words. Include the most useful command, what its output meant and one mistake to avoid.
- **Blog angle:** What did I expect, what actually happened and how did I explain the difference? Include a sanitized diagram or example when it helps.
- **Runbook and next step:** Save repeatable recovery steps separately. Record the last passing checkpoint and the next experiment.
