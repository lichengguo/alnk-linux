#### 一键部署rsync服务脚本

> ```shell
> #!/bin/bash
> 
> # Auth: Alnk
> # date: 20191021
> # qq: 1029612787
> # version: v0.1.0
> # 一键安装rsync服务端 适用于centos7.x系统
> 
> # 获取脚本存放的目录
> SCRIPT_PATH=`cd $(dirname $0);pwd`
> 
> # 服务端设置账号密码
> user="rsync_bakcup"
> pass="123456"
> 
> # 1 下载安装软件
> yum install -y rsync &>/dev/null
> 
> # 2 配置文件 默认与脚本同级目录
> if [ -f "$SCRIPT_PATH/rsyncd.conf" ]; then
>     if [ -f "/etc/rsyncd.conf" ]; then
>         cp -a /etc/rsyncd.conf /etc/rsyncd.conf.`date +%s`
>     fi
>     cp -a $SCRIPT_PATH/rsyncd.conf /etc/
> else
>     echo -e "ERROR:配置文件没有放在脚本同级目录\n脚本退出"
>     exit 
> fi
> 
> # 3 创建rsync服务的虚拟用户
> if [ `grep rsync /etc/passwd|wc -l` -ne 0 ]; then
>     echo -e "ERROR:rsync用户已经存在\n脚本退出"
>     exit 
> else
>     useradd rsync -M -s /sbin/nologin
> fi
> 
> # 4 创建备份服务器认证密码文件
> if [ -f "/etc/rsync.password" ]; then
>     cp /etc/rsync.password /etc/rsync.password.bak.`date +%s`
> fi
> echo "rsync_backup:oldboy123" >/etc/rsync.password
> chmod 600 /etc/rsync.password
> 
> # 5 创建备份目录并修改属主信息
> dir_back=`awk -F "= " '/path/ {print $2}' rsyncd.conf`
> mkdir -p $dir_back
> chown rsync.rsync $dir_back
> 
> # 6 启动服务 并且开机启动
> systemctl start rsyncd
> systemctl enable rsyncd
> 
> # 7 打印服务状态
> ps -ef|grep  rsync|grep -v grep 
> ```



#### rsync守护进程服务端配置

##### 第一个历程: 下载安装软件

> ```
> rpm -qa|grep rsync
> yum install -y rsync 
> ```

##### 第二个历程: 编写配置文件

> ```
> vim /etc/rsyncd.conf 
> uid = rsync       --- 指定管理备份目录的用户  
> gid = rsync       --- 指定管理备份目录的用户组
> port = 873        --- 定义rsync备份服务的网络端口号
> fake super = yes  --- 将rsync虚拟用户伪装成为一个超级管理员用户 
> use chroot = no   --- 和安全相关的配置
> max connections = 200  --- 最大连接数  同时只能有200个客户端连接到备份服务器
> timeout = 300          --- 超时时间(单位秒)
> pid file = /var/run/rsyncd.pid   --- 记录进程号码信息 1.让程序快速停止进程 2. 判断一个服务是否正在运行
> lock file = /var/run/rsync.lock  --- 锁文件
> log file = /var/log/rsyncd.log   --- rsync服务的日志文件 用于排错分析问题
> ignore errors                    --- 忽略传输中的简单错误
> read only = false                --- 指定备份目录是可读可写
> list = false                     --- 使客户端可以查看服务端的模块信息
> hosts allow = 172.16.1.0/24      --- 允许传输备份数据的主机(白名单)
> hosts deny = 0.0.0.0/32          --- 禁止传输备份数据的主机(黑名单)
> auth users = rsync_backup        --- 指定认证用户 
> secrets file = /etc/rsync.password   --- 指定认证用户密码文件 用户名称:密码信息
> [backup]                         --- 模块信息
> comment = "backup dir by oldboy"  
> path = /backup                   --- 模块中配置参数 指定备份目录
> ```

##### 第三个历程: 创建rsync服务的虚拟用户

> ```
> useradd rsync -M -s /sbin/nologin
> ```

##### 第四个历程: 创建备份服务认证密码文件

> ```
> echo "rsync_backup:oldboy123" >/etc/rsync.password
> chmod 600 /etc/rsync.password
> ```

##### 第五个历程: 创建备份目录并修改属主属组信息

> ```
> mkdir /backup
> chown rsync.rsync /backup/
> ```

##### 第六个历程: 启动备份服务

> ```
> systemctl start rsyncd
> systemctl enable rsyncd
> systemctl status rsyncd
> ```



#### rsync守护进程客户端配置

##### 第一个历程: 创建一个密码文件

> ```
> echo "oldboy123" >/etc/rsync.password
> chmod 600 /etc/rsync.password
> ```

##### 第二个历程: 进行免交互传输数据测试

> ```
> rsync -avz /etc/hosts rsync_backup@172.16.1.41::backup --password-file=/etc/rsync.password
> ```



#### rsync命令参数详细说明

> ```
> -v, --verbose     显示详细的传输信息
> -a, --archive     命令的归档参数 包含: rtopgDl
> -r, --recursive   递归参数
> -t, --times       保持文件属性信息时间信息不变(修改时间)
> -o, --owner       保持文件属主信息不变
> -g, --group       保持文件属组信息不变
> PS: 如何让-o和-g参数生效,需要将配置文件uid和gid改为root,需要将 fake super参数进行注释
> -p, --perms       保持文件权限信息不变
> -D,               保持设备文件信息不变
> -l, --links       保持链接文件属性不变
> -L,               保持链接文件数据信息不变
> -P,               显示数据传输的进度信息
> --exclude=PATTERN   排除指定数据不被传输
> --exclude-from=file 排除指定数据不被传输(批量排除)
> --bwlimit=RATE    显示传输的速率  100Mb/8=12.5MB
> 企业案例:    马路(带宽-半)   人人网地方 
> --delete          无差异同步参数(慎用)
> 我有的你也有,我没有的你也不能有
> ```



#### 守护进程服务企业应用

> ```
> a. 守护进程多模块功能配置
> sa     sa_data.txt
> dev    dev_data.txt
> dba    dba_data.txt
> 
> 配置文件rsyncd.conf添加模块
> [backup]
> comment = "backup dir by oldboy"
> path = /backup
> [dba]
> comment = "backup dir by oldboy"
> path = /dba
> [devdata]
> comment = "backup dir by oldboy"
> path = /devdata
> 
> mkdir /dba
> mkdir /devdata
> chown rsync.rsync /dba/
> chown rsync.rsync /devdata/
> systemctl restart rsyncd
> 
> 向devdata模块推送备份数据
> rsync -avz /root/oldboy/ --exclude=a/a1.txt  rsync_backup@172.16.1.41::devdata --password-file=/etc/rsync.password
> ```
>
> `rsyncd.conf详细配置`
>
> ```
> # /etc/rsyncd: configuration file for rsync daemon mode
> 
> # See rsyncd.conf man page for more options.
> 
> # configuration example:
> 
> # uid = nobody
> # gid = nobody
> # use chroot = yes
> # max connections = 4
> # pid file = /var/run/rsyncd.pid
> # exclude = lost+found/
> # transfer logging = yes
> # timeout = 900
> # ignore nonreadable = yes
> # dont compress   = *.gz *.tgz *.zip *.z *.Z *.rpm *.deb *.bz2
> 
> # [ftp]
> #        path = /home/ftp
> #        comment = ftp export area
> 
> uid = rsync
> gid = rsync
> port = 873
> fake super = yes
> use chroot = no
> max connections = 200
> timeout = 300
> pid file = /var/run/rsyncd.pid
> lock file = /var/run/rsync.lock
> log file = /var/log/rsyncd.log
> ignore errors
> read only = false
> list = false
> hosts allow = 172.16.1.0/24
> hosts deny = 0.0.0.0/32
> auth users = rsync_backup
> secrets file = /etc/rsync.password
> 
> [backup]
> comment = "backup dir by oldboy"
> path = /backup
> 
> [dba]
> comment = "backup dir by oldboy"
> path = /dba
> 
> [devdata]
> comment = "backup dir by oldboy"
> path = /devdata
> ```
>
> ```
> b. 守护进程的排除功能实践
> 准备环境:
> [root@nfs01 /]# mkdir -p /oldboy
> [root@nfs01 /]# mkdir -p /oldboy/{a..c}
> [root@nfs01 /]# touch /oldboy/{a..c}/{1..3}.txt
> [root@nfs01 /]# tree /oldboy
> /oldboy
> ├── 01.txt
> ├── 02.txt
> ├── a
> │?? ├── 1.txt
> │?? ├── 2.txt
> │?? └── 3.txt
> ├── b
> │?? ├── 1.txt
> │?? ├── 2.txt
> │?? └── 3.txt
> └── c
> ├── 1.txt
> ├── 2.txt
> └── 3.txt
> ```
>
> ```
> 需求01: 将/oldboy目录下面 a目录数据全部备份 b目录不要备份1.txt文件 c整个目录不要做备份
> --exclude=PATTERN
> 绝对路径方式:
> [root@nfs01 /]# rsync -avz /oldboy --exclude=/oldboy/b/1.txt --exclude=/oldboy/c/ rsync_backup@172.16.1.41::backup --password-file=/etc/rsync.password 
> 相对路径方式:
> [root@nfs01 /]# rsync -avz /oldboy --exclude=b/1.txt --exclude=c/ rsync_backup@172.16.1.41::backup --password-file=/etc/rsync.password
> 
> 
> 需求02: 将/oldboy目录下面 a目录数据全部备份 b目录不要备份1.txt文件 c整个目录1.txt 3.txt文件不要备份
> --exclude-from=file  --- 批量排除 
> 第一个历程: 编辑好一个排除文件
> [root@nfs01 /]# cat /oldboy/exclude.txt 
> b/1.txt
> c/1.txt
> c/3.txt
> exclude.txt
> 
> 第二个历程: 实现批量排除功能
> [root@nfs01 /]# rsync -avz /oldboy --exclude-from=/oldboy/exclude.txt rsync_backup@172.16.1.41::backup --password-file=/etc/rsync.password 
> ```
>
> ```
> c. 守护进程来创建备份目录
> [root@nfs01 /]# rsync -avz /etc/hosts  rsync_backup@172.16.1.41::backup/10.0.0.31/ --password-file=/etc/rsync.password 
> PS: 客户端无法在服务端创建多级目录
> 
> 
> d. 守护进程的访问控制配置
> 守护进程白名单和黑名单功能
> PS: 建议只使用一种名单
> 
> 
> e. 守护进程的列表功能配置
> [root@nfs01 /]# rsync rsync_backup@172.16.1.41::
> backup         	"backup dir by oldboy"
> dba            	"backup dir by oldboy"
> dev            	"backup dir by oldboy"
> ```



