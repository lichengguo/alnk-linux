#!/usr/bin/env bash
#########################################
# Auth: Alnk
# Date: 20180130
# QQ: 1029612787
# Version: v0.1.0
# Info: 用于nagios监控253创蓝公司短信剩余条数
#########################################
#脚本使用示例如下
#./monitor_253.sh

#nagios监控的各种状态码
STATE_OK=0
STATE_WARNING=1
STATE_CRITICAL=2
STATE_UNKNOWN=3

#设置短信条数剩余告警阀值
warn=4000

#获取253短信剩余条数
qa=`curl -s 'http://222.73.117.158/msg/QueryBalance?account=账户&pswd=密码'|awk -F, 'NR==2 {print $2}'`

#判断,如果剩余短信条数小于设置的阀值则告警
if (( $qa > $warn ));then
    echo "message is OK! Available=${qa}|quota=${qa};${warn};0"
    exit 0
else
    echo "message is WARNING! Available=${qa}|quota=${qa};${warn};0"
    exit 1
fi
