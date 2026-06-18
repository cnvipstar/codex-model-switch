# codex-model-switch

> 一条命令,在 **OpenAI Codex** CLI/App 的「**本地模型**(Ollama / 任意 OpenAI 兼容服务)」与「**原生云端模型**」之间切换 —— 带交互菜单、精准改配置、自动备份。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Shell](https://img.shields.io/badge/shell-bash-1f425f.svg)

**[English README →](README.md)**

<p align="center">
  <img src="assets/menu.png" alt="codex-model 交互菜单" width="640">
</p>

---

## 为什么需要它

Codex 桌面 App 的模型下拉框**只列出你云端账号的模型**,本地 Ollama 模型永远不会出现在里面。而 Codex 实际用哪个模型,是由 `~/.codex/config.toml` 的 `model` + `model_provider` 决定的。

手动改这个文件很容易出错。最典型的翻车:把 `model_provider` 指向了 Ollama,却忘了把 `model` 从 `gpt-5.5` 改掉,于是:

```
unexpected status 404 Not Found: model 'gpt-5.5' not found, url: http://localhost:11434/v1/responses
```

`codex-model-switch` 替你只改该改的那几个键,别的一律不碰。

## 特性

- 🧭 **交互菜单** —— 同时列出你已安装的本地模型 *和* 云端模型,输入数字即可选择。
- ⚡ **可脚本化** —— 提供 `local` / `native` / `status` 子命令,方便一行命令调用与自动化。
- 🔒 **精准改写** —— 只重写顶层的 `model` / `model_provider` / `oss_provider` 三个键;你的项目、MCP 服务、插件、桌面设置全部保持原样。
- 💾 **安全** —— 每次切换都是原子写入,并留一份带时间戳的备份。
- ✅ **预检** —— 本地服务没开、或选的模型没装时会给出警告。

## 背景:Codex OSS 模式与本地 provider

依据官方文档:**[Codex → Advanced configuration → OSS mode & local providers](https://developers.openai.com/codex/config-advanced#oss-mode-local-providers)**。

Codex 可以接本地的 OpenAI 兼容服务(Ollama、LM Studio)。用内置 ollama provider 的最小 `config.toml`:

```toml
model = "gpt-oss:20b"
model_provider = "ollama"   # 内置 provider → http://localhost:11434/v1
oss_provider   = "ollama"   # 供 `--oss` 标志使用
```

如果要接自定义端点,按文档定义一个 provider 表:

```toml
[model_providers.local_ollama]
name     = "Ollama"
base_url = "http://localhost:11434/v1"
wire_api = "chat"   # "chat" = Chat Completions(兼容性最好);"responses" = Responses API
```

**实战踩坑总结:**
- 那个 `404 ... not found` 几乎都是**模型名对不上**(你 `model` 写的名字本地没装),**不是端点坏了**。
- 较新的 Ollama 同时支持 `/v1/chat/completions` 和 `/v1/responses`;`gpt-oss` 系列配合 `model_reasoning_effort = "high"` 效果好。
- Codex 的**每个对话各自记录自己的** `model` + `model_provider`,所以你改了全局默认后,旧的云端对话照常工作 —— 只有*新建*对话才跟随默认值。

## 环境要求

- macOS 或 Linux,需要 `bash`、`python3`、`curl`
- [OpenAI Codex](https://developers.openai.com/codex) CLI 或桌面 App(即存在 `~/.codex/config.toml`)
- 本地模式需要一个本地 provider —— 例如 [Ollama](https://ollama.com),并已拉取至少一个模型(`ollama pull gpt-oss:20b`)

## 安装

```bash
git clone https://github.com/cnvipstar/codex-model-switch.git
cd codex-model-switch
chmod +x codex-model.sh

# 方式 A —— 加个别名(zsh)
echo "alias codex-model=\"$PWD/codex-model.sh\"" >> ~/.zshrc && source ~/.zshrc

# 方式 B —— 用安装脚本(软链到 ~/.local/bin)
./install.sh
```

## 用法

```bash
codex-model                  # 交互菜单
codex-model local            # 本地默认 (gpt-oss:20b)
codex-model local gpt-oss:120b
codex-model native           # 云端默认 (gpt-5.5)
codex-model native gpt-5.4
codex-model status           # 查看当前模式
```

交互菜单长这样:

```
════════════ Codex model switch ════════════
current: ☁️  NATIVE  (cloud, model=gpt-5.5)

── 🖥  Local (http://localhost:11434/v1) ──
   1) gpt-oss:120b
   2) gpt-oss:20b
   3) qwen3-coder:30b
── ☁️  Codex native (cloud) ──
   4) gpt-5.4
   5) gpt-5.5
  ───────────────
   m) ✍️  enter a model name manually
   q) cancel

Select a number:
```

> ⚠️ **Codex 在启动时读取 `config.toml`。** 切换后请**重启 Codex App(或新开一个对话)**才会生效。

## 配置(环境变量)

| 变量 | 默认值 | 含义 |
|---|---|---|
| `CODEX_HOME` | `~/.codex` | Codex 主目录(`config.toml` 所在处) |
| `CODEX_MODEL_DEFAULT_LOCAL` | `gpt-oss:20b` | `local` 的默认模型 |
| `CODEX_MODEL_DEFAULT_NATIVE` | `gpt-5.5` | `native` 的默认模型 |
| `CODEX_MODEL_PROVIDER_ID` | `ollama` | 写入 `model_provider` 的值(可设为你的 `[model_providers.<id>]`) |
| `CODEX_MODEL_OSS_PROVIDER` | `ollama` | 写入 `oss_provider` 的值 |
| `CODEX_MODEL_LOCAL_API` | `http://localhost:11434/v1` | 用来列出/校验本地模型的 OpenAI 兼容端点 |

LM Studio 示例:

```bash
export CODEX_MODEL_LOCAL_API="http://localhost:1234/v1"
export CODEX_MODEL_PROVIDER_ID="lmstudio"
export CODEX_MODEL_OSS_PROVIDER="lmstudio"
```

## 工作原理

1. 读取 `config.toml`,切出**前导区**(第一个 `[表头]` 之前的所有内容)。
2. 删掉前导区里已有的 `model` / `model_provider` / `oss_provider` 行。
3. 把新键插到最前面 —— `local` 模式写三行;`native` 模式只写 `model`(让 Codex 回退到内置云端 provider)。
4. 先备份成 `.bak-codex-model-<时间戳>`,再写入临时文件并 `os.replace()` 原子替换。

## 常见问题(FAQ)

### 支持 Responses API(`wire_api`)吗?

支持 —— 而且这是在 **provider 层**决定的,跟本工具无关。`wire_api = "responses"` 走 `/v1/responses`;`wire_api = "chat"` 走 `/v1/chat/completions`。

**较新的 Ollama 已支持 Responses API**,Codex 内置的 `ollama` provider 走的就是它 —— `gpt-oss` 系列在 `/v1/responses` 上实测正常,无需额外配置。

如果你的本地服务没实现 `/v1/responses`(老版 Ollama、LM Studio、llama.cpp 等),自定义一个 `wire_api = "chat"` 的 provider:

```toml
[model_providers.local]
name     = "Local"
base_url = "http://localhost:11434/v1"
wire_api = "chat"
```

然后让工具指向它:`export CODEX_MODEL_PROVIDER_ID=local`。

`codex-model-switch` 只重写 `model` / `model_provider` / `oss_provider`;`wire_api` 在 provider 块里设一次即可,两种协议都支持。

## 注意事项

- Codex **App 下拉框不会显示本地模型** —— 这是显示层问题;`config.toml` 才是真正生效的来源。
- 切换后**必须重启**。
- 如果 provider 还停在本地时,你又从 App 下拉框选了*云端*模型,可能再次遇到那个 `404`,重新点一下该模型即可。

## 许可证

[MIT](LICENSE) © 2026 laosun ([@cnvipstar](https://github.com/cnvipstar))
