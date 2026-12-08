# ai-workflow-diagram

> **[日本語](#-日本語) | [English](#-english)**

AI エージェントの並列タスクと「人間が介入・承認すべきポイント（Human-in-the-Loop）」を **高解像度アローダイアグラム（PNG / PDF）** と **AI手順書用 Mermaid（`.mmd`）** のハイブリッド2系統で自動生成する Agent Skill です。

An Agent Skill that generates **high-resolution arrow diagrams (PNG / PDF)** and **AI-executable Mermaid workflows (`.mmd`)** in a hybrid format to orchestrate parallel AI agent tasks alongside explicit Human-in-the-Loop decision and approval gates.

---

## 🇯🇵 日本語

### サンプル出力：占いサイト立ち上げワークフロー

![占いサイト立ち上げ アローダイアグラム（日本語版）](./examples/fortune-site-workflow-ja.png)

- 日本語版 Mermaid 手順書：[`examples/fortune-site-workflow-ja.mmd`](./examples/fortune-site-workflow-ja.mmd)
- 英語版 PDF（ベクター出力）：[`examples/fortune-site-workflow-en.pdf`](./examples/fortune-site-workflow-en.pdf)

この例では、人間が「ドメイン取得・Stripeテスト鍵発行（25分）」を進める裏で、**AI Agent A（UI・タロット演出：30分）** と **AI Agent B（占いロジック・結果DB：35分）** を **3トラック同時並列** で稼働させています。  
直列なら **175分** かかる工程が **120分（-55分／約31%短縮）** に圧縮され、本番課金切替やドメイン公開は赤い必須承認ゲート（`H4`）で確実にロックできます。

---

### アローダイアグラムとは？

**アローダイアグラム（PERT図）** とは、タスク同士の依存関係・並列実行できる工程・全体の最短所要時間を決める経路（**クリティカルパス**）を矢印で可視化するプロジェクト計画図です。

1950年代後半、3,000以上の組織が並列稼働した米海軍ポラリス計画で生まれた統計的手法（PERT）が原型で、各工程の不確実性を「楽観($o$)・最頻($m$)・悲観($p$)」の3点見積もりによる **ベータ分布**（期待時間 $T_e = (o + 4m + p) / 6$）で管理することで、計画全体の工期を **約20〜25%短縮** した実績で知られます。

---

### なぜAI並列タスク管理に効くのか？（統計学・実証データからの根拠）

1. **「人間レビュー」が新しいボトルネックになる（Faros AI / Bain）**  
   1万人超・1,255チームの開発テレメトリを分析した Faros AI の調査（Bain 引用）では、AI 導入でタスク完了数が約 **21%増加** した一方、PRサイズ肥大化（+154%）により **人間のレビュー時間が 91% 増加** しました。並列処理の理論（**アムダールの法則**）どおり、AI の実装速度を上げても人間承認が直列詰まりを起こせば全体の納期は縮まりません。
2. **並列合流点の統計的ワナ「マージバイアス」（MacCrimmon & Ryavec, 1964）**  
   複数トラックが合流する地点（例：`A3`）では最も遅い作業に全体が律速されるため、イェンセンの不等式より $E[\max(A, B)] \ge \max(E[A], E[B])$ となります。依存関係や合流点を曖昧にすると、平均工期の見積もりが **最大約30%楽観側にズレる** ことが数学的に示されています。
3. **自律AIの失敗連鎖を「検証ゲート」で断つ（CMU *TheAgentCompany*）**  
   カーネギーメロン大学らの実務ベンチマークでは、多段ステップ業務を AI に完全自律で丸投げすると **70〜76%が完遂できません**。確率論的にも、1工程の成功率が 90% でも 10 工程を無検証で直列につなぐと完遂率は $0.9^{10} \approx 34.9\%$ まで急落します。途中に **自動検証ゲート＋NG差し戻しループ** と **本番承認ゲート** を組み込むことが統計的に合理的です。

---

### このスキル（`ai-workflow-diagram`）の内容

- **4カテゴリ分類 × 3段スイムレーン**
  - 🙋 **人間判断・秘密操作（オレンジ枠）**：企画方針、ログイン、APIキー発行、実機レビュー
  - 🛑 **本番変更 必須承認ゲート（赤太枠）**：課金切替、本番デプロイ、データ変更、SNS公開
  - 🤖 **AI 自律タスク（青枠）**：並列エージェントでのUI・ロジック実装、結合、デプロイ
  - ⚙️ **自動・実機検証ゲート（緑枠）**：E2Eテスト、速度・OGP確認、NG時の赤点線差し戻しループ
- **ハイブリッド2系統出力（ノードID完全一致）**
  - **人間確認用**：HTML/SVG → Chrome / Edge Headless で **2x Retina 高解像度 PNG**（追加 npm 依存ゼロ・日本語崩れゼロ）
  - **AI実行・Git管理用**：同じノードIDの **Mermaid（`.mmd`）** を同時出力し、別セッションのAIへそのまま手順書として渡せる
- **必須の視覚検品ループ（Step 5）**
  - PNG 生成後に AI 自身が画像を目視確認し、文字はみ出し・ラベル被り・矢印ズレがあれば自動修正してから納品

---

### これを使うと何ができる？ / こんな人におすすめ

**できること**
- 人間が外部設定や承認をする裏で、複数AIエージェントを並列稼働させる段取りを即座に設計できる
- 課金・本番デプロイなど事故りやすい操作を赤い承認ゲートで事前ロックし、NG時の差し戻し先も明文化できる
- 生成した `.mmd` を別セッションの AI に渡して、そのまま手順書どおりに実装・検証を進められる

**おすすめな人**
- AI エージェントを複数・並列で動かして開発や業務を加速させたい人
- AI に任せつつ「自分が判断・承認すべき瞬間」だけ確実に押さえたい人
- 綺麗な図解（PNG/PDF）と Git 管理できる手順書（Mermaid）を同時に残したい人

---

### インストール・使い方

#### 1. スキルの導入

```bash
# skills CLI を使う場合
npx skills add jialanfudao-stack/ai-workflow-diagram-skill
```

または、このリポジトリ内の `skills/ai-workflow-diagram/` フォルダを、お使いのエージェントのスキルディレクトリ（例：`~/.gemini/config/skills/`、`~/.agents/skills/`、`.claude/skills/` など）にコピーしてください。

> **動作環境**：Windows の標準 Chrome / Edge＋PowerShell で追加パッケージ不要（npm 依存ゼロ）で動作します。macOS / Linux の場合は Chrome / Chromium の `--headless=new --screenshot`（PDFは `--print-to-pdf`）で同様に生成できます。

#### 2. プロンプト例

```text
ai-workflow-diagram スキルを使って、占いサイトをAIと並列で立ち上げるアローダイアグラムを作ってください。
決済（Stripe）の本番切替とドメイン公開は必須承認ゲートにしてください。
```

---

## 🇬🇧 English

### Sample Output: Fortune-Telling Website Launch Workflow

![Fortune-Telling Website Launch Arrow Diagram (English)](./examples/fortune-site-workflow-en.png)

- **Vector PDF (English)**: [`examples/fortune-site-workflow-en.pdf`](./examples/fortune-site-workflow-en.pdf)
- **AI-Executable Mermaid Source (English)**: [`examples/fortune-site-workflow-en.mmd`](./examples/fortune-site-workflow-en.mmd)
- **Japanese High-Res PNG**: [`examples/fortune-site-workflow-ja.png`](./examples/fortune-site-workflow-ja.png)

In this example, while a human handles domain purchase and Stripe test key setup (`H2`, 25 min), **AI Agent A** builds the UI and card animations (`A1`, 30 min) and **AI Agent B** implements the fortune engine and copy DB (`A2`, 35 min) across **3 concurrent tracks**.  
This compresses a **175-minute** serial workflow down to a **120-minute critical path (-55 min / ~31% reduction)** while keeping live billing and production cutover strictly locked behind a mandatory red approval gate (`H4`).

---

### What Is an Arrow Diagram (PERT)?

An **Arrow Diagram (PERT / CPM network diagram)** maps task dependencies, parallel execution tracks, and the **Critical Path**—the longest chain of dependent tasks that governs total completion time.

Originated in the late 1950s for the U.S. Navy's Polaris program (coordinating 3,000+ organizations in parallel), PERT models activity uncertainty using three-point estimates (optimistic $o$, most likely $m$, pessimistic $p$) via a **Beta distribution** ($T_e = (o + 4m + p) / 6$), famously cutting total development time by **~20–25%**.

---

### Statistical & Empirical Evidence for AI Parallel Workflows

1. **Human Review Is the New Bottleneck (Faros AI / Bain)**  
   Telemetry from over 10,000 developers across 1,255 teams (Faros AI, cited by Bain) found that while AI increased completed tasks by ~**21%**, larger PRs (+154%) caused **human review time to surge by 91%**. Consistent with **Amdahl's Law**, faster AI generation does not speed up delivery unless human gates are explicitly isolated and parallelized.
2. **Merge-Event Bias in Parallel Tracks (MacCrimmon & Ryavec, 1964, *Operations Research*)**  
   Whenever parallel tracks converge at a merge point (e.g., `A3`), total wait time is governed by the slowest path: by Jensen's inequality, $E[\max(A, B)] \ge \max(E[A], E[B])$. Ignoring parallel merge dependencies causes mean duration estimates to be underestimated by **up to ~30%**. Mapping merge nodes upfront prevents hidden schedule slippage.
3. **Compounding Failure Rates in Unchecked Autonomous Loops (CMU *TheAgentCompany*)**  
   In Carnegie Mellon University's multi-step workplace benchmark, fully autonomous AI agents failed to complete **70–76%** of end-to-end tasks. Probabilistically, even a 90% per-step success rate drops to $0.9^{10} \approx 34.9\%$ across 10 unchecked sequential steps. Inserting **automated verification gates with rework loops** and **explicit human approval gates** is statistically essential to contain error cascades.

---

### What's Inside the `ai-workflow-diagram` Skill

- **4 Task Categories across 3 Swimlanes**
  - 🙋 **Human Decision / Secret Ops (Orange)**: Scope decisions, logins/2FA, API keys, hands-on QA
  - 🛑 **Production Mandatory Approval Gate (Bold Red)**: Live billing switches, production deploys, destructive DB changes, public announcements
  - 🤖 **AI Autonomous Tasks (Blue)**: Parallel coding agents, build integration, staging/prod execution
  - ⚙️ **Automated & Live Verification Gates (Green)**: E2E tests, performance/OGP audits, and explicit red-dashed NG rework loops
- **Hybrid Dual-Track Deliverables (1:1 Matching Node IDs)**
  - **For Humans**: Crisp 2x Retina PNG (and print-ready vector PDF) rendered from zero-dependency HTML/SVG via local Chrome/Edge Headless—zero npm dependencies and zero CJK/font corruption.
  - **For AI Agents & Git**: Concise Mermaid (`.mmd`) source with identical node IDs that can be passed directly into another AI session as an executable runbook.
- **Mandatory Visual Inspection Loop (Step 5)**
  - After rendering, the agent inspects the generated PNG itself to verify zero clipped text, overlapping badges, or tangled arrows before delivering.

---

### What You Can Do & Who It's For

**What you can achieve**
- Design parallel human + multi-agent execution plans in minutes before writing a single line of code
- Lock high-risk actions (live payments, DNS cutover, production deploys) behind visible red approval gates with rollback paths
- Reuse the generated `.mmd` file as a deterministic playbook for downstream AI sessions and Git diff reviews

**Recommended for**
- Builders orchestrating multiple AI agents in parallel
- Teams who want to delegate boldly to AI while keeping tight control over key decisions and production sign-offs
- Engineers and PMs who need both presentation-grade visuals (PNG/PDF) and Git-friendly text workflows (Mermaid)

---

### Installation & Usage

#### 1. Install the Skill

```bash
npx skills add jialanfudao-stack/ai-workflow-diagram-skill
```

Or copy `skills/ai-workflow-diagram/` into your agent's skills directory (e.g., `~/.gemini/config/skills/`, `~/.agents/skills/`, or `.claude/skills/`).

> **Requirements**: Works out of the box on Windows using existing Chrome/Edge + PowerShell (`scripts/render_png.ps1`, zero npm installs). On macOS/Linux, run Chrome/Chromium directly with `--headless=new --force-device-scale-factor=2 --screenshot=...` (or `--print-to-pdf=... --no-pdf-header-footer` for vector PDF).

#### 2. Example Prompt

```text
Use the ai-workflow-diagram skill to create a parallel AI + human workflow diagram for launching a fortune-telling web app.
Include mandatory production approval gates for live Stripe billing cutover and custom domain release.
```

---

## License

[MIT](./LICENSE)
