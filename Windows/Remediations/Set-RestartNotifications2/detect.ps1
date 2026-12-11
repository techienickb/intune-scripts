$value = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings\" -Name RestartNotificationsAllowed2

if ($value -eq 1) { 
    Write-Host "All good"
    Exit 0
} else {
    Write-Error "RestartNotificationsAllowed2 not set"
    Exit 1
}