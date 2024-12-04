## if

```
格式：
if ( 条件 ) 语句 [ else 语句 ]
```



单分支

![image-20210817110139284](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110139284.png)  



正则匹配判断

![image-20210817110159111](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110159111.png)  



双分支

![image-20210817110219637](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110219637.png)  

多分支

![image-20210817110236303](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110236303.png)  



## while

```
格式
while (条件) 语句
```



awk是按行处理的，每次读取一行，并遍历打印每个字段

![image-20210817110350235](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110350235.png)  

![image-20210817112017831](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817112017831.png)  



## for

不换行倒序打印

![image-20210817110511917](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110511917.png)  



for语句遍历数组

![image-20210817110531367](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110531367.png)  



break和continue语句

break跳出当前循环

continue跳过当前循环

![image-20210817110558298](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110558298.png) 



删除数组

delete array 删除数组

delete array[index] 删除数组元素

![image-20210817110617225](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110617225.png)  

数组元素的键和值存储在 awk 程序内部的一个表中，该表采用散列算法，因此数组元素是随机排序



exit语句

exit退出程序，与shell的exit一样

![image-20210817110645305](https://alnk-blog-pictures.oss-cn-shenzhen.aliyuncs.com/blog-pictures/image-20210817110645305.png)  


