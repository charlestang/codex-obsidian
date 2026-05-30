# codex-obsidian：详细快速开始

这份文档把首次使用分成两种情况：

- 从零开始创建一个新的 vault；
- 已经有一个 Obsidian vault，只想把 `codex-obsidian` 接进去。

README 只保留最短路径；这里记录完整步骤、mode 选择和常见判断。

---

## 场景一：从零开始创建 vault

这是最简单的路径，也就是把 release 解压后的 `codex-obsidian` 目录作为 Obsidian vault 使用。推荐从 release zip/tarball 开始，而不是直接把开发 clone 当作长期 vault。

### 1. 获取 release 并初始化 Git

```bash
# 下载并解压 release 后进入目录
cd codex-obsidian
git init
```

后续命令都在这个 `codex-obsidian` 目录里执行。

个人 vault 的 Git 历史应该跟踪 `wiki/`、`.raw/` 和 `.vault-meta/`。如果你是用源码 clone 代替 release，先检查根目录 `.gitignore`，不要保留这些整体忽略规则：

```text
/wiki/
/.raw/
/.vault-meta/
```

源码开发仓库忽略这些目录是为了避免提交演示运行态；个人 vault 不应该忽略它们。

### 2. 安装 skills

```bash
bash bin/setup-multi-agent.sh
```

这个脚本会把当前仓库的 `skills/` 链接到：

```text
~/.codex/skills/codex-obsidian
```

它也会写入 Codex 项目 hooks：

```text
.codex/hooks.json
```

这些 hooks 会在新会话开始时读取 `wiki/hot.md`，并在 `save`、`ingest` 等写入结束后自动提交 `wiki/`、`.raw/`、`.vault-meta/` 的变化。Codex 下次进入这个 vault 时可能会要求你信任项目 hooks。

如果当前 Codex 会话没有立刻看到新 skills，开一个新会话最稳。

### 3. 初始化 vault 运行态目录

```bash
bash bin/setup-vault.sh
```

它会创建：

- `.raw/`：原始资料区；
- `wiki/`：Codex 生成和维护的知识库；
- `.vault-meta/`：运行状态、锁、mode、检索缓存；
- `.obsidian/`：Obsidian 配置和 CSS snippet；
- `_templates/`：wiki 页面模板。

脚本是幂等的：已有文件不会被覆盖。

如果当前目录还没有 `.gitignore`，脚本会写入 `templates/vault.gitignore` 的 vault 版本：它不会整体忽略 `wiki/`、`.raw/` 或 `.vault-meta/`，只忽略锁文件、缓存、Obsidian UI 状态、密钥和大媒体文件。

初始化后建议立刻提交一次：

```bash
git add -A
git commit -m "Initial codex-obsidian vault"
```

### 4. 在 Obsidian 中打开 vault

打开 Obsidian：

```text
Manage Vaults -> Open folder as vault -> 选择 codex-obsidian/
```

### 5. 在这个目录启动 Codex

关键点是：Codex 的工作目录也要是这个 vault 目录。

如果使用 Codex CLI：

```bash
cd /path/to/codex-obsidian
codex
```

如果使用 Codex Desktop，在应用里打开 `codex-obsidian` 这个文件夹作为 workspace。

### 6. 执行 `/wiki`

在 Codex 中输入：

```text
/wiki
```

或：

```text
设置这个 wiki
```

`/wiki` 会做语义初始化：确认用途、创建或更新索引页、初始化 `hot.md`，并把后续任务路由给 `wiki-ingest`、`wiki-query`、`wiki-lint` 等 skills。

---

## 场景二：已有一个 Obsidian vault

这种情况下，`codex-obsidian` 仓库只作为工具包；你的实际 vault 在另一个目录。

### 1. 在工具仓库安装 skills

```bash
cd /path/to/codex-obsidian
bash bin/setup-multi-agent.sh /path/to/ExistingVault
```

这一步只需要做一次。传入 vault 路径时，脚本会把 hooks 写到 `/path/to/ExistingVault/.codex/hooks.json`，这样你在已有 vault 里启动 Codex 时也能自动读取 hot cache、自动提交 wiki 运行态变化。

### 2. 对已有 vault 执行 setup

```bash
cd /path/to/codex-obsidian
bash bin/setup-vault.sh /path/to/ExistingVault
```

这个脚本只会补齐缺失的运行态文件，不会覆盖已有同名文件。尽管如此，如果这个 vault 已经有重要内容，建议先做一次 Git commit 或备份。

已有 vault 也应确保 `.gitignore` 没有整体忽略 `wiki/`、`.raw/`、`.vault-meta/`。这些目录是 codex-obsidian 的知识库历史，应该由 Git 跟踪。

### 3. 在已有 vault 目录启动 Codex

```bash
cd /path/to/ExistingVault
codex
```

或在 Codex Desktop 中打开 `/path/to/ExistingVault` 作为 workspace。

然后运行：

```text
/wiki
```

已有笔记不会被自动迁移。你可以把希望作为资料来源的文件放入 `.raw/`，再逐个执行：

```text
ingest .raw/articles/example.md
```

---

## 怎么选择 Vault 用例模式？

Vault 用例模式描述的是 **这个 vault 用来做什么**。它不是 `wiki-mode`。

| 模式 | 何时选择 |
|---|---|
| **A: Website / Sitemap** | 你主要分析网站结构、SEO、页面内容和关键词。 |
| **B: GitHub / Repository** | 你主要维护一个代码库或技术架构 wiki。 |
| **C: Business / Project** | 你主要追踪项目、交付物、会议、竞品和业务决策。 |
| **D: Personal / Second Brain** | 你主要管理个人目标、学习、关系、日常反思和长期资源。 |
| **E: Research** | 你主要摄取论文、长文、概念、资料和开放问题。 |
| **F: Book / Course** | 你主要围绕一本书、一门课或一个课程体系做伴读笔记。 |

可以组合多个模式，没有硬性的 2 个上限。比如：

- `C + D + E`：项目/业务 + 个人第二大脑 + 研究资料库；
- `B + E`：代码库架构 + 技术研究；
- `C + E`：业务情报 + 行业研究；
- `D + F`：个人学习 + 课程/书籍伴读。

实践建议：

- 先选 1 个主模式；
- 再加确实需要长期维护的辅助模式；
- 如果超过 3 个，先确认这些目录是否真的会被使用；
- 如果两个模式都提供同名目录，比如 `decisions/`，保留一个共享目录即可。

当 `/wiki` 问“这个 vault 是做什么的？”时，可以直接回答：

```text
这是一个 C + D + E 的 vault：用于管理项目和业务决策、个人第二大脑，以及 LLM/知识管理相关研究资料。
```

---

## 怎么选择 wiki-mode？

`wiki-mode` 描述的是 **新页面怎么归档**，由 `bin/setup-mode.sh` 写入 `.vault-meta/mode.json`。

```bash
bash bin/setup-mode.sh
```

四种模式：

- **Generic**：默认模式，使用 `wiki/sources/`、`wiki/entities/`、`wiki/concepts/`、`wiki/sessions/`；
- **LYT**：MOC + atomic notes；
- **PARA**：Projects / Areas / Resources / Archives；
- **Zettelkasten**：扁平时间戳 ID 原子笔记。

第一次使用建议先保持 **Generic**。等你确定自己真的要按 PARA、LYT 或 Zettelkasten 组织新页面，再切换也不迟。切换只影响之后生成的页面，不会自动迁移旧文件。

---

## 第一次摄取资料

把资料放入 `.raw/` 的合适子目录：

```text
.raw/articles/
.raw/transcripts/
.raw/images/
.raw/data/
```

然后在 Codex 中执行：

```text
ingest .raw/articles/example.md
```

摄取后，Codex 会更新：

- `wiki/sources/`
- `wiki/entities/`
- `wiki/concepts/`
- `wiki/index.md`
- `wiki/log.md`
- `wiki/hot.md`
- `.raw/.manifest.json`

---

## 常见问题

### 为什么推荐 release 而不是 clone？

源码 clone 面向开发 `codex-obsidian` 本身，通常会忽略运行态目录，避免把演示 wiki 提交进工具仓库。个人 vault 面向长期使用，`wiki/`、`.raw/` 和 `.vault-meta/` 应进入 Git；因此更推荐用 release 包创建新目录后重新 `git init`。

### hooks 会自动提交哪些内容？

Codex 的 `PostToolUse` hook 只提交 `wiki/`、`.raw/`、`.vault-meta/` 三类运行态路径，并且会先检查 `wiki-lock.sh` 是否还有活动锁。有锁时跳过，避免提交半写状态。创建 `.vault-meta/auto-commit.disabled` 可以关闭自动提交。

### 为什么运行了 setup 但 `/wiki` 没触发？

当前 Codex 会话可能是在 skills 安装前启动的。新开一个 Codex 会话，或重新打开 workspace。

### `setup-vault.sh` 会覆盖我的已有笔记吗？

不会覆盖已有同名文件。它通过 `write_if_missing` 创建缺失文件；已存在的文件会跳过。

### 用例模式最多只能选两个吗？

不是。没有硬性上限。两个只是文档里的常见组合例子。实际建议是选 1 个主模式，加 1-2 个辅助模式，保持目录可维护。

### 已有 vault 里的旧笔记会自动进入 wiki 吗？

不会。你需要指定哪些内容要作为资料摄取，或者把来源文件放入 `.raw/` 后执行 `ingest`。
