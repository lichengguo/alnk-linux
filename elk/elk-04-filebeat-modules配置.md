### filebeat-modules

> ```
> 1. 官方网址
> https://www.elastic.co/guide/en/beats/filebeat/6.6/configuration-filebeat-modules.html
> 
> 
> 2. 使用模版配置 nginx 正常日志
> 社区论坛：https://discuss.elastic.co/t/filebeat-module-custom-index/181350
> 
> 
> 3. filebeat 配置文件
> vi /etc/filebeat/filebeat.yml
> # 这里不再单独去收集nginx日志，而是直接导入nginx日志收集模版，然后在模版配置
> filebeat.config.modules:
>   path: ${path.config}/modules.d/*.yml
>   reload.enabled: true
>   reload.period: 10s
> 
> setup.kibana:
>   host: "10.0.0.51:5601"
> output.elasticsearch:
>   hosts: ["10.0.0.51:9200"]
>   indices:
>     - index: "nginx_access-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>         fileset.name: "access"
>     - index: "nginx_error-%{[beat.version]}-%{+yyyy.MM}"
>       when.contains:
>         fileset.name: "error"
> setup.template.name: "nginx"
> setup.template.pattern: "nginx_*"
> setup.template.enabled: false
> setup.template.overwrite: true
> #################################################################
> systemctl restart filebeat.service
> 
> 
> 4. filebeat modules 配置
> 使用nginx模版配置需要安装2个插件，默认从官网下载速度太慢，可以提前下载然后离线安装
> https://www.elastic.co/guide/en/elasticsearch/plugins/6.6/ingest-geoip.html
> https://www.elastic.co/guide/en/elasticsearch/plugins/6.6/plugin-management-custom-url.html
> 
> 离线下载安装：
> cd /root/
> wget https://artifacts.elastic.co/downloads/elasticsearch-plugins/ingest-user-agent/ingest-user-agent-6.6.0.zip
>  wget https://artifacts.elastic.co/downloads/elasticsearch-plugins/ingest-geoip/ingest-geoip-6.6.0.zip
> /usr/share/elasticsearch/bin/elasticsearch-plugin install file:///root/ingest-geoip-6.6.0.zip
> /usr/share/elasticsearch/bin/elasticsearch-plugin install file:///root/ingest-user-agent-6.6.0.zip
> systemctl restart elasticsearch.service
> 注意：6.7之后这两个插件默认集成到了elasticsearch，不需要单独安装了
> ```
>
> ```
> 激活nginx模块：
> filebeat modules enable nginx
> 激活其实就是把后面的disabled后缀去掉了
> ```
>
> ![1733499237282](images/1733499237282.png)  
>
> ```
> 修改nginx模块的配置文件
> egrep -v "#|^$" /etc/filebeat/modules.d/nginx.yml      
> - module: nginx
>   access:
>     enabled: true
>     var.paths: ["/var/log/nginx/access.log"]
>   error:
>     enabled: true
>     var.paths: ["/var/log/nginx/error.log"]
> ```
>
> ```
> 5. 清空nginx日志，然后访问开始测试
> 注意：选择模版收集nginx日志的时候，错误日志要选标注的那个选项，不然会看不到日志
> ```
>
> ![1733499282555](images/1733499282555.png)  
>
> ![1733499294315](images/1733499294315.png)  
>
> ![1733499305667](images/1733499305667.png) 



### filebeat模版导入到kibana视图

> ```
> 默认如果使用filbeat模版导入视图会把所有的服务都导入进去,而我们实际上并不需要这么多视图
> 而且默认的视图模版只能匹配filebeat-*开头的索引，所以这里我们有2个需要需要解决：
> 1.通过一定处理只导入我们需要的模版
> 2.导入的视图模版索引名称可以自定义
> 
> 解决方法：
> 1.备份一份filebeat的kibana视图，删除不需要的视图模版文件
> 2.修改视图文件里默认的索引名称为我们需要的索引名称
> 
> cd /root
> cp -a /usr/share/filebeat/kibana /root
> cd kibana/
> rm -rf 5
> cd /6/dashboard
> find . -type f ! -name "*nginx*"|xargs rm -rf
> rm -rf ml*
> 替换索引名称
> sed -i 's#filebeat\-\*#nginx\-\*#g' Filebeat-nginx-overview.json
> sed -i 's#filebeat\-\*#nginx\-\*#g' Filebeat-nginx-logs.json
> cd ../index-pattern/
> sed -i 's#filebeat\-\*#nginx\-\*#g' filebeat.json
> 
> filebeat setup --dashboards -E setup.dashboards.directory=/root/kibana/
> ```
>
> ```
> 导入之前 kibana 是没有数据的
> ```
>
> ![1733499349043](images/1733499349043.png)  
>
> ![1733499359483](images/1733499359483.png)  
>
> ```
> 导入以后有数据了
> ```
>
> ![1733499374851](images/1733499374851.png)  
>
> ![1733499385099](images/1733499385099.png)  

