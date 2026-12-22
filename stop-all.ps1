# 一键停止: nginx + 后端
$ErrorActionPreference = "SilentlyContinue"
$ROOT = $PSScriptRoot

# 停止 nginx
$ng = Get-Process -Name nginx -ErrorAction SilentlyContinue
if ($ng) {
    & (Join-Path $ROOT "tools\nginx\nginx.exe") -p (Join-Path $ROOT "tools\nginx") -c "conf\nginx.conf" -s quit
    Write-Host "nginx 已停止"
} else {
    Write-Host "nginx 未运行"
}

# 停止后端
$p = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
if ($p) {
    $proc = Get-Process -Id $p[0].OwningProcess -ErrorAction SilentlyContinue
    if ($proc -and $proc.ProcessName -eq "java") {
        Stop-Process -Id $proc.Id -Force
        Write-Host "后端已停止"
    } else {
        Write-Host "8080 端口被其他进程占用，未停止"
    }
} else {
    Write-Host "后端未运行"
}
