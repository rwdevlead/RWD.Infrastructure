# AI_HANDOFF.md — Active Session Handoff

## Current Objective
Deliver the user's 6-step IaC improvement request:
1. Refactor NUT to fit existing Ansible patterns.
2. Share variables across Terraform and Ansible (`iac/shared/infrastructure.yml`).
3. Move values that belong in Infisical out of code.
4. Document all Ansible folders.
5. Update root documentation.
6. Create Ansible/Terraform skills, standards and templates in `.agents/`.

The full plan, decisions, IP map and IP review log are in [PLAN-iac-refactor.md](PLAN-iac-refactor.md).

## Current Status
Steps 1–6, inline comment cleanup, NUT `diff: false` suppression, IaC bug-fix/cleanup pass, `proxmox/proxmox` Infisical folder path update (`/terraform/proxmox/proxmox`), full decommissioning/removal of `dev-docker-01`, rotation/re-deployment of NUT `USER_PASSWORD` and `ADMIN_PASSWORD` across `proxmox_cluster` (`make ups-nut`), Docker Compose `.env` (`mode: "0600"`, `diff: false`) secret isolation across all `apps/` roles, `pull: always` + health/running checks + `docker/image_cleanup` across all `apps/` playbooks (`pihole`, `watchtower`, `traefik`, `mailrise`, `nebula-sync`, `uptime_kuma`, `portainer_agent`, `portainer`, `pulse`, `homarr`), stale host directory cleanup on `dev-docker-02` and `prod-docker-01`, and `RWD.Ai.Stack` template sync are all complete and merged into `main`.

Currently on branch `docs/memory-topics-check`: PR #41 (`RWD.Poker.Clock` transfer + expanded `topics`) is merged into `main`, and `PROJECT_CONTEXT.md` has been updated with the durable rule to review GitHub repository `topics` and make suggestions when changing code/configs in those repos.

## Operating Constraints (MANDATORY — read first)
- **PRIORITY 1 — NEVER ACT WITHOUT EXPLICIT APPROVAL:** Do **not** create, edit, or delete any file, and do **not** run any command, without explicit user approval first. When proposing a plan or batch of edits, **end the turn with no write/delete/command tool calls** and wait for the user's explicit go-ahead. "Approved plan" ≠ approval to execute each detail.
- **Chat formatting:** Do not use the section-sign character (`&sect;` / section symbol) in chat responses.
- **Speak up during planning.** Do not be a yes-man; provide reasoned pushback during planning if there is a better design or trade-off. Once the user decides, their decision is final.
- **Include line numbers on large file previews.** When showing large files or templates in chat, include line numbers on the left so the user can reference lines easily.
- **Dynamic Ansible patterns (like `pihole` and `traefik`).** Keep `defaults/main.yml` strictly for role-level constants/defaults (ports, timers, paths). Put host/instance topology in `group_vars` keyed by `inventory_hostname` (e.g., `nut_instances[inventory_hostname]`) and use `inventory_hostname`, `ansible_host`, `hostvars`, `secrets.ansible.<role>.*`, and Jinja loops directly in templates—never hardcode hostnames, VM names, or IPs in roles or templates.
- **Ask, don't build helpers.** Do not create helper scripts, harnesses or scratch tooling. To see what Ansible would change, use the existing `make <target>-check` (`--check --diff`), and only with user approval.
- **Stay in the repo.** All work stays inside `RWD.Infrastructure`. Never write to user folders (`~`, `~/.gemini`, `~/.ansible`, etc.).
- **Explain before running.** Before any command, say what it does and why. In particular, say whether it touches real hosts or Infisical.
- **Check GitHub repository `topics`.** Whenever modifying Terraform definitions or code for a GitHub repository, review its `topics` against the repo's actual stack and sibling repos, and suggest updates if they are sparse or out of date.
- **No Guessing Policy:** never guess infrastructure configuration, variable values, secret mappings, or system behavior. Research the codebase or ask the user.
- **Broken references (Q6):** fix them, but ask the user about **each one** before changing it.
- **IP review (Q4):** review one IP at a time with the user.
- **Branching (Q5):** one new branch per step. Step 1 uses the existing branch `UPS-NUT`.

## Active Tasks
| Task | Status | Notes |
| :--- | :--- | :--- |
| Housekeeping: delete `nut_*.diff`, add `*.diff` to `.gitignore`, remove `pbcopy` from `ups-nut-check` | Complete | Merged in PR #18 (`UPS-NUT`) |
| Move plan into repo | Complete | `.agents/memory/PLAN-iac-refactor.md` (decisions recorded) |
| IP review — `.12`, `.14`, `.16`, `.8` | Complete | All resolved and applied via `iac/shared/infrastructure.yml` |
| Step 1 — NUT refactor (`UPS-NUT`) | Complete | Merged in PR #18 |
| Step 2 — shared `infrastructure.yml` (`refactor/shared-infrastructure-vars`) | Complete | Merged in PR #19 |
| Step 3 — Infisical secrets (`fix/infisical-secrets`) | Complete | Merged in PR #20 |
| Step 4 — Ansible docs (`docs/ansible-documentation`) | Complete | Merged into `main` (`4e34754`) |
| Step 5 — Root docs (`docs/ansible-documentation`) | Complete | Merged into `main` (`4e34754`) |
| Inline comments & `.env.example` cleanup (`docs/ansible-documentation`) | Complete | Merged into `main` (`4e34754`) |
| Step 6 — `.agents` skills/standards/templates + consolidate and remove `.github/instructions` and copilot instructions (Q7) | Complete | Merged into `main` (`fa7bdd6`) |
| Final NUT security (`diff: false`) & IaC bug-fix/cleanup pass (`fix/nut-security-and-bugs`) | Complete | Merged into `main` (`5af7f08`) |
| Rotate NUT `USER_PASSWORD` and `ADMIN_PASSWORD` in Infisical (`/ansible/nut`) and re-deploy `make ups-nut` | Complete | Deployed across `pve-d01`, `pve-p01`, and `proxmox` (`failed=0`) |
| Fix `proxmox/proxmox` Infisical folder path (`/terraform/proxmox/proxmox`) & remove decommissioned `dev-docker-01` across IaC and docs | Complete | Removed `dev-docker-01` from `infrastructure.yml`, Terraform, NUT `proxmox_cluster.yml`, and docs; deployed via `make ups-nut` |
| Standardize Docker Compose `.env` (`mode: "0600"`, `diff: false`) secret isolation across `apps/` roles (`traefik`, `pihole`, `portainer`, `portainer_agent`, `homarr`, `nebula-sync`, `watchtower`, plus `mailrise.conf` `0600`/`diff: false`) and `.agents/` + `RWD.Ai.Stack` | Complete | Keeps `docker-compose.yml` `--check --diff` output visible without exposing Infisical secrets; mirrored into `RWD.Ai.Stack` (`.agents/` and `starter/.agents/`) |
| Commit `.env` secret-isolation changes on `chore/getLatest` (`RWD.Infrastructure`) | Complete | Pushed commits `eab16e2` and `e3bc5a3` to `origin/chore/getLatest` |
| Sync GitHub CLI (`gh`) PR standard updates to `RWD.Infrastructure` (`AGENTS.md`, `git-and-pr-standards.md`, `workflow-standards.md`, `create-pr/SKILL.md`) | Complete | Aligned `RWD.Infrastructure` with `RWD.Ai.Stack` `gh` CLI guidelines |
| Open/merge PR for `chore/getLatest` (`RWD.Infrastructure`) and validate/commit in `RWD.Ai.Stack` | Complete | PR #24 (`feat/pihole-cleanup-and-watchtower` -> `main`) and `RWD.Ai.Stack` validation/PR both merged |
| Roll out `.env` secret-isolation updates to `dev-docker-02` and `prod-docker-01` (`make <app>-check` / `make <app>`) | Complete | All `apps/` roles deployed with zero drift (`pihole`, `watchtower`, `traefik`, `mailrise`, `nebula`, `uptime-kuma`, `portainer-agent`, `portainer`, `pulse`, `homarr`) |
| Add `pull: always` to `apps/pihole` and create reusable `docker/image_cleanup` role (`docker_image_cleanup.yml`, `make docker-cleanup-check` / `make docker-cleanup`) | Complete | Verified with `make docker-cleanup-check` and `make pihole-check` (`failed=0`) after installing `infisicalsdk` into Homebrew Ansible Python |
| Update Pi-hole (`make pihole`) | Complete | Deployed across `dev-docker-02` and `prod-docker-01` (`failed=0`); `.env` isolation, `pull: always`, health assertions, and `docker/image_cleanup` all succeeded |
| Fix Watchtower notifications (`make watchtower-check` / `make watchtower`) | Complete | Removed old standalone `watchtower-d02` / `watchtower-p01` containers and deployed Compose-managed Watchtower with `pull: always`, `docker/image_cleanup`, and `WATCHTOWER_NOTIFICATION_EMAIL_SERVER_PORT: "8025"` (`failed=0`) |
| Update Traefik (`make traefik`) | Complete | Added `pull: always` and `docker/image_cleanup`, verified with `make traefik-check`, and deployed cleanly on `dev-docker-02` (`failed=0`, healthy, `/ping` `200`) |
| Update Mailrise (`make mailrise`) | Complete | Added `pull: always`, `docker/image_cleanup`, `999:999` `0600` ownership on `mailrise.conf`, removed `outlook` medium, and verified `email`/`icloud` test notifications on `prod-docker-01` (`failed=0`) |
| Update Nebula Sync (`make nebula`) | Complete | Removed legacy standalone `nebula-sync` container, added `pull: always`, running-state assertion, and `docker/image_cleanup`, and deployed cleanly on `prod-docker-01` (`failed=0`, sync completed, zero drift; PR #27) |
| Update Uptime Kuma (`make uptime-kuma`) | Complete | Added `pull: always`, container healthcheck assertion, and `docker/image_cleanup`; deployed on `prod-docker-01` (`failed=0`, zero drift; PR #28) |
| Update Portainer Agent (`make portainer-agent`) | Complete | Added `pull: always`, `when: not ansible_check_mode`, running-state assertion, and `docker/image_cleanup`; deployed on `prod-docker-01` (`failed=0`, zero drift; PR #29) |
| Update Portainer (`make portainer`) | Complete | Migrated `/mnt/docker/portainer` -> `/mnt/docker/portainer-d02`, added healthcheck assertion and `docker/image_cleanup`, deployed on `dev-docker-02`, connected `prod-docker-01` agent (`failed=0`, zero drift; PR #30) |
| Update Pulse (`make pulse`) | Complete | Preserved `/mnt/docker/pulse-d02` (`1000:1000`, `0700`) permissions, added running-state assertion and `docker/image_cleanup`, deployed on `dev-docker-02` (`failed=0`, zero drift; PR #31) |
| Update Homarr (`make homarr`) | Complete | Migrated `/opt/docker/homarr-d02/{db,redis,trusted-certificates}` to `/mnt/docker/homarr-d02`, added `pull: always`, running-state assertion, and `docker/image_cleanup`, deployed on `dev-docker-02` (`failed=0`, zero drift; PR #32) |
| Clean up stale Docker host directories | Complete | Removed legacy `/opt/docker` and `/mnt/docker` directories on `dev-docker-02` and `prod-docker-01` so every directory maps 1-to-1 to an active service |
| Update Watchtower auto-update policy & pin Pulse / Uptime Kuma | Complete | Set Watchtower env vars (`MONITOR_ONLY`, `LABEL_TAKE_PRECEDENCE`, `CLEANUP`), opted `homarr-d02` into auto-updates, pinned `pulse-d02` to `6.10` and `uptime-kuma-p01` to `2.5.12`; deployed and verified healthy |
| Switch Portainer and Portainer Agent to `lts` | Complete | Updated `apps/portainer` and `apps/portainer_agent` to `lts` tag, verified with `make portainer-check` / `make portainer-agent-check`, and deployed cleanly on `dev-docker-02` and `prod-docker-01` (`failed=0`) |
| Review use of CODEOWNERS and branch protection for `home-assistant-config` | Complete | Decided not needed for a private, single-owner personal repo; left `home-assistant-config.tf` without `CODEOWNERS` or branch protection |
| Migrate `.agents/` to use the `rwd-ai-stack` Antigravity plugin | Complete | Verified `rwd-ai-stack` (`1.0.0`) bundles all 12 skills, standards, templates, and examples; removed redundant `.agents/{skills,standards,templates,examples}` and updated `AGENTS.md` and `.agents/README.md` |
| Archive `Winemakerssoftware` GitHub repo (`chore/archive-winemakerssoftware`) | Complete | Updated `github-repository/main.tf` (`vulnerability_alerts = !var.archived`) and `winemakerssofter.tf` (`archived = true`, commented out `codeowners` & `branch_protection`), validated and applied via `make apply TARGET=github/rwdevlead` (only pre-existing `codeowners_numpicker` 404 drift remains), and verified zero drift on `github/realworlddevelopers` (PR #38 merged) |
| Archive `RWD.Toolbox.Conversion` GitHub repo (`chore/archive-rwd-toolbox-conversion`) | Complete | Updated `rwd-toolbox-conversion.tf` (`archived = true`, commented out `codeowners` & `branch_protection`), validated and applied cleanly via `make apply TARGET=github/realworlddevelopers` (`0 added, 1 changed, 2 destroyed`; PR #39 merged) |
| Transfer `RWD.Infrastructure.Diagram` to `realworlddevelopers` (`chore/transfer-rwd-infrastructure-diagram`) | Complete | Transferred on GitHub, detached from `github/rwdevlead` state (`destroy = false`), imported into `github/realworlddevelopers` (`3 imported, 0 added, 2 changed, 0 destroyed`), verified zero drift (`No changes`), and updated GitHub environment READMEs (PR #40 merged) |
| Transfer `RWD.Poker.Clock` to `realworlddevelopers` (`chore/transfer-rwd-poker-clock`) | Complete | Transferred on GitHub, detached from `github/rwdevlead` state (`destroy = false`), imported into `github/realworlddevelopers` (`3 imported, 0 added, 2 changed, 0 destroyed`), verified zero drift, and updated GitHub environment READMEs |
| Add `github-repository-ruleset` module, `RWD.Infrastructure.Diagram` CI/CodeQL ruleset + `"docker"` topic, and `github_repository_vulnerability_alerts` migration | Complete | Created `iac/terraform/modules/github/github-repository-ruleset/`, upgraded `integrations/github` to `>= 6.9.0, < 7.0.0` (`v6.13.0`), added additive ruleset (CI checks + CodeQL + Admin bypass) and `"docker"` topic to `RWD.Infrastructure.Diagram`, migrated `github-repository` from deprecated `vulnerability_alerts` to `github_repository_vulnerability_alerts`, and applied cleanly to `github/realworlddevelopers` and `github/rwdevlead` (only pre-existing `codeowners_numpicker` 404 drift remains) |

## Step 1 Resolved Decisions
1. **Remove the `infisical_secrets` debug task:** ✅ Removed lines 67–70 in `iac/ansible/roles/infisical_secrets/tasks/main.yaml`.
2. **Diff visibility on `upsd.users` / `upsmon.conf`:** ✅ Keep diffs visible during Step 1 verification/testing; set `diff: false` at the end when rotating NUT passwords in Infisical.
3. **Who runs `make ups-nut-check`:** ✅ Agent ran `make ups-nut-check` with user approval; added password rotation to the final TODO list.
4. **Template comments & paths:** ✅ Added concise header/section comments to all `.j2` config files and scripts, and updated `upssched.conf.j2` to use modern Debian `/run/nut/upssched.{pipe,lock}`.
5. **Hardware aliases & dynamic inventory:** ✅ Used `Alias(instance_name)` (`Tower(proxmox)`, `M900(pve-p01)`, `G9(pve-d01)`) in log output; all templates loop dynamically over `nut_instances` in `iac/ansible/inventories/group_vars/proxmox_cluster.yml` and `hostvars[node].ansible_host` from `iac/ansible/inventories/hosts.yml`.

## Step 2 Resolved Decisions
1. **No symlinks for `iac/shared/infrastructure.yml`:** ✅ Terraform reads `iac/shared/infrastructure.yml` via `yamldecode(file(...))` in `locals.tf`; Ansible reads it via `iac/ansible/inventories/group_vars/all.yml` using `lookup('ansible.builtin.file', inventory_dir ~ '/../../shared/infrastructure.yml') | from_yaml`.
2. **IP review resolutions:** ✅ `.14` (`prod-docker-01`) includes `uptime-kuma-p01`; `.16` (`dev-docker-02`) runs `homarr-d02` (replaced `homepage-d02`) and `pulse-d02`; `.12` (`dev-docker-01`) has been decommissioned on `proxmox` and removed from `iac/shared/infrastructure.yml`, Terraform `proxmox/proxmox`, NUT `proxmox_cluster.yml`, and documentation; `.8` printer stays out of the repo.
3. **Redundant code & broken reference cleanups:** ✅ Removed redundant `alias`/`id`/`ip` from `proxmox_cluster.yml`, removed per-host `ansible_user`/`mailrise_ip`/`alert_email` from `hosts.yml` (using `docker_hosts.yml` in `system_updates.yml`), deleted `inventories/host_vars/*.yml`, deleted obsolete `playbooks/truenas.yml` and `roles/truenas/nfs/`, removed dead `storage`/`storage-check` targets in `Makefile`, fixed `deploy_nas_storage.yml` role path (`truenas/nas_config`), fixed Watchtower `mailrise.port` string interpolation bug, and removed commented-out duplicate modules in `pve-d01/main.tf`.

## Step 3 Resolved Decisions
1. **Uptime Kuma Nebula push token:** ✅ Stored in Infisical at `/ansible/uptime_kuma` → `NEBULA_PUSH_TOKEN`; added `"/ansible/uptime_kuma"` to `playbooks/nebula_sync.yml` and referenced `{{ uptime_kuma.domain }}` in `docker_hosts.yml`.
2. **Unused `apps/semaphore` role:** ✅ Removed `iac/ansible/roles/apps/semaphore/` completely.
3. **Traefik ACME email (Q8):** ✅ Stored in Infisical at `/ansible/cloudflare` → `ACME_EMAIL` and referenced via `{{ secrets.ansible.cloudflare.ACME_EMAIL }}` in `roles/apps/traefik/defaults/main.yml`.
4. **Portable `ansible.cfg` paths:** ✅ Replaced hardcoded `/Users/ka8kgj/...` paths in `iac/ansible/ansible.cfg` with relative paths (`./collections:~/.ansible/collections`, `./inventories`, `./roles`) and exported `ANSIBLE_CONFIG=$(ANSIBLE_DIR)/ansible.cfg` in `Makefile`.

## Recent Progress
- Planned and reviewed every file of Step 1 one-by-one with the user before writing.
- Deployed `make ups-nut` live across `proxmox_cluster`, verified zero drift (`changed=0, failed=0`), verified `nut-server` / `nut-client` / `upsc` telemetry, and completed a full physical cluster staged takedown and automated `nut-bringup.service` recovery test across `pve-d01`, `pve-p01`, and `proxmox`.
- Merged Step 1 (`UPS-NUT`), created `refactor/shared-infrastructure-vars` for Step 2, created `iac/shared/infrastructure.yml` and `iac/ansible/inventories/group_vars/all.yml`, refactored Terraform Proxmox environments and Ansible inventories/group_vars/playbooks/roles/templates onto the shared config, cleaned up 6 redundant/broken items, and verified zero drift in both Terraform and Ansible.
- Merged Step 2 (`refactor/shared-infrastructure-vars`), created `fix/infisical-secrets` for Step 3, moved `NEBULA_PUSH_TOKEN` and `ACME_EMAIL` to Infisical, removed unused `apps/semaphore`, converted `iac/ansible/ansible.cfg` to relative paths, verified with `make ansible-config`, `make nebula-check`, and `make traefik-check`, and merged PR #20.
- Merged `docs/ansible-documentation` (`4e34754`), `chore/agents-iac-tooling` (`fa7bdd6`), and `fix/nut-security-and-bugs` (`5af7f08`) into `main`.
- Updated `iac/terraform/environments/proxmox/proxmox/data.tf` (`folder_path = "/terraform/proxmox/proxmox"`), removed decommissioned `dev-docker-01` (and unused `default_username` / `default_password` in `proxmox/proxmox/variables.tf`) from `iac/shared/infrastructure.yml`, Terraform, NUT `proxmox_cluster.yml`, and documentation, rotated NUT `USER_PASSWORD` and `ADMIN_PASSWORD` in Infisical (`/ansible/nut`), and deployed `make ups-nut` cleanly across `pve-d01`, `pve-p01`, and `proxmox`.
- Implemented `.env.j2` (`mode: "0600"`, `diff: false`) secret isolation across all secret-bearing `apps/` roles (`traefik`, `pihole`, `portainer`, `portainer_agent`, `homarr`, `nebula-sync`, `watchtower`) and converted `nebula-sync` and `watchtower` to Docker Compose so `docker-compose.yml` diffs remain visible during `--check --diff` without leaking credentials; codified the pattern in `.agents/` and `RWD.Ai.Stack`.

- Updated and deployed `nebula-sync` (`make nebula`), `uptime-kuma` (`make uptime-kuma`), `portainer-agent` (`make portainer-agent`), `portainer` (`make portainer`), `pulse` (`make pulse`), and `homarr` (`make homarr`) across `prod-docker-01` and `dev-docker-02`, migrating `portainer-d02` and `homarr-d02` persistent data to `/mnt/docker/` and verifying zero drift on all targets (PRs #27–#32 merged).
- Cleaned up stale/legacy directories under `/opt/docker` and `/mnt/docker` on both `dev-docker-02` and `prod-docker-01`.
- Provisioned blank private repository `rwdevlead/home-assistant-config` (`auto_init = false`) via [home-assistant-config.tf](iac/terraform/environments/github/rwdevlead/home-assistant-config.tf) and `make apply TARGET=github/rwdevlead` on branch `feat/home-assistant-config-repo` (noted pre-existing `codeowners_numpicker` `master`/`main` 404 drift).
- Updated Watchtower (`WATCHTOWER_MONITOR_ONLY=true`, `WATCHTOWER_LABEL_TAKE_PRECEDENCE=true`, `WATCHTOWER_CLEANUP=true`), opted `homarr-d02` into auto-updates (`com.centurylinklabs.watchtower.monitor-only=false`), pinned `pulse-d02` to `6.10` and `uptime-kuma-p01` to `2.5.12`, and deployed/verified all containers healthy.
- Switched `apps/portainer` (`portainer/portainer-ce:lts`) and `apps/portainer_agent` (`portainer/agent:lts`) from `latest` to `lts` on branch `chore/portainer-lts`, parameterized `portainer_agent_image`/`portainer_agent_tag`, updated role READMEs, and deployed cleanly to `dev-docker-02` and `prod-docker-01` (`failed=0`).
- Migrated `.agents/` to the `rwd-ai-stack` Antigravity plugin (`1.0.0`): removed redundant local `.agents/{skills,standards,templates,examples}` copies and updated `AGENTS.md` and `.agents/README.md` while preserving `AGENTS.md`, `.agents/memory/*`, and `.github/pull_request_template.md`.
- Reviewed `CODEOWNERS` and branch protection for `home-assistant-config` and marked it Complete (not needed for a private, single-owner personal repo).
- Created branch `chore/archive-winemakerssoftware`, updated `iac/terraform/modules/github/github-repository/main.tf` (`vulnerability_alerts = !var.archived`) and `iac/terraform/environments/github/rwdevlead/winemakerssofter.tf` (`archived = true`, commented out `codeowners_winemakerssoftware` and `branch_protection_winemakerssoftware`), and ran `make fmt TARGET=github/rwdevlead`.
- Rotated `GITHUB_TOKEN` in Infisical (`/terraform/github/rwdevlead`), validated (`make validate TARGET=github/rwdevlead`), planned (`make plan TARGET=github/rwdevlead`), and applied (`make apply TARGET=github/rwdevlead`) the `Winemakerssoftware` archive and `codeowners`/`branch_protection` removal (only pre-existing `codeowners_numpicker` 404 drift remains); verified `make plan TARGET=github/realworlddevelopers` has zero drift; merged PR #38 into `main`.
- Created branch `chore/archive-rwd-toolbox-conversion`, updated `iac/terraform/environments/github/realworlddevelopers/rwd-toolbox-conversion.tf` (`archived = true`, commented out `codeowners_rwd_toolbox_conversion` and `branch_protection_rwd_toolbox_conversion`), and validated/planned/applied cleanly via `make apply TARGET=github/realworlddevelopers` (`Apply complete! Resources: 0 added, 1 changed, 2 destroyed.`); merged PR #39 into `main`.
- Created branch `chore/transfer-rwd-infrastructure-diagram`, transferred `RWD.Infrastructure.Diagram` from `rwdevlead` to `realworlddevelopers` on GitHub, detached from `github/rwdevlead` state (`removed { destroy = false }`), imported into `github/realworlddevelopers` (`3 imported, 0 added, 2 changed, 0 destroyed`), verified zero drift (`make plan TARGET=github/realworlddevelopers` → `No changes`), and updated GitHub environment READMEs; merged PR #40 into `main`.
- Created branch `chore/transfer-rwd-poker-clock`, transferred `RWD.Poker.Clock` from `rwdevlead` to `realworlddevelopers` on GitHub, detached from `github/rwdevlead` state (`removed { destroy = false }`), imported into `github/realworlddevelopers` (`3 imported, 0 added, 2 changed, 0 destroyed`), verified zero drift, expanded `topics` (`reactjs`, `typescript`, `vite`, `tailwindcss`, `pwa`, `app`), and updated GitHub environment READMEs; merged PR #41 into `main`.
- Added durable rule to `PROJECT_CONTEXT.md` and `AI_HANDOFF.md` to review GitHub repository `topics` and make suggestions when changing code/configs in those repos.
- Created reusable `iac/terraform/modules/github/github-repository-ruleset/` module, bumped `integrations/github` to `>= 6.9.0, < 7.0.0` (`v6.13.0`) across `github/realworlddevelopers` and `github/rwdevlead`, wired additive CI (`Backend (.NET 10)`, `Frontend (React + Vite)`, `Docker Build Check`) + `CodeQL` (`errors` / `high_or_higher`) + Admin `bypass_actors` ruleset and `"docker"` topic into `RWD.Infrastructure.Diagram`, migrated `github-repository` to `github_repository_vulnerability_alerts`, and applied to both GitHub environments.

## Immediate Next Action
1. Open/merge PR for the `github-repository-ruleset` and `github_repository_vulnerability_alerts` changes into `main`.
2. **Future / Deferred:**
   - More repositories will adopt the `github-repository-ruleset` setup (CI status checks + CodeQL gating + Admin bypass) in the future.
   - `NumPicker` (`rwdevlead/NumPicker`): Standardize `master` -> `main` and review `topics` (`["mvc"]`) when next pushing code to that repository (resolving the pre-existing `codeowners_numpicker` 404 drift).
   - `nebula-sync`: Next time `make nebula` is run, check whether a newer release of `ghcr.io/lovelaze/nebula-sync` (currently pinned to `v0.11.2`) should be adopted.
