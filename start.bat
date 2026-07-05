@echo off
rem Apartment Grader launcher: local server + public HTTPS tunnels.
rem
rem SHARE THIS ADDRESS:  https://lilia-apts.loca.lt
rem   (same name every time; first-time visitors enter the tunnel password,
rem    which is this machine's public IP - see https://loca.lt/mytunnelpassword)
rem
rem The "backup tunnel" window shows a https://....trycloudflare.com address.
rem That one is RANDOM EVERY START - it's only a spare with no password page.
rem Ignore it unless the main address gives someone trouble.
cd /d "%~dp0"
start "Apartment Grader - Server" cmd /k python server.py
timeout /t 2 /nobreak >nul
start "Apartment Grader - lilia-apts.loca.lt" powershell -NoProfile -ExecutionPolicy Bypass -File tunnel.ps1
start "Apartment Grader - backup tunnel (random URL, ignore)" cmd /k cloudflared.exe tunnel --url http://localhost:8787
timeout /t 5 /nobreak >nul
start http://localhost:8787
