### 剧本的编写方法

> ```
> 剧本的作用：一键化完成多个任务
> 
> 自动化部署rsync服务
> - hosts: 172.16.1.7
>   tasks:
>     - name: 01-install rsync
>       yum: name=rsync state=installed
>     - name: 02-copy
>       copy: src=/tmp/rsyncd.conf dest=/etc/
>     - name: 03-useradd rsync
>       user: name=rsync create_home=no shell=/sbin/nologin
>     - name: 04-create directory
>       file: path=/backup state=directory owner=rsync group=rsync
>     - name: 05-create password file
>       copy: content='rsync_backup:oldboy123' dest=/etc/rsync.password mode=600
>     - name: 06-start rsync enable
>       service: name=rsyncd state=started enabled=yes
>       
>       
> 剧本的组成部分
> hosts
> tasks
> 
> 剧本的编写规范：pyyaml	--三点要求
> 1.合理的缩进
> 
> 2.冒号的使用方法
> hosts: 172.16.1.41
> tasks:
> yum: name=xxx
> PS: 使用冒号时后面要有空格信息，以冒号结尾，冒号信息出现在注释说明中，后面不需要加上空格
> 
> 3.短横线应用 - （列表功能）
> PS: 使用短横线构成列表信息，短横线后面需要有空格      
> ```



### 开始编写剧本

> ```
> 1.创建剧本存放目录
> [root@m01 ~]# mkdir /etc/ansible/ansible-playbook
> 		
> 2.编写剧本
> [root@m01 ~]# vim rsync_server.yaml
> - hosts: 172.16.1.41
>   tasks:
>     - name: 01-install rsync
>       yum: name=rsync state=installed
>     - name: 02-copy conf file
>       copy: src=/tmp/rsyncd.conf dest=/etc/
> 
> 		
> 3.检查剧本语法格式
> [root@m01 ansible-playbook]# ansible-playbook --syntax-check rsync_server.yaml 
> playbook: rsync_server.yaml
> 
> 4.模拟执行剧本
> [root@m01 ansible-playbook]# ansible-playbook -C rsync_server.yaml 
> 
> 5.执行剧本
> [root@m01 ansible-playbook]# ansible-playbook rsync_server.yaml 
> ```



### rsync服务剧本编写

> ```
> 准备工作:
> 01. 熟悉软件部署流程
> 02. 熟悉ansible软件模块使用
> 03. 熟悉ansible剧本编写规范
> ansible:
> ad-hoc    临时实现批量管理功能(模块)   --- 命令
> playbook  永久实现批量管理功能(剧本)   --- 脚本	
> 
> 剧本编写常见错误:
> 01. 剧本语法规范是否符合(空格 冒号 短横线)
> 02. 剧本中模块使用是否正确
> 03. 剧本中一个name标识下面只能写一个模块任务信息
> 04. 剧本中尽量不要大量使用shell模块
> ```
>
> `[root@m01 ansible-playbook]# cat rsync_server.yaml `
>
> ```yaml
> - hosts: rsync_server
>   tasks:
>     - name: 01-install rsync  
>       yum: name=rsync state=installed
>     - name: 02-push conf file    
>       copy: src=/etc/ansible/server_file/rsync_server/rsyncd.conf dest=/etc/
>     - name: 03-create user
>       user: name=rsync create_home=no shell=/sbin/nologin
>       #shell: useradd rsync -M -s /sbin/nologin 
>     - name: 04-create backup dir
>       file: path=/backup state=directory owner=rsync group=rsync
>     - name: 05-create password file
>       copy: content=rsync_backup:oldboy123 dest=/etc/rsync.password mode=600
>     - name: 06-start rsync server
>       service: name=rsyncd state=started enabled=yes
> 
> - hosts: rsync_clients
>   tasks:
>     - name: 01-install rsync
>       yum: name=rsync state=installed
>     - name: 02-create password file
>       copy: content=oldboy123 dest=/etc/rsync.password mode=600
>     - name: 03-create test file
>       file: dest=/tmp/test.txt  state=touch
>     - name: 04-check test
>       shell: rsync -avz /tmp/test.txt rsync_backup@172.16.1.41::backup --password-file=/etc/rsync.password
> ```