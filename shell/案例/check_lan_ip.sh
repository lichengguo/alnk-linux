#!/usr/bin/env bash
#########################################
# Auth: Alnk
# Date: 20180130
# QQ: 1029612787
# Version: v0.1.0
# Info: 扫描网络存活主机
#########################################

# ()中的命令会作为子shell运行，&会将其置入后台运行，这样可以加快脚本执行速度
# wait命令，会一直等到所有的子shell进程全部结束才退出脚本
# 脚本执行示例
# ./check_lan_ip.sh

# 设置IP变量网络位
ip="192.168.1."

for i in {1..255};do
    (
    ping ${ip}${i} -c 2 &>/dev/null
    [ $? -eq 0 ] && echo "${ip}${i} is alive" || echo "${ip}${i} is died"
    ) &
done
wait

