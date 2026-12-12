# tailscale

Tailscale 节点，并把本机 HTTPS 反代到 OpenClaw Gateway。镜像 `tailscale/tailscale:stable`，容器名和网络别名都是 `tailscale`。

## 启动和停止

先创建 `general` 网络。`serve.json` 把流量转到 `openclaw:18789`，因此要先让 `../openclaw` 在同一网络上运行。然后在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

## 配置

`.env`：`NETWORK_NAME=general`，`ENV_FILE=./.tailscale.env`。

`.tailscale.env`：

| 变量 | 作用 |
|---|---|
| `TS_AUTHKEY` | 留空时容器能起来，但不会加入 tailnet。到 https://login.tailscale.com/admin/settings/keys 生成。长期在线的节点不要勾选 Ephemeral。密钥只在生成时显示一次，只写进这个 env 文件。 |
| `TS_STATE_DIR` | `/var/lib/tailscale`，对应卷 `tailscale_state`。 |
| `TS_SERVE_CONFIG` | `/config/serve.json`。compose 把本目录 `serve.json` 只读挂到这里。 |
| `TS_USERSPACE` | `false`。需要 `/dev/net/tun`，compose 已挂载该设备并加上 `NET_ADMIN`、`NET_RAW`。 |
| `TS_HOSTNAME` | `tailscale`。compose 的 `hostname` 也是 `tailscale`。 |

`serve.json` 当前开启 TCP 443 HTTPS，并把 `${TS_CERT_DOMAIN}:443` 的 `/` 反代到 `http://openclaw:18789`。这是 Tailscale 在运行时替换的证书域名占位，不要改成真实密钥。

内存限制 256M。

## 端口和依赖

compose 没有 `ports` 映射。依赖：

- 外部网络 `general`
- 已运行的 OpenClaw Gateway（网络别名 `openclaw`，端口 `18789`）
- 有效的 `TS_AUTHKEY`（否则不会加入 tailnet）
