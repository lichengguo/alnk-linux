
### 编辑修改了文件，但是还没有git add之前

```
直接用 git checkout -- filename 这个命令就可以了
```

![image-20210804093211941](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804093211941.png)  

 

### 已经 git add 了，但是没有 git commit 之前

1 模拟`git add`

![image-20210804093328508](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804093328508.png) 

 

2 `git reset HEAD file`可以把暂存区的修改撤销掉（unstage），重新放回工作区

![image-20210804093359271](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804093359271.png)  

 

3 `git checkout -- filename`撤销

![image-20210804093438399](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804093438399.png)  

 

### 已经 git commit 了，但是没有推送到远程库

```
直接版本回退
回退方法：https://www.cnblogs.com/lichengguo/p/15090250.html
```

 