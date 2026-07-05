@echo off
rem Apartment Grader: stops the server and both tunnels, and nothing else.
rem  - the web server is found by who is listening on port 8787
rem  - cloudflared is matched by exact program name
rem  - only node.exe processes running localtunnel are touched
powershell -NoProfile -Command ^
  "Get-NetTCPConnection -LocalPort 8787 -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique | ForEach-Object { try { Stop-Process -Id $_ -Force -ErrorAction Stop } catch {} };" ^
  "Get-Process cloudflared -ErrorAction SilentlyContinue | ForEach-Object { try { Stop-Process -Id $_.Id -Force -ErrorAction Stop } catch {} };" ^
  "Get-CimInstance Win32_Process | Where-Object { $_.ProcessId -ne $PID -and (($_.Name -eq 'node.exe' -and $_.CommandLine -match 'localtunnel') -or ($_.Name -eq 'powershell.exe' -and $_.CommandLine -match 'tunnel\.ps1')) } | ForEach-Object { try { Stop-Process -Id $_.ProcessId -Force -ErrorAction Stop } catch {} }"
echo.
echo Apartment Grader stopped. The site is now offline.
echo Run start.bat to bring it back.
echo.
pause
