# What's new?

本文按照 `lua/pithyvim/config/init.lua` 中的 `M.version` 版本节点整理。
同一版本内按功能归类，合并提交和纯同步提交不单独列出。

## 2.0.1

### LaTeX

- TeX extra 按系统选择 PDF 查看器: macOS 使用 Skim, Linux 使用 Zathura 的 `zathura` 后端, 支持正反向同步. 补充 Arch Linux 的 PDF 后端和 `xdotool` 安装说明.

### 缩进

- C/C++ 的 `cindent` 由 Neovim 自带的文件类型缩进脚本启用.

### Markdown

- 修复 Markdown lint 参数, 读取 Neovim 配置目录中的规则文件, 并通过标准输入检查当前缓冲区.
- 同时启用 Markdown 和 LuaSnip extra 时, `tsep` 和 `trow` 分别根据上一行生成单行表格分隔符和空白数据行. 空白行支持按 `<Tab>` 切换单元格.

### 快捷键

- `<leader>gg` 和 `<leader>gG` 默认以 98% 宽、95% 高的浮窗打开 Lazygit.
- Normal 模式 `<leader>ghp` 改为在光标上方打开圆角浮窗预览当前 hunk, 长行可按窗口宽度折行. 原行内预览移到 `<leader>ghP`, 其旧行由 `virt_lines` 绘制, 受 Neovim 限制无法折行.
- 增加 Normal 模式 `<leader>uj`, 清空所有标签页和窗口的 jumplist, 再通过 `:wshada!` 强制重写 ShaDa, 避免合并旧跳转记录, 成功后显示通知.
- 增加 Visual 模式 `<leader>h` 字面文本高亮, 正确读取当前选区, 支持反向, 整行, 块选择及多字节字符, 高亮后返回 Normal 模式.
- 增加 Normal 模式 `<leader>H`, 清除当前窗口的匹配高亮并隐藏搜索高亮, 保留搜索内容. 使用现有 `map` 注册, 开启 Harpoon2 extra 时优先保留其同名快捷键.
- Sidekick extra 默认关闭 Esc 清除编辑建议, 改用 Normal 模式的 `<leader>C` 清除当前建议.

### 主题与文档

- 移除 Everforest 和 TokyoNight 插件声明及主题注册项, 仅保留 Catppuccin. 默认主题仍为 Catppuccin Macchiato.
- 修正帮助文档和 README 的安装说明, 通过 lazy.nvim 导入 PithyVim 插件, 不再将本仓库作为独立 Neovim 配置克隆.
- 帮助文档统一使用英文, 保留命令, 快捷键和 help 标签.

## 1.16.0

### Snacks 图片与公式渲染

- 增加独立的 Snacks 图片和公式开关，分别使用 `<leader>ti` 和 `<leader>tm`。
- 图片与公式默认关闭，并支持通过 `.lazy.lua` 的 `opts.image` 设置默认状态。
- 默认关闭时延迟加载 Snacks 图片模块，直到首次开启图片或公式渲染。
- Insert 模式编辑公式时暂停重复渲染，在离开 Insert 模式后统一刷新。
- 修正公式范围额外包含下一行的问题，避免光标位于公式上一行时错误隐藏公式。
- 保留多行公式源码展开，并关闭与 Snacks 重复的 VimTeX 数学 conceal。

### 配置与启动性能

- `cindent` 从全局开启改为仅在 C/C++ 文件中开启, 其他文件类型不再默认套用 C 缩进规则.
- Catppuccin 统一使用最终 Lazy opts 执行 setup，避免重复配置和编译。
- 缩进改为 `shiftwidth=0`、`softtabstop=-1`，统一继承 `tabstop`。
- EditorConfig 使用 `tab_width`，避免覆盖 `shiftwidth` 和 `softtabstop`。
- EditorConfig 查看快捷键改为 `<leader>cE`，并列出实际参与合并的配置文件。
- 将 LaTeX parser 的 Tree-sitter CLI 版本检查移入核心 Tree-sitter 配置。
- Blink path 补全改为从当前工作目录解析相对路径。
- Jupyter extra 在 `.ipynb` 文件的 `BufReadCmd` 事件加载, 确保首次读取由 `ipynb.nvim` 处理。
- TypeScript 从 `tsgo` 迁移到 `tsc`, 并兼容旧 extra 名称。
- nvim-lint 的 `prepend_args` 现在插入到已有参数之前。
- 无效的默认主题回退到 Catppuccin, 同时移除已废弃的 OneDarkPro 注册项。

### 文档与测试

- 增加 `<leader>/` 的 ripgrep 与 FZF 兼容两阶段搜索说明。
- 扩充 Snacks 渲染、缩进继承、EditorConfig 和启动配置的回归测试。
- 增加 Blink cwd、Jupyter 首次读取、TypeScript 迁移、lint 参数顺序和主题回退的回归覆盖。

## 1.15.0

### 核心配置与兼容性

- 增加 Neovim 0.13 兼容处理和 gopls semantic token 更新。
- 重构 extras 注册系统，改进 TypeScript LSP 和 monorepo root 检测。
- 增加系统剪贴板、保存退出、折叠方式、Zoom/Zen、终端和 LSP 快捷键。
- 增加 `:CamelToSnake`、`:SnakeToCamel`、复制路径和 EditorConfig 查看命令/快捷键。
- 默认关闭自动格式化和诊断，调整换行、缩进、fold marker、diff 和 undo 配置。

### UI、主题与 Picker

- Catppuccin 成为默认主题，支持 OneDarkPro、TokyoNight 和 Everforest 注册表。
- 增加 Catppuccin `WinSeparator` 高亮、WhichKey 图标、Neovide 字体和缩放配置。
- Bufferline 按目录和文件排序，文件优先于目录。
- Snacks、Telescope、FzfLua 和 Neo-tree 增加 cwd/root、诊断、隐藏文件、布局和快捷键定制。
- 增加 mini.align、align.nvim、ANSI renderer、Tmux 导航和 UndoTree。
- Snacks Scroll 默认关闭，需要时用 `<leader>uS` 开启。

### Completion、AI 与语言支持

- Blink、nvim-cmp 和 LuaSnip 统一补全快捷键，并支持 PithyVim 自定义 snippet 目录。
- 修复函数补全行尾括号越界和已有括号重复插入问题。
- Copilot 增加敏感文件黑名单，并改为合并 Blink provider 配置。
- Copilot 达到 completions limit 时自动禁用 Sidekick NES，并只提示一次。
- 增加 Jupyter Notebook（`ipynb`）支持，接入 Tree-sitter、LSP、Markdown 和图片渲染。
- Markdown 使用 Snacks 渲染图片和 LaTeX 数学公式，支持多行公式源码展开。
- 仅在 Tree-sitter CLI >= 0.26.1 时安装 LaTeX parser，规避旧 ABI 和 GLIBC 错误。
- TeX extra 检测 `latexmk`，使用 VimTeX/Skim，并定制 conceal、补全和 quickfix。
- Python extra 在系统存在 `python` 或 `python3` 时自动推荐。

### Tree-sitter 与测试

- 直接从 runtimepath 检测 Tree-sitter parser，避免重复安装提示。
- 合并并发 Tree-sitter CLI 安装回调，避免 Mason “Package is already installing”错误。
- 增加 Makefile、离线 mini.test 测试入口、功能契约测试和回归测试。
- 测试覆盖达到 442 cases，包含补全、parser、Markdown、Tree-sitter CLI 和 Jupyter 条件。

## 1.14.0

版本提交：2026-03-07，`6bc2a27`。

- 更新插件配置、LSP 命令和版本管理。
- 增加系统剪贴板、折叠方式切换和新的终端 focus 行为。
- 重构 extras 默认项注册和 TypeScript 支持。
- 调整文本自动换行、`formatoptions` 和 `textwidth`。
- 增加 Snacks picker 隐藏文件、布局、git status/diff 自定义按键。
- 切换 OneDarkPro 官方主题仓库，完善 VimTeX conceal、补全和反向搜索配置。
- 增加 Neovide 配置和 mini.align 插件。

## 1.10.0

版本提交：2025-10-21，`a60a09e`。

- 增加 Snacks.nvim 集成、AI 插件、Blink 补全和 Tmux pane 导航。
- 增加 Tree-sitter 健康检查、错误处理、折叠配置和缩进范围显示。
- 增加 Copilot 条件检查、LuaSnip 自定义片段和 mini.surround 配置。
- 重构 LSP 配置、LSP 调用层次导航和格式化器设置。
- 增加 Makefile、测试脚本、markdownlint 配置和 gitmerge 工作流。
- 更新 Neovim 最低版本要求至 0.11.2。
- 增加 ANSI renderer、系统剪贴板和 LSP 重启快捷键。

## 1.9.0

版本提交：2025-10-20，`e13a9c6`。

- 优化多个插件配置和 AI/LSP 集成。
- 增强代码补全和语言支持的条件检测。
- 开始将个人插件配置迁移到 PithyVim extras 结构。
