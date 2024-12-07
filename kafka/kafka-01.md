```
kafka启动
运行kafka需要使用Zookeeper，所以你需要先启动Zookeeper，
如果你没有Zookeeper，你可以使用kafka自带打包和配置好的Zookeeper

进入到kafka的目录
启动zookeeper
bin/zookeeper-server-start.sh config/zookeeper.properties

启动kafka
bin/kafka-server-start.sh config/server.properties &

### 测试命令消息发送
### 创建topic
./bin/kafka-topics.sh --create --zookeeper 192.168.3.121:2181 --partitions 3 --replication-factor 1 --topic  messagetest

### 发送消息:注意,是9092端口
./bin/kafka-console-producer.sh --broker-list  192.168.3.121:9092 --topic  messagetest

### 其他kafka接受消息
./bin/kafka-console-consumer.sh --zookeeper 192.168.3.121:2181 --topic messagetest --from-beginning

./bin/kafka-console-consumer.sh --zookeeper 192.168.3.121:2181 --topic web_log --from-beginning

./bin/kafka-console-consumer.sh --bootstrap-server=127.0.0.1:9092 --topic=web_log --from-beginning
```

