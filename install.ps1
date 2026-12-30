$ErrorActionPreference = "Stop"
$repo = "sudu-mahaththaya/TBlood"
$asset = "throne-blood-windows-x64.exe"
$out = "$env:USERPROFILE\Downloads\tblood.exe"
$url = "https://github.com/$repo/releases/latest/download/$asset"
Write-Host "Downloading TBlood..."
Invoke-WebRequest -Uri $url -OutFile $out
Write-Host "Saved to $out"
Write-Host "Double-click the file to run it."
