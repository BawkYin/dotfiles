function mycmds --description "列出所有自定义命令及描述"
    set -l maxlen 0
    for f in ~/.config/fish/functions/*.fish
        set -l name (string match -r '([^/]+)\.fish$' $f)[2]
        if test (string length $name) -gt $maxlen
            set maxlen (string length $name)
        end
    end

    for f in ~/.config/fish/functions/*.fish
        set -l name (string match -r '([^/]+)\.fish$' $f)[2]
        set -l line (head -1 $f)
        if string match -rq -- '--description' $line
            set -l raw (string replace -r '.*--description\s+' '' -- $line)
            set -l raw (string replace -r '\s+--?-' ' STOP ' -- $raw)
            set -l desc (string split ' STOP ' -- $raw)[1]
            set -l desc (string trim -c "'\"" -- $desc)
            printf "  %-$(math $maxlen + 2)s%s\n" "$name" "$desc"
        else
            printf "  %s\n" "$name"
        end
    end
end
