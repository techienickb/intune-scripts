$uninstallversions = @("5.0", "6.0", "7.0", "8.0", "9.0")

$dcu = @(Resolve-Path "c:\program files*\dotnet-core-uninstall\dotnet-core-uninstall.exe" -ErrorAction Stop)
if ($dcu.Count -ne 1) {
    throw "Expected one dotnet-core-uninstall executable, found $($dcu.Count)."
}
$dcu = $dcu[0].Path

$installed = & $dcu list
if ($LASTEXITCODE -ne 0) {
    throw "dotnet-core-uninstall list failed with exit code $LASTEXITCODE."
}
$installed

$types = @{
    ".NET Core SDKs" = "--sdk"
    ".NET Core Runtimes" = "--runtime"
    "ASP.NET Core Runtimes" = "--aspnet-runtime"
    ".NET Core Runtime & Hosting Bundles" = "--hosting-bundle"
    "Windows Desktop Runtimes" = "--windows-desktop-runtime"
}

$type = $null
$removals = @()
$seen = @{}
foreach ($line in $installed) {
    if ($line -match '^\s*(.+):\s*$') {
        $type = $types[$Matches[1].Trim()]
        continue
    }

    if ($line -notmatch '^\s*\d') {
        continue
    }

    $row = [regex]::Match($line, '^\s*(?<version>\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?)\*?(?:\s+(?<arch>x64|x86|arm64))?(?:\s+\[.*\])?\s*$', 'IgnoreCase')
    if (-not $type -or -not $row.Success) {
        throw "Unrecognized dotnet-core-uninstall list entry: $line"
    }

    $version = $row.Groups['version'].Value
    $arch = $row.Groups['arch'].Value.ToLower()
    if (($type -eq '--hosting-bundle' -and $arch) -or ($type -ne '--hosting-bundle' -and -not $arch)) {
        throw "Unexpected architecture in dotnet-core-uninstall list entry: $line"
    }
    $majorMinor = ($version -split '\.')[0..1] -join '.'
    if ($majorMinor -notin $uninstallversions) {
        continue
    }

    $key = "$type|$version|$arch"
    if (-not $seen.ContainsKey($key)) {
        $seen[$key] = $true
        $removals += [pscustomobject]@{ Type = $type; Version = $version; Architecture = $arch }
    }
}

$failed = $false
foreach ($removal in $removals) {
    $arguments = @('remove', $removal.Type, $removal.Version, '--yes')
    if ($removal.Architecture) {
        $arguments += "--$($removal.Architecture)"
    }
    Write-Output "Triggering dotnet-core-uninstall $($arguments -join ' ')"
    & $dcu @arguments
    if ($LASTEXITCODE -ne 0) {
        Write-Error "dotnet-core-uninstall $($arguments -join ' ') failed with exit code $LASTEXITCODE."
        $failed = $true
    }
}

if ($failed) {
    exit 1
}
