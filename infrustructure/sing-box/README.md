# sing-box

sing-box。镜像 `ghcr.io/sagernet/sing-box:latest`，容器名 `sing-box`。

使用宿主机网络（`network_mode: host`），并挂载 `/dev/net/tun`，增加 `NET_ADMIN`。启动命令：

```text
-D /var/lib/sing-box -c /etc/sing-box/config.json -C /etc/sing-box/conf run
```

## 启动和停止

在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

因为是 host 网络，不需要也不使用 `general`。`.env` 里虽有 `NETWORK_NAME=general`，`compose.yml` 没有引用它。

## 配置

`.env` 的 `ENV_FILE=./.app.env`。`.app.env` 是空文件，经 `env_file` 传入容器。

配置在目录 `server/`，挂到容器 `/etc/sing-box`：

| 路径 | 作用 |
|---|---|
| `server/config.json` | 主配置。当前只有日志、空 dns、direct/block 出站。 |
| `server/conf/h2.json` | 额外入站，`listen_port` 为 `37794`。 |
| `server/conf/vless-reality.json` | 额外入站，`listen_port` 为 `37953`。 |
| `server/certs/` | 证书和私钥。不要把密钥内容抄进文档或另存一份到仓库外的说明里。 |

改监听和协议时直接改这些 JSON。证书需要更换时替换 `server/certs/` 里的文件，不要把私钥写进 README。

日志目录使用卷 `sing-box_data`，挂到 `/var/lib/sing-box`（`config.json` 里的 access log 也在这里）。CPU 限制 0.5，内存限制 256MB。

## 端口和依赖

无端口映射。实际监听以 `server/config.json` 和 `server/conf/*.json` 为准，直接绑在宿主机上。不依赖本仓库其他服务。
