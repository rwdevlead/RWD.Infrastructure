# apps/n8n

Deploys [n8n](https://n8n.io/) Community Edition via Docker Compose on hosts in the `n8n` inventory group (`prod-docker-01`), with persistent NFS-backed SQLite storage and HTTPS termination via Traefik.

---

## Requirements

- Docker Engine and Compose v2 (`docker/engine`, `docker/compose`)
- `/mnt/docker` NFS mount
- Traefik route configured for `{{ n8n.domain }}` (handled in `apps/traefik` `dynamic.yml.j2`) and corresponding Pi-hole DNS record

---

## Variables

### Role Defaults (`defaults/main.yml`)

| Variable | Description | Default |
| :--- | :--- | :--- |
| `n8n_image` | Docker container image repository | `"n8nio/n8n"` |
| `n8n_tag` | Pinned container image tag | `"3.7.6"` |
| `n8n_base_dir` | Host directory for `docker-compose.yml` | `"{{ docker_base_dir }}/{{ n8n.container }}"` |
| `n8n_data_dir` | Persistent directory mounted to `/home/node/.n8n` (`1000:1000`) | `"{{ docker_base_mnt }}/{{ n8n.container }}"` |

### Group Variables (`inventories/group_vars/docker_hosts.yml`)

- `n8n`: `{ container: n8n-p01, domain: "n8n-p01.local.rwdevs.com", port: 5678 }`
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
- name: Deploy n8n
  hosts: n8n
  become: true
  roles:
    - role: apps/n8n
    - role: docker/image_cleanup
```

---

## Make Targets

```bash
make n8n-check
make n8n
```

---

## Notes

- Publishes `{{ n8n.port }}:5678`, uses SQLite persistence under `/home/node/.n8n`, configures `N8N_HOST`, `N8N_PROTOCOL=https`, `WEBHOOK_URL`, and `N8N_PROXY_HOPS=1` for Traefik reverse-proxying, configures `json-file` logging (`10m`, max `3`), and opts into Watchtower update notifications (`com.centurylinklabs.watchtower.enable=true`).
- Traefik terminates TLS on `dev-docker-02` for `https://{{ n8n.domain }}` and forwards traffic to `http://{{ vms['prod-docker-01'].ip }}:{{ n8n.port }}`.
- After deployment (`pull: always`), `tasks/main.yml` waits for `{{ n8n.container }}` to reach `Running` state and polls `http://127.0.0.1:{{ n8n.port }}/healthz` until HTTP `200` is returned.
