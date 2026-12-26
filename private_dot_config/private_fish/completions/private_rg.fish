# =============================================================================
# rg (ripgrep) 中文补全 —— Fish Shell
# =============================================================================
# 文件位置: ~/.config/fish/completions/rg.fish
# 对应版本: ripgrep 15.2.0
#
# 说明:
#   fish 会按 $fish_complete_path 的顺序查找补全文件，并且只加载「最先找到」
#   的同名文件。本文件位于用户补全目录，优先级高于
#   /usr/share/fish/vendor_completions.d/rg.fish，因此会完整替代官方补全。
#   正因如此，本文件必须保持自包含：遗漏的选项将不再出现在补全列表中。
#
# 维护提示:
#   rg --help 中的每个长选项都应在此处有一条 -l 声明；新增选项后同步更新。
# =============================================================================

# -----------------------------------------------------------------------------
# 内部函数: 判断命令行（含 ripgrep 配置文件）是否已包含某个选项
# 用法: __rg_contains_opt 长选项名 [短选项字母]
# 用于 --xxx / --no-xxx 这类互斥开关，避免同时提示两个相反的选项。
# -----------------------------------------------------------------------------
function __rg_contains_opt --description 'rg 补全：判断命令行是否已包含指定选项'
    # 缓存 RIPGREP_CONFIG_PATH 指向文件中的配置项，避免每次补全都读取磁盘
    if not set -q __rg_config
        set -g __rg_config
        if set -qx RIPGREP_CONFIG_PATH
            set __rg_config (
                cat -- $RIPGREP_CONFIG_PATH 2>/dev/null \
                | string trim \
                | string match -rv '^$|^#'
            )
        end
    end

    set -l commandline (commandline -cpo) (commandline -ct) $__rg_config

    if contains -- "--$argv[1]" $commandline
        return 0
    end

    if set -q argv[2]
        # 转义正则元字符，避免 -s . （--hidden）被当作通配符匹配任意短选项
        set -l short_re (string escape --style=regex -- $argv[2])
        if string match -qr -- "^-[^-]*$short_re" $commandline
            return 0
        end
    end

    return 1
end

# =============================================================================
# 一、搜索模式与正则
# =============================================================================
complete -c rg -s e -l regexp -d '指定搜索模式（可重复使用）' -r -f
complete -c rg -s f -l file -d '从文件中逐行读取搜索模式' -r -F
complete -c rg -s F -l fixed-strings -d '把模式当作字面字符串（禁用正则）'
complete -c rg -l no-fixed-strings -n '__rg_contains_opt fixed-strings F' -d '允许使用正则（默认）'
complete -c rg -s i -l ignore-case -d '忽略大小写'
complete -c rg -s s -l case-sensitive -d '区分大小写（默认）'
complete -c rg -s S -l smart-case -d '智能大小写：模式全为小写时忽略大小写'
complete -c rg -s v -l invert-match -d '反向匹配：输出不匹配的行'
complete -c rg -l no-invert-match -n '__rg_contains_opt invert-match v' -d '取消反向匹配（默认）'
complete -c rg -s w -l word-regexp -d '只匹配完整单词'
complete -c rg -s x -l line-regexp -d '只匹配整行'
complete -c rg -s U -l multiline -d '启用跨行匹配'
complete -c rg -l no-multiline -n '__rg_contains_opt multiline U' -d '禁用跨行匹配（默认）'
complete -c rg -l multiline-dotall -d '跨行模式下让 . 也能匹配换行符'
complete -c rg -l no-multiline-dotall -n '__rg_contains_opt multiline-dotall ' -d '跨行模式下让 . 不匹配换行符（默认）'
complete -c rg -s P -l pcre2 -d '使用 PCRE2 正则引擎（等价 --engine=pcre2）'
complete -c rg -l no-pcre2 -n '__rg_contains_opt pcre2 P' -d '不使用 PCRE2 引擎'
complete -c rg -l engine -d '指定正则引擎' -r -f -a 'default pcre2 auto'
complete -c rg -l auto-hybrid-regex -d '（已弃用）按需自动选择 PCRE2'
complete -c rg -l no-auto-hybrid-regex -n '__rg_contains_opt auto-hybrid-regex ' -d '（已弃用）不自动选择 PCRE2'
complete -c rg -l pcre2-unicode -n '__rg_contains_opt no-pcre2-unicode ' -d '为 PCRE2 启用 Unicode 模式'
complete -c rg -l no-pcre2-unicode -d '（已弃用）为 PCRE2 禁用 Unicode 模式'
complete -c rg -l pcre2-version -d '显示 ripgrep 使用的 PCRE2 版本'
complete -c rg -l unicode -n '__rg_contains_opt no-unicode ' -d '启用 Unicode 模式（默认）'
complete -c rg -l no-unicode -d '禁用 Unicode 模式（按字节匹配）'
complete -c rg -l dfa-size-limit -d '正则 DFA 的最大体积（如 10M）' -r -f
complete -c rg -l regex-size-limit -d '编译后正则的最大体积（如 10M）' -r -f

# =============================================================================
# 二、输出与显示
# =============================================================================
complete -c rg -s n -l line-number -d '显示行号'
complete -c rg -s N -l no-line-number -d '不显示行号'
complete -c rg -l column -d '显示列号'
complete -c rg -l no-column -n '__rg_contains_opt column ' -d '不显示列号'
complete -c rg -s b -l byte-offset -d '显示匹配行首的字节偏移量'
complete -c rg -l no-byte-offset -n '__rg_contains_opt byte-offset b' -d '不显示字节偏移量'
complete -c rg -s H -l with-filename -d '每条匹配都显示文件名'
complete -c rg -s I -l no-filename -d '不显示文件名'
complete -c rg -l heading -d '按文件分组显示匹配结果'
complete -c rg -l no-heading -n '__rg_contains_opt heading ' -d '不按文件分组显示'
complete -c rg -l passthru -d '同时输出匹配与不匹配的行'
complete -c rg -l passthrough -d '--passthru 的别名'
complete -c rg -s o -l only-matching -d '只输出匹配到的部分'
complete -c rg -s r -l replace -d '用指定文本替换匹配内容后输出' -r -f
complete -c rg -s c -l count -d '统计每个文件的匹配行数'
complete -c rg -l count-matches -d '统计每个文件的匹配总次数'
complete -c rg -s l -l files-with-matches -d '只列出包含匹配的文件路径'
complete -c rg -l files-without-match -d '只列出不含匹配的文件路径'
complete -c rg -l files -d '列出将要搜索的文件（不实际搜索）'
complete -c rg -l include-zero -d '统计时也列出零匹配的文件'
complete -c rg -l no-include-zero -n '__rg_contains_opt include-zero ' -d '统计时不列出零匹配的文件'
complete -c rg -l json -d '以 JSON Lines 格式输出结果'
complete -c rg -l no-json -n '__rg_contains_opt json ' -d '不使用 JSON 格式输出'
complete -c rg -l vimgrep -d '以 vim 兼容格式输出（每个匹配一条记录）'
complete -c rg -s 0 -l null -d '文件路径后输出 NUL 字节（便于 xargs -0 处理）'
complete -c rg -l print0 -d '--null 的别名'
complete -c rg -l null-data -d '使用 NUL 作为行结束符'
complete -c rg -l crlf -d '使用 CRLF 作为行结束符（便于处理 Windows 文件）'
complete -c rg -l no-crlf -n '__rg_contains_opt crlf ' -d '使用 LF 作为行结束符（默认）'
complete -c rg -l color -d '何时使用彩色输出' -r -f -a 'never auto always ansi'
complete -c rg -l colors -d '自定义颜色与样式（如 path:fg:red）' -r -f
complete -c rg -l context-separator -d '设置上下文分块之间的分隔符' -r -f
complete -c rg -l no-context-separator -n '__rg_contains_opt context-separator ' -d '不输出上下文分隔符'
complete -c rg -l field-context-separator -d '设置上下文字段分隔符' -r -f
complete -c rg -l field-match-separator -d '设置匹配字段分隔符' -r -f
complete -c rg -l path-separator -d '设置输出路径的分隔符' -r -f
complete -c rg -l hyperlink-format -d '设置终端超链接格式' -r -f -a 'default none cursor file grep+ kitty macvim textmate vscode vscode-insiders vscodium'
complete -c rg -l hostname-bin -d '运行指定程序以获取本机主机名' -r -f -a '(__fish_complete_command)'
complete -c rg -s p -l pretty -d '等价于同时启用颜色、分组与行号'
complete -c rg -s q -l quiet -d '不输出任何内容（仅依赖退出码）'
complete -c rg -l stats -d '输出搜索统计信息'
complete -c rg -l no-stats -n '__rg_contains_opt stats ' -d '不输出搜索统计信息'
complete -c rg -l trim -d '去除匹配行首的空白'
complete -c rg -l no-trim -n '__rg_contains_opt trim ' -d '不去除行首空白（默认）'
complete -c rg -s M -l max-columns -d '忽略超过 NUM 列的长行' -r -f
complete -c rg -l max-columns-preview -d '为超过列数限制的长行显示预览'
complete -c rg -l no-max-columns-preview -n '__rg_contains_opt max-columns-preview ' -d '不显示超长行预览（默认）'
complete -c rg -l sort -d '按指定方式升序排序结果' -r -f -a 'none path modified accessed created'
complete -c rg -l sortr -d '按指定方式降序排序结果' -r -f -a 'none path modified accessed created'
complete -c rg -l sort-files -d '（已弃用）按文件路径排序结果'
complete -c rg -l no-sort-files -n '__rg_contains_opt sort-files ' -d '（已弃用）不按文件路径排序'
complete -c rg -l stop-on-nonmatch -d '遇到首个不匹配行即停止搜索'

# =============================================================================
# 三、匹配上下文
# =============================================================================
complete -c rg -s A -l after-context -d '额外显示匹配行之后的 NUM 行' -r -f
complete -c rg -s B -l before-context -d '额外显示匹配行之前的 NUM 行' -r -f
complete -c rg -s C -l context -d '额外显示匹配行前后各 NUM 行' -r -f

# =============================================================================
# 四、文件类型与 glob
# =============================================================================
complete -c rg -s g -l glob -d '按 glob 规则包含或排除文件（可重复）' -r -f
complete -c rg -l iglob -d '同 --glob，但不区分大小写' -r -f
complete -c rg -l glob-case-insensitive -d '所有 --glob 规则都不区分大小写'
complete -c rg -l no-glob-case-insensitive -n '__rg_contains_opt glob-case-insensitive ' -d 'glob 规则区分大小写（默认）'
complete -c rg -s t -l type -d '只搜索指定类型的文件' -r -f -a '(rg --type-list | string replace : \t)'
complete -c rg -s T -l type-not -d '不搜索指定类型的文件' -r -f -a '(rg --type-list | string replace : \t)'
complete -c rg -l type-add -d '为文件类型新增 glob 规则（如 foo:*.foo）' -r -f
complete -c rg -l type-clear -d '清除某文件类型的 glob 规则' -r -f
complete -c rg -l type-list -d '列出所有支持的文件类型'
complete -c rg -l pre -d '对每个文件搜索 COMMAND 的输出' -r -f -a '(__fish_complete_command)'
complete -c rg -l no-pre -n '__rg_contains_opt pre ' -d '不使用预处理器'
complete -c rg -l pre-glob -d '限制参与预处理的文件范围' -r -f

# =============================================================================
# 五、文件遍历与范围
# =============================================================================
complete -c rg -s . -l hidden -d '搜索隐藏文件与目录'
complete -c rg -l no-hidden -n '__rg_contains_opt hidden .' -d '跳过隐藏文件与目录（默认）'
complete -c rg -s L -l follow -d '跟随符号链接'
complete -c rg -l no-follow -n '__rg_contains_opt follow L' -d '不跟随符号链接（默认）'
complete -c rg -s z -l search-zip -d '搜索 gzip/bzip2/xz/lzma/zstd 压缩文件'
complete -c rg -l no-search-zip -n '__rg_contains_opt search-zip z' -d '不搜索压缩文件（默认）'
complete -c rg -l max-filesize -d '忽略大于指定大小的文件（如 10M）' -r -f
complete -c rg -s d -l max-depth -d '限制递归搜索的目录深度' -r -f
complete -c rg -l maxdepth -d '--max-depth 的别名' -r -f
complete -c rg -l one-file-system -d '不跨越文件系统边界'
complete -c rg -l no-one-file-system -n '__rg_contains_opt one-file-system ' -d '允许跨越文件系统边界（默认）'
complete -c rg -s m -l max-count -d '每个文件最多匹配 NUM 行后停止' -r -f

# =============================================================================
# 六、二进制文件与智能过滤
# =============================================================================
complete -c rg -l binary -d '搜索二进制文件'
complete -c rg -l no-binary -n '__rg_contains_opt binary ' -d '不搜索二进制文件'
complete -c rg -s a -l text -d '把二进制文件当作文本搜索'
complete -c rg -l no-text -n '__rg_contains_opt text a' -d '按二进制规则处理（默认）'
complete -c rg -s u -l unrestricted -d '降低智能过滤：-u 含 --no-ignore；-uu 再加 --hidden；-uuu 再加 --binary'
complete -c rg -l no-require-git -d '在 git 仓库之外也应用 .gitignore'
complete -c rg -l require-git -n '__rg_contains_opt no-require-git ' -d '仅在 git 仓库内应用 .gitignore（默认）'

# =============================================================================
# 七、忽略规则（ignore 文件）
# =============================================================================
complete -c rg -l ignore-file -d '额外指定一个忽略文件' -r -F
complete -c rg -l ignore-file-case-insensitive -d '忽略文件的匹配不区分大小写'
complete -c rg -l no-ignore-file-case-insensitive -n '__rg_contains_opt ignore-file-case-insensitive ' -d '忽略文件区分大小写（默认）'
complete -c rg -l no-ignore -d '不使用任何忽略文件（.gitignore 等）'
complete -c rg -l ignore -n '__rg_contains_opt no-ignore ' -d '使用忽略文件（默认）'
complete -c rg -l no-ignore-dot -d '不使用 .ignore 与 .rgignore 文件'
complete -c rg -l ignore-dot -n '__rg_contains_opt no-ignore-dot ' -d '使用 .ignore 与 .rgignore（默认）'
complete -c rg -l no-ignore-exclude -d '不使用本地排除文件（.git/info/exclude）'
complete -c rg -l ignore-exclude -n '__rg_contains_opt no-ignore-exclude ' -d '使用本地排除文件（默认）'
complete -c rg -l no-ignore-files -d '忽略 --ignore-file 指定的文件'
complete -c rg -l ignore-files -n '__rg_contains_opt no-ignore-files ' -d '使用 --ignore-file 指定的文件（默认）'
complete -c rg -l no-ignore-global -d '不使用全局忽略文件'
complete -c rg -l ignore-global -n '__rg_contains_opt no-ignore-global ' -d '使用全局忽略文件（默认）'
complete -c rg -l no-ignore-messages -d '不显示 gitignore 解析错误信息'
complete -c rg -l ignore-messages -n '__rg_contains_opt no-ignore-messages ' -d '显示 gitignore 解析错误（默认）'
complete -c rg -l no-ignore-parent -d '不使用父目录中的忽略文件'
complete -c rg -l ignore-parent -n '__rg_contains_opt no-ignore-parent ' -d '使用父目录中的忽略文件（默认）'
complete -c rg -l no-ignore-vcs -d '不使用版本控制系统的忽略文件'
complete -c rg -l ignore-vcs -n '__rg_contains_opt no-ignore-vcs ' -d '使用版本控制忽略文件（默认）'
complete -c rg -l no-messages -d '抑制部分错误信息'
complete -c rg -l messages -n '__rg_contains_opt no-messages ' -d '显示错误信息（默认）'

# =============================================================================
# 八、编码
# =============================================================================
complete -c rg -s E -l encoding -d '指定待搜索文件的文本编码' -r -f -a 'auto none utf-8 utf-16le utf-16be gbk gb18030 gb2312 big5 shift-jis euc-jp euc-kr latin1 iso-8859-1 windows-1252'
complete -c rg -l no-encoding -n '__rg_contains_opt encoding E' -d '恢复为逐文件自动检测编码'

# =============================================================================
# 九、性能与缓冲
# =============================================================================
complete -c rg -s j -l threads -d '设置搜索线程数（0 表示自动）' -r -f
complete -c rg -l mmap -d '尽可能使用内存映射搜索'
complete -c rg -l no-mmap -n '__rg_contains_opt mmap ' -d '不使用内存映射（默认）'
complete -c rg -l line-buffered -d '强制使用行缓冲'
complete -c rg -l no-line-buffered -n '__rg_contains_opt line-buffered ' -d '不使用行缓冲'
complete -c rg -l block-buffered -d '强制使用块缓冲'
complete -c rg -l no-block-buffered -n '__rg_contains_opt block-buffered ' -d '不使用块缓冲'

# =============================================================================
# 十、杂项
# =============================================================================
complete -c rg -l no-config -d '不读取 RIPGREP_CONFIG_PATH 指定的配置文件'
complete -c rg -l debug -d '输出调试信息'
complete -c rg -l trace -d '输出跟踪信息'
complete -c rg -l generate -d '生成 man 手册或补全脚本' -r -f -a 'man complete-bash complete-zsh complete-fish complete-powershell'
complete -c rg -s h -l help -d '显示帮助信息'
complete -c rg -s V -l version -d '显示 ripgrep 版本'
