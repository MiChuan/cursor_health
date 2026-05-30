# 在未识别 npm 的终端中也可启动 H5 开发服务器
$nodeDir = 'C:\Program Files\nodejs'
if (-not (Test-Path "$nodeDir\npm.cmd")) {
  Write-Error "未找到 Node.js，请安装: https://nodejs.org/"
  exit 1
}
$env:Path = "$nodeDir;" + ($env:Path -split ';' | Where-Object { $_ -and $_ -notmatch 'DevECOTool|DevEco Studio' } | Select-Object -Unique) -join ';'
Set-Location $PSScriptRoot
& "$nodeDir\npm.cmd" run dev:h5
