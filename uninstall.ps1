# Removes the shortcuts created by install.bat. Your ComfyUI and this folder are not touched.
$ErrorActionPreference = 'Continue'
foreach ($t in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
    $path = Join-Path $t 'ComfyLaunchPad.lnk'
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path; Write-Host "Removed: $path" }
}
Write-Host 'Shortcuts removed. You can now delete this folder if you like.'
