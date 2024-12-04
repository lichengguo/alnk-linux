
## 删除文件

1 添加一个文件test.txt文件用于测试

![image-20210804094200262](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804094200262.png)  

 

2 删除文件，这样删除，工作区和版本库一致

![image-20210804094219278](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804094219278.png)  

 

也可以直接rm 然后在 git rm，git commit 这样也能保证工作区和版本库一致

![image-20210804094305148](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804094305148.png)  

 

## 恢复误删文件

如果是误删的话，因为版本库还有test.txt 信息，所以可以回退

`git checkout -- test.txt`

![image-20210804094355725](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210804094355725.png) 

 