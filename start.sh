#!/bin/bash
# 小火龙数学进化论 · 本地启动脚本
# 作用：确保本地静态服务器在运行，然后用浏览器打开应用。
DIR="$(cd "$(dirname "$0")" && pwd)"
PORT=8000
URL="http://127.0.0.1:${PORT}/"

# 若本地服务器未运行，则后台启动
if ! curl -s -o /dev/null "${URL}"; then
  cd "$DIR" || exit 1
  nohup python3 -m http.server "${PORT}" --bind 127.0.0.1 \
    >/tmp/mathdragon-server.log 2>&1 &
  sleep 1
fi

# 优先复用已开启的 Chrome（CDP 调试端口），否则走系统默认浏览器
if curl -s -o /dev/null http://127.0.0.1:9222/json/version; then
  curl -s -X PUT "http://127.0.0.1:9222/json/new?${URL}" >/dev/null
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "${URL}"
elif command -v chromium >/dev/null 2>&1; then
  chromium "${URL}" >/dev/null 2>&1 &
else
  echo "请在浏览器访问: ${URL}"
fi
