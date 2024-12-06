### 监控服务概念说明

> ```
> 01. 对系统不间断实时监控
> 实现报警通知  邮件/微信/短信/电话
> 02. 实时反馈系统当前状态
> 03. 保证服务可靠性安全性
> 04. 保证业务持续稳定运行
> a 掌握架构服务的运行情况
> b 用于分析公司网站运行情况
> ```



### 监控服务器常用命令

> ```
> CPU: top htop glances
> 监控什么:
> us: user state 		用户态信息 40%
> sy: system state	内核态信息 40%  MySQL进程
> id: idle            		空闲状态   20%
> 
> 内存: top htop free
> 监控什么
> 内存可用率:
> swap空间使用情况:
> 
> 磁盘: df iotop(检查磁盘io消耗) glances
> 监控什么:
> 磁盘使用情况
> 磁盘的IO消耗 :iotop
> 网络: iftop glances
> 
> 监控什么:
> 网络带宽使用情况
> 进程: top htop ps glances
> 
> 监控什么: 
> 占用内存情况 tomcat(java)---内存占满(内存溢出)--服务出现僵死(重启服务)
> 占用CPU情况: MySQL
> 
> 负载: w top uptime glances
> 监控什么:
> 5分钟负载  < CPU内核数
> 15分钟负载
> ```



### 监控服务器编写脚本(shell python)

> ```
> 01. 如何监控内存使用情况:
> 正常使用情况: 内存使用率高于80%
> 异常使用情况: 内存使用率低于20% 发送报警
> 
> 02. 如何监控服务运行状态:
> ps -ef|grep -c [n]ginx
> netstat -lntup|grep xxx
> PS: tomcat服务---僵死
> ```



### 监控服务体系结构

> ```
> 1) 硬件监控	   服务器 路由器 交换机 防火墙(SNMP)
> 2) 系统监控     CPU 内存 磁盘 网络 进程 TCP(十一种状态)
> 3) 服务监控     nginx php tomcat redis memcache mysql
> 4) 网站监控     请求时间 响应时间 加载时间 页面监控
> 5) 日志监控     ELK（收集 存储 分析 展示）
> 6) 安全监控     Firewalld  WAF（Nginx+lua）(应用层面) 安全宝  牛盾云 安全狗
> 7) 网络监控     smokeping 监控宝 站长工具  奇云测  多机房
> 8) 业务监控     (数据库信息)活动产生多少流量  产生多少注册量  带来多少价值	
> ```



### zabbix监控服务说明

> ```
> zabbix软件结构组成
> zabbix-server:	监控服务端
> zabbix-agent:	监控客户端
> zabbix-web:	监控网站服务
> php:			处理动态请求
> mysql:		数据库存储监控数据
> zabbix-proxy:	负责收集agent信息汇总告知zabbix-server
> ```



### zabbix软件安装部署过程

> ```
> 软件选择: 4.0 LTS(long time support 长期支持版)
> 
> 服务端部署流程
> 第一个里程: 下载安装zabbix yum 源文件
> 1) aliyun zabbix yum 源 
> rpm -ivh https://mirrors.aliyun.com/zabbix/zabbix/4.0/rhel/7/x86_64/zabbix-release-4.0-1.el7.noarch.rpm
> 
> 第二个里程: 下载安装zabbix服务端相关软件
> zabbix服务程序软件: zabbix-server-mysql
> zabbix服务web软件: zabbix-web-mysql httpd php
> 数据库服务软件: mariadb-server
> yum install -y zabbix-server-mysql zabbix-web-mysql httpd php mariadb-server
> 
> 
> 第三个里程: 软件配置
> vim /etc/zabbix/zabbix_server.conf
> 126 DBPassword=zabbix
> vim /etc/httpd/conf.d/zabbix.conf
> 21    php_value date.timezone Asia/Shanghai
> 
> 第四个里程: 编写配置数据库服务
> systemctl start mariadb.service 
> systemctl status mariadb.service
> systemctl enable mariadb.service
> 创建zabbix数据库--zabbix
> mysql
> create database zabbix character set utf8 collate utf8_bin;
> 创建数据库管理用户
> grant all privileges on zabbix.* to zabbix@localhost identified by 'zabbix';
> 在zabbix数据库中导入相应的表信息
> zcat /usr/share/doc/zabbix-server-mysql-4.0.0/create.sql.gz|mysql -uzabbix -pzabbix zabbix
> 
> 第五个里程: 启动zabbix程序相关服务
> 数据库服务 zabbix服务 httpd服务
> systemctl start zabbix-server.service httpd 
> systemctl enable zabbix-server.service httpd
> 说明: 至此zabbix-server命令行操作结束
> LNMP: nginx php mysql 
> LAMP: apache(php模块) mysql
> 
> 第六个里程: 登录zabbix服务端web界面, 进行初始化配置
> http://10.0.0.71/zabbix/setup.php
> 10051  zabbix-server 服务端端口号
> 10050  zabbix-agent  客户端端口号
> /etc/zabbix/web/zabbix.conf.php   -- 记录web页面初始化信息
> 
> 第七个里程: 登录zabbix服务web页面
> 用户名Admin 密码zabbix
> 
> 
> 监控客户端部署流程
> 第一个里程: 下载安装zabbix yum 源文件
> 1) aliyun zabbix yum 源 
> 2) 清华源
> rpm -ivh https://mirrors.tuna.tsinghua.edu.cn/zabbix/zabbix/4.0/rhel/7/x86_64/zabbix-release-4.0-1.el7.noarch.rpm
> 
> 第二个里程: 下载安装zabbix客户端软件
> yum install -y zabbix-agent
> 或者
> rpm -ivh https://mirrors.tuna.tsinghua.edu.cn/zabbix/zabbix/4.0/rhel/7/x86_64/zabbix-agent-4.0.0-2.el7.x86_64.rpm
> 
> 第三个里程: 编写zabbix客户端配置文件
> vim /etc/zabbix/zabbix_agentd.conf
> 98 Server=172.16.1.71
> 
> 第四个里程: 启动zabbix-agent服务
> systemctl start zabbix-agent
> netstat -lntup|grep 10050
> tcp      0     0 0.0.0.0:10050           0.0.0.0:*            LISTEN      4509/zabbix_agentd  
> tcp      0     0 :::10050                :::*                 LISTEN      4509/zabbix_agentd
> ```

