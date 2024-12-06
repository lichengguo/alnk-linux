### ansible批量管理服务介绍

> ```
> 可以参考这个文档：http://www.ansible.com.cn/index.html
> 
> 概述
> 1.是基于python语言开发的自动化软件工具
> 2.是基于ssh远程管理服务实现远程主机批量管理
> 	
> 意义
> 1.提高工作的效率
> 2.提高工作的准确度
> 3.减少维护成本
> 4.减少重复工作
> 	
> 服务功能
> 1.可以实现批量系统操作配置
> 2.可以实现批量软件服务部署
> 3.可以实现批量文件数据分发
> 4.可以实现批量系统信息收集
> 	
> 服务特点
> 1.管理端不需要启动服务程序
> 2.管理端不需要编写配置文件
> 3.受控端不需要安装软件程序
> 4.受控端不需要启动服务程序
> 5.服务程序管理操作模块众多
> 6.利用剧本编写来实现自动化
> ```
>
> ansible架构图
>
> ![1733310124889](images/1733310124889.png)  



### ansible批量管理服务部署

> ```
> 管理端服务器
> 		
> 第一个历程	安装部署软件
> yum install -y ansible
> /etc/ansible
> /etc/ansible/ansible.cfg	--服务配置文件
> /etc/ansible/hosts			--主机清单文件
> /etc/ansible/roles			--角色目录
> 			
> 第二个历程	需要编写主机清单文件（/etc/ansible/hosts）
> vim /etc/ansible/hosts
> # 配置文件末尾追加
> # 定义可以管理的主机信息	注意这里需要配置好密钥，可以用密钥登录的服务器才能被管理
> 172.16.1.41
> 172.16.1.31
> 172.16.1.7
> 		
> 第三个历程	测试是否可以管理多个主机
> [root@m01 ~]# ansible all -a "hostname"
> 172.16.1.31 | CHANGED | rc=0 >>
> nfs01
> 
> 172.16.1.41 | CHANGED | rc=0 >>
> backup
> 
> 172.16.1.7 | CHANGED | rc=0 >>
> web01
> ```



### ansible服务架构信息

> ```
> 1.主机清单配置
> 方式1	定义一个主机组（主机信息）
> [atlanta]
> host1
> host2
> 
> 
> 方式2	定义主机配置信息
> [atlanta]
> host1 http_port=80 maxRequestsPerChild=808
> host2 http_port=303 maxRequestsPerChild=909
> 实践配置
> 172.16.1.31 ansible_port=52113 ansible_user=oldboy ansible_ssh_pass=123456
> 常见的主机配置参数
> ansible_port		指定远程主机端口号信息
> ansible_user		指定以什么用户身份进行远程连接管理
> ansible_ssh_pass	指定远程连接用户的信息密码
> 	
>     
> 方式3	划分子组配置方式
> [usa:children]	定义一个主机组
> southeast		定义组里面细化的分组信息
> northeast
> southwest
> northwest
> 实践配置信息
> [oldboyall:children]
> oldboydb
> oldboyweb			
> [oldboydb]
> 172.16.1.31			
> [oldboyweb]
> 172.16.1.7
> 		
> 方式4	定义变量方式配置清单
> 1.软件模块信息（会python可以自己编写自定义模块，插件等）
> 2.基于秘钥连接主机（基于口令也可以）
> 3.主机需要关闭selinux服务，不然连接会报错
> 4.软件剧本功能
> ```



### ansible软件模块应用

> ```
> ansible官方网站: https://docs.ansible.com/
> 	
> 模块应用的语法格式
> ansible 主机名称/主机组名称/主机地址信息/all -m(指定应用的模块信息) 模块名称 -a(指定动作信息) "执行什么操作"
> ```



#### command（默认模块）

> ```
> command – Execute commands on targets
> 在一个远程主机上执行一个命令
> 		
> 命令简单的用法
> [root@m01 ~]# ansible 172.16.1.31 -m command -a "hostname"
> 172.16.1.31 | CHANGED | rc=0 >>
> nfs01
> 扩展应用
> 1 chdir 	在执行命令之前对目录进行切换
> [root@m01 ~]# ansible 172.16.1.31 -m command -a "chdir=/tmp touch oldboy.txt"
> 	
> 2 creates  如果一个文件存在，就不执行后面的操作
> [root@m01 ~]# ansible 172.16.1.31 -m command -a "creates=/tmp/hosts chdir=/tmp touch oldboy.txt"
> # 这条命令的意思是 如果远程主机/tmp目录下不存在hosts文件，则在/tmp目录下创建oldboy.txt，如果存在hosts文件，那么就跳过后面的操作
> 
> 3 removes  如果一个文件存在，就执行后面的操作 和第二点相反
> [root@m01 ~]# ansible 172.16.1.31 -m command -a "removes=/tmp/hosts chdir=/tmp touch oldboy.txt"
> 			
> 4 free_form(required)
> 使用command模块的时候，-a参数后面必须写上一个合法的linux命令信息
> 			
> 注意事项 有些符号无法识别，但是可以使用shell模块
> "<", ">", "|", ";" and "&"
> [root@m01 ~]# ansible 172.16.1.31 -m shell -a "cd /tmp/;pwd"
> ```



#### shell（万能模块）

> ```
> 在一个节点上执行操作
> 命令简单的用法
> [root@m01 ~]# ansible 172.16.1.31 -m shell -a "hostname"
> 
> 扩展应用
> 
> 1 chdir 	在执行命令之前对目录进行切换
> [root@m01 ~]# ansible 172.16.1.31 -m shell -a "chdir=/tmp touch oldboy.txt"
> 
> 2 creates  如果一个文件存在，就不执行后面的操作
> [root@m01 ~]# ansible 172.16.1.31 -m shell -a "creates=/tmp/hosts chdir=/tmp touch oldboy.txt"
> # 这条命令的意思是 如果远程主机/tmp目录下不存在hosts文件，则在/tmp目录下创建oldboy.txt，如果存在hosts文件，那么就跳过后面的操作
> 	
> 3 removes  如果一个文件存在，就执行后面的操作 和第二点相反
> [root@m01 ~]# ansible 172.16.1.31 -m shell -a "removes=/tmp/hosts chdir=/tmp touch oldboy.txt"
> 
> 4 free_form(required)
> 使用shell模块的时候，-a参数后面必须写上一个合法的linux命令信息
> 
> 5 
> [root@m01 ~]# ansible 172.16.1.31 -m shell -a "echo '123456' >/etc/hosts.bak"
> [root@m01 ~]# ansible 172.16.1.31 -m shell -a "grep 'lb01' /etc/hosts"
> ```



#### script模块

> ```
> 在远程节点运行一个本地的脚本，并返回结果
> 			
> 第一步 在本地编写shell脚本
> 第二步 执行命令
> [root@m01 ~]# ansible 172.16.1.31 -m script -a "/server/scripts/yum_htop.sh"
> 172.16.1.31 | CHANGED => {
>     "changed": true, 
>     "rc": 0, 
>     "stderr": "Shared connection to 172.16.1.31 closed.\r\n", 
>     "stderr_lines": [
>     "Shared connection to 172.16.1.31 closed."
> ], }
> 
> 说明 script模块参数功能和command模块一样
> ```



#### copy模块

> ```
> 将数据信息进行批量分发
> 基本用法
> [root@m01 ~]# ansible 172.16.1.31 -m copy -a "src=/etc/hosts dest=/etc/hosts_bak"
> 172.16.1.31 | CHANGED => {		--对哪台主机进行操作
> "ansible_facts": {
> "discovered_interpreter_python": "/usr/bin/python"
> }, 
> "changed": true, 				--是否对主机信息进行改变
> "checksum": "4fe93330a67ebc6aead89e9408b88b2eb6052406", --生成一个文件的校验码类似md5数值
> "dest": "/etc/hosts_bak", 		--目标路径信息
> "gid": 0, 						--显示复制后文件gid信息
> "group": "root", 				--显示复制后文件所属组信息
> "md5sum": "0e91dad6dc1a1b210963dbb5ca12adbc", 	--生成一个文件的校验码类似md5数值
> "mode": "0644", 				--显示复制后文件权限信息
> "owner": "root", 				--显示文件属主信息
> "size": 371, 					--显示文件大小信息
> "src": "/root/.ansible/tmp/ansible-tmp-1571281676.5-27971818419935/source", 
> "state": "file", 				--显示文件的类型信息
> "uid": 0						--显示复制后文件uid信息
> }
> 
> 补充说明	ansible软件输出颜色说明
> 1.绿色信息	查看主机信息/对主机未做改动
> 2.黄色信息	对主机数据信息做了修改
> 3.红色信息	命令执行出错
> 4.粉丝信息	警告信息
> 5.蓝色信息	显示ansible命令执行的过程
> 
> 
> 扩展用法
> 1.传送文件的时候，修改文件属性信息
> [root@m01 ~]# ansible 172.16.1.31 -m copy -a "src=/etc/hosts dest=/etc/hosts_bak1 owner=oldboy group=oldboy"
> [root@m01 ~]# ansible 172.16.1.31 -m copy -a "src=/etc/hosts dest=/etc/hosts_bak2 owner=oldboy group=oldboy mode=1777"
> 
> 
> 2.传送文件的时候，对远程服务器的文件进行备份
> [root@m01 ~]# ansible 172.16.1.31 -m copy -a "src=/etc/hosts dest=/etc/hosts_bak1 owner=oldboy group=oldboy backup=yes"
> 
> 
> 3.传输并直接编辑文件的信息
> [root@m01 ~]# ansible 172.16.1.31 -m copy -a "content="aaabbb" dest=/etc/hosts_bak3"
> 
> 
> 4.remote_src 默认为no
> 如果是no，src参数指定的文件信息，会在本地管理端服务器进行查找
> 如果是yes，src参数指定的文件信息，会在远程主机上查找
> 
> 会把管理端下/tmp/oldboy.txt 文件传输到远程被管理服务器
> [root@m01 tmp]# ansible 172.16.1.31 -m copy -a "src=/tmp/oldboy.txt dest=/oldboy"
> 
> 会把远程被管理的服务器下的/tmp/oldboy.txt文件复制到/oldboy目录下
> [root@m01 tmp]# ansible 172.16.1.31 -m copy -a "src=/tmp/oldboy.txt dest=/oldboy remote_src=yes"
> 
> 
> 5.复制目录
> [root@m01 tmp]# ansible 172.16.1.31 -m copy -a "src=/tmp/oldboy dest=/oldboy"
> PS:	src目录后面没有斜线，将目录本身以及目录下面的内容都进行远程传输赋值
> src目录后面有斜线，只将目录下面的内容进行远程传输赋值
> ```



#### file模块

> ```
> 设置文件属性信息
> 
> 基本用法
> [root@m01 tmp]# ansible 172.16.1.31 -m file -a "dest=/etc/hosts owner=oldboy group=oldboy mode=666"
> 
> 扩展用法
> 1.可以利用模块创建数据信息（文件 目录 链接文件）
> state			参数
> absent			删除一个文件或者目录
> directory		创建一个目录信息
> file			检测创建的信息是否存在	绿色存在	红色不存在
> hard			创建一个硬链接
> link			创建一个软链接
> touch			创建一个文件信息
> recurse			递归修改
> 
> 在远端创建一个目录
> [root@m01 tmp]# ansible 172.16.1.31 -m file -a "dest=/oldboy state=directory"
> 
> 多级目录创建
> [root@m01 tmp]# ansible 172.16.1.31 -m file -a "dest=/oldboy/oldboy1/oldboy2 state=directory"
> 
> 创建文件
> [root@m01 tmp]# ansible 172.16.1.31 -m file -a "dest=/oldboy/oldboy.txt state=touch"
> 
> 创建链接文件
> [root@m01 tmp]# ansible 172.16.1.31 -m file -a "src=/oldboy/oldboy.txt dest=/oldboy/oldboyhard.txt state=hard"
> [root@m01 tmp]# ansible 172.16.1.31 -m file -a "src=/oldboy/oldboy.txt dest=/oldboy/oldboylink.txt state=link"
> 
> 
> 
> 2.可以利用模块删除数据信息
> [root@m01 tmp]# ansible 172.16.1.31 -m file -a "dest=/oldboy/oldboy.txt state=absent"
> [root@m01 tmp]# ansible 172.16.1.31 -m file -a "dest=/oldboy state=absent"
> ```



#### fetch模块

> ```
> yum安装iotop软件
> name	指定安装软件名称
> state	指定是否安装软件
> 
> 安装软件
> installed
> present
> latest
> 
> 删除软件
> absent
> removed
> 
> [root@m01 ~]# ansible 172.16.1.31 -m yum -a "name=iotop state=installed"
> ```



#### service模块

> ```
> 管理服务的运行状态	停止	重启	启动
> name		指定管理的服务名称
> state		指定服务状态
> started		启动
> restarted	重启
> stopped		停止
> enabled		指定服务是否开机自启动
> 
> 启动nfs服务，并且开机启动
> [root@m01 ~]# ansible 172.16.1.31 -m service -a "name=nfs state=started enabled=yes"
> ```



#### cron模块

> ```
> 批量设置多个主机的定时任务信息
> crontab -e
> * * * * *
> minute:		# Minute when the job should run ( 0-59, *, */2, etc )
> hour:      	# Hour when the job should run ( 0-23, *, */2, etc )
> day:        # Day of the month the job should run ( 1-31, *, */2, etc )
> month:     	# Month of the year the job should run ( 1-12, *, */2, etc )
> weekday:    # Day of the week that the job should run ( 0-6 for Sunday-Saturday, *, etc )
> 
> job:  定义定时任务要做的事情
> 
> 基本用法
> [root@m01 ~]# ansible 172.16.1.31 -m cron -a "minute=0 hour=2 job='/usr/sbin/ntpdate ntp1.aliyun.com >/dev/null 2>&1'"
> 
> 
> 扩展用法
> 1.给定时任务设置注释信息(*****建议用这种写法，避免重复添加计划任务)
> [root@m01 ~]# ansible 172.16.1.31 -m cron -a "name='ntpd time' minute=0 hour=2 job='/usr/sbin/ntpdate ntp1.aliyun.com >/dev/null 2>&1'"
> 
> 
> 2.如何删除指定定时任务
> [root@m01 ~]# ansible 172.16.1.31 -m cron -a "name='ntpd time' state=absent"
> 说明：ansible可以删除的定时任务只能是ansible设置的定时任务，手动的定时任务不能删除
> 
> 
> 3.如何批量注释定时任务
> [root@m01 ~]# ansible 172.16.1.31 -m cron -a "name='ntpd time' minute=0 hour=2 job='/usr/sbin/ntpdate ntp1.aliyun.com >/dev/null 2>&1' disabled=yes"
> 
> 
> 4.去掉注释，开启定时任务
> [root@m01 ~]# ansible 172.16.1.31 -m cron -a "name='ntpd time' minute=0 hour=2 job='/usr/sbin/ntpdate ntp1.aliyun.com >/dev/null 2>&1' disabled=no"
> ```



#### mount模块

> ```
> 批量进行挂载操作
> 常用参数
> src					需要挂载的存储设备或文件信息
> path				指定目标挂载点目录
> fstype				指定挂载时的文件系统
> state
> present/mounted		进行挂载
> 
> present	不会马上挂载，会设置/etc/fstab自动挂载		
> [root@m01 ~]# ansible 172.16.1.7 -m mount -a "src=172.16.1.31:/data path=/mnt fstype=nfs state=present"	
> 
> 
> mounted	会实现立即挂载，并且会修改fstab文件，实现开机挂载							
> [root@m01 ~]# ansible 172.16.1.7 -m mount -a "src=172.16.1.31:/data path=/mnt fstype=nfs state=mounted"							
> 
> 
> absent/unmounted	进行卸载			
> absent	立即卸载，也删除了fstab文件的自动挂载							
> [root@m01 ~]# ansible 172.16.1.7 -m mount -a "src=172.16.1.31:/data path=/mnt fstype=nfs state=absent"		
> 
> 
> unmounted	实现立即卸载，不会删除fstab的文件信息				
> [root@m01 ~]# ansible 172.16.1.7 -m mount -a "src=172.16.1.31:/data path=/mnt fstype=nfs state=unmounted"
> ```



#### user模块

> ```
> 实现批量创建用户
> 基本用法
> [root@m01 ~]# ansible 172.16.1.31 -m user -a "name=oldboy01"
> 
> 扩展用法
> 1.指定uid
> [root@m01 ~]# ansible 172.16.1.31 -m user -a "name=oldboy02 uid=6666"
> 
> 
> 2.指定gid
> [root@m01 ~]# ansible 172.16.1.31 -m user -a "name=oldboy03 group=oldboy02"		主要组
> [root@m01 ~]# ansible 172.16.1.31 -m user -a "name=oldboy04 groups=oldboy02"		次要组
> 
> 
> 3.虚拟用户创建
> [root@m01 ~]# ansible 172.16.1.31 -m user -a "name=rsync create_home=no shell=/sbin/nologin"
> 
> 
> 4.给指定用户创建密码
> 利用ansible程序user模块设置用户密码信息，需要将明文信息转为密文信息进行设置
> 生成密文信息
> 方法1 ansible all -i localhost, -m debug -a "msg={{ '密码信息' | password_hash('sha512', '加密校验信息') }}"
> $6$abc$ONXVqaRaiSFohn5LyElW.FY3mlScr2Lu6FYzpl0Odcoz.LTwcPHLKC5GaIcu0K6GE5QPvA400c2XWHIFL.ueT/	
> 方法3	
> [root@m01 ~]# yum install -y python-pip
> [root@m01 ~]# pip install passlib
> [root@m01 ~]# python -c "from passlib.hash import sha512_crypt; import getpass; print(sha512_crypt.using(rounds=5000).hash(getpass.getpass()))"
> 
> 创建用户+密码 注意：这里要用单引号，不然会解释$符号
> [root@m01 ~]# ansible 172.16.1.31 -m user -a 'name=oldboy06 password=$6$PKfWtGtS/Kddr.8H$VjdBwvbpXJKUuyxWpeWUStyWemZZxZ9Dqy6OxNIADV.KmJn8rctf9Ol5SdQfMAp2xt4W2GXOm3KuugtofRxfd1'
> ```

















