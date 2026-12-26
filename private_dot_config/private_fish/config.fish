# 禁用欢迎语（默认会显示系统信息和帮助提示）
set -g fish_greeting ""

# 通用环境变量（TERM/COLORTERM/EDITOR/VISUAL/XDG/Wayland/PATH/fzf 默认值等）
# 由 ~/.config/environment.d/ 统一提供，fish 与 bash 共用，不在 fish 中重复设置。
# 语言环境（LANG/LC_CTYPE）在 niri 的 environment 块。

# =============================================================================
# PATH / CUDA
# =============================================================================
# 用户目录（~/.local/bin、~/.cargo/bin、/opt/cuda/bin）已由 environment.d 提供。
# 其他常用目录（按需取消注释）
# fish_add_path $HOME/go/bin
# fish_add_path $HOME/.bun/bin
# fish_add_path $HOME/.deno/bin

# CUDA 的 LD_LIBRARY_PATH 暂不放入公共环境，仅 fish 设置
if test -d /opt/cuda/
    set -gx LD_LIBRARY_PATH /opt/cuda/lib64/ $LD_LIBRARY_PATH
end

# =============================================================================
# 第三节：历史记录设置
# =============================================================================

# 最大历史条目数
set -g fish_history_max 10000

# 历史去重（同类命令只保留最新一条）
set -g fish_history_merge dedup

# 忽略以空格开头的命令（不记入历史）
set -g fish_history_ignore_space 1

# =============================================================================
# 第四节：交互式配置（仅在交互终端中生效）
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
        # 默认命令与选项来自 environment.d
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
