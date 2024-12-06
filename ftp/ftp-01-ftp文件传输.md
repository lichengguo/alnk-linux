#### ftp简介

> ```
> 文件传输协议ftp：为了在windows，linux，unix等等操作系统解决文件传输问题
> 
> 默认使用20、21号端口，其中端口20用于进行数据传输，端口21用于接受客户端发出的相关FTP命令参数
> 
> FTP文件传输服务确实可以让主机之间的文件传输变得简单方便，但是FTP协议的本质是传输文件，而非共享文件，因此要想通过客户端直接在服务器上修改文件内容还是一件比较麻烦的事情
> 
> vsftpd（非常安全的ftp守护进程）是一款运行在linux操作系统上的FTP服务程序
> 
> 安装方式：
> yum install vsftpd
> 
> 主配置文件：/etc/vsftpd/vsftpd.conf
> ```
>
> ![1733485504062](images/1733485504062.png)  
>
> ```
> vsftpd服务有三种模式：
> 1.匿名开放模式：最不安全的认证模式，任何人都可以无需密码验证直接登录到FTP服务器
> 
> 2.本地用户模式：通过linux系统本地账户密码信息进行认证的模式，比第一种方法安全点，但是如果账户被破解，那么可以登录FTP服务器，从而控制整台服务器
> 
> 3.虚拟用户模式：最安全的一种模，需要为FTP服务单独创建用户数据库文件，这个用户文件仅攻FTP服务程序认证使用。即使被破解也无法获取服务器登录信息
> ```



#### ftp匿名开放模式

> ```
> 1.安装好vsftpd服务以后，修改主配置文件
> vim /etc/vsftpd/vsftpd.conf
> 参数的解释不要写在参数设置后面，不然容易报错
> ```
>
> ![1733485597283](images/1733485597283.png)  
>
> ```
> 2.重启vsftpd服务，并且开机启动vsftpd服务
> systemctl start vsftpd.service
> systemctl enable vsftpd.service
> ```
>
> ```
> 3.测试
> 默认的访问目录是 /var/ftp 目录，注意需要更改权限。
> chown -R ftp:ftp /var/ftp/pub
> 如果登录FTP还是报错，注意selinux是否关闭
> ```
>
> ![1733485636635](images/1733485636635.png) 
>
> ```
> vsftpd.conf配置文件
> anonymous_enable=YES
> anon_umask=022
> anon_upload_enable=YES
> anon_mkdir_write_enable=YES
> anon_other_write_enable=YES
> local_enable=YES
> write_enable=YES
> local_umask=022
> dirmessage_enable=YES
> xferlog_enable=YES
> connect_from_port_20=YES
> xferlog_std_format=YES
> listen=NO
> listen_ipv6=YES
> pam_service_name=vsftpd
> userlist_enable=YES
> tcp_wrappers=YES
> ```



#### ftp本地用户模式

> ```
> 1.安装好vsftpd服务以后，修改主配置文件
> vim /etc/vsftpd/vsftpd.conf
> 参数的解释不要写在参数设置后面，不然容易报错
> ```
>
> ![1733485714748](images/1733485714748.png) 
>
> ```
> 2.重启vsftpd服务，并且开机启动vsftpd服务
> systemctl start vsftpd.service
> systemctl enable vsftpd.service
> ```
>
> ```
> 3.测试
> 注意这两个配置文件 /etc/vsftpd/ftpusers 和 /etc/vsftpd/user_list ，只要本地服务器用户名字在里面，默认的情况下是不允许进行 ftp 访问的。
> ```
>
> ![1733485759908](images/1733485759908.png)  
>
> ```
> 使用 lichengguo 这个本地服务器用户登录 ftp，登录成功以后，默认访问的是该用户的家目录
> ```
>
> ![1733485783690](images/1733485783690.png)  
>
> ```
> #本地用户模式
> anonymous_enable=NO
> local_enable=YES
> write_enable=YES
> local_umask=022
> dirmessage_enable=YES
> xferlog_enable=YES
> connect_from_port_20=YES
> xferlog_std_format=YES
> listen=NO
> listen_ipv6=YES
> pam_service_name=vsftpd
> userlist_enable=YES
> tcp_wrappers=YES
> ```



#### ftp虚拟用户模式

> ```
> 虚拟用户模式是三种模式中最安全的一种认证模式，所以比其他2种模式配置更加复杂
> 
> 1.创建 ftp 认证的数据库文件，其中奇数行为账号，偶数行为密码
> 明文信息不安全，也不符合让 vsftpd 服务程序直接加载的格式使用如下方法进行加密
> ```
>
> ![1733485847163](images/1733485847163.png)  
>
> ![1733485860770](images/1733485860770.png)  
>
> ```
> 2.创建 vsftpd服务程序 用于存储文件的目录以及创建虚拟用户映射的系统本地用户。
> FTP 服务用于存储文件的目录是指：当虚拟用户登陆后所访问的默认位置。
> 由于linux系统所有文件都有所有者，所属组等属性，当虚拟账户zhangshan新建了一个文件，系统却找不到张三这个账号就会出现问题。
> ```
>
> ![1733485881187](images/1733485881187.png)  
>
> ```
> 3.建立用于支持虚拟用户的 PAM 文件
> PAM(可插拔认证模块)是一种认证机制，可以让系统管理员灵活调整服务程序的不同认证方式。
> 新建一个用于虚拟用户认证的PAM文件vsftpd.vu ，其中 PAM 文件内的 "db=" 参数为使用 db_load 命令生成的账户密码数据库文件的路径，但是不用写数据库文件的后缀。
> ```
>
> ![1733485900786](images/1733485900786.png) 
>
> ```
> 4.在主配置文件中通过 pam_service_name 参数将PAM认证的文件名称修改为 vsftpd.vu
> 例如：在vsftpd的主配置文件中默认就带有 pam_service_name=vsftpd 参数，表示登录 FTP 服务器时是根据 /etc/pam.d/vsftpd 文件进行安全认证的。
> 现在修改为上述的 PAM 认证文件
> vim /etc/vsftpd/vsftpd.conf
> ```
>
> ![1733485923044](images/1733485923044.png) 
>
> ```
> 5.为虚拟用户设置不同的权限。
> zhangsan允许上传，创建，删除，查看，修改文件
> lisi允许查看
> 
> 然后再次修改vsftpd主配置文件(/etc/vsftpd/vsftpd.conf)
> 在主配置文件最后添加这行
> ```
>
> ![1733485961266](images/1733485961266.png)  
>
> ![1733485971290](images/1733485971290.png)  
>
> ```
> 6.重启vsftpd服务，然后测试即可。注意默认登录的目录为 /var/ftproot
> ```
>
> ```
> 7.配置文件
> ```
>
> ```
> #本地用户模式
> anonymous_enable=NO
> local_enable=YES
> write_enable=YES
> local_umask=022
> dirmessage_enable=YES
> xferlog_enable=YES
> connect_from_port_20=YES
> xferlog_std_format=YES
> listen=NO
> listen_ipv6=YES
> pam_service_name=vsftpd
> userlist_enable=YES
> tcp_wrappers=YES
> ```



#### tftp简单的文件传输协议

> ```
> 简单的文件传输协议（TFTP），基于UDP协议在客户端和服务器之间传输文件，不需要权限验证，系统开销比较小。默认端口是69
> ```
>
> ```
> 1.安装TFTP服务端和客户端
> ```
>
> ![1733486082802](images/1733486082802.png)  
>
> ```
> 2.安装xinetd管理服务。如果该服务已经安装则不需要此步骤
> ```
>
> ![1733486101091](images/1733486101091.png)  
>
> ```
> 3.修改xinetd服务配置文件
> 把禁用改为no
> ```
>
> ![1733486120468](images/1733486120468.png)  
>
> ```
> 4.重启xinetd服务
> ```
>
> ```
> 5.测试
> TFTP默认的根目录为：/var/lib/tftpboot 
> ```
>
> ![1733486144122](images/1733486144122.png)  
>
> ```
> 6.tftp一些相关命令
> ```
>
> ![1733486162306](images/1733486162306.png)  



























