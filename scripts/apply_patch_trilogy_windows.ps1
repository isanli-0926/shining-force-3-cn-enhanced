$ErrorActionPreference = "Stop"
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$WorkDir = $PSScriptRoot
Set-Location -LiteralPath $WorkDir

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "  《光明力量 III：中文加强版 v1.0.3》三部曲一键打补丁工具" -ForegroundColor Yellow
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""

$OutDir = Join-Path $WorkDir "output_sf3_trilogy_cn_enhanced_v1.0.3"

$DiscSpecs = @(
    @{
        Id         = "Scenario 1（王都的巨神）"
        Short      = "S1"
        Size       = 249450768L
        OrigSha    = "8cccc95eae91c781497664119021577c3b73edd066a09f3979b8833e706ff163"
        PatchFile  = "sf3_s1_cn_enhanced_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 1 - Outo no Kyoshin (CN Enhanced v1.0.3)"
        ExpOutSha  = "8c73c2f89fd0befc64b3743312faf36cdf5d2ea9ad95129d3dbf687be9ec67c9"
    },
    @{
        Id         = "Scenario 2（被狙击的神子）"
        Short      = "S2"
        Size       = 308488320L
        OrigSha    = "b85db391ec3b987db0414ea88fcbdd1232cb013fa06ca823d2c29a207f456341"
        PatchFile  = "sf3_s2_cn_enhanced_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 2 - Nerawareta Miko (CN Enhanced v1.0.3)"
        ExpOutSha  = "bd678b46201811ca7c8b8b33d5f9ded7ea3ceb4e9ef4699ea240e691f5d5f5e9"
    },
    @{
        Id         = "Scenario 3（冰壁的邪神宫）"
        Short      = "S3"
        Size       = 510059424L
        OrigSha    = "c5a58256a4943e6bfe8ee44122486dcc33af0dae0dd039ef149d7f6fe70f76d5"
        PatchFile  = "sf3_s3_cn_enhanced_v1.0.3.xdelta"
        OutStem    = "Shining Force III Scenario 3 - Hyouheki no Jashingu (CN Enhanced v1.0.3)"
        ExpOutSha  = "aac566b5df4f04e8881ebcc25c6f4c339752c3eb878bdbce0dfe84f00bfddda9"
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
        Write-Host "[错误] 未找到 xdelta3.exe，请确保已完整解压 SF3_Trilogy_CN_Enhanced_v1.0.3_Patch.zip。" -ForegroundColor Red
        exit 1
    }

    Write-Host "[信息] 补丁工具：$Xdelta" -ForegroundColor Gray
    Write-Host "[信息] 正在扫描当前文件夹中的意志之路原盘 .bin（支持单盘或三盘同时放置）..." -ForegroundColor Cyan
    Write-Host ""

    $AllBins = Get-ChildItem -LiteralPath $WorkDir -Filter "*.bin" -File
    $PatchedCount = 0

    foreach ($spec in $DiscSpecs) {
        $patchPath = Join-Path $WorkDir $spec.PatchFile
        if (-not (Test-Path -LiteralPath $patchPath)) {
            Write-Host "[跳过] 未找到补丁文件 $($spec.PatchFile)" -ForegroundColor Yellow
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
            Write-Host "[未发现] $($spec.Id) 原盘（需 $($spec.Size.ToString('N0')) 字节，SHA-256 $($spec.OrigSha.Substring(0,12))..），跳过。" -ForegroundColor DarkGray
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

        # Copy source to pure-ASCII temp name if needed? Relative path works cleanly for ASCII/GBK; fall back safely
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
        ) -join "`r`n"
        [System.IO.File]::WriteAllText($outCue, $cueContent + "`r`n", [System.Text.Encoding]::ASCII)

        Write-Host "    [校验通过] SHA-256 = $gotSha" -ForegroundColor Green
        $PatchedCount++
    }

    Write-Host ""
    if ($PatchedCount -eq 0) {
        Write-Host "[错误] 当前文件夹未检测到任何校验匹配的意志之路 S1/S2/S3 原盘 .bin。" -ForegroundColor Red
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
        Write-Host "请把意志之路原盘 .bin（如手头是 .chd 请先用 chdman extractcd 解出 .bin）放入当前文件夹后重新运行。" -ForegroundColor Cyan
        exit 1
    }

    Write-Host "==================================================================" -ForegroundColor Green
    Write-Host "  [成功] 已完成 $PatchedCount 盘《光明力量 III：中文加强版 v1.0.3》构建！" -ForegroundColor Green
    Write-Host "==================================================================" -ForegroundColor Green
    Write-Host "输出目录：$OutDir" -ForegroundColor White
    Write-Host "请使用模拟器（SSF / Mednafen / RetroArch Beetle Saturn / Yaba Sanshiro）加载对应 .cue 文件。" -ForegroundColor Cyan
    exit 0
}
catch {
    Write-Host ""
    Write-Host "[运行异常] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "欢迎将本窗口截图发到 GitHub Issues 或 B 站私信作者排查。" -ForegroundColor Yellow
    exit 1
}
