# Changelog

## [v6.5] - 2026-12-19

### Added
- **Complete agent instructions, shipped as reviewable templates.**
  The `AGENTS.md` section that script 2 writes is no longer a thin
  pointer: it now carries the full rule set and recipes — any
  architecture/diagram request is answered with a `.drawio` file
  (never ASCII art or Mermaid), `docs/architecture.drawio` is the
  single source of truth updated in the same commit as the code
  change, and the exact icon/group recipes (marker-less data-URI
  styles, single-line base64, sibling-badge group placement, edge
  and validation rules). The package `README.md` is now the deeper
  reference (worked example with real icon bytes, group inventory,
  catalog pointers, validation, readability). Both texts live in the
  repository's [`agents/`](agents/) folder — review them on GitHub
  before installing — and all four installer scripts copy them
  verbatim; the 4x duplicated heredocs are gone. Byte-identical
  output across the bash/PowerShell twins by construction; CI lints
  the templates and the harness asserts the installed bytes equal the
  templates (and runs the bash twin for cross-twin byte parity).

### Changed
- All 11 group templates now carry `container=1` on the container
  style: in the editor, nodes dropped inside a group become children
  and travel with it.
- `--dir` / `-Dir` now accepts only `[A-Za-z0-9._-]` (no leading
  dot): the name is substituted into the `AGENTS.md` template, and
  the restricted charset keeps that substitution safe in both twins.
- The agent-doc templates come from the release tarball (or, for
  pre-v6.5 pinned refs, from raw.githubusercontent.com at the ref,
  then from main with a warning). An offline run can no longer
  restore a missing package `README.md`: it reports the package as
  incomplete and asks to re-run with network.
- CI smoke-tests the installers pinned to the pushed commit and
  lints the templates (ASCII/LF/no BOM, marker pair, real icon bytes
  in the worked example, category and group inventories).

### Fixed
- The icon recipe in the installed docs is now provably correct:
  data URIs inside a style value must be marker-less
  (`image=data:image/svg+xml,<base64>`) — draw.io splits styles on
  `;` and re-adds the marker itself at parse time; a `;base64`
  inside a style renders a blank icon. Verified against draw.io's
  source and a live headless render of the documented example.

## [v6.4] - 2026-12-19

### Changed
- All four installer scripts now default their confirmation prompts to
  **yes** — `[Y/n]` (was `[y/N]`): pressing Enter accepts the plan, an
  explicit `n` declines, and `--yes` / `-Yes` still skips prompts
  entirely. A run without a terminal still declines (a piped
  `curl | bash` / `irm | iex` with no interactive input never
  auto-installs) — the PowerShell twins now read the answer with
  `[Console]::In.ReadLine()`, which distinguishes an empty line
  (Enter = yes) from EOF (decline), where `Read-Host` could not.

## [v6.3] - 2026-12-19

### Fixed
- **The HWC Groups library now actually loads in draw.io.** Its 11
  entries shipped the raw mxGraphModel text in the `xml` field, but
  draw.io's library format requires `base64(raw-deflate(urlencode(
  model)))` — the exact inverse of draw.io's `Graph.decompress`. draw.io
  (the VS Code extension and the web app alike) could not decode the
  entries, so the groups section appeared but never loaded. The build
  now encodes group entries correctly (verified against draw.io's own
  reference encoding); this also fixes the groups in Workflow 1
  (draw.io on the web).
- `build.py` (both write mode and `--check`) now validates every
  generated library entry: `xml` entries must decode to a valid
  mxGraphModel, `data` entries must be image data URIs — the broken
  groups format can never ship silently again.

### Changed
- All 16 wired libraries now share the single entryId `hwc-shapes`
  (was one id per library). The Draw.io Integration extension groups
  custom libraries by entryId, so the one-time enable in the editor is
  now a single checkbox instead of 16. Existing installs refresh
  automatically on the next run; re-enable `hwc-shapes` once in
  More Shapes afterwards.

### Documentation
- The previously missing one-time step is now documented (READMEs
  EN/PT, the setup scripts' final output, tools/README.md): the
  extension only auto-displays its built-in General section — open a
  `.drawio`, click More Shapes (the **+** at the top of the left
  panel), check `hwc-shapes` under Custom Libraries, Apply; the
  editor remembers the choice for every diagram.
- Open `.drawio` files with the default **Draw.io** editor, not the
  experimental *Draw.io Inline Editor* the extension also registers
  (it appears in "Reopen Editor With…" but is limited).

## [v6.2] - 2026-12-18

### Added
- **Native Windows 11 support**: both one-liners now have PowerShell
  twins — `tools/setup-vscode.ps1` (editor side) and
  `tools/install-shapes.ps1` (project side). Same steps, same contracts
  (version-aware, idempotent, `.sha256`-verified, repair branch), same
  exit codes as the bash twins. Targets Windows PowerShell 5.1 (ships
  with Windows 11) and pwsh 7+; ASCII-only output so no codepage can
  mojibake it; no degraded mode (PowerShell parses the JSONC settings
  natively, so wiring is always full-fidelity).
- Windows one-liners use the standard `irm … | iex` idiom (prompts
  work; no execution-policy issue since it runs inline):
  `irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex`
  and the same for `install-shapes.ps1`.
- The twins generate **byte-identical** installs — package `README.md`,
  the `.sha256` manifest (ordinal sort = `LC_ALL=C`) and the
  `AGENTS.md` pointer section match the bash twins' output exactly, so
  an install started with one language is updated by the other.
- `tools/test-installer.ps1` — CI smoke harness: parse-checks both
  `.ps1` twins and runs them end-to-end (mocked `code` CLI, throwaway
  HOME/project, latest release) asserting the same contracts as the
  bash twins: fresh install with JSONC settings (comments, trailing
  commas, user entries kept, backup), idempotent re-run, repair,
  decline-writes-nothing, CRLF `AGENTS.md` convergence. Runs in CI on
  every push and before every release (ubuntu-latest ships pwsh).

### Fixed
- `setup-vscode.sh` under WSL no longer does work that has no effect:
  it used to install the shapes into the Linux filesystem and wire
  `~/.config/Code/User/settings.json` — which the Windows-side VS Code
  never reads (the extension is UI-kind and reads Windows-side user
  settings). It now detects WSL and points at the PowerShell one-liner
  to run on the Windows side.
- The generated package README and the `AGENTS.md` pointer section are
  now plain ASCII in all four scripts (the bash twins used em-dashes),
  keeping cross-platform output byte-identical.

### Documentation
- Workflow 3 steps 1 (Editor) and 4 (Shapes) show per-OS one-liners —
  Windows 11 (PowerShell) and Linux/macOS (bash) — in both READMEs
  (EN/PT); the bash twins' headers and usage list the PowerShell
  alternative, and `install-shapes`'s done output points at both
  editor one-liners.
- `tools/README.md` documents the twin pairs, the invocation idioms and
  the new smoke harness; the repository trees list the new files.

## [v6.1] - 2026-12-18

### Fixed (installers)
- **`install-shapes.sh`** — the anti-clobber guard now recognizes a previous
  install by its `.version`/`.sha256` markers instead of one specific
  library file, so a partial install missing that file can be **repaired**
  instead of being refused outright.
- **`install-shapes.sh`** — CRLF line endings in `AGENTS.md` (Windows
  editors) no longer make the marked pointer section a silent no-op: the
  marker logic now strips `\r`, so the section refresh actually works and
  converges.
- **`setup-vscode.sh`** — `settings.json` with **trailing commas** (valid
  JSONC, explicitly allowed by VS Code) now wires automatically instead of
  always falling back to the manual snippet.
- **`setup-vscode.sh`** — updates no longer delete files the user placed
  under the shapes directory: files to remove are derived from the old
  `.sha256` manifest (matching `install-shapes.sh`), not from a raw
  directory listing.
- **`setup-vscode.sh`** — the shapes path must now really be absolute
  (relative paths like `./shapes` were accepted); a leading `~` is
  expanded.
- Both scripts: `--ref` is validated before use; Ctrl-C cleans up the
  temporary directory; a failed integrity check after install prints a
  clear error instead of dying silently mid-progress-line.

### Added
- **`setup-vscode.sh` repair branch** — modified or missing files in an
  up-to-date install are detected against `.sha256` and offered for
  restore, mirroring what `install-shapes.sh` always did.
- Both scripts: macOS integrity support — `shasum -a 256` is used when
  `sha256sum` is absent, so the `.sha256` manifest and the repair branch
  work there too.
- **`setup-vscode.sh`** — without python3, an already-wired
  `settings.json` is detected and skipped (no more re-prompting on every
  run in that degraded mode).

### Changed
- `groups/manifest.json` (build metadata) is no longer shipped inside the
  `drawio-shapes/` package — the `.sha256` manifest covers **268** files
  (was 269); existing installs drop the file on update.
- The agent-README self-heal happens only after confirmation (or in the
  nothing-to-do exit path), so a declined run truly writes nothing.

### Documentation
- Contributing rule corrected: **any square viewBox works** (the set
  mixes 40×40 and 72×72; the build renders every icon at a fixed aspect) —
  the old "40×40, matching the set" instruction was wrong for 227 of 240
  icons.
- The `.vscode/` tree annotation no longer claims Workflow 3 uses it —
  it is a contributor convenience; Workflow 3 wires VS Code **user**
  settings.
- `descriptions.json`: stale "VIAS" acronym, CAE grammar slip, double
  `(deprecated)` mark, `cloud-native` hyphenation.
- READMEs: deduplicated idempotency caveats (each ~8 lines shorter),
  clearer 240-icon arithmetic; PT fixes (gender agreement, "Geral"
  terminology, "three steps" wording).

### CI / tooling
- `services.py --check` now also validates the README library-contents
  tables and fails loudly on missing or orphan descriptions/sources.
- `build.py --check` and `render-groups.py --check` flag orphan files
  (extra libraries, unreferenced icons, stale renderings).
- The release workflow runs **all four** drift checks before publishing
  (previously only `build.py --check`).

## [v6.0] - 2026-12-18

### Changed

- **The one-liner is now two one-liners, one per machine** — the
  v5.x script did both jobs (VS Code wiring + project shapes) with
  two prompts, which broke in the most common remote setup: the
  project lives on an SSH server, VS Code and the Draw.io
  Integration extension live on your local machine, and the
  extension (a UI extension) reads `${workspaceFolder}` file paths
  from the *local* disk — so workspace wiring written on the server
  can never load there (upstream
  [hediet/vscode-drawio#337](https://github.com/hediet/vscode-drawio/issues/337),
  open since 2024). The split resolves it:
  - **`tools/setup-vscode.sh`** (new) — the EDITOR side, run on the
    machine where you edit (Windows 11, Linux, macOS auto-detected).
    Three steps, each skipped when already in place: install VS Code
    if missing (winget `--scope user` on Windows 11, snap or the
    distro package on Linux), install the Draw.io Integration
    extension if missing (`code --install-extension`), then install
    the shapes to a path you choose (default `~/.drawio-shapes`) and
    wire them into your VS Code **user settings** — absolute file
    paths, so the libraries appear in every window, including
    Remote-SSH workspaces on other machines. `settings.json` is
    backed up before it is touched; re-runs update the shapes and
    leave the settings alone (the paths never change).
  - **`tools/install-shapes.sh`** (slimmed) — the PROJECT side, run
    from the project root on any machine. One prompt: install/
    update/restore the `drawio-shapes/` package **plus** a marked
    pointer section in the project's `AGENTS.md`. The VS Code
    check, `.vscode/settings.json` wiring and `extensions.json`
    machinery are gone (moved to the editor one-liner); the script
    no longer needs python3.

### Added

- **Agent discovery** — the package now ships an agent-facing
  `drawio-shapes/README.md` (generated with runtime counts: how to
  embed icons as base64 data-URI image nodes, how to use the group
  templates, where the full catalog lives), covered by the `.sha256`
  manifest, and `install-shapes.sh` adds a marked
  `<!-- hwc-shapes:begin/end -->` section to the project's
  `AGENTS.md` (created, appended or refreshed idempotently; user
  content untouched) so agents know the shapes exist before drawing
  anything.

## [v5.18] - 2026-12-18

### Fixed

- **Draw.io Integration extension detection** in
  `tools/install-shapes.sh` — the check previously trusted a single
  `code --list-extensions` call (falling back to `code-insiders` only
  when `code` was absent), so a machine that clearly had the extension
  could still be reported as "NOT installed" or "cannot check". The
  check now:
  - queries **every** VS Code-family CLI on PATH (`code`,
    `code-insiders`, `codium`, `cursor`, `code-oss`) — an extension
    living in a second editor is no longer missed;
  - falls back to the **extensions directories on disk**
    (`~/.vscode/extensions`, `~/.vscode-insiders`,
    `~/.vscode-oss`, `~/.vscode-server`, `~/.cursor`) — catches
    installs no CLI can see: no CLI on PATH (macOS without the
    "Install 'code' command" step), and extensions installed under a
    non-default VS Code profile;
  - reports **how** the extension was detected (which CLI or which
    directory), so the verdict is verifiable at a glance.
  The workspace-wiring prompt still opens only when the extension is
  detected — which now actually happens when it is installed.

### Changed

- usage text: stale "276 SVGs" count corrected to 240.

## [v5.17] - 2026-12-18

### Changed

- **Tag Management Service (TMS) icon corrected** to the product icon
  the docs portal actually shows on the TMS pages
  (`new-product-icon/tongyong.svg`, the rounded orange-red tile with
  white glyph) — v5.16 had shipped the icon-font glyph extracted from
  the docs portal font. Same official source family, now the exact
  asset the page renders.

## [v5.16] - 2026-12-18

Catalog-accuracy audit: every shape checked against the official
international product catalog, docs portal and product pages. **276 →
240 icons** (227 Huawei Cloud + 13 General).

### Changed

- **45 titles renamed to the official catalog names**, including:
  ModelArts Studio (MaaS) → MaaS, GaussDB(DWS) → Data Warehouse
  Service (DWS), Automatic Speech Recognition (ASR) → Short Sentence
  Recognition, Video Ingestion and Analysis Service (VIAS) → Video
  Intelligent Analysis Service, Storage Disaster Recovery Service
  (SDRS) → Business Recovery Service (BRS), MgC Edge → MgC Agent,
  CodeArts Doer → CodeArts Agent, Kafka/RabbitMQ → Distributed
  Message Service (DMS) for Kafka/for RabbitMQ, DCS for Redis →
  Distributed Cache Service (DCS), Anti-DDoS → Anti-DDoS Service
  (AAD), plus alignment fixes across every category (Content
  Moderation, EIHealth, Huawei HiLens (HiLens), Image Recognition,
  PanguLargeModels, Huawei Cloud Meeting, HUAWEI CLOUD WeLink,
  Auto Scaling, Cloud Phone Host (CPH), CloudPond, Intelligent Edge
  Cloud (IEC), Huawei Cloud Flexus, MetaStudio, Video on Demand (VOD),
  Cloud Eye, Config, NAT Gateway (NAT), Cloud Certificate & Manager
  (CCM), Scalable File Service Turbo (SFS Turbo), and more).
- **8 descriptions corrected** to the official text: AgentArts,
  Huawei Cloud Meeting, Distributed Cache Service (DCS), Application
  Operations Management (AOM), Business Recovery Service (BRS),
  MgC Agent, IoT Device Management (IoTDM, legacy — now integrated
  into IoTDA), Video Intelligent Analysis Service.
- **CBS family marked `(deprecated)`** (Conversational Bot Service,
  Question Answering Bot, Intelligent PhoneBot, CBSSA, CBSC) — sale
  discontinued 2026-11-13, offline 2027-05-30.
- **CodeArts Agent icon re-harvested** from the official product
  page (the previous artwork was wrong); the new AICS, TaurusDB for
  PostgreSQL and Tag Management Service icons are the official
  artwork from the product page, product banner and docs-portal
  icon set respectively.

### Removed

- **39 shapes not in the international catalog**: 18 services found
  nowhere official (VCP, VCT, VFP, APIHub, MTD, TCS, CGS, CMN,
  Enterprise Connect, SDWAN, Compliance Compass, MapDS, IoT
  Communication, FlexusMetastudio, FlexusInsight, Mobile App Test,
  ROMA Exchange, VIS), 2 solutions shipped as services (City
  Intelligent Twins, e-Government Intelligent Twin), and 19
  China-only services (CloudRobo, Octopus, TrafficGo, DRIS, EI
  Industrial, GeoGenius, FlexusSearch, DWR, Enterprise Mail, EDS,
  KooMap, IoT Stage, IoT Edge, OrgID, LiteOS, Kaitian MSSE/MSSI,
  Log Analysis Service — a phantom duplicate of LTS).

### Added

- **3 new services**: AICS (Compute), TaurusDB for PostgreSQL
  (Databases), Tag Management Service (Migration & O&M Management).
- **Sources section in SERVICES.md**: every service now links to
  the official page it is derived from (product page, documentation,
  or the China site for China-only services), backed by the new
  `src/sources.json`.

## [v5.15] - 2026-12-17

### Changed

- **ModelArts Versatile renamed to AgentArts** (AI category): Huawei
  Cloud upgraded and renamed the platform in February 2026 — same logo
  artwork and description, new name. The icon file
  (`src/icons/AI/AgentArts.svg`), the library entry and the SERVICES.md
  row now use the AgentArts name; existing installs pick this up as a
  normal update (1 file added, 1 removed).

## [v5.14] - 2026-12-16

### Changed

- **`tools/install-shapes.sh` realigned around check → two prompts**:
  - the script CHECKS VS Code first and reports whether the
    environment has the `code` CLI and whether the Draw.io
    Integration extension is installed; when it is not, it prints
    the marketplace link so you can install it yourself — the
    script never installs the extension (the v5.13
    `code --install-extension` step is gone)
  - prompt 1 is the workspace wiring (.vscode/settings.json +
    .vscode/extensions.json) and appears ONLY when the extension is
    really installed; otherwise the wiring step is skipped entirely
    with the suggestion above
  - prompt 2 is the drawio-shapes/ package (install / update /
    restore wording per detected state), after the version and
    integrity comparison
  - each prompt is accepted or refused independently; wiring
    accepted + package declined defers the wiring with a note, so
    settings never point at missing files

## [v5.13] - 2026-12-16

### Changed

- **`tools/install-shapes.sh` redesigned around its two jobs** — the
  plan opens with "This script does two things" and shows the full
  `drawio-shapes/` tree (per-category icon counts) before anything is
  written:
  1. `drawio-shapes/` into the project (per project) — libraries/,
     icons/, groups/, plus a `.version` marker and a `.sha256`
     integrity manifest
  2. VS Code — the Draw.io Integration extension is now actually
     installed via the `code` CLI, user-level, once per machine
     (later runs detect it and skip; without the CLI only the
     workspace recommendation is added), plus the workspace's
     settings.json/extensions.json wiring
- **Version-aware, idempotent updates and repairs** — re-running
  compares `.version` with the latest release and upgrades when
  outdated, with a real file-level diff (updated/added/removed
  counts; files removed upstream are deleted while user extras are
  preserved); verifies every file against `.sha256` and offers to
  restore modified or missing ones; up-to-date, healthy runs end with
  "Everything is up to date — nothing to do" and exit 0. The markers
  travel with the project, so a project on a new machine only
  triggers what is missing (typically the VS Code extension)

## [v5.12] - 2026-12-16

### Removed

- **`tools/install-agent.sh` deleted** — the draw.io skill install now
  follows the official documentation instead of a custom script, the
  same way the agent step points to opencode's own site. Workflow 3
  step 3 (Skill) links the official draw.io MCP server and plugins
  documentation (drawio.com/docs/manual/generate/drawio-mcp-server/),
  which covers every assistant: the draw.io plugin/skill for opencode
  and Claude Code, the hosted MCP App Server, and the `npx @drawio/mcp`
  tool server. The workflow picker reads "Editor + agent + one-liner"

## [v5.11] - 2026-12-16

### Changed

- **`tools/install-agent.sh` scoped to existing agents** — it installs
  the draw.io skill only into agents already on the system: `--agent`
  now refuses an agent that is not installed (clean error, nothing
  created) and `--agent all` is gone (the default already covers every
  detected agent). It never installs agents and never creates agent
  directories; other install routes (e.g. the Claude Code plugin
  marketplace) remain available to the user directly
- **Workflow 3 restructured into four steps** (EN/PT): 1. Editor
  (VS Code + Draw.io Integration), 2. Agent (opencode —
  opencode.ai/terminal — or the agent you already have), 3. Skill
  (the install-agent one-liner, into existing agents), 4. Shapes (the
  install-shapes one-liner); the workflow picker now reads
  "Editor + agent + two one-liners"

## [v5.10] - 2026-12-16

### Changed

- **Both installers redesigned for the terminal** — a review-then-confirm
  flow with aligned step-by-step progress and real numbers throughout
  (resolved release, tarball size, file counts per directory, per-agent
  install state):
  - `tools/install-shapes.sh` shows a plan (download/install/update,
    existing-installation state) and asks one confirmation before
    touching anything; `--yes` skips the prompt for automation
  - `tools/install-agent.sh` lists every detected agent with its skills
    path and current state (new / already installed) and asks once per
    agent tool; declined agents are skipped, `--yes` takes all
- Idempotency re-verified end to end: re-runs refresh in place
  (byte-identical skill, no duplicate sidebar entries, stale managed
  entries cleaned); colors degrade when redirected or `NO_COLOR` is
  set; prompts read `/dev/tty` so they work through `curl | bash`

## [v5.9] - 2026-12-16

### Added

- **General category** — 13 new vendor-agnostic icons in a new `HWC
  General` library: Internet, On-Premises Data Center, User, Users,
  Office, Laptop, Mobile Device, Server, Router, Firewall, Database,
  Storage and Generic Cloud. Rounded-square tiles in a single neutral
  slate with white glyphs, all exactly 40x40 fixed aspect like the rest
  of the set — the elements outside Huawei Cloud's scope without
  representing any vendor
- **2 new groups** (11 total): Enterprise DC (badged with the new
  On-Premises Data Center icon) and Huawei Cloud Stack (HCS)
- **MRS Cluster simplified** to a plain container (badge + boundary
  box); all 11 groups are now uniform 160x120 containers
- **Group renderings in SERVICES.md** — every group shape now appears
  rendered as in draw.io, via the new `tools/render-groups.py`
  (mxGraphModel to SVG, with a `--check` drift guard wired into CI)

### Changed

- Size audit: all 276 icons are exactly 40x40 fixed aspect; all 11
  groups are uniform 160x120 containers
- READMEs updated for the new counts and the General category framing
  (14 official categories + 1 vendor-agnostic)

## [v5.8] - 2026-12-15

### Changed

- **Workflow 3 slimmed down** (EN/PT): the "Agent notes" subsection was
  removed — the combo disclaimer and the install one-liners already cover
  everything it said (other agents, the skill being plain markdown, the
  optional MCP server); the README stays lean

### Fixed

- **`tools/install-agent.sh`** — reviewed for idempotency and robustness:
  target directories are now collected as positional parameters, so paths
  with spaces (common in Git Bash `$HOME`) no longer break; `--agent all`
  now really installs into all three agents even when some are already
  detected; `--help` exits 0; a missing flag value fails with a clear
  message instead of a shell error; re-runs are byte-identical (verified)
- **`tools/install-shapes.sh`** — re-runs now clean up every entry the
  script manages, including entries from older versions whose library
  was renamed or removed upstream (stale sidebar entries can no longer
  accumulate); `.vscode/settings.json` and `extensions.json` are written
  atomically so an interrupted run can never leave half-written JSON;
  `--dir .` is rejected and the script refuses to overwrite same-named
  directories that are not a previous install of these shapes (e.g.
  `--dir src` on a project with its own `src/icons`); `.vscode` existing
  as a file fails with a clear message; `--help` exits 0; missing flag
  values fail with a clear message

## [v5.7] - 2026-12-15

### Added

- **`tools/install-shapes.sh`** — one-liner that installs the shapes into
  any project workspace: the 15 libraries, all 263 SVG icons and the 9
  group templates land in `drawio-shapes/`, and the script wires up
  `.vscode/settings.json` (`hediet.vscode-drawio.customLibraries`, merged
  and deduplicated, existing keys preserved) plus the
  `hediet.vscode-drawio` recommendation. Installs the latest release by
  default (`--ref` pins a version, `--dir` renames the directory),
  idempotent, no sudo, pipe-safe — one command serving both the VS Code
  extension and the AI agent

### Changed

- **Workflow 3 restructured** (EN/PT): editor and agent are now
  prerequisites (assumed configured, with the install-agent.sh one-liner
  shown for the agent); the main step is the new install-shapes
  one-liner; VS Code + opencode is declared the documented combo with a
  disclaimer that other combinations are valid
- **jsDelivr replaced with GitHub directly** — no third-party CDN in any
  documented path anymore: `tools/links.py` now emits
  `raw.githubusercontent.com` URLs (verified: HTTP 200, CORS `*`), the
  README add-all links and the install-agent.sh one-liner follow, and
  Workflow 1 wording no longer mentions the CDN. Tarballs were already
  served by codeload.github.com

## [v5.6] - 2026-12-15

### Added

- **`tools/install-agent.sh`** — one-liner that installs the official
  draw.io skill (from `jgraph/drawio-mcp`, pinned to a commit) into your AI
  coding agent's skills directory. Auto-detects opencode, Claude Code and
  Cursor; `--agent`/`--dir` flags cover other agents. Idempotent, no sudo,
  writes only under `$HOME`

### Changed

- **Workflow 3 refactored** (EN/PT): opencode is now explicitly the
  documented example with other skill/MCP-capable agents supported; setup
  is three crisp steps (editor → shapes in the editor → shapes in the
  agent via the one-liner); agent-specific extras (opencode MCP config,
  Claude Code plugin route, generic agents) moved to an "Agent notes"
  subsection; the shapes-available-to-agents list now includes
  `tools/links.py --format json` for CDN URLs

## [v5.5] - 2026-12-15

### Changed

- **Architecture examples cleaned up**: removed the outdated
  `architecture-1.png` (stale service logos); the remaining example was
  renamed to `architecture.png` and now renders at a 480 px width instead
  of full size, matching the Workflow 2 GIF sizing

## [v5.4] - 2026-12-15

### Changed

- **`color/` renamed to `libraries/`** — the old name was a leftover from the
  removed black-and-white *line* libraries. The `(color)` suffix was also
  dropped from every library filename (`HWC AI (color).xml` →
  `HWC AI.xml`), which cleans up the group names shown in the draw.io
  Shapes panel. All tools, CI, release workflow, VS Code config and README
  links updated; one-click install links now point at `@v5.4/libraries/`
- **Workflow 2 GIFs fixed**: each GIF now sits inside its own step (the
  install GIF used to float outside the list) and both render at a
  consistent 480 px width instead of full size
- **Repository structure section** (EN/PT) now documents every file and
  folder in the project as an annotated tree, instead of a partial list

## [v5.3] - 2026-12-15

### Changed

- **Library contents is now a table** (Library | Shapes) in both READMEs,
  linking each row to its SERVICES.md section
- SERVICES.md section headings now carry their shape counts (e.g.
  `AI (50)`), shown in the jump bar and GitHub's outline
- READMEs gained **CI / Release / License badges** and a **workflow picker
  table** (web vs desktop vs VS Code) right after the intro
- Workflow 2 now shows the remove-library GIF (previously an unreferenced
  asset); both GIFs recompressed with minimal visual loss
  (1.47 MB → 778 KB, 195 KB → 106 KB)

### Added

- `tools/links.py --check` — verifies the READMEs' add-all links match the
  generated link for the latest tag; wired into CI (which now fetches full
  history so `git describe` can resolve the tag). Stale install links now
  fail the build instead of shipping 404s

## [v5.2] - 2026-12-15

### Changed

- README (EN/PT) simplified: **Library contents** is now a compact
  category index (one line per library with its shape count) instead of the
  full 263-service name lists — the per-service detail lives entirely in
  [SERVICES.md](./SERVICES.md)
- Intro tightened to two short paragraphs; dropped the historical
  black-and-white **line** libraries note (v4.0) and the group enumeration
  (both live in SERVICES.md / CHANGELOG)
- `tools/services.py --format readme` now emits the compact, language-neutral
  index used by both READMEs

## [v5.1] - 2026-12-15

### Added

- **[SERVICES.md](./SERVICES.md)** — generated per-service catalog: all 263
  icons with inline artwork and a one-line description each (official product
  page blurbs where available, hand-written one-liners for the rest), plus
  the 9 groups. Regenerate with `tools/services.py`, drift-checked in CI
- `src/descriptions.json` — description data behind SERVICES.md

### Changed

- README (EN/PT) refactored: tighter intro, and **Library contents** now
  lists every service by category (with counts), each category linking to
  its SERVICES.md section
- Repository structure section documents the new data file and generator

## [v5.0] - 2026-12-15

### Changed

- **Category taxonomy aligned with the official Huawei Cloud product
  catalog** (`huaweicloud.com/intl/en-us/product`): the 14 sidebar groups now
  mirror the official 14 categories exactly — AI, Analytics, Business
  Applications, Compute, Containers & Middleware, Content Delivery & Edge
  Computing, Databases, Developer Services, Huawei Cloud Stack, Media
  Services, Migration & O&M Management, Networking, Security, Storage
  (263 icons + 9 groups, still 15 library files)

### Restructured

- **Compute and Containers** split into official **Compute** and
  **Containers & Middleware**; **Management and Governance** + **Migration**
  merged into official **Migration & O&M Management**; **Artificial
  Intelligence** renamed to **AI**; **Security and Compliance** renamed to
  **Security**
- New official categories created from the former catch-all **Misc**:
  **Content Delivery & Edge Computing** (CDN, CloudPond, IEC, WSA) and
  **Media Services** (Live, MPC, IVM, VOD, Meta Studio, SparkRTC, VIS);
  **Huawei Cloud Stack** promoted to its own category
- **Flexus** family distributed to its members' official categories
  (Flexus/L/X → Compute, CCI → Containers & Middleware, RDS → Databases,
  Insight/Search → Analytics, Meeting → Business Applications, Metastudio →
  Media Services)
- Placement fixes per the official catalog: DNS, CMN, SDWAN → Networking;
  BCS, TCS → Security; DCS for Redis → Databases; IoT family, Koo suite,
  Kaitian workbenches → Business Applications; AppGallery Connect, HMS Core,
  APIHub → Developer Services; OrgID → Migration & O&M Management;
  KooPhone → Compute; KooSearch → Analytics; DRIS → AI

## [v4.5] - 2026-12-15

### Added

- **4 new service icons** found by auditing the official product catalog
  (`huaweicloud.com/intl/en-us/product`), closing the coverage gap to
  143/143 catalog products (263 icons total):
  - **DataArts Fabric** (Analytics) — `header-icon-v2/Analytics/DataArtsFabric.svg`
  - **AI DataLake** (Analytics) — `2026-product-new-icon/Gray/AIDataLake.svg`;
    listed in the site header menu but not on the product page
  - **Global SIM Link (GSL)** (Business Applications) — `header-icon-v2/InternetofThings/GSL.svg`
  - **Huawei Cloud Astro Zero** (Developer Services) — `header-icon-v2/DeveloperServices/AstroZero.svg`

### Changed

- One-click install links in both READMEs now pin jsDelivr to `@v4.5`

## [v4.4] - 2026-11-26

### Changed

- **Workflow 3 rewritten around AI CLI agents** (opencode, Claude Code)
  instead of GitHub Copilot: documents the opencode VS Code extension
  (`sst-dev.opencode`) or integrated terminal, the drawio skill install, the
  optional `@drawio/mcp` tool server, the Claude Code drawio plugin, and how
  agents can embed shapes directly from `src/icons/` and `src/groups/`

### Removed

- `.vscode/mcp.json` (only consumed by VS Code's native Copilot integration;
  CLI agents configure the drawio MCP server at user level instead)

## [v4.3] - 2026-11-26

### Changed

- Simplified the README install instructions to a single **add-all** option per
  workflow: one-click link on the web, release zip on draw.io Desktop, and the
  committed workspace config in VS Code. The per-category install table was
  removed; per-library links are still available through `tools/links.py`
  (`--format json` or `plain`)

## [v4.2] - 2026-11-26

### Changed

- **Removed the All-in-One library**: draw.io shows each library file as one
  flat section in the Shapes panel, so a single big file meant one long
  ungrouped list. Every workflow now uses the 15 per-category libraries —
  each appears as its own group:
  - the VS Code workspace config (`.vscode/settings.json`) loads all 15
    libraries, one sidebar group per category
  - draw.io Desktop offline installs open the files from `color/` (one-time)
  - the one-click table and install-all link are unchanged

## [v4.1] - 2026-11-26

### Added

- **All-in-One library** (`all-in-one/HWC All-in-One (color).xml`): every icon
  and group in a single file — one file to open in draw.io Desktop offline,
  one entry in the VS Code extension config, one one-click link
- **Three documented workflows** in the README (English and Portuguese):
  draw.io on the web (one-click), draw.io Desktop on Windows 11 (online or
  offline, including `winget install JGraph.Draw`), and VS Code
- **VS Code workspace config**: `.vscode/settings.json` auto-loads the
  All-in-One library into the Draw.io Integration extension,
  `.vscode/mcp.json` adds the official draw.io MCP server (inline AI diagrams
  in Copilot chat), `.vscode/extensions.json` recommends the extension
- README guidance for AI agents: drawio skill setup for OpenCode and
  Claude Code, and editing `.drawio` files as plain XML

### Changed

- CI now validates the All-in-One library too; releases package it alongside
  the per-category libraries

## [v4.0] - 2026-11-25

### Added

- **One-click installation**: the README now has a table with links that open
  app.diagrams.net with each library (or all of them at once) loaded straight
  from the jsDelivr CDN — no download, no unzip, one click
- **MRS cluster group** (Groups library): outer container with Master, Core and
  Task node-group panels and example node chips
- Artificial Intelligence: **ModelArts Studio (MaaS)**, **ModelArts Versatile**,
  **CloudRobo**
- Compute and Containers: **CCE Autopilot**, **CloudDC**
- Developer Services: **CodeArts Doer**
- Public source tree (`src/`) and build pipeline (`tools/`): every icon is now
  an editable SVG file; `tools/build.py` regenerates the XML libraries and
  `--check` validates them
- CI validates all libraries on every push; releases are built and published
  automatically on tags
- `LICENSE` (MIT, code and docs) and `NOTICE` (Huawei icon attribution)

### Changed

- Pangu renamed to **Pangu Large Models**
- Fixed icon title typos: Cloud Application Egine → Engine (CAE), Log Tank
  Servce → Service (LTS), Data Encryption Worshop → Workshop (DEW),
  FGPA → FPGA (FACS)
- README rewritten (English and Portuguese) with one-click, URL, offline and
  VS Code install instructions

### Removed

- **Legacy line (black and white) libraries** — they were no longer maintained
- Security: **Situation Awareness (SA)** — service retired; SecMaster is the
  go-forward name

## [v3.2] - 2025-01-30

### Added

- **First version to be published**
- **Flexus icon library**
- Storage/**Scalable File Service (SFS) Turbo**
- Management and Governance: **Cloud Operations Center (COC)**, **Resource Governance Center (RGC)**
- Compute and Containers/Dedicated Computing Cluster (DCC)
- Artificial Intelligence: City Intelligent Twins (iCityS), Octopus, Smart OCR
- Analytics/DataArts Insight (Modern BI)
- Security and Compliance: CodeArts Inspector, Network Detection and Response (NDR)
- Developer Services/CodeArts: Board, Defect, Governance, Modeling, Release

### Changed

- **Analytics:**
  - Data Warehouse Service (DWS) renamed to GaussDB(DWS)
  - DataArts renamed to DataArts Studio
  - Log renamed to Log Analysis Service (LOG)
- **Databases:**
  - GaussDB openGAUSS renamed to GaussDB
  - TaurusDB (GaussDB for MySQL) renamed to TaurusDB
  - GaussDB for NoSQL renamed to GeminiDB
  - GaussDB for Cassandra/Influx/Mongo/Redis renamed to GeminiDB for Cassandra/Influx/Mongo/Redis
- Compute and Containers grouped into single library
- Application, Middleware, Blockchain and App Service grouped into Middleware library
- Security and Compliance/SSL Certificate Manager (SCM) renamed to Cloud Certificate Manager (CCM)
- Content Delivery, Edge Computing, IoT, aPaaS and Video grouped into single Misc library
- Intelligence EdgeSite (IES) renamed to CloudPond (IES)
- Artificial Intelligence/Image Moderation renamed to Moderation (Image)
- Artificial Intelligence/Text Moderation renamed to Moderation (Text)
- Business Applications/Mail renamed to Enterprise Mail
- Business Applications/HaydnCSF renamed to InnoStage Workbench (HaydnCSF)
- Line/Other library renamed to Misc and incorporated icons from Content Delivery, Edge Computing and Video

### Fixed

- Groups: Huawei Cloud, Region, VPC and Subnet elements are now ungrouped, so
  icons placed inside them will not move when you resize the bounding rectangle
- Security and Compliance/Key Management Service (KMS) icon name

### Removed

- Huawei Cloud group with Huawei icon (due to not being legible)
- Artificial Intelligence: Custom OCR, DataArts Insight (Modern BI), HeatingGo, WaterGo
- Storage/Dedicated Enterprise Storage Service (DESS)
- Security and Compliance/Vulnerability Scan Service (VSS)
- Developer Services: Classroom, DevSecurity, Flow, Astro Zero
- Security and Compliance/Huawei IT Service (HIS)
- Compute: Hyper-Elastic Cloud Server (HECS), HECS Light (replaced by Flexus)

## [v3.1] - 2024-11-16

- Added CCE Group
- Added MgC Edge icon
- Added IAM Identity Center (IIC) icon
- Fixed Migration Center (MgC) icon (now with round corners)
- Changed Kaitian to MacroVerse
- Small updates

## [v3.0] - 2024-03-08

- Added Color icons
- Added Groups library
- Removed "Extended" library with one icon (moved to "Application" category)

## [v2.0] - 2023-08-22

- Icons resized to 40x40, to fit default draw.io grid size
- Added more icons, including Extended Service icons
- Libraries are now generated in an automated way

## [v1.1] - 2022-11-24

Fixed configuration lines instructions

## [v1.0] - 2022-10-13

Initial version
