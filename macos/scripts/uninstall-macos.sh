#!/usr/bin/env bash
# ============================================================================
# Antigravity-Proxy macOS 卸载与清理脚本 (uninstall-macos.sh)
# 停止并卸载 launchd 常驻中继，清理独立启动器与软链接（默认保留 config.json，加 --purge 全删）
# ============================================================================
set -euo pipefail

AGP_HOME="${AGP_HOME:-$HOME/.antigravity-proxy}"
APP_BUNDLE="${AGP_PROXY_APP:-$HOME/Applications/Antigravity (Proxy).app}"
LAUNCHD_LABEL="io.github.antigravity-proxy.relay"
PLIST_PATH="$HOME/Library/LaunchAgents/${LAUNCHD_LABEL}.plist"
PURGE=0

for arg in "$@"; do
  [[ "$arg" == "--purge" ]] && PURGE=1
done

USER_UID="$(id -u)"
if [[ -f "$PLIST_PATH" ]]; then
  launchctl bootout "gui/${USER_UID}/${LAUNCHD_LABEL}" 2>/dev/null || \
    launchctl bootout "gui/${USER_UID}" "$PLIST_PATH" 2>/dev/null || true
  rm -f "$PLIST_PATH"
  echo "[✓] 已停止并移除 LaunchAgent: ${PLIST_PATH}"
fi

pkill -f "$AGP_HOME/relay/agp-relay.js" 2>/dev/null || true
rm -rf "$APP_BUNDLE"
rm -f "$HOME/.local/bin/agy-acp-proxy" "$HOME/.local/bin/agy-proxy"

if [[ "$PURGE" == "1" ]]; then
  rm -rf "$AGP_HOME"
  echo "[✓] 已彻底清理 ${AGP_HOME}"
else
  rm -rf "$AGP_HOME/relay" "$AGP_HOME/bin" "$AGP_HOME/scripts" "$AGP_HOME/relay.json"
  echo "[✓] 已清理运行组件，保留配置文件与日志于 ${AGP_HOME}（如需全部删除请加 --purge）"
fi
