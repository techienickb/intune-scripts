$aal = Get-ItemPropertyValue -Path "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name 'AutoAdminLogon' -ErrorAction SilentlyContinue
$defaultUserName = Get-ItemPropertyValue -Path "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name 'DefaultUserName' -ErrorAction SilentlyContinue

if ($aal -ne 1 -or $defaultUserName -ne "Skype") {
    Write-Output "Auto login is not set to Skype, remediation is needed"
    exit 1
} else {
    Write-Output "Auto login is set to Skype, no remediation is needed"
    exit 0
}