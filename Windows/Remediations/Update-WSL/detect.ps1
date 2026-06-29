<#
	Detects whether WSL is out of date.
	Intended for Intune detection usage.

	Exit codes:
	  0 = WSL is current / not installed / version unknown
      1 = WSL is out of date (detection = true)
#>

try {
	$wsl = Get-Command wsl.exe -ErrorAction Stop
} catch {
	Write-Output 'WSL is not installed.'
	exit 0
}

$wslstatus = & $wsl.Source --status 2>&1
#need to remove non alphanumeric characters as WSL's output isn't clean
$wslstatus1 = $wslstatus -replace "[^a-zA-Z\d\s\.]","" | Select-Object -First 1

if ($wslstatus1 -ilike '*not installed*') {
	Write-Output 'WSL is not installed.'
	exit 0
}

$FallbackMinimumRequiredVersion = [Version]'2.6.8.0'

#Get the latest release from github's API
try {
	$latestRelease = Invoke-RestMethod -Uri 'https://api.github.com/repos/microsoft/WSL/releases/latest' -Headers @{ 'User-Agent' = 'intune-wsl-detect-script' } -ErrorAction Stop
	$latestTag = "$($latestRelease.tag_name)".Trim()
	$latestTag = $latestTag.TrimStart('v', 'V')

	if (-not [Version]::TryParse($latestTag, [ref]$MinimumRequiredVersion)) {
		Write-Output "Unable to parse latest WSL release version from GitHub: $latestTag"
		exit 0
	}
} catch {
	Write-Output "Unable to get latest WSL release from GitHub. Using fallback required version: $FallbackMinimumRequiredVersion"
	$MinimumRequiredVersion = $FallbackMinimumRequiredVersion
}

#Get the version of WSL
try {
	$versionOutput = & $wsl.Source --version
} catch {
	Write-Output 'Unable to query WSL version.'
	exit 0
}

if (-not $versionOutput) {
	Write-Output 'WSL version output is empty.'
	exit 0
}

#Select the first line
$wslVersionLine = $versionOutput | Select-Object -First 1

if (-not $wslVersionLine) {
	Write-Output 'WSL version not found in command output.'
	exit 0
}

#Do some splitting to get the version number, and cleanup non numeric characters (because WSL's output isn't clean)
$rawVersion = $wslVersionLine -split ":" | Select-Object -Last 1
$rawVersion = $rawVersion.Substring($rawVersion.IndexOf(".") - 2)
$cleanedVersion = ($rawVersion.split(".") | ForEach-Object { $_ -replace "[^\d]", "" }) -Join "."

[Version]$parsedVersion = $null

if (-not [Version]::TryParse($cleanedVersion, [ref]$parsedVersion)) {
	Write-Output "Unable to parse WSL version: $cleanedVersion"
	exit 0
}

if ($parsedVersion -lt $MinimumRequiredVersion) {
	Write-Output "WSL is out of date. Installed: $parsedVersion, Required: $MinimumRequiredVersion"
	exit 1
}

Write-Output "WSL is up to date. Installed: $parsedVersion, Required: $MinimumRequiredVersion"
exit 0
