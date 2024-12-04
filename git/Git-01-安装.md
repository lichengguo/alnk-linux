
## 安装

```
在centos6.8上安装Git：
yum install git -y


windows上安装git：
安装的时候，默认选项即可


centos和windows安装git完成以后的设置：
git config --global user.name "Your Name"
git config --global user.email "email@example.com"

注意：git config命令的--global参数，用了这个参数，表示你这台机器上所有的Git仓库都会使用这个配置，
当然也可以对某个仓库指定不同的用户名和Email地址

```

 

## 创建版本库

### git init

```
通过git init命令把这个目录变成Git可以管理的仓库（注意最好不要有中文目录）

.git的目录是Git来跟踪管理版本库的，不要乱动，不然会破坏仓库

注意：不要使用windows的记事本来编辑文件，不然会出现问题，建议使用notepad++替代记事本
```

 

![image-20210802103229055](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210802103229055.png)  



 

## 提交文件到本地仓库

1 编写一个readme.txt文件

![image-20210802103411409](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210802103411409.png)  

 

2 用命令`git add`告诉Git，把文件添加到本地仓库

![image-20210802103446508](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210802103446508.png)  

 

3 用命令`git commit`告诉Git，把文件提交到仓库

![image-20210802103523639](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210802103523639.png)  

 

一次性添加和提交多个文件

```
git add file1.txt
git add file2.txt file3.txt
git commit -m "add 3 files."
```

 