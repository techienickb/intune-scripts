<#PSScriptInfo
.VERSION 2.0.0
.AUTHOR Nick Brown
.DESCRIPTION Detects if Custom Background/Wallpaper has been set and is up to date based on the blob storage
.COMPANYNAME Jisc
.COPYRIGHT GPL
.PROJECTURI https://github.com/Eduserv/intune-scripts
#>
$blob = "some blog/website"
$wallpaper = "2023ThemingTemplateMicrosoftTeamsRoom.jpg"

function Invoke-CheckFile {
    param (
        [String]$Identity
    )
    if (Test-Path $Identity) {
        $current = Get-Item (Join-Path C:\Users\Skype\AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\ $Identity)
        $new = Get-Item (Join-Path $env:TEMP $Identity)
        if ($current.Length -eq $new.Length) {
            return $true
        }
    }

    return $false
}

$users = Get-ChildItem C:\Users -Directory | Where-Object Name -notin @("Admin", "Public")

$uptodate = $false

Invoke-WebRequest -Uri "$blob/$wallpaper" -OutFile (Join-Path $env:TEMP $wallpaper) -UseBasicParsing
Invoke-WebRequest -Uri "$blob/tablet.jpg" -OutFile (Join-Path $env:TEMP "tablet.jpg") -UseBasicParsing

foreach ($user in $users) {
    if (Test-Path (Join-Path $user.FullName "AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\")) {
        Write-Output "Teams Room Customizations detected for user $($user.Name)"
        $uptodate = (Invoke-CheckFile $wallpaper) -and (Invoke-CheckFile "tablet.jpg")
    }
}

Remove-Item (Join-Path $env:TEMP $wallpaper)
Remove-Item (Join-Path $env:TEMP "tablet.jpg")

if ($uptodate) {
    Write-Output "Teams Rooms Customizations up-to-date"
    Exit 0
} else {
    Write-Output "Teams Rooms Customizations not up-to-date"
    Exit 1
}