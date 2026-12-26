function oc --description "opencode 命令别名"
    if type -q opencode
        opencode $argv
    else
        echo "opencode: command not found"
        echo "Install: sudo pacman -S opencode"
        return 1
    end
end
