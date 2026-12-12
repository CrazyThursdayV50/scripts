# caddy

反向代理和静态站点入口。镜像 `caddy:latest`，容器名 `caddy`，在 `general` 网络上的别名也是 `caddy`。

## 启动和停止

先按 `../network/README.md` 创建 `general`，再在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

## 配置

`.env`（Compose 插值）：

| 变量 | 作用 |
|---|---|
| `NETWORK_NAME` | 外部网络名，现为 `general`。 |
| `ENV_FILE` | 指向 `./.caddy.env`。`compose.yml` 没有 `env_file`，这个变量目前不会被读入容器。 |
| `CADDY_PATH` | 本机数据目录，现为 `${HOME}/data/docker/caddy`。 |
| `CADDY_FILE_PATH` | 挂到容器 `/etc/caddy`。现与 `CADDY_PATH` 相同。 |
| `CADDY_CONFIG` | 现为 `${CADDY_PATH}/config`。`compose.yml` 未引用。 |

把 Caddyfile 放进 `CADDY_FILE_PATH` 指向的目录。`.caddy.env` 目前是空文件。

站点、数据和配置分别用命名卷 `caddy_site`（`/srv`）、`caddy_data`（`/data`）、`caddy_conf`（`/config`）。

## 端口

- `80/tcp`
- `443/tcp`
- `443/udp`

不依赖本仓库里的其他容器。
