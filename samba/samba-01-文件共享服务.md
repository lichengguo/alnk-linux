#### 服务搭建

> ```
> FTP协议本质是传输文件，而非共享文件
> 
> SMB协议是为了解决局域网内的文件或打印机等资源共享的问题
> samba主要是为了实现linux系统和windows系统之间的文件共享工作
> samba服务已经成为这两个系统之间共享文件的最佳选择
> ```
>
> ```
> 1.安装：
> yum install samba -y
> ```
>
> ```
> 2.配置文件 /etc/samba/smb.conf
> 本次实验配置文件如下
> [global]
> workgroup = MYGROUP
> server string = Samba Server Version %v
> log file = /var/log/samba/log.%m
> max log size = 50
> security = user
> passdb backend = tdbsam
> load printers = yes
> cups options = raw
> [xiaokeai]
> comment = Do not arbitrarily modify the database file
> path = /home/database
> public = no
> writable = yes
> ```
>
> ![1733486564669](images/1733486564669.png) 
>
> ```
> 配置文件详解：
> samba服务程序配置文件与apache有点相似，包括了全局配置参数和区域配置参数
> ```
>
> ![1733486610629](images/1733486610629.png)  
>
> ```
> 3.配置共享资源
> 在centos7中，samba默认使用的是用户口令认证模式(user)，这种模式只有建立账户信息数据库之后才能使用用户口令认证模式。
> 注意：samba服务程序的数据库要求账户必须在系统已经存在。
> pebddit 命令用于管理smb服务程序的账户信息数据库
> pdbedit -a -u lichengguo    会提示输入密码，密码可以和系统登录密码不一样，
> 系统登录账号：lichengguo/guo@.ck21
> samba共享账号密码：lichengguo/smb123
> 
> 创建共享目录：
> mkdir /home/database
> chown -R lichengguo:lichengguo /home/database
> 如果selinux打开，则需要关闭
> ```
>
> ```
> 4.启动samba服务程序，设置开机启动
> systemctl restart smb
> systemctl enable smb
> ```
>
> ```
> 5.结果如下
> 如果有错误或者看不到共享文件，请注意selinux和防火墙的设置
> ```
>
> ![1733486657147](images/1733486657147.png)  
>
> ```
> 6.如果创建smb共享用户时，出现Failed to add entry for user 错误，解决办法如下
> ```
>
> ![1733486685980](images/1733486685980.png)  



#### linux挂载samba共享文件

> ```
> linux客户端配置如下
> 
> 1.在客户端安装支持文件共享服务的软件包
> yum install cifs-utils
> ```
>
> ```
> 2.创建认证文件，注意此处的password 是samba共享文件的密码，而不是系统账号的密码。不然会出现权限错误
> ```
>
> ![1733486756499](images/1733486756499.png)  
>
> ```
> vim auth.smb
> ```
>
> ![1733486775618](images/1733486775618.png)  
>
> ```
> 3.创建挂载目录，并且写入 /etc/fstab 表开机挂载
> mkdir /mnt/database
> vim /etc/fstab 末尾添加一行
> //192.168.21.128/database-test	/mnt/database	cifs	credentials=/root/auth.smb	0	0
> ```
>
> ![1733486801485](images/1733486801485.png) 
>
> ```
> 4.挂载
> mount -a
> ```
>
> ![1733486821372](images/1733486821372.png) 
>
> ```
> 5.测试
> ```
>
> ![1733486840539](images/1733486840539.png)  



#### pdbedit管理smb账户

> ```
> 使用pdbedit命令来建立Samba账户并由其pdbedit管理
> pdbedit -a username：新建Samba账户
> pdbedit -x username：删除Samba账户
> pdbedit -L：列出Samba用户列表，读取passdb.tdb数据库文件
> pdbedit -Lv：列出Samba用户列表的详细信息
> pdbedit -c “[D]” –u username：暂停该Samba用户的账号
> pdbedit -c “[]” –u username：恢复该Samba用户的账号
> ```



























