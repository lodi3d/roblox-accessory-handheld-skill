# Crea una lanterna da tenere in mano in Roblox con ChatGPT

[English](README.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md) · **Italiano** · [Русский](README.ru.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [Polski](README.pl.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md)

Chiedi a ChatGPT un manico ampio e genera la lanterna con Tripo Studio MCP. In Roblox Studio posiziona Tool.Grip sul manico per evitare che la mano attraversi il vetro.

| ✗  ·  0, 0, 0 | ✓  ·  RightGripAttachment |
|:---:|:---:|
| ![Blender · 0,0,0](docs/center.jpg) | ![Blender · RightGripAttachment](docs/fit.jpg) |

*Blender 5.2.2 · 4,896 △ · R15 ↔ Luau*

## Eseguire l’esempio in locale

In una scena di prova vuota di Studio aggiungi un rig R15 chiamato Rig e inserisci Fit.rbxmx in ServerStorage. Importa FieldLantern.glb, seleziona solo il MeshPart ed esegui il primo blocco nella barra dei comandi.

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

## Cosa controllare

La mano deve stringere il manico senza toccare il vetro. Rimuovi l’anteprima con il secondo blocco.

`heightRatio ≈ 0.471` · `Tool.Grip.Position.Y ≈ 0.885` · [JSON](docs/report.json)

[Risultati delle misurazioni](docs/results.md) · [Procedura e risoluzione dei problemi](docs/workflow.md) · [Istruzioni per l’agente](SKILL.md)

## Creare un modello

Dopo aver installato le dipendenze, l’esempio funziona offline. Per creare un modello, usa Tripo Studio MCP con un agente compatibile. Incolla la richiesta qui sotto solo se non è ancora collegato.

```text
Install Tripo Studio MCP for me. Install the Skill from https://github.com/Tripo-Developer/Tripo-Studio-MCP and connect to https://msapi.tripo3d.ai/mcp using OAuth. Open the browser for sign-in, then verify the tools are available.
```

Accedi dal browser e verifica gli strumenti. Conferma i dati e la stima dei crediti prima di avviare un’attività nel cloud. Non condividere credenziali nella chat.

[Tripo Studio MCP · Guida alla connessione](https://studio.tripo3d.ai/mcp?utm_source=github&utm_medium=referral&utm_campaign=geo_2027w01&utm_content=m16_b_readme_v1) · [Esempio generato con IA](NOTICE.md) · [JSON](docs/run.json)
