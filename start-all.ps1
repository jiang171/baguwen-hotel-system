# 一键启动: 后端(127.0.0.1:8080) + nginx(80)
$ErrorActionPreference = "Stop"
$ROOT = $PSScriptRoot

# 自动定位 Java: 优先 JAVA_HOME，其次 PATH
$JAVA = $null
if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe"))) {
    $JAVA = Join-Path $env:JAVA_HOME "bin\java.exe"
} else {
    $jc = Get-Command java -ErrorAction SilentlyContinue
    if ($jc) { $JAVA = $jc.Source }
}
if (-not $JAVA) { throw "未找到 java，请安装 JDK17+ 并配置 JAVA_HOME 或加入 PATH" }

$JAR = Join-Path $ROOT "backend\ruoyi-admin\target\ruoyi-admin.jar"
if (-not (Test-Path $JAR)) {
    $altJar = Join-Path $ROOT "deploy-package\ruoyi-admin.jar"
    if (Test-Path $altJar) { $JAR = $altJar } else { throw "未找到后端 jar，请先构建: powershell -ExecutionPolicy Bypass -File .\build-all.ps1" }
}
$NGINX = Join-Path $ROOT "tools\nginx\nginx.exe"

# 0. 依赖预检: MySQL(3306) / Redis(6379)
if (-not (Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue) `
    -and -not (Get-NetTCPConnection -LocalPort 3307 -State Listen -ErrorAction SilentlyContinue)) {
    Write-Warning "未检测到 MySQL(3306/3307) 在监听，后端可能无法连接数据库。"
}
if (-not (Get-NetTCPConnection -LocalPort 6379 -State Listen -ErrorAction SilentlyContinue)) {
    Write-Warning "未检测到 Redis(6379) 在监听，登录/验证码可能失败。"
}

# 1. 启动后端
if (-not (Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue)) {
    Write-Host "启动后端 (127.0.0.1:8080) ..."
    Start-Process -FilePath $JAVA -ArgumentList "-jar", "`"$JAR`"", "--server.port=8080", "--server.address=127.0.0.1" -WorkingDirectory $ROOT -WindowStyle Hidden
    Start-Sleep -Seconds 25
} else {
    Write-Host "后端已在运行 (8080)"
}

# 2. 启动 nginx
if (-not (Get-NetTCPConnection -LocalPort 80 -State Listen -ErrorAction SilentlyContinue)) {
    Write-Host "启动 nginx (80) ..."
    Start-Process -FilePath $NGINX -WorkingDirectory (Split-Path $NGINX) -WindowStyle Hidden
    Start-Sleep -Seconds 2
} else {
    Write-Host "80 端口已被占用，nginx 未启动。请先停止占用 80 端口的程序。"
}

Write-Host ""
Write-Host "访问地址:"
Write-Host "  前台官网  http://localhost/"
Write-Host "  后台管理  http://localhost/admin/  (admin / admin123)"
Write-Host "  接口文档  http://localhost/api/swagger-ui.html"
