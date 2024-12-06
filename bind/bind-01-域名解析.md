### 简介

> ```
> DNS：就是能够接受用户输入的域名或 IP 地址，然后自动查找与之匹配（或者说具有映射关系）的IP 地址或域名，即将域名解析为 IP 地址（正向解析），或将 IP 地址解析为域名（反向解析）。
> 
> 为什么要用DNS域名解析服务
> 因为人懒啊，懒得去记一串数字组成的IP地址，好比如说 qq.com 比 14.17.32.211 这个IP地址好记住吧。
> 
> DNS 提供了下面三种类型的服务器
> 主服务器：在特定区域内具有唯一性，负责该区域内的域名与IP对应关系
> 从服务器：从主服务器获取数据进行维护，防止主服务挂掉等
> 缓存服务器：通过向其他域名解析服务器查询获得IP和域名之间的对应关系，并将经常查询的域名信息保存到服务器本地，提高查询效率
> 
> 
> DNS 具有2中查询方式
> 递归查询：是指 DNS 服务器在收到用户发起的请求时，必须向用户返回一个准确的查询结果。如果 DNS 服务器本地没有存储与之对应的信息，则该服务器需要询问其他服务器，并将返回的查询结果提交给用户。
> 迭代查询：DNS 服务器在收到用户发起的请求时，并不直接回复查询结果，而是告诉另一台 DNS 服务器的地址，用户再向这台 DNS 服务器提交请求，这样依次反复，直到返回查询结果。
> 
> 其中最高级、最权威的根 DNS 服务器总共有 13 台。反正国内是没有的
> ```
>
> ![1733487576307](images/1733487576307.png)  



### 安装bind服务

> ```
> BIND服务：全球范围使用最广泛，最安全可高且最高效的域名解析服务程序。
> 
> DNS作为网络基础服务，很重要，因此建议大家在生产环境中安装部署 bind 服务程序时加上 chroot（俗称牢笼机制）扩展包，以便有效地限制 bind 服务程序仅能对自身的配置文件进行操作，以确保整个服务器的安全。
> 
> bind 服务程序：为用户提供健全的 DNS 查询服务，要在本地保存相关的域名数据库，而如果把所有域名和 IP 地址的对应关系都写入到某个配置文件中，估计要有上千万条的参数，这样既不利于程序的执行效率，也不方便日后的修改和维护。因此，在 bind 服务程序中有下面这三个比较关键的文件。
> 
> 主配置文件（/etc/named.conf）：这些参数用来定义 bind 服务程序的运行。
> 区域配置文件（/etc/named.rfc1912.zones）：用来保存域名和 IP 地址对应关系的所在位置。类似于图书的目录，对应着每个域和相应 IP 地址所在的具体位置，当需要查看或修改时，可根据这个位置找到相关文件。
> 数据配置文件目录（/var/named）：该目录用来保存域名和 IP 地址真实对应关系的数据配置文件。
> ```



#### 正向解析

> ```
> 1.yum install bind-chroot
> ```
>
> ```
> 2.修改配置文件
> 2.1 vim /etc/named.conf
> 修改为any，表示本服务器上的所有IP地址都可以提供DNS域名解析服务
> ```
>
> ![1733487656907](images/1733487656907.png)  
>
> ```
> 2.2 vim /etc/named.rfc1912.zones
> /etc/named.rfc1912.zones用来保存域名和IP地址对应关系的所在位置，定义了域名与 IP 地址解析规则保存的文件位置以及服务类型等内容，而没有包含具体的域名、 IP 地址对应关系等信息。服务类型有三种，分别为 hint（根区域）、 master（主区域）、 slave（辅助区域），其中常用的master 和 slave 指的就是主服务器和从服务器。
> 
> 在配置文件末尾添加
> ```
>
> ![1733487677666](images/1733487677666.png)  
>
> ```
> 2.3 编辑数据库文件
> cd /var/named/
> cp -a named.localhost linuxprobe.com.zone
> ```
>
> ![1733487695195](images/1733487695195.png) 
>
> ```
> $TTL 1D
> @	IN SOA	linuxprobe.com root.linuxprobe.com. (
> 					0	; serial
> 					1D	; refresh
> 					1H	; retry
> 					1W	; expire
> 					3H )	; minimum
> 	NS		ns.linuxprobe.com.
> ns      IN A		192.168.21.128
> 	IN MX 10	mail.linuxprobe.com.
> mail	IN A		192.168.21.128
> www	IN A		192.168.21.128
> bbs	IN A		192.168.21.128
> @	IN A            192.168.21.128
> ```
>
> ![1733487725099](images/1733487725099.png)  
>
> ```
> 4.测试
> 启动：systemctl start named
> 4.1修改网络默认的dns。
> 修改为本机地址，注意不要重启网络服务，不然该文件会重置
> ```
>
> ![1733487745450](images/1733487745450.png)  
>
> ```
> 4.2在本服务器上测试
> ```
>
> ![1733487769074](images/1733487769074.png)  
>
> ```
> 4.3在其他机器上测试
> ```
>
> ![1733487783994](images/1733487783994.png)  



#### 反向解析

> ```
> 1.修改配置文件
> vim /etc/named.conf
> 修改为any，表示本服务器上的所有IP地址都可以提供DNS域名解析服务
> ```
>
> ![1733487809371](images/1733487809371.png)  
>
> ```
> vim /etc/named.rfc1912.zones
> 在末尾添加
> ```
>
> ![1733487826914](images/1733487826914.png)  
>
> ```
> 2.编辑数据库配置文件
> cd /var/named
> cp -a named.loopback 192.168.10.arpa
> vim 192.168.10.arpa
> ```
>
> ```
> $TTL 1D
> @	IN SOA	linuxprobe.com.	root.linuxprobe.com. (
> 					0	; serial
> 					1D	; refresh
> 					1H	; retry
> 					1W	; expire
> 					3H )	; minimum
> 	NS	ns.linuxprobe.com.
> ns	A	192.168.21.128
> 128	PTR	ns.linuxprobe.com.
> 128	PTR	mail.linuxprobe.com.	
> 128	PTR	www.linuxprobe.com.	
> 129	PTR	bbs.linuxprobe.com.
> ```
>
> ```
> 3.重启验证
> ```
>
> ![1733487871122](images/1733487871122.png)  



### 主从部署

> ```
> 主服务器：192.168.21.128
> 从服务器：192.168.21.129
> ```

#### 主服务器配置

> ```
> 1.前面的配置参考正向解析配置
> ```
>
> ```
> 2.在第一步的基础上修改配置文件
> vim /etc/named.rfc1912.zones
> 需要把标记的地方 none 改为 从服务器的地址，代表允许从服务器的更新请求
> ```
>
> ![1733487949842](images/1733487949842.png)  
>
> ```
> 3.重启，关闭防火墙，selinux等
> setenforce 0
> systemctl stop firewalld
> systemctl restart named
> ```

#### 从服务器配置

> ```
> 1.安装bind服务
> yum install bind-chroot -y
> ```
>
> ```
> 2.修改配置文件
> 2.1 vim /etc/named.conf
> 修改为any，表示本服务器上的所有IP地址都可以提供DNS域名解析服务
> ```
>
> ![1733487992522](images/1733487992522.png)  
>
> ```
> 2.2 vim /etc/named.rfc1912.zones
> 在最后添加如下参数，服务类型应该是从(slave)
> ```
>
> ![1733488010482](images/1733488010482.png)  
>
> ```
> 3.重启，关闭防火墙，selinux，修改默认dns
> setenforce 0
> systemctl stop firewalld
> systemctl restart named
> cat  /etc/resolv.conf
> ```
>
> ![1733488027634](images/1733488027634.png)  
>
> ```
> 4.测试
> ```
>
> ![1733488044579](images/1733488044579.png)  



#### 安全的加密传输

##### 主服务器的配置

> ```
> 1.在主服务生成密钥
> dnssec-keygen -a HMAC-MD5 -b 128 -n HOST master-slave
> ```
>
> ![1733488105114](images/1733488105114.png) 
>
> ```
> cat Kmaster-slave.+157+29583.private
> 需要记住此 key ，后面配置文件中会用到
> ```
>
> ![1733488121995](images/1733488121995.png)  
>
> ```
> 2.在主服务器中创建密钥验证文件，为了安全起见，会将创建的验证文件所属组设置为named，然后做一个硬链接到 /etc 目录
> cd /var/named/chroot/etc/
> vim transfer.key
> key "master-slave" {
> 	algorithm hmac-md5;
> 	secret "3Werm6ue7wHgJIJjTb6aBw==";
> };
> chown root:named transfer.key
> chmod 640 transfer.key
> ln transfer.key /etc/transfer.key
> ```
>
> ```
> 3.开启并加载bind服务密钥验证功能
> vim /etc/named.conf
> 添加标注的这2行
> ```
>
> ![1733488144556](images/1733488144556.png)  
>
> ```
> 4.重启
> systemctl restart named
> ```
>
> ```
> 5.验证。在从服务器，删除同步目录中所有的数据配置文件，在重启bind服务，发现已经不能获取到数据文件了。
> rm -rf /var/named/slaves/*
> systemctl restart named
> ```

##### 从服务器配置

> ```
> 1.配置从服务器，使其支持密钥验证
> cd /var/named/chroot/etc
> vim transfer.key
> key "master-slave" {
> 	algorithm hmac-md5;
> 	secret "3Werm6ue7wHgJIJjTb6aBw==";
> };
> chown root:named transfer.key
> chmod 640 transfer.key
> ln transfer.key /etc/transfer.key
> ```
>
> ```
> 2.开启并加载从服务器的验证功能
> vim /etc/named.conf
> 添加标记的2处，注意添加的位置，最好是按照截图中的位置添加。
> ```
>
> ![1733488188884](images/1733488188884.png)  
>
> ```
> 3.重启bind服务，验证
> systemctl restart named
> ll /var/named/slaves/
> ```
>
> ![1733488206202](images/1733488206202.png)  

