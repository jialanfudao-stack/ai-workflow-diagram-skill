---
name: ai-workflow-diagram
description: >-
  Generate high-resolution PNG flow diagrams and arrow diagrams for AI-driven
  task workflows that explicitly highlight human-in-the-loop instruction,
  decision, and approval gates. Uses a hybrid workflow: renders crisp Japanese
  or English swimlane diagrams via HTML/SVG -> Chrome/Edge Headless PNG with a
  mandatory visual inspection loop, and outputs a concise Mermaid (.mmd) source
  alongside it for AI task execution and Git diffing. Use whenever the user asks
  to create a workflow diagram, flowchart, arrow diagram (PERT), AI task plan
  diagram, or process diagram showing where human approval or input is required.
---

# AI Workflow & Human-in-the-Loop Diagram Generator (Hybrid Skill)

AI エージェントでタスクを回すための **フローダイアグラム／アローダイアグラム** を、次の **ハイブリッド 2 系統（計 3 ファイル）** で生成するスキルです。

1. **人間確認用の高解像度 PNG 画像（`.png`）** ＋ 描画元 **HTML/SVG（`.html`）**
   - 既存の Chrome / Edge Headless で 2x Retina PNG を生成（追加 npm 依存ゼロ・日本語崩れゼロ）。
   - 「人間ゲート」「AI 自律タスク」「検証ゲート」の 3 段スイムレーンで役割分担を一目で可視化。
2. **AI タスク実行・Git 管理用の Mermaid ソース（`.mmd`）**
   - 同じフロー構造を短いテキストで保持し、別セッションの AI にそのまま手順書として渡せるようにする。

---

## Mandatory Workflow (5 Steps)

### Step 1: タスク分解と「人間ゲート」の抽出
図を書き始める前に、対象のタスクを必ず次の 4 カテゴリに分類する。

- **🙋 人間判断・秘密操作（Human Gate / オレンジ枠）**：方針決定、ログイン・2FA、API キーや秘密 URL の発行・保管、最終確認
- **🛑 本番変更 必須承認ゲート（Critical Approval Gate / 赤太枠）**：本番データ削除・上書き、課金・決済設定、DNS・本番デプロイ、顧客への実メール送信・SNS 公開投稿
- **🤖 AI 自律タスク（AI Autonomous / 青枠）**：調査、設計、コード実装、テスト作成、ドキュメント更新、ローカル実行
- **⚙️ 自動・実機検証ゲート（Verification Gate / 緑枠）**：ユニットテスト、`dry-run`、静的チェック、実機疎通確認（NG 時の差し戻し先を必ず定義）

あわせて以下を確定する：
- 並列実行できるトラック（例：人間が外部アカウント登録している間に AI が実装を進める）
- クリティカルパスと各タスクの目安所要時間
- 出力先ディレクトリ（指定がなければワークスペース内の `docs/diagrams/` 等、ユーザーが開きやすい場所）

### Step 2: AI 手順書用の Mermaid ソース（`<name>.mmd`）を出力
`flowchart LR`（または縦型が適する場合は `flowchart TD`）で `<name>.mmd` を作成する。
- 全ノード ID（`S0`, `H1`, `A1`, `G1`, `E0` 等）を HTML/SVG 版と **1 対 1 で完全一致** させる。
- クリティカルパスは太矢印（`==>`）、通常／並列パスは細矢印（`-->`）、NG 差し戻しは点線矢印（`-. "NG: ..." .->`）で記述する。

### Step 3: 人間確認用の HTML/SVG ソース（`<name>.html`）を出力
詳しいレイアウト規約・配色・SVG 構造は [SVG デザインガイド](./references/svg-design-guide.md) を読んで準拠する。

必須ルール：
- 外部 CDN・外部フォントに一切依存せず、OS 標準フォント（`"Yu Gothic UI", "Meiryo", "Hiragino Kaku Gothic ProN", sans-serif` 等）を明示指定する。
- `<svg viewBox="0 0 W H" width="W" height="H">` の幅・高さを `html, body` の固定サイズと一致させ、`overflow: hidden` にする。
- タイトルバー（目的・クリティカルパス合計時間）、3 段スイムレーン、並列実行の破線枠、差し戻し点線矢印、下部凡例バーを含める。
- 1 行の文字数を詰め込みすぎず、自然な区切りで `<text>` 行を分ける。

### Step 4: 高解像度 PNG（`<name>.png`）を生成
同梱の PowerShell スクリプト [scripts/render_png.ps1](./scripts/render_png.ps1)（このスキルフォルダ配下）を実行して 2x Retina PNG を生成する。

```powershell
powershell -ExecutionPolicy Bypass -File "<path-to-skill>\scripts\render_png.ps1" -HtmlPath "<absolute-path-to-html>" -OutputPng "<absolute-path-to-png>"
```

- `-Width` / `-Height` を省略すると、HTML 内の `<svg width="..." height="...">` から自動検出する。
- `-Scale` の既定値は `2`（Retina 2x）。
- **macOS / Linux の場合**：Chrome / Chromium の `--headless=new --force-device-scale-factor=2 --window-size=W,H --screenshot=<output.png> file://<html-path>` で同等の PNG を生成できる（PDF 出力が必要な場合は `--print-to-pdf=<output.pdf> --no-pdf-header-footer` を使用）。
- **サンドボックス対応**：使い捨ての一時プロファイルで Chrome / Edge を起動するため、通常はそのままサンドボックス内で完了する。環境依存で起動失敗した場合のみ通常権限で再実行する。

### Step 5: 視覚チェックループ（必須・省略禁止）
PNG を生成したら、**必ず画像ファイルを開いて目視検品** する。

チェック観点：
1. テキストの欠け・カード枠からのはみ出し・文字重なりがないか
2. 矢印がノードカードやラベルバッジを不自然に横断していないか
3. スイムレーン境界線や破線枠にラベルが被っていないか
4. 凡例と本文の色・線種（青太矢印＝クリティカルパス、赤点線＝NG 差し戻し等）が一致しているか

1 つでも違和感があれば `<name>.html` の座標・余白を修正し、Step 4 → Step 5 を繰り返して完璧な状態にしてからユーザーへ納品する。

---

## Deliverables to Report to the User

完了時は以下のファイルパスを簡潔に案内する：
- 高解像度 PNG 画像（`<name>.png`）
- AI 手順書用 Mermaid ソース（`<name>.mmd`）
- 描画元 HTML/SVG（`<name>.html`）
- 抽出した「人間ゲート一覧」と「クリティカルパス所要時間」の短い要約
