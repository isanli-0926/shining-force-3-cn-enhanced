$ErrorActionPreference = "Stop"
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$WorkDir = $PSScriptRoot
Set-Location -LiteralPath $WorkDir

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "  《光明力量 III：中文加强版 v1.0.3》三部曲一键打补丁工具" -ForegroundColor Yellow
Write-Host "  （自动兼容 Redump 日版原盘 Track 1 / 意志之路 2009 汉化版）" -ForegroundColor Gray
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""

$OutDir = Join-Path $WorkDir "output_sf3_trilogy_cn_enhanced_v1.0.3"

$DiscSpecs = @(
    @{
        Id         = "Scenario 1（王都的巨神 · Redump 日版 Rev A）"
        Short      = "S1"
        BaseLabel  = "Redump 日版 Rev A"
        Size       = 247717344L
        OrigSha    = "f07b0d440e9bb05ff466ca1c9dad8cfd94b3009c1d2c999e06b9481cf3af1590"
        PatchFile  = "sf3_s1_from_jp_redump_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 1 - Outo no Kyoshin (CN Enhanced v1.0.3)"
        ExpOutSha  = "8c73c2f89fd0befc64b3743312faf36cdf5d2ea9ad95129d3dbf687be9ec67c9"
        Track2Idx  = "23:25:62"
    },
    @{
        Id         = "Scenario 1（王都的巨神 · 意志之路 2009）"
        Short      = "S1"
        BaseLabel  = "意志之路 2009"
        Size       = 249450768L
        OrigSha    = "8cccc95eae91c781497664119021577c3b73edd066a09f3979b8833e706ff163"
        PatchFile  = "sf3_s1_cn_enhanced_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 1 - Outo no Kyoshin (CN Enhanced v1.0.3)"
        ExpOutSha  = "8c73c2f89fd0befc64b3743312faf36cdf5d2ea9ad95129d3dbf687be9ec67c9"
        Track2Idx  = "23:25:62"
    },
    @{
        Id         = "Scenario 2（被狙击的神子 · Redump 日版 Rev A）"
        Short      = "S2"
        BaseLabel  = "Redump 日版 Rev A"
        Size       = 307093584L
        OrigSha    = "2b385904b6f177885d2c0264555a79f5cb1333c731666de5ac1687b6338921e7"
        PatchFile  = "sf3_s2_from_jp_redump_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 2 - Nerawareta Miko (CN Enhanced v1.0.3)"
        ExpOutSha  = "0b6cb9d4199720d602dab0211ada714797c94042aeca7309aebf7e10d034924c"
        Track2Idx  = "29:00:37"
    },
    @{
        Id         = "Scenario 2（被狙击的神子 · 意志之路 2009）"
        Short      = "S2"
        BaseLabel  = "意志之路 2009"
        Size       = 308488320L
        OrigSha    = "b85db391ec3b987db0414ea88fcbdd1232cb013fa06ca823d2c29a207f456341"
        PatchFile  = "sf3_s2_cn_enhanced_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 2 - Nerawareta Miko (CN Enhanced v1.0.3)"
        ExpOutSha  = "0b6cb9d4199720d602dab0211ada714797c94042aeca7309aebf7e10d034924c"
        Track2Idx  = "29:00:37"
    },
    @{
        Id         = "Scenario 3（冰壁的邪神宫 · Redump 日版）"
        Short      = "S3"
        BaseLabel  = "Redump 日版"
        Size       = 508594128L
        OrigSha    = "ee31a9be6552a075266d95c92c881a5db3cb4958ceaa3cea793f43c9cd8b4a1f"
        PatchFile  = "sf3_s3_from_jp_redump_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 3 - Hyouheki no Jashingu (CN Enhanced v1.0.3)"
        ExpOutSha  = "5d28ec7578c4396b1a2229c0bb2ec2c755a7426921dc7481af59a62beb35c241"
        Track2Idx  = "48:03:14"
    },
    @{
        Id         = "Scenario 3（冰壁的邪神宫 · 意志之路 2009）"
        Short      = "S3"
        BaseLabel  = "意志之路 2009"
        Size       = 510059424L
        OrigSha    = "c5a58256a4943e6bfe8ee44122486dcc33af0dae0dd039ef149d7f6fe70f76d5"
        PatchFile  = "sf3_s3_cn_enhanced_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 3 - Hyouheki no Jashingu (CN Enhanced v1.0.3)"
        ExpOutSha  = "5d28ec7578c4396b1a2229c0bb2ec2c755a7426921dc7481af59a62beb35c241"
        Track2Idx  = "48:03:14"
    }
)

try {
    # 1. Locate xdelta3.exe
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
        Write-Host "[错误] 未找到 xdelta3.exe，请确保已完整解压三部曲补丁压缩包。" -ForegroundColor Red
        exit 1
    }

    Write-Host "[信息] 补丁工具：$Xdelta" -ForegroundColor Gray
    Write-Host "[信息] 正在扫描当前文件夹中的原盘 .bin（支持单盘或三盘同时放置）..." -ForegroundColor Cyan
    Write-Host ""

    $AllBins = Get-ChildItem -LiteralPath $WorkDir -Filter "*.bin" -File
    $PatchedCount = 0
    $DoneDiscs = @{}

    foreach ($spec in $DiscSpecs) {
        $patchPath = Join-Path $WorkDir $spec.PatchFile
        if (-not (Test-Path -LiteralPath $patchPath)) {
            continue
        }
        if ($DoneDiscs.ContainsKey($spec.Short)) {
            continue
        }

        $matched = $null
        $sizeMatches = $AllBins | Where-Object { $_.Length -eq $spec.Size }
        foreach ($cand in $sizeMatches) {
            $sha = (Get-FileHash -LiteralPath $cand.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($sha -eq $spec.OrigSha) {
                $matched = $cand
                break
            }
        }

        if (-not $matched) {
            Write-Host "[未发现] $($spec.Id)（需 $($spec.Size.ToString('N0')) 字节，SHA-256 $($spec.OrigSha.Substring(0,12))..），跳过。" -ForegroundColor DarkGray
            continue
        }

        Write-Host ">>> 正在处理 $($spec.Id)：$($matched.Name)" -ForegroundColor Green
        if (-not (Test-Path -LiteralPath $OutDir)) {
            New-Item -ItemType Directory -Path $OutDir | Out-Null
        }

        $tmpBin  = Join-Path $OutDir ("tmp_" + $spec.Short + "_patched.bin")
        $outBin  = Join-Path $OutDir ($spec.OutStem + ".bin")
        $outCue  = Join-Path $OutDir ($spec.OutStem + ".cue")
        if (Test-Path -LiteralPath $tmpBin) { Remove-Item -LiteralPath $tmpBin -Force }
        if (Test-Path -LiteralPath $outBin) { Remove-Item -LiteralPath $outBin -Force }

        $relSrc   = ".\" + $matched.Name
        $relPatch = ".\" + $spec.PatchFile
        $relTmp   = ".\output_sf3_trilogy_cn_enhanced_v1.0.3\tmp_" + $spec.Short + "_patched.bin"

        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        & $Xdelta -f -d -s $relSrc $relPatch $relTmp
        $xdExit = $LASTEXITCODE
        $ErrorActionPreference = $prevEAP

        if ($xdExit -ne 0 -or -not (Test-Path -LiteralPath $tmpBin)) {
            Write-Host "[失败] $($spec.Short) xdelta3 返回错误码 $xdExit。如原盘文件名含特殊字符，请临时重命名为 s1.bin/s2.bin/s3.bin 后重试。" -ForegroundColor Red
            exit 1
        }
        Move-Item -LiteralPath $tmpBin -Destination $outBin -Force

        $gotSha = (Get-FileHash -LiteralPath $outBin -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($gotSha -ne $spec.ExpOutSha) {
            Write-Host "[校验失败] $($spec.Short) 成品 SHA-256 不匹配！" -ForegroundColor Red
            Write-Host "  实际：$gotSha"
            Write-Host "  期望：$($spec.ExpOutSha)"
            exit 1
        }

        $cueContent = @(
            ('FILE "' + $spec.OutStem + '.bin" BINARY')
            '  TRACK 01 MODE1/2352'
            '    INDEX 01 00:00:00'
            '  TRACK 02 AUDIO'
            '    PREGAP 00:02:00'
            ('    INDEX 01 ' + $spec.Track2Idx)
        ) -join "`r`n"
        [System.IO.File]::WriteAllText($outCue, $cueContent + "`r`n", [System.Text.Encoding]::ASCII)

        Write-Host "    [校验通过] SHA-256 = $gotSha" -ForegroundColor Green
        $DoneDiscs[$spec.Short] = $true
        $PatchedCount++
    }

    Write-Host ""
    if ($PatchedCount -eq 0) {
        Write-Host "[错误] 当前文件夹未检测到与当前补丁包匹配的 S1/S2/S3 原盘 .bin。" -ForegroundColor Red
        Write-Host "当前目录内发现的镜像类文件：" -ForegroundColor Yellow
        $found = Get-ChildItem -LiteralPath $WorkDir -File | Where-Object { $_.Extension -match '^\.(bin|iso|chd|img|cue|mdf)$' }
        if ($found) {
            foreach ($f in $found) {
                Write-Host ("  - {0}  ({1:N0} 字节)" -f $f.Name, $f.Length)
            }
        } else {
            Write-Host "  (未发现任何 .bin / .iso / .chd 文件)"
        }
        Write-Host ""
        Write-Host "提示：请确认原盘类型与所下载的补丁包对应（Redump 日版原盘请用 From_JP_Redump 包并放入 Track 1 .bin；意志之路 2009 版请用标准包，如手头是 .chd 请先用 chdman extractcd 解出 .bin）。" -ForegroundColor Cyan
        exit 1
    }

    Write-Host "==================================================================" -ForegroundColor Green
    Write-Host "  [成功] 已完成 $PatchedCount 盘《光明力量 III：中文加强版 v1.0.3》构建！" -ForegroundColor Green
    Write-Host "==================================================================" -ForegroundColor Green
    Write-Host "输出目录：$OutDir" -ForegroundColor White
    Write-Host "请使用模拟器加载对应 .cue 文件（三部曲请务必在模拟器中手动开启 4MB/1MB 扩展内存卡，勿选 Auto）！" -ForegroundColor Cyan
    exit 0
}
catch {
    Write-Host ""
    Write-Host "[运行异常] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "欢迎将本窗口截图发到 GitHub Issues 或 B 站私信作者排查。" -ForegroundColor Yellow
    exit 1
}
