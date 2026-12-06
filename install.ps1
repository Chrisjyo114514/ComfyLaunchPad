# ComfyLaunchPad installer: creates Desktop + Start Menu shortcuts. Nothing is copied elsewhere.
$ErrorActionPreference = 'Stop'
$dir = Split-Path -Parent $PSCommandPath

# Files downloaded from GitHub are marked as "from the internet"; unblock them
Get-ChildItem -LiteralPath $dir -Recurse -File | Unblock-File -ErrorAction SilentlyContinue

$ws = New-Object -ComObject WScript.Shell
$targets = @(
    [Environment]::GetFolderPath('Desktop'),
    [Environment]::GetFolderPath('Programs')
)
foreach ($t in $targets) {
    $path = Join-Path $t 'ComfyLaunchPad.lnk'
    $lnk = $ws.CreateShortcut($path)
    $lnk.TargetPath       = Join-Path $env:WINDIR 'System32\wscript.exe'
    $lnk.Arguments        = '"' + (Join-Path $dir 'ComfyLaunchPad.vbs') + '"'
    $lnk.WorkingDirectory = $dir
    $lnk.IconLocation     = (Join-Path $dir 'icon.ico') + ',0'
    $lnk.Description      = 'ComfyLaunchPad - start / stop ComfyUI'
    $lnk.Save()
    Write-Host "Shortcut created: $path"
}

Write-Host ''
Write-Host 'Checking your ComfyUI installation...'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir 'ComfyLaunchPad.ps1') -SelfTest
Write-Host ''
Write-Host 'Done. Opening ComfyLaunchPad...'
Start-Process -FilePath (Join-Path $env:WINDIR 'System32\wscript.exe') -ArgumentList ('"' + (Join-Path $dir 'ComfyLaunchPad.vbs') + '"')
