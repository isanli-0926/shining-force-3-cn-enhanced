# 《光明力量 III：中文加强版》三部曲 + 特典盘补丁 v1.0.3

> **Shining Force III: Chinese Enhanced Edition (Scenario 1 / 2 / 3 + Premium Disc) — xdelta3 Patch Pack (v1.0.3)**  
> 作者：**isan**（[B 站主页](https://space.bilibili.com/7878035)）｜配套攻略站：[怀旧攻略站 · 光明力量 III](https://huaijiugl.cn/sf3/)

本仓库发布世嘉土星经典名作 **《光明力量 III》（Shining Force III）三部曲（剧本 1 / 2 / 3）+ 特典盘（Premium Disc）** 的 **中文加强版 v1.0.3** 纯差分补丁（`.xdelta`）。

> ⚠️ **重要声明（请先阅读）**  
> 本仓库与 Releases **仅提供原创汉化/增强差分补丁、开源打补丁工具 `xdelta3.exe`、辅助脚本与说明文档，绝不包含任何世嘉（SEGA / Camelot）原版游戏光盘镜像（ROM / ISO / BIN）**。使用前请自备对应校验的原盘镜像。
>
> 🚨 **三部曲模拟器必读（防「汉字空白/只剩标点」）**：剧本 1 / 2 / 3 中文加强版的中文字库加载在扩展内存卡中，游玩前**必须手动将模拟器卡带设为 `4MB RAM`（或 `1MB RAM`）**，**切勿保持 `Auto（自动）` 或 `Backup RAM`**（因日版原盘不需要扩展卡，选 `Auto` 不会挂载扩展卡，进入游戏会触发防死机兜底，表现为**只显示标点符号、汉字全部空白**）。主流模拟器一键设置路径见下方 [常见问题](#-常见问题faq)。*（特典盘采用内嵌字库，免扩展卡。）*
>
> 💡 **如果你只需要「特典盘 · 原版数值纯汉化版 v1.0.0」**：请前往原版纯汉化仓库 [shining-force-3-premium-disc-cn](https://github.com/isanli-0926/shining-force-3-premium-disc-cn)。  
> 💡 **打补丁求助与 Bug 反馈**：如遇文本、显示、兼容或打补丁流程问题，欢迎提交 **[GitHub Issues](../../issues)** 或在 **[B 站私信作者](https://space.bilibili.com/7878035)**（建议附截图与模拟器/设备版本）。

---

## 📸 v1.0.3 成品 ROM 实机画面预览

### 四盘标题页与章节卷轴（`LOGO.SPR` / `STTL1.SPR`）

![四盘 v1.0.3 标题页与章节卷轴](docs/previews/v103_artwork_readback.png)

### `GameHanFont-12px` 美化字库 + `T1–T11` 文本实机像素渲染（2×）

![v1.0.3 GameHanFont-12px 字库与文本渲染](docs/previews/v103_text_font_readback.png)

---

## ✨ 中文加强版核心特性一览（累计至 v1.0.3）

### 🆕 v1.0.3（2026-12-31 · 元旦发布版）
- **四盘全套字库美化（`GameHanFont-12px`）**：
  - 采用开源精品 12×12 像素汉字库 [GameHanFont-12px](https://github.com/kiler398/GameHanFont) 并逐字无损上移 1px（`rows 0..10`），与土星原版 `0–9` / `HP/MP` / `『』` 标点像素级基线对齐，同时保留右/底 1px 呼吸边距与投影空间。
  - 三部曲 `YZ_FONT.BIN` 补齐 8 个原漏映射位点与 2 处 OCR 修正（共更新 6,616 槽位）；特典盘同步替换 `reg_font` 全部 144 个汉字槽与 `cmp_glyphs` 1,404 个汉字，零模糊回退字。
- **全四盘 11 项文本与道具说明精修（`T1–T11`）**：
  - **道具说明对齐实际属性**：统一 `#196 黑洞炮`（`飞弹系列武器 发动必杀技`）、S3/特典 `#115 阿斯塔罗特之剑`（`刺剑系列武器 必杀技 诅咒 恢复MP`）、S3/特典 `#178 梅林之杖`（`权杖系列武器 必杀技 召唤雷神 回MP`）、四盘 `#188 半人马之箭`（`弓箭系列武器 必杀技 会心 回HP`）。
  - **专名与标点全盘统一**：统一 `布尔扎姆`、`艾尔贝塞姆`、`阿斯帕`（不动共和国名 `阿斯皮尼亚`）、`亚罗卡特`；三部曲 895 处三连中点 `···` 规范为省略号 `…`；统一召唤兽译名（列表名 `不死火凤凰`、语音 `不死鸟`，以及 `桑纳托斯` / `提亚玛特` / `普洛塞庇娜`）；修正特典盘 BGM 页签 `其他5` → `其他` 与两处 `...。` → `...`。
- **标题页与章节卷轴同步升级 `v1.0.3`**：四盘 `LOGO.SPR` 底栏署名与 S1/S2 `STTL1.SPR` 槽位 7 同步刷新。
- **第三部战斗 BGM 无缝衔接 + 原生平滑淡入修复（S3 `1ST.BIN`）**：
  - 修复第三部原版进出 3D 战斗后战场 BGM 总是重头播放的体验问题：进入战斗时改为 `SND_PauseSeq(0)` 暂停并保留当前乐句进度；退出战斗恢复时，利用原生恢复倒计时跨 3 帧（间隔 16.7 ms，彻底规避 SH-2 与 M68K `SDDRVS` 命令扫描竞争）依次下发 `SND_SetSeqVl(0, vol/2, 0)` → `SND_ContSeq(0)` → `SND_SetSeqVl(0, vol, 1)`，实现与第一部/第二部同款的约 1.5 秒原生平滑淡入衔接（Mednafen 与鸿蒙实机 SCSP 双重实测通过）。
- **全盘字形映射体检与 12 处 OCR 错字热修（2027-01-02 更新，维持 `v1.0.3`，S1 零改动）**：
  - 全量复查 S1/S2/S3 全部 2,730 条字符映射，确认第一部（S1）零误映；定点修复第二部（85 文件 505 处）、第三部（73 文件 426 处）共 12 处字形误映（`芭桑姐→芭桑妲`、`骷嵌→骷髅`、`忧秀/忧势/忧先/阿珂忧→优秀/优势/优先/阿珂优`、`结束嘤→结束喽`、`港伏/港入→潜伏/潜入`、`沉叙/叙寞→沉寂/寂寞`、`洗溧→洗澡`、`赤课→赤裸`、`逃之天天→逃之夭夭`、`五态→丑态`、`毫里→毫厘`、`拌击→抨击`），并同步修正特典盘 51 条对应文本（`芭桑妲` / `骷髅` / `阿珂优`）。严格按原字形槽位等长定点回写，零误伤正常词、存档 100% 互通。

### 🛠️ 历代加强版累计特性（v1.0.0 – v1.0.2，已全部完整继承）
- **文本融合与全面中文化**：以意志之路加强版（含增强玩法、道具、隐藏要素与语音字幕）为底层，融合陈志东完美汉化版精校文本；特典盘同步三部曲加强版 8 件增强道具、图标、角色成长与法术数据，实现 S3 通关存档无缝继承。
- **全套重绘高清像素头像与无遮挡美术**：四盘全角色 64×64 头像与对话动画（`KAO*.DAT` / `FACE64*.DAT`）、重绘 `#138 藏宝图` / `#178 梅林之杖` / `#196 黑洞炮` 24×24 道具图标、零遮挡标题页/载入画/章节卷轴与纯透明「请按开始键 / 正在读取中...」。
- **1M/4M 加速卡硬件自检兼容 + 无卡防报错兜底**：自动执行 ST-TECH-47 初始化（三部曲正常显示中文字库必须挂载 1M/4M 扩展内存卡；未插卡时安全回退为空白字模，不触发老版 CD READ ERROR 死机）。
- **6 项原版经典恶性 Bug 彻底修复（v1.0.2）**：
  1. **本阵仓库 99 满溢弹窗残留 Bug**（S1/S2/S3 `X026.BIN`）：仓库单道具满 99 拒收时正确关闭保管数弹窗，不再发生界面叠字。
  2. **封魔（Tier 1）`LUK=5` 持续 33 回合原版笔误**（S1/S2/S3/特典 `X013.BIN`）：修正为 3 回合。
  3. **反击率友情支援写死 +20% Bug**（S1/S2/S3/特典 `X013.BIN`）：修复为按亲密度查表 +15% / +17% / +20% / +25%。
  4. **S1 零必杀技武器基础会心/反击率缺失**（S1 `X013.BIN`）：对齐 S2/S3 由 0% 修正为 3%。
  5. **S1 角色状态页攻/防/敏 2 位截断 + 钢 Lv30 MP 成长笔误 + 黑洞炮调查标志位冲突**（`X026`/`X031`/`X033`/`X1BTL116`）与 **加罗修 2 转第 6 档 HP=12 恶性 Bug**（修正为 124）。
  6. **城镇/本阵菜单图标指针同步**（`X011`/`X021`）与 **纯英文 ASCII 镜像文件名 + 标准 ECMA-130 EDC/P-ECC/Q-ECC 扇区校验**，全面兼容 **SSF（含 R37CH）/ Mednafen / RetroArch (Beetle Saturn) / Yaba Sanshiro / 实机 ODE**。

---

## 📦 下载补丁

请前往右侧 **[Releases 页面](../../releases/latest)** 按你手头的原盘选择下载（**两套三部曲补丁生成的成品 ROM 100% 比特级一致**）：
- **三部曲一键包 · Redump 日版原盘适用（推荐海外/新玩家）**：`SF3_Trilogy_From_JP_Redump_CN_Enhanced_v1.0.3_Patch.zip`（约 25 MB，直接基于 **Redump 日版原盘 Track 1** 打补丁，内置官方 `xdelta3.exe` v3.1.0、Windows/macOS/Linux 一键脚本与 `.cue`，无需意志之路旧镜像）。
- **三部曲一键包 · 意志之路 2009 汉化版适用（轻量推荐）**：`SF3_Trilogy_CN_Enhanced_v1.0.3_Patch.zip`（约 8 MB，基于意志之路 2009 汉化版 `.bin`，内置 `xdelta3.exe` v3.1.0、一键脚本与 `.cue`）。
- **特典盘中文加强版一键包（Redump 日版双轨原盘适用）**：`SF3_Premium_Disc_CN_Enhanced_v1.0.3_Patch.zip`（含特典盘加强版 `.xdelta`、内置 `xdelta3.exe` v3.1.0、双轨强校验一键脚本与 `.cue`）。
- **独立 `.xdelta` 补丁**：Releases 同时提供全部 7 个独立 `.xdelta` 文件，方便使用 [Delta Patcher](https://github.com/marco-calautti/DeltaPatcher/releases) 图形界面手动应用。

---

## 🔍 所需原盘基线校验信息

### 1A. 三部曲方案一（直打）：基于 **Redump 日版原盘** `Track 1`（`MODE1/2352` `.bin`）

> 提示：使用 `SF3_Trilogy_From_JP_Redump_CN_Enhanced_v1.0.3_Patch.zip`（或 `*_from_jp_redump_v1.0.3.xdelta`）时，**只需放入对应日版原盘的 `Track 1.bin`** 即可直接一步生成完整单 `.bin` + 标准双轨 `.cue`（成品与方案二 100% 一致）。注意剧本 1 与剧本 2 为 **Rev A** 修正版。

| 盘片 | Redump 日版原盘 Track 1 常见文件名 | 精确字节数 | 原盘 Track 1 SHA-256 | 原盘 Track 1 MD5 |
| :--- | :--- | ---: | :--- | :--- |
| **剧本 1 (Rev A)** | `Shining Force III - Scenario 1 - Outo no Kyoshin (Japan) (Rev A) (Track 1).bin` | `247,717,344` | `f07b0d440e9bb05ff466ca1c9dad8cfd94b3009c1d2c999e06b9481cf3af1590` | `e69383cb9871efbb13b3a6cf988acf55` |
| **剧本 2 (Rev A)** | `Shining Force III - Scenario 2 - Nerawareta Miko (Japan) (Rev A) (Track 1).bin` | `307,093,584` | `2b385904b6f177885d2c0264555a79f5cb1333c731666de5ac1687b6338921e7` | `ecc6a3010c15c05743f707bf028a20d6` |
| **剧本 3** | `Shining Force III - Scenario 3 - Hyouheki no Jashinguu (Japan) (Track 1).bin` | `508,594,128` | `ee31a9be6552a075266d95c92c881a5db3cb4958ceaa3cea793f43c9cd8b4a1f` | `455c90108d57b4570cca42adb221bfbd` |

### 1B. 三部曲方案二（轻量）：基于「意志之路 2009 汉化版」标准 `MODE1/2352` `.bin`

> 提示：使用 `SF3_Trilogy_CN_Enhanced_v1.0.3_Patch.zip` 时适用。如果手头是意志之路 `.chd` 压缩镜像，先用 MAME 自带的 `chdman extractcd -i xxx.chd -o xxx.cue` 解出 `.bin`，核对字节数与 SHA-256 一致即可。

| 盘片 | 常见原文件名 | 精确字节数 | 原盘 SHA-256 | 原盘 MD5 |
| :--- | :--- | ---: | :--- | :--- |
| **剧本 1** | `Shining Force III Scenario 1 - Outo No Kyoshin (J) [T+SChi_20090907].bin` | `249,450,768` | `8cccc95eae91c781497664119021577c3b73edd066a09f3979b8833e706ff163` | `3d0e5c4591dd037ea457339f7eedde35` |
| **剧本 2** | `Shining Force III Scenario 2 - Nerawareta Miko (J) [T+SChi_20090914].bin` | `308,488,320` | `b85db391ec3b987db0414ea88fcbdd1232cb013fa06ca823d2c29a207f456341` | `cce9b2c439e8dae3c43e5e62ea7a61d0` |
| **剧本 3** | `Shining Force III Scenario 3 - Hyouheki No Jashingu (J) [T+SChi_20090914].bin` | `510,059,424` | `c5a58256a4943e6bfe8ee44122486dcc33af0dae0dd039ef149d7f6fe70f76d5` | `e87086c4eb2588ae05d2c798f0db2322` |

### 2. 特典盘（中文加强版）——基于 **Redump 标准双轨日文原盘**（Redump ID `6106979`）

> Track 2（音轨）与日文原盘 100% 字节一致，无需打补丁，直接复制即可。

| 轨次 | 常见原文件名 | 精确字节数 | 原盘 SHA-256 | 原盘 MD5 |
| :--- | :--- | ---: | :--- | :--- |
| **Track 1** | `Shining Force III Premium Disc (Japan) (Track 1).bin` | `555,869,328` | `f024e086293812f0dfa0b46626a9235ef0d54397d1b4a42d2f56036833da358a` | `0cde397b0f369631e4051e1f76ccfc25` |
| **Track 2** | `Shining Force III Premium Disc (Japan) (Track 2).bin` | `1,818,096` | `f5b6d03d99bb85f42066a4691df5b43cc4e64f792e434e38d68ebf15f10ea047` | `d4048c1e705f5c576dbd3dcdda9b9c19` |

---

## 🛠️ 打补丁教程（3 种方式任选）

### 方式一：Windows 一键脚本（推荐，压缩包已内置官方 `xdelta3.exe`）

1. 从 Releases 下载对应 `.zip` 补丁包并**完整解压**到任意文件夹。
2. 将你的原盘 `.bin` 放进**同一个文件夹**（三部曲支持放入 1 盘、2 盘或全部 3 盘一起批处理；脚本自动按字节数与 SHA-256 识别，不依赖文件名）。
3. 双击运行：
   - 三部曲：`apply_patch_trilogy_windows.bat`
   - 特典盘加强版：`apply_patch_premium_enhanced_windows.bat`
4. 等待数秒自动完成 **原盘校验 → 打补丁 → 生成纯英文 `.cue` → 成品 SHA-256 校验**，用模拟器加载输出目录里的 **`.cue`** 文件即可！

### 方式二：macOS / Linux 一键脚本

1. 安装 `xdelta3`（macOS：`brew install xdelta`；Ubuntu/Debian：`sudo apt install xdelta3`）。
2. 解压补丁包后在终端运行：

```bash
# 三部曲（自动识别目录中的 Redump 日版原盘 Track 1 或意志之路 2009 原盘）
chmod +x apply_patch_trilogy_macos_linux.sh
./apply_patch_trilogy_macos_linux.sh "/你的/原盘目录"

# 特典盘中文加强版（自动识别 Redump 日版 Track 1 & Track 2）
chmod +x apply_patch_premium_enhanced_macos_linux.sh
./apply_patch_premium_enhanced_macos_linux.sh "/你的/日文特典原盘目录"
```

### 方式三：Delta Patcher 图形界面（跨平台）

下载开源工具 **[Delta Patcher](https://github.com/marco-calautti/DeltaPatcher/releases)**，在 `Original file` 选择对应原盘 `.bin`、`XDelta patch` 选择对应 `.xdelta` 点击 **Apply patch**，随后将成品重命名为下方表格中的英文名并配齐同目录 `.cue` 即可。

---

## ✅ v1.0.3 补丁与成品校验值（SHA-256）

| 文件 | 大小 | SHA-256 |
| :--- | ---: | :--- |
| `sf3_s1_from_jp_redump_v1.0.3.xdelta`（基于 Redump 日版 Rev A） | `11,110,446 B` | `476bb60816a8250268362838f454db32b3f874f76c77f3037e3e5eb8c8def9d2` |
| `sf3_s2_from_jp_redump_v1.0.3.xdelta`（基于 Redump 日版 Rev A） | `11,300,776 B` | `2ebf6389182986120d49ba41e57fdf7a6750b0d33efe49abd655c09d5c5dc592` |
| `sf3_s3_from_jp_redump_v1.0.3.xdelta`（基于 Redump 日版） | `5,458,606 B` | `0ca5f26bfce7342d926166b5d3e6c795aa7cd966140b038566b1e7da29cb2aa10` |
| `sf3_s1_cn_enhanced_v1.0.3.xdelta`（基于意志之路 2009） | `1,646,884 B` | `589ad1e45048ebdbd28a3138cb905a8ce93fca26fe2f33b55443d70813bbc310` |
| `sf3_s2_cn_enhanced_v1.0.3.xdelta`（基于意志之路 2009） | `2,633,938 B` | `758d3d2b679023ca7b7ef175c02363e194716b81da99af8e11152bb88da58b89` |
| `sf3_s3_cn_enhanced_v1.0.3.xdelta`（基于意志之路 2009） | `3,978,812 B` | `72f1b66e3c80b4cffe91f5c5c46ea015b2860606110a8ea380929ee50375322c` |
| `sf3_premium_disc_cn_enhanced_v1.0.3_track1.xdelta`（基于 Redump 日版） | `3,405,457 B` | `222e20e3dc6f1847070db04467128fec4ec6980e0edc455bf5da90dd59e4f21b` |
| **成品 S1** `Shining Force III Scenario 1 - Outo no Kyoshin (CN Enhanced v1.0.3).bin` | `249,450,768 B` | `8c73c2f89fd0befc64b3743312faf36cdf5d2ea9ad95129d3dbf687be9ec67c9` |
| **成品 S2** `Shining Force III Scenario 2 - Nerawareta Miko (CN Enhanced v1.0.3).bin` | `308,488,320 B` | `0b6cb9d4199720d602dab0211ada714797c94042aeca7309aebf7e10d034924c` |
| **成品 S3** `Shining Force III Scenario 3 - Hyouheki no Jashingu (CN Enhanced v1.0.3).bin` | `510,059,424 B` | `5d28ec7578c4396b1a2229c0bb2ec2c755a7426921dc7481af59a62beb35c241` |
| **成品特典 Track 1** `Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 1).bin` | `555,869,328 B` | `30e61f7d81c3d189303b8de559fe1fc9d8be967944bd946ed3f511257a695655` |
| **成品特典 Track 2**（原盘复制）`Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 2).bin` | `1,818,096 B` | `f5b6d03d99bb85f42066a4691df5b43cc4e64f792e434e38d68ebf15f10ea047` |

---

## ❓ 常见问题（FAQ）

- **Q：三部曲进入游戏后只显示标点符号（`？` `，` `……` `。`）、中文汉字全是空白怎么办？**  
  A：**这是没有开启 1MB/4MB 扩展内存卡导致的**（并非补丁损坏）。因为日版原盘不需要扩展卡，大多数模拟器选 `Auto（自动）` 时不会挂载扩展卡，导致外挂汉字库无法载入而安全回退为空白（仅保留本体标点）。请**手动将模拟器卡带设为 4MB 扩展内存卡**（切勿选 `Auto` 或 `Backup RAM`），修改后**冷重启游戏（不要读取无卡时保存的即时存档）**：
  - **RetroArch（Beetle Saturn / Kronos 核心）**：快捷菜单 → `Core Options（核心选项）` → `Cartridge（卡带）` → 选 **`Extended RAM (4MB)`**，重启核心。
  - **SSF**：`Option` → `Option` → `Peripheral` → `Cartridge` → 选 **`4MB RAM Cartridge`**，确认后重启模拟器。
  - **Yaba Sanshiro**：设置 → `Cartridge` → 选 **`32Mbit (4MB) Extended RAM`**（注意别选成 `4Mbit Backup RAM` 记忆卡）。
  - **Saturn.emu（Android / iOS）**：**必须先加载游戏**，呼出菜单 → `System Actions`（系统操作）→ `Console Options`（主机选项）→ `Cart Type` → 选 **`4M RAM`**（或 `1M RAM`），在弹窗中点确认重启游戏（按单游戏保存，三部曲各自设一次即可）。
  - **Mednafen**：启动参数加 `-ss.cart extram4`（或在 `mednafen.cfg` 中设置 `ss.cart extram4`）。
  - *（注：**特典盘**采用场景内嵌字库，不依赖扩展内存卡。）*
- **Q：SSF 模拟器加载 `.cue` 报错怎么办？**  
  A：本版所有成品镜像与 `.cue` 均采用**纯英文 ASCII 文件名**，请确保加载 `.cue`（而非 `.bin`）并将 SSF 的 **Option → Peripheral → Area** 设为 **Japan**。
- **Q：存档能否与前版 `v1.0.1` / `v1.0.2` 互通？**  
  A：**100% 完全互通**。`v1.0.3` 仅更新字库、文本、标题页美术与第三部战场 BGM 衔接逻辑，未改动任何存档结构与事件标志位；三部曲之间与特典盘之间的通关存档继承也保持完全兼容（体验第三部战场 BGM 衔接修复时，请通过游戏内存档正常冷启读档，避免加载旧版即时存档）。

---

## 🙏 致谢与版权声明

- 《Shining Force III》（光明力量 III）及特典盘之商标、程序、美术、音乐与原版版权均归 **SEGA / Camelot** 所有。
- 衷心感谢 **意志之路汉化组**（加强版框架与语音字幕）与 **陈志东**（三部曲经典精校文本）为中文玩家留下的宝贵成果。
- 本版美化点阵字库源自开源项目 **[GameHanFont](https://github.com/kiler398/GameHanFont)**（许可协议附于 [LICENSES/GameHanFont-LICENSE](LICENSES/GameHanFont-LICENSE)）。
- 内置 Windows 工具 `xdelta3.exe` 来自官方开源项目 [jmacd/xdelta](https://github.com/jmacd/xdelta)（v3.1.0 x64，SHA-256 `6855c01cf4a1662ba421e6f95370cf9afa2b3ab6c148473c63efe60d634dfb9a`）。
- 本项目为非盈利性质的怀旧游戏本地化与考古修复分享，严禁将补丁或打补丁后的镜像用于商业倒卖、付费网盘引流等盈利行为。
- 仓库内脚本与文档遵循 [MIT License](LICENSE)。
