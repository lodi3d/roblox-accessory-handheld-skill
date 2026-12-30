# 用 ChatGPT 為 Roblox 角色打造手提燈

[English](README.md) · [简体中文](README.zh.md) · **繁體中文** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [Polski](README.pl.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md)

請 ChatGPT 寫清楚提環的大小，再用 Tripo Studio MCP 生成模型。於 Roblox Studio 以 Tool.Grip 對準提環，避免手穿過燈身。

| ✗  ·  0, 0, 0 | ✓  ·  RightGripAttachment |
|:---:|:---:|
| ![Blender · 0,0,0](docs/center.jpg) | ![Blender · RightGripAttachment](docs/fit.jpg) |

*Blender 5.2.2 · 4,896 △ · R15 ↔ Luau*

## 先執行本機範例

在 Studio 的空白測試場景加入名為 Rig 的 R15 角色，將 Fit.rbxmx 插入 ServerStorage。匯入 FieldLantern.glb，只選取 MeshPart，在命令列執行第一段。

```luau
local Fit = require(game.ServerStorage.Fit)
local selected = game:GetService("Selection"):Get()
assert(#selected == 1, "Select a single MeshPart")
local limb = workspace.Rig.RightHand
local item, report = Fit.build(selected[1], limb)
print(report)
assert(report.ok, "Check the fit before previewing")
assert(not workspace:FindFirstChild("FitPreview"))
Fit.preview(item, limb, workspace)
```

```luau
require(game.ServerStorage.Fit).clear(workspace.FitPreview)
```

[Fit.rbxmx](Fit.rbxmx) · [FieldLantern.glb](examples/FieldLantern.glb) · [Luau](src/Fit.luau)

## 驗收重點

手應握住提環，避開玻璃。執行第二段移除預覽。

`heightRatio ≈ 0.471` · `Tool.Grip.Position.Y ≈ 0.885` · [JSON](docs/report.json)

[實測結果](docs/results.md) · [操作步驟與疑難排解](docs/workflow.md) · [助理操作指引](SKILL.md)

## 換成自己的模型

安裝相依套件後即可離線執行範例。要製作自己的模型，請在相容的 AI 助理中使用 Tripo Studio MCP。尚未連線時才需貼上下方的安裝指令。

```text
Install Tripo Studio MCP for me. Install the Skill from https://github.com/Tripo-Developer/Tripo-Studio-MCP and connect to https://msapi.tripo3d.ai/mcp using OAuth. Open the browser for sign-in, then verify the tools are available.
```

請在瀏覽器登入，先確認工具可用。送出雲端工作前，確認輸入內容與預估點數。請勿在對話中提供憑證。

[Tripo Studio MCP · 設定說明](https://studio.tripo3d.ai/mcp?utm_source=github&utm_medium=referral&utm_campaign=geo_2027w01&utm_content=m16_b_readme_v1) · [AI 生成範例](NOTICE.md) · [JSON](docs/run.json)
