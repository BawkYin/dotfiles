# Fish completion for ufw - Uncomplicated Firewall
# Based on ufw man page

function __ufw_commands
    echo -e "enable\t启用防火墙并开机自启"
    echo -e "disable\t禁用防火墙并关闭开机自启"
    echo -e "reload\t重载防火墙"
    echo -e "default\t更改默认策略"
    echo -e "logging\t切换日志级别"
    echo -e "reset\t重置防火墙到安装默认值"
    echo -e "status\t显示防火墙状态"
    echo -e "show\t显示运行中防火墙信息"
    echo -e "allow\t添加允许规则"
    echo -e "deny\t添加拒绝规则"
    echo -e "reject\t拒绝并返回ICMP不可达"
    echo -e "limit\t限制连接速率（防暴力破解）"
    echo -e "delete\t删除防火墙规则"
    echo -e "insert\t在指定位置插入规则"
    echo -e "prepend\t在规则集顶部添加规则"
    echo -e "app\t应用配置文件管理"
end

function __ufw_status_args
    echo -e "numbered\t带编号显示规则"
    echo -e "verbose\t显示详细信息"
end

function __ufw_app_args
    echo -e "list\t列出已知应用配置文件"
    echo -e "info\t查看应用配置详情"
    echo -e "default\t设置应用默认策略"
    echo -e "update\t更新应用配置"
end

function __ufw_logging_args
    echo -e "off\t禁用日志"
    echo -e "low\t仅记录被阻止的包（带速率限制）"
    echo -e "medium\t记录所有新连接及INVALID包"
    echo -e "high\t记录所有包（带速率限制）"
    echo -e "full\t记录所有包（无速率限制）"
end

function __ufw_show_args
    echo -e "raw\t显示完整防火墙（iptables格式）"
    echo -e "builtins\t显示内置规则"
    echo -e "before-rules\t显示默认规则前的规则"
    echo -e "user-rules\t显示用户添加的规则"
    echo -e "after-rules\t显示默认规则后的规则"
    echo -e "logging-rules\t显示日志规则"
    echo -e "listening\t显示当前监听端口"
    echo -e "added\t显示已添加的规则"
end

function __ufw_rule_actions
    echo -e "allow\t允许流量通过"
    echo -e "deny\t拒绝并丢弃流量"
    echo -e "reject\t拒绝并返回ICMP不可达"
    echo -e "limit\t限制连接速率（30秒内超6次连接将拒绝）"
end

function __ufw_delete_args
    echo -e "allow\t删除允许规则"
    echo -e "deny\t删除拒绝规则"
    echo -e "reject\t删除拒绝规则"
    echo -e "limit\t删除限制规则"
end

function __ufw_route_args
    echo -e "allow\t允许转发流量"
    echo -e "deny\t拒绝转发流量"
    echo -e "reject\t拒绝转发并返回ICMP不可达"
    echo -e "limit\t限制转发连接速率"
    echo -e "delete\t删除转发规则"
    echo -e "insert\t在指定位置插入转发规则"
end

function __ufw_default_args
    echo -e "allow\t允许（默认放行）"
    echo -e "deny\t拒绝并丢弃（默认丢弃）"
    echo -e "reject\t拒绝并返回ICMP不可达"
end

function __ufw_protocol_args
    echo -e "tcp\tTCP协议"
    echo -e "udp\tUDP协议"
    echo -e "ah\tAH协议（IPSec）"
    echo -e "esp\tESP协议（IPSec）"
    echo -e "gre\tGRE协议"
    echo -e "vrrp\tVRRP协议（keepalived）"
    echo -e "igmp\tIGMP协议（组播）"
end

function __ufw_direction_args
    echo -e "in\t入站流量"
    echo -e "out\t出站流量"
end

function __ufw_interfaces
    ip -o link show | awk -F': ' '{print $2}' | grep -v 'lo'
end

function __ufw_apps
    ufw app list 2>/dev/null | tail -n +2
end

complete -c ufw -f

# 一级命令
complete -c ufw -n '__fish_use_subcommand' -a '(__ufw_commands)'

# --force, --dry-run, --help
complete -c ufw -l force -d '跳过确认提示'
complete -c ufw -l dry-run -d '仅显示变更不实际修改'
complete -c ufw -s h -l help -d '显示帮助'
complete -c ufw -l version -d '显示版本号'

# ufw status
complete -c ufw -n '__fish_seen_subcommand_from status' -a '(__ufw_status_args)'

# ufw app
complete -c ufw -n '__fish_seen_subcommand_from app' -a '(__ufw_app_args)'
complete -c ufw -n '__fish_seen_subcommand_from app; and __fish_seen_subcommand_from info list default' -a '(__ufw_apps)' -d '应用名'

# ufw logging
complete -c ufw -n '__fish_seen_subcommand_from logging' -a '(__ufw_logging_args)'

# ufw show
complete -c ufw -n '__fish_seen_subcommand_from show' -a '(__ufw_show_args)'

# ufw default
complete -c ufw -n '__fish_seen_subcommand_from default' -a '(__ufw_default_args)'
complete -c ufw -n '__fish_seen_subcommand_from default' -a 'incoming outgoing routed' -d '方向'

# ufw allow/deny/reject/limit - 端口/协议补全
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a '(__ufw_protocol_args)' -d '协议'

# ufw allow/deny/reject/limit - 方向补全
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a '(__ufw_direction_args)' -d '方向'

# ufw allow/deny/reject/limit - 接口补全
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -l on -a '(__ufw_interfaces)' -d '网络接口'

# ufw allow/deny/reject/limit - log/log-all
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a 'log' -d '记录新连接日志'
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a 'log-all' -d '记录所有匹配包日志'

# ufw allow/deny/reject/limit - app补全
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a 'app' -d '应用配置名'
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit; and __fish_seen_subcommand_from app' -a '(__ufw_apps)' -d '应用名'

# ufw allow/deny/reject/limit - proto补全
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a 'proto' -d '指定协议'
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit; and __fish_seen_subcommand_from proto' -a '(__ufw_protocol_args)'

# ufw allow/deny/reject/limit - from/to补全
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a 'from' -d '源地址'
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a 'to' -d '目的地址'

# ufw allow/deny/reject/limit - port补全
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a 'port' -d '指定端口'

# ufw allow/deny/reject/limit - comment
complete -c ufw -n '__fish_seen_subcommand_from allow deny reject limit' -a 'comment' -d '添加规则注释'

# ufw delete
complete -c ufw -n '__fish_seen_subcommand_from delete' -a '(__ufw_delete_args)'

# ufw insert - 数字提示
complete -c ufw -n '__fish_seen_subcommand_from insert' -a '(seq 1 99)' -d '规则位置编号'

# ufw route
complete -c ufw -n '__fish_seen_subcommand_from route' -a '(__ufw_route_args)'
complete -c ufw -n '__fish_seen_subcommand_from route' -a '(__ufw_direction_args)' -d '方向'
complete -c ufw -n '__fish_seen_subcommand_from route' -a '(__ufw_interfaces)' -d '网络接口'

# ufw prepend
complete -c ufw -n '__fish_seen_subcommand_from prepend' -a '(__ufw_rule_actions)' -d '规则动作'
