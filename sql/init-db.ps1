# 连锁酒店管理系统 - 数据库初始化脚本 (一键重建 ruoyi_hotel)
# 前置: 本机 MySQL 已启动
$ErrorActionPreference = "Stop"

# 自动定位 mysql 客户端: 优先环境变量 MYSQL_BIN / MYSQL_HOME, 其次 PATH
$MYSQL = $null
if ($env:MYSQL_BIN -and (Test-Path $env:MYSQL_BIN)) {
    $MYSQL = $env:MYSQL_BIN
} elseif ($env:MYSQL_HOME -and (Test-Path (Join-Path $env:MYSQL_HOME "bin\mysql.exe"))) {
    $MYSQL = Join-Path $env:MYSQL_HOME "bin\mysql.exe"
} else {
    $mc = Get-Command mysql -ErrorAction SilentlyContinue
    if ($mc) { $MYSQL = $mc.Source }
}
if (-not $MYSQL) { throw "未找到 mysql 客户端，请将 mysql.exe 所在目录加入 PATH，或设置环境变量 MYSQL_HOME / MYSQL_BIN" }

$DBPASS = "abc123"   # 如与本机 root 密码不同，请修改此处
$ROOT = Split-Path $PSScriptRoot -Parent
$TMP = Join-Path $env:TEMP "hotel_sql"
New-Item -ItemType Directory -Path $TMP -Force | Out-Null
Copy-Item (Join-Path $ROOT "backend\sql\ry_20260417.sql")  $TMP -Force
Copy-Item (Join-Path $ROOT "backend\sql\quartz.sql")       $TMP -Force
Copy-Item (Join-Path $PSScriptRoot "hotel_business.sql")   $TMP -Force
Copy-Item (Join-Path $PSScriptRoot "hotel_upgrade_price.sql") $TMP -Force

Write-Host "1/5 创建数据库 ruoyi_hotel ..."
& cmd /c "`"$MYSQL`" -uroot --password=$DBPASS -e `"DROP DATABASE IF EXISTS ruoyi_hotel; CREATE DATABASE ruoyi_hotel DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;`""
if ($LASTEXITCODE -ne 0) { Write-Error "步骤1失败"; exit 1 }

Write-Host "2/5 导入若依基础表(ry_20260417.sql) ..."
& cmd /c "`"$MYSQL`" -uroot --password=$DBPASS ruoyi_hotel < `"$TMP\ry_20260417.sql`""
if ($LASTEXITCODE -ne 0) { Write-Error "步骤2失败"; exit 1 }

Write-Host "3/5 导入定时任务表(quartz.sql) ..."
& cmd /c "`"$MYSQL`" -uroot --password=$DBPASS ruoyi_hotel < `"$TMP\quartz.sql`""
if ($LASTEXITCODE -ne 0) { Write-Error "步骤3失败"; exit 1 }

Write-Host "4/5 导入业务表+权限+演示数据(hotel_business.sql) ..."
& cmd /c "`"$MYSQL`" -uroot --password=$DBPASS ruoyi_hotel < `"$TMP\hotel_business.sql`""
if ($LASTEXITCODE -ne 0) { Write-Error "步骤4失败"; exit 1 }

Write-Host "5/5 升级酒店评分/房型价格/订单总价(hotel_upgrade_price.sql) ..."
& cmd /c "`"$MYSQL`" -uroot --password=$DBPASS ruoyi_hotel < `"$TMP\hotel_upgrade_price.sql`""
if ($LASTEXITCODE -ne 0) { Write-Error "步骤5失败"; exit 1 }

Write-Host "初始化完成。验证数据量:"
& cmd /c "`"$MYSQL`" -uroot --password=$DBPASS ruoyi_hotel -e `"SELECT (SELECT COUNT(*) FROM sys_dept) AS depts, (SELECT COUNT(*) FROM sys_user) AS users, (SELECT COUNT(*) FROM sys_role) AS roles, (SELECT COUNT(*) FROM hotel) AS hotels, (SELECT COUNT(*) FROM hotel_room) AS rooms, (SELECT COUNT(*) FROM hotel_order) AS orders;`""
