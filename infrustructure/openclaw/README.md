# openclaw

OpenClaw Gateway。镜像 `ghcr.io/openclaw/openclaw:latest`。

`make up-docker` 会启动：

- `openclaw-init`：一次性检查 `/home/node/.openclaw/openclaw.json`。已有 `gateway.mode` 则直接退出；缺失或无法解析时执行 `node dist/index.js setup --baseline`。无网络（`network_mode: none`）。
- `openclaw-gateway`：等 init 成功后执行 `gateway --bind lan --port 18789`。容器名 `openclaw-gateway`，网络别名 `openclaw`。

`openclaw-cli` 在 profile `cli` 里，不会随 `make up-docker` 启动。Gateway 起来之后：

```bash
docker compose -p openclaw -f compose.yml --env-file .env --profile cli run --rm openclaw-cli dashboard --no-open
```

## 启动和停止

先创建 `general` 网络，填好下面的 token，再在本目录执行：

```bash
make up-docker
make down-docker
```

Podman：`make up-podman`、`make down-podman`。

## 配置

`.env`：`NETWORK_NAME=general`，`ENV_FILE=./.openclaw.env`。

`.openclaw.env` 传入上述容器。路径类变量已经是容器内路径，与卷挂载一致：

| 变量 | 作用 |
|---|---|
| `HOME`、`OPENCLAW_HOME` | `/home/node`。 |
| `TERM`、`TZ`、`BROWSER` | 终端、时区、浏览器命令。`BROWSER` 现为 `echo`。 |
| `OPENCLAW_STATE_DIR`、`OPENCLAW_CONFIG_DIR` | `/home/node/.openclaw`。 |
| `OPENCLAW_CONFIG_PATH` | `/home/node/.openclaw/openclaw.json`。 |
| `OPENCLAW_WORKSPACE_DIR` | `/home/node/.openclaw/workspace`。 |
| `OPENCLAW_GATEWAY_PORT` | `18789`，与 compose 里 `--port` 一致。 |
| `OPENCLAW_GATEWAY_TOKEN` | 必填。`--bind lan` 必须带鉴权，留空会退出（exit 78）。在本机执行 `openssl rand -hex 32` 生成后填入。不要使用文档或示例里的 token，Gateway 会拒绝启动。 |

文件末尾有可选的模型供应商变量，默认被注释：`OPENAI_API_KEY`、`ANTHROPIC_API_KEY`、`GEMINI_API_KEY`。需要时自行填写，不要把密钥写进文档。

卷：`openclaw_state` → `/home/node/.openclaw`，`openclaw_auth` → `/home/node/.config/openclaw`。Gateway 内存限制 2G。`extra_hosts` 含 `host.docker.internal:host-gateway`。

## 端口和依赖

- `18789` Gateway
- `18790` 同容器映射，compose 未在 command 里再指定用途

不依赖本仓库其他基础设施。`infrustructure/tailscale/serve.json` 会把 HTTPS 反代到 `http://openclaw:18789`，那是 Tailscale 对本服务的依赖，不是本服务的依赖。
