# 部署前端到 nginx 并热重载 (需先分别构建: ruoyi-ui `npm run build:prod`, website `npm run build`)
$ErrorActionPreference = "Stop"
$ROOT = $PSScriptRoot
$NGINX = Join-Path $ROOT "tools\nginx"
$NG = Join-Path $NGINX "nginx.exe"

if (-not (Test-Path (Join-Path $ROOT "website\dist\index.html"))) { throw "未找到 website\dist，请先执行: cd website; npm run build" }
if (-not (Test-Path (Join-Path $ROOT "ruoyi-ui\dist\index.html"))) { throw "未找到 ruoyi-ui\dist，请先执行: cd ruoyi-ui; npm run build:prod" }

New-Item -ItemType Directory -Path (Join-Path $NGINX "html\web")   -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $NGINX "html\admin") -Force | Out-Null
Copy-Item (Join-Path $ROOT "website\dist\*")   (Join-Path $NGINX "html\web")   -Recurse -Force
Copy-Item (Join-Path $ROOT "ruoyi-ui\dist\*")  (Join-Path $NGINX "html\admin") -Recurse -Force
Write-Host "前端已复制到 nginx html/web 和 html/admin"

# 仅在 nginx 已运行时热重载；首次构建时 nginx 往往尚未启动，跳过即可（start-all.ps1 启动时会加载最新前端）
if (Get-Process -Name nginx -ErrorAction SilentlyContinue) {
    & $NG -p "$NGINX\" -c "conf\nginx.conf" -s reload
    Write-Host "nginx 已热重载"
} else {
    Write-Host "nginx 未运行，已跳过重载（稍后 start-all.ps1 启动即用最新前端）"
}
