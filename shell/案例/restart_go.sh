#!/usr/bin/env bash
#########################################
# Auth: Alnk
# Date: 20201125
# QQ: 1029612787
# Version: v0.0.1
# Info: 当Go的执行文件有改动时，重启服务
#########################################
# 进入目录
cd /data/yiihua_ops_go

# 声明变量
# 执行文件
GOEXEC="yiihua_ops_go-Linux"
# 临时文件
tmpFile=".time.txt"

# 执行文件不存在，直接退出
if [ ! -f ${GOEXEC} ];then
    exit 1
fi

# 获取文件的修改时间
modTime=`stat ./${GOEXEC} | awk 'NR==6 {print $1,$2}'`

# 第一次运行脚本
if [ ! -f ${tmpFile} ];then
    echo ${modTime} >${tmpFile}
fi

# 文件中保存的上一次修改时间
oldTime=`cat ${tmpFile}`

#
# 如果两次时间不一致，重启
if [[ ${modTime} != ${oldTime} ]];then
    kill -9 `ps -ef|grep ./${GOEXEC}|grep -v grep|awk '{print $2}'`
    sleep 2
    nohup ./${GOEXEC} &
    echo ${modTime} >${tmpFile}
fi
