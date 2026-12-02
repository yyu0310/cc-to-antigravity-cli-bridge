# Claude Code 驱动 Antigravity CLI（agy）桥接

[繁體中文](README.zh-TW.md) · [English](README.md)

> 文中 **CC** = Claude Code，**agy** = Antigravity CLI。

从 Claude Code 驱动 Google 的 Antigravity CLI（`agy`）：用你已有的 Gemini 订阅做搜索与辅助、与 Claude 共用一份 system prompt，需要时再垫一段研究方法前缀拉高 headless 回答质量。

这个 CLI 版取代已归档的 [claude-code-antigravity-ide-bridge](https://github.com/yyu0310/claude-code-antigravity-ide-bridge)，也是 CC harness bridge 系列（Grok、Codex、Antigravity）的第三张。

## 为什么值得用

Claude Code 仍是日常主力；`agy` 走互补车道。

### 1. 搜索更能扛反爬

Claude 的 `web_search` / `web_fetch` 碰到一点反爬机制，经常整片爬不到。通过 `agy` 的 Gemini Pro 往往还能看到那些来源。两边一起跑、对照结果：Claude 空白时，Gemini 可能仍有可用素材。这种双轨对照就是日常最大的附加价值。

### 2. 把已有的 Gemini 额度用起来

很多人还挂着 2025 年 Gemini 学生优惠的一年期，或其他 Google 订阅里的 Pro / Flash 额度。主力改用 Claude 之后，这些额度常在空转。`agy -p` 让你在终端里用一次性查询与辅助，把订阅花掉。

旧的 Gemini CLI 已于 2026-06-18 停用；现在要用订阅额度，走 Antigravity CLI（`agy`）。

### 3. Claude 旁边的第二意见

Google 已在 2026-11-02 把 Claude 与 GPT-OSS 从 `agy` 移除，现在只剩 Gemini。这仍然能当第二意见：平行草稿、对照 Claude 的答案，或想多跑一轮又不想跟主力 CC session 抢同一套节奏时。当前的模型清单见[模型](#模型)。

### 4. 研究方法前缀，让 headless 回答更硬

裸跑 `agy -p`（或 `grok -p` / `claude -p`）容易来源含糊、事实与意见混在一起。[`research-prefix.md`](research-prefix.md) 是一段与模型无关的短前缀，要求多角度搜索、具名加日期的来源、结论先行。`scripts/ccagy.sh` 会帮你垫上。

## 安装

```bash
# macOS（Homebrew）
brew install --cask antigravity-cli

# macOS / Linux（官方脚本）
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

跑一次 `agy`，选「Login with Google」，用持有 Gemini 订阅的账号登录。不要设置 `GEMINI_API_KEY`：一旦有这个变量，CLI 会改走 API 计费，而不是你的订阅额度。

## 快速开始

```bash
# 研究前缀 + 干净 cwd（建议）
scripts/ccagy.sh "台北市好吃的炸鸡店"
scripts/ccagy.sh "你的问题" "<agy models 列出的显示名称>"

# 直接 one-shot
agy -p "你的问题" --model "<agy models 列出的显示名称>"

# 用写死的假清单检查挑模型逻辑（不会调用 agy）
scripts/ccagy.sh --selftest
```

`ccagy.sh` 会垫上研究前缀，并从临时目录执行，避免项目的 `AGENTS.md` / 规则污染纯研究查询。不带模型参数时，它会读 `agy models`，先挑 Pro 家族，再挑最新版本，再挑 High 档位。只要是 `Gemini <版本> <家族名> (<档位>)` 这种格式都算，所以改名或冒出新家族名都不会坏。只有清单里完全没有 Gemini 模型时，它才会以「no Gemini model found」结束（exit 1）。

实测效果（同一个 Gemini 3.1 Pro、同一题）：没有前缀时是平铺列点、来源含糊、没有日期；加了前缀后是结论先行、具名来源加日期、查证事实与主观分开，还会说明用了哪几个搜索角度。

## 共享 system prompt

`agy` 会读工作目录的 `AGENTS.md`。把它 symlink 到你既有的 `CLAUDE.md`，两边就读同一份：

```bash
ln -s CLAUDE.md AGENTS.md
```

## 模型

`--model` 的值是 `agy models` 列出的逐字显示名称。清单经常变动，请以 `agy models` 为准，不要照抄表格。2026-12 的实测只列出 Gemini 4 Hydrogen（High、XHigh、Medium、Low），名称里没有 Pro 也没有 Flash。`ccagy.sh` 每次执行都会读 `agy models` 自动挑，Google 改名或下架模型时不用改任何东西；只有想指定某个模型时才需要带模型名称。

Google 已在 2026-11-02 把 Claude 与 GPT-OSS 从 `agy` 移除。

看得到哪些模型取决于你的 Google 方案。Gemini 4 Hydrogen 所有方案都有，也是 Free、Google AI Plus 与试用账号的默认模型；付费的 Google AI Pro 与 Ultra 会多出其他模型。这份清单 Google 也会改，以官方 [models 页](https://antigravity.google/docs/models) 为准。`agy` 对某个模型回 `unavailable` 是方案限制，不是 wrapper 坏掉。

## 范围说明

这是刻意做薄的桥。截至 2026-07，`agy` 没有原生 memory API，也没有可用的 hook schema，所以不会有 Grok 桥那套 memory 同步或 hook adapter。软性规则写在 `AGENTS.md`；`~/.gemini/antigravity-cli/brain/` 下是单次对话状态，不是共享知识库。

如果你要完整的 Claude 工作环境，用 Claude Code。如果你要更稳的搜索、把 Gemini 订阅用起来、以及一条轻量的第二模型路，这个 repo 就是做这些事。

## 文件

- `research-prefix.md`：研究方法 prompt 前缀（英文）
- `scripts/ccagy.sh`：前缀加 `agy -p`、从干净 cwd 跑，附挑模型逻辑的 `--selftest`
- `README.md`（EN，默认）／`README.zh-TW.md`／`README.zh-CN.md`
- `AGENTS.md`：共享 system prompt；`CLAUDE.md` 是指向它的 symlink
