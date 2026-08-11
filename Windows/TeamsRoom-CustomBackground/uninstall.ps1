<#PSScriptInfo
.VERSION 2.0.0
.AUTHOR Nick Brown
.DESCRIPTION Detects if Custom Background/Wallpaper has been set and is up to date based on the blob storage
.COMPANYNAME Jisc
.COPYRIGHT GPL
.PROJECTURI https://github.com/Eduserv/intune-scripts
#>
$wallpaper = "2023ThemingTemplateMicrosoftTeamsRoom.jpg"

$users = Get-ChildItem C:\Users -Directory | Where-Object Name -notin @("Admin", "Public")

foreach ($user in $users) {
    if (Test-Path (Join-Path $user.FullName "AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\")) {
        Remove-Item (Join-Path $user.FullName "AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\tablet.jpg") -Force -Confirm:$false
        Remove-Item (Join-Path $user.FullName "AppData\Local\Packages\Microsoft.SkypeRoomSystem_8wekyb3d8bbwe\LocalState\$wallpaper") -Force -Confirm:$false
    }
}