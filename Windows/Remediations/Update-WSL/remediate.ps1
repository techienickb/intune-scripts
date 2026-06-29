$wsl = Get-Command wsl.exe -ErrorAction Stop

Start-Process -FilePath $wsl.Source -ArgumentList "--update" -Wait -NoNewWindow -PassThru