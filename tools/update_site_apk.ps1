$ErrorActionPreference = "Stop"

$projectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$apk = Join-Path $projectRoot "build\app\outputs\flutter-apk\app-debug.apk"
$site = Join-Path $projectRoot "netlify-link-site"
$target = Join-Path $site "RareGister-app-debug.apk"

if (!(Test-Path -LiteralPath $apk)) {
  throw "APK não encontrado em $apk. Rode flutter build apk --debug primeiro."
}

if (!(Test-Path -LiteralPath $site)) {
  throw "Pasta do site não encontrada em $site."
}

Copy-Item -LiteralPath $apk -Destination $target -Force
$file = Get-Item -LiteralPath $target
Write-Host "APK atualizado no site: $($file.FullName)"
Write-Host "Tamanho: $($file.Length) bytes"
