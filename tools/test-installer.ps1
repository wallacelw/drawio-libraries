<#
.SYNOPSIS
test-installer.ps1 - functional smoke tests for the PowerShell installer
twins (tools/setup-vscode.ps1, tools/install-shapes.ps1).

.DESCRIPTION
Runs each script end-to-end in a throwaway HOME / project directory with
a mocked `code` CLI, against the latest published release, and asserts
the same contracts the bash twins are held to:

  setup-vscode.ps1: fresh install (package + settings wired, user entries
  kept, JSONC tolerated), idempotent re-run, repair of modified/missing
  files.
  install-shapes.ps1: fresh install (package + AGENTS.md pointer),
  idempotent re-run, decline writes nothing, CRLF AGENTS.md convergence.

Also parse-checks both scripts (zero parse errors required).

Usage (Linux/macOS - the mock `code` is a shell script):
  pwsh -NoProfile -File tools/test-installer.ps1

Used by CI (ubuntu-latest ships pwsh) so the .ps1 twins cannot drift
from the .sh twins silently.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$PSNativeCommandUseErrorActionPreference = $false

$ToolsDir = $PSScriptRoot
$SetupPs1 = Join-Path $ToolsDir 'setup-vscode.ps1'
$InstallPs1 = Join-Path $ToolsDir 'install-shapes.ps1'
$PsExe = (Get-Process -Id $PID).Path
$Failures = @()

function Write-Info([string]$Text) { Write-Host $Text -ForegroundColor Cyan }
function Write-Info2([string]$Text) { Write-Host $Text -ForegroundColor DarkGray }
function Assert([bool]$Condition, [string]$Name) {
    if ($Condition) { Write-Host "  PASS  $Name" -ForegroundColor Green }
    else { Write-Host "  FAIL  $Name" -ForegroundColor Red; $script:Failures += $Name }
}

# Run an installer script as a child process (isolated HOME/PATH/CWD).
# Returns a pscustomobject with Exit (code) and Output (string array).
function Invoke-Installer {
    param([string]$ScriptPath, [string[]]$ScriptArgs = @(), [string]$WorkDir, [string[]]$Stdin = @())
    $out = @()
    Push-Location $WorkDir
    try {
        if ($Stdin.Count -gt 0) { $out = @($Stdin | & $PsExe -NoProfile -File $ScriptPath @ScriptArgs 2>&1) }
        else { $out = @(& $PsExe -NoProfile -File $ScriptPath @ScriptArgs 2>&1) }
    }
    finally { Pop-Location }
    [pscustomobject]@{ Exit = $LASTEXITCODE; Output = $out }
}

# --- parse-check both scripts -----------------------------------------------------

Write-Info '== parse-check =='
foreach ($f in $SetupPs1, $InstallPs1) {
    $errs = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($f, [ref]$null, [ref]$errs)
    Assert (-not $errs) "parses clean: $(Split-Path -Leaf $f)"
    if ($errs) { $errs | ForEach-Object { Write-Info2 "    $($_.Extent.StartLineNumber): $($_.Message)" } }
}

# --- workspace --------------------------------------------------------------------

$Ws = Join-Path ([System.IO.Path]::GetTempPath()) ('hwc-test-' + [System.IO.Path]::GetRandomFileName())
$TestHome = Join-Path $Ws 'home'
$TestProj = Join-Path $Ws 'proj'
$MockDir = Join-Path $Ws 'mock'
$MockState = Join-Path $Ws 'installed.txt'
foreach ($d in $TestHome, $TestProj, $MockDir) { New-Item -ItemType Directory -Path $d -Force | Out-Null }

# mocked `code` CLI: --list-extensions reads $MOCK_STATE, --install-extension appends
$mockCode = Join-Path $MockDir 'code'
@'
#!/bin/sh
STATE="${MOCK_STATE:-/dev/null}"
case "$1" in
  --list-extensions) [ -f "$STATE" ] && cat "$STATE"; exit 0 ;;
  --install-extension) mkdir -p "$(dirname "$STATE")"; echo "$2" >> "$STATE"; exit 0 ;;
  *) exit 0 ;;
esac
'@ | Set-Content -Path $mockCode
& chmod +x $mockCode
Set-Content -Path $MockState -Value 'hediet.vscode-drawio'

$SavedHome = $env:HOME
$SavedPath = $env:PATH
$env:HOME = $TestHome
$env:PATH = "${MockDir}:$SavedPath"
$env:MOCK_STATE = $MockState

try {
    $shapesDir = Join-Path $TestHome '.drawio-shapes'
    $settingsFile = Join-Path $TestHome '.config/Code/User/settings.json'

    # --- setup-vscode.ps1: fresh install with JSONC settings ----------------------
    Write-Info '== setup-vscode.ps1: fresh install (JSONC settings + user entry) =='
    $settingsDir = Split-Path -Parent $settingsFile
    New-Item -ItemType Directory -Path $settingsDir -Force | Out-Null
    @'
{
    // my editor prefs
    "editor.fontSize": 14,
    "workbench.colorTheme": "dark",
    "hediet.vscode-drawio.customLibraries": [
        { "entryId": "my-own", "libName": "My shapes", "file": "/opt/my-shapes/my.xml" },
    ],
}
'@ | Set-Content -Path $settingsFile

    $r = Invoke-Installer -ScriptPath $SetupPs1 -ScriptArgs @('-Yes') -WorkDir $Ws
    Write-Info2 ($r.Output -join "`n")
    Assert ($r.Exit -eq 0) 'fresh install exits 0'
    Assert (($r.Output -join "`n") -match 'OK: Done') 'fresh install reports done'
    Assert (@(Get-ChildItem (Join-Path $shapesDir 'libraries') -Filter '*.xml').Count -eq 16) '16 libraries installed'
    Assert (@(Get-ChildItem (Join-Path $shapesDir 'icons') -Recurse -File).Count -eq 240) '240 icons installed'
    Assert (@(Get-ChildItem (Join-Path $shapesDir 'groups') -Filter '*.xml').Count -eq 11) '11 groups installed'
    Assert (Test-Path (Join-Path $shapesDir 'README.md')) 'agent README.md present'
    Assert ((Get-Content (Join-Path $shapesDir '.version') -Raw).Trim() -match '^v') 'version marker written'
    $manifestLines = @(Get-Content (Join-Path $shapesDir '.sha256') | Where-Object { $_ -match '^[0-9a-f]{64}  ' })
    Assert ($manifestLines.Count -eq 268) 'integrity manifest covers 268 files'
    $sd = Get-Content $settingsFile -Raw | ConvertFrom-Json
    $libs = @($sd.'hediet.vscode-drawio.customLibraries')
    Assert (@($libs | Where-Object { $_.entryId -like 'hwc-*' }).Count -eq 16) '16 hwc- entries wired'
    Assert (@($libs | Where-Object { $_.entryId -eq 'hwc-shapes' }).Count -eq 16) 'all entries share the hwc-shapes entryId (one More Shapes checkbox)'
    Assert (@($libs | Where-Object { $_.entryId -eq 'my-own' }).Count -eq 1) 'user entry kept'
    Assert (@(Get-Item "$settingsFile.hwc-backup-*").Count -eq 1) 'settings backup written'

    # --- setup-vscode.ps1: idempotent re-run ----------------------------------------
    Write-Info '== setup-vscode.ps1: idempotent re-run =='
    $r = Invoke-Installer -ScriptPath $SetupPs1 -ScriptArgs @('-Yes') -WorkDir $Ws
    Assert ($r.Exit -eq 0) 're-run exits 0'
    Assert (($r.Output -join "`n") -match 'nothing to do') 're-run reports nothing to do'

    # --- setup-vscode.ps1: repair ---------------------------------------------------
    Write-Info '== setup-vscode.ps1: repair =='
    Add-Content (Join-Path $shapesDir 'libraries/HWC AI.xml') 'tampered'
    Remove-Item (Join-Path $shapesDir 'icons/Compute/Elastic Cloud Server (ECS).svg') -Force
    $r = Invoke-Installer -ScriptPath $SetupPs1 -ScriptArgs @('-Yes') -WorkDir $Ws
    Write-Info2 ($r.Output -join "`n")
    Assert ($r.Exit -eq 0) 'repair exits 0'
    Assert (($r.Output -join "`n") -match 'Restoring') 'repair detects and restores'
    Assert (-not (Select-String -Path (Join-Path $shapesDir 'libraries/HWC AI.xml') -Pattern 'tampered' -Quiet)) 'modified file restored to released bytes'
    Assert (Test-Path (Join-Path $shapesDir 'icons/Compute/Elastic Cloud Server (ECS).svg')) 'missing file restored'

    # --- install-shapes.ps1: fresh install -------------------------------------------
    Write-Info '== install-shapes.ps1: fresh install =='
    $r = Invoke-Installer -ScriptPath $InstallPs1 -ScriptArgs @('-Yes') -WorkDir $TestProj
    Write-Info2 ($r.Output -join "`n")
    Assert ($r.Exit -eq 0) 'fresh install exits 0'
    Assert (($r.Output -join "`n") -match 'OK: Done') 'fresh install reports done'
    Assert (Test-Path (Join-Path $TestProj 'drawio-shapes/.version')) 'package version marker written'
    Assert (@(Get-ChildItem (Join-Path $TestProj 'drawio-shapes/icons') -Recurse -File).Count -eq 240) '240 icons in project package'
    Assert ((Get-Content (Join-Path $TestProj 'AGENTS.md') -Raw) -match 'hwc-shapes:begin') 'AGENTS.md pointer section written'

    # --- install-shapes.ps1: idempotent re-run ---------------------------------------
    Write-Info '== install-shapes.ps1: idempotent re-run =='
    $r = Invoke-Installer -ScriptPath $InstallPs1 -ScriptArgs @('-Yes') -WorkDir $TestProj
    Assert ($r.Exit -eq 0) 're-run exits 0'
    Assert (($r.Output -join "`n") -match 'nothing to do') 're-run reports nothing to do'

    # --- install-shapes.ps1: CRLF AGENTS.md convergence -------------------------------
    Write-Info '== install-shapes.ps1: CRLF AGENTS.md convergence =='
    $ag = Join-Path $TestProj 'AGENTS.md'
    (Get-Content $ag -Raw) -replace "`n", "`r`n" | Set-Content $ag -NoNewline
    $r = Invoke-Installer -ScriptPath $InstallPs1 -ScriptArgs @('-Yes') -WorkDir $TestProj
    Assert ($r.Exit -eq 0) 'CRLF re-run exits 0'
    Assert (($r.Output -join "`n") -match 'nothing to do') 'CRLF AGENTS.md still matches (state ok)'
    (Get-Content $ag -Raw) -replace 'service icons', 'ICONS HERE' | Set-Content $ag -NoNewline
    $r = Invoke-Installer -ScriptPath $InstallPs1 -ScriptArgs @('-Yes') -WorkDir $TestProj
    Write-Info2 ($r.Output -join "`n")
    Assert ($r.Exit -eq 0) 'stale refresh exits 0'
    Assert (($r.Output -join "`n") -match 'refreshed') 'stale section refreshed'
    Assert (-not ((Get-Content $ag -Raw).Contains("`r"))) 'refresh normalizes to LF'
    Assert ((Get-Content $ag -Raw) -match 'service icons') 'section content restored'

    # --- install-shapes.ps1: decline writes nothing -----------------------------------
    Write-Info '== install-shapes.ps1: decline writes nothing =='
    $proj2 = Join-Path $Ws 'proj2'
    New-Item -ItemType Directory -Path $proj2 -Force | Out-Null
    $r = Invoke-Installer -ScriptPath $InstallPs1 -ScriptArgs @() -WorkDir $proj2 -Stdin @('n')
    Write-Info2 ($r.Output -join "`n")
    Assert ($r.Exit -eq 1) 'decline exits 1'
    Assert (($r.Output -join "`n") -match 'Aborted') 'decline reports aborted'
    Assert (-not (Test-Path (Join-Path $proj2 'drawio-shapes'))) 'decline writes no package'
    Assert (-not (Test-Path (Join-Path $proj2 'AGENTS.md'))) 'decline writes no AGENTS.md'

    # --- install-shapes.ps1: Enter accepts the default ([Y/n]) ------------------------
    Write-Info '== install-shapes.ps1: Enter accepts (default yes) =='
    $proj3 = Join-Path $Ws 'proj3'
    New-Item -ItemType Directory -Path $proj3 -Force | Out-Null
    $r = Invoke-Installer -ScriptPath $InstallPs1 -ScriptArgs @() -WorkDir $proj3 -Stdin @('')
    Assert ($r.Exit -eq 0) 'empty answer (Enter) exits 0'
    Assert (($r.Output -join "`n") -match '\[Y/n\]') 'prompt shows [Y/n]'
    Assert (Test-Path (Join-Path $proj3 'drawio-shapes/.version')) 'Enter installs the package'
}
finally {
    $env:HOME = $SavedHome
    $env:PATH = $SavedPath
    Remove-Item -LiteralPath $Ws -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
if ($Failures.Count -gt 0) {
    Write-Host "SMOKE FAILED: $($Failures.Count) assertion(s):" -ForegroundColor Red
    $Failures | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}
Write-Host 'SMOKE OK: all installer smoke tests passed.' -ForegroundColor Green
exit 0
