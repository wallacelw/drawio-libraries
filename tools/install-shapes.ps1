<#
.SYNOPSIS
install-shapes.ps1 - install the Huawei Cloud draw.io shapes into the
current project, for your AI coding agent (opencode, Claude Code,
Cursor, ...).

.DESCRIPTION
PowerShell twin of tools/install-shapes.sh (same steps, same contracts)
- this is the one to run on Windows 11. This is the PROJECT-side
one-liner (Workflow 3, step 4): it puts the shapes package into the
project and makes it discoverable to the agent -
  - drawio-shapes/ with libraries/, icons/, groups/ and an agent-facing
    README.md (how to write .drawio files with the shapes)
  - a marked pointer section in the project's AGENTS.md so agents know
    the shapes exist before drawing anything

The EDITOR side (VS Code + the Draw.io Integration extension + the
libraries in your user settings) is a separate one-liner you run on the
machine where you edit: tools/setup-vscode.ps1 (or setup-vscode.sh).

Version-aware and idempotent - safe to re-run in any project at any
time; it detects what is already done and only changes what is needed:
  - the installed version is recorded in drawio-shapes/.version and
    compared against the latest release; outdated -> safe upgrade
  - every installed file is verified against drawio-shapes/.sha256;
    modified or missing files are offered for restore, extra files
    are left alone
  - steps that are already done are reported and skipped

.EXAMPLE
irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.ps1 | iex

.EXAMPLE
powershell -ExecutionPolicy Bypass -File install-shapes.ps1
powershell -ExecutionPolicy Bypass -File install-shapes.ps1 -Ref v6.1
powershell -ExecutionPolicy Bypass -File install-shapes.ps1 -Dir my-shapes
powershell -ExecutionPolicy Bypass -File install-shapes.ps1 -Yes

Linux / macOS (bash): use the twin tools/install-shapes.sh instead.
#>
[CmdletBinding()]
param(
    [string]$Ref = '',
    [string]$Dir = 'drawio-shapes',
    [switch]$Yes,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$PSNativeCommandUseErrorActionPreference = $false
try { [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072 } catch { }

$Repo = 'wallacelw/drawio-libraries'
$Line = 42
$AG_BEGIN = '<!-- hwc-shapes:begin -->'
$AG_END = '<!-- hwc-shapes:end -->'
$AgFile = 'AGENTS.md'

# --- terminal output -----------------------------------------------------------

function Write-Hdr([string]$Text) { Write-Host $Text -ForegroundColor White }
function Write-Sub([string]$Text) { Write-Host $Text -ForegroundColor DarkGray }
function Write-Ok([string]$Text)  { Write-Host "OK: $Text" -ForegroundColor Green }

function Show-Line([string]$Label) {
    $l = "  $Label "
    $pad = '.' * [Math]::Max(0, $Line - $l.Length)
    Write-Host -NoNewline "$l$pad "
}
function Complete-Line([string]$Text) { Write-Host $Text }

function Write-Die([string]$Message) {
    Write-Host "install-shapes.ps1: $Message" -ForegroundColor Red
    exit 2
}

function Confirm-Action([string]$Question) {
    if ($Yes) { return $true }
    Write-Host -NoNewline "$Question [Y/n] "
    # ReadLine (not Read-Host): it returns '' for an empty line but $null
    # at EOF, so a run without a terminal can never auto-accept.
    $line = $null
    try { $line = [Console]::In.ReadLine() } catch { }
    if ($null -eq $line) {
        Write-Host "no (no terminal available - use -Yes to skip prompts)"
        return $false
    }
    return ($line.Trim() -notmatch '^(?i:n|no)$')
}

function Write-Usage {
    Write-Host @'
install-shapes.ps1 - install the Huawei Cloud draw.io shapes into the
current project, for your AI coding agent.

This is the PROJECT-side one-liner (Workflow 3, step 4). It installs
the drawio-shapes/ package into the project (per project):
  libraries/ (16 draw.io libraries), icons/ (240 SVGs by category),
  groups/ (11 container templates), an agent-facing README.md, plus a
  .version marker and a .sha256 integrity manifest - and adds a marked
  pointer section to the project's AGENTS.md so agents know the shapes
  exist before drawing anything.

The EDITOR side (VS Code + the Draw.io Integration extension + the
libraries in your user settings) is a separate one-liner you run on the
machine where you edit: tools/setup-vscode.ps1 (or setup-vscode.sh).

Version-aware and idempotent - safe to re-run in any project at any
time; it detects what is already done and only changes what is needed:
  - drawio-shapes/ outdated      -> safely upgrades to the latest release
  - files modified or missing     -> offers to restore them (verified
                                     against the .sha256 manifest)
  - steps already done            -> reported and skipped

Usage (from your project root):
  powershell -ExecutionPolicy Bypass -File install-shapes.ps1
  powershell -ExecutionPolicy Bypass -File install-shapes.ps1 -Ref v6.1
  powershell -ExecutionPolicy Bypass -File install-shapes.ps1 -Dir my-shapes
  powershell -ExecutionPolicy Bypass -File install-shapes.ps1 -Yes

  # or straight from the web (Windows PowerShell / pwsh):
  irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.ps1 | iex

Linux / macOS (bash): use the twin tools/install-shapes.sh instead.
'@
}

# --- small file helpers ----------------------------------------------------------

function Write-TextFile([string]$Path, [string]$Content) {
    [System.IO.File]::WriteAllText($Path, $Content, (New-Object System.Text.UTF8Encoding($false)))
}

function Get-PkgCounts([string]$Root) {
    if (-not (Test-Path -LiteralPath $Root)) { return '0 libraries, 0 icons, 0 groups' }
    $libs = @(Get-ChildItem -LiteralPath (Join-Path $Root 'libraries') -Filter '*.xml' -ErrorAction SilentlyContinue).Count
    $icons = @(Get-ChildItem -LiteralPath (Join-Path $Root 'icons') -Recurse -File -ErrorAction SilentlyContinue).Count
    $groups = @(Get-ChildItem -LiteralPath (Join-Path $Root 'groups') -Filter '*.xml' -ErrorAction SilentlyContinue).Count
    "$libs libraries, $icons icons, $groups groups"
}

# Print a list, indented, capped at 5 entries.
function Show-List([string[]]$Items, [string]$Prefix) {
    $n = 0
    foreach ($item in $Items) {
        $n++
        if ($n -le 5) { Write-Sub "$Prefix$item" }
    }
    if ($n -gt 5) { Write-Sub "$Prefix... and $($n - 5) more" }
}

# Print the directory tree the package will occupy ($Root = staged/installed root).
function Show-Tree([string]$Root) {
    $libCount = @(Get-ChildItem -LiteralPath (Join-Path $Root 'libraries') -Filter '*.xml').Count
    $iconCount = @(Get-ChildItem -LiteralPath (Join-Path $Root 'icons') -Recurse -File).Count
    $catDirs = @(Get-ChildItem -LiteralPath (Join-Path $Root 'icons') -Directory | Sort-Object Name)
    $grpCount = @(Get-ChildItem -LiteralPath (Join-Path $Root 'groups') -Filter '*.xml').Count
    Write-Sub "     $Dir/"
    Write-Sub "     |-- libraries/     $libCount draw.io libraries (.xml)"
    Write-Sub "     |-- icons/         $iconCount service SVGs in $($catDirs.Count) categories"
    for ($i = 0; $i -lt $catDirs.Count; $i++) {
        $branch = if ($i -eq $catDirs.Count - 1) { '`--' } else { '|--' }
        $c = @(Get-ChildItem -LiteralPath $catDirs[$i].FullName -Recurse -File).Count
        Write-Sub ("     |   $branch " + ($catDirs[$i].Name + '/').PadRight(36) + $c)
    }
    Write-Sub "     |-- groups/        $grpCount container templates (.xml)"
    Write-Sub "     `-- .version       $Ref marker + .sha256 integrity manifest"
}

# Agent-facing README written inside the package (counts computed from $Target).
# Content is byte-identical to what setup-vscode.sh / install-shapes.sh write.
function Write-PackageReadme([string]$Target) {
    $libCount = @(Get-ChildItem -LiteralPath (Join-Path $Target 'libraries') -Filter '*.xml').Count
    $iconCount = @(Get-ChildItem -LiteralPath (Join-Path $Target 'icons') -Recurse -File).Count
    $catCount = @(Get-ChildItem -LiteralPath (Join-Path $Target 'icons') -Directory).Count
    $grpCount = @(Get-ChildItem -LiteralPath (Join-Path $Target 'groups') -Filter '*.xml').Count
    $content = @"
# Huawei Cloud draw.io shapes

This package ships the official Huawei Cloud architecture shapes for
draw.io diagrams, from https://github.com/wallacelw/drawio-libraries
(release $Ref). Installed by the setup-vscode / install-shapes
one-liners (bash and PowerShell).

## Layout

- ``icons/<Category>/<Service>.svg`` - $iconCount service icons in $catCount
  categories (official Huawei Cloud artwork, plus 13 vendor-agnostic
  General icons)
- ``libraries/*.xml`` - $libCount draw.io libraries (one per category plus
  groups); these feed the draw.io shape sidebar for humans, see the
  repository README
- ``groups/*.xml`` - $grpCount architecture container templates (VPC,
  subnet, CCE cluster, ...) as mxGraphModel XML
- ``.version`` / ``.sha256`` - release marker + integrity manifest

## For AI agents: creating a .drawio file

1. Pick icons by service name, e.g.
   ``icons/Compute/Elastic Cloud Server (ECS).svg``. The full catalog
   with one-line descriptions per service:
   https://github.com/wallacelw/drawio-libraries/blob/main/SERVICES.md
2. Embed an icon as a base64 data-URI image node:

   <mxCell style="image;image=data:image/svg+xml,BASE64;aspect=fixed;"
     vertex="1" parent="1">
     <mxGeometry width="40" height="40" as="geometry" />
   </mxCell>

   where BASE64 is the base64 encoding of the SVG file content.
3. For containers (VPC, AZ, CCE cluster, ...), copy the mxCell from
   the matching file in groups/ into your mxGraphModel and adjust the
   labels.
4. Connect nodes with edges as usual (style="edgeStyle=orthogonalEdgeStyle;...").

Worked examples and the human workflow (VS Code + the Draw.io
Integration extension):
https://github.com/wallacelw/drawio-libraries#readme
"@
    Write-TextFile (Join-Path $Target 'README.md') ($content + "`n")
}

# --- AGENTS.md pointer section (marked, idempotent) -------------------------------

function Get-AgentsSection([string]$Target) {
    $libCount = @(Get-ChildItem -LiteralPath (Join-Path $Target 'libraries') -Filter '*.xml').Count
    $iconCount = @(Get-ChildItem -LiteralPath (Join-Path $Target 'icons') -Recurse -File).Count
    $catCount = @(Get-ChildItem -LiteralPath (Join-Path $Target 'icons') -Directory).Count
    $grpCount = @(Get-ChildItem -LiteralPath (Join-Path $Target 'groups') -Filter '*.xml').Count
    @"
$AG_BEGIN
## Diagrams - Huawei Cloud draw.io shapes

This project ships the Huawei Cloud draw.io shapes in ``$Dir/``
($iconCount service icons in $catCount categories, $libCount draw.io libraries,
$grpCount group templates). Before creating or editing any ``.drawio``
file, read ``$Dir/README.md`` - it explains the layout and how to
embed icons and group templates in draw.io XML.
$AG_END
"@
}

# AGENTS.md state: absent | present | ok (markers with current content).
# Line reads strip CRLF transparently, so a CRLF AGENTS.md (Windows
# editors) matches the markers just like an LF one; refreshing normalizes
# the file to LF.
function Get-AgentsState([string]$Section) {
    if (-not (Test-Path -LiteralPath $AgFile)) { return 'absent' }
    $lines = [System.IO.File]::ReadAllLines((Resolve-Path $AgFile).Path)
    $b = [array]::IndexOf($lines, $AG_BEGIN)
    $e = [array]::IndexOf($lines, $AG_END)
    if ($b -lt 0 -or $e -lt 0 -or $e -lt $b) { return 'absent' }
    $current = @($lines[($b + 1)..($e - 1)])
    $expected = @(($Section -split "`r?`n") | Where-Object { $_ -ne $AG_BEGIN -and $_ -ne $AG_END })
    if ($current.Count -eq $expected.Count) {
        $same = $true
        for ($i = 0; $i -lt $expected.Count; $i++) {
            if ($current[$i] -cne $expected[$i]) { $same = $false; break }
        }
        if ($same) { return 'ok' }
    }
    return 'present'
}

# apply the pointer section to AGENTS.md (create / append / refresh)
function Set-AgentsSection([string]$Section) {
    $sectionLines = [string[]]($Section -split "`r?`n")
    if (-not (Test-Path -LiteralPath $AgFile)) {
        Write-TextFile $AgFile ($Section + "`n")
        return 'created'
    }
    $path = (Resolve-Path $AgFile).Path
    $lines = [System.IO.File]::ReadAllLines($path)
    $b = [array]::IndexOf($lines, $AG_BEGIN)
    $e = [array]::IndexOf($lines, $AG_END)
    if ($b -lt 0 -or $e -lt 0 -or $e -lt $b) {
        # append with a separating blank line (raw append: existing bytes untouched)
        [System.IO.File]::AppendAllText($path, "`n" + $Section + "`n", (New-Object System.Text.UTF8Encoding($false)))
        return 'appended'
    }
    $out = New-Object System.Collections.Generic.List[string]
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($i -eq $b) { $out.AddRange($sectionLines); continue }
        if ($i -gt $b -and $i -le $e) { continue }
        $out.Add($lines[$i])
    }
    Write-TextFile $path (($out -join "`n") + "`n")
    return 'refreshed'
}

# --- sha256 manifest (portable: forward slashes, sorted by path) ------------------

function New-ShaManifest([string]$Root) {
    $paths = @()
    foreach ($d in 'libraries', 'icons', 'groups') {
        $base = Join-Path $Root $d
        if (Test-Path -LiteralPath $base) {
            $paths += @(Get-ChildItem -LiteralPath $base -Recurse -File | ForEach-Object {
                $_.FullName.Substring($Root.Length + 1) -replace '\\', '/'
            })
        }
    }
    $paths += 'README.md'
    $lines = [string[]]($paths | ForEach-Object {
        (Get-FileHash -Algorithm SHA256 -Path (Join-Path $Root $_)).Hash.ToLower() + '  ' + $_
    })
    # ordinal (byte) sort of the path column = LC_ALL=C sort in the bash twins
    $keys = [string[]]($lines | ForEach-Object { ($_ -split '  ', 2)[1] })
    [Array]::Sort($keys, $lines, [StringComparer]::Ordinal)
    ($lines -join "`n") + "`n"
}

function Get-ManifestPaths([string]$ManifestPath) {
    if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) { return @() }
    $out = @()
    foreach ($line in [System.IO.File]::ReadAllLines($ManifestPath)) {
        if ($line -match '^[0-9a-f]{64}  (.+)$') { $out += $Matches[1] }
    }
    $out
}

function Get-ManifestMap([string]$ManifestPath) {
    $map = @{}
    if (Test-Path -LiteralPath $ManifestPath -PathType Leaf) {
        foreach ($line in [System.IO.File]::ReadAllLines($ManifestPath)) {
            if ($line -match '^([0-9a-f]{64})  (.+)$') { $map[$Matches[2]] = $Matches[1] }
        }
    }
    $map
}

# Verify every file in a manifest: returns Modified / Missing path lists.
function Test-ShaManifest([string]$Root, [string]$ManifestPath) {
    $modified = @(); $missing = @()
    foreach ($line in [System.IO.File]::ReadAllLines($ManifestPath)) {
        if ($line -match '^([0-9a-f]{64})  (.+)$') {
            $h = $Matches[1]; $p = $Matches[2]
            $full = Join-Path $Root $p
            if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { $missing += $p; continue }
            if ((Get-FileHash -Algorithm SHA256 -Path $full).Hash.ToLower() -ne $h) { $modified += $p }
        }
    }
    [pscustomobject]@{ Modified = $modified; Missing = $missing }
}

try {
    if ($Help) { Write-Usage; exit 0 }

    # --- guards (before any output) ------------------------------------------------
    if ([string]::IsNullOrWhiteSpace($Dir)) { Write-Die '-Dir needs a value' }
    if ($Dir -eq '.' -or $Dir -match '[/\\]' -or $Dir -match '\.\.') {
        Write-Die '-Dir must be a simple name inside the project'
    }
    if ((Test-Path -LiteralPath $Dir) -and -not (Test-Path -LiteralPath $Dir -PathType Container)) {
        Write-Die "'$Dir' exists and is not a directory"
    }
    if ($Ref -and (($Ref -match '[^A-Za-z0-9._/-]') -or ($Ref -match '\.\.'))) {
        Write-Die "-Ref must be a tag or branch name (got: $Ref)"
    }
    # Refuse to clobber same-named directories that are not a previous
    # install of these shapes (e.g. -Dir src on a project with src/icons).
    # A previous install is recognized by its markers (.version/.sha256) -
    # not by any one content file, so a partial install can still be repaired.
    if ((Test-Path -LiteralPath (Join-Path $Dir 'libraries')) -or
        (Test-Path -LiteralPath (Join-Path $Dir 'icons')) -or
        (Test-Path -LiteralPath (Join-Path $Dir 'groups'))) {
        if (-not ((Test-Path -LiteralPath (Join-Path $Dir '.version')) -or
                  (Test-Path -LiteralPath (Join-Path $Dir '.sha256')))) {
            Write-Die "refusing to overwrite '$Dir' - it already contains libraries/icons/groups that are not these shapes; pick another -Dir"
        }
    }
    $cwd = (Get-Location).Path
    if ($cwd -eq $HOME -or $cwd -eq [System.IO.Path]::GetPathRoot($cwd)) {
        Write-Die "run this from your project root, not $cwd"
    }

    $Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('hwc-install-' + [System.IO.Path]::GetRandomFileName())
    New-Item -ItemType Directory -Path $Tmp -Force | Out-Null

    Write-Hdr 'Huawei Cloud draw.io shapes'
    Write-Sub "  project: $cwd"
    Write-Host ''

    # --- resolve the release to install -------------------------------------------
    if (-not $Ref) {
        Show-Line 'Resolving latest release'
        $latest = $null
        try {
            $req = [System.Net.HttpWebRequest]::Create("https://github.com/$Repo/releases/latest")
            $req.AllowAutoRedirect = $false
            $req.UserAgent = 'hwc-install'
            $resp = $req.GetResponse()
            $latest = $resp.Headers['Location']
            $resp.Close()
        } catch { }
        if (-not $latest) {
            Write-Host ''
            Write-Die 'could not reach github.com to resolve the latest release'
        }
        $Ref = ($latest -split '/')[-1]
        if ($Ref -notmatch '^v') {
            Write-Host ''
            Write-Die "could not resolve the latest release ($latest)"
        }
        Complete-Line $Ref
    }
    else {
        Show-Line 'Release'
        Complete-Line "$Ref (pinned via -Ref)"
    }

    # --- existing installation: version marker + integrity ---------------------------
    $installed = ''
    $versionFile = Join-Path $Dir '.version'
    if (Test-Path -LiteralPath $versionFile -PathType Leaf) { $installed = (Get-Content -LiteralPath $versionFile -Raw).Trim() }
    $shaFile = Join-Path $Dir '.sha256'

    $haveSum = $false
    $modList = @(); $missList = @(); $extraList = @()
    $pkgPaths = @()
    if (Test-Path -LiteralPath $shaFile -PathType Leaf) {
        $haveSum = $true
        $verify = Test-ShaManifest $Dir $shaFile
        $modList = $verify.Modified; $missList = $verify.Missing
        $pkgPaths = Get-ManifestPaths $shaFile
        $diskPaths = @()
        foreach ($d in 'libraries', 'icons', 'groups') {
            $base = Join-Path $Dir $d
            if (Test-Path -LiteralPath $base) {
                $diskPaths += @(Get-ChildItem -LiteralPath $base -Recurse -File | ForEach-Object {
                    $_.FullName.Substring((Resolve-Path $Dir).Path.Length + 1) -replace '\\', '/'
                })
            }
        }
        $extraList = @($diskPaths | Where-Object { $pkgPaths -notcontains $_ })
    }
    $modN = @($modList).Count; $missN = @($missList).Count; $extraN = @($extraList).Count

    # Package action: new | update | repair | uptodate
    $pkg = 'new'
    if ($installed -or (Test-Path -LiteralPath (Join-Path $Dir 'libraries')) -or
        (Test-Path -LiteralPath (Join-Path $Dir 'icons')) -or
        (Test-Path -LiteralPath (Join-Path $Dir 'groups'))) {
        if ($installed -eq $Ref) {
            if ($modN -gt 0 -or $missN -gt 0) { $pkg = 'repair' } else { $pkg = 'uptodate' }
        }
        else { $pkg = 'update' }
    }

    # agent README self-heal (v5.x installs predate it): README_RESTORED is set
    # after the prompt (nothing is written before you confirm) or in the
    # nothing-to-do exit path
    $readmeRestored = $false

    # --- fetch + stage the release (before the plan, so it is exact) -----------------
    $stage = ''
    $stageManifest = ''
    $newPaths = @()
    if ($pkg -ne 'uptodate') {
        Show-Line 'Fetching release'
        $tarball = "https://codeload.github.com/$Repo/tar.gz/$Ref"
        $tmpTar = Join-Path $Tmp 'shapes.tar.gz'
        try { Invoke-WebRequest -Uri $tarball -OutFile $tmpTar -UseBasicParsing }
        catch { Write-Host ''; Write-Die "could not download $tarball" }
        $tz = & tar -tzf $tmpTar
        if ($LASTEXITCODE -ne 0 -or -not $tz) {
            Write-Host ''; Write-Die 'could not inspect the downloaded tarball'
        }
        # The tarball root directory varies with the ref (tag v5.9 -> drawio-libraries-5.9).
        $rootDir = (@($tz)[0] -split '/')[0]
        $null = & tar -xzf $tmpTar -C $Tmp "$rootDir/libraries" "$rootDir/src/icons" "$rootDir/src/groups"
        if ($LASTEXITCODE -ne 0) { Write-Host ''; Write-Die 'could not extract the downloaded tarball' }
        $stage = Join-Path $Tmp 'stage'
        New-Item -ItemType Directory -Path $stage -Force | Out-Null
        Move-Item (Join-Path $Tmp "$rootDir/libraries") (Join-Path $stage 'libraries')
        Move-Item (Join-Path $Tmp "$rootDir/src/icons") (Join-Path $stage 'icons')
        Move-Item (Join-Path $Tmp "$rootDir/src/groups") (Join-Path $stage 'groups')
        Remove-Item (Join-Path $stage 'groups/manifest.json') -Force -ErrorAction SilentlyContinue
        Write-PackageReadme $stage
        $stageManifest = New-ShaManifest $stage
        Write-TextFile (Join-Path $Tmp 'stage.sha256') $stageManifest
        $newPaths = Get-ManifestPaths (Join-Path $Tmp 'stage.sha256')
        $size = [Math]::Round((Get-Item $tmpTar).Length / 1KB)
        Complete-Line "$size KB - nothing is written before you confirm"
    }

    # --- update diff: old manifest vs new manifest -----------------------------------
    $chN = 0; $adN = 0; $rmN = 0
    if ($haveSum -and $stageManifest) {
        $oldMap = Get-ManifestMap $shaFile
        $newMap = Get-ManifestMap (Join-Path $Tmp 'stage.sha256')
        foreach ($p in $newMap.Keys) {
            if ($oldMap.ContainsKey($p)) { if ($oldMap[$p] -cne $newMap[$p]) { $chN++ } }
            else { $adN++ }
        }
        foreach ($p in $oldMap.Keys) {
            if (-not $newMap.ContainsKey($p)) { $rmN++ }
        }
    }
    $pkgTotal = 0
    if ($newPaths) { $pkgTotal = $newPaths.Count }
    elseif ($haveSum) { $pkgTotal = $pkgPaths.Count }

    # --- agent discovery status --------------------------------------------------------
    # AGENTS.md pointer state (needs the staged package when updating)
    $agSrc = if ($stage) { $stage } else { $Dir }
    $agentsSection = Get-AgentsSection $agSrc
    $agentsState = Get-AgentsState $agentsSection
    $agentsPending = ($agentsState -ne 'ok')
    $pkgPending = ($pkg -ne 'uptodate')

    # --- nothing to do? ---------------------------------------------------------------
    if (-not $pkgPending -and -not $agentsPending) {
        if ((Test-Path -LiteralPath (Join-Path $Dir 'libraries')) -and -not (Test-Path -LiteralPath (Join-Path $Dir 'README.md'))) {
            Write-PackageReadme $Dir
            Write-Sub "  $Dir/README.md - restored (was missing)"
        }
        Write-Host ''
        Write-Ok 'Everything is up to date - nothing to do.'
        if ($haveSum) {
            Write-Sub "  $Dir/ @ $Ref - $pkgTotal files verified against .sha256"
        }
        else {
            Write-Sub "  $Dir/ @ $Ref (integrity manifest not available)"
        }
        Write-Sub "  $Dir/README.md - agent instructions present"
        Write-Sub '  AGENTS.md - pointer section present'
        if ($extraN -gt 0) { Write-Sub "  note: $extraN extra file(s) in $Dir/ are not from the package (left alone)" }
        exit 0
    }

    # --- plan -------------------------------------------------------------------------
    Write-Host ''
    Write-Hdr '  It asks for one thing:'
    Write-Sub '    make the shapes available to your agent in this project'
    Write-Host ''
    Write-Sub '  this project:'
    switch ($pkg) {
        'new' {
            Write-Sub "     $Dir/ - new install @ $Ref. It will contain:"
            Show-Tree $stage
        }
        'update' {
            Write-Sub "     $Dir/ - update $(if ($installed) { $installed } else { 'existing install (no version marker)' }) -> ${Ref}:"
            if ($haveSum) {
                Write-Sub "       $pkgTotal files: $chN updated, $adN added, $rmN removed (from the release)"
            }
            else {
                Write-Sub '       full refresh (no old manifest - files dropped from the release, if any, are left in place)'
            }
            if ($modN -gt 0) {
                Write-Sub "       ! $modN locally modified file(s) will be reset to the released version:"
                Show-List $modList '         '
            }
            if ($missN -gt 0) {
                Write-Sub "       $missN missing file(s) will be restored"
            }
            if ($extraN -gt 0) {
                Write-Sub "       $extraN extra file(s) not from the package - left alone"
            }
            Show-Tree $stage
        }
        'repair' {
            Write-Sub "     $Dir/ @ $Ref - up to date, but the integrity check found:"
            if ($modN -gt 0) {
                Write-Sub "       ! $modN modified file(s) - will be restored:"
                Show-List $modList '         '
            }
            if ($missN -gt 0) {
                Write-Sub "       $missN missing file(s) - will be restored:"
                Show-List $missList '         '
            }
            if ($extraN -gt 0) {
                Write-Sub "       $extraN extra file(s) not from the package - left alone"
            }
        }
        'uptodate' {
            if ($haveSum) {
                Write-Sub "     $Dir/ @ $Ref - up to date, $pkgTotal files verified (nothing to do)"
            }
            else {
                Write-Sub "     $Dir/ @ $Ref - up to date, integrity manifest not available (nothing to do)"
            }
        }
    }
    Write-Sub '  agent discovery:'
    switch ($agentsState) {
        'ok'      { Write-Sub '     AGENTS.md - pointer already present - nothing to do' }
        'present' { Write-Sub '     AGENTS.md - will refresh the marked pointer section' }
        'absent' {
            if (Test-Path -LiteralPath $AgFile) {
                Write-Sub '     AGENTS.md - will append the marked pointer section'
            }
            else {
                Write-Sub '     AGENTS.md - will create the file with the pointer section'
            }
        }
    }

    # --- the prompt (one job: shapes + AGENTS.md pointer) ------------------------------
    $doProj = $false
    $doAgents = $false
    if ($pkgPending -or $agentsPending) {
        Write-Host ''
        switch ($pkg) {
            'new'    { $q = "Install $Dir/ @ $Ref into this project (+ AGENTS.md pointer for your agent)?" }
            'update' { $q = "Update $Dir/ to $Ref in this project (+ AGENTS.md pointer for your agent)?" }
            'repair' { $q = "Restore the modified/missing $Dir/ files in this project (+ AGENTS.md pointer for your agent)?" }
            default  { $q = 'Add the AGENTS.md pointer for your agent?' }
        }
        if (Confirm-Action $q) {
            if ($pkgPending) { $doProj = $true }
            if ($agentsPending) { $doAgents = $true }
        }
        else {
            Write-Sub "  Skipped - $Dir/ and AGENTS.md left unchanged."
        }
    }

    # self-heal the agent README on an existing install - only after consent
    # (new/update installs ship it in the package anyway)
    if (($doProj -or $doAgents) -and (Test-Path -LiteralPath (Join-Path $Dir 'libraries')) -and
        -not (Test-Path -LiteralPath (Join-Path $Dir 'README.md'))) {
        Write-PackageReadme $Dir
        $readmeRestored = $true
    }

    # --- apply: package first, then the AGENTS.md pointer -------------------------------
    if ($doProj) {
        switch ($pkg) {
            'new' {
                Show-Line '  Installing'
                New-Item -ItemType Directory -Path $Dir -Force | Out-Null
                foreach ($d in 'libraries', 'icons', 'groups') {
                    Move-Item (Join-Path $stage $d) (Join-Path $Dir $d)
                }
                Move-Item (Join-Path $stage 'README.md') (Join-Path $Dir 'README.md')
                Complete-Line (Get-PkgCounts $Dir)
            }
            'update' {
                Show-Line '  Updating'
                # copy every package file (deterministic merge), then drop
                # files the OLD package shipped that the new one does not
                # (pkg.paths = old manifest, so user extras are untouched)
                foreach ($p in $newPaths) {
                    $dest = Join-Path $Dir $p
                    $parent = Split-Path -Parent $dest
                    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
                    Copy-Item -LiteralPath (Join-Path $stage $p) -Destination $dest -Force
                }
                if ($haveSum) {
                    foreach ($p in $pkgPaths) {
                        if ($newPaths -notcontains $p) {
                            Remove-Item -LiteralPath (Join-Path $Dir $p) -Force -ErrorAction SilentlyContinue
                        }
                    }
                    foreach ($d in 'libraries', 'icons', 'groups') {
                        $base = Join-Path $Dir $d
                        if (Test-Path -LiteralPath $base) {
                            Get-ChildItem -LiteralPath $base -Recurse -Directory |
                                Sort-Object { $_.FullName.Length } -Descending |
                                Where-Object { @(Get-ChildItem -LiteralPath $_.FullName -Force).Count -eq 0 } |
                                Remove-Item -Force -ErrorAction SilentlyContinue
                        }
                    }
                }
                Complete-Line (Get-PkgCounts $Dir)
            }
            'repair' {
                Show-Line '  Restoring'
                foreach ($f in @($modList) + @($missList)) {
                    if (-not $f) { continue }
                    $dest = Join-Path $Dir $f
                    $parent = Split-Path -Parent $dest
                    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
                    Copy-Item (Join-Path $stage $f) $dest -Force
                }
                Complete-Line "$($modN + $missN) file(s) restored"
            }
        }
        Show-Line '  Stamping'
        Write-TextFile $versionFile "$Ref`n"
        Write-TextFile $shaFile $stageManifest
        Complete-Line ".version = $Ref, .sha256 ($pkgTotal files)"
        Show-Line '  Verifying'
        $verify = Test-ShaManifest $Dir $shaFile
        if ($verify.Modified.Count -eq 0 -and $verify.Missing.Count -eq 0) {
            Complete-Line "$pkgTotal files OK"
        }
        else {
            Complete-Line 'FAILED'
            Write-Die 'integrity check failed - .sha256 does not match the installed files'
        }
    }
    if ($doAgents) {
        Show-Line '  AGENTS.md'
        $agResult = Set-AgentsSection $agentsSection
        Complete-Line "$agResult - agents now find $Dir/README.md"
    }

    # --- done ------------------------------------------------------------------------------
    $applied = ($doProj -or $doAgents -or $readmeRestored)
    if (-not $applied) {
        Write-Host ''
        Write-Host 'Aborted - nothing was changed.'
        exit 1
    }

    Write-Host ''
    Write-Ok "Done - $Repo@$Ref"
    if ($doProj) {
        if ($pkgTotal -gt 0) {
            Write-Sub "  $Dir/ @ $Ref - $pkgTotal files verified"
        }
        else {
            Write-Sub "  $Dir/ @ $Ref - installed"
        }
    }
    elseif ($readmeRestored) {
        Write-Sub "  $Dir/ - up to date, README.md restored"
    }
    elseif (-not $pkgPending) {
        Write-Sub "  $Dir/ - already up to date"
    }
    else {
        Write-Sub "  $Dir/ - not changed (skipped)"
    }
    if ($doAgents) {
        Write-Sub "  AGENTS.md - pointer section written; agents read $Dir/README.md"
    }
    elseif ($agentsState -eq 'ok') {
        Write-Sub '  AGENTS.md - pointer already present'
    }
    Write-Sub "  your agent finds the shapes under $Dir/ (README.md explains the usage)"
    Write-Sub '  editor setup (VS Code + extension + libraries) is a separate one-liner:'
    Write-Sub '    Windows 11 (PowerShell):'
    Write-Sub '      irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex'
    Write-Sub '    Linux / macOS (bash):'
    Write-Sub "      curl -fsSL https://raw.githubusercontent.com/$Repo/main/tools/setup-vscode.sh | bash"
    Write-Sub '  Re-run this script any time, in any project: it detects the installed'
    Write-Sub '  version, updates when a newer release exists, restores modified or'
    Write-Sub '  missing files, and skips what is already done.'
}
finally {
    if ($Tmp -and (Test-Path -LiteralPath $Tmp)) { Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
