1.点击vmware Fusion > 偏好设置 > ( command + , )网络

> ![1733301225050](images/1733301225050.png)  

  



2.修改网络设置，添加一个vmnet NAT

> ![1733301249841](images/1733301249841.png)  

  



3.检查vmnet4的配置文件，以及ip网关信息
vim /Library/Preferences/VMware\ Fusion/networking

> ![1733301271991](images/1733301271991.png)  

 

然后再查看vmnet4的nat.conf信息
vim /Library/Preferences/VMware\ Fusion/vmnet4/nat.conf

> ![1733301288077](images/1733301288077.png)  

  





4.回到vmware fusion点开自己的linux虚拟机，然后选择刚才创建的vmnet4

> ![1733301305790](images/1733301305790.png)  

  



5.修改linux的网卡配置文件

> ![1733301318149](images/1733301318149.png)  

  



6.重启网卡

> ![1733301334603](images/1733301334603.png) 

  





7.检查ip，ping调试网络是否通畅

> ![1733301350061](images/1733301350061.png)  

  




8.如果不通的话那么就重启一下虚拟软件