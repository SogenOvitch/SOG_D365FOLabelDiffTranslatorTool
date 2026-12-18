# Builds the portable versions of LabelDiffTool: the .NET runtime is inside, nothing to install on the target.
#   publish\single\LabelDiffTool.App.exe   one file to copy
#   publish\LabelDiffTool.App-folder.zip   the same as a folder, for machines that block programs unpacking to %TEMP%
# The settings are here rather than in publish profiles, so this script is all there is to read.
$ErrorActionPreference = 'Stop'
$project = Join-Path $PSScriptRoot 'src\LabelDiffTool.App\LabelDiffTool.App.csproj'
$publish = Join-Path $PSScriptRoot 'publish'

if (Test-Path $publish) { Remove-Item $publish -Recurse -Force }

$common = @('-c', 'Release', '-r', 'win-x64', '--self-contained', 'true', '-p:DebugType=none', '-nologo')

Write-Host 'Publishing the single .exe' -ForegroundColor Cyan
# Native WPF libraries are unpacked to %TEMP%\.net on first start
dotnet publish $project @common -o (Join-Path $publish 'single') `
    -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:EnableCompressionInSingleFile=true
if ($LASTEXITCODE -ne 0) { throw 'dotnet publish (single .exe) failed' }

Write-Host 'Publishing the folder version' -ForegroundColor Cyan
dotnet publish $project @common -o (Join-Path $publish 'folder') -p:PublishSingleFile=false
if ($LASTEXITCODE -ne 0) { throw 'dotnet publish (folder) failed' }

Compress-Archive -Path (Join-Path $publish 'folder\*') -DestinationPath (Join-Path $publish 'LabelDiffTool.App-folder.zip')

$exe = Get-Item (Join-Path $publish 'single\LabelDiffTool.App.exe')
$zip = Get-Item (Join-Path $publish 'LabelDiffTool.App-folder.zip')
Write-Host ("{0}  {1:N0} MB" -f $exe.FullName, ($exe.Length / 1MB)) -ForegroundColor Green
Write-Host ("{0}  {1:N0} MB" -f $zip.FullName, ($zip.Length / 1MB)) -ForegroundColor Green
