# jaeger

Jaeger 追踪收集与查询。镜像 `bitnami/jaeger:latest`，容器名和网络别名都是 `jaeger`。

## 启动和停止

先创建 `general` 网络。使用 Elasticsearch 存储时，先启动 `../elastic`。然后在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

`compose.yml` 里对 elastic 的 `depends_on` 是注释掉的，本服务不会自动等待 Elasticsearch 健康。

## 配置

`.env` 只有 `NETWORK_NAME`（`general`）和 `ENV_FILE`（`./.jaeger.env`）。

`.jaeger.env` 传入容器：

| 变量 | 作用 |
|---|---|
| `SPAN_STORAGE_TYPE` | 存储类型。注释里写了可选 `cassandra`、`kafka`、`badger`、`memory`、`elasticsearch`。当前值为 `elasticsearch`。 |
| `JAEGER_USERNAME`、`JAEGER_PASSWORD` | Jaeger 自己的账号和密码。密码改成你自己的，不要沿用仓库示例。 |
| `ES_USERNAME`、`ES_PASSWORD` | 连接 Elasticsearch 的账号和密码，须与 elastic 服务里的密码一致。 |
| `ES_SERVER_URLS` | Elasticsearch 地址。当前为 `http://elastic:9200`。 |
| `ES_TAGS_AS_FIELDS_ALL` | 是否把 tag 展成字段。 |
| `COLLECTOR_ZIPKIN_HOST_PORT` | Zipkin 收集端口，当前 `:9411`。 |

日志卷为 `jaeger_logs`。内存限制 512M。

## 端口

| 宿主机 | 用途 |
|---|---|
| `5775/udp` | agent zipkin thrift compact（镜像默认暴露） |
| `6831/udp`、`6832/udp` | agent jaeger thrift |
| `5778/tcp` | agent 配置 |
| `16686/tcp` | 查询 UI |
| `14268/tcp` | collector HTTP |
| `14250/tcp` | collector gRPC |
| `9411/tcp` | Zipkin，对应 `COLLECTOR_ZIPKIN_HOST_PORT` |

依赖：`SPAN_STORAGE_TYPE=elasticsearch` 时依赖已启动的 `elastic`。
