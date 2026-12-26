function prismlauncher --description 启动PrismLauncher

    if not command -v prismlauncher
        echo 没有安装PrismLauncher >&2
    end

    if command -v prime-run
        prime-run prismlauncher
    else
        prismlauncher
    end

end
