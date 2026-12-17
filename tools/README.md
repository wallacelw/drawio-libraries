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
