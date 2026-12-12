# kafka-cluster

三节点 Kafka（KRaft）。镜像 `bitnami/kafka:4.0`，容器 `kafka0`、`kafka1`、`kafka2`，网络别名同名。

## 启动和停止

先创建 `general` 网络，再在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

单节点见 `../kafka`。

## 配置

`.env`：

| 变量 | 作用 |
|---|---|
| `NETWORK_NAME` | `general`。 |
| `ENV_FILE_0`、`ENV_FILE_1`、`ENV_FILE_2` | 分别指向 `./.kafka0.env`、`./.kafka1.env`、`./.kafka2.env`。 |

三个 env 的差别是 `KAFKA_CFG_NODE_ID`（0、1、2）。其余相同：

| 变量 | 作用 |
|---|---|
| `KAFKA_CFG_PROCESS_ROLES` | `controller,broker`。 |
| `KAFKA_CFG_CONTROLLER_QUORUM_VOTERS` | `0@kafka0:9093,1@kafka1:9093,2@kafka2:9093`。 |
| `KAFKA_KRAFT_CLUSTER_ID` | 三个节点必须相同。换集群时改成你自己生成的 id，三个文件一起改。 |
| `KAFKA_CFG_LISTENERS` | `PLAINTEXT://:9092,CONTROLLER://:9093`。 |
| `KAFKA_CFG_ADVERTISED_LISTENERS` | `PLAINTEXT://:9092`。 |
| `KAFKA_CFG_LISTENER_SECURITY_PROTOCOL_MAP` | 均为 `PLAINTEXT`。 |
| `KAFKA_CFG_CONTROLLER_LISTENER_NAMES` | `CONTROLLER`。 |
| `KAFKA_CFG_INTER_BROKER_LISTENER_NAME` | `PLAINTEXT`。 |
| `KAFKA_CFG_OFFSETS_TOPIC_REPLICATION_FACTOR` | `3`。 |
| `KAFKA_CFG_TRANSACTION_STATE_LOG_REPLICATION_FACTOR` | `3`。 |
| `KAFKA_CFG_TRANSACTION_STATE_LOG_MIN_ISR` | `2`。 |

数据卷：`kafka_0_data`、`kafka_1_data`、`kafka_2_data`，挂到 `/bitnami/kafka`。

## 端口

每个服务只写了 `"9092"`，没有固定宿主机端口，由 Docker 分配。容器之间用 `kafka0` / `kafka1` / `kafka2` 和 `9093` 组成控制器仲裁。

不依赖本仓库其他服务。
