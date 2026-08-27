# win-explorer-text-preview

让 Windows 资源管理器的预览窗格（`Alt + P`）原生预览 .md / .scss / .yaml 等文本文件——不装任何第三方软件，纯注册表配置，用户级、无需管理员权限、可一键撤销。

## 背景

资源管理器的预览窗格依赖「预览处理程序（Preview Handler）」渲染文件内容，而 Windows 默认注册的类型很少（图片、PDF、Office/WPS 文档等）。像 .md、.scss、.yaml、.log 这类记事本就能打开的文本文件，在预览窗格里是一片空白，只能靠 QuickLook 之类的第三方工具按空格预览。

本项目梳理了预览窗格的内置机制，提供一键脚本，把这些文本扩展名批量注册到系统自带的 **Windows TXT Previewer**。

## 原理

### 预览窗格的三层机制

| 机制 | 注册表位置 | 说明 |
|---|---|---|
| 显式预览处理程序 | `<扩展名或ProgID>\shellex\{8895b1c6-b41f-4c1c-a562-0d564250836f}` | 默认值为预览器 CLSID，优先级最高 |
| PerceivedType | `<扩展名>` 键的 `PerceivedType` 值 | 设为 `text` 时系统自动套用 TXT 预览器 |
| 无注册 | — | 预览窗格空白 |

解析优先级：**显式处理程序 > PerceivedType**（.txt 之所以开箱即用，正是因为 `.txt` 键上的 `PerceivedType=text`，而非显式注册）。

### 关键 GUID

- `{8895b1c6-b41f-4c1c-a562-0d564250836f}` — 预览处理程序的 shellex 接口 ID
- `{1531d583-8375-4d3f-b5fb-d23bbd169f22}` — Windows 自带 TXT Previewer（可在 `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PreviewHandlers` 中按名称核实）

### 写入位置

所有写入均在 `HKCU\Software\Classes`（当前用户），合并进 HKCR 生效：

- 无需管理员权限
- 不影响双击打开方式（文件关联不变）
- 不影响其他用户

## 快速开始

```powershell
# 1. 摸底：查看指定扩展名当前的预览注册状态
powershell -ExecutionPolicy Bypass -File scripts\Survey-PreviewState.ps1

# 2. 启用：批量启用默认 30 种文本扩展名（自动备份 + 生成撤销 reg）
powershell -ExecutionPolicy Bypass -File scripts\Enable-TextPreview.ps1

# 3. 验证：资源管理器中选中一个 .md 文件，按 Alt+P 打开预览窗格
```

### 自定义

```powershell
# 只启用指定扩展名
.\Enable-TextPreview.ps1 -Extensions '.md','.log','.toml'

# 被其他预览器占用的类型（如 .ts 默认挂 WMP 视频预览），强制改为文本预览
.\Enable-TextPreview.ps1 -OverrideHandler '.ts'

# 指定备份目录
.\Enable-TextPreview.ps1 -BackupDir 'D:\backup\preview'
```

## 默认启用的 30 种类型

```
.md .markdown .scss .sass .less .log .cfg .conf .config .properties
.toml .yaml .yml .vue .go .rs .rb .php .sh .ps1 .vbs .diff .env
.editorconfig .scala .kt .swift .lua .gradle .patch
```

已经开箱即用、无需处理的常见类型：`.txt .css .ini .xml .js .mjs .cjs .jsx .tsx .py .java .c .h .cpp .cs .sql .tsv .gitignore .bat .cmd`（文本）；`.html`（网页渲染）；`.csv`（WPS/Office 表格）；`.svg`（图片）。

## 撤销

`Enable-TextPreview.ps1` 每次运行会在备份目录生成 `Uninstall_<时间戳>.reg`，双击导入即可撤销该次全部修改。脚本只记录自己做的改动：已存在的键只删新增的 `PerceivedType` 值，新建的键整键删除。

## 进阶：强制覆盖被占用的类型

部分扩展名挂着其他预览器——例如 `.ts` 被默认识别为 MPEG-TS 视频（WMP 预览），或被 Microsoft Store 应用关联（AppX ProgID）接管。这类情况下单加 `PerceivedType` 无效（显式处理程序优先），需要用 `-OverrideHandler`：脚本会在**扩展级**和**当前生效的 ProgID 级**（自动识别 UserChoice / AppX 关联）双重写入 TXT 预览器，实现强制覆盖。

## 注意事项

- 部分已打开的资源管理器窗口可能需要重新打开，或重启资源管理器后才生效（任务管理器 → Windows 资源管理器 → 重新启动）
- 适用于 Windows 10 / 11
- 仅修改当前用户配置，卸载后即恢复原状
- 预览为纯文本渲染（与记事本看到的一致），不含语法高亮

## License

MIT
