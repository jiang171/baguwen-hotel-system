# 一键构建: 后端 jar + 后台(ruoyi-ui) + 官网(website) + 部署到 nginx
# 前置: 已安装 JDK17+、Maven、Node18+ 并加入 PATH(或设置 JAVA_HOME/MAVEN_HOME)
$ErrorActionPreference = "Stop"
$ROOT = $PSScriptRoot

Write-Host "1/4 构建后端 (mvn -DskipTests package) ..."
$MVN = if ($env:MAVEN_HOME -and (Test-Path (Join-Path $env:MAVEN_HOME "bin\mvn.cmd"))) { Join-Path $env:MAVEN_HOME "bin\mvn.cmd" } else { "mvn" }
Push-Location (Join-Path $ROOT "backend")
& $MVN -DskipTests package
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "后端构建失败" }
Pop-Location

Write-Host "2/4 构建后台管理 (ruoyi-ui) ..."
Push-Location (Join-Path $ROOT "ruoyi-ui")
if (-not (Test-Path node_modules)) { npm install }
npm run build:prod
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "后台构建失败" }
Pop-Location

Write-Host "3/4 构建前台官网 (website) ..."
Push-Location (Join-Path $ROOT "website")
if (-not (Test-Path node_modules)) { npm install }
npm run build
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "官网构建失败" }
Pop-Location

Write-Host "4/4 部署前端到 nginx ..."
& (Join-Path $ROOT "deploy-nginx.ps1")
Write-Host ""
Write-Host "构建完成。接下来运行:  powershell -ExecutionPolicy Bypass -File .\start-all.ps1"
