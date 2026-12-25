# 科创生签到系统 - 分卷合并与解压
$ErrorActionPreference = 'Stop'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $dir
$host.UI.RawUI.WindowTitle = '科创生签到系统 - 合并解压'

Write-Host ''
Write-Host '  科创生签到系统 - 分卷合并与解压'
Write-Host '  ================================'
Write-Host ''

$zip = Join-Path $dir 'kcsign.zip'
$target = Join-Path $dir '科创生签到系统\科创生签到系统.exe'

$parts = 1..8 | ForEach-Object { Join-Path $dir ('kcsign.part{0:00}' -f $_) }
$missing = @($parts | Where-Object { -not (Test-Path -LiteralPath $_) })
if ($missing.Count -gt 0) {
    Write-Host '  缺少以下分卷，请确认 8 个文件都在本文件夹内：' -ForegroundColor Red
    $missing | ForEach-Object { Write-Host ('    ' + (Split-Path $_ -Leaf)) }
    Write-Host ''
    Read-Host '按回车键退出'
    exit 1
}

Write-Host '  正在合并 8 个分卷，请稍候...'
if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }
$out = [System.IO.File]::Create($zip)
try {
    foreach ($p in $parts) {
        $in = [System.IO.File]::OpenRead($p)
        try { $in.CopyTo($out) } finally { $in.Close() }
    }
} finally { $out.Close() }

$size = (Get-Item -LiteralPath $zip).Length
Write-Host ('  合并完成：{0:N1} MB' -f ($size / 1MB))
Write-Host '  正在解压...'

$ok = $false
try {
    & tar.exe -xf $zip
    if (Test-Path -LiteralPath $target) { $ok = $true }
} catch { }
if (-not $ok) {
    try {
        Expand-Archive -LiteralPath $zip -DestinationPath $dir -Force
        if (Test-Path -LiteralPath $target) { $ok = $true }
    } catch { }
}

Write-Host ''
if ($ok) {
    Remove-Item -LiteralPath $zip -Force
    Write-Host '  完成！' -ForegroundColor Green
    Write-Host '  请进入“科创生签到系统”文件夹，双击“启动签到系统.vbs”开始使用。'
    Write-Host '  手机管理：双击“启动手机管理后台.vbs”，再扫弹出的二维码。'
    Write-Host '  默认教师账号：admin / 123456（登录后请及时修改）'
    Write-Host ''
    Read-Host '按回车键退出'
} else {
    Write-Host '  解压失败。' -ForegroundColor Red
    Write-Host ('  已生成合并包：' + $zip)
    Write-Host '  请安装 7-Zip，右键该文件选择“7-Zip - 解压到当前文件夹”。'
    Write-Host ''
    Read-Host '按回车键退出'
    exit 1
}
