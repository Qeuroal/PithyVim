# Changelog

本文按照 `lua/pithyvim/config/init.lua` 中的 `M.version` 版本节点整理。
同一版本内按功能归类，合并提交和纯同步提交不单独列出。

## 2.0.1

### 文件重载

- 显式开启 `autoread`, 让没有未保存修改的缓冲区自动重读外部更新.

### LaTeX

- 移除核心配置对 LaTeX 解析器的 Tree-sitter CLI 版本检查. 启用 TeX extra 时自动添加 `bibtex` 和 `latex` 解析器.
- TeX extra 按系统选择 PDF 查看器: macOS 使用 Skim, Linux 使用 Zathura 的 `zathura` 后端, 支持正反向同步. 补充 Arch Linux 的 PDF 后端和 `xdotool` 安装说明.

### 缩进

- C/C++ 的 `cindent` 由 Neovim 自带的文件类型缩进脚本启用.
- 仓库内 Markdown 文件的 EditorConfig `tab_width` 改为 4.

### Markdown

- Markdown extra 默认使用 Prettier 格式化 Markdown 和 MDX. 启用 Oxc extra 后改用 `oxfmt`, 即使同时启用 Prettier extra 也不会重复格式化.
- Markdown extra 使用插件默认样式渲染 `[ ]` 和 `[x]`, 并添加进行中、已推迟、已安排、待确认、已暂停、已取消和重要的图标.
- 修复 Markdown lint 参数, 读取 Neovim 配置目录中的规则文件, 并通过标准输入检查当前缓冲区.
- 同时启用 Markdown 和 LuaSnip extra 时, `tsep` 和 `trow` 分别根据上一行生成单行表格分隔符和空白数据行. 空白行支持按 `<Tab>` 切换单元格.

### 标点转换

- `:FullwidthPunctuation` 和 `:HalfwidthFormat` 保留列表和引用中的任务标记, 区分列表星号、`[*]` 和正文中的强调标记. 嵌套或相邻的粗体和斜体之间无需空格.
- 两条命令能识别紧跟句点的 URL, 保留其中的中文、IPv6 地址、配对括号和查询参数. 强调中的 URL 即使包含成对星号, 也只转换强调范围外的标点.
- 两条命令保留括号内以 `/`、`./` 或 `../` 开头的数字路径. 例如, `:FullwidthPunctuation` 将 `(./2024)` 转成 `（./2024）`.
- 全角转换保留路径和版本标签中的加号, 例如 `/tmp/目录（备份）/3+4.5` 和 `release-v1.2.3+build.5`. 在 `(1+2)/3+4.5` 和 `1/2+(3+4)` 等算式中, 保留分数线, 转换括号、加号和小数点.
- 减少长行中路径和文件名匹配失败时的重复扫描.

### 界面

- 多个标签页共用一个列出的缓冲区时, Bufferline 仍显示顶部栏和标签页编号.

### 快捷键

- Normal 模式下按一次 `<Esc>` 即可清除当前缓冲区的原生多光标. 在 Insert 模式按 `<Esc>` 退出插入时保留多光标.
- WhichKey 在 Normal 模式下提示原生快捷键 `g<Tab>`, 用于返回上次访问的标签页.
- Normal 模式下按 `<leader>[` 和 `<leader>]` 切换到上一个和下一个标签页, 保留原有的 `<leader><Tab>[` 和 `<leader><Tab>]`.
- LuaSnip 的选项占位符激活时, 在 Insert 或 Select 模式按 `<C-j>` 或 `<C-k>` 向前或向后循环切换选项.

- 在窗格导航配置中集成 herdr 窗格导航: 在 herdr 或 Herdr 桌面应用中, `<C-h/j/k/l>` 在分屏边缘调用 `herdr pane focus` 或 `herdr-app do pane.go`, 非 herdr 环境保留原有 Tmux 导航.
- WhichKey 为描述中含有 `Clear` 的操作显示清除图标.
- 新增 Normal 模式 `<leader>T`, 打开或关闭 Todo List. 清单保存在 `~/.config/pithy_scratch/todolist.md`, 缓冲区隐藏时自动尝试保存.
- `<leader>gg` 和 `<leader>gG` 默认以 98% 宽、95% 高的浮窗打开 Lazygit.
- Normal 模式 `<leader>ghp` 改为在光标上方打开圆角浮窗预览当前 hunk, 长行可按窗口宽度折行. 原行内预览移到 `<leader>ghP`, 其旧行由 `virt_lines` 绘制, 受 Neovim 限制无法折行.
- 增加 Normal 模式 `<leader>uj`, 清空所有标签页和窗口的 jumplist, 再通过 `:wshada!` 强制重写 ShaDa, 避免合并旧跳转记录, 成功后显示通知.
- 增加 Visual 模式 `<leader>h` 字面文本高亮, 正确读取当前选区, 支持反向, 整行, 块选择及多字节字符, 高亮后返回 Normal 模式.
- 增加 Normal 模式 `<leader>H`, 清除当前窗口的匹配高亮并隐藏搜索高亮, 保留搜索内容. 使用现有 `map` 注册, 开启 Harpoon2 extra 时优先保留其同名快捷键.
- Sidekick extra 默认关闭 Esc 清除编辑建议, 改用 Normal 模式的 `<leader>C` 清除当前建议.
- Snacks Picker 的 Sidekick 会话列表显示外部窗格位置, 例如 `[tmux:src:2.1]`. 支持搜索 `src:2.1` 或 `tmux:src:2.1`.
- 默认将 `jumpoptions` 设为 `view,stack`, 保留跳转前的窗口视图并采用栈式跳转历史.
- 分屏方向交由 Neovim 默认选项或用户配置决定.

### Tree-sitter、LSP 与补全

- Lua 默认使用 `lua_ls`. 在加载插件配置前设置 `vim.g.pithyvim_lua_lsp = "emmylua_ls"` 可切换到 EmmyLua.
- 根据 nvim-treesitter 的安装列表补齐解析器和查询, 包括 Neovim 已内置同名解析器的语言. 并发请求 Tree-sitter CLI 时复用同一个 Mason 安装并等待结果.
- LSP 的整理导入操作支持 `source.organizeImports` 的子类型. Haskell extra 将 HLS 交由 haskell-tools 启动, 并通过 Mason 安装 `hlint`.
- Copilot extra 启用 Blink 补全源时, 默认把 Copilot 放在补全源列表首位.

### Snacks 图片与公式

- 修复切换图片或公式渲染后, 普通文件执行 `:w` 清除了修改标记却未写入磁盘的问题. 写入保护仅作用于独立预览缓冲区, 保留 Snacks Picker 图片预览.
- 修复启动时开启渲染会忽略部分 `opts.image` 设置的问题. 图片和公式默认关闭时仍延迟加载.
- 修复预览图片后执行 `:enew` 再打开第二张图片时, 预览可能空白的问题.
- 切换图片或公式渲染时刷新当前标签页的可见文档, 包括其他分屏.
- Catppuccin 将 `SnacksImageMath` 链接到 `Special`, 用于公式预览颜色.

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

## 2.0.1 提交索引

### 功能

- Lua 支持选择 EmmyLua. [上游 f8db566](https://github.com/LazyVim/LazyVim/commit/f8db5665d745bb6a7dd325601f4d9aacd0cdb4ce)
- 新增 `:HalfwidthFormat`, 在当前行或指定行范围内为已有的半角标点按需补空格.
- `:HalfwidthPunctuation` 同时将全角数字 `０` 到 `９` 转成半角.
- 新增 `:FullwidthPunctuation`, 在当前行或指定行范围内将半角标点转为全角, 并删除转换后标点紧随的空白.
- 新增 `:HalfwidthPunctuation`, 转换当前行或指定行范围内的全角标点, 包括直角引号、括号、省略号和破折号. 保留顿号, 已有空白或位于行尾时不补空格.
- `:CamelToSnake` 和 `:SnakeToCamel` 与其他文本命令一起注册, 由 `defaults.commands` 控制.
- Markdown 和 LuaSnip extra 新增 `tsep` 和 `trow`, 可根据上一行生成表格分隔行和数据行, 并用 `<Tab>` 切换单元格. [`ba2b5da`](https://github.com/Qeuroal/PithyVim/commit/ba2b5da32b7fb5d957fcea486b22f1925a90a313)
- Lazygit 浮窗调整为 Neovim 界面宽度的 98% 和高度的 95%. [`caffa00`](https://github.com/Qeuroal/PithyVim/commit/caffa00f0fea946abbb35e3fc4f09a3f49e45cff)
- 新增 `<leader>uj`, 清空所有窗口的 jumplist 并强制重写 ShaDa. [`069ee8d`](https://github.com/Qeuroal/PithyVim/commit/069ee8d9ba7c66657d0d5b83ce4c1727ca637f31)
- 新增 Visual 模式的 `<leader>h` 字面文本高亮和 Normal 模式的 `<leader>H` 清除高亮. [`515f06c`](https://github.com/Qeuroal/PithyVim/commit/515f06c1582d63bd40752ee273969e8a3839958d)
- 默认使用 `jumpoptions=view,stack`, 保存跳转前的窗口视图并采用栈式跳转历史. [`208b6eb`](https://github.com/Qeuroal/PithyVim/commit/208b6ebd8a850a4729694f02d949c9968e994165)
- Linux 上的 TeX extra 使用 Zathura, 支持 PDF 正向和反向搜索. [`b4b4f8c`](https://github.com/Qeuroal/PithyVim/commit/b4b4f8ce21969fdddb97dfd2bb6fce7ca25d5fe5)
- Copilot extra 将新加入的 Blink 补全源放在列表首位. [`4e35961`](https://github.com/Qeuroal/PithyVim/commit/4e359614b5f387056696896c62964334f5ba913e)

### 修复

- Normal 模式下按 `<Esc>` 清除原生多光标. [`120a1da`](https://github.com/Qeuroal/PithyVim/commit/120a1dac345fb6b97a77338321467e1ccddc8119)
- 启用 Oxc 时 Markdown 和 MDX 优先使用 `oxfmt`. [上游 dddabc3](https://github.com/LazyVim/LazyVim/commit/dddabc37b804f229d7812fc58405c496ea506ae0)
- `:FullwidthPunctuation` 保留文件名, 版本号, 链接, 路径和常见 Markdown 语法.
- `:FullwidthPunctuation` 保留 Windows 绝对路径的盘符和冒号.
- 三个标点命令逐行处理指定范围, 代码块内的行同样按行处理. `:FullwidthPunctuation` 和 `:HalfwidthFormat` 保留常见中文文件名、单段绝对路径和空的 Markdown 任务项.
- `:HalfwidthPunctuation` 只在转换结果为 `, . ? ! : ;` 中的字符时按需补空格. 连续标点和数字内部的分隔符保持紧邻.
- C/C++ 的 `cindent` 改由 Neovim 内置的文件类型缩进脚本启用. [`088ed83`](https://github.com/Qeuroal/PithyVim/commit/088ed83117f984a161591f270ec301b3002066a3) · [`fe10543`](https://github.com/Qeuroal/PithyVim/commit/fe10543cf7d842783c305d952ce2c6d30fc4e54a)
- Markdown lint 从 Neovim 配置目录读取规则, 并通过标准输入检查当前缓冲区. [`1ca3e50`](https://github.com/Qeuroal/PithyVim/commit/1ca3e50c91ea5b75c5424cfe9110e37a5eb09f40)
- 切换 Snacks 图片或公式渲染时刷新当前标签页的所有可见分屏. [`18f9eb6`](https://github.com/Qeuroal/PithyVim/commit/18f9eb620451de1e26a27a1b4894909372d9cf1b)
- Catppuccin 公式预览改用 `Special` 高亮. [`82f113a`](https://github.com/Qeuroal/PithyVim/commit/82f113af8747efe30948434ef0fdb93a8cd48958)
- Tree-sitter 根据 nvim-treesitter 的安装列表补齐解析器和查询, 包括 Neovim 已内置同名解析器的语言. [`dffd779`](https://github.com/Qeuroal/PithyVim/commit/dffd7792e1a4bd9903499e9cc27f971589528a03)
- 并发请求 Tree-sitter CLI 时等待同一次 Mason 安装. [`53bd43f`](https://github.com/Qeuroal/PithyVim/commit/53bd43f1310f6405f37d01e4e76d9fd0be6f9f28)
- 整理导入操作支持 `source.organizeImports` 子类型. [`4e35961`](https://github.com/Qeuroal/PithyVim/commit/4e359614b5f387056696896c62964334f5ba913e)
- `make gitmerge` 支持已有的 master worktree. [`bb8ee8a`](https://github.com/Qeuroal/PithyVim/commit/bb8ee8af2612b441b07ffb8fbd54502fbd0d3d87)
- 修正 README 和帮助文档的安装说明, 明确通过 lazy.nvim 导入 PithyVim. [`7e7a6c6`](https://github.com/Qeuroal/PithyVim/commit/7e7a6c66b890ec2c8ee4220a2a719f2a3b222de3)

### 破坏性变更

- 清空跳转列表并重写 ShaDa 的快捷键从 `<leader>uj` 改为 `<leader>uJ`.
- 打开 PithyVim 变更日志的快捷键从 `<leader>L` 改为 `<leader>sL`.
- Sidekick 默认将清除编辑建议的按键从 `<Esc>` 改为 Normal 模式的 `<leader>C`. [`754f039`](https://github.com/Qeuroal/PithyVim/commit/754f039e41d316ce73a5feb4a13ad80d77939848)
- Git hunk 的行内预览改用 `<leader>ghP`. `<leader>ghp` 改为在光标上方打开圆角浮窗. [`a69e3e4`](https://github.com/Qeuroal/PithyVim/commit/a69e3e44bd856308bb55423a1f03f1388b6cd55c) · [`dbe894b`](https://github.com/Qeuroal/PithyVim/commit/dbe894bcb7021eb2be011131e4136553a8a3edd0)
- 移除内置的 Everforest 和 TokyoNight, 默认主题为 Catppuccin Macchiato. [`10709e4`](https://github.com/Qeuroal/PithyVim/commit/10709e485790e15e815f7ed22e2a6ee264cd2ae9) · [`7e7a6c6`](https://github.com/Qeuroal/PithyVim/commit/7e7a6c66b890ec2c8ee4220a2a719f2a3b222de3)
- Haskell extra 交由 haskell-tools 启动 HLS. Mason 的自动安装项改为 `hlint`. [`4e35961`](https://github.com/Qeuroal/PithyVim/commit/4e359614b5f387056696896c62964334f5ba913e)
- 分屏方向交由 Neovim 默认选项或用户配置决定. [`f92c8b5`](https://github.com/Qeuroal/PithyVim/commit/f92c8b5fa47b7c441019f7669aaa5e21d90ffda5)
