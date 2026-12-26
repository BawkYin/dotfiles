function mkcd --description "创建目录并进入"
    mkdir -p $argv && cd $argv[-1]
end
