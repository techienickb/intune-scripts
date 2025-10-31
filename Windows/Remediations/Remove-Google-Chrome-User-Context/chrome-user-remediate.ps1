$path = Resolve-Path "$env:LocalAppData\Google\Chrome\Application\*\installer\setup.exe" -ErrorAction SilentlyContinue

Start-Process $path -ArgumentList "--uninstall --channel=stable --verbose-logging --force-uninstall" 

Remove-Item "$env:LocalAppData\Google\Chrome\Application" -Recurse -Force -ErrorAction SilentlyContinue