#!/usr/bin/env bash
#########################################
# Auth: Alnk
# Date: 20180130
# QQ: 1029612787
# Version: v0.1.0
# Info: 用于nagios监控tomcat进程是否存活
#########################################
#脚本执行方法示例如下
#./monitor_tomcat.sh

#nagios监控的各种状态码
STATE_OK=0
STATE_WARNING=1
STATE_CRITICAL=2
STATE_UNKNOWN=3

#注意此处的grep -v sh命令,用于除去shell脚本执行的本身的进程
tomcat_process=`ps aux |grep tomcat |grep -v grep |grep -v sh |wc -l`

#条件判断
#当tomcat进程为0时则告警，其他正常
if [[ ${tomcat_process} -ge 1 ]];then
    echo "OK - tomcat_process=$tomcat_process |tomcat_process=$tomcat_process "
    exit 0
else
    echo "CRITICAL - tomcat_process=$tomcat_process |tomcat_process=$tomcat_process "
    exit 2	
fi
