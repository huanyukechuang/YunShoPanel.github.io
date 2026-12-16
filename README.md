# YunSho-Panel

#### 介绍
云枢面板 — YunSho Panel 发行仓库。单二进制部署的服务器运维管理台，节点管理、SSH 终端、文件管理、应用商店、监控告警一体化，Web + 移动端双端体验。

#### 软件架构
Go 1.27 静态编译单二进制，`//go:embed web` 内嵌前端资源。HTTP 服务默认端口 18091，零运行时依赖。移动端 Flutter 原生应用，Android / iOS 双端。

```
yunsho-server (Go 单二进制)
  ├── 内嵌 Web 前端 (index.html + assets)
  ├── 内嵌移动端 PWA (/m/)
  ├── API 路由 (/api/*)
  └── WebSocket 终端 (/api/terminal/ws)
```

#### 安装教程
1. 从 Releases 下载对应平台压缩包（Linux amd64 / ARM64 tar.gz，Windows exe）
2. 解压到目标目录，运行 `./yunsho-server -data /opt/yunsho/data`（Windows 直接双击 exe）
3. 浏览器打开 `http://你的IP:18091`，完成初始管理员设置

#### 使用说明
1. 面板启动后通过「节点管理 → 添加节点」接入 SSH 远程节点或本机直连
2. 节点自动探测能力位（Shell / Docker / systemd / 防火墙等），决定可见功能范围
3. 浏览器内嵌 SSH 终端、在线文件管理、应用商店安装、监控告警一站式运维
4. 移动端 APP 扫码或手动填写面板地址登录，支持离线缓存与连接自动重试
