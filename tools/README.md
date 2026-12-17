# tools/

The `libraries/*.xml` draw.io libraries are generated from the `src/` source tree.

1. **Extract** existing libraries into `src/` (SVGs + manifests):

   ```sh
   python3 tools/extract.py
   ```

2. **Edit** icons/groups by changing files under `src/icons/` or `src/groups/`
   and updating `src/manifest.json` / `src/groups/manifest.json` as needed
   (plus `src/descriptions.json` and `src/sources.json` for the catalog
   text and official source links).

3. **Rebuild** every `libraries/*.xml` library from `src/`:

   ```sh
   python3 tools/build.py
   ```

4. **Check** for drift between `src/` and `libraries/` without writing:

   ```sh
   python3 tools/build.py --check
   ```

5. **Render** the group shapes to `img/groups/` for SERVICES.md (use
   `--check` to validate without writing):

   ```sh
   python3 tools/render-groups.py
   ```

6. **Regenerate** the per-service catalog and the README install links
   (both are checked for drift in CI — `services.py --check` also
   validates the README library-contents tables and that every
   service has a description and a source):

   ```sh
   python3 tools/services.py
   python3 tools/links.py --repo wallacelw/drawio-libraries
   ```

7. **Ship** — the two one-liners users run:

   - `tools/setup-vscode.sh` — the EDITOR side, run on the machine
     where you edit: offers to install VS Code (winget/snap/distro
     package) and the Draw.io Integration extension when missing,
     installs the shapes to a user-chosen path (default
     `~/.drawio-shapes`) and wires them into the VS Code **user**
     settings with absolute paths (backup first; applies to every
     window, including Remote-SSH workspaces). Windows 11, Linux
     and macOS are auto-detected.
   - `tools/install-shapes.sh` — the PROJECT side, run from the
     project root (any machine): installs/updates the
     `drawio-shapes/` package (libraries, icons, groups, an
     agent-facing `README.md`, `.version` + `.sha256`) and adds a
     marked pointer section to the project's `AGENTS.md` so agents
     discover the shapes. One prompt; version-aware, idempotent.

   Both scripts embed the same agent-facing README (generated with
   runtime counts) and the same `.sha256` manifest format, so a
   package installed by either one is updated by either one.
