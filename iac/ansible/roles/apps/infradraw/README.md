# apps/infradraw

Deploys [RWD.Infrastructure.Diagram (InfraDraw)](https://github.com/RealWorldDevelopers/RWD.Infrastructure.Diagram) via Docker Compose on hosts in the `infradraw` inventory group (`prod-docker-01`), with persistent NFS-backed SQLite storage and HTTPS termination via Traefik.

---

## Requirements

- Docker Engine and Compose v2 (`docker/engine`, `docker/compose`)
- `/mnt/docker` NFS mount
- Traefik route configured for `{{ infradraw.domain }}` (handled in `apps/traefik` `dynamic.yml.j2`) and corresponding Pi-hole DNS record

---

## Variables

### Role Defaults (`defaults/main.yml`)

| Variable | Description | Default |
| :--- | :--- | :--- |
| `infradraw_image` | GHCR container image repository | `"ghcr.io/realworlddevelopers/rwd.infrastructure.diagram"` |
| `infradraw_tag` | Container image tag | `"latest"` |
| `infradraw_base_dir` | Host directory for `docker-compose.yml` | `"{{ docker_base_dir }}/{{ infradraw.container }}"` |
| `infradraw_data_dir` | Persistent directory mounted to `/data` | `"{{ docker_base_mnt }}/{{ infradraw.container }}"` |

### Group Variables (`inventories/group_vars/docker_hosts.yml`)

- `infradraw`: `{ container: infradraw-p01, domain: "infradraw-p01.local.rwdevs.com", port: 8080 }`
- `shared_timezone`, `docker_base_dir`, `docker_base_mnt`

---

## Infisical Secrets

None required.

---

## Dependencies

- `community.docker` collection

---

## Example

```yaml
- name: Deploy InfraDraw
  hosts: infradraw
  become: true
  roles:
    - role: apps/infradraw
    - role: docker/image_cleanup
```

---

## Make Targets

```bash
make infradraw-check
make infradraw
```

---

## Notes

- Publishes `{{ infradraw.port }}:8080`, sets `DATABASE_URL=sqlite:///data/homelab-hub.db` and `ASPNETCORE_ENVIRONMENT=Production`, configures `json-file` logging (`10m`, max `3`), and opts into Watchtower update notifications (`com.centurylinklabs.watchtower.enable=true`).
- Traefik terminates TLS on `dev-docker-02` for `https://{{ infradraw.domain }}` and forwards traffic to `http://{{ vms['prod-docker-01'].ip }}:{{ infradraw.port }}`.
- After deployment (`pull: always`), `tasks/main.yml` waits for `{{ infradraw.container }}` to reach `Running` state and polls `http://127.0.0.1:{{ infradraw.port }}` until HTTP `200` is returned.
