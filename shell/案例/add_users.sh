#!/usr/bin/env bash
#########################################
# Auth: Alnk
# Date: 20191115
# QQ: 1029612787
# Version: v0.1.0
# Info: 批量添加用户,且密码均为123456
#########################################

#定义密码
user_pass="123456"

#添加用户
for i in {1..10};do
    username=user${i}
    useradd ${username}
    echo "${user_pass}" |passwd --stdin ${username} >/dev/null
done

echo "finish!"
