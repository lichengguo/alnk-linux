
## 本地仓库推送到远程仓库

1 创建ssh key

```
用户主目录下运行如下命令，然后一路回车

ssh-keygen -t rsa -C "1029612787@qq.com"
```

 

2 找到公钥，私钥需要自己保存好，不要泄漏

![image-20210804104640484](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804104640484.png)  

 

3 登录github官网，然后添加公钥

```
注意，github开放的项目任何人都能看到，所以注意不要放敏感信息
```

![image-20210804104727715](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804104727715.png) 

 

4 在github上创建一个仓库，名叫test

 

5 在本地的test仓库下运行，新建一个test文件夹

```
管理远程仓库命令如下：
git remote add origin git@github.com:lichengguo/test.git
```

![image-20210804104830550](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804104830550.png)  



6 把本地的库推送到远程库

```
注意要先在本地git add ， git commit 提交打本地仓库以后才可以提交到远程库

git push -u origin master
-u参数，Git不但会把本地的master分支内容推送的远程新的master分支，
还会把本地的master分支和远程的master分支关联起来，在以后的推送或者拉取时就可以简化命令


从下次开始，只要本地已经提交，那么推送到远程库执行下面命令即可
git push origin master
```

![image-20210804105007003](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804105007003.png) 



## 克隆远程仓库

1 登录github官网，创建一个 gitkills 库



2 直接在本地D盘执行如下命令

```
git clone git@github.com:lichengguo/gitkills.git
```

![image-20210804105112048](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804105112048.png)  


