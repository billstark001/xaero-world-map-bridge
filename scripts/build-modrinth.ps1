[CmdletBinding()]
param(
    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$distributionDirectory = Join-Path $repositoryRoot "build/modrinth"
$versionLines = @(Get-Content -LiteralPath (Join-Path $repositoryRoot "gradle.properties") |
    Where-Object { $_ -match '^mod_version=' })
if ($versionLines.Count -ne 1) {
    throw "Expected exactly one mod_version in gradle.properties."
}
$version = $versionLines[0].Substring("mod_version=".Length)
$targetSource = Get-Content -LiteralPath (Join-Path $repositoryRoot "gradle/targets.gradle") -Raw
$targetBlocks = [regex]::Matches($targetSource, '(?ms)^    "([0-9]+\.[0-9]+(?:\.[0-9]+)?)": \[(.*?)^    \]')
$targets = @(foreach ($targetBlock in $targetBlocks) {
    $minecraft = $targetBlock.Groups[1].Value
    $loaders = @("fabric", "neoforge")
    $loaderLines = [regex]::Matches($targetBlock.Groups[2].Value, '(?m)^        loaders\s*:\s*(.*?)\r?$')
    if ($loaderLines.Count -gt 1) {
        throw "Duplicate loader declaration for Minecraft $minecraft."
    }
    if ($loaderLines.Count -eq 1) {
        $loaderDeclaration = $loaderLines[0].Groups[1].Value
        if ($loaderDeclaration -notmatch '^\[\s*"(?:fabric|neoforge)"(?:\s*,\s*"(?:fabric|neoforge)")*\s*\],?\s*$') {
            throw "Invalid loader declaration for Minecraft ${minecraft}: $loaderDeclaration"
        }
        $loaders = @([regex]::Matches($loaderDeclaration, '"([^"]+)"') |
            ForEach-Object { $_.Groups[1].Value })
        if (@($loaders | Select-Object -Unique).Count -ne $loaders.Count) {
            throw "Duplicate loader for Minecraft $minecraft."
        }
    }
    [pscustomobject]@{ Minecraft = $minecraft; Loaders = $loaders }
})
if ($targets.Count -eq 0 -or @($targets | Select-Object -ExpandProperty Minecraft -Unique).Count -ne $targets.Count) {
    throw "Expected unique Minecraft targets in gradle/targets.gradle."
}

if (-not $SkipBuild) {
    $wrapper = if ($IsWindows -or $PSVersionTable.PSEdition -eq "Desktop") { "gradlew.bat" } else { "gradlew" }
    Push-Location $repositoryRoot
    try {
        & (Join-Path $repositoryRoot $wrapper) buildAll --no-parallel
    } finally {
        Pop-Location
    }
    if ($LASTEXITCODE -ne 0) {
        throw "The complete build failed with exit code $LASTEXITCODE."
    }
}

$artifacts = @(foreach ($target in $targets) {
    $minecraft = $target.Minecraft
    foreach ($loader in $target.Loaders) {
        $fileName = "xaero-world-map-bridge-$version+$minecraft-$loader.jar"
        $artifactPath = Join-Path $repositoryRoot "versions/$loader-$minecraft/build/libs/$fileName"
        if (-not (Test-Path -LiteralPath $artifactPath -PathType Leaf)) {
            throw "Missing distributable JAR: $artifactPath"
        }
        Get-Item -LiteralPath $artifactPath
    }
})

New-Item -ItemType Directory -Path $distributionDirectory -Force | Out-Null
foreach ($staleJar in @(Get-ChildItem -LiteralPath $distributionDirectory -File -Filter "*.jar")) {
    Remove-Item -LiteralPath $staleJar.FullName -Force
}

foreach ($artifact in $artifacts) {
    Copy-Item -LiteralPath $artifact.FullName -Destination $distributionDirectory
}

Write-Host "Collected $($artifacts.Count) Modrinth upload files in $distributionDirectory"
$artifacts | ForEach-Object { Write-Host " - $($_.Name)" }
