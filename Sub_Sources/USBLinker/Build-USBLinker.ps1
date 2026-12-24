#Requires -Version 5.1
<#
Compiles USBLinker.cs into the payload binary WSCore\Components\Hooks\USBLinker\USBLinker.exe
with the C# compiler bundled with .NET Framework 4.x (no SDK needed).

  powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\USBLinker\Build-USBLinker.ps1

The binary is built here, once, and committed: installations copy it as is. Compiling on each
target machine would make every copy unique to antivirus reputation and looks like "compile
after delivery", a technique antivirus engines watch for.
Run Tests\USBLinker\Test-USBLinkerNative.ps1 before committing a new build.
#>
[CmdletBinding()]
param([string]$OutputPath)

$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 leaves $PSScriptRoot empty in param() defaults.
if (-not $OutputPath) { $OutputPath = Join-Path $PSScriptRoot '..\WSCore\Components\Hooks\USBLinker\USBLinker.exe' }
$OutputPath = [IO.Path]::GetFullPath($OutputPath)
$source = Join-Path $PSScriptRoot 'USBLinker.cs'
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $compiler -PathType Leaf)) { throw "C# compiler not found: $compiler" }

# Build into a temporary file so a failed compilation never leaves a broken payload behind.
$temporary = $OutputPath + '.' + [Guid]::NewGuid().ToString('N') + '.tmp.exe'
try {
    # /noconfig: reference only what the monitor uses, so nothing else can load at run time.
    # /codepage:65001: the source is UTF-8 and its log messages carry Spanish accents.
    $output = & $compiler /nologo /noconfig /codepage:65001 /optimize+ /warn:4 /warnaserror+ /target:winexe /platform:anycpu `
        /reference:System.dll "/out:$temporary" $source 2>&1
    if ($LASTEXITCODE -ne 0) { throw ("Compilation failed:`n" + ($output -join "`n")) }
    Move-Item -LiteralPath $temporary -Destination $OutputPath -Force
}
finally {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
}

$version = [Diagnostics.FileVersionInfo]::GetVersionInfo($OutputPath)
$hash = (Get-FileHash -LiteralPath $OutputPath -Algorithm SHA256).Hash
Write-Host ('[OK] {0}' -f $OutputPath) -ForegroundColor Green
Write-Host ('     Version {0}, {1:N0} bytes, SHA-256 {2}' -f $version.FileVersion, (Get-Item -LiteralPath $OutputPath).Length, $hash)
