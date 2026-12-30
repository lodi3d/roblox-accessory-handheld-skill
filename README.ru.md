# Как сделать ручной фонарь для Roblox с ChatGPT

[English](README.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md) · [Italiano](README.it.md) · **Русский** · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [Polski](README.pl.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md)

Попросите ChatGPT описать большую ручку и создайте фонарь в Tripo Studio MCP. В Roblox Studio поместите Tool.Grip на ручку, чтобы кисть не проходила сквозь стекло.

| ✗  ·  0, 0, 0 | ✓  ·  RightGripAttachment |
|:---:|:---:|
| ![Blender · 0,0,0](docs/center.jpg) | ![Blender · RightGripAttachment](docs/fit.jpg) |

*Blender 5.2.2 · 4,896 △ · R15 ↔ Luau*

## Запуск примера на компьютере

В пустую тестовую сцену Studio добавьте персонажа R15 с именем Rig и вставьте Fit.rbxmx в ServerStorage. Импортируйте FieldLantern.glb, выберите только MeshPart и выполните первый блок в командной строке.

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

## Что проверить

Кисть должна охватывать ручку, не задевая стекло. Второй блок удалит предпросмотр.

`heightRatio ≈ 0.471` · `Tool.Grip.Position.Y ≈ 0.885` · [JSON](docs/report.json)

[Результаты замеров](docs/results.md) · [Порядок действий и устранение ошибок](docs/workflow.md) · [Инструкция для агента](SKILL.md)

## Как создать свою модель

После установки зависимостей пример работает без интернета. Для создания своей модели используйте Tripo Studio MCP в совместимом агенте. Вставьте запрос ниже, только если подключения ещё нет.

```text
Install Tripo Studio MCP for me. Install the Skill from https://github.com/Tripo-Developer/Tripo-Studio-MCP and connect to https://msapi.tripo3d.ai/mcp using OAuth. Open the browser for sign-in, then verify the tools are available.
```

Войдите через браузер и проверьте список инструментов. До запуска облачной задачи подтвердите входные данные и оценку расхода кредитов. Не отправляйте данные для входа в чат.

[Tripo Studio MCP · Настройка подключения](https://studio.tripo3d.ai/mcp?utm_source=github&utm_medium=referral&utm_campaign=geo_2027w01&utm_content=m16_b_readme_v1) · [Пример создан с помощью ИИ](NOTICE.md) · [JSON](docs/run.json)
