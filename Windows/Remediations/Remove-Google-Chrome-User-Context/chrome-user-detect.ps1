$path = Resolve-Path "$env:LocalAppData\Google\Chrome\Application\chrome.exe" -ErrorAction SilentlyContinue

if ($null -ne $path) {
    Write-Error "Google Chrome User Context Detected"
    Exit 1
}
else {
    Write-Host "No Google Chrome user context"
    Exit 0
}