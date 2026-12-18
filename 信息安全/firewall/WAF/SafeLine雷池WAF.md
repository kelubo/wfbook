# SafeLine（雷池）WAF

[TOC]

## 说明

整理自一篇国产开源 WAF 推荐文章（今日头条截图，2023-11-24）。原图为营销性文章，
此处只取可核验的技术要点与选型参数，去掉宣传性措辞；截图未留存。

## 定位与原理

SafeLine（雷池）是长亭科技开源的 Web 应用防火墙（WAF），作为反向代理接入，保护网站免受攻击。
其核心检测能力基于**智能语义分析算法**（无规则引擎）：
通过语义分析解析攻击的行为模式来识别并拦截攻击，而非依赖特征规则匹配，
因此对未知特征的 0day 攻击也具备检测能力。流量处理引擎基于 Nginx 开发。

> WAF（Web Application Firewall）工作在应用层，对 HTTP/HTTPS 协议的 Web 应用做防护，
> 可拦截 SQL 注入、XSS、文件包含等攻击；与传统网络防火墙侧重不同。

## 与传统 WAF 对比（原文表格，措辞已 neutralize）

| 维度 | 传统 WAF | SafeLine |
|------|----------|----------|
| 上手 | 配置复杂，容易出错 | 简单易用，屏蔽底层安全细节 |
| 费用 | 免费版功能不足，专业版昂贵 | 免费社区版，个人站点可用 |
| 性能 | 开销大，效果好坏依赖专业硬件 | 延迟不超过 1 ms，单核 TPS 2000+，无需专用硬件 |

## 部署要点

- 前置条件：安装 Docker 与 Compose V2。
- 安装：在目标目录执行官方 setup 脚本（`waf-ce.chaitin.cn/release/latest/setup.sh`），再 `docker compose up -d`。
- 管理界面：浏览器访问 `https://<host>:9443`，用支持 TOTP 的认证 App 扫码登录。
- 接入：添加站点后，将域名 DNS 指向雷池；若上游有 Nginx/负载均衡，则把其 upstream 指向雷池。
- 升级：执行 upgrade 脚本，服务会短暂重启、流量中断，需选合适时间窗。

## 来源与参考

- GitHub：`github.com/chaitin/safeline`（社区版开源）
- 官网：`waf-ce.chaitin.cn`
- 同目录另有 `WAF.md`，记录基于 ModSecurity + Comodo 规则的 Apache WAF 方案，可对照阅读。

> 性能数据（1 ms、单核 TPS 2000+）与"全球唯一亮相 Black Hat 军械库"等表述来自厂商与原文宣传，
> 选型时请以实测为准。
