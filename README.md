# FlowDay

> 本地优先的日常任务、时间线与复盘；支持主题、提醒与数据备份。

| 项目 | 值 |
| --- | --- |
| bundleName | `com.jason.flowday` |
| 应用名称 | FlowDay |
| 版本 | `1.0.0`（versionCode `1000000`） |
| 模块名 | `entry`（单模块应用） |
| 开发语言 | ArkTS / ArkUI（Stage 模型） |
| 界面语言 | 简体中文（默认）、English（`en_US` 资源） |
| 开源协议 | Apache-2.0（[Apache License 2.0](http://www.apache.org/licenses/LICENSE-2.0)） |

---

## 项目简介

FlowDay 是运行在 HarmonyOS 上的**单模块（entry）ArkTS 应用**，
基于 **Stage 开发模型**构建，
把任务、情境（状态）、专注计时与复盘收敛进同一套页面流，
数据按日期独立保存。

**数据策略（本地优先 / local-first）**：以本机为唯一数据源。
任务、时间线、复盘、提醒等写入本机**关系型数据库（RDB，`FlowDayMain.db`）**，
同一份 JSON 快照**双写**到 **Preferences** 作为降级备份；
首次启动从旧版 Preferences 自动迁移并清空旧键。

**核心结构**：单页面 `pages/Index`（`main_pages.json` 中仅注册该页），
底部固定五个 Tab（今日时间线 / 任务 / 专注 / 复盘 / 设置），
全部功能通过 Tab 与叠加弹层完成。

| 维度 | 值 |
| --- | --- |
| 运行时 OS | HarmonyOS（`runtimeOS: "HarmonyOS"`） |
| 目标 SDK | `6.0.0(20)`（`targetSdkVersion`） |
| 最低兼容 SDK | `5.0.0(12)`（`compatibleSdkVersion`） |
| 设备类型 | `phone`、`tablet`、`2in1` |
| 编译 SDK | **未声明**（`build-profile.json5` 无 `compileSdkVersion` 字段，待补充） |

---

## 功能特性

### 1. 情境（状态）切换

五种情境，切换后向时间线追加记录并影响下一步建议：

- **专注中** —— 通知降噪、记录当前目标
- **通勤中** —— 衔接路线 / 会议 / 音频
- **会议中** —— 保留重点提醒、会后生成行动项
- **学习中** —— 按章节推进、沉淀笔记
- **休息中** —— 暂停任务压力、恢复精力

### 2. 今日时间线

状态切换、任务新增、专注、模板套用、报告生成等动作按时间自动追加为条目，
可按 `全部` / `任务` / `专注` / `复盘` 筛选。

### 3. 任务管理

- 新建 / 编辑 / 删除任务（标题、日期、时间、优先级），删除需二次确认
- 点按卡片切换完成状态；优先级 `紧急` / `重要` / `普通` 可循环切换
- 筛选 `全部` / `待办` / `高优先` / `已完成`，
  搜索框按任务、时间、状态或优先级检索
- `归档已完成` 移出今日已完成项并记入时间线
- 任务时间为空时用占位常量 `手动添加`
  （不在卡片展示）

### 4. 专注会话与计时

- 时长预设 5 / 15 / 25 / 45 / 60 分钟（默认 25），
  非标准时长显示「N 分钟（自定义时长）」
- Canvas 圆形倒计时环，支持开始 / 暂停 / 重置
- 开始前必须填写专注目标，
  否则提示「请先填写专注目标再开始计时」
- 结束后弹「记录专注成果」可填写完成情况并保存，也可跳过
- 专注次数与分钟数进入复盘统计

### 5. 复盘与统计

- 仪表盘：连胜天数、今日完成、日均专注、高效日、专注次数、专注分钟
- 「近 30 日平均完成率」仅统计当日有任务的日期
- 「主要优先级」按近 30 天任务条目统计
- 历史完成率：累计完成、平均完成率、记录天数、最高完成日
- `生成近 7 日周报` / `生成近 30 日月报` 汇总后记入时间线，
  可复制全文

### 6. 提醒中心与系统代理提醒

- 提醒含内容、24 小时制时间（如 `16:30`）、归属日 `dateKey` 与状态
  （`等待中` / `已到点` / `已过期` / `未到日` / `已处理`）
- 可添加、完成、删除；时间非法时提示「请使用 24 小时格式时间，例如 16:30」
- 内容与时间齐全时经**系统代理提醒**（`reminderAgentManager`，`REMINDER_TYPE_CALENDAR`）
  到点下发系统通知，
  点击后经 `routerDetail: 'open_reminders'` 回到「设置 → 提醒事项」
- 需通知授权与 `ohos.permission.PUBLISH_AGENT_REMINDER`；
  **失败不影响本地提醒列表写入**

### 7. AI 任务整理与摘要生成

「快速添加任务」输入口语化文本
（如 `明天交报告，下午联系客户，晚上复习英语`），
点「整理成下一步行动」拆成多条任务：

- 配置了远程拆分接口时：校验 URL 必须以 `https://` 开头，否则提示
  「远程拆分仅支持以 https:// 开头的地址，已改用本地规则」
- 通过后申请 `ohos.permission.INTERNET` 并 `POST` 该地址，请求体 `{"text":"..."}`，
  期望响应 `{"lines":["..."]}`
- 未配置、非 HTTPS、权限被拒、网络异常或响应无有效条目时，
  一律回退**本地规则拆分**（按逗号、分号、换行分隔）

「生成 AI 复盘」「生成今日摘要」当前由**本地规则**生成，不依赖网络。

> **实现现状（待补充）**：`FlowAiService` 已在 `Index.ets` 中 `import`，
> 但页面逻辑**尚未调用**其 `splitTasks()` / `generateReview()`；
> 设置页的「服务商 / API Key / 接口地址 / 模型名称」可填写并随数据持久化，
> **实际发起拆分的仍是 `FlowRemoteAi` → `aiSplitUrl`**。

### 8. 主题与外观

- 六套主题色 `系统蓝`(ios)、`雾光紫`(liquidGlass)、`薄荷青`(droplet)、`靛海蓝`(ocean)、
  `晨曦橙`(sunrise)、`森雾绿`(forest)，默认 `forest`
- 外观模式 `跟随系统` / `浅色` / `深色`；「雾光紫」启用毛玻璃质感
- 深色模式由 `resources/dark/` 覆盖；动效常量集中在 `FlowDayMotion.ets`，
  可用 `FLOW_DAY_UI_MOTION_ENABLED` 关闭

### 9. 自动化模板与剪贴板

- 内置四套模板（`通勤接续`、`深度专注`、`学习整理`、`晚间复盘`）：
  点「套用」同时切换情境、设定专注时长、写入专注目标，
  并生成任务与时间线记录；支持保存 / 删除自定义模板
- 可复制：复盘文本、今日摘要、周报 / 月报文本、
  当前任务列表与时间线（含筛选）、完整数据备份（JSON）、当日快照文本

### 10. 数据导出、导入与清空

- **导出**：复制带版本与导出时间的 JSON 信封（`flowdayBackup: "v1"`、`schemaVersion`、
  `exportedAt`、`appVersionName`、`store`），兼容旧版裸 `FlowDayStore`
- **导入**：从剪贴板读取并校验日期键（`yyyy-MM-dd`）与快照字段、补齐缺省值；
  可选**合并日记录**（同日以备份为准，保留本机主题 / 外观 / AI 配置）
  或**全部替换**（整库以备份为准并取消系统提醒）
- **复制当日快照文本**（仅当日摘要）；
  **清空所有数据**则删除任务、时间线、提醒、模板、AI 地址与外观设置

### 11. 桌面服务卡片与华为账号

- 卡片 `FlowDayStatusCard` 支持 **2*2**（`defaultDimension`）与 **2*4** 两种尺寸，
  展示当前状态、下一个任务、专注时间、完成率（2*4 追加待办数）
- 数据由 `FlowDayFormAbility` 从 `FlowStorage` 读取组装，保存后尝试刷新；
  入口支持 `scheme: flowday` / `host: focus` / `path: /` 跳转
- 设置页内置华为账号一键登录（可选）：
  登录后拉取 `profile` 与 `serviceauthcode` 权限下的资料，
  持久化 `nickName` / `avatarUri` / `unionID` / `openID`；
  **需在 AGC 侧开通 Account Kit 并配置 `client_id`**

### 12. 响应式布局、系统备份与双语资源

- 依据窗口宽度切换 `compactLayout`（紧凑）与 `tabletLayout`（宽屏平板）；
  沉浸式全屏 + 透明状态栏
- 系统配置变化经 `eventHub` 事件 `flowday_event_config_changed` 通知页面刷新
- `EntryBackupAbility`（`BackupExtensionAbility`）参与系统备份 / 恢复
  （`allowToBackupRestore: true`）
- `resources/base/`（中文）与 `resources/en_US/`（英文）双份资源，
  少量文案由 `FlowDayLang.resolveFlowDayLang()` 按 locale 分支
- 实测 `base` **395** 条、`en_US` **384** 条，
  `en_US` 中含中文的值为 **0**（已全文英译）

⚠️ **11 个键仅存在于 `base`**，英文环境回落到中文资源：

`toast_manual_task_title_required`、`tasks_open_timeline_add`、`task_filter_empty_title`、
`task_filter_empty_detail`、`tasks_data_date_label`、`review_quick_nav_hint`、`focus_quick_nav_hint`、
`toast_no_done_to_archive`、`toast_reset_today_done`、`toast_reminder_added`、`toast_period_report_updated`

**面向英文市场上架前建议补齐（待补充）。**

### 13. 已知缺口：「跨设备接续」仅为界面文案

- 界面存在「跨设备接续」「手机 / 手表 / 平板 / 智慧屏」等设备角色文案与行动建议
- 但**当前源码未引入任何分布式 / 接续 API**
  （已检索全仓，无 `@kit.Distributed*`、`distributedDeviceManager`、
  `continuation` 等引用）
- 该部分仅为**界面层建议文案**，并非真实的跨设备数据同步或任务接续；
  真实跨设备能力待补充

---

## 技术栈

| 分类 | 选型 |
| --- | --- |
| 语言 / UI / 模型 | ArkTS（`.ets`）严格类型（`strictMode.caseSensitiveCheck`、`useNormalizedOHMUrl`）；ArkUI 声明式（`@Entry` / `@Component` / `@State` / `@Prop`）；Stage 模型 |
| Ability 形态 | 1 个 `UIAbility` + `FormExtensionAbility`（卡片）+ `BackupExtensionAbility`（备份） |
| 持久化 ① | **RDB**：`FlowDayMain.db`，表 `flowday_kv`（`k` / `v`）与 `flowday_day`（`date_key` / `snapshot_json`），安全等级 `S1`，`DB_VERSION = 1` |
| 持久化 ② | **Preferences**：`STORE_NAME = 'flowday_store'`，键 `flowday_snapshot`（RDB 双写降级备份）+ `flowday_huawei_account_v1` |
| 系统能力 | `@kit.NetworkKit` 的 `http`（`POST`，connectTimeout 8000–15000ms，readTimeout 20000–30000ms）；`reminderAgentManager` + `notificationManager`；`@kit.FormKit`；`@kit.AccountKit` |
| 基础 / 绘制 | `pasteboard`；`abilityAccessCtrl.requestPermissionsFromUser`；`hilog`（`DOMAIN = 0x0000`，`TAG = 'FlowDay'`）；ArkUI `Canvas` 自绘环形进度 |
| 测试 / 构建 / 检查 | `@ohos/hypium` + `@ohos/hamock`；hvigor（`modelVersion: "6.0.0"`）与 `@ohos/hvigor-ohos-plugin`；Code Linter 规则见 `code-linter.json5` |

**运行时三方依赖：无。** 根与 `entry` 的 `oh-package.json5` 中 `dependencies` 均为空对象 `{}`，
全部能力基于 HarmonyOS 系统 Kit 实现
（清单见下节与「配置说明」）。

---

## 目录结构

```
OpenHarmony-MuJie-FlowDay/
├── AppScope/                       # 应用级配置与资源（app.json5、分层图标）
├── entry/                          # 唯一模块（entry 类型）
│   ├── src/main/
│   │   ├── module.json5            # 权限、Ability、ExtensionAbility、pages 声明
│   │   ├── ets/
│   │   │   ├── entryability/EntryAbility.ets              # 主 UIAbility
│   │   │   ├── entrybackupability/EntryBackupAbility.ets  # 系统备份 / 恢复
│   │   │   ├── formability/FlowDayFormAbility.ets         # 桌面卡片 Form Extension
│   │   │   ├── pages/Index.ets                            # 唯一页面（2166 行）
│   │   │   ├── widget/pages/FlowDayCard.ets               # 卡片入口页（2*2 / 2*4）
│   │   │   ├── component/          # 标题栏、剪贴板辅助、页面纯逻辑、主题色板；tabs/ 下为
│   │   │   │                       # 底部五 Tab 导航、五个面板、筛选纯函数与两个 Canvas 圆环
│   │   │   └── common/             # 20 个模块：数据模型、纯逻辑（FlowLogic，1002 行）、RDB、
│   │   │                           # 载入保存、代理提醒、卡片刷新、远程拆分 / OpenAI 封装、
│   │   │                           # 华为账号、剪贴板、网络权限、双语、事件、动效与样式令牌
│   │   └── resources/
│   │       ├── base/               # element、media、profile（main_pages / form_config /
│   │       │                       # backup_config）
│   │       ├── dark/               # 深色模式资源
│   │       └── en_US/element/string.json   # 英文文案（1540 行）
│   ├── src/mock/  src/ohosTest/  src/test/  # Mock 配置（空）、仪器化测试、单元测试
│   └── build-profile.json5 / hvigorfile.ts / obfuscation-rules.txt / oh-package.json5
├── hvigor/hvigor-config.json5      # hvigor 版本（modelVersion 6.0.0）与执行 / 日志选项
├── build-profile.json5             # 应用级构建配置：签名、产品、SDK 版本、模块列表
├── build-profile.json5.example     # 签名占位模板（真实签名替换为 <PATH_TO_*> 占位符）
├── code-linter.json5 / hvigorfile.ts / oh-package.json5 / oh-package-lock.json5
└── .gitignore / LICENSE（Apache License 2.0 全文）/ README.md（本文件）
```

> 统计：`entry/src/main/ets` 下共 **38 个 `.ets` 源文件**；`common/` 20 个、
> `component/`（含 `tabs/`）13 个、其余 Ability 与页面 5 个。

---

## 环境要求与构建运行

| 项目 | 要求 |
| --- | --- |
| DevEco Studio | **6.0.0 或更高**（需支持 `modelVersion 6.0.0` 与 API 20 SDK） |
| HarmonyOS SDK | 需安装 **API 20（HarmonyOS 6.0.0）**；最低运行系统 HarmonyOS **5.0.0（API 12）** |
| compileSdkVersion | **项目未声明**（只有 `targetSdkVersion` 与 `compatibleSdkVersion`，待补充） |
| Node.js / ohpm | 使用 DevEco Studio 随附版本；依赖经 ohpm 拉取 |
| 设备 | 真机或模拟器，支持 `phone` / `tablet` / `2in1` |

### ⚠️ 关于 hvigorw 包装脚本

**本仓库不包含 `hvigorw` / `hvigorw.bat`，也不包含 `local.properties`**（已递归检索确认），
因此命令行构建需**直接调用 DevEco Studio 自带的 hvigorw**：

```powershell
$env:DEVECO_SDK_HOME='<DevEco Studio 安装目录>\sdk'
& '<DevEco Studio 安装目录>\tools\hvigor\bin\hvigorw.bat' assembleHap --mode module -p module=entry@default -p product=default
```

工程已升级到 `modelVersion 6.0.0` 与 `targetSdkVersion 6.0.0(20)`，
请使用 **DevEco Studio 6.0.0 及以上**。
若要补齐包装脚本：用 DevEco Studio 打开工程
（IDE 会依据 `modelVersion` 生成 `local.properties`），
或从同版本 DevEco Studio 空工程复制 `hvigorw`、`hvigorw.bat`
与 `hvigor/hvigor-wrapper.js`。

### 构建与运行步骤

在工程根目录执行 `ohpm install`
（根与 entry 的 `dependencies` 均为空，只拉取 devDependencies），
再用 DevEco Studio `File → Open` 打开工程根目录并等待 Sync 完成。

**签名配置（必须替换）**：`build-profile.json5` 的 `app.signingConfigs[0]`
当前指向**开发者本机绝对路径**与加密后的口令，
在其他机器上无法直接使用。可任选：

- **自动签名**：`File → Project Structure → Signing Configs` →
  勾选 `Automatically generate signature`
- **手动替换**：参照 `build-profile.json5.example`，替换 `certpath` / `profile` / `storeFile` /
  `keyAlias` / `keyPassword` / `storePassword` 六项

> 签名材料（`.cer` / `.p7b` / `.p12`）与口令属于敏感信息，请勿提交到版本库。

包装脚本就绪后，在工程根目录执行（macOS / Linux 用 `./hvigorw`）：

```bash
hvigorw.bat clean
hvigorw.bat assembleHap --mode module -p product=default -p buildMode=debug   # 或 buildMode=release
hvigorw.bat codeLinter
```

`product` 对应 `app.products[0].name = "default"`，
构建模式对应 `app.buildModeSet` 的 `debug` / `release`；
产物为 `entry/build/default/outputs/default/entry-default-signed.hap`，
`release` 混淆默认**关闭**（规则文件 `entry/obfuscation-rules.txt`）。

```bash
hdc install entry/build/default/outputs/default/entry-default-signed.hap
hdc shell aa start -a EntryAbility -b com.jason.flowday
```

也可在 DevEco Studio 中点击 `Run` 运行。**测试**：单元测试 `entry/src/test/`，
仪器化测试 `entry/src/ohosTest/`（模块 `entry_test`），
基于 `@ohos/hypium` + `@ohos/hamock`。

---

## 使用说明

应用只有一个页面，所有功能通过底部五个 Tab 与叠加弹层完成：

- **今日**：问候语、今日任务进度与时间线（可筛选），
  右下角「+」快速新增任务
- **任务**：搜索 + 筛选 chip，点按切换完成状态，
  卡片可切换优先级 / 编辑 / 删除
- **专注**：填专注目标 → 选时长 → 倒计时（暂停 / 重置）→ 记录成果或跳过
- **复盘**：仪表盘、近 30 日平均完成率与历史完成率、周报 / 月报与复制

### 设置 Tab（Hub + 子页）

| 路由 | 名称 | 内容 |
| --- | --- | --- |
| `hub` | 设置首页 | 汇总入口 + 快捷指令（添加任务 / 开始专注 / 查看周报 / 导出数据） |
| `theme` | 外观与主题 | 主题色（六选一）与外观（跟随系统 / 浅色 / 深色） |
| `templates` | 自动化模板 | 内置四套模板「套用」+ 保存 / 删除自定义模板 |
| `reminders` | 提醒事项 | 添加（内容 + 24 小时制时间）、完成、删除；查看提醒列表 |
| `ai` | AI 服务 | `AI 服务配置`（服务商、API Key、接口地址、模型名称）；`可选 · 远程拆分接口`（HTTPS URL） |
| `data` | 数据与备份 | 导出 / 导入 / 清空、生成周报月报、归档今日已完成任务 |
| `about` | 关于 FlowDay | 版本信息、使用引导、隐私与数据说明 |

**首次启动引导**（四步）：

- ① 先选当前情境 —— 专注 / 通勤 / 会议 / 学习 / 休息会影响下一步建议
- ② 把碎片写进 AI 整理
- ③ 启动一段专注 —— 预设会同步到状态卡片和时间线
- ④ 晚上生成复盘 —— 按日期保存，方便明天继续

**桌面卡片**：可添加 **2*2** 或 **2*4** 尺寸服务卡片，
展示当前状态、下一个任务、专注时间与完成率（2*4 追加待办数），
保存数据后自动尝试刷新。

---

## 配置说明

### 权限声明

`entry/src/main/module.json5` 声明了 **3 个权限**，
`usedScene.when` 均为 `inuse`、
归属 `EntryAbility`：

| 权限 | 用途（`reason` 原文） |
| --- | --- |
| `ohos.permission.INTERNET` | 仅在填写远程拆分地址并向您的服务器发送碎片文本时使用网络（发起远程拆分前运行时申请）。 |
| `ohos.permission.GET_NETWORK_INFO` | 用于判断网络连接与华为账号服务。 |
| `ohos.permission.PUBLISH_AGENT_REMINDER` | 用于在到点由系统下发提醒通知（可选，拒绝后仍保留本地提醒列表）；由 `FlowReminderAgent.publishCalendarOnce()` 发布。 |

> 提醒通知还需运行时经 `notificationManager.requestEnableNotification()` 获得授权；
> 未授权时代理提醒静默跳过，
> 本地提醒列表不受影响。

### 必须填写的配置项

| 配置项 | 位置 | 当前值 | 说明 |
| --- | --- | --- | --- |
| `client_id` | `entry/src/main/module.json5` → `metadata` | `"000000000000000000"`（**占位值**） | 华为账号一键登录的 AGC OAuth 客户端 ID，**上架前必须替换**且须与 AGC 侧一致 |
| 隐私政策 URL | `common/FlowDayReleaseConfig.ets` → `FLOW_DAY_PRIVACY_POLICY_URL` | `''`（空串） | 填入可访问的 HTTPS 地址后「设置 → 关于」显示外链；留空则不显示 |
| 签名材料 | `build-profile.json5` → `app.signingConfigs[0].material` | 开发者本机绝对路径 | 参考 `build-profile.json5.example` 替换为自己的签名文件与口令 |

### 数据存储位置

| 存储 | 名称 | 内容 |
| --- | --- | --- |
| RDB | `FlowDayMain.db` | 表 `flowday_kv`（键 `flowday_snapshot` 存整包 JSON）、表 `flowday_day`（按 `date_key` 存每日快照，与整包双写） |
| Preferences | `flowday_store` | 键 `flowday_snapshot`（RDB 降级备份，RDB 可用时写回并清除）、键 `flowday_huawei_account_v1` |

> 载入顺序（`FlowStorage.load`）：
> RDB 整包 → RDB 按日表重建 → Preferences 迁移
> （迁移成功后写回 RDB 并清除 Preferences 旧值）。

---

## 第三方依赖与开源许可

### 运行时依赖

**无。** 根 `oh-package.json5` 与 `entry/oh-package.json5` 的 `dependencies` 均为空对象 `{}`，
应用能力全部由 HarmonyOS 系统 Kit 提供：
AbilityKit、ArkData、ArkUI、ArkTS、AccountKit、BackgroundTasksKit、BasicServicesKit、
CoreFileKit、FormKit、NetworkKit、NotificationKit、PerformanceAnalysisKit。

### 开发 / 测试依赖（devDependencies）

| 包名 | 版本 | 用途 | 是否进入应用产物 |
| --- | --- | --- | --- |
| `@ohos/hypium` | `1.0.24` | OpenHarmony 单元测试框架（`describe` / `it` / `expect`） | 否，仅测试构建 |
| `@ohos/hamock` | `1.0.0` | OpenHarmony 测试打桩（mock）框架 | 否，仅测试构建 |

两者均从 ohpm 官方仓库获取
（见 `oh-package-lock.json5`），
许可证以各自 ohpm 仓库页面为准。

### 内置（vendored）第三方代码

**无。** 已对全仓库检索 `copyright` / `licensed under` / `MIT` / `BSD` 等版权与许可头关键字，
**未发现任何第三方源码副本或 vendor 目录**；
`entry/src/main/ets` 下 38 个 `.ets` 文件与全部 SVG / PNG 资源均为本项目自有内容。
若后续引入第三方库或资源，
请在此处逐个列出并注明其许可证。

### 引用的系统权限与 Kit 清单

运行时依赖的 HarmonyOS 系统 Kit 见「技术栈」与「配置说明」；
这些 Kit 由 HarmonyOS SDK 提供，
遵循其各自的系统许可，不属于本项目的开源许可范围。

---

## 开源协议

本项目采用 **Apache License 2.0** 开源。全文见仓库根目录的 [LICENSE](LICENSE)，
或访问 <http://www.apache.org/licenses/LICENSE-2.0>。在 Apache License 2.0 下，你可以：

- ✅ **商业使用** —— 可将本软件用于商业目的
- ✅ **修改** —— 可修改源码并基于修改后的版本分发
- ✅ **分发** —— 可再分发原始或修改后的副本
- ✅ **专利授权** —— 贡献者授予你使用其相关专利的权利

同时你需要遵守：

- 📌 **保留版权与许可声明** —— 分发时须附带本项目的版权声明、许可证全文，
  并标明修改过的文件
- 📌 **保留 NOTICE** —— 若原作品含 `NOTICE` 文件，
  分发时须一并保留其中的归属声明

并请注意：

- ⚠️ **不提供担保** —— 本软件按「原样」提供，不附带任何明示或默示的担保
- ⚠️ **商标限制** —— 本许可证不授予使用本项目名称、商标或标识的许可

Copyright © MiaoSir1988

---

## 贡献指南与联系方式

欢迎提交 Issue 与 Pull Request：

- 基于 `main` 创建特性分支（如 `feature/xxx` / `fix/xxx`），
  保持 ArkTS 严格类型风格（避免 `any` / `unknown`），
  并让 `code-linter.json5` 规则集通过
- 提交前确保工程可编译，纯逻辑改动尽量补充 `entry/src/test/` 单元测试
- PR 中说明改动目的、影响范围与验证方式；
  改动 `FlowTypes.ets` 的 `FlowDayStore` / `FlowDaySnapshot` 属**破坏性变更**，
  会影响备份兼容性，请说明迁移方案

- **作者 / 维护者**：MiaoSir1988
- **GitHub 主页**：<https://github.com/jansin>
- **项目仓库**：<https://github.com/jansin/OpenHarmony-MuJie-FlowDay>（`git@github.com:jansin/OpenHarmony-MuJie-FlowDay.git`）

致谢 **OpenHarmony** / **HarmonyOS** 的基础框架与系统 Kit、**DevEco Studio** 的一体化工具链、
**@ohos/hypium** 与 **@ohos/hamock** 测试框架，以及所有提交 Issue、建议与代码的贡献者。

---

<sub>本文档基于仓库源码实际内容撰写；标注为「待补充」的内容表示在当前代码中未能确认，需后续核实。</sub>
