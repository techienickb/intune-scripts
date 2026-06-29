Write-Host "Setting auto login"

New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name 'AutoAdminLogon' -Value "1" -PropertyType DWORD -Force
New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name 'DefaultUserName' -Value "Skype" -PropertyType STRING -Force

if (Test-Path "c:\Rigel\OEM\SetPrimaryTap.exe") {
    Write-Host "Set Primary Tap"
    & "c:\Rigel\OEM\SetPrimaryTap.exe"
}