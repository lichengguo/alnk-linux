#### 简介

>```
>如果需要共享的文件主机恰好都是linux系统，那么可以使用 NFS 服务来共享文件
>NFS（网络文件系统）服务可以将远程linux系统上的文件共享资源挂载到本地主机目录上
>```



#### 服务端的配置

> ```
> 1.安装 NFS 服务
> yum install nfs-utils -y
> ```
>
> ```
> 2.在NFS服务端建立NFS文件共享目录，并设置足够的权限确保其他人也有写入权限
> mkdir /nfsfile
> chmod -R 777 /nfsfile/
> ```
>
> ```
> 3.NFS 服务的配置文件为 /etc/exports ，默认没有任何内容，可以按照 " 共享目录	允许访问的NFS客户端（权限参数）"格式，定义要共享的目录与相应的权限
> 修改 /etc/exports 配置文件
> vim /etc/exports 添加一行，注意客户端地址与权限之间没有空格
> /nfsfile 192.168.21.*(rw,sync,root_squash)
> 
> 配置文件参数如下
> ```
>
> ![1733487148372](images/1733487148372.png)  
>
> ```
> 4.启动NFS服务，由于使用 NFS 服务进行文件共享之前，需要使用RPC(远程过程调用)服务将NFS服务器的IP和端口等信息发给客户端，因此需要先启动rpcbind服务程序
> systemctl start rpcbind
> systemctl enable rpcbind
> systemctl start nfs-server
> systemctl enable nfs-server
> ```



#### 客户端的配置

> ```
> 1.使用 showmount 命令查询 NFS 服务器的远程共享信息，其输出格式 " 共享的目录名称 允许的客户端地址  "
> showmount -e 192.168.21.128
> showmount参数如下：
> -e	显示NFS服务器的共享列表
> -a	显示本机挂载的文件资源的情况
> -v	显示版本号
> 
> 注意：如果没有showmount 命令，那么安装一下 yum install nfs-utils 就可以了
> ```
>
> ![1733487191401](images/1733487191401.png)  
>
> ```
> 2.创建挂载目录
> mkdir /mnt/nfsfile
> ```
>
> ```
> 3.挂载
> mount -t nfs 192.168.21.128:/nfsfile /mnt/nfsfile/
> ```
>
> ![1733487219403](images/1733487219403.png) 
>
> ```
> 4.测试
> ```
>
> ![1733487237970](images/1733487237970.png)  
>
> ```
> 5.写入到fstab表中，开机挂载
> vim /etc/fstab
> 192.168.10.10:/nfsfile /nfsfile nfs defaults 0 0
> ```

