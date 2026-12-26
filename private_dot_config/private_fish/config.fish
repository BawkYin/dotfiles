# 禁用欢迎语（默认会显示系统信息和帮助提示）
set -g fish_greeting ""

# TERM 由终端自身设置，不在 fish 中覆盖（避免切换终端时出错）
set -gx COLORTERM truecolor

# 语言环境（按需取消注释修改）
# set -gx LANG zh_CN.UTF-8
# set -gx LC_ALL zh_CN.UTF-8

# =============================================================================
# 第三节：环境变量
# =============================================================================

# 默认编辑器
set -gx EDITOR nvim
set -gx VISUAL nvim

# 默认浏览器（按需修改）
# set -gx BROWSER firefox
# set -gx BROWSER google-chrome-stable
# set -gx BROWSER chromium

# XDG 基础目录规范
set -gx XDG_CONFIG_HOME $HOME/.config
set -gx XDG_DATA_HOME $HOME/.local/share
set -gx XDG_CACHE_HOME $HOME/.cache
set -gx XDG_STATE_HOME $HOME/.local/state

# ------------------------------------------------------------------
# Wayland 相关（Niri 是 Wayland 合成器）
# ------------------------------------------------------------------

# 明确声明 Wayland 会话类型
set -gx XDG_SESSION_TYPE wayland

# GTK 后端首选 Wayland，fallback 到 X11
set -gx GDK_BACKEND wayland,x11

# Qt 后端首选 Wayland
set -gx QT_QPA_PLATFORM "wayland;xcb"

# SDL2 后端
set -gx SDL_VIDEO_DRIVER wayland

# Clutter 后端
set -gx CLUTTER_BACKEND wayland

# Java 无需非父子窗口重定位（Wayland 兼容）
set -gx _JAVA_AWT_WM_NONREPARENTING 1

# Electron 应用在 Wayland 下的原生渲染（Ozone）
set -gx ELECTRON_OZONE_PLATFORM_HINT auto

# Niri IPC 套接字路径（如使用 niri-msg 等工具）
# set -gx NIRI_SOCKET /tmp/niri.socket

# =============================================================================
# 第四节：PATH 管理
# =============================================================================

# 用户本地二进制目录
fish_add_path $HOME/.local/bin

# Rust/Cargo（如已安装 rustup）
fish_add_path $HOME/.cargo/bin

if test -d /opt/cuda/
    fish_add_path /opt/cuda/bin/
    set -gx LD_LIBRARY_PATH /opt/cuda/lib64/ $LD_LIBRARY_PATH
end
# 其他常用目录（按需取消注释）
# fish_add_path $HOME/go/bin
# fish_add_path $HOME/.bun/bin
# fish_add_path $HOME/.deno/bin

# =============================================================================
# 第五节：历史记录设置
# =============================================================================

# 最大历史条目数
set -g fish_history_max 10000

# 历史去重（同类命令只保留最新一条）
set -g fish_history_merge dedup

# 忽略以空格开头的命令（不记入历史）
set -g fish_history_ignore_space 1

# =============================================================================
# 第六节：交互式配置（仅在交互终端中生效）
# =============================================================================

if status is-interactive

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    # 6a. 补全与自动建议
    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    # 启用自动建议（Fish 默认已启用）
    set -g fish_autosuggestion_enabled true

    # 补全大小写不敏感
    set -g fish_complete_critical 1
    set -g fish_complete_critical_backwarddelete 1

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    # 6b. 缩写（abbr）—— 输入后按空格或回车自动展开
    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    # 系统管理
    abbr -a -- s sudo
    abbr -a -- sys sudo systemctl
    abbr -a -- sysu systemctl --user
    abbr -a -- j journalctl
    abbr -a -- ju journalctl --user
    abbr -a -- p sudo pacman
    abbr -a -- par paru
    abbr -a -- y yay

    # 目录导航
    abbr -a -- .. 'cd ..'
    abbr -a -- ... 'cd ../..'
    abbr -a -- .... 'cd ../../..'
    abbr -a -- / 'cd /'
    abbr -a -- ~ 'cd ~'
    abbr -a -- -- 'cd -'

    # 文件操作
    abbr -a -- l 'ls -lh'
    abbr -a -- la 'ls -lah'
    abbr -a -- ll 'ls -lah'
    # abbr -a -- tree 'ls --tree'

    # 开发工具
    abbr -a -- g git
    abbr -a -- lg lazygit
    abbr -a -- nv nvim
    abbr -a -- oc opencode
    abbr -a -- yi yazi

    # 复制/粘贴/删除
    abbr -a -- cp 'cp -iv'
    abbr -a -- mv 'mv -iv'
    abbr -a -- rm 'rm -Iv'
    abbr -a -- mkdir 'mkdir -pv'

    # 网络
    abbr -a -- ip 'ip -c'
    abbr -a -- ports 'ss -tulanp'

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    # 6c. fzf 集成（模糊搜索）
    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    # 仅在安装了 fzf 时才加载
    if type -q fzf
        set -gx FZF_DEFAULT_COMMAND 'rg --files --hidden --follow --glob "!.git/*"'
        set -gx FZF_DEFAULT_OPTS '--height 40% --layout=reverse --border --preview-window=right:50%'
        set -gx FZF_CTRL_T_COMMAND "$FZF_DEFAULT_COMMAND"
        fzf --fish | source
    end

    # 配置starship
    if type -q starship
        starship init fish | source
    end
    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    # 6d. 按键绑定
    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    # Ctrl+Backspace 删除前一个单词
    bind \b backward-kill-word

    # Alt+Left / Alt+Right 按单词移动
    bind \e\[1\;3D backward-word
    bind \e\[1\;3C forward-word

    # Ctrl+Left / Ctrl+Right 按单词移动（Alacritty 默认已映射）
    bind \e\[1\;5D backward-word
    bind \e\[1\;5C forward-word

    # Ctrl+f 启动 fzf 文件搜索
    if type -q fzf
        bind \cf fzf-file-widget
    end

    if type -q zoxide
        zoxide init fish | source
    end

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    # 6e. 条件别名（仅在对应工具已安装时生效）
    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    # 推荐安装：sudo pacman -S eza bat fd ripgrep
    # if type -q eza
    #     alias ls 'eza -lh'
    #     alias la 'eza -lah'
    #     alias tree 'eza --tree'
    # end
    # if type -q bat
    #     alias cat 'bat --plain'
    # end
    # if type -q fd
    #     alias find 'fd'
    # end

    # 推荐安装：sudo pacman -S zoxide
    # if type -q zoxide
    #     zoxide init fish | source
    # end

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    # 6f. 预加载用户函数（使 --description 在补全列表中可见）
    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    functions -q mkcd extract myip oc vim __fish_command_not_found_handler

end # if status is-interactive end
