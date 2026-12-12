# nats

NATS 2。镜像 `bitnami/nats:2`，容器名 `nats`。

## 启动和停止

在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

## 配置

`.env`：`NETWORK_NAME=general`，`ENV_FILE=./.nats.env`。

`.nats.env` 是空文件，仍通过 `env_file` 传入容器。要加 Bitnami NATS 变量时写在这个文件里，不要把密钥写进 README。

`compose.yml` 声明了外部网络 `general` 和卷 `nats_data`，但 `nats` 服务本身没有 `networks`，也没有把 `nats_data` 挂进容器。因此当前这个服务不会加入 `general`，数据也不在该卷上。

内存限制 512M。

## 端口

- `4222` 客户端
- `6222` 集群路由
- `8222` 监控

按当前 compose，不依赖其他服务。
