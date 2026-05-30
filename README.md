# codex-obsidian

Codex + Obsidian 的本地优先知识库工具包。它把 Obsidian vault 当作一个长期维护的 wiki：原始资料放在 `.raw/`，Codex 负责提炼、建页、互链、回答问题、做健康检查，并把重要对话保存回 wiki。

这个项目迁移自 [`AgriciDaniel/claude-obsidian`](https://github.com/AgriciDaniel/claude-obsidian)，核心机制保留，默认运行身份改为 Codex，默认产出语言改为简体中文。

## 快速开始

```bash
git clone <your-repo-url> codex-obsidian
cd codex-obsidian
bash bin/setup-multi-agent.sh
bash bin/setup-vault.sh
```

然后在 Obsidian 中打开这个目录作为 vault，在 Codex 中输入 `/wiki` 或直接说“设置这个 wiki”。

如果你想把 vault 生成到另一个目录：

```bash
bash bin/setup-vault.sh ~/Documents/CodexVault
```

## 项目边界

根目录的 `wiki/`、`.raw/`、`.obsidian/` 都是运行态内容，由 `bin/setup-vault.sh` 创建。这个仓库本身只维护工具、模板和说明，不直接携带演示 wiki 历史。

核心目录：

- `skills/`：Codex 可发现的 Agent Skills。
- `scripts/`：检索、锁、路由、lint、地址分配等工具脚本。
- `bin/`：安装和初始化脚本。
- `_templates/`：Obsidian 笔记模板。
- `tests/`：迁移后的回归测试。
- `AGENTS.md`：Codex 维护本项目和生成 vault 时的入口说明。
- `WIKI.md`：生成后 vault 的简明 schema 参考。

## 架构

`codex-obsidian` 的核心不是一个聊天界面，而是一套围绕 Obsidian vault 运转的知识库流水线。原始资料、wiki 页面、索引、热缓存、检索索引和写入锁各自分层，Codex 通过 skills 调用这些层。

### Vault flow

资料先进入 `.raw/`。`wiki-ingest` 读取原始资料，抽取实体、概念和 source 摘要，并按当前 methodology mode 写入 `wiki/` 下的对应目录。每次写入后都会更新 `wiki/index.md`、`wiki/log.md` 和 `wiki/hot.md`。

查询时，`wiki-query` 按 `hot.md -> index.md -> 相关页面` 的顺序读取，先用低成本上下文缩小范围，再综合回答并引用具体 wiki 页面。

<p align="center">
  <img src="assets/diagrams/vault-flow.svg" alt="codex-obsidian 架构图：资料从 .raw 进入 wiki-ingest，生成实体、概念和 source 页面，并更新 index、hot cache 和 log；wiki-query 读取这些页面后生成带引用的回答。" width="100%" />
</p>

### 多写者安全

批量 ingest 时，多个 agent 可能同时想更新同一个 wiki 页面。`scripts/wiki-lock.sh` 提供单文件 advisory lock：一个 writer 拿到锁并写入，其他 writer 等待或跳过到下一轮。PostToolUse 自动提交 hook 也会先检查锁列表，有活动锁时推迟提交，避免提交半写状态。

<p align="center">
  <img src="assets/diagrams/multi-writer-locking.svg" alt="多写者锁架构图：两个并行 writer 同时请求同一 wiki 页面锁，wiki-lock.sh 只授予其中一个，另一个等待并在下一轮重试。" width="100%" />
</p>

### 混合检索

`wiki-retrieve` 是可选增强。基础路径始终可用；启用后会把页面切成 chunks，建立 BM25 稀疏索引，并可用本地 ollama embedding 做 cosine rerank。contextual prefix 的远端 LLM 路径默认需要显式 consent；不同 tier 不可用时会自动降级。

```bash
bash bin/setup-retrieve.sh          # 正常 provision
bash bin/setup-retrieve.sh --no-llm # 只使用本地 synthetic prefix
bash bin/setup-retrieve.sh --check  # 只做诊断
```

<p align="center">
  <img src="assets/diagrams/hybrid-retrieval.svg" alt="混合检索架构图：用户 query 进入 BM25 sparse search 和可选 contextual prefix，随后通过本地 ollama embedding 做 cosine rerank，输出 top-k 候选页面和 explain trace。" width="100%" />
</p>

更完整的架构说明见 [docs/compound-vault-guide.md](docs/compound-vault-guide.md)。

## 默认语言策略

除非用户明确要求其他语言，所有由 Codex 新建或更新的 wiki 内容都使用简体中文：

- 英文资料：中文总结，保留必要英文术语和专有名词。
- 中文资料：中文总结。
- 中英混合资料：中文总结。
- 其他语言资料：翻译并总结为中文。

新页面 frontmatter 使用 `language: zh`。引用、文件名、实体名可以保留通用英文名称。

## 常用工作流

- `ingest <文件或 URL>`：把资料摄取进 wiki。
- `what do you know about X` / `query: X`：从 wiki 中检索并回答。
- `lint the wiki`：检查孤儿页、死链、陈旧声明和缺口。
- `/save`：把当前对话或结论保存成 wiki 页面。
- `/autoresearch <主题>`：执行多轮资料搜索、综合和归档。
- `/canvas`：创建或维护 Obsidian Canvas。

## 测试

```bash
make test
```

当前测试覆盖地址分配、语义切分、边界评分、BM25、检索、文件锁、并发写入、mode 路由和 contextual-prefix 的本地 fallback。

## 来源和许可

本项目基于 MIT 许可迁移和改造。原始项目、第三方 CSS 片段和相关灵感见 `ATTRIBUTION.md`。
