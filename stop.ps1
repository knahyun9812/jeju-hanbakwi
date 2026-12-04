# 서버(api · 8000)와 웹(web · 3000)을 끕니다.  사용: .\stop.ps1
# start.ps1 이 적어 둔 PID 와, 포트를 잡고 있는 "이 프로젝트" 프로세스(VS Code 작업으로 켠 것 포함)를 끕니다.
# 명령줄에 이 폴더 경로가 없는 프로그램은 다른 프로그램일 수 있어 건드리지 않습니다.
$root = $PSScriptRoot
$run = Join-Path $root '.run'

function Stop-Tree([int]$id) {
    # uvicorn --reload · npm 은 자식 프로세스를 띄우므로 /T 로 자식까지 함께 끕니다
    & taskkill.exe /PID $id /T /F 2>$null | Out-Null
}

function Get-Cmd([int]$id) {
    $p = Get-CimInstance Win32_Process -Filter "ProcessId=$id" -ErrorAction SilentlyContinue
    if ($p) { return $p }
    return $null
}

function Stop-Part($name, $port) {
    $pidFile = Join-Path $run "$name.pid"
    $stopped = $false
    if (Test-Path $pidFile) {
        $id = [int](Get-Content $pidFile)
        if (Get-Process -Id $id -ErrorAction SilentlyContinue) { Stop-Tree $id; $stopped = $true; Start-Sleep -Seconds 1 }
        Remove-Item $pidFile -Force
    }
    $owners = @(Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique)
    if ($owners.Count -eq 0) {
        if ($stopped) { Write-Host "[$name] 껐어요 (포트 $port)." -ForegroundColor Green }
        else { Write-Host "[$name] 이미 꺼져 있어요 (포트 $port)." }
        return
    }

    # 같은 포트에 여러 개가 겹쳐 떠 있을 수 있어 모두 살펴봅니다
    foreach ($o in $owners) {
        $p = Get-Cmd $o
        if ($p -and $p.CommandLine -like "*$root*") {
            # --reload 는 감시하는 부모가 다시 띄우므로 부모(같은 프로젝트일 때)부터 끕니다
            $parent = Get-Cmd $p.ParentProcessId
            if ($parent -and $parent.CommandLine -like "*$root*") { Stop-Tree $parent.ProcessId }
            Stop-Tree $p.ProcessId
        }
    }
    Start-Sleep -Seconds 1
    if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) {
        $owner = (Get-NetTCPConnection -State Listen -LocalPort $port | Select-Object -First 1).OwningProcess
        Write-Host "[$name] 포트 $port 를 다른 프로그램(PID $owner)이 쓰고 있어 끄지 않았어요. 직접 확인하세요." -ForegroundColor Yellow
    } else {
        Write-Host "[$name] 껐어요 (포트 $port)." -ForegroundColor Green
    }
}

Stop-Part 'api' 8000
Stop-Part 'web' 3000
