# 서버(api · 8000)와 웹(web · 3000)을 한 번에 켭니다.  사용: .\start.ps1
# 이미 그 자리(포트)에 떠 있으면 새로 켜지 않습니다 — 같은 서버가 두 개 겹쳐 뜨는 것을 막기 위해서입니다.
# 창 없이 뒤에서 돌고, 출력은 .run\api.log · .run\web.log 에 남습니다. 끄기는 .\stop.ps1
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$run = Join-Path $root '.run'
New-Item -ItemType Directory -Force $run | Out-Null

function Get-PortOwner([int]$port) {
    $c = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($c) { return $c.OwningProcess }
    return $null
}

function Wait-Port([int]$port, [int]$seconds) {
    for ($i = 0; $i -lt $seconds; $i++) {
        if (Get-PortOwner $port) { return $true }
        Start-Sleep -Seconds 1
    }
    return $false
}

function Start-Part($name, $port, $dir, $exe, $argList, $check) {
    $owner = Get-PortOwner $port
    if ($owner) {
        Write-Host "[$name] 이미 켜져 있어요 (포트 $port, PID $owner). 새로 켜지 않습니다."
        return
    }
    if (-not (Test-Path $check)) {
        Write-Host "[$name] 설치가 안 됐어요: $check 이 없습니다. README 의 '처음 한 번만 — 설치'를 먼저 하세요." -ForegroundColor Yellow
        return
    }
    $log = Join-Path $run "$name.log"
    $p = Start-Process -FilePath $exe -ArgumentList $argList -WorkingDirectory $dir -WindowStyle Hidden `
        -RedirectStandardOutput $log -RedirectStandardError (Join-Path $run "$name.err.log") -PassThru
    Set-Content -Path (Join-Path $run "$name.pid") -Value $p.Id
    if (Wait-Port $port 60) {
        Write-Host "[$name] 켜졌어요 → http://localhost:$port" -ForegroundColor Green
    } else {
        Write-Host "[$name] 60초 안에 켜지지 않았어요. .run\$name.err.log 를 보세요." -ForegroundColor Red
    }
}

$env:PYTHONUTF8 = '1'
$py = Join-Path $root 'api\.venv\Scripts\python.exe'
Start-Part 'api' 8000 (Join-Path $root 'api') $py '-m uvicorn main:app --reload --port 8000' $py
Start-Part 'web' 3000 (Join-Path $root 'web') 'cmd.exe' '/c npm run dev' (Join-Path $root 'web\node_modules')

Write-Host "서버 문서: http://localhost:8000/docs · 웹: http://localhost:3000 · 끄기: .\stop.ps1"
