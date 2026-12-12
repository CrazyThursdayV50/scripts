# scripts

本机开发和私有化部署用的脚本与基础设施 Compose。这里放 Docker / Podman 服务、证书和密钥生成、以及少量本机工具安装脚本。

## 目录

| 路径 | 内容 |
|---|---|
| `infrustructure/` | 各服务的 `compose.yml`、`Makefile` 和 env。服务之间通过外部网络 `general` 互访。 |
| `infrustructure/network/` | 创建 `general` 网络。其他服务启动前先做这一步。 |
| `cert/` | 私有化部署用的双向 TLS 证书生成。 |
| `keypair/ed25519/` | 用 OpenSSL 生成 ed25519 密钥对（`./gen.sh`）。 |
| `golang/` | Go 交叉编译 Dockerfile（`cross.Dockerfile`、`local.Dockerfile`）和 `tools.sh`（安装 gopls、goimports）。 |
| `shell/docker/`、`shell/podman/` | Compose 的 up / down / stop 等脚本。各服务 Makefile 调用这里，一般不用直接跑。 |
| `shell/tools/` | 本机小工具：git 提交者改写、delta 安装、homebrew 源切换、下载脚本。 |
| `tools/delta/` | git-delta 的安装与配置入口，说明见 `tools/delta/README.md`。 |

## 共通用法

依赖：本机已安装 Docker 或 Podman，以及对应的 Compose。

1. 创建网络（只需一次）：

```bash
cd infrustructure/network
make new          # docker network create general
# 或
make new-podman   # podman network create general
```

2. 进入某个服务目录，按该目录 README 填好 env，然后：

```bash
make up-docker
make down-docker
```

Podman 对应目标是 `make up-podman` 和 `make down-podman`。

`up-*` 会调用 `shell/docker/compose/up.sh` 或 `shell/podman/compose/up.sh`：

```text
compose -p <服务名> -f compose.yml --env-file .env up -d
```

`down-*` 在当前目录执行 `compose -p <服务名> down`。因此要在该服务目录里执行 make。

`down` 会删掉该 Compose 项目的容器和网络，命名卷是否删除取决于本机 Compose 的默认行为；数据卷在各 `compose.yml` 里声明为 local driver。

## 配置怎么填

每个服务目录通常有两层文件：

- `.env`：给 Compose 插值。常见项是 `NETWORK_NAME`（各服务现为 `general`，须与 `infrustructure/network` 创建的网络同名）以及 `ENV_FILE`（指向容器的 env 文件）。
- `.<服务>.env`：由 `compose.yml` 的 `env_file` 传入容器。密码、token 写在这里，不要写进文档或提交新的密钥。

留空的项表示启动前必须自己填。生成方式写在对应服务 README 和该 env 文件的注释里。已有示例值的项按自己的环境修改；不要把真实密钥提交到仓库。

各服务的端口、依赖和要改的文件见 `infrustructure/<服务>/README.md`。
