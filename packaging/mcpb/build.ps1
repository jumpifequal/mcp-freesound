$ErrorActionPreference = 'Stop'

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Build the bundle with a standard Windows user token.'
}

$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$manifestPath = Join-Path $PSScriptRoot 'manifest.json'
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$serverVersion = & python -B (Join-Path $root 'mcp-freesound.py') --version
if ($LASTEXITCODE -ne 0 -or $serverVersion -ne "$($manifest.name) $($manifest.version)") {
    throw 'The MCPB manifest name and version must match the server.'
}

$work = New-Item -ItemType Directory -Force -Path (Join-Path $root 'test/_out')
$dist = New-Item -ItemType Directory -Force -Path (Join-Path $root 'dist')
$stage = New-Item -ItemType Directory -Path (Join-Path $work.FullName ('mcpb-' + [guid]::NewGuid()))
$output = Join-Path $dist.FullName "$($manifest.name)-$($manifest.version)-windows-Claude.mcpb"

try {
    $package = New-Item -ItemType Directory -Force -Path (Join-Path $stage.FullName 'src/mcp_freesound')
    Copy-Item -LiteralPath $manifestPath -Destination $stage.FullName
    Copy-Item -LiteralPath (Join-Path $root 'mcp-freesound.py'), (Join-Path $root 'LICENSE') -Destination $stage.FullName
    Copy-Item -LiteralPath (Join-Path $root 'assets/logo.png') -Destination $stage.FullName
    Get-ChildItem -LiteralPath (Join-Path $root 'src/mcp_freesound') -File -Filter '*.py' | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $package.FullName
    }

    $npmCache = Join-Path $work.FullName 'mcpb-npm-cache'
    & npx.cmd --cache $npmCache --prefer-offline --yes --package '@anthropic-ai/mcpb@2.1.2' -- mcpb pack $stage.FullName $output
    if ($LASTEXITCODE -ne 0) {
        throw "mcpb pack failed with exit code $LASTEXITCODE."
    }
    Get-Item -LiteralPath $output
} finally {
    $resolvedStage = (Resolve-Path -LiteralPath $stage.FullName).Path
    $resolvedWork = (Resolve-Path -LiteralPath $work.FullName).Path
    if ([IO.Path]::GetDirectoryName($resolvedStage) -ieq $resolvedWork -and $resolvedStage -ieq $stage.FullName) {
        Remove-Item -LiteralPath $resolvedStage -Recurse
    }
}
