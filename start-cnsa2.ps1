$ErrorActionPreference = 'Stop'
$lab = $PSScriptRoot
$wslLab = (wsl -d Ubuntu -- wslpath -a ($lab.Replace('\','/'))).Trim()
if ($LASTEXITCODE -ne 0 -or -not $wslLab) { throw 'Ubuntu WSL path conversion failed.' }

# Keep the WSL distribution running while the Kathara containers are in use.
$keepalive = wsl -d Ubuntu -- pgrep -f '^sleep 999999999$' 2>$null
if ($LASTEXITCODE -ne 0 -or -not $keepalive) {
    Start-Process -FilePath 'C:\Windows\System32\wsl.exe' `
        -ArgumentList '-d','Ubuntu','--','sleep','999999999' -WindowStyle Hidden | Out-Null
}

$db = wsl -d Ubuntu -- docker ps --filter 'name=^/radius-db$' --format '{{.Names}}'
if ($LASTEXITCODE -ne 0) { throw 'Docker is unavailable in Ubuntu WSL.' }
if (-not $db) {
    wsl -d Ubuntu -- docker start radius-db | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Start the existing radius-db container first.' }
}
$dbIp = (wsl -d Ubuntu -- docker inspect radius-db --format '{{.NetworkSettings.Networks.bridge.IPAddress}}').Trim()
if (-not $dbIp) {
    wsl -d Ubuntu -- docker network connect bridge radius-db
    if ($LASTEXITCODE -ne 0) { throw 'Could not attach radius-db to the Docker bridge.' }
    $dbIp = (wsl -d Ubuntu -- docker inspect radius-db --format '{{.NetworkSettings.Networks.bridge.IPAddress}}').Trim()
}
if ($dbIp -notmatch '^\d{1,3}(\.\d{1,3}){3}$') { throw 'Could not determine radius-db IP address.' }

$sqlPath = Join-Path $lab 'shared\radius-sql\sql'
$sql = [IO.File]::ReadAllText($sqlPath)
$sql = [regex]::Replace($sql, '(?m)^(\s*server\s*=\s*)"[^"]+"', ('${1}"' + $dbIp + '"'), 1)
[IO.File]::WriteAllText($sqlPath, $sql, [Text.UTF8Encoding]::new($false))

wsl -d Ubuntu -- docker run --rm -v "${wslLab}/shared:/shared" `
    kathara-post-quantum-crypto bash /shared/provision-radius-user.sh
if ($LASTEXITCODE -ne 0) { throw 'Could not provision the SQL/PAP account.' }

wsl -d Ubuntu -- kathara lclean -d $wslLab
if ($LASTEXITCODE -ne 0) { throw 'Could not clean the previous Kathara lab.' }
wsl -d Ubuntu -- kathara lstart --noterminals -d $wslLab
if ($LASTEXITCODE -ne 0) { throw 'Kathara lab startup failed.' }

Write-Host "Lab started. After about 30 seconds, enter the client with: wsl -d Ubuntu -- kathara connect -d $wslLab nacclient"
Write-Host 'Inside nacclient, run: wpa_cli -p /run/wpa_supplicant -i eth0 status'
