#Source: https://github.com/Eduserv/intune-scripts
$uninstallversions = @("5.0", "6.0", "7.0", "8.0", "9.0")
$ProgramName = "Microsoft.DotNet.UninstallTool"

# resolve winget_exe
$winget_exe = Resolve-Path "C:\Program Files\WindowsApps\Microsoft.DesktopAppInstaller_*_*__8wekyb3d8bbwe\winget.exe"
if ($winget_exe.count -gt 1) {
    $winget_exe = $winget_exe[-1].Path
}

if (!$winget_exe) {
    Write-Error "Winget not installed"
}
else {
    $wingetPrg_Existing = & $winget_exe list --id $ProgramName --exact --accept-source-agreements
    if ($wingetPrg_Existing -like "*$ProgramName*") {
        Write-Verbose "Found $ProgramName"
    }
    else {
        & $winget_exe install --id $ProgramName  --source winget
    }
}

$dcu = Resolve-Path "c:\program files*\dotnet-core-uninstall\dotnet-core-uninstall.exe"

$installed = & "$dcu" list

foreach ($version in $uninstallversions) {
    if ($installed -match "$version") {
        Write-Output "$version found to uninstall"
        exit 1
    }
}

Write-Output "No versions found to uninstall"
exit 0