### nginx日志

#### nginx普通日志收集

> ```
> 收集单台nginx普通日志、单台nginx json日志、单台nginx访问日志和错误日志、多台nginx日志
> ```
>
> ![1733497984226](images/1733497984226.png)  
>
> ```
> 安装nginx和压测工具ab
> yum install yum-utils
> 
> vim /etc/yum.repos.d/nginx.repo
> [nginx-stable]
> name=nginx stable repo
> baseurl=http://nginx.org/packages/centos/$releasever/$basearch/
> gpgcheck=1
> enabled=1
> gpgkey=https://nginx.org/keys/nginx_signing.key
> module_hotfixes=true
> 
> [nginx-mainline]
> name=nginx mainline repo
> baseurl=http://nginx.org/packages/mainline/centos/$releasever/$basearch/
> gpgcheck=1
> enabled=0
> gpgkey=https://nginx.org/keys/nginx_signing.key
> module_hotfixes=true
> 
> yum install nginx -y
> 
> systemctl start nginx
> systemctl enable nginx
> netstat -antp|grep 80
> 
> 压测工具
> yum install httpd-tools -y
> ```
>
> ```
> filebeat收集单台nginx普通日志
> 压测，产生nginx日志
> ab -c 10 -n 100 http://10.0.0.51/
> ab -c 10 -n 100 http://10.0.0.51/test.html
> tail -f /var/log/nginx/access.log
> 
> 
> 配置filebeat收集普通日志
> [root@db01 soft]# egrep -v "#|^$" /etc/filebeat/filebeat.yml 
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     - /var/log/nginx/access.log
> filebeat.config.modules:
>   path: ${path.config}/modules.d/*.yml
>   reload.enabled: false
> setup.template.settings:
>   index.number_of_shards: 3
> setup.kibana:
>   host: "10.0.0.51:5601"
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
> processors:
>   - add_host_metadata: ~
>   - add_cloud_metadata: ~
> 
> systemctl restart filebeat.service
> ab -c 10 -n 100 http://10.0.0.51/
> ```
>
> ```
> 此时去 ES 上可以看到数据，默认是按天生成索引
> ```
>
> ![1733498088211](images/1733498088211.png) 

##### kibana简单的页面展示

> ```
> 1.登录kibana 10.0.0.51:5601
> 点击标注的框，不生成演示数据
> ```
>
> ![1733498147492](images/1733498147492.png)  
>
> ```
> 2.点击NO，这里相当于问卷调查
> ```
>
> ![1733498186818](images/1733498186818.png)  
>
> ```
> 3.创建项目
> ```
>
> ![1733498205242](images/1733498205242.png)  
>
> ```
> 4.可以看到已经有图生成了
> ```
>
> ![1733498220587](images/1733498220587.png)  
>
> ```
> 5.页面说明
> ```
>
> ![1733498236811](images/1733498236811.png)  
>
> ```
> 6.搜索10.0.0.1访问了几次
> ```
>
> ![1733498252219](images/1733498252219.png)  
>
> ```
> 7.多条件搜索
> 搜索 IP为：10.0.0.52 访问页面为 login.html的次数
> ```
>
> ![1733498270001](images/1733498270001.png)  
>
> ![1733498282123](images/1733498282123.png) 

#### nginx json格式日志收集

> ```
> 修改nginx的日志格式为json
> vim /etc/nginx/nginx.conf
> log_format json '{ "time_local": "$time_local", '
>                            '"remote_addr": "$remote_addr", '
>                            '"referer": "$http_referer", '
>                            '"request": "$request", '
>                            '"status": $status, '
>                            '"bytes": $body_bytes_sent, '
>                            '"agent": "$http_user_agent", '
>                            '"x_forwarded": "$http_x_forwarded_for", '
>                            '"up_addr": "$upstream_addr",'
>                            '"up_host": "$upstream_http_host",'
>                            '"upstream_time": "$upstream_response_time",'
>                            '"request_time": "$request_time"'
>     ' }';
> 
>    access_log  /var/log/nginx/access.log  json;
> 
> 
> 测试重启nginx服务
> nginx -t
> systemctl restart nginx
> 
> 查看nginx日志格式是否为json
> tail -f /var/log/nginx/access.log
> { "time_local": "16/Jan/2020:11:29:39 +0800", "remote_addr": "10.0.0.1", "referer": "-", "request": "GET / HTTP/1.1", "status": 304, "bytes": 0, "agent": "Mozilla/5.0 (Windows NT 6.1; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/75.0.3770.100 Safari/537.36", "x_forwarded": "-", "up_addr": "-","up_host": "-","upstream_time": "-","request_time": "0.000" }
> ```
>
> ```
> 修改filebeat的配置文件
> 修改前先删除 ES 数据库里nginx日志的数据
> ```
>
> ![1733498406005](images/1733498406005.png)  
>
> ```
> 同时清空nginx服务器的日志
> echo "" >/var/log/nginx/access.log
> cat /var/log/nginx/access.log
> 
> 修改 filebeat 配置文件
> egrep -v "#|^$" /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     - /var/log/nginx/access.log
>   json.keys_under_root: true
>   json.overwrite_keys: true
> filebeat.config.modules:
>   path: ${path.config}/modules.d/*.yml
>   reload.enabled: false
> setup.template.settings:
>   index.number_of_shards: 3
> setup.kibana:
>   host: "10.0.0.51:5601"
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   # 这里按月收集日志了，比按天收集日志要好
>   index: "nginx-access-%{[beat.version]}-%{+yyyy.MM}"
> setup.template.name: "nginx"
> setup.template.pattern: "nginx-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> processors:
>   - add_host_metadata: ~
>   - add_cloud_metadata: ~
> 
> systemctl restart filebeat.service
> 
> 压测nginx
> ab -c 10 -n 100 http://10.0.0.51/
> ```

#### nginx访问日志和错误日志收集

> ```
> 注意：访问日志和错误日志要分开存储
> 
> 修改 filebeat 配置文件
> [root@db01 ~]# vim /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true 
>   paths:
>     - /var/log/nginx/access.log
>   json.keys_under_root: true
>   json.overwrite_keys: true
>   tags: ["access"] 
> 
> - type: log
>   enabled: true 
>   paths:
>     - /var/log/nginx/error.log
>   tags: ["error"]
> 
> setup.kibana:
>   host: "10.0.0.51:5601"
> 
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   #index: "nginx-%{[beat.version]}-%{+yyyy.MM}"
>   indices:
>     - index: "nginx-access-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>         tags: "access"
>     - index: "nginx-error-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>         tags: "error"
> 
> setup.template.name: "nginx"
> setup.template.pattern: "nginx-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> =====================================================================================
> 
> 重启filebeat服务
> systemctl restart filebeat.service
> ```

#### nginx访问日志和错误日志(多台)

> ```
> 10.0.0.52
> 安装nginx
> yum install yum-utils -y
> 
> vim /etc/yum.repos.d/nginx.repo
> [nginx-stable]
> name=nginx stable repo
> baseurl=http://nginx.org/packages/centos/$releasever/$basearch/
> gpgcheck=1
> enabled=1
> gpgkey=https://nginx.org/keys/nginx_signing.key
> module_hotfixes=true
> 
> [nginx-mainline]
> name=nginx mainline repo
> baseurl=http://nginx.org/packages/mainline/centos/$releasever/$basearch/
> gpgcheck=1
> enabled=0
> gpgkey=https://nginx.org/keys/nginx_signing.key
> module_hotfixes=true
> 
> yum install nginx -y
> 
> 修改配置文件
> vim /etc/nginx/nginx.conf
> log_format json '{ "time_local": "$time_local", '
>                            '"remote_addr": "$remote_addr", '
>                            '"referer": "$http_referer", '
>                            '"request": "$request", '
>                            '"status": $status, '
>                            '"bytes": $body_bytes_sent, '
>                            '"agent": "$http_user_agent", '
>                            '"x_forwarded": "$http_x_forwarded_for", '
>                            '"up_addr": "$upstream_addr",'
>                            '"up_host": "$upstream_http_host",'
>                            '"upstream_time": "$upstream_response_time",'
>                            '"request_time": "$request_time"'
>     ' }';
> 
>   access_log  /var/log/nginx/access.log  json;
> 
> 
> systemctl start nginx
> systemctl enable nginx
> netstat -antp|grep 80
> 
> 
> 安装filebeat
> cd /data/soft
> wget https://artifacts.elastic.co/downloads/beats/filebeat/filebeat-6.6.0-x86_64.rpm
> rpm -ivh filebeat-6.6.0-x86_64.rpm
> 
> 修改 filebeat 配置文件
> [root@db01 ~]# vim /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true 
>   paths:
>     - /var/log/nginx/access.log
>   json.keys_under_root: true
>   json.overwrite_keys: true
>   tags: ["access"] 
> 
> - type: log
>   enabled: true 
>   paths:
>     - /var/log/nginx/error.log
>   tags: ["error"]
> 
> setup.kibana:
>   host: "10.0.0.51:5601"
> 
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   #index: "nginx-%{[beat.version]}-%{+yyyy.MM}"
>   indices:
>     - index: "nginx-access-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>         tags: "access"
>     - index: "nginx-error-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>         tags: "error"
> 
> setup.template.name: "nginx"
> setup.template.pattern: "nginx-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> =====================================================================================
> 
> 重启filebeat服务
> systemctl restart filebeat.service
> 
> ```



### tomcat日志

#### tomcat日志(单台)

> ```
> 1.安装tomcat服务
> tomcat-webapps 这些是演示代码
> yum install tomcat tomcat-webapps tomcat-admin-webapps tomcat-docs-webapp tomcat-javadoc -y
> 
> 
> 2.启动tomcat
> systemctl start tomcat
> systemctl status tomcat
> netstat -antp|grep 8080
> 
> 
> 3. 修改tomcat的日志问json格式
> vim /etc/tomcat/server.xml
> =======================================================================
> 137         <Valve className="org.apache.catalina.valves.AccessLogValve" directory="logs"
> 138                prefix="localhost_access_log." suffix=".txt"
> 139                pattern="%h %l %u %t &quot;%r&quot; %s %b" />
> =======================================================================
> 删除这里139行，然后加入下面参数（这是固定的写法，复制粘贴即可）
> pattern="{&quot;clientip&quot;:&quot;%h&quot;,&quot;ClientUser&quot;:&quot;%l&quot;,&quot;authenticated&quot;:&quot;%u&quot;,&quot;AccessTime&quot;:&quot;%t&quot;,&quot;method&quot;:&quot;%r&quot;,&quot;status&quot;:&quot;%s&quot;,&quot;SendBytes&quot;:&quot;%b&quot;,&quot;Query?string&quot;:&quot;%q&quot;,&quot;partner&quot;:&quot;%{Referer}i&quot;,&quot;AgentVersion&quot;:&quot;%{User-Agent}i&quot;}"/>
> 
> 
> 
> 4.重启tomcat
> systemctl restart tomcat
> 
> 
> 5. 查看tomcat日志，发现已经变为json格式
> [root@db01 ~]# tail -f /var/log/tomcat/localhost_access_log.2020-01-16.txt
> {"clientip":"10.0.0.1","ClientUser":"-","authenticated":"-","AccessTime":"[16/Jan/2020:16:08:56 +0800]","method":"GET / HTTP/1.1","status":"","SendBytes":"11217","Query?string":"","partner":"-","AgentVersion":"Mozilla/5.0 (Windows NT 6.1; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/75.0.3770.100 Safari/537.36"}
> 
> 
> 
> 6.修改filebeat的配置文件，收集tomcat日志
> [root@db01 filebeat]# cat /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     # 注意这里用了*来匹配日志
>     - /var/log/tomcat/localhost_access_log.*.txt
>   json.keys_under_root: true
>   json.overwrite_keys: true
> setup.kibana:
>   host: "10.0.0.51:5601"
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   index: "tomcat-%{[beat.version]}-%{+yyyy.MM}"
> setup.template.name: "tomcat"
> setup.template.pattern: "tomcatn-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> ====================================================
> systemctl restart filebeat.service
> ```

#### tomcat日志(多台)

> ```
> db02：10.0.0.52
> yum install tomcat tomcat-webapps tomcat-admin-webapps tomcat-docs-webapp tomcat-javadoc -y
> systemctl start tomcat
> systemctl status tomcat
> netstat -antp|grep 8080
> vim /etc/tomcat/server.xml
> =======================================================================
> 137         <Valve className="org.apache.catalina.valves.AccessLogValve" directory="logs"
> 138                prefix="localhost_access_log." suffix=".txt"
> 139                pattern="%h %l %u %t &quot;%r&quot; %s %b" />
> =======================================================================
> 删除这里139行，然后加入下面参数（这是固定的写法，复制粘贴即可）
> pattern="{&quot;clientip&quot;:&quot;%h&quot;,&quot;ClientUser&quot;:&quot;%l&quot;,&quot;authenticated&quot;:&quot;%u&quot;,&quot;AccessTime&quot;:&quot;%t&quot;,&quot;method&quot;:&quot;%r&quot;,&quot;status&quot;:&quot;%s&quot;,&quot;SendBytes&quot;:&quot;%b&quot;,&quot;Query?string&quot;:&quot;%q&quot;,&quot;partner&quot;:&quot;%{Referer}i&quot;,&quot;AgentVersion&quot;:&quot;%{User-Agent}i&quot;}"/>
> systemctl restart tomcat
> 
> [root@db01 ~]# tail -f /var/log/tomcat/localhost_access_log.2020-01-16.txt
> [root@db01 filebeat]# vim /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     # 注意这里用了*来匹配日志
>     - /var/log/tomcat/localhost_access_log.*.txt
>   json.keys_under_root: true
>   json.overwrite_keys: true
> setup.kibana:
>   host: "10.0.0.51:5601"
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   index: "tomcat-%{[beat.version]}-%{+yyyy.MM}"
> setup.template.name: "tomcat"
> setup.template.pattern: "tomcatn-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> ===================================================================
> systemctl restart filebeat.service
> ```



### java日志

> ```
> 因为java日志的输出信息非常多，需要将多行拼成一个事件，所以需要多行匹配模式
> 因为elasticsearch本身就是java开发的，所以我们可以直接收集ES的日志
> ```
>
> ```
> 1.查看ES日志
> vim /var/log/elasticsearch/elasticsearch.log
> 看java日志一个报错日志有多行的，所以需要拼凑成一行显示
> ```
>
> ![1733498909684](images/1733498909684.png)  
>
> ```
> 2.修改filebeat配置文件
> vi /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     - /var/log/elasticsearch/elasticsearch.log
>   # 看这里就是正则表达式了
>   multiline.pattern: '^\['
>   multiline.negate: true
>   multiline.match: after
> setup.kibana:
>   host: "10.0.0.51:5601"
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   index: "es-%{[beat.version]}-%{+yyyy.MM}"
> setup.template.name: "es"
> setup.template.pattern: "es-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> =======================================================
> systemctl restart filebeat.service
> ```
>
> ![1733498932595](images/1733498932595.png)  
>
> ![1733498944476](images/1733498944476.png)  
>
> ![1733498958243](images/1733498958243.png)



### docker日志

> ```
> 1. 安装docker环境
> rm -fr /etc/yum.repos.d/local.repo
> curl -o /etc/yum.repos.d/CentOS-Base.repo http://mirrors.aliyun.com/repo/Centos-7.repo
> wget -O /etc/yum.repos.d/docker-ce.repo https://mirrors.ustc.edu.cn/docker-ce/linux/centos/docker-ce.repo
> sed -i 's#download.docker.com#mirrors.tuna.tsinghua.edu.cn/docker-ce#g' /etc/yum.repos.d/docker-ce.repo
> yum install docker-ce -y
> systemctl start docker
> vi /etc/docker/daemon.json
> {
>   "registry-mirrors": ["https://registry.docker-cn.com"]
>   }
> 
> systemctl daemon-reload
> systemctl restart docker
> 
> 
> 2. 运行nginx镜像
> docker pull nginx
> docker container run --name nginx -p 80:80 -d nginx
> docker container  ls -a
> docker logs -f nginx
> 10.0.0.1 - - [16/Jan/2020:09:02:53 +0000] "GET / HTTP/1.1" 200 612 "-" "Mozilla/5.0 (Windows NT 6.1; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/75.0.3770.100 Safari/537.36" "-"
> 
> 
> 
> 3. 配置收集 单个docker 日志
> 查看docker容器的ID
> docker inspect nginx|grep -w "Id"
> "Id": "6de2d7f669f47e2fbaea948673059e4ae75d901c795e8610eff5a5626f2165ec",
> 
> 修改filebeat配置文件
> vi /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: docker
>   containers.ids:
>     - '6de2d7f669f47e2fbaea948673059e4ae75d901c795e8610eff5a5626f2165ec'
>   tags: ["docker-nginx"]
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   index: "docker-nginx-%{[beat.version]}-%{+yyyy.MM}"
> setup.template.name: "docker"
> setup.template.pattern: "docker-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> =====================================================================
> systemctl restart filebeat
> ```
>
> ```
> 4.使用通配符收集所有docker容器日志
> 新版本的filebeat增加了收集多个容器的日志的选项
> https://www.elastic.co/guide/en/beats/filebeat/7.2/filebeat-input-container.html
> 
> 假如我们有多个docker镜像或者重新提交了新镜像，那么直接指定ID的就不是太方便了
> 
> 我们从当前的容器提交一个新的镜像并且运行起来
> docker commit nginx nginx:v2
> docker images
> docker run --name=nginx-v2 -p 8080:80 -d nginx:v2
>  ls /var/lib/docker/containers/
> docker container ls -a
> 
> 如果直接配置filebeat存到es里本台机器所有的容器日志都会混在一起没有办法区分
> 多容器日志收集处理：
> 其实收集的日志本质来说还是文件，而这个日志是以容器-json.log命名存放在默认目录下的json格式的文件：
> 
> 但是每个容器的ID都不一样，为了区分不同服务运行的不同容器，可以使用docker-compose通过给容器添加labels标签来作为区分
> 然后filbeat把容器日志当作普通的json格式来解析并传输到es
> 操作步骤：
> 1.安装docker-compose
> yum install -y python2-pip
> 
> 2.这里使用pip安装，默认源为国外，可以使用国内加速，相关网站
> https://mirrors.tuna.tsinghua.edu.cn/help/pypi/
> 
> pip加速操作命令
> pip install -i https://pypi.tuna.tsinghua.edu.cn/simple pip -U
> pip config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple
> 
> 3.继续安装docker-compose
> pip install docker-compose
> 
> 4.检查
> docker-compose version
> 
> 
> 5.编写docker-compose.yml
> [root@db01 ~]# vi docker-compose.yml
> version: '3'
> services:
>   nginx:
>     image: nginx:v2
>     # 设置labels
>     labels:
>       service: nginx
>     # logging设置增加labels.service
>     logging:
>       options:
>         labels: "service"
>     ports:
>       - "80:80"
>   db:
>     image: nginx:latest
>     # 设置labels
>     labels:
>       service: db
>     # logging设置增加labels.service
>     logging:
>       options:
>         labels: "service"
>     ports:
>       - "3306:80"
> ========================================
> 
> 6.清理镜像
> docker container rm -f `docker container ls -a -q`
> 
> 7.运行docker-compose.yml
> docker-compose up -d
> 
> 8.检查日志是否增加了lable标签
> tail -f /var/lib/docker/containers/762737013c8c9ea4e07936956bb7ff7e20c0d5555d32ce5ea0dcc52b736727c9/762737013c8c9ea4e07936956bb7ff7e20c0d5555d32ce5ea0dcc52b736727c9-json.log
> {"log":"10.0.0.1 - - [16/Jan/2020:09:18:54 +0000] \"GET /favicon.ico HTTP/1.1\" 404 555 \"http://10.0.0.51:8080/\" \"Mozilla/5.0 (Windows NT 6.1; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/75.0.3770.100 Safari/537.36\" \"-\"\n","stream":"stdout","attrs":{"service":"nginx"},"time":"2020-01-16T09:18:54.84105127Z"}
> 
> 9.配置filebeat
> vi /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     - /var/lib/docker/containers/*/*-json.log
>   json.keys_under_root: true
>   json.overwrite_keys: true
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   indices:
>     - index: "docker-nginx-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>         attrs.service: "nginx"
>     - index: "docker-db-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>         attrs.service: "db"
> setup.template.name: "docker"
> setup.template.pattern: "docker-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> ============================================================
> systemctl restart filebeat.service
> ```
>
> ```
> 5 配置filebeat通过服务类型和日志类型多条件创建不同索引
> 目前为止，已经可以按服务来收集日志了，但是错误日志和正确日志混在了一起，不好区分，所以可以进一步进行条件判断，根据服务和日志类型创建不同的索引
> [root@db01 ~]# vi /etc/filebeat/filebeat.yml        
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     - /var/lib/docker/containers/*/*-json.log
>   json.keys_under_root: true
>   json.overwrite_keys: true
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   indices:
>     - index: "docker-nginx-access-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>           attrs.service: "nginx"
>           stream: "stdout"
>     - index: "docker-nginx-error-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>           attrs.service: "nginx"
>           stream: "stderr"
>     - index: "docker-db-access-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>           attrs.service: "db"
>           stream: "stdout"
>     - index: "docker-db-error-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>           attrs.service: "db"
>           stream: "stderr"
> setup.template.name: "docker"
> setup.template.pattern: "docker-*"
> setup.template.enabled: false
> setup.template.overwrite: true
> =====================================================================
> systemctl restart filebeat.service
> ```
>
> ![1733499051051](images/1733499051051.png)  
>
> ![1733499061436](images/1733499061436.png)  

