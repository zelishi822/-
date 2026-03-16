#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/YaoFANGUK/video-subtitle-remover.git"
INSTALL_DIR="${1:-$HOME/video-subtitle-remover}"
PYTHON_BIN="${PYTHON_BIN:-python3}"

log() { printf '\n[video-subtitle-remover] %s\n' "$*"; }

command -v git >/dev/null 2>&1 || { echo "需要 git，请先安装。"; exit 1; }

if [ ! -d "$INSTALL_DIR/.git" ]; then
  log "克隆仓库到: $INSTALL_DIR"
  git clone "$REPO_URL" "$INSTALL_DIR"
else
  log "检测到已有仓库，执行 git pull"
  git -C "$INSTALL_DIR" pull --ff-only
fi

cd "$INSTALL_DIR"

if [ -f docker-compose.yml ] || [ -f docker-compose.yaml ] || [ -f compose.yml ] || [ -f compose.yaml ]; then
  COMPOSE_FILE=""
  for f in docker-compose.yml docker-compose.yaml compose.yml compose.yaml; do
    if [ -f "$f" ]; then
      COMPOSE_FILE="$f"
      break
    fi
  done

  if command -v docker >/dev/null 2>&1; then
    log "检测到 $COMPOSE_FILE，使用 Docker Compose 部署"
    docker compose -f "$COMPOSE_FILE" up -d --build
    log "部署完成，可用 docker compose ps 查看状态"
    exit 0
  else
    log "检测到 Compose 文件，但未安装 docker，改为尝试源码部署"
  fi
fi

command -v "$PYTHON_BIN" >/dev/null 2>&1 || { echo "未找到 $PYTHON_BIN，请安装 Python 3.10+。"; exit 1; }

if [ ! -d .venv ]; then
  log "创建虚拟环境 .venv"
  "$PYTHON_BIN" -m venv .venv
fi

# shellcheck disable=SC1091
source .venv/bin/activate
pip install --upgrade pip setuptools wheel

if [ -f requirements.txt ]; then
  log "安装依赖 requirements.txt"
  pip install -r requirements.txt
else
  log "未找到 requirements.txt，跳过依赖安装"
fi

if [ -f app.py ]; then
  log "检测到 app.py，尝试启动服务"
  nohup python app.py > run.log 2>&1 &
elif [ -f main.py ]; then
  log "检测到 main.py，尝试启动服务"
  nohup python main.py > run.log 2>&1 &
else
  log "未识别入口脚本，请手动查看项目 README。"
  exit 0
fi

log "服务已后台启动，日志文件: $INSTALL_DIR/run.log"
log "如需停止：pkill -f 'python (app|main).py'"
