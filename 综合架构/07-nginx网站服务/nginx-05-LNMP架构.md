### 网站的LNMP架构是什么

> ```
> L   --- linux系统
> 
> N 	--- nginx服务部署
> 作用:
> 处理用户的静态请求 html jpg txt mp4/avi
> 
> P  	--- php服务部署
> 作用:
> 1. 处理动态的页面请求
> 2. 负责和数据库建立关系
> 
> M   --- mysql服务部署 mariadb
> 作用:
> 存储用户的字符串数据信息
> ```



### 网站的LNMP架构部署

> ```
> nginx服务   	 修改yum源
> 
> 
> mysql服务部署:
> 第一个历程: 安装数据库软件
> yum install mariadb-server mariadb -y
> 补充: 数据库初始化过程 mysql_install_db
> --basedir=path 	指定mysql程序目录
> --datadir=path    	指定数据信息保存的目录
> --user=mysql           让mysql管理数据目录  700	
> 第二个历程: 启动数据库服务
> systemctl start mariadb.service 
> systemctl enable mariadb.service
> 第三个历程: 给mysql数据库服务设置密码
> mysqladmin -u root  password 'oldboy123'    --- 设置密码  	
> mysql -u root -poldboy123
> 
> 
> PHP服务部署流程:
> 第一个历程: 更新yum源/卸载系统自带的PHP软件
> yum remove php-mysql php php-fpm php-common
> rpm -Uvh https://dl.fedoraproject.org/pub/epel/epel-release-latest-7.noarch.rpm
> rpm -Uvh https://mirror.webtatic.com/yum/el7/webtatic-release.rpm
> 
> 第二个历程: 安装php软件
> yum install -y php71w php71w-cli php71w-common php71w-devel php71w-embedded  php71w-gd php71w-mcrypt php71w-mbstring php71w-pdo php71w-xml php71w-fpm php71w-mysqlnd php71w-opcache  php71w-pecl-memcached php71w-pecl-redis php71w-pecl-mongodb
> 
> 第三个历程: 编写配置文件
> vim /etc/php-fpm.d/www.conf
> user = www   nginx---www
> group = www
> PS: 保证nginx进程的管理用户和php服务进程的管理用户保持一致
> 
> 第四个历程: 启动php服务
> systemctl start php-fpm 
> systemctl enable php-fpm 
> ```



### LNMP架构的原理

> ```
>  用户访问网站--->nginx(fastcgi_pass) --FastCGI-->(php-fpm -- wrapper) php (php解析器) --->  mysql(读取或写入)
> ```



### 实现LNMP之间建立关系

>  ```
> 1. 实现nginx + php 建立关系
> 第一个历程: 编写nginx文件
> 编写nginx配置文件
> location ~ \.php$ {
> root /www;
> fastcgi_index index.php;
> fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
> fastcgi_pass  127.0.0.1:9000;
> include fastcgi_params;   变量配置文件
> }
> 重启nginx服务
> 
> 第二个历程: 编写动态资源文件
> [root@web01 conf.d]# cat /html/blog/test_php.php 
> <?php
> phpinfo();
> ?>
> 
> 第三个历程: 进行访问测试
> blog.oldboy.com/test_php.php
> 
> 
> 
> 2. 实现php + mysql 建立关系 
> 编写php代码文件
> [root@web01 blog]# vim test_mysql.php
> <?php
> $servername = "localhost:3306";
> $username = "root";
> $password = "oldboy123";
> //$link_id=mysql_connect('主机名','用户','密码');
> //mysql -u用户 -p密码 -h 主机
> $conn = mysqli_connect($servername, $username, $password);
> if ($conn) {
> echo "mysql successful by root !\n";
> }else{
> die("Connection failed: " . mysqli_connect_error());
> }
> ?>
>  ```



### 部署搭建网站页面(代码上线)

> ```
> 第一个历程: 获取代码信息(git)---使用开源的网站代码
> www网站页面: http://www.dedecms.com/
> bbs网站页面: http://www.discuz.net/forum.php
> blog网站页面: https://cn.wordpress.org/
> wecenter网站页面: http://www.wecenter.com/?copyright
> 
> 
> 第二个历程: 将代码解压,将解压后信息放入到站点目录中
> tar xf wordpress-5.2.1.tar.gz
> mv ...
> 
> 
> 第三个历程: 修改站点目录权限
> chown -R www.www blog
> 
> 
> 第四个历程: 进行网站页面初始化操作
> 
> 
> 第五个历程: 对数据库服务进行配置
> 创建数据库: create database wordpress;  
> 检查: show databases;
> 创建数据库管理用户: grant all on wordpress.* to 'wordpress'@'localhost' identified by 'oldboy123';
> 检查: select user,host from mysql.user 
> 
> nginx配置文件：
> server {
> listen        80;
> server_name    blog.oldboy.com;
> location / {
> root    /usr/share/nginx/html/blog;
> index   index.php blog.html;
> }
> location ~ \.php$ {
> root    /usr/share/nginx/html/blog;
> fastcgi_index index.php;
> fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
> fastcgi_pass  127.0.0.1:9000;
> include fastcgi_params;
> }
> }
> 
> 
> 第六个历程: 利用blog网站发布博文
> 
> 
> 上传主题提示主题比较大
> 413 Request Entity Too Large  --- nginx需要添加一个指令
> client_max_body_size  50m  # nginx的配置文件
> upload_max_filesize = 50M  # php.ini的配置文件
> ```

