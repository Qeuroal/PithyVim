# What's new?

## 2.x

### 重大功能

- **Linux 上的 TeX PDF 同步.** TeX extra 通过 Zathura 支持在源文件和 PDF 之间双向跳转. Arch Linux 用户可安装查看器及其依赖:

    ```sh
    sudo pacman -S zathura zathura-pdf-mupdf xdotool
    ```

    编译后用 `:VimtexView` 打开 PDF.

### 破坏性变更与迁移

- **LaTeX 解析器.** 核心配置不再根据 Tree-sitter CLI 版本自动添加 `latex`. 如需自动安装, 请启用 TeX extra 或将 `latex` 加入自己的 `ensure_installed` 列表.
- **主题.** 内置主题移除了 Everforest 和 TokyoNight. 使用这两个主题的配置可以切换到 Catppuccin Macchiato, 或在自己的 lazy.nvim 规格中安装并配置原主题.
- **Haskell.** Haskell extra 交由 haskell-tools 启动 HLS, 并移除了 Mason 的 HLS 自动安装项. 如果还没有 HLS, 请先安装与项目 GHC 版本匹配的 HLS. 若另有启动 HLS 的自定义配置, 请交由 haskell-tools 统一启动.
- **Git hunk 预览.** 要继续使用行内预览, 请改按 `<leader>ghP`. `<leader>ghp` 现在打开浮窗预览.
- **Sidekick.** 以往用 `<Esc>` 清除编辑建议的用户, 请改用 Normal 模式的 `<leader>C`.
- **变更日志.** 以往用 `<leader>L` 打开变更日志的用户, 请改按 `<leader>sL`.
- **跳转列表.** 以往用 `<leader>uj` 清空跳转列表的用户, 请改按 `<leader>uJ`.
- **分屏.** 若要保留向下和向右打开分屏的行为, 在个人选项中设置 `vim.opt.splitbelow = true` 和 `vim.opt.splitright = true`.

## 1.x

### 重大功能

- Jupyter extra 支持直接打开 `.ipynb` 文件, 并集成 LSP、Markdown 和图片渲染.
- Snacks 支持独立切换图片和公式渲染, 默认关闭. 分别用 `<leader>ti` 和 `<leader>tm` 启用, 或通过 `.lazy.lua` 中的 `opts.image` 设置默认值.

### 破坏性变更与迁移

- **Neovim.** 请先将 Neovim 升级到 0.11.2 或更新版本, 再更新 PithyVim.
- **LaTeX 解析器.** 如果依赖自动安装, 请将 Tree-sitter CLI 升级到 0.26.1 或更新版本.
- **TypeScript.** `tsgo` extra 迁移到 `tsc`. 现有 extra 名称继续兼容, 新配置可使用 `lang.typescript.tsc`.
- **主题.** Catppuccin 成为默认主题. 使用已移除的内置 OneDarkPro 配置时, 请改选主题或自行配置插件.
- **缩进.** 缩进宽度和软制表位默认继承 `tabstop`. 使用 EditorConfig 自定义缩进的项目可通过 `tab_width` 设置宽度.
