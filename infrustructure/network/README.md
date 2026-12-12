### 使用本 compose 来初始化一个 docker bridge 网络，供其他容器使用

#### 网络名称
`general`

其他 `infrustructure` 服务的 `.env` 里 `NETWORK_NAME` 指向这个名字，并且 `compose.yml` 把该网络标成 `external: true`。服务起来之前先创建网络。

#### 启动

在本目录执行：

```bash
make new          # docker network create general
make new-podman   # podman network create general
```

没有单独的停止目标。不再使用时：

```bash
docker network rm general
# 或
podman network rm general
```

仍有容器连在 `general` 上时，删除会失败。先停掉这些服务。

本目录没有 env 文件，也没有要填的配置。
