#Requires -Version 5.1
# Run with Windows PowerShell. Exercise only CleanShaders in a disposable copy of the VBS.
# Neither the real entry point, the registry lookup nor the machine's Steam directories are used.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '..\..\WSCore\Components\Hooks\WinSlimToolbox\WinSlim_Ultra_CacheCleaner.vbs'
$temp = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\') + '\'
$root = Join-Path $temp ('.tmp-winslim-shaders-' + [guid]::NewGuid().ToString('N'))
$steam = "$root\Steam test's"
$apps = "$steam\steamapps"
$userConfig = "$steam\userdata\123\config"
$backup = "$root\Other"
$local = "$root\Local"
$state = "$local\WinSlim\ShaderHistory.json"
$vbs = "$root\Check.vbs"
$old = [DateTime]::UtcNow.AddDays(-180)
$yesterday = [DateTime]::UtcNow.AddDays(-1)
$now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$past = $now - 180 * 86400
$recent = $now - 86400
$script:passed = 0

function Assert-Shader([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "$Message. Last result: $script:report" }
    $script:passed++
    Write-Host "PASS $Message"
}
function Write-Fixture($Path, $Text) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path))
    [IO.File]::WriteAllText($Path,$Text,[Text.UTF8Encoding]::new($false))
}
function Write-Cache($Path) {
    Write-Fixture $Path 'ABCD'
    [IO.File]::SetCreationTimeUtc($Path,$old)
    [IO.File]::SetLastWriteTimeUtc($Path,$old)
    [IO.File]::SetLastAccessTimeUtc($Path,$old)
}
function Write-Libraries($Ids, [string]$Other = $backup) {
    $entries = ($Ids | ForEach-Object { '"{0}" "10"' -f $_ }) -join ' '
    $extra = if ($Other) { '"1" { "path" "' + $Other.Replace('\','\\') + '" "contentid" "5678" "apps" {} }' }
    Write-Fixture "$apps\libraryfolders.vdf" ('"libraryfolders" { "0" { "path" "' + $steam.Replace('\','\\') + '" "contentid" "1234" "apps" { ' + $entries + ' } } ' + $extra + ' }')
}
function Write-Game($Id,$Last) {
    [void][IO.Directory]::CreateDirectory("$apps\common\Game$Id")
    Write-Fixture "$apps\appmanifest_$Id.acf" ('"AppState" { "appid" "' + $Id + '" "StateFlags" "4" "installdir" "Game' + $Id + '" "LastPlayed" "' + $Last + '" }')
}
function Get-CachePath($Id) { return "$apps\shadercache\$Id\vk\file.bin" }
function Invoke-ShaderTest([switch]$Dry) {
    $arguments = @('//nologo','//T:30',$vbs)
    if ($Dry) { $arguments += '/dryrun' }
    $messages = & cscript.exe @arguments 2>&1
    if ($LASTEXITCODE) { throw "VBS failed ($LASTEXITCODE). $messages" }
    $script:report = [IO.File]::ReadAllText("$root\log.txt",[Text.Encoding]::Unicode)
    if ($script:report -notmatch 'Archivos de shaders analizados') { throw "No report. $script:report" }
}
function Set-Absence($Days) {
    $data = [IO.File]::ReadAllText($state) | ConvertFrom-Json
    $record = $data.Records | Where-Object Key -eq '1234/104'
    $record.Absent = $now - $Days * 86400L
    Write-Fixture $state ($data | ConvertTo-Json -Depth 5)
}

try {
    [void][IO.Directory]::CreateDirectory($root)
    $code = [IO.File]::ReadAllText($source,[Text.Encoding]::Unicode)
    $entry = @"
Set objFSO = CreateObject("Scripting.FileSystemObject")
Set wshShell = CreateObject("WScript.Shell")
runDir = objFSO.GetParentFolderName(WScript.ScriptFullName)
Set logStream = objFSO.CreateTextFile(runDir & "\log.txt", True, True)
psExe = wshShell.ExpandEnvironmentStrings("%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe")
localAppData = runDir & "\Local"
userProfile = runDir & "\Profile"
systemRoot = runDir & "\System"
appData = runDir & "\Roaming"
isDryRun = WScript.Arguments.Named.Exists("dryrun")
progressOn = False
lastAccessOn = False
sizeShaders = 0
totalFiles = 0
totalLocked = 0
CleanShaders
LogLine "Totals=" & totalFiles & "/" & sizeShaders & "/" & totalLocked
logStream.Close
WScript.Quit 0
"@
    $code = $code.Replace('Call Main()', $entry)
    $code = $code.Replace('steam = ShaderSteamRoot()', 'steam = runDir & "\Steam test''s"')
    $code = $code.Replace("GetProcessesByName('steam')","GetProcessesByName('WinSlimFakeSteamForTest')")
    if ($code.Contains('Call Main()') -or -not $code.Contains($entry) -or -not $code.Contains('steam = runDir') -or $code.Contains('steam = ShaderSteamRoot()')) { throw 'Isolation failed' }
    [IO.File]::WriteAllText($vbs,$code,[Text.Encoding]::Unicode)

    $shared = "$local\NVIDIA\DXCache\unchanged.bin"
    Write-Cache $shared
    [void][IO.Directory]::CreateDirectory("$backup\steamapps\common")
    $ids = @(101,102,103,104,105,106,107,108,109,110)
    Write-Libraries $ids
    foreach ($id in $ids) {
        Write-Game $id $past
        Write-Cache (Get-CachePath $id)
    }
    Write-Game 103 0
    Write-Game 105 $recent
    Write-Game 104 0
    Write-Fixture "$apps\appmanifest_106.acf" '"AppState" { "appid" "106"'
    Write-Fixture "$apps\appmanifest_107.acf" '"AppState" { "appid" "777" "StateFlags" "4" "installdir" "Game107" "LastPlayed" "1111111111" }'
    $records = ($ids | ForEach-Object {
        $when = if ($_ -eq 101) { $recent } elseif ($_ -in 103,104) { 0 } else { $past }
        '"{0}" {{ "LastPlayed" "{1}" }}' -f $_, $when
    }) -join ' '
    Write-Fixture "$userConfig\localconfig.vdf" ('"UserLocalConfigStore" { "Software" { "Valve" { "Steam" { "apps" { ' + $records + ' } } } } }')
    Write-Fixture "$steam\userdata\456\config\localconfig.vdf" ('"UserLocalConfigStore" { "Software" { "Valve" { "Steam" { "apps" { "109" { "LastPlayed" "' + $recent + '" } } } } } }')
    Write-Game 110 ($now - 89 * 86400)
    [IO.File]::SetLastAccessTimeUtc((Get-CachePath 108),$yesterday)
    Write-Cache (Get-CachePath 999)
    $fresh = "$apps\shadercache\102\vk\fresh.bin"
    Write-Fixture $fresh 'new'
    $outside = "$root\Outside"
    Write-Cache "$outside\preserve.bin"
    $junction = "$apps\shadercache\102\redirected"
    [void](New-Item -ItemType Junction -Path $junction -Target $outside)
    Invoke-ShaderTest -Dry
    Assert-Shader ($script:report -match 'Totals=1/4/0' -and [IO.File]::Exists((Get-CachePath 102))) 'Simulation predicts one four-byte deletion without changing caches'
    Assert-Shader (-not [IO.File]::Exists($state)) 'Simulation creates no history'
    Invoke-ShaderTest
    Assert-Shader ([IO.File]::Exists("$outside\preserve.bin")) 'Never descend through a junction in an eligible cache'
    [IO.Directory]::Delete($junction)
    Assert-Shader ([IO.File]::Exists((Get-CachePath 109))) 'A recent session on another Steam account protects the cache'
    Assert-Shader ([IO.File]::Exists((Get-CachePath 110))) 'An 89-day-old session is still recent'
    Assert-Shader ([IO.File]::Exists($shared) -and $script:report -match '1 cachés compartidas') 'Shared driver cache is kept without scanning its files'
    Assert-Shader ([IO.File]::Exists((Get-CachePath 101))) '180-day-old shader used yesterday according to local profile survives'
    Assert-Shader ([IO.File]::Exists((Get-CachePath 105))) 'Recent manifest overrides older profile evidence'
    Assert-Shader ([IO.File]::Exists((Get-CachePath 108))) 'Recent file access overrides old launcher data'
    Assert-Shader (-not [IO.File]::Exists((Get-CachePath 102)) -and [IO.File]::Exists($fresh) -and $script:report -match 'Totals=1/4/0') 'Idle deletion counts only old files actually removed'
    foreach ($id in 103,106,107,999) { Assert-Shader ([IO.File]::Exists((Get-CachePath $id))) "Unknown use, malformed or missing manifest stays safe for $id" }
    Assert-Shader ([IO.File]::Exists($state)) 'Confirmed installations persist'
    Write-Cache (Get-CachePath 102)
    $locked = [IO.File]::Open((Get-CachePath 102),'Open','Read','None')
    try {
        Invoke-ShaderTest
        Assert-Shader ($script:report -match 'Totals=0/0/1') 'Locked file is not counted as recovered'
    } finally { $locked.Dispose() }

    [IO.File]::Delete("$apps\appmanifest_104.acf")
    $ids = @($ids | Where-Object { $_ -ne 104 })
    Write-Libraries $ids
    [IO.Directory]::Delete("$apps\common\Game104")
    Invoke-ShaderTest
    Assert-Shader ([IO.File]::Exists((Get-CachePath 104)) -and $script:report -match 'gracia: 1') 'First confirmed absence starts a grace period'
    Set-Absence 13
    Invoke-ShaderTest
    Assert-Shader ([IO.File]::Exists((Get-CachePath 104))) 'Thirteen days do not suffice'
    Set-Absence 15
    $snapshot = [IO.File]::ReadAllText($state)
    [IO.Directory]::Delete("$backup\steamapps\common")
    Write-Cache (Get-CachePath 102)
    Invoke-ShaderTest
    Assert-Shader ([IO.File]::Exists((Get-CachePath 104)) -and [IO.File]::Exists((Get-CachePath 102)) -and [IO.File]::ReadAllText($state) -ceq $snapshot) 'A disconnected library suspends deletion and leaves history untouched'
    [void][IO.Directory]::CreateDirectory("$backup\steamapps\common")
    Write-Fixture "$backup\steamapps\appmanifest_104.acf" '"AppState" { "appid" "104" }'
    Invoke-ShaderTest -Dry
    Assert-Shader ($script:report -match 'huérfanos: 0') 'A game moved to another library is not orphaned'
    [IO.File]::Delete("$backup\steamapps\appmanifest_104.acf")
    Invoke-ShaderTest -Dry
    Assert-Shader ($script:report -match 'huérfanos: 1' -and [IO.File]::ReadAllText($state) -ceq $snapshot) 'Simulation never advances saved decisions'
    Invoke-ShaderTest
    Assert-Shader (-not [IO.File]::Exists((Get-CachePath 104)) -and $script:report -match 'huérfanos: 1') 'Confirmed uninstall beyond grace removes only the exclusive cache'
    Write-Fixture $state '{"Version":1,"Records":['
    Write-Cache (Get-CachePath 104)
    Invoke-ShaderTest
    Assert-Shader ([IO.File]::Exists((Get-CachePath 104)) -and $script:report -match 'Historial no válido') 'Corrupt history is never evidence of uninstallation'
    Write-Cache (Get-CachePath 102)
    [IO.File]::WriteAllText($vbs,$code.Replace("GetProcessesByName('WinSlimFakeSteamForTest')","GetProcessesByName('cscript')"),[Text.Encoding]::Unicode)
    Invoke-ShaderTest
    Assert-Shader ([IO.File]::Exists((Get-CachePath 102)) -and $script:report -match 'Steam está abierto') 'Running client prevents deletion'
    Write-Host "All $script:passed shader tests passed."
} finally {
    $resolved = [IO.Path]::GetFullPath($root)
    if (-not $resolved.StartsWith($temp,[StringComparison]::OrdinalIgnoreCase) -or [IO.Path]::GetFileName($resolved) -notmatch '^\.tmp-winslim-shaders-[0-9a-f]{32}$') { throw 'Unsafe cleanup path' }
    if ($junction -and [IO.Directory]::Exists($junction)) { [IO.Directory]::Delete($junction) }
    if ([IO.Directory]::Exists($resolved)) { Remove-Item -LiteralPath $resolved -Recurse -Force }
}
