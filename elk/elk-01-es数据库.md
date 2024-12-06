#### 基础概念

##### 什么是搜索

> ```
> 百度：我们比如说想找寻任何的信息的时候，就会去上百度搜索一下，比如搜一本书，一部电影（提到搜索的第一印象）
> 百度 = 搜索，这是不对的
> 垂直搜索（站内搜索）
> 互联网的搜索，电商网站，各种APP
> IT系统的搜索，OA软件
> ```

##### 如果用数据库做搜索会怎么样

> ```
> 做软件开发的话，或者对IT计算机有一定了解的话，都知道，数据都是存储在数据库里面的
> 比如说电商网站的商品信息，招聘网站的职位信息，新闻网站的新闻信息
> 
> 1.比方说，每条记录的指定字段的文本，可能会很长，比如说“商品描述”字段的长度，有长达数千个，甚至数万个字符，这个时候，每次都要对每条记录的所有文本进行扫描
> 来判断说，你包不包含我指定的这个关键词，比如说：牙膏
> 
> 2.还不能将搜索词拆分开来，尽可能去搜索更多的符合你的期望的结果，比如说：输入“生化机”，就搜不出来“生化危机”
> 
> 结论：
> 用数据库来实现搜索，是不太靠谱的，通常来说，性能会很差
> ```

##### 什么是全文检索和Lucene

> `(1)全文检索`
>
> ![1733496133510](images/1733496133510.png)  
>
> ```
> （2）lucene,就是一个jar包，里面包含了封装好的各种建立倒排索引，以及进行搜索的代码，包含各种算法，我们就用java开发的时候，引入lucene jar，然后基于lucene的api去进行开发就可以了，我们就可以将已有的数据数据建立索引，lucene会在本地磁盘上面，给我们组织索引的数据结构。另外的话，我们也可以用lucene提供的的功能和api来针对磁盘上的索引数据，进行搜索。
> ```



#### 什么是Elasticsearch

> ```
> Elasticsearch 是一个实时的分布式搜索分析引擎， 它能让你以一个之前从未有过的速度和规模，去探索你的数据。 它被用作全文检索、结构化搜索、分析以及这三个功能的组合
> 
> Elasticsearch是一个基于Apache Lucene的开源搜索引擎。无论在开源还是专有领域，Lucene可以被认为是迄今为止最先进、性能最好的、功能最全的搜索引擎库。 但是，Lucene只是一个库。想要使用它，你必须使用Java来作为开发语言并将其直接集成到你的应用中，更糟糕的是，Lucene非常复杂，你需要深入了解检索的相关知识来理解它是如何工作的
> 
> Elasticsearch也使用Java开发并使用Lucene作为其核心来实现所有索引和搜索的功能，但是它的目的是通过简单的RESTful API来隐藏Lucene的复杂性，从而让全文搜索变得简单
> ```

##### Elasticsearch的功能

> ```
> （1）分布式搜索和分析引擎
> （2）全文检索，结构化检索，数据分析
> （3）对海量数据进行近实时的处理
> 分布式：ES自动可以将海量数据分散到多台服务器上存储和检索
> 海量数据的处理：分布式以后，就可以采用大量的服务器去存储和检索数据，自然而然就可以实现海量数据的处理了
> 跟分布式/海量数据相反的，lucene,单机应用，只能在单台服务器上使用，最多只能处理单台服务器可以处理的数据量。
> 近实时：在秒级别对数据进行搜索和分析
> ```

##### Elasticsearcg的适用场景

> ```
> （1）维基百科，全文检索，高亮，搜索推荐
> （2）新闻网站，用户日志+社交网络数据，分析
> （3）Stack Overflow（国外的程序异常讨论论坛），全文检索，搜索相关问题和答案
> （4）GitHub(开源代码管理)，搜索上亿行代码
> （5）电商网站，检索商品
> （6）日志数据分析，logstash采集日志，ES进行复杂的数据分析
> （7）商品价格监控网站，用户设定某商品的价格阈值，当低于该阈值的时候，发视消息给用户
> （8）BI系统，ES执行数据分析和挖掘，Kibana进行数据可视化
> （9）国内，站内搜索(电商，招聘，门户)
> （10）BI 系统，商业智能，分析用户消费趋势和用户群体的组成构成。
> ```

##### Elasticsearch的特点

> ```
> （1）可以作为一个大型分布式集群（数百台服务器）技术，处理PB级数据，服务大公司，也可以运行在单机上，服务小公司
> （2）Elasticsearch不是什么新技术，主要是将全文检索，数据分析以及分布式技术，合并在一起，才形成了独一无二的ES，lucene(全文检索)
> （3）对用户而言，是开箱即用的，非常简单，作为中小型的应用，直接3分钟部署一下ES，就可以作为生产环境的系统来使用了，数据量不大，操作不是太复杂
> （4）数据库的功能面对很多领域是不够的，优势：事务，各种联机事务型的操作，特殊的功能，比如全文检索，同义词处理，相关度排名，复杂数据分析，海量数据的近实时处理，Elasticsearch作为传统数据库的一个补充，提供了数据库所不能提供的很多功能。
> ```



#### Elasticsearch的核心概念

##### lucene和Elasticsearch的前世今生

> ```
> lucene，最先进，功能最强大的搜索库，直接基于lucene开发，非常复杂，api复杂
> Elasticsearch,基于lucene，隐藏复杂性，提供简单易用的restful api接口，java api接口，还有其他语言的接口
> （1）分布式的文档存储引擎
> （2）分布式的搜索引擎和分析引擎
> （3）分布式，支持PB级数据
> （4）开箱即用，优秀的默认参数，不需要任何额外配置，完全开源
> ```

##### Elasticsearcg的核心概念

> ```
> （1）Near Realtime(NRT): 近实时，两个意思，从写入数据到可以被搜索有一个小延迟（大概1秒）; 
> 
> （2）Cluster：集群，包含多个节点，每个节点属于哪个集群是通过一个配置（集群名称：默认是elasticsearch）来决定的，对于中小型应用来说，刚开始一个集群就一个节点很正常
> 
> （3）Node：节点，集群中的一个节点，节点也有一个名称（默认是随机分配的），节点名称很重要（在执行运维管理操作的时候），默认节点会去加入一个名称为‘elasticsearch’的集群，如果直接启动一堆节点，那么他们会自动组成一个elasticsearch集群，当然一个节点也可以组成一个elasticsaerch集群
> 
> （4）Document:文档，ES中最小数据单元，一个document可以是一条客户数据，一条商品分类数据，一条订单数据，通常是JSON数据结构表示，每个index下的type中，都可以去存储多个document，一个document里面有多个field,每个field就是一个数据字段。
> 
> （5）Index:索引 包含一堆有相似结构的文档数据，比如可以有一个客户索引，商品分类索引，订单索引，索引有一个名称，一个index包含很多document。一个index就代表了一类类似的或者相同的document。比如说建立一个product index,商品索引，里面可能存放了所有的商品数据，所有的商品document.
> 
> （6）Type: 类型，每个索引里都可以有一个或多个type，type是index中的一个逻辑数据分类，一个type下的document,都有相同的field，比如博客系统，有一个索引，可以定义用户数据type,博客数据type,评论数据type。
> 商品index，里面存放了所有的商品数据，商品document
> 但是商品分很多种类，每个种类的document的field可能不太一样，比如说电器商品，可能还包含一些诸如售后时间范围这样的特殊field:生鲜商品，还包含一些诸如生鲜保质期之类的field
> 
> （7）shard,单台机器无法存储大量数据，es可以将一个索引中的数据切分为多个shard，分布在多台服务器上存储，有了shard就可以横向扩展，存储更多数据，让搜索和分析等操作分不到多台服务器上去执行，提升吞吐量和性能，每个shard都是一个lucene index
> 
> （8）replica，任何一个服务器随时可能故障或宕机，此时shard可能就会丢失，因此可以为每个shard创建多个replica副本，replica可以在shard故障时提供备用服务，保证数据不丢失，多个replica还可以提升搜索操作的吞吐量和性能。primary shard（建立索引时一次设置，不能修改，默认5个），replica shard（随时修改数量，默认1个），默认每个索引10个shard，5个primary shard,5个replica shard，最小的高可用配置，是2台服务器
> ```

##### 核心概念VS数据库核心概念

> ```
> Elasticsearch				数据库
> Document					行
> Type						表
> Index						库
> filed						字段
> ```



#### Elasticsearch部署

> 这里选用rpm部署安装
>
> ![1733496573978](images/1733496573978.png)  

##### 安装java环境

> ```
> [root@db01 ~]# yum install -y java-1.8.0-openjdk.x86_64
> [root@db01 ~]# java -version
> openjdk version "1.8.0_232"
> OpenJDK Runtime Environment (build 1.8.0_232-b09)
> OpenJDK 64-Bit Server VM (build 25.232-b09, mixed mode)
> ```

##### 下载安装软件

> ```
> [root@db01 ~]# mkdir  -p /data/es_soft/
> [root@db01 ~]# cd /data/es_soft/
> [root@db01 es_soft]#  wget https://artifacts.elastic.co/downloads/elasticsearch/elasticsearch-6.6.0.rpm
> [root@db01 es_soft]# ll
> -rw-r--r-- 1 root root 2154530 Jan 14 16:40 elasticsearch-6.6.0.rpm
> [root@db01 es_soft]# rpm -ivh elasticsearch-6.6.0.rpm
> ```

##### 配置启动

> ```
> systemctl daemon-reload
> systemctl enable elasticsearch.service
> systemctl start elasticsearch.service
> systemctl status elasticsearch.service
> ```

##### 检查是否启动成功

> ```
> [root@db01 es_soft]# ps -ef|grep elastic
> [root@db01 es_soft]# netstat -antp|grep 9200
> tcp6       0      0 127.0.0.1:9200          :::*                    LISTEN      7820/java           
> tcp6       0      0 ::1:9200                :::*                    LISTEN      7820/java
> 
> [root@db01 ~]# curl http://127.0.0.1:9200
> {
>   "name" : "5di1xMZ",
>   "cluster_name" : "elasticsearch",
>   "cluster_uuid" : "SinB7NFjSnyPOeq6z8NrMQ",
>   "version" : {
>     "number" : "6.6.0",
>     "build_flavor" : "default",
>     "build_type" : "rpm",
>     "build_hash" : "a9861f4",
>     "build_date" : "2019-01-24T11:27:09.439740Z",
>     "build_snapshot" : false,
>     "lucene_version" : "7.6.0",
>     "minimum_wire_compatibility_version" : "5.6.0",
>     "minimum_index_compatibility_version" : "5.0.0"
>   },
>   "tagline" : "You Know, for Search"
> }
> ```

##### 目录文件说明

> ```
> rpm -ql elasticsearch		#查看elasticsearch软件安装了哪些目录
> rpm -qc elasticsearch		#查看elasticsearch的所有配置文件
> 
> /etc/elasticsearch/elasticsearch.yml    #配置文件
> /etc/elasticsearch/jvm.options.            #jvm虚拟机配置文件
> /etc/init.d/elasticsearch  				#init启动文件
> /etc/sysconfig/elasticsearch		#环境变量配置文件
> /usr/lib/sysctl.d/elasticsearch.conf	#sysctl变量文件，修改最大描述符
> /usr/lib/systemd/system/elasticsearch.service  #systemd启动文件
> /var/lib/elasticsearch		# 数据目录
> /var/log/elasticsearch		#日志目录
> /var/run/elasticsearch		#pid目录
> ```

##### 配置文件说明

> ```
> Elasticsearch 已经有了很好的默认值，特别是涉及到性能相关的配置或者选项,其它数据库可能需要调优。
> 但总得来说，Elasticsearch不需要。如果你遇到了性能问题，解决方法通常是更好的数据布局或者更多的节点。
> 
> 修改配置文件
> egrep -v "^#" /etc/elasticsearch/elasticsearch.yml
> 
> cluster.name: dba5 		#集群名称
> node.name: node-1		#节点名称
> path.data: /data/elasticsearch	#数据目录
> path.logs: /var/log/elasticsearch	#日志目录
> bootstrap.memory_lock: true	#锁定内存
> network.host: 10.0.0.51,127.0.0.1		#绑定IP地址
> http.port: 9200			#端口号
> discovery.zen.ping.unicast.hosts: [“localhost”]		#集群发现的通讯节点      注意这里，如果是单极ES，不需要这两条参数
> discovery.zen.minimum_master_nodes: 2		#最小主节点数
> ```
>
> ```
> 内存限制
> 注意这个地方 bootstrap.memory_lock: true 锁定内存，需要配合另外一个配置文件一起使用
> 1.不要超过32G，超32G性能反而会下降
> 2. 最大最小内存设置一样
> 3.配置文件设置锁定内存
> 4.至少给服务器本身空余50%内存
> ```
>
> ```
> [root@db01 es_soft]# vim /etc/elasticsearch/jvm.options
> ```
>
> ![1733496705874](images/1733496705874.png)  
>
> ```
> 创建配置文件中数据存放路径，注意目录所有者为 elasticsearch
> [root@db01 es_soft]# mkdir /data/elasticsearch
> [root@db01 es_soft]# chown -R elasticsearch:elasticsearch /data/elasticsearch/
> [root@db01 es_soft]# ll -d /data/elasticsearch/
> drwxr-xr-x 2 elasticsearch elasticsearch 6 Jan 14 17:03 /data/elasticsearch/
> 
> 修改完配置文件重启一下
> [root@db01 es_soft]# systemctl restart elasticsearch
> [root@db01 es_soft]# systemctl status elasticsearch
> 
> 重启可能会失败，查看日志可能发现是锁定内存失败
> 官方解决方案
> https://www.elastic.co/guide/en/elasticsearch/reference/6.6/setup-configuration-memory.html
> https://www.elastic.co/guide/en/elasticsearch/reference/6.6/setting-system-settings.html#sysconfig
> 
> 修改启动配置文件或创建新配置文件
> 方法1: systemctl edit elasticsearch
> 方法2: vim /usr/lib/systemd/system/elasticsearch.service 
> ### 增加如下参数
> [Service]
> LimitMEMLOCK=infinity
> 
> 重新启动，启动可能会比较慢
> systemctl daemon-reload
> systemctl restart elasticsearch
> ```



#### Elasticsearch交互

> ```
> 三种交互方式
> curl命令：
> 	最繁琐
> 	最复杂
> 	最容易出错
> 	不需要安装任何软件，只需要有curl命令
> 
> es-head插件
> 	查看数据方便
> 	操作相对容易
> 	需要node环境
> 
> kibana
> 	查看数据以及报表格式丰富
> 	操作很简单
> 	需要java环境和安装配置kibana
> ```

##### head插件交互

> ```
> 方法一
> Head插件在5.0以后安装方式发生了改变，需要nodejs环境支持，或者直接使用别人封装好的docker镜像
> 插件官方地址
> https://github.com/mobz/elasticsearch-head
> 
> 使用docker部署elasticsearch-head
> docker pull alivv/elasticsearch-head
> docker run --name es-head -p 9100:9100 -dit elivv/elasticsearch-head
> ```
>
> ```
> 方法二
> 使用nodejs编译安装elasticsearch-head
> yum install nodejs npm openssl screen -y
> node -v
> npm  -v
> npm install -g cnpm --registry=https://registry.npm.taobao.org
> cd /opt/
> git clone git://github.com/mobz/elasticsearch-head.git
> cd elasticsearch-head/
> cnpm install
> screen -S es-head
> cnpm run start
> Ctrl+A+D
> 
> 修改ES配置文件支持跨域(如果连接不上，增加如下配置)
> http.cors.enabled: true 
> http.cors.allow-origin: "*"
> ```
>
> ![1733496838618](images/1733496838618.png)  
>
> ![1733496856971](images/1733496856971.png)  
>
> ![1733496868754](images/1733496868754.png)  
>
> ![1733496882282](images/1733496882282.png)  



#### Elasticsearch API

##### 创建索引

> ```
> curl -XPUT '10.0.0.51:9200/vipinfo?pretty' { "acknowledged" : true, "shards_acknowledged" : true, "index" : "vipinfo"}
> ```
>
> ![1733496928482](images/1733496928482.png)  

##### 插入文档数据

> ```
> curl -XPUT '10.0.0.51:9200/vipinfo/user/1?pretty' -H 'Content-Type: application/json' -d'
>  {
>      "first_name" : "John",
>      "last_name": "Smith",
>      "age" : 25,
>      "about" : "I love to go rock climbing", "interests": [ "sports", "music" ]
>  }
>  '
> 
> curl -XPUT  '10.0.0.51:9200/vipinfo/user/2?pretty' -H 'Content-Type: application/json' -d' {
> "first_name": "Jane",
> "last_name" : "Smith",
> "age" : 32,
> "about" : "I like to collect rock albums", "interests": [ "music" ]
> }'
> 
> curl –XPUT  '10.0.0.51:9200/vipinfo/user/3?pretty' -H 'Content-Type: application/json' -d' {
> "first_name": "Douglas", "last_name" : "Fir",
> "age" : 35,
> "about": "I like to build cabinets", "interests": [ "forestry" ]
> }'
> ```
>
> ![1733496972666](images/1733496972666.png)  

##### 文档元数据

> ```
> 一个文档不仅仅包含它的数据 ，也包含元数据，有关文档的信息。 
> 三个必须的元数据元素如下: 
> 
> _index 
> 一个 索引 应该是因共同的特性被分组到一起的文档集合。 例如，你可能存储所有的产品在索引 products 中，而存储所有销售的交易到索引 sales 中
> 
> _type
> 数据可能在索引中只是松散的组合在一起，但是通常明确定义一些数据中的子分区是很有用的。 例如，所 有的产品都放在一个索引中，但是你有许多不同的产品类别，比如 "electronics" 、 "kitchen" 和 "lawn- care"。 这些文档共享一种相同的(或非常相似)的模式:他们有一个标题、描述、产品代码和价格。他们只是正 好属于“产品”下的一些子类。 
> Elasticsearch 公开了一个称为 types (类型)的特性，它允许您在索引中对数据进行逻辑分区。不同 types 的文档可能有不同的字段，但最好能够非常相似。
> 
> _id
> ID 是一个字符串， 当它和 _index 以及 _type 组合就可以唯一确定 Elasticsearch 中的一个文档。 当你创 建一个新的文档，要么提供自己的 _id ，要么让 Elasticsearch 帮你生成 
> 
> ```

##### 查询索引中所有的

> ```
> 建议使用插件在浏览器中查看
> [root@db01 es_soft]# curl -XGET 10.0.0.51:9200/vipinfo/user/_search?pretty
> ```
>
> ![1733497021210](images/1733497021210.png) 

##### 更新数据的两种方式

> ```
> 建议使用插件在浏览器中修改
> curl -XPUT '10.0.0.51:9200/vipinfo/user/1?pretty' -H 'Content-Type: application/json' -d'
> {
>     "first_name" : "John",
>     "last_name": "Smith",
>     "age" : 27,
>     "about" : "I love to go rock climbing", "interests": [ "sports", "music" ]
> }'
> 
> curl -XPOST '10.0.0.51:9200/vipinfo/user/1?pretty' -H 'Content-Type: application/json' -d'
> {
>     "age" : 29
> }'
> ```

##### 删除指定文档数据

> ```
> curl -XDELETE '10.0.0.51:9200/vipinfo/user/1?pretty’
> {
>   "_index" : "vipinfo",
>   "_type" : "user",
>   "_id" : "1",
>   "_version" : 2,
>   "result" : "deleted",
>   "_shards" : {
>     "total" : 2,
>     "successful" : 1,
>     "failed" : 0
>   },
>   "_seq_no" : 1,
>   "_primary_term" : 2
> }'
> ```

##### 删除索引

> ```
> curl -XDELETE '10.0.0.51:9200/aaa?pretty'
> {
>   "acknowledged" : true
> }'
> 删除索引
> ```
>
> ![1733497083274](images/1733497083274.png) 
>
> ![1733497099428](images/1733497099428.png)  
>
> ![1733497112619](images/1733497112619.png)  

##### elasticsearch小技巧

> ```
> 注意 存入的时候不要写入 _id ，让系统自动去生成，这样速度更快，不会损耗性能
> 如果万一需要 id，可以用其他字段名，比如sid 这样的代替录入数据
> ```



#### Elasticsearch集群简介

> ```
> Elasticsearch 可以横向扩展至数百(甚至数千)的服务器节点，同时可以处理PB级数据 
> Elasticsearch 天生就是分布式的，并且在设计时屏蔽了分布式的复杂性
> Elasticsearch 尽可能地屏蔽了分布式系统的复杂性。
> 
> 这里列举了一些在后台自动执行的操作: 
> 分配 文档 到不同的容器 或 分片中,文档可以储存在一个或多个节点中 
> 按集群节点来均衡分配这些分片，从而对索引和搜索过程进行负载均衡 
> 复制每个分片以支持数据冗余，从而防止硬件故障导致的数据丢失 
> 将集群中任一节点的请求路由到存有相关数据的节点 
> 集群扩容时无缝整合新节点，重新分配分片以便从离群节点恢复
> 
> 一个运行中的 Elasticsearch 实例称为一个 节点，而集群是由一个或者多个拥有相同 cluster.name 配置的节点组成,它们共同承担数据和负载的压力。
> 当有节点加入集群中或者从集群中移除节点时，集群将会重新平均分布所有的数据
> 
> 当一个节点被选举成为主节点时,它将负责管理集群范围内的所有变更,例如增加、删除索引,或者增加、删除节点等.
> 而主节点并不需要涉及到文档级别的变更和搜索等操作,所以当集群只拥有一个主节点的情况下,即使流量的增加它也不会成为瓶颈.
> 任何节点都可以成为主节点。我们的示例集群就只有一个节点,所以它同时也成为了主节点
> 
> 节点角色:
> 主节点		:负责调度数据返回数据
> 工作节点    	:负责处理数据
> 
> 默认情况下:
> 1.所有节点都是工作节点
> 2.主节点既负责调度又负责处理数据
> 
> 作为用户,我们可以将请求发送到 集群中的任何节点,包括主节点.每个节点都知道任意文档所处的位置,
> 并且能够将我们的请求直接转发到存储我们所需文档的节点.无论我们将请求发送到哪个节点,
> 它都能负责从各个包含我们所需文档的节点收集回数据,并将最终结果返回給客户端. Elasticsearch 对这一切的管理都是透明的
> ```

##### ES默认设置

> ```
> 5分片
> 1副本	在其他机器上备份
> ```
>
> ![1733497225363](images/1733497225363.png) 

##### 应用场景

> ```
> 1.搜索，高亮显示
> 2.商城搜索
> 3.日志收集分析展示
> ```

##### 集群状态颜色

> ```
> 绿色:所有条件都满足，数据完整，副本满足
> 黄色:数据完整，副本不满足	
> 红色:有索引里的数据出现不完整了
> 紫色:有分片正在同步中
> 
> 默认自己就是一个集群，默认的集群名称为:elasticsearch
> ```

##### 安装注意的内容

> ```
> 1.锁定内存要修改配置
> 2.JVM虚拟机最大最小内存设置为一样
> 3.最大内存不要超过30G
> 4.更改数据目录需要授权用户给elasticsearch
> 5.es启动比较慢
> ```

##### ES集群条件

> ```
> 1.多台机器
> 2.处于同一个组里
> ```



#### 集群的部署

> ```
> 集群的安装部署和单机没有什么区别，区别在于配置文件里配置上集群的相关参数
> 
> 配置文件说明
> cluster.name: Linux			#集群名称，同一个集群内所有节点集群名称要一模一样
> node.name: node-1			#节点名称，同一个集群内所有节点的节点名称不能重复
> path.data: /data/elasticsearch			#数据目录
> path.logs: /var/log/elasticsearch		#日志目录
> bootstrap.memory_lock: true				#内存锁定
> network.host: 10.0.0.51,127.0.0.1		#绑定监听地址
> http.port: 9200							#默认端口号
> discovery.zen.ping.unicast.hosts: ["10.0.0.51", "10.0.0.52"]	#集群发现节点配置
> discovery.zen.minimum_master_nodes: 2	#选项相关参数,有公式 master/2 +1 。如果是3的话，计算出来是2.5，那么取2
> 
> 服务器
> 10.0.0.51
> 10.0.0.52
> 10.0.0.53
> ```

##### 10.0.0.51 安装集群

> ```
> 修改51的配置文件然后重启
> [root@db01 ~]#  grep "^[a-Z]" /etc/elasticsearch/elasticsearch.yml 
> cluster.name: Linux
> node.name: node-1
> path.data: /data/elasticsearch
> path.logs: /var/log/elasticsearch
> bootstrap.memory_lock: true
> network.host: 10.0.0.51,127.0.0.1
> http.port: 9200
> discovery.zen.ping.unicast.hosts: ["10.0.0.51", "10.0.0.52"]
> discovery.zen.minimum_master_nodes: 2
> 
> [root@db01 ~]# systemctl restart elasticsearch.service
> ```

##### 10.0.0.52 安装集群

> ```
> 安装java环境
> [root@db02 ~]# yum install -y java-1.8.0-openjdk.x86_64
> 
> 上传和安装软件包
> [root@db02 ~]# mkdir /data/es_soft -p
> [root@db02 es_soft]# cd /data/es_soft
> 上传 elasticsearch-6.6.0.rpm 安装包
> [root@db02 es_soft]# rpm -ivh elasticsearch-6.6.0.rpm
> 
> 修改配置文件
> [root@db02 es_soft]# vim /etc/elasticsearch/elasticsearch.yml
> cluster.name: Linux
> node.name: node-2
> path.data: /data/elasticsearch
> path.logs: /var/log/elasticsearch
> bootstrap.memory_lock: true
> network.host: 10.0.0.52,127.0.0.1
> http.port: 9200
> # 注意这里的地址只要写任意一个集群中的地址，然后加自己服务器的地址即可
> discovery.zen.ping.unicast.hosts: ["10.0.0.51", "10.0.0.52"]
> discovery.zen.minimum_master_nodes: 2
> 
> 锁定内存
> [root@db02 ~]# systemctl edit elasticsearch
> [Service]
> LimitMEMLOCK=infinity
> 
> 创建数据目录并授权
> [root@db02 es_soft]# mkdir -p /data/elasticsearch
> [root@db02 es_soft]# chown -R elasticsearch:elasticsearch /data/elasticsearch
> 
> 重启服务
> systemctl daemon-reload
> systemctl enable elasticsearch.service
> systemctl start elasticsearch
> 
> 查看日志和端口
> 查看日志（注意这里的日志文件发生了变化，变为 集群名称.log）
> [root@db03 es_soft]# tail -f /var/log/elasticsearch/Linux.log
> netstat -antp|grep 9200
> ```

##### 10.0.0.53 安装集群

> ```
> yum install -y java-1.8.0-openjdk.x86_64
> mkdir /data/es_soft -p
> cd /data/es_soft
> 上传 elasticsearch-6.6.0.rpm 安装包
> rpm -ivh elasticsearch-6.6.0.rpm
> vim /etc/elasticsearch/elasticsearch.yml
> cluster.name: Linux
> node.name: node-3
> path.data: /data/elasticsearch
> path.logs: /var/log/elasticsearch
> bootstrap.memory_lock: true
> network.host: 10.0.0.53,127.0.0.1
> http.port: 9200
> discovery.zen.ping.unicast.hosts: ["10.0.0.51", "10.0.0.53"]
> discovery.zen.minimum_master_nodes: 2
> 
> systemctl edit elasticsearch
> [Service]
> LimitMEMLOCK=infinity
> 
> mkdir -p /data/elasticsearch
> chown -R elasticsearch:elasticsearch /data/elasticsearch
> 
> systemctl daemon-reload
> systemctl enable elasticsearch.service
> systemctl start elasticsearch
> ```



#### 常见的操作命令

##### 查看当前有哪些节点数

> ```
> [root@db02 es_soft]# curl -XGET 'http://localhost:9200/_cat/nodes?human&pretty'
> 10.0.0.53 10 96 0 0.27 0.11 0.07 mdi - node-3
> 10.0.0.51 11 96 2 0.12 0.24 0.14 mdi - node-1
> 10.0.0.52 10 96 0 0.02 0.04 0.05 mdi * node-2
> 
> [root@db02 es_soft]# curl -s -XGET 'http://localhost:9200/_cat/nodes?human&pretty'|wc -l
> 3
> ```

##### 查看集群健康状态最重要的就是status

> ```
> [root@db02 es_soft]# curl -XGET 'http://localhost:9200/_cluster/health?pretty'
> {
>   "cluster_name" : "Linux",
>   "status" : "green",
>   "timed_out" : false,
>   "number_of_nodes" : 3,
>   "number_of_data_nodes" : 3,
>   "active_primary_shards" : 5,
>   "active_shards" : 10,
>   "relocating_shards" : 0,
>   "initializing_shards" : 0,
>   "unassigned_shards" : 0,
>   "delayed_unassigned_shards" : 0,
>   "number_of_pending_tasks" : 0,
>   "number_of_in_flight_fetch" : 0,
>   "task_max_waiting_in_queue_millis" : 0,
>   "active_shards_percent_as_number" : 100.0
> }
> ```

##### 监控集群健康

> ```
> 这两条只要有一条不满足，那么就证明这个集群有问题了
> 1.监控集群健康状态 不是 green
> or
> 2.监控集群节点数量 不是 3
> ```

##### 其他注意事项

> ```
> 2个节点,master设置为2的时候,一台出现故障导致集群不可用
> 解决方案:
> 把还存活的节点的配置文件集群选举相关的选项注释掉或者改成1
> discovery.zen.minimum_master_nodes: 1
> 重启服务
> 
> 结论:
> 两个节点数据不一致会导致查询结果不一致
> 找出不一致的数据,清空一个节点,以另一个节点的数据为准
> 然后手动插入修改后的数据
> 最好用3台以上奇数台服务器做集群
> ```



#### 分片与副本

> ```
> 默认创建索引数据：5分片一副本
> curl -XPUT 'localhost:9200/index1?pretty'
> ```
>
> ![1733497492706](images/1733497492706.png) 
>
> ```
> 创建索引的时候指定分片和副本：3分片一副本
> curl -XPUT 'localhost:9200/index2?pretty' -H 'Content-Type: application/json' -d'       
> {
>    "settings" : { 
>    "number_of_shards" : 3, 
>    "number_of_replicas" : 1
>  } 
> }'
> ```
>
> ![1733497517443](images/1733497517443.png)  
>
> ```
> 分片数一旦创建就不能再更改了，但是我们可以调整副本数（3分片2副本）
> curl -XPUT 'localhost:9200/index2/_settings?pretty' -H 'Content-Type: application/json' -d'         
> {
>   "settings" : { 
>   "number_of_replicas" : 2
>  } 
> }'
> ```
>
> ![1733497538683](images/1733497538683.png) 



#### x-pack 监控功能

> ```
> x-pack为elasticsearch, logstash, kibana提供了监控，报警，用户认证等功能，属于一个集成的插件。
> 
> 6.x以前是以插件形式存在
> 6.x以后默认安装的时候就集成在软件包里了
> 
> 不过这些功能并不全是免费的，具体分为四个版本：开源，基础，黄金，铂金四个版本
> 
> 默认安装的时候是基础版
> 
> 不同版本功能对比网址：
> https://www.elastic.co/subscriptions
> 
> 由于x-pack存在可以破解的方法
> 索性，官方在6.3以后直接将监控功能免费了
> 
> 也就是说，不用破解，默认的基础班就可以使用x-pack的官方监控
> 
> #架构说明：
> https://www.elastic.co/guide/en/elastic-stack-overview/6.6/how-monitoring-works.html
> 
> #ES配置说明
> https://www.elastic.co/guide/en/kibana/current/monitoring-kibana.html
> 
> #开启数据监控参数
> GET _cluster/settings 
> PUT _cluster/settings { "persistent": { "xpack.monitoring.collection.enabled": true } }
> 
> #修改ES配置文件，最后添加2行
> 
> xpack.monitoring.exporters.my_local:
>   type: local
> ```
>
> ![1733497576019](images/1733497576019.png)  



#### 中文分词器

> ```
> 安装
> 官方地址
> https://github.com/medcl/elasticsearch-analysis-ik
> 
> 分词器安装（安装时候，要和ES的版本对得上才行）所有节点都得安装中文分词器
> cd /usr/share/elasticsearch/bin
> 
> ./elasticsearch-plugin install https://github.com/medcl/elasticsearch-analysis-ik/releases/download/v6.6.0/elasticsearch-analysis-ik-6.6.0.zip
> 
> 重启ES服务
> systemctl restart elasticsearch.service 
> ```
>
> ```
> 测试
> 1.新建一个索引
> ```
>
> ![1733497610051](images/1733497610051.png)  
>
> ```
> 2.配饰内容进行测试
> ```
>
> ![1733497628918](images/1733497628918.png)  
>
> ```
> 总结
> ES2.0版本与ES5.0以后的版本对比以及注意事项
>     1、5.0以后移除名为 ik 的analyzer和tokenizer,请分别使用 ik_smart 和 ik_max_word(也就是5.0之前进行测试的时候需要将上面中的ik_max_word换成ik关键字)
>     2、ES6.0与ik6.0进行集成安装之后，只能通过head工具来进行测试，通过url进行测试的时候会报错，这是一个bug已经提交到gethub上了，希望社区管理能及时更正(亲测5.5.1版本没问题)。
>     3、ES5.0之后的ik_smart和ik_max_word说明
>       ik_max_word: 会将文本做最细粒度的拆分，比如会将“我是中国人”拆分为“我，是，中国人，中国，国人”，会穷尽各种可能的组合。
>       ik_smart: 会做最粗粒度的拆分，比如会将“我是中国人”拆分为“我，是，中国人”。
> ```



#### 备份

> ```
> Elasticsearch-dump
> 
> https://github.com/taskrabbit/elasticsearch-dump
> ```



#### 防脑裂配置

> ```
> https://www.elastic.co/guide/en/elasticsearch/reference/6.6/modules-discovery-zen.html
> 
> discovery.zen.minimum_master_nodes: 2
> # 跨机房加下面的配置，如果不跨机房就不用
> discovery.zen.fd.ping_interval: 10s
> discovery.zen.fd.ping_timeout: 60s
> discovery.zen.fd.ping_retries: 6
> ```

