# Claude Code 驅動 Antigravity CLI（agy）橋接

[English](README.md) · [简体中文](README.zh-CN.md)

> 文中 **CC** = Claude Code，**agy** = Antigravity CLI。

從 Claude Code 驅動 Google 的 Antigravity CLI（`agy`）：用你既有的 Gemini 訂閱做搜尋與輔助、與 Claude 共用一份 system prompt，必要時再墊一段研究方法前綴拉高 headless 回答品質。

這個 CLI 版取代已封存的 [claude-code-antigravity-ide-bridge](https://github.com/yyu0310/claude-code-antigravity-ide-bridge)，也是 CC harness bridge 系列（Grok、Codex、Antigravity）的第三張。

## 為什麼值得用

Claude Code 仍是日常主力；`agy` 走互補車道。

### 1. 搜尋能扛過反爬

Claude 的 `web_search` / `web_fetch` 遇到一點反爬機制，常常整片爬不到。透過 `agy` 的 Gemini Pro 往往還能看到那些來源。兩邊一起跑、對照結果：Claude 空白時，Gemini 可能仍有可用素材。這種雙軌對照就是日常最大的附加價值。

### 2. 把已有的 Gemini 額度用起來

很多人還掛著 2025 年 Gemini 學生優惠的一年期，或其他 Google 訂閱裡的 Pro / Flash 額度。主力改用 Claude 之後，這些額度常在空轉。`agy -p` 讓你在終端機裡用一次性查詢與輔助，把訂閱花掉。

舊的 Gemini CLI 已於 2026-06-18 停用；現在要用訂閱額度，走 Antigravity CLI（`agy`）。

### 3. Claude 旁邊的第二意見

Google 已在 2026-11-02 把 Claude 與 GPT-OSS 從 `agy` 移除，現在只剩 Gemini。這仍然能當第二意見：平行草稿、對照 Claude 的答案，或想多跑一輪又不想跟主力 CC session 搶同一套節奏時。目前的模型清單見[模型](#模型)。

### 4. 研究方法前綴，讓 headless 回答更硬

裸跑 `agy -p`（或 `grok -p` / `claude -p`）容易來源含糊、事實與意見混在一起。[`research-prefix.md`](research-prefix.md) 是一段與模型無關的短前綴，要求多角度搜尋、具名加日期的來源、結論先行。`scripts/ccagy.sh` 會幫你墊上。

## 安裝

```bash
# macOS（Homebrew）
brew install --cask antigravity-cli

# macOS / Linux（官方腳本）
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

跑一次 `agy`，選「Login with Google」，用持有 Gemini 訂閱的帳號登入。不要設定 `GEMINI_API_KEY`：一旦有這個變數，CLI 會改走 API 計費，而不是你的訂閱額度。

## 快速開始

```bash
# 研究前綴 + 乾淨 cwd（建議）
scripts/ccagy.sh "台北市好吃的炸雞店"
scripts/ccagy.sh "你的問題" "<agy models 列出的顯示名稱>"

# 直接 one-shot
agy -p "你的問題" --model "<agy models 列出的顯示名稱>"

# 用寫死的假清單檢查挑模型邏輯（不會呼叫 agy）
scripts/ccagy.sh --selftest
```

`ccagy.sh` 會墊上研究前綴，並從暫存目錄執行，避免專案的 `AGENTS.md` / 規則污染純研究查詢。不帶模型參數時，它會讀 `agy models`，先挑 Pro 家族，再挑最新版本，再挑 High 檔位。只要是 `Gemini <版本> <家族名> (<檔位>)` 這種格式都算，所以改名或冒出新家族名都不會壞。只有清單裡完全沒有 Gemini 模型時，它才會以「no Gemini model found」結束（exit 1）。

實測效果（同一個 Gemini 3.1 Pro、同一題）：沒有前綴時是平鋪列點、來源含糊、沒有日期；加了前綴後是結論先行、具名來源加日期、查證事實與主觀分開，還會說明用了哪幾個搜尋角度。

## 共享 system prompt

`agy` 會讀工作目錄的 `AGENTS.md`。把它 symlink 到你既有的 `CLAUDE.md`，兩邊就讀同一份：

```bash
ln -s CLAUDE.md AGENTS.md
```

## 模型

`--model` 的值是 `agy models` 列出的逐字顯示名稱。清單常常變動，請以 `agy models` 為準，不要照抄表格。2026-12 的實測只列出 Gemini 4 Hydrogen（High、XHigh、Medium、Low），名稱裡沒有 Pro 也沒有 Flash。`ccagy.sh` 每次執行都會讀 `agy models` 自動挑，Google 改名或下架模型時不用改任何東西；只有想指定某個模型時才需要帶模型名稱。

Google 已在 2026-11-02 把 Claude 與 GPT-OSS 從 `agy` 移除。

看得到哪些模型取決於你的 Google 方案。Gemini 4 Hydrogen 所有方案都有，也是 Free、Google AI Plus 與試用帳號的預設模型；付費的 Google AI Pro 與 Ultra 會多出其他模型。這份清單 Google 也會改，以官方 [models 頁](https://antigravity.google/docs/models) 為準。`agy` 對某個模型回 `unavailable` 是方案限制，不是 wrapper 壞掉。

## 範圍說明

這是刻意做薄的橋。截至 2026-07，`agy` 沒有原生 memory API，也沒有可用的 hook schema，所以不會有 Grok 橋那套 memory 同步或 hook adapter。軟性規則寫在 `AGENTS.md`；`~/.gemini/antigravity-cli/brain/` 下是單次對話狀態，不是共享知識庫。

如果你要完整的 Claude 工作環境，用 Claude Code。如果你要更穩的搜尋、把 Gemini 訂閱用起來、以及一條輕量的第二模型路，這個 repo 就是做這些事。

## 檔案

- `research-prefix.md`：研究方法 prompt 前綴（英文）
- `scripts/ccagy.sh`：前綴加 `agy -p`、從乾淨 cwd 跑，附挑模型邏輯的 `--selftest`
- `README.md`（EN，預設）／`README.zh-TW.md`／`README.zh-CN.md`
- `AGENTS.md`：共享 system prompt；`CLAUDE.md` 是指向它的 symlink
