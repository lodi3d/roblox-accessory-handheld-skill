# Як створити ручний ліхтар для Roblox із ChatGPT

[English](README.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Türkçe](README.tr.md) · **Українська** · [Tiếng Việt](README.vi.md) · [Polski](README.pl.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md)

Попросіть ChatGPT описати широку ручку й створіть ліхтар у Tripo Studio MCP. У Roblox Studio розмістіть Tool.Grip на ручці, щоб рука не проходила крізь скло.

| ✗  ·  0, 0, 0 | ✓  ·  RightGripAttachment |
|:---:|:---:|
| ![Blender · 0,0,0](docs/center.jpg) | ![Blender · RightGripAttachment](docs/fit.jpg) |

*Blender 5.2.2 · 4,896 △ · R15 ↔ Luau*

## Запуск прикладу на комп’ютері

У порожній тестовій сцені Studio створіть персонажа R15 з назвою Rig і вставте Fit.rbxmx у ServerStorage. Імпортуйте FieldLantern.glb, виберіть лише MeshPart і виконайте перший блок у командному рядку.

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

## Що перевірити

Кисть має тримати ручку й не торкатися скла. Другий блок прибере попередній перегляд.

`heightRatio ≈ 0.471` · `Tool.Grip.Position.Y ≈ 0.885` · [JSON](docs/report.json)

[Результати вимірювань](docs/results.md) · [Послідовність дій і виправлення помилок](docs/workflow.md) · [Вказівки для агента](SKILL.md)

## Як створити власну модель

Після встановлення залежностей приклад працює без інтернету. Для створення моделі використовуйте Tripo Studio MCP у сумісному агенті. Вставте запит нижче, лише якщо підключення ще немає.

```text
Install Tripo Studio MCP for me. Install the Skill from https://github.com/Tripo-Developer/Tripo-Studio-MCP and connect to https://msapi.tripo3d.ai/mcp using OAuth. Open the browser for sign-in, then verify the tools are available.
```

Увійдіть через браузер і перевірте список інструментів. До запуску хмарного завдання підтвердьте вхідні дані та очікувані витрати кредитів. Не надсилайте облікові дані в чат.

[Tripo Studio MCP · Налаштування](https://studio.tripo3d.ai/mcp?utm_source=github&utm_medium=referral&utm_campaign=geo_2027w01&utm_content=m16_b_readme_v1) · [Приклад створено за допомогою ШІ](NOTICE.md) · [JSON](docs/run.json)
