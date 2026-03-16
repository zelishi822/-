# video-subtitle-remover 本地部署说明

> 目标仓库：`https://github.com/YaoFANGUK/video-subtitle-remover`

我已经在当前目录提供了一键部署脚本：`deploy_video_subtitle_remover.sh`。

## 1) 快速部署（推荐）

```bash
chmod +x deploy_video_subtitle_remover.sh
./deploy_video_subtitle_remover.sh
```

默认会安装到：`$HOME/video-subtitle-remover`。

你也可以指定目录：

```bash
./deploy_video_subtitle_remover.sh /your/path/video-subtitle-remover
```

---

## 2) 脚本会自动做什么

1. 克隆（或更新）项目代码。
2. 若检测到 `docker-compose*.yml`，优先使用 `docker compose up -d --build` 部署。
3. 若没有 Docker Compose 环境，则回退到 Python 方式：
   - 创建 `.venv`
   - 安装 `requirements.txt`
   - 自动尝试运行 `app.py` 或 `main.py`
4. 输出日志到 `run.log`（后台运行模式）。

---

## 3) 常用运维命令

### 查看日志

```bash
tail -f ~/video-subtitle-remover/run.log
```

### 停止 Python 后台服务

```bash
pkill -f 'python (app|main).py'
```

### Docker 模式查看状态

```bash
cd ~/video-subtitle-remover
docker compose ps
```

---

## 4) 常见问题

- **拉取 GitHub 失败（网络问题）**
  - 可先手动下载 zip 包后解压到目标目录，再执行 Python 部署步骤。
- **依赖安装失败**
  - 先升级 pip：`python3 -m pip install -U pip`
  - 需要系统库时，优先安装 `ffmpeg`、`opencv` 相关依赖。
- **启动后打不开页面**
  - 检查 `run.log` 是否报端口占用或模型下载失败。

