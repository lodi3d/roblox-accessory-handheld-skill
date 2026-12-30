# ChatGPT로 Roblox 손전등 소품 만들기

[English](README.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · **한국어** · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [Polski](README.pl.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md)

ChatGPT로 큰 손잡이가 달린 랜턴을 설계하고 Tripo Studio MCP로 생성합니다. Roblox Studio에서 Tool.Grip을 몸체 중앙 대신 손잡이에 맞춥니다.

| ✗  ·  0, 0, 0 | ✓  ·  RightGripAttachment |
|:---:|:---:|
| ![Blender · 0,0,0](docs/center.jpg) | ![Blender · RightGripAttachment](docs/fit.jpg) |

*Blender 5.2.2 · 4,896 △ · R15 ↔ Luau*

## 로컬에서 예제 실행

새 Studio 테스트 장소에 이름이 Rig인 R15 캐릭터를 추가하고 ServerStorage에 Fit.rbxmx를 넣습니다. FieldLantern.glb를 불러와 MeshPart만 선택하고 명령 모음에서 첫 코드를 실행합니다.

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

## 확인할 항목

손이 유리를 통과하지 않고 고리를 잡는지 확인합니다. 둘째 코드로 미리보기를 지웁니다.

`heightRatio ≈ 0.471` · `Tool.Grip.Position.Y ≈ 0.885` · [JSON](docs/report.json)

[측정 결과](docs/results.md) · [작업 순서와 문제 해결](docs/workflow.md) · [에이전트 지침](SKILL.md)

## 내 모델 만들기

필요한 도구를 설치하면 예제는 오프라인으로 실행됩니다. 새 모델을 만들 때는 호환되는 에이전트에서 Tripo Studio MCP를 사용하세요. 아직 연결하지 않았다면 아래 요청을 붙여넣으세요.

```text
Install Tripo Studio MCP for me. Install the Skill from https://github.com/Tripo-Developer/Tripo-Studio-MCP and connect to https://msapi.tripo3d.ai/mcp using OAuth. Open the browser for sign-in, then verify the tools are available.
```

브라우저에서 로그인하고 도구 목록부터 확인하세요. 클라우드 작업 전에는 입력과 예상 크레딧을 확인하세요. 채팅에 인증 정보를 올리지 마세요.

[Tripo Studio MCP · 연결 가이드](https://studio.tripo3d.ai/mcp?utm_source=github&utm_medium=referral&utm_campaign=geo_2027w01&utm_content=m16_b_readme_v1) · [AI 생성 예제](NOTICE.md) · [JSON](docs/run.json)
