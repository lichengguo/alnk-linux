### 架构图

> ```
> 一般想几十台服务器的话，可以把redis、logstash、ES、kibana安装在一台服务器上，具体看日志量有多大，然后在拆分架构
> ```
>
> ![1733499497218](images/1733499497218.png)  



### 使用缓存收集日志

> ```
> 1 使用redis缓存收集日志
> 当日志的数量非常多的时候，可能需要引入缓存层作为临时存储数据的地方，防止因为ES处理不过来导致日志丢失的情况
> filebeat支持将日志发送到redis或者kafka作为消息队列缓存
> 但是使用了缓存层，就不能使用模版来配置日志收集了
> 所以最好日志是json格式
> 
> 
> 2 使用单台redis作为缓存
> 这里需要说明，如果使用redis作为缓存
> 可以将不同的日志类型单独写成一个键，这样好处是清晰，但是缺点是logstash写起来起来复杂
> 也可以将所有的日志全部写入到一个键中，然后靠后端的logstash去过滤处理
> 
> 
> 3. 安装启动测试redis
> 略
> 
> 4.配置nginx的日志格式为json
> 略
> 
> 
> 
> 5. 配置 filebeat 写入到 redis 不同的 key 中
> vi /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     - /var/log/nginx/access.log
>   json.keys_under_root: true
>   json.overwrite_keys: true
>   tags: ["access"]
> 
> - type: log
>   enabled: true
>   paths:
>     - /var/log/nginx/error.log
>   tags: ["error"]
> 
> setup.template.settings:
>   index.number_of_shards: 3
> 
> setup.kibana:
>   host: "10.0.0.51:5601"
> 
> output.redis:
>   hosts: ["10.0.0.51"]
>   keys:
>     - key: "nginx_access"   
>       when.contains:
>         tags: "access"
>     - key: "nginx_error"
>       when.contains:
>         tags: "error"
> ###################################
> systemctl restart filebeat.service
> 
> 
> 6. 配置logstash读取不同的key
> 6.1 安装logstash
> cd /data/soft
> wget https://artifacts.elastic.co/downloads/logstash/logstash-6.6.0.rpm
> rpm -ivh logstash-6.6.0.rpm
> 
> 6.2 配置
> vim /etc/logstash/logstash.yml
> path.config: /etc/logstash/conf.d/*.conf
> #####################################################
> 
> vi /etc/logstash/conf.d/redis.conf    
> input {
>   redis {
>     host => "10.0.0.51"
>     port => "6379"
>     db => "0"
>     key => "nginx_access"
>     data_type => "list"
>   }
>   redis {
>     host => "10.0.0.51"
>     port => "6379"
>     db => "0"
>     key => "nginx_error"
>     data_type => "list"
>   }
> }
>  
> filter {
>   mutate {
>     convert => ["upstream_time", "float"]
>     convert => ["request_time", "float"]
>   }
> }
>  
> output {
>     stdout {}
>     if "access" in [tags] {
>       elasticsearch {
>         hosts => "http://10.0.0.51:9200"
>         manage_template => false
>         index => "nginx_access-%{+yyyy.MM}"
>       }
>     }
>     if "error" in [tags] {
>       elasticsearch {
>         hosts => "http://10.0.0.51:9200"
>         manage_template => false
>         index => "nginx_error-%{+yyyy.MM}"
>       }
>     }
> }
> ==================================================================
> 后台启动
> systemctl restart logstash.service
> 前台启动
> /usr/share/logstash/bin/logstash -f /etc/logstash/conf.d/redis.conf
> 
> 
> 
> 7 同一个key中
> 7.1 filebeat收集日志写入到一个key中
> vi /etc/filebeat/filebeat.yml
> filebeat.inputs:
> - type: log
>   enabled: true
>   paths:
>     - /var/log/nginx/access.log
>   json.keys_under_root: true
>   json.overwrite_keys: true
>   tags: ["access"]
> 
> - type: log
>   enabled: true
>   paths:
>     - /var/log/nginx/error.log
>   tags: ["error"]
> 
> setup.template.settings:
>   index.number_of_shards: 3
> 
> setup.kibana:
>   host: "10.0.0.51:5601"
> 
> output.redis:
>   hosts: ["10.0.0.51"]
>   key: "filebeat"
> ######################################
> systemctl restart filebeat.service
> 
> 
> 7.2 1.1.1 logstash根据tag区分一个key里的不同日志
> vi /etc/logstash/conf.d/redis.conf
> input {
>   redis {
>     host => "10.0.0.51"
>     port => "6379"
>     db => "0"
>     key => "filebeat"
>     data_type => "list"
>   }
> }
> filter {
>   mutate {
>     convert => ["upstream_time", "float"]
>     convert => ["request_time", "float"]
>   }
> }
> output {
>     if "access" in [tags] {
>       elasticsearch {
>         hosts => "http://10.0.0.51:9200"
>         manage_template => false
>         index => "nginx_access-%{+yyyy.MM}"
>       }
>     }
>     if "error" in [tags] {
>       elasticsearch {
>         hosts => "http://10.0.0.51:9200"
>         manage_template => false
>         index => "nginx_error-%{+yyyy.MM}"
>       }
>     }
> }
> ########################################################
> systemctl restart logstash.service
> ```