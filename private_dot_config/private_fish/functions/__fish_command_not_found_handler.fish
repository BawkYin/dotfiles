function __fish_command_not_found_handler --description "未知命令提示 pacman/pkgfile 安装" --on-event fish_command_not_found
    if type -q pkgfile
        set -l pkg (pkgfile -b $argv[1] 2>/dev/null)
        if test -n "$pkg"
            echo "fish: 命令 '$argv[1]' 未找到，但可以通过以下包安装:" >&2
            for p in $pkg
                echo "  sudo pacman -S $p" >&2
            end
            return 1
        end
    end

    echo "fish: Unknown command: $argv[1]" >&2
    echo "  提示: 使用 'pacman -Ss $argv[1]' 搜索包" >&2
    return 1
end
