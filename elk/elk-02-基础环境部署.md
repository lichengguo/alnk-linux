#### ELK简单架构

> ```
> Elasticsearch：数据库--存数据		   java语言开发
> Logstash：收集日志--过滤数据			  java语言开发	--- 这个现在基本上被Filebeat代替了
> Kibana：分析，过滤，展示数据			 java语言开发
> Filebeat：收集日志，传输到ES数据库		go语言开发  -- 一般安装在需要收集日志的服务器
> ```
>
> ![1733497768459](images/1733497768459.png)  



#### 部署ELK

> ```
> 注意ELK日志收集要同步服务器的时间，每台服务器都要同步一下
> yum install ntpdate -y
> ntpdate time1.aliyun.com
> 
> 另外kibana也需要依赖java环境，也要安装jdk
> 
> 部署环境
> 10.0.0.51 ES Kibana filebeat 建议4G内存
> ```

##### Elasticsearch部署

> ```
> yum install -y java-1.8.0-openjdk.x86_64
> java -version
> 
> mkdir  -p /data/es_soft/
> cd /data/es_soft/
> wget https://artifacts.elastic.co/downloads/elasticsearch/elasticsearch-6.6.0.rpm
> rpm -ivh elasticsearch-6.6.0.rpm
> 
> systemctl daemon-reload
> systemctl enable elasticsearch.service
> systemctl start elasticsearch.service
> systemctl status elasticsearch.service
> 
> ps -ef|grep elastic
> netstat -antp|grep 9200
> curl 127.0.0.1:9200
> 
> vim /etc/elasticsearch/elasticsearch.yml
> node.name: node-1
> path.data: /data/elasticsearch
> path.logs: /var/log/elasticsearch
> bootstrap.memory_lock: true
> network.host: 10.0.0.51,127.0.0.1
> http.port: 9200
> 
> mkdir /data/elasticsearch
> chown -R elasticsearch:elasticsearch /data/elasticsearch/
> systemctl restart elasticsearch
> systemctl status elasticsearch
> 
> systemctl edit elasticsearch
> [Service]
> LimitMEMLOCK=infinity
> 
> systemctl daemon-reload
> systemctl restart elasticsearch
> ```

##### kibana部署

> ```
> 下载安装包
> cd /data/soft
> wget https://artifacts.elastic.co/downloads/kibana/kibana-6.6.0-x86_64.rpm
> 
> 安装kibana
> rpm -ivh kibana-6.6.0-x86_64.rpm
> 
> 修改配置文件
> vim /etc/kibana/kibana.yml
> server.port: 5601
> server.host: "10.0.0.51"
> server.name: "db01"
> elasticsearch.hosts: ["http://10.0.0.51:9200"]
> kibana.index: ".kibana"
> 
> 启动
> systemctl start kibana
> systemctl status kibana
> netstat -antp|grep 5601
> systemctl enable kibana
> ```

##### filebeat部署

> ```
> cd /data/soft
> wget https://artifacts.elastic.co/downloads/beats/filebeat/filebeat-6.6.0-x86_64.rpm
> rpm -ivh filebeat-6.6.0-x86_64.rpm
> ```

