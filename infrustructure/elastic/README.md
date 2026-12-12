# elastic

单节点 Elasticsearch。镜像 `bitnami/elasticsearch:latest`，容器名和网络别名都是 `elastic`。

## 启动和停止

先创建 `general` 网络，再在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

## 配置

`.env`：

| 变量 | 作用 |
|---|---|
| `NETWORK_NAME` | 外部网络名，现为 `general`。 |
| `ENV_FILE` | 容器 env 文件，现为 `./.elastic.env`。 |
| `ES_PASSWORD` | 健康检查用的 `elastic` 用户密码。须与 `.elastic.env` 里的 `ELASTICSEARCH_PASSWORD` 相同。改成你自己的密码，不要沿用仓库里的示例。 |

`.elastic.env` 由 `env_file` 传入容器。需要按环境修改的主要是：

| 变量 | 作用 |
|---|---|
| `ELASTICSEARCH_NODE_NAME` | 节点名。 |
| `ELASTICSEARCH_CLUSTER_NAME` | 集群名。 |
| `ELASTICSEARCH_BIND_ADDRESS` | 监听地址。 |
| `ELASTICSEARCH_HTTP_PORT_NUMBER` | HTTP 端口，现为 `9200`，与端口映射一致。 |
| `ELASTICSEARCH_TRANSPORT_PORT_NUMBER` | 传输端口，现为 `9300`。compose 未把 9300 映射到宿主机。 |
| `ELASTICSEARCH_ENABLE_SECURITY` | 是否开启安全。 |
| `ELASTICSEARCH_HEAP_SIZE`、`ES_JAVA_OPTS`、`ELASTICSEARCH_MAX_ALLOWED_MEMORY` | 堆和内存上限。compose 另有 `mem_limit: 2G`。 |
| `ELASTICSEARCH_PASSWORD` | `elastic` 用户密码，与 `.env` 的 `ES_PASSWORD` 保持一致。 |

其余项（卷目录、是否专用节点、REST/传输 TLS）保持文件中的现有值，除非你知道 Bitnami 镜像如何使用它们。

数据、插件、日志使用命名卷 `elastic_data`、`elastic_plugins`、`elastic_logs`。

## 端口和依赖

宿主机 `9200`。Jaeger 在 `.jaeger.env` 里把 `ES_SERVER_URLS` 指到 `http://elastic:9200`，因此 Jaeger 要和本服务在同一 `general` 网络上。
