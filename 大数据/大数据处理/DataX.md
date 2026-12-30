# DataX

> DataX 是阿里巴巴开源的**离线数据同步工具**，不是实时 CDC 工具；原生无 Web 管理页面，社区有 DataX-Web 等可视化封装。

## 1. 什么是 DataX

DataX 是阿里云 [DataWorks 数据集成](https://www.aliyun.com/product/bigdata/ide) 的开源版本，在阿里巴巴集团内部广泛用于离线数据同步，采用 **Apache License 2.0** 开源。

**架构（Framework + Plugin）**：DataX 把复杂的网状同步链路变成星型链路——以 DataX 作为中间传输载体，新增一种数据源只需对接 DataX，即可与已有数据源互通。

| 组件 | 职责 |
| --- | --- |
| Reader | 数据采集模块，从源端读数并发送给 Framework |
| Writer | 数据写入模块，从 Framework 取数并写入目的端 |
| Framework | 连接 Reader/Writer，处理缓冲、流控、并发、数据转换等核心问题 |

**运行模型**：一个同步作业称为 Job；Job 按源端切分策略拆成多个 Task，再由 Scheduler 按并发数组装为 TaskGroup（单组默认并发 5）；每个 Task 固定启动 `Reader → Channel → Writer` 线程。

**核心能力**：
- 强数据类型转换与脏数据探测、过滤、采集
- 三维流控：`channel`（并发）、`byte`、`record`（在 `job.setting.speed` 配置）
- Transformer 数据转换（脱敏、补全、过滤、Groovy 自定义函数）
- 线程级 / Task 级重试与 Failover
- 运行日志输出传输速度、进度、CPU、JVM/GC 信息

**边界**：开源版 DataX 是**离线批量同步**，不包含实时同步能力；实时同步与整库迁移、一键全增量等解决方案属于商业版 DataWorks 数据集成。

## 2. DataX 与 Apache Doris（重要澄清）

> ⚠️ 常见误解：认为「DataX 不支持 Doris」。**这是错误的**。
> DataX 官方 README 的「Support Data Channels」表中明确列出 `ApacheDoris`：Reader √、Writer √，对应 `dorisreader` 与 `doriswriter` 插件。

**doriswriter 原理**：缓存 Reader 读取的数据，拼接成 JSON（或 CSV）文本，通过 Doris 原生 **Stream Load** 批量导入；`loadUrl` 填 FE 节点的 `http_port`（默认 8030，可填多个轮询），`connection.jdbcUrl` 填 FE 的 MySQL 协议端口（默认 9030）用于执行 `preSql` / `postSql`。

**MySQL → Doris 作业示例**：

```json
{
  "job": {
    "content": [
      {
        "reader": {
          "name": "mysqlreader",
          "parameter": {
            "column": ["id", "amount", "note"],
            "connection": [{
              "jdbcUrl": ["jdbc:mysql://mysql-host:3306/source_db"],
              "table": ["source_table"]
            }],
            "username": "reader",
            "password": "<password>"
          }
        },
        "writer": {
          "name": "doriswriter",
          "parameter": {
            "loadUrl": ["doris-fe-75:8030"],
            "column": ["id", "amount", "note"],
            "username": "root",
            "password": "<password>",
            "flushInterval": 30000,
            "connection": [{
              "jdbcUrl": "jdbc:mysql://doris-fe-75:9030/target_db",
              "selectedDatabase": "target_db",
              "table": ["target_table"]
            }],
            "loadProps": { "format": "json", "strip_outer_array": true }
          }
        }
      }
    ],
    "setting": { "speed": { "channel": 1 } }
  }
}
```

常用参数：`maxBatchRows`（默认 500000）、`batchSize`（默认 104857600 字节）、`maxRetries`（默认 0）、`labelPrefix`（默认 `datax_doris_writer_`，与 UUID 拼成唯一 label 防重复导入）。

**与 Doris 原生迁移方案的关系**：DataX 适合「已有 DataX 调度体系、需要离线批量导入或复杂 ETL」的场景；若追求更少组件，Doris 4.x 的 JDBC Catalog（一次性）、Streaming Job（内置全量+Binlog 增量）或 Flink CDC 更直接。详见 `wfbook/网络服务/Database/Doris/Doris.md`。

## 3. 有 Web 管理页面吗

**原生 DataX 没有 Web 管理页面**，只有命令行入口（`bin/datax.sh` / `bin/datax.py` / `bin/datax.bat`）与终端运行日志。

社区在此基础上做了可视化调度封装：

| 方案 | 仓库 | 主要功能 |
| --- | --- | --- |
| **DataX-Web** | `WeiYe-Jing/datax-web`（及众多 fork） | 页面勾选数据源生成 JSON、任务与模板管理、集成二次开发 xxl-job 定时调度、执行器集群、实时日志与在线终止、增量同步（时间/主键/分区）、失败重试与邮件告警、执行器资源监控 |
| **DataX-Web-Plus** | `ericjrex/datax-web-plus` | 在 DataX-Web 基线上增加 OpenAPI 安全网关、批量任务迁移与改库、并发批量对账、行级过滤、多租户与 RBAC |

DataX-Web 典型环境要求（v2.1.2）：JDK 8、Python 2.7（Python 3 需替换 `datax/bin` 下三个脚本）、MySQL 5.7 或 PostgreSQL 作为元数据库。

**本机实践（房颤智慧病房项目）**：内网应用服务器 `192.168.191.174`（Ubuntu 24.04 LTS）部署 `datax-admin-2.1.2.jar` + `datax-executor`，安装目录 `/opt/datax/`，内置 JDK `/opt/datax/datax/jdk1.8.0_202`，控制台 `http://192.168.191.174:9527/index.html`，由 systemd 管理 `datax-admin`、`datax-executor` 两个服务，启动顺序为 datax-admin 就绪后再起 datax-executor。参见 `Work/1_房颤智慧病房/文档/3交付阶段-部署文档/README.md`。

## 4. 安装与运行要点

- 从 GitHub Releases 下载：`datax-v<版本>-<日期>.tar.gz` 完整版（约 1 GB，含全部插件依赖，离线/内网适用）；或 `datax-lite-v<版本>-<日期>.tar.gz` 轻量版（约 10 MB，首次运行需联网拉依赖，可用 `bin/datax.sh --warmup all` 预热）。
- 运行时支持 JDK 8~21；源码构建推荐 JDK 8（仓库自带 `./mvnw`）。
- 执行作业：`python bin/datax.py <job.json>` 或 `bin/datax.sh <job.json>`；Windows 用 `bin\datax.bat`。

## 5. DataX-Web 维护状态与替代方案

> 核实时间：2026-12-30（GitHub API）。**DataX-Web 已事实停更，但 DataX 引擎本体仍在活跃维护**——停的只是 Web 管理/调度层。

| 仓库 | 最后代码推送 | 未关闭 issue | Stars | 状态 |
| --- | --- | --- | --- | --- |
| `WeiYe-Jing/datax-web` | 2024-06-02 | 318 | 6019 | 事实停更；仓库未归档，无正式 EOL 声明 |
| `alibaba/DataX`（引擎本体） | 2026-12-30 | 25 | 17432 | 活跃维护 |

**安全风险**：社区加固项目 XinSync 称原版 DataX-Web 存在 RCE、IDOR、SQL 注入、命令注入、Log4Shell 等未修漏洞（B 级，来源为其自述；2 年无提交与 318 个未关闭 issue 为 A 级事实）。本机部署务必保持内网隔离，不要暴露公网。

**替代路线**：

| 路线 | 方案 | 最近推送 | 特点与风险 |
| --- | --- | --- | --- |
| 保留 DataX 引擎，换调度层 | **Apache DolphinScheduler** | 2026-12-30 | 14603 stars、Apache-2.0，自带完整 Web UI，原生支持 DataX / Shell / SQL 任务调度、依赖与告警；DataX JSON 仍需自行生成或模板化 |
| 保留 DataX 引擎，换加固 Web | **XinSync 信数通** | 2026-10-07 | DataX-Web v2.1.2 的安全加固 fork，修 15 个 CVE、31 处鉴权缝，兼容 9527 控制台；**AGPL-3.0、仅 3 stars**，社区极小 |
| 保留 DataX 引擎，增强 Web | **DataX-Web-Plus** | 2026-11-19 | OpenAPI 安全网关、批量对账、Schema 漂移、RBAC；MIT，但仅 1 star，刚起步 |
| 换同步引擎 | **Apache SeaTunnel** | 2026-12-29 | 9921 stars、Apache-2.0，批流一体，支持集群、upsert、CDC，弥补 DataX 单机/无 upsert 短板；Web 编排通常配合 DolphinScheduler |
| 换目标库原生能力 | **Doris 4.x Streaming Job** | — | 仅当目标是 Doris 时适用，内置全量 + Binlog 增量，无需 DataX / Flink / 独立 Web 平台 |

**选型建议**：已有 DataX-Web 内网任务可继续运行、不必立刻拆除；需要长期维护的调度平台优先 **DataX + DolphinScheduler** 或 **SeaTunnel + DolphinScheduler**；XinSync / DataX-Web-Plus 仅在安全需求强且能自行兜底时考虑。

### DolphinScheduler 与 DataX 的关系

**不能替代 DataX 本身，但能替代 DataX-Web**。两者不在同一层：DolphinScheduler 是分布式工作流调度编排平台（DAG 可视化、定时/依赖/告警/重试/多租户），本身不搬运数据；DataX 才是真正执行 Reader→Channel→Writer 数据同步的引擎。

| 维度 | Apache DolphinScheduler | DataX |
| --- | --- | --- |
| 定位 | 调度编排平台（「指挥家」） | 数据同步执行引擎（「搬运工」） |
| 自己搬数据 | 否，负责调度与监控 | 是 |
| 相互关系 | 官网 30+ 任务类型中包含 `DATAX`、`SEATUNNEL`、`SQOOP`、`FLINK STREAM`、`SPARK`、`SQL`、`SHELL` 等 | 作为任务节点被 DolphinScheduler 拉起执行 |

官方 PyDolphinScheduler 文档给出两种 DataX 任务节点用法（A 级，`dolphinscheduler.apache.org/python/tasks/datax.html`）：
- `DataX`：填源/目标数据源 + SQL + 目标表，由 DolphinScheduler 生成 DataX JSON 并运行；
- `CustomDataX`：提供自定义 DataX JSON 模板（可含 `mysqlreader` / `doriswriter` 等任意插件组合），同样由它拉起执行。

**结论**：用 DolphinScheduler 取代 DataX-Web 成立且更合适（活跃维护、Web UI/DAG/补数/告警/多租户齐备）；但「用海豚调度取代 DataX」不成立。若想连执行引擎一起换掉，真正替代 DataX 的是 **SeaTunnel** 或 **Flink CDC**，组合为 `SeaTunnel + DolphinScheduler`。

### Doris 能否直接替代 DataX

**不能通用替代，只能在「目标端是 Doris」的场景下替代**。两者定位不同：

| 维度 | DataX | Doris 4.x 原生能力 |
| --- | --- | --- |
| 定位 | 通用异构数据同步引擎（Reader→Writer 插件，覆盖 50+ 数据源） | 分析型数据库，自带从 MySQL 等源端「拉数据」的能力 |
| 可写目标 | MySQL、Oracle、Hive、HDFS、ClickHouse、Doris 等任意 Writer 支持的目标 | 主要就是 Doris 自身 |
| 数据 transform | Transformer（脱敏、补全、过滤、Groovy 自定义） | SQL 表达能力，可在 `INSERT ... SELECT` / CTAS 中完成 |
| 全量 + 增量 | 离线批量，增量需靠时间戳/主键并配合外部调度 | JDBC Catalog（一次性）、Streaming Job（内置全量 + Binlog 增量 CDC） |
| 运维组件 | DataX 本体 + 调度/Web（如 DataX-Web、DolphinScheduler） | 仅需 Doris 自身 |

结论：**MySQL → Doris** 这一条链路，Doris 的 JDBC Catalog / Streaming Job 可以直接替代 DataX，且组件更少、支持 Binlog 增量；但如果要把数据同步到 Doris 以外的目标（如 Hive、ClickHouse、另一个 MySQL），或需要统一的多源 ETL 调度平台，Doris 无法替代 DataX。

## 6. 参考资料与可信度

| 来源 | 等级 | 说明 |
| --- | --- | --- |
| https://github.com/alibaba/DataX （README.md、introduction.md） | A | 官方定义、架构、支持的数据通道表 |
| https://github.com/alibaba/DataX/blob/master/doriswriter/doc/doriswriter.md | A | DorisWriter 原理、参数与 MySQL→Doris 配置样例 |
| https://api.github.com/repos/{alibaba/DataX,WeiYe-Jing/datax-web,ericjrex/datax-web-plus,bianqiang-ui/xinsync,apache/seatunnel,apache/dolphinscheduler} | A | 各仓库最后推送时间、issue 数、stars、许可证 |
| https://github.com/WeiYe-Jing/datax-web | B | DataX-Web 功能与部署要求 |
| https://github.com/ericjrex/datax-web-plus | B | DataX-Web-Plus 增强功能 |
| https://github.com/bianqiang-ui/xinsync | B | 原版已知漏洞清单与安全加固说明 |
| https://github.com/apache/seatunnel 、https://github.com/apache/dolphinscheduler | A | 替代方案官方仓库 |
| https://dolphinscheduler.apache.org/python/tasks/datax.html | A | DolphinScheduler 的 DataX / CustomDataX 任务节点用法 |
| `Work/1_房颤智慧病房/文档/3交付阶段-部署文档/README.md` | 本机事实 | 本机 DataX Admin/Executor 部署记录 |

> 可信度分级：**A（90+）** 官方/权威站点；**B（70+）** GitHub、Stack Overflow、Wikipedia 等专业参考；**C（45+）** 一般技术社区/博客；**D（<45）** 词典、百科、聚合站，不作为事实依据。
