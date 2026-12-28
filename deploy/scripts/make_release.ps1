# =====================================================================
# 实验室设备预约与借用管理系统 —— 生成 Linux 上云发布目录脚本（Windows 本地执行）
# 用法：
#   powershell -ExecutionPolicy Bypass -File deploy\scripts\make_release.ps1
#   powershell -ExecutionPolicy Bypass -File deploy\scripts\make_release.ps1 -Build   # 先重新编译前后端再打包
# 产物：lab-equip\release\  整个目录上传到 ECS 的 /tmp/lab-equip-release 后执行 deploy_all.sh
# =====================================================================
param(
  [string]$OutDir = (Join-Path $PSScriptRoot "..\..\release"),
  [switch]$Build
)

$ErrorActionPreference = "Stop"
$labRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$backend = Join-Path $labRoot "ruoyi-vue"
$frontend = Join-Path $labRoot "ruoyi-vue3"
$jar = Join-Path $backend "ruoyi-admin\target\ruoyi-admin.jar"
$dist = Join-Path $frontend "dist"

if ($Build) {
  Write-Host "[1/4] 编译后端 ..."
  Push-Location $backend
  & "E:\DevEnv\maven3.9.9\bin\mvn.cmd" "-DskipTests" package
  if ($LASTEXITCODE -ne 0) { throw "后端编译失败" }
  Pop-Location

  Write-Host "[2/4] 构建前端生产包 ..."
  $env:Path = "E:\DevEnv\nodejs;" + $env:Path
  Push-Location $frontend
  & "E:\DevEnv\nodejs\npm.cmd" run build:prod
  if ($LASTEXITCODE -ne 0) { throw "前端构建失败" }
  Pop-Location
}

if (-not (Test-Path -LiteralPath $jar)) { throw "未找到后端 jar：$jar，请先执行带 -Build 参数或手工 mvn package" }
if (-not (Test-Path -LiteralPath (Join-Path $dist "index.html"))) { throw "未找到前端构建产物：$dist\index.html，请先执行带 -Build 参数或手工 npm run build:prod" }

Write-Host "[3/4] 组装发布目录：$OutDir"
if (Test-Path -LiteralPath $OutDir) { Remove-Item -LiteralPath $OutDir -Recurse -Force }
foreach ($sub in @("app", "web", "config", "sql", "nginx", "systemd", "scripts")) {
  New-Item -ItemType Directory -Force -Path (Join-Path $OutDir $sub) | Out-Null
}

Copy-Item -LiteralPath $jar -Destination (Join-Path $OutDir "app\ruoyi-admin.jar")
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "..\config\application.yml") -Destination (Join-Path $OutDir "config\application.yml")
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "..\config\logback.xml") -Destination (Join-Path $OutDir "config\logback.xml")
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "..\nginx\lab-equip.conf") -Destination (Join-Path $OutDir "nginx\lab-equip.conf")
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "..\systemd\lab-equip.service") -Destination (Join-Path $OutDir "systemd\lab-equip.service")
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "deploy_all.sh") -Destination (Join-Path $OutDir "scripts\deploy_all.sh")
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "backup_db.sh") -Destination (Join-Path $OutDir "scripts\backup_db.sh")
foreach ($sql in @("ry_20261117.sql", "quartz.sql", "lab_equip_business.sql")) {
  Copy-Item -LiteralPath (Join-Path $backend "sql\$sql") -Destination (Join-Path $OutDir "sql\$sql")
}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "..\nginx\nginx.local.conf") -Destination (Join-Path $OutDir "nginx\nginx.local.conf")

Write-Host "[4/4] 压缩前端静态资源为 web\dist.tar.gz ..."
& tar.exe -czf (Join-Path $OutDir "web\dist.tar.gz") -C $dist "."
if ($LASTEXITCODE -ne 0) { throw "tar 压缩前端产物失败" }

$total = (Get-ChildItem -LiteralPath $OutDir -Recurse -File | Measure-Object Length -Sum).Sum / 1MB
Write-Host ("发布目录生成完成：{0}（共 {1:N1} MB）" -f $OutDir, $total)
Write-Host "下一步："
Write-Host "  1) 将整个 release 目录上传到 ECS：scp -r release root@<ECS公网IP>:/tmp/lab-equip-release"
Write-Host "  2) 登录 ECS 执行：sudo bash /tmp/lab-equip-release/scripts/deploy_all.sh <你的域名或公网IP>"