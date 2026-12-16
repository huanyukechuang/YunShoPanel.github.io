#!/bin/bash
# 云枢面板一键安装 / 更新脚本
# 用法: bash install.sh           # 交互菜单
#       bash install.sh install   # 全新安装
#       bash install.sh upgrade   # 升级安装（--force 覆盖）
set -e

REPO="hykc-information/yun-sho-panel"
API_URL="https://gitee.com/api/v5/repos/${REPO}/releases/latest"

ARCH=$(uname -m)
case "$ARCH" in
  x86_64|amd64) PKG_ARCH="amd64" ;;
  aarch64|arm64) PKG_ARCH="arm64" ;;
  *) echo "不支持的架构: $ARCH"; exit 1 ;;
esac

echo "检测到架构: $PKG_ARCH"
echo "正在获取最新版本..."

API_JSON=$(curl -fsSL "$API_URL")
TAG=$(echo "$API_JSON" | grep -o '"tag_name":"[^"]*"' | cut -d'"' -f4)
if [ -z "$TAG" ]; then
  echo "获取最新版本失败"
  exit 1
fi
echo "最新版本: $TAG"

DL_URL=$(echo "$API_JSON" | grep -o '"browser_download_url":"[^"]*"' | cut -d'"' -f4 | grep "linux-${PKG_ARCH}.tar.gz" | head -1)
if [ -z "$DL_URL" ]; then
  echo "未找到 linux-${PKG_ARCH} 的安装包"
  exit 1
fi
echo "下载地址: $DL_URL"

WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"

curl -L -o yunsho-panel.tar.gz "$DL_URL"
tar -xzf yunsho-panel.tar.gz

DIR_NAME=$(find . -maxdepth 1 -type d -name "yunsho-panel-*" | head -1)
if [ -z "$DIR_NAME" ] || [ ! -d "$DIR_NAME" ]; then
  echo "解压后未找到安装目录"
  exit 1
fi

cd "$DIR_NAME"
find . -type f \( -name "*.sh" -o -name "*.service" -o -name "*.env" \) -exec sed -i 's/\r$//' {} + 2>/dev/null || true

echo ""
echo "================================"
echo "  云枢面板 安装 / 升级 向导"
echo "  版本: $TAG"
echo "================================"
echo "1) 全新安装"
echo "2) 升级安装 (--force 覆盖)"
echo "0) 退出"
MODE="${1:-}"
if [ "$MODE" = "install" ]; then CHOICE=1
elif [ "$MODE" = "upgrade" ]; then CHOICE=2
else
  echo -n "请选择 [0/1/2]: "
  read -r CHOICE
fi

case "$CHOICE" in
  1)
    echo "执行全新安装..."
    bash scripts/install.sh
    ;;
  2)
    echo "执行升级安装 (--force)..."
    bash scripts/install.sh --force
    ;;
  0)
    echo "已取消"
    cd /
    rm -rf "$WORK_DIR"
    exit 0
    ;;
  *)
    echo "无效选择"
    cd /
    rm -rf "$WORK_DIR"
    exit 1
    ;;
esac

cd /
rm -rf "$WORK_DIR"
