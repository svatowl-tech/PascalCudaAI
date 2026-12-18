$gh="C:\Program Files\GitHub CLI\gh.exe"
$tok = ("protocol=https`nhost=github.com`n`n" | git credential fill 2>$null) -match "^password=" | ForEach-Object{$_ -replace "^password=",""}
$env:GH_TOKEN = $tok
foreach($img in @('freefield-pascal','comfyui-pascal')){
  $r = '{"visibility":"public"}' | & $gh api --method PATCH "users/svatowl-tech/packages/container/$img" --input - 2>&1
  Write-Output "$img => $r"
}
