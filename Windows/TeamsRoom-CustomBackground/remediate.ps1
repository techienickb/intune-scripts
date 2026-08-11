<#PSScriptInfo
.VERSION 2.0.0
.AUTHOR Nick Brown
.DESCRIPTION Installs Custom Background/Wallpaper for Teams Rooms
.COMPANYNAME Jisc
.COPYRIGHT GPL
.PROJECTURI https://github.com/Eduserv/intune-scripts
#>
$blob = "some blog/website"
$wallpaper = "2023ThemingTemplateMicrosoftTeamsRoom.jpg"

$users = Get-ChildItem C:\Users -Directory | Where-Object Name -notin @("Admin", "Public")
foreach ($user in $users) {
    if (Test-Path (Join-Path $user.FullName "AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\")) {
        Write-Output "Teams Room Customizations detected for user $($user.Name)"
        Invoke-WebRequest -Uri "$blob/$wallpaper" -OutFile (Join-Path $user.FullName "AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\$wallpaper") -UseBasicParsing
        Invoke-WebRequest -Uri "$blob/tablet.jpg" -OutFile (Join-Path $user.FullName "AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\tablet.jpg") -UseBasicParsing
        Invoke-WebRequest -Uri "$blob/SkypeSettings.xml" -OutFile (Join-Path $user.FullName "AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\SkypeSettings.xml") -UseBasicParsing
    }
}