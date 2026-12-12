# kafka

单节点 Kafka（KRaft，无 ZooKeeper）。镜像 `bitnami/kafka:4.0`，容器名和网络别名都是 `kafka`。

## 启动和停止

先创建 `general` 网络，再在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

三节点见 `../kafka-cluster`。

## 配置

`.env`：`NETWORK_NAME=general`，`ENV_FILE=./.kafka.env`。

`.kafka.env` 传入容器，当前是单节点 controller+broker：

| 变量 | 当前含义 |
|---|---|
| `KAFKA_CFG_NODE_ID` | 节点 id，`0`。 |
| `KAFKA_CFG_PROCESS_ROLES` | `controller,broker`。 |
| `KAFKA_CFG_CONTROLLER_QUORUM_VOTERS` | `0@kafka:9093`。 |
| `KAFKA_CFG_LISTENERS` | `PLAINTEXT://:9092` 与 `CONTROLLER://:9093`。 |
| `KAFKA_CFG_ADVERTISED_LISTENERS` | `PLAINTEXT://:9092`。 |
| `KAFKA_CFG_LISTENER_SECURITY_PROTOCOL_MAP` | 两个监听都是 `PLAINTEXT`。 |
| `KAFKA_CFG_CONTROLLER_LISTENER_NAMES` | `CONTROLLER`。 |
| `KAFKA_CFG_INTER_BROKER_LISTENER_NAME` | `PLAINTEXT`。 |

数据卷 `kafka_data` 挂到 `/bitnami`。内存限制 1G。

## 端口

宿主机 `9092` 映射容器 `9092`。控制器 `9093` 只在容器内，未映射到宿主机。

不依赖本仓库其他服务。
