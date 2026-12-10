param(
    [int]$TimeoutSeconds = 180,
    [int]$PreparationTimeoutSeconds = 600,
    [ValidatePattern('^[0-9]+\.[0-9]+(?:\.[0-9]+)?$')]
    [string[]]$MinecraftTargets = @("1.21.11", "26.1.2", "26.2", "26.3")
)

$ErrorActionPreference = "Stop"
$projectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$gradleWrapper = Join-Path $projectRoot "gradlew.bat"
$smokeLogDirectory = Join-Path $projectRoot "build/neoforge-smoke-logs"
$projectCacheDirectory = Join-Path $projectRoot "build/neoforge-smoke-cache/shared"
New-Item -ItemType Directory -Path $smokeLogDirectory -Force | Out-Null

function Stop-ProcessTree {
    param([int]$ProcessId)

    $children = @(Get-CimInstance Win32_Process -Filter "ParentProcessId = $ProcessId" -ErrorAction SilentlyContinue)
    foreach ($child in $children) {
        Stop-ProcessTree -ProcessId $child.ProcessId
    }
    Stop-Process -Id $ProcessId -Force -ErrorAction SilentlyContinue
}

foreach ($target in $MinecraftTargets) {
    $startedAt = Get-Date
    $log = Join-Path $projectRoot "run/logs/latest.log"
    $arguments = @(
        ":versions:neoforge-${target}:runClient",
        "--console=plain",
        "--no-daemon",
        "--project-cache-dir",
        $projectCacheDirectory
    )
    $runId = Get-Date -Format "yyyyMMdd-HHmmss-fff"
    $standardOutput = Join-Path $smokeLogDirectory "$target-$runId.out.log"
    $standardError = Join-Path $smokeLogDirectory "$target-$runId.err.log"
    Write-Host "Preparing NeoForge $target smoke client..."
    $process = Start-Process `
        -FilePath $gradleWrapper `
        -ArgumentList $arguments `
        -WorkingDirectory $projectRoot `
        -WindowStyle Hidden `
        -RedirectStandardOutput $standardOutput `
        -RedirectStandardError $standardError `
        -PassThru
    $passed = $false
    $failure = $null
    $clientStartedAt = $null
    $runClientPattern = '(?m)^> Task :versions:neoforge-' + [regex]::Escape($target) + ':runClient(?:\s|$)'

    try {
        $preparationDeadline = $startedAt.AddSeconds($PreparationTimeoutSeconds)
        while ($true) {
            if ($process.HasExited) {
                $phase = if ($null -eq $clientStartedAt) { "during build preparation" } else { "before the client became ready" }
                $failure = (
                    "Gradle exited $phase " +
                    "(exit $($process.ExitCode)); inspect $standardOutput and $standardError."
                )
                break
            }

            $now = Get-Date
            if ($null -eq $clientStartedAt -and (Test-Path -LiteralPath $standardOutput)) {
                if ((Get-Content -LiteralPath $standardOutput -Raw) -match $runClientPattern) {
                    $clientStartedAt = $now
                    Write-Host "NeoForge $target client task started; waiting up to $TimeoutSeconds seconds for readiness..."
                }
            }
            if ($null -eq $clientStartedAt) {
                if ($now -ge $preparationDeadline) {
                    $failure = "Build preparation timed out after $PreparationTimeoutSeconds seconds; inspect $standardOutput and $standardError."
                    break
                }
            } elseif ($now -ge $clientStartedAt.AddSeconds($TimeoutSeconds)) {
                $failure = "Client startup timed out after $TimeoutSeconds seconds; inspect $log and $standardOutput."
                break
            }

            if (Test-Path -LiteralPath $log) {
                $logItem = Get-Item -LiteralPath $log
                if ($logItem.LastWriteTime -ge $startedAt) {
                    $content = Get-Content -LiteralPath $log -Raw
                    if ($content -match "InjectionError|InvalidInjection|MixinApplyError|MixinTransformerError|\bFATAL\b") {
                        $failure = "A fatal client or Mixin error was reported in $log."
                        break
                    }
                    $bridgeLoaded = $content -match "xaero_world_map_bridge"
                    $resourcesLoaded = $content -match "mod/xaero_world_map_bridge|Reloading ResourceManager"
                    $clientReady = $content -match "Sound engine started|SoundEngine.*started"
                    if ($bridgeLoaded -and $resourcesLoaded -and $clientReady) {
                        $passed = $true
                        break
                    }
                }
            }
            Start-Sleep -Seconds 2
            $process.Refresh()
        }
    } finally {
        if (-not $process.HasExited) {
            Stop-ProcessTree -ProcessId $process.Id
            $process.WaitForExit(10000) | Out-Null
        }
    }

    if (-not $passed) {
        throw "NeoForge $target smoke test failed: $failure"
    }
    Write-Host "NeoForge $target smoke test passed."
}

Write-Host "All NeoForge startup smoke tests passed."
