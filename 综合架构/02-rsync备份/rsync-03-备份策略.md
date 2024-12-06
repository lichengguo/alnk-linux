#### 备份客户端要完成的工作

> ```
> 把需要备份的数据压缩打包
> mkdir -p /backup/10.0.0.31/
> cd /
> tar zchf /backup/system_backup_$(date +%F_week%w).tar.gz ./var/spool/cron/root ./etc/rc.local ./server/scripts ./etc/sysconfig/iptables
> tar zchf /backup/www_backup_$(date +%F_week%w).tar.gz  ./var/html/www
> tar zchf /backup/www_log_backup_$(date +%F_week%w).tar.gz  ./app/logs
> 
> 查找7天以前的数据，并且删除
> find /backup -type f -mtime +7|xargs rm 
> 
> 查找修改时间在1天内的文件，生成md5校验
> find /backup/ -type f -mtime -1 ! -name "finger*"|xargs md5sum >/backup/10.0.0.31/finger.txt
> 
> rsync -avz /backup/ rsync_backup@172.16.1.41::backup --password-file=/etc/rsync.password
> 
> 补充: 
> 01. tar命令用法
> -h, --dereference          follow symlinks; archive and dump the files they point to
> 将链接文件所指向的原文件进行保存备份
> ```



#### 备份服务端要完成的工作

> ```
> mkdir -p /backup
> find /backup/ -type f -mtime +180 ! -name "*week1.tar.gz"
> find /backup/ -type f -name "finger.txt"|xargs md5sum -c >/tmp/check.txt
> mail -s "邮件测试" 330882721@qq.com </tmp/check.txt
> 
> 补充说明:
> 01. 保留周一数据的方法
> a 在数据名称信息上加上周的信息
> find /backup/ -type f -mtime +180 ! -name "*week1.tar.gz"
> 
> b 在服务端进行检查,将每周一传输的数据进行单独保存
> ```



#### 如何验证数据完整性

> ```
> 利用md5算法进行验证数据完整性
> # md5sum -c 指纹文件命令执行原理
> # 第一个历程: 打开一个指纹文件,将信息记录到缓存中
> # 第二个历程: 根据指纹文件的路径信息,生成md5数值信息
> # 第三个历程: 将新生成md5数值和原有指纹文件中的数值进行比较
> # 第四个历程: 如果相同显示结果为ok,如果不同显示failed
> ```



#### 如何实现发送邮件

> ```
> a 配置163企业邮箱
> 
> b 编写linux服务邮件相关配置文件
> vim /etc/mail.rc
> set from=13142209450@163.com smtp=smtp.163.com    		     
> set smtp-auth-user=13142209450@163.com smtp-auth-password=RCQANVKOEHCDTOSQ smtp-auth=login
> systemctl restart postfix.service
> 
> c 发送邮件测试
> echo "邮件发送测试"|mail -s "邮件测试" 1029612787@qq.com
> mail -s "邮件测试" 1029612787@qq.com </etc/hosts 
> ```
>
> ![1733332426519](images/1733332426519.png)  



#### 实现自动完成全网数据备份(定时任务)

> ```
> 客户端定时任务:
> crontab -e 
> # backup data
> 0 0 * * *  /bin/sh /server/scripts/backup.sh &>/dev/null
> 
> 服务端定时任务
> # check backup data
> 0 5 * * *  /bin/sh /server/scripts/backup_server.sh &>/dev/null
> ```



#### 脚本

> `nfs01服务器的脚本`
>
> ```
> #!/bin/bash
> 
> # Auth: alnk
> # date: 20191015
> # qq:   1029612787
> # version: v0.1.0
> 
> # 定义变量
> backup_dir="/backup"
> ip_info=`hostname -i`
> 
> # 创建临时存储数据目录
> if [ ! -d "$backup_dir/$ip_info/" ]; then
>     mkdir -p $backup_dir/$ip_info/
> fi
> 
> # 打包重要数据
> cd /
> tar -czhf $backup_dir/$ip_info/system_backup`date +%F_week%w`.tar.gz /var/spool/cron/root /etc/rc.local /server/scripts/ /etc/sysconfig/iptables
> 
> # 删除7天以前数据
> find $backup_dir/$ip_info/ -type f -mtime +7|xargs rm &>/dev/null
> 
> # 生成md5指纹
> find $backup_dir/$ip_info/ -type f -mtime -1 ! -name "finger.txt"|xargs md5sum >$backup_dir/$ip_info/finger.txt
> 
> # 把备份数据推送到备份服务器
> rsync -az $backup_dir/$ip_info rsync_backup@172.16.1.41::backup --password-file=/etc/rsync.password
> 
> 
> ```
>
>  
>
> `web01服务器脚本`
>
> ```
> #!/bin/bash
> 
> # Auth: alnk
> # date: 20191015
> # qq:   1029612787
> # version: v0.1.0
> 
> # 定义变量
> backup_dir="/backup"
> ip_info=`hostname -i`
> 
> # 创建临时存储数据目录
> if [ ! -d "$backup_dir/$ip_info/" ]; then
>     mkdir -p $backup_dir/$ip_info/
> fi
> 
> # 打包重要数据
> cd /
> tar -czhf $backup_dir/$ip_info/system_backup`date +%F_week%w`.tar.gz /var/spool/cron/root /etc/rc.local /server/scripts/ /etc/sysconfig/iptables
> tar -czhf $backup_dir/$ip_info/system_backup_www`date +%F_week%w`.tar.gz /var/html/www/
> tar -czhf $backup_dir/$ip_info/system_backup_log`date +%F_week%w`.tar.gz /app/logs/
> 
> # 删除7天以前数据
> find $backup_dir/$ip_info/ -type f -mtime +7|xargs rm &>/dev/null
> 
> # 生成md5指纹
> find $backup_dir/$ip_info/ -type f -mtime -1 ! -name "finger.txt"|xargs md5sum >$backup_dir/$ip_info/finger.txt
> 
> # 把备份数据推送到备份服务器
> rsync -az $backup_dir/$ip_info rsync_backup@172.16.1.41::backup --password-file=/etc/rsync.password
> ```
>
>  
>
> `backup服务器脚本`
>
> ```
> #!/bin/bash
> 
> # Auth: alnk
> # date: 20191015
> # qq:   1029612787
> # version: v0.1.0
> 
> # 删除180天以前的数据，但是保留所有周一的数据
> find /backup/ -type f -mtime +180 ! -name "*week1.tar.gz"|xargs rm &>/dev/null
> 
> # 数据完整性验证 md5
> find /backup/ -type f -name "finger.txt"|xargs md5sum -c >/tmp/check.txt
> 
> # 发送邮件给运维
> mail -s "数据备份监控 $(date +%F)" lichengguo@joyany.com </tmp/check.txt
> ```