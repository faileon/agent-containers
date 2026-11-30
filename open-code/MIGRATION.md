# Migrating from the v1/v2 split

Earlier versions of this repo ran OpenCode v1 (`oc1`, image `open-code:v1`)
next to v2 (`oc2`, image `open-code:v2`). v2 kept its data in separate `*-v2`
host dirs so it would not convert v1's files. v1 is gone now: there is one
image, one launcher and the default OpenCode dirs.

## What changed

| before | now |
| --- | --- |
| `oc2`, `~/.config/oc2.env`, `OC2_*` | `oc`, `~/.config/oc.env`, `OC_*` |
| `oc1`, `open-code/Dockerfile` (v1), `migrate-v2.sh` | removed |
| `agent-base:v2`, `open-code:v2` | `agent-base`, `open-code` |
| `agent-base` (old Debian base) | `agent-base:legacy` (`base/Dockerfile.legacy`), still used by `claude-code` / `openai-codex` |
| `make open-code-v2` | `make open-code` |
| `~/.config/opencode-v2`, `~/.local/share/opencode-v2`, `~/.local/state/opencode-v2`, `~/.cache/opencode-v2` | the same paths without `-v2` |
| compose containers `opencode-v2-*` | `opencode-*` |

The server `.env` does not change. Hatchet and ntfy data live in named
volumes, so the renamed containers keep it.

## Steps (once per machine)

Run these from a host shell, not from inside an OpenCode session: the session
holds the dirs that are moved.

1. Stop everything: exit all `oc1`/`oc2` sessions. On a server, stop compose
   **before** pulling, while the old compose file is still checked out:

   ```bash
   cd open-code && docker compose --profile '*' down   # plain `down` skips profiled services
   ```

2. Pull the changes and build (does not touch your data):

   ```bash
   git pull && make open-code
   ```

3. Move the data to the default paths and rename the launcher config:

   ```bash
   for d in .config/opencode .local/share/opencode .local/state/opencode .cache/opencode; do
     [ -e ~/$d ] && mv ~/$d ~/$d-v1.bak   # old v1 data, delete when no longer needed
     mv ~/$d-v2 ~/$d
   done
   [ -f ~/.config/oc2.env ] && mv ~/.config/oc2.env ~/.config/oc.env && sed -i 's/OC2_/OC_/g' ~/.config/oc.env
   ```

   Paths stored by v2 already point to the default locations (the container
   always saw the data there), so nothing else has to change.

4. Replace the `oc1`/`oc2` links in `~/.local/bin` with `open-code/oc`, then
   start:

   ```bash
   oc                          # laptop
   docker compose up -d        # server (COMPOSE_PROFILES in .env, or --profile gpu|cpu)
   ```

5. Remove the old images:

   ```bash
   docker rmi open-code:v1 open-code:v2 agent-base:v2
   ```

`oc` refuses to start while any `*-v2` dir still exists, and warns if it finds
an `oc2.env` but no `oc.env`.
