$ErrorActionPreference = "Stop"
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$WorkDir = $PSScriptRoot
Set-Location -LiteralPath $WorkDir

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "  《光明力量 III 特典盘：中文加强版 v1.0.3》一键打补丁工具" -ForegroundColor Yellow
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""

$ExpectedOrigT1Sha = "f024e086293812f0dfa0b46626a9235ef0d54397d1b4a42d2f56036833da358a"
$ExpectedOutT1Sha  = "13cd2bda7adc47ad2230c2cc777501f4a589897595480690d23e0281ff7dc33c"
$RedumpT1Size      = 555869328L
$RedumpT2Size      = 1818096L

$PatchFile  = Join-Path $WorkDir "sf3_premium_disc_cn_enhanced_v1.0.3_track1.xdelta"
$OutDir     = Join-Path $WorkDir "output_sf3_premium_cn_enhanced_v1.0.3"
$TmpT1      = Join-Path $OutDir  "tmp_track1_patched.bin"
$OutT1Name  = "Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 1).bin"
$OutT2Name  = "Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 2).bin"
$OutCueName = "Shining Force III Premium Disc (CN Enhanced v1.0.3).cue"
$OutT1      = Join-Path $OutDir $OutT1Name
$OutT2      = Join-Path $OutDir $OutT2Name
$OutCue     = Join-Path $OutDir $OutCueName

try {
    if (-not (Test-Path -LiteralPath $PatchFile)) {
        Write-Host "[错误] 找不到补丁文件：sf3_premium_disc_cn_enhanced_v1.0.3_track1.xdelta" -ForegroundColor Red
        exit 1
    }

    $Xdelta = $null
    foreach ($cand in @("xdelta3.exe", "xdelta3-3.1.0-x86_64.exe")) {
        $p = Join-Path $WorkDir $cand
        if (Test-Path -LiteralPath $p) { $Xdelta = $p; break }
    }
    if (-not $Xdelta) {
        $cmd = Get-Command xdelta3 -ErrorAction SilentlyContinue
        if ($cmd) { $Xdelta = $cmd.Source }
    }
    if (-not $Xdelta) {
        Write-Host "[错误] 未找到 xdelta3.exe，请重新解压完整补丁包。" -ForegroundColor Red
        exit 1
    }

    $DefaultT1 = Join-Path $WorkDir "Shining Force III Premium Disc (Japan) (Track 1).bin"
    $DefaultT2 = Join-Path $WorkDir "Shining Force III Premium Disc (Japan) (Track 2).bin"
    $OrigT1 = if (Test-Path -LiteralPath $DefaultT1) { $DefaultT1 } else {
        (Get-ChildItem -LiteralPath $WorkDir -Filter "*.bin" -File | Where-Object { $_.Length -eq $RedumpT1Size } | Select-Object -First 1).FullName
    }
    $OrigT2 = if (Test-Path -LiteralPath $DefaultT2) { $DefaultT2 } else {
        (Get-ChildItem -LiteralPath $WorkDir -Filter "*.bin" -File | Where-Object { $_.Length -eq $RedumpT2Size } | Select-Object -First 1).FullName
    }

    if (-not $OrigT1) {
        Write-Host "[错误] 未在当前文件夹检测到 Redump 标准日文原盘 Track 1（需精确为 555,869,328 字节）。" -ForegroundColor Red
        exit 1
    }

    Write-Host "[1/4] 正在校验 Redump 日文原盘 Track 1 的 SHA-256..." -ForegroundColor Cyan
    $origSha = (Get-FileHash -LiteralPath $OrigT1 -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($origSha -ne $ExpectedOrigT1Sha) {
        Write-Host "[错误] Track 1 SHA-256 不匹配！实际：$origSha，期望：$ExpectedOrigT1Sha" -ForegroundColor Red
        exit 1
    }
    Write-Host "      原盘校验通过！" -ForegroundColor Green

    if (-not (Test-Path -LiteralPath $OutDir)) { New-Item -ItemType Directory -Path $OutDir | Out-Null }
    if (Test-Path -LiteralPath $TmpT1) { Remove-Item -LiteralPath $TmpT1 -Force }
    if (Test-Path -LiteralPath $OutT1) { Remove-Item -LiteralPath $OutT1 -Force }

    Write-Host "[2/4] 正在应用 xdelta3 差分补丁..." -ForegroundColor Cyan
    $RelOrigT1 = ".\" + (Split-Path -Leaf $OrigT1)
    $RelPatch  = ".\sf3_premium_disc_cn_enhanced_v1.0.3_track1.xdelta"
    $RelTmpT1  = ".\output_sf3_premium_cn_enhanced_v1.0.3\tmp_track1_patched.bin"

    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $Xdelta -f -d -s $RelOrigT1 $RelPatch $RelTmpT1
    $xdExit = $LASTEXITCODE
    $ErrorActionPreference = $prevEAP

    if ($xdExit -ne 0 -or -not (Test-Path -LiteralPath $TmpT1)) {
        Write-Host "[失败] xdelta3 执行返回错误码 $xdExit。" -ForegroundColor Red
        exit 1
    }
    Move-Item -LiteralPath $TmpT1 -Destination $OutT1 -Force

    Write-Host "[3/4] 正在复制 Track 2 并生成纯英文 ASCII .cue..." -ForegroundColor Cyan
    if ($OrigT2) { Copy-Item -LiteralPath $OrigT2 -Destination $OutT2 -Force }
    $cueContent = @(
        'FILE "Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 1).bin" BINARY'
        '  TRACK 01 MODE1/2352'
        '    INDEX 01 00:00:00'
        'FILE "Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 2).bin" BINARY'
        '  TRACK 02 AUDIO'
        '    INDEX 00 00:00:00'
        '    INDEX 01 00:02:00'
    ) -join "`r`n"
    [System.IO.File]::WriteAllText($OutCue, $cueContent + "`r`n", [System.Text.Encoding]::ASCII)

    Write-Host "[4/4] 正在校验成品 Track 1 SHA-256..." -ForegroundColor Cyan
    $outSha = (Get-FileHash -LiteralPath $OutT1 -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($outSha -ne $ExpectedOutT1Sha) {
        Write-Host "[校验失败] 实际：$outSha，期望：$ExpectedOutT1Sha" -ForegroundColor Red
        exit 1
    }

    Write-Host ""
    Write-Host "==================================================================" -ForegroundColor Green
    Write-Host "  [成功] 《光明力量 III 特典盘：中文加强版 v1.0.3》生成并校验通过！" -ForegroundColor Green
    Write-Host "==================================================================" -ForegroundColor Green
    Write-Host "输出目录：$OutDir" -ForegroundColor White
    Write-Host "请用模拟器加载：$OutCue" -ForegroundColor Yellow
    exit 0
}
catch {
    Write-Host ""
    Write-Host "[运行异常] $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
