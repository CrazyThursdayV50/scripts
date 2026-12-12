# mysql

MySQL 8.4。容器名和网络别名都是 `mysql`。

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
| `NETWORK_NAME` | `general`。 |
| `ENV_FILE` | `./.mysql.env`，作为 `env_file` 传入容器。 |
| `MYSQL_INIT_DIR` | 挂到 `/docker-entrypoint-initdb.d`。现为 `./sqls`。首次初始化数据目录时，镜像会执行其中的 SQL。当前 `sqls/Schema.sql` 会 `CREATE DATABASE IF NOT EXISTS mysql-schema`。 |
| `PODMAN_USERNS` | 现为 `keep-id`。Compose 文件未引用这个键，它只是 `.env` 里的一项。 |

`.mysql.env`：

| 变量 | 作用 |
|---|---|
| `MYSQL_ROOT_USER` | 现为 `root`。 |
| `MYSQL_ROOT_PASSWORD` | root 密码。改成你自己的，不要沿用仓库示例。 |
| `ALLOW_EMPTY_PASSWORD` | 现为 `no`。 |
| `MYSQL_BIND_ADDRESS` | 现为 `0.0.0.0`。 |
| `PODMAN_USERNS` | 现为 `keep-id`。 |

官方 `mysql:8.4` 镜像识别的是 `MYSQL_ROOT_PASSWORD`（以及 `MYSQL_ALLOW_EMPTY_PASSWORD` 等 `MYSQL_` 前缀变量）。数据卷 `mysql_data` 挂到 `/var/lib/mysql`。内存限制 1.5G。健康检查在 compose 里被注释掉了。

## 端口

宿主机 `3306`。不依赖本仓库其他服务。
