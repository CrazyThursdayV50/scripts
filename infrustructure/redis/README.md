# redis

Redis。镜像 `redis:8.2.2`，容器名和网络别名都是 `redis`。

## 启动和停止

先创建 `general` 网络，再在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

## 配置

`.env`：`NETWORK_NAME=general`，`ENV_FILE=./.redis.env`。

`.redis.env` 经 `env_file` 传入容器，当前是：

| 变量 | 当前值的含义 |
|---|---|
| `ALLOW_EMPTY_PASSWORD` | `yes`。文件注释写明只建议开发环境使用。 |
| `REDIS_DISABLE_COMMANDS` | `FLUSHDB,FLUSHALL`。 |

镜像是官方 `redis`，不是 Bitnami。官方镜像不读取这两项来关闭口令或禁用命令；compose 也没有 `command` 去改 `redis-server` 参数。默认即无口令。若要改持久化或口令，需要改 `compose.yml` 的启动参数，而不是只改这两行。

数据卷 `redis_data` 挂到 `/data`。内存限制 1G。

## 端口

宿主机 `6379`。不依赖本仓库其他服务。
