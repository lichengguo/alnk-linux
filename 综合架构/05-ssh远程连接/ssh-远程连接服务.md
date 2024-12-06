### 远程管理服务概念介绍

> ```
> SSH			
> 安全的远程连接	
> 数据信息是加密的	
> 22	
> SSH服务默认可以root远程连接				
> 系统远程连接
> 
> 
> TELNET		
> 不安全的远程连接		
> 数据信息是明文的	
> 23	
> telnet服务默认root不可以远程连接				
> 网络设备远程连接
> ```



### ssh普通密码远程登录服务器的原理

> ![1733476378504](images/1733476378504.png)  



### ssh服务数据通信为什么是安全的

> ```
> 抓包证明：
> telnet远程服务不安全
> 安装telnet服务 yum install -y telnet-server
> [root@backup scripts]# systemctl start telnet.socket 
> [root@backup scripts]# netstat -antp|grep 23
> tcp        0      0 10.0.0.41:42484         119.147.111.231:80      TIME_WAIT   -                   
> tcp        0      0 10.0.0.41:42486         119.147.111.231:80      TIME_WAIT   -                   
> tcp6       0      0 :::23                   :::*                    LISTEN      1/systemd           
> 
> xshell新建窗口，telnet连接远程服务器
> [C:\~]$ telnet 10.0.0.41
> Connecting to 10.0.0.41:23...
> Connection established.
> To escape to local shell, press 'Ctrl+Alt+]'.
> 
> Kernel 3.10.0-957.el7.x86_64 on an x86_64
> backup login: oldboy
> Password: 
> Last login: Mon Oct 14 15:15:33 on pts/0
> 
> 抓包软件：Wireshark VMnet8网卡
> 可以看出telnet是明文的  
> ```
>
> ![1733476435352](images/1733476435352.png)  
>
> ```
> 补充：什么是shell？
> 1.每连接登录到一个linux系统中，就是一个shell
> 2.可以一个linux系统有多个会话连接，每一个会话都是一个shell
> 3.系统用户可以实现相互转换，每转化一个用户就是一个shell
> 
> shell特点说明：
> 1.一般命令行临时配置的信息，只会影响当前的shell
> 2.命令配置的信息如果想生效，需要切换shell			
> 
> eg：修改主机名
> ```



### SSH服务连接工作原理（数据加密）

> ![1733476482047](images/1733476482047.png)  
>
> ```
> 私钥：钥匙
> 公钥：锁头
> 第一个步骤：客户端				  执行远程连接命令
> 第二个步骤：客户端	服务端			建立三次握手过程
> 第三个步骤：服务端				  让客户端进行确认是否接受服务端公钥信息
> 第四个步骤：客户端				  进行公钥确认，接收到公钥信息
> 第五个步骤：服务端				  让客户端确认用户密码登录信息
> 第六个步骤：客户端				  进行密码信息确认
> 第七个步骤：客户端	服务端			远程连接建立成功
> 
> 私钥和公钥作用：
> 1.利用私钥和公钥对数据信息进行加密处理
> 2.利用公钥和私钥进行用户身份认证
> 
> 基于密码的方式远程连接：公钥和私钥只能完成数据加密过程
> 基于秘钥的方式远程连接：公钥和私钥可以完成身份认证过程
> ```



### SSH实现基于秘钥连接的部署步骤

> ```
> 准备工作：
> 准备好一台管理主机 172.16.1.61
> 
> 第一个历程：管理端创建密钥对信息
> [root@m01 ~]# ssh-keygen -t dsa
> Generating public/private dsa key pair.
> Enter file in which to save the key (/root/.ssh/id_dsa): 		---回车
> Enter passphrase (empty for no passphrase): 			---秘钥文件密码，一般默认不设置即可
> Enter same passphrase again: 						---回车
> Your identification has been saved in /root/.ssh/id_dsa.
> Your public key has been saved in /root/.ssh/id_dsa.pub.
> 
> 
> 第二个历程：管理端需要将公钥进行分发
> [root@m01 ~]# ssh-copy-id -i /root/.ssh/id_dsa.pub root@172.16.1.41
> 公钥接收服务器将公钥存储在  --接受服务器
> [root@backup scripts]# ll /root/.ssh/authorized_keys 
> -rw------- 1 root root 598 Oct 16 17:00 /root/.ssh/authorized_keys
> 
> 
> 
> 第三个历程：进行远程连接测试，直接就可以连接了
> [root@m01 ~]# ssh 172.16.1.41
> Last login: Wed Oct 16 15:46:09 2019 from 10.0.0.1
> [root@backup ~]# ifconfig 
> eth0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
> inet 10.0.0.41  netmask 255.255.255.0  broadcast 10.0.0.255
> inet6 fe80::20c:29ff:fe13:4b98  prefixlen 64  scopeid 0x20<link>
> ether 00:0c:29:13:4b:98  txqueuelen 1000  (Ethernet)
> RX packets 1737  bytes 220436 (215.2 KiB)
> RX errors 0  dropped 0  overruns 0  frame 0
> TX packets 1455  bytes 178488 (174.3 KiB)
> TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
> ```



### 如何不用交互输入密码信息，进行远程连接分发公钥

> ```
> 第一个步骤：下载安装软件
> [root@m01 ~]# yum install -y sshpass
> 
> 
> 第二个步骤：实现免交互方式分发公钥命令
> [root@m01 ~]# sshpass -predhat ssh-copy-id -i /root/.ssh/id_dsa.pub root@172.16.1.41
> 
> 01.解决需要输入yes的问题		
> [root@m01 ~]# >~/.ssh/known_hosts 
> [root@m01 ~]# ssh-copy-id -i /root/.ssh/id_dsa.pub root@172.16.1.41 "-o StrictHostKeyChecking=no"
> 
> 02.解决端口号发生变化
> [root@m01 ~]# ssh-copy-id -i /root/.ssh/id_dsa.pub root@172.16.1.41 -p 端口号 "-o StrictHostKeyChecking=no"
> ```
>
> `分发公钥管理脚本`
>
> ![1733476596494](images/1733476596494.png)  
>
> `分发公钥检查脚本（批量管理脚本） --- 串行批量管理`
>
> ![1733476620527](images/1733476620527.png)  



### SSH服务的配置文件

> ```
> /etc/ssh/sshd_config
> #Port 22							--端口号
> #ListenAddress 0.0.0.0				--监听地址
> #PermitEmptyPasswords no			--是否允许远程用户使用空密码的直接连接，默认是否
> #PermitRootLogin yes				--是否允许root用户远程登录，默认是yes。为了安全起见，应该禁止root用户直接远程连接
> #GSSAPIAuthentication yes			--是否开启GSSAPI认证功能，默认开启。可以禁用，提高连接速度
> #UseDNS no							--是否开启反向DNS解析功能。可以关闭，提高连接速度
> #PasswordAuthentication yes			--开启密码验证	
> #PubkeyAuthentication yes			--开启秘钥验证
> #AuthorizedKeysFile     .ssh/authorized_keys	--秘钥存放文件
> ```



### SSH远程服务防范入侵的案例

> ```
> 1.用秘钥登录，不用密码登录
> 2.防火墙封闭SSH，指定源IP限制；开启ssh只监听本地内网IP
> 3.尽量不给服务器外网IP
> 4.最小化（软件安装-授权）
> 站点目录
> 5.给系统的重要文件或命令做一个指纹
> md5 /ets/passwd	监控
> 6.给他锁上 chattr +i
> 
> 
> SSH相关的命令总结
> ssh-keygen
> ssh-copy-id
> sshpass
> ssh
> scp
> sftp 172.16.1.41
> ls			--查看远程ftp服务器信息
> cd			--切换远程ftp服务器的目录
> lls			--查看本地ftp客户端的信息
> lcd			--切换本地ftp客户端的目录
> get			--下载信息
> put			--上传信息
> help			--查看帮助
> bye			--退出ftp的连接
> 
> ```
>
> 