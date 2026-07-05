# Keeps https://lilia-apts.loca.lt connected.
# Retries if the name hasn't been released yet (e.g. right after a restart)
# and reconnects automatically if the tunnel drops.
$sub = "lilia-apts"
$url = "https://$sub.loca.lt"

while ($true) {
    Write-Host "Starting tunnel -> $url"
    $p = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "npx --yes localtunnel --port 8787 --subdomain $sub" -NoNewWindow -PassThru
    Start-Sleep -Seconds 10

    $ok = $false
    try {
        $r = Invoke-WebRequest -UseBasicParsing -Uri $url -Headers @{ "bypass-tunnel-reminder" = "1" } -TimeoutSec 15
        if ($r.StatusCode -eq 200) { $ok = $true }
    } catch { $ok = $false }

    if ($ok) {
        Write-Host "$url is LIVE - share this address."
        $p.WaitForExit()
        Write-Host "Tunnel dropped - reconnecting in 5s..."
    } else {
        Write-Host "Couldn't claim $sub yet (old session still releasing) - retrying in 10s..."
        cmd /c "taskkill /t /f /pid $($p.Id)" | Out-Null
        Start-Sleep -Seconds 5
    }
    Start-Sleep -Seconds 5
}
