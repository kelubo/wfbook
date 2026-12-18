# TeamIDE 终端与数据库管理工具

[TOC]

## 说明

整理自一篇开源工具推荐文章（今日头条截图，2023-11-21），原文标题称其"可以对 Xshell、MobaXterm 说拜拜"。
此处只取功能事实，去掉宣传性措辞；截图未留存。

## 定位

TeamIDE（Team · IDE）是一款开源的一站式开发运维工具，把数据库客户端、SSH/FTP、Redis、
Zookeeper、Kafka、Elasticsearch、MongoDB 等管理功能集成在单一界面，减少多工具切换。
服务端用 Go 开发、前端 Vue、客户端 Electron；采用 Apache-2.0 协议。

## 功能模块

| 模块 | 主要能力 |
|------|----------|
| 终端 | 配置 SSH 连接远程服务器，支持 rz/sz（rz 批量上传）、本地终端、节点终端 |
| 数据库 | MySQL、Oracle、金仓、达梦、神通、SQLite、ODBC 等；库表增删改查、SQL 执行面板、在线建表、导出 SQL |
| Redis | 键值搜索、模糊查询、增删改；字符串/哈希/列表/集合值编辑 |
| Zookeeper | 单机/集群增删改查、批量删除 |
| Kafka | 主题增删改查、推送/消费/删除消息 |
| Elasticsearch | 索引增删改查、数据操作、索引迁移 |
| MongoDB | 库/集合/索引管理、数据增删改查 |
| FTP | 上传下载、移动、重命名、删除、批量传输 |
| 节点 | 多服务器间网络透传，内外网互通 |
| 小工具 | JSON/YAML 转换、时间戳转换、Base64/MD5、二维码生成 |
| SSH 隧道 | MySQL/Redis/Zookeeper 可经 SSH 隧道连接 |

## 运行方式

- **单机版**：下载客户端安装包运行，无需配置文件，数据与日志存于用户目录（Arm 架构暂无安装包；单机版需本机有 Chrome）。
- **服务器版**：下载 server 包或 Docker 部署，适合团队通过浏览器访问，需配置文件，数据存于程序同级目录。

> 相关项目：`github.com/team-ide/teamide`。功能清单据项目 README 核对，与原文介绍一致。
