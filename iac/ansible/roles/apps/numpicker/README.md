# apps/numpicker

Deploys [RWD.NumPicker](https://github.com/RealWorldDevelopers/RWD.NumPicker) via Docker Compose on hosts in the `numpicker` inventory group (`dev-docker-02`), with Infisical-managed `.env` secret injection and HTTPS termination via Traefik.

---

## Requirements

- Docker Engine and Compose v2 (`docker/engine`, `docker/compose`)
- Infisical secret path `/ansible/numpicker` (`SODA_APP_TOKEN`)
- Traefik route configured for `{{ numpicker.domain }}` (handled in `apps/traefik` `dynamic.yml.j2`) and corresponding Pi-hole DNS record

---

## Variables

### Role Defaults (`defaults/main.yml`)

| Variable | Description | Default |
| :--- | :--- | :--- |
| `numpicker_image` | GHCR container image repository | `"ghcr.io/realworlddevelopers/rwd.numpicker"` |
| `numpicker_tag` | Container image tag | `"latest"` |
| `numpicker_base_dir` | Host directory for `docker-compose.yml` and `.env` | `"{{ docker_base_dir }}/{{ numpicker.container }}"` |

### Group Variables (`inventories/group_vars/docker_hosts.yml`)

- `numpicker`: `{ container: numpicker-d02, domain: "numpicker-d02.local.rwdevs.com", port: 8083 }`
- `shared_timezone`, `docker_base_dir`

---

## Infisical Secrets

- `/ansible/numpicker`:
  - `SODA_APP_TOKEN`: Optional Socrata Open Data (`data.ny.gov`) app token to avoid anonymous API rate limits.

---

## Dependencies

- `infisical_secrets`
- `community.docker` collection

---

## Example

```yaml
- name: Deploy NumPicker
  hosts: numpicker
  become: true
  vars:
    infisical_secret_paths:
      - "/ansible/numpicker"
  roles:
    - infisical_secrets
    - apps/numpicker
    - docker/image_cleanup
```

---

## Make Targets

```bash
make numpicker-check
make numpicker
```

---

## Notes

- Publishes `{{ numpicker.port }}:8080`, sets `ASPNETCORE_ENVIRONMENT=Production`, `ASPNETCORE_URLS=http://+:8080`, `NumPicker__Soda__AppToken`, and `TZ`, configures `json-file` logging (`10m`, max `3`), and opts into Watchtower update notifications (`com.centurylinklabs.watchtower.enable=true`).
- `.env` is rendered with `mode: "0600"` and `diff: false` so `SODA_APP_TOKEN` is never exposed in `--check --diff` output.
- Traefik terminates TLS on `dev-docker-02` for `https://{{ numpicker.domain }}` and forwards traffic to `http://{{ vms['dev-docker-02'].ip }}:{{ numpicker.port }}`.
- After deployment (`pull: always`), `tasks/main.yml` waits for `{{ numpicker.container }}` to reach `Running` state and polls `http://127.0.0.1:{{ numpicker.port }}` until HTTP `200` is returned.
