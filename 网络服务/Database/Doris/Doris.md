# Doris

[TOC]

## 概述

Apache Doris 是一款基于 MPP 架构的高性能、实时分析型数据库，以高效、简单、统一著称：在亚秒级时间内返回海量数据查询结果，一套系统同时支持高并发点查询（10,000+ QPS）和高吞吐复杂分析，存储规模可达 PB 级。兼容 MySQL 协议与 ANSI SQL，可承载实时报表、湖仓融合分析以及向量 + 全文 + 结构化混合检索（AI 数据栈）等场景。

架构上分为两类进程：

- **Frontend（FE）**：接收请求、查询解析、元数据管理、节点管理；角色分为 Master、Follower、Observer。
- **Backend（BE）**：数据存储与查询执行，多副本存储。

部署模式分为**存算一体**（FE + BE，数据存 BE 本地盘，运维简单）与**存算分离**（FE + MetaService + 计算组，数据存 S3/HDFS/OSS 等共享存储，弹性扩缩容）。

> 本文基于 Apache Doris 4.x 官方文档（[安装与部署](https://doris.apache.org/zh-CN/docs/4.x/install/intro/)、[手动部署存算一体集群](https://doris.apache.org/zh-CN/docs/4.x/install/deploy-manually/integrated-storage-compute-deploy-manually/)）更新，替代早期 1.x 的安装说明。

## 环境检查与前置条件

| 检查项 | 要求 |
| --- | --- |
| 操作系统 | CentOS 7+ / Ubuntu 22.04+ |
| JDK | **17+**（3.0 及之后版本要求，推荐 `jdk-17.0.10+`；2.1 及之前为 Java 8） |
| CPU | 建议支持 AVX2 指令集（否则下载 `no avx2` 安装包） |
| 磁盘 | FE 建议 100GB+ SSD，BE 建议 500GB+；ext4 或 xfs |
| 网络 | 节点间互通、端口可访问；生产建议 10GbE |

检查 CPU 是否支持 AVX2 与 Java 版本：

```bash
cat /proc/cpuinfo | grep avx2
java -version
echo $JAVA_HOME
```

容量估算：BE 存储空间约按「总数据量 × 3（三副本）× 1.4（预留 40% compaction 空间）」规划；存算分离模式下本地盘仅作缓存。

参考配置（测试环境单台混部 1 FE + 1 BE 需 8 核 / FE 8GB / BE 16GB；生产环境 FE 16 核 64GB+ SSD 100GB+，BE 16 核 64GB+ 3 节点）：

```bash
sudo sysctl -w vm.max_map_count=2000000
sudo swapoff -a
echo "* soft nofile 1000000" | sudo tee -a /etc/security/limits.conf
echo "* hard nofile 1000000" | sudo tee -a /etc/security/limits.conf
```

## 下载 Doris

官方下载页：<https://doris.apache.org/zh-CN/download>。当前维护分支为 **4.2（Latest，4.2.0）** 与 **4.1（Stable，4.1.6）**；提供 `x64 (avx2)`、`x64 (no avx2)`、`ARM64` 三种二进制包及源码包，并附 SHA-512 与 ASC 签名，部署前应校验。

```bash
wget https://apache-doris-downloads.oss-accelerate.aliyuncs.com/apache-doris-4.2.0-bin-x64.tar.gz
sha512sum apache-doris-4.2.0-bin-x64.tar.gz
tar xf apache-doris-4.2.0-bin-x64.tar.gz
cd apache-doris-4.2.0-bin-x64
```

Kubernetes 部署使用官方镜像 `apache/doris:fe-4.2.0`、`apache/doris:be-4.2.0`、`apache/doris:ms-4.2.0`；从 4.1.6 / 4.2.0 起同时提供 Ubuntu 26.04 与 Red Hat UBI 9 两种非 root 镜像，同一集群各组件须使用同一版本。

## 配置与启动 FE

进入 `apache-doris-4.2.0-bin-x64/fe` 目录，修改 `conf/fe.conf`。

### 元数据目录

FE 元数据建议放在**独立于 BE 数据的 SSD** 上，生产环境不要放在 Doris 安装目录内。可创建独立目录并软链接到默认的 `doris-meta`：

```bash
mkdir -p /data/doris-meta
ln -s /data/doris-meta <doris_install_dir>/fe/doris-meta
```

也可在 `fe.conf` 中直接配置 `meta_dir=/path/your/doris-meta`（目录需提前创建并可写）。

### 关键配置参数

```ini
priority_networks = 192.168.1.0/24          # 节点 IP 所在网段 CIDR，多网卡时必填
lower_case_table_names = 1                  # 建议 1（大小写不敏感），集群创建后不可再改
JAVA_HOME = /usr/lib/jvm/java-17-openjdk-amd64
JAVA_OPTS = "-Xmx16384m ..."                # 生产环境建议 16G 以上，测试机按实际内存调小
```

`priority_networks` 用于指定 FE 绑定 IP 所在网段；FQDN 环境下可忽略。更多参数见 [FE 配置项](https://doris.apache.org/zh-CN/docs/4.x/admin-manual/config/fe-config/)。

### 启动与检查

```bash
bin/start_fe.sh --daemon
curl http://127.0.0.1:8030/api/bootstrap    # 返回含 "msg":"success" 表示启动成功
```

日志默认在 `log/` 目录，启动失败时查看 `log/fe.log` 或 `log/fe.out`。也可用浏览器访问 `http://<fe_ip>:8030` 查看 FE Web UI。

使用 MySQL 客户端连接 FE（初始用户 `root`，默认密码为空）：

```bash
mysql -uroot -P9030 -h127.0.0.1
mysql> SHOW FRONTENDS\G
```

确认 `Alive`、`Join`、`IsMaster` 均为 `true`。停止 FE：

```bash
bin/stop_fe.sh
```

### 加密连接 FE

Doris 支持 TLS 1.2 / TLS 1.3，在 `conf/fe.conf` 添加 `enable_ssl = true` 开启；默认密钥证书位于 `fe/mysql_ssl_default_certificate/`，生成方式见[密钥证书配置](https://doris.apache.org/zh-CN/docs/dev/admin-manual/certificate)。MySQL 客户端连接模式：

1. `mysql -uroot -P9030 -h127.0.0.1` 或 `--ssl-mode=PREFERRED`：优先 SSL，失败回退普通连接；
2. `--ssl-mode=DISABLE`：不使用 SSL；
3. `--ssl-mode=REQUIRED`：强制 SSL；
4. `--ssl-mode=VERIFY_CA --ssl-ca=ca.pem`：强制 SSL 并验证服务端 CA；
5. `--ssl-mode=VERIFY_CA --ssl-ca=ca.pem --ssl-cert=client-cert.pem --ssl-key=client-key.pem`：双向验证。

> `--ssl-mode` 参数由 MySQL 5.7.11 引入。

## 部署 FE 集群（生产高可用）

单 FE 可用于测试，生产建议至少 3 个 FE Follower（奇数）组成高可用，读扩展可再增加 Observer FE。

先在存活 FE 上注册新节点：

```sql
ALTER SYSTEM ADD FOLLOWER "<fe_ip>:<fe_edit_log_port>";   -- fe_edit_log_port 默认 9010
ALTER SYSTEM ADD OBSERVER "<fe_ip>:<fe_edit_log_port>";
```

再在新 FE 节点上首次启动（指定任一存活 FE 为 helper，仅首次启动需要，之后重启无需 `--helper`）：

```bash
bin/start_fe.sh --helper <helper_fe_ip>:9010 --daemon
```

通过 `SHOW FRONTENDS\G` 确认新节点 `Alive: true`、`IsMaster: false`。

## 配置与启动 BE

进入 `be` 目录，修改 `conf/be.conf`：

```ini
priority_networks = 192.168.1.0/24
storage_root_path = /home/disk1/doris,medium:HDD;/home/disk2/doris,medium:SSD
JAVA_HOME = /usr/lib/jvm/java-17-openjdk-amd64
JAVA_OPTS = "-Xmx2048m ..."                 # 生产建议 2G 以上
```

- `storage_root_path` 支持多盘，用分号分隔，可分别指定 `medium:HDD` / `medium:SSD`；目录需提前创建。
- 从 1.2 起 BE 支持 Java UDF，需配置 `JAVA_HOME`（也可在 `start_be.sh` 中导出）。

**先在 FE 中注册 BE，再启动 BE**（顺序不可颠倒）：

```sql
ALTER SYSTEM ADD BACKEND "<be_ip>:<be_heartbeat_service_port>";   -- 默认 9050
```

```bash
bin/start_be.sh --daemon
mysql> SHOW BACKENDS\G
```

确认 `Alive: true`；`TabletNum` 会随数据均衡逐渐趋于平均。停止 BE：

```bash
bin/stop_be.sh
```

常用端口：FE `8030`(HTTP) / `9030`(MySQL 查询) / `9010`(EditLog) / `9020`(RPC)；BE `8040`(HTTP) / `9050`(心跳) / `9060` / `8060`(BRPC)。

## 验证集群与修改密码

```sql
-- 立即修改默认 root 空密码
SET PASSWORD = PASSWORD('doris_new_passwd');

-- 创建测试库表（4.x 官方示例）
CREATE DATABASE testdb;
CREATE TABLE testdb.table_hash
(
    k1 TINYINT,
    k2 DECIMAL(10, 2) DEFAULT "10.5",
    k3 VARCHAR(10) COMMENT "string column",
    k4 INT NOT NULL DEFAULT "1" COMMENT "int column"
)
COMMENT "my first table"
DISTRIBUTED BY HASH(k1) BUCKETS 32;

INSERT INTO testdb.table_hash VALUES
(1, 10.1, 'AAA', 10), (2, 10.2, 'BBB', 20), (3, 10.3, 'CCC', 30);
SELECT * FROM testdb.table_hash;
```

忘记 root 密码时，可在 FE 本机通过 `mysql -h127.0.0.1 -P9030 -uroot` 免密登录后重设。

## 创建数据表

Doris 4.x 支持明细模型（Duplicate Key，默认）、聚合模型（Aggregate Key）、主键模型（Unique / Primary Key）。建表时通过 `DUPLICATE KEY` 等关键字指定排序键，排序键建议不超过 3 列，并指定分桶：

```sql
CREATE DATABASE demo;
USE demo;

CREATE TABLE IF NOT EXISTS demo.example_tbl
(
    `user_id`         LARGEINT    NOT NULL COMMENT "用户id",
    `date`            DATE        NOT NULL COMMENT "数据灌入日期",
    `city`            VARCHAR(20) COMMENT "用户所在城市",
    `age`             SMALLINT    COMMENT "用户年龄",
    `sex`             TINYINT     COMMENT "用户性别",
    `last_visit_date` DATETIME    REPLACE DEFAULT "1970-01-01 00:00:00" COMMENT "最后访问时间",
    `cost`            BIGINT      SUM DEFAULT "0" COMMENT "总消费",
    `max_dwell_time`  INT         MAX DEFAULT "0" COMMENT "最大停留时间",
    `min_dwell_time`  INT         MIN DEFAULT "99999" COMMENT "最小停留时间"
)
AGGREGATE KEY(`user_id`, `date`, `city`, `age`, `sex`)
DISTRIBUTED BY HASH(`user_id`) BUCKETS 1
PROPERTIES (
    "replication_allocation" = "tag.location.default: 1"
);
```

若只需保留全量原始记录、不去重不聚合，使用明细模型：

```sql
CREATE TABLE IF NOT EXISTS demo.example_tbl_duplicate
(
    log_time   DATETIME    NOT NULL,
    log_type   INT         NOT NULL,
    error_code INT,
    error_msg  VARCHAR(1024),
    op_id      BIGINT
)
DUPLICATE KEY(log_time, log_type, error_code)
DISTRIBUTED BY HASH(log_type) BUCKETS 10;
```

## 导入数据

Stream Load 示例（将 CSV 导入 `demo.example_tbl`）：

```bash
cat > test.csv <<'EOF'
10000,2017-10-01,北京,20,0,2017-10-01 06:00:00,20,10,10
10000,2017-10-01,北京,20,0,2017-10-01 07:00:00,15,2,2
10001,2017-10-01,北京,30,1,2017-10-01 17:05:45,2,22,22
10002,2017-10-02,上海,20,1,2017-10-02 12:59:12,200,5,5
10003,2017-10-02,广州,32,0,2017-10-02 11:20:00,30,11,6
10004,2017-10-01,深圳,35,0,2017-10-01 10:00:15,100,3,3
10004,2017-10-03,深圳,35,0,2017-10-03 10:20:22,11,6,6
EOF

curl --location-trusted -u root: -T test.csv \
  -H "column_separator:," \
  http://127.0.0.1:8030/api/demo/example_tbl/_stream_load
```

返回 JSON 中 `Status: Success`、`NumberLoadedRows: 7` 即导入成功。也可直接用 `INSERT INTO ... VALUES` 写入。

## 查询数据

```sql
mysql> SELECT * FROM example_tbl;
mysql> SELECT * FROM example_tbl WHERE city='上海';
mysql> SELECT city, SUM(cost) AS total_cost FROM example_tbl GROUP BY city;
```

Doris 4.x 还支持在单条 SQL 中融合结构化筛选、全文检索与向量相似度搜索（`match()` + `MATCH` 谓词），配合 VARIANT 动态 JSON 类型可直接支撑 RAG 与混合检索应用。

## 其他部署方式

- **Kubernetes（Doris Operator）**：当前 Operator 26.0.1，提供存算一体（约 5 CPU / 10Gi）与存算分离（需 S3 兼容对象存储、FoundationDB，约 11 CPU / 16.25Gi）两套流程，见 [Kubernetes 部署](https://doris.apache.org/zh-CN/docs/4.x/install/deploy-on-kubernetes/intro/)。
- **云上部署**：AWS EKS 等环境，见[云上部署](https://doris.apache.org/zh-CN/docs/4.x/install/deploy-on-cloud/doris-on-aws/)。
- **存算分离**：额外部署 MetaService（MS）与 FoundationDB，数据存 S3/HDFS/OSS，本地盘仅作缓存；FE、BE、MS 必须使用同一 Doris 版本，并确认 MS 内置 FoundationDB 客户端版本兼容。

## 常见问题

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| FE 启动失败 | 端口被占用、Java 环境不对、元数据目录无权限 | 检查 `echo $JAVA_HOME`、`log/fe.log`、`query_port`(9030)、`doris-meta` 权限 |
| BE 无法注册 | FE 不可用、网络不通、`priority_networks` 不匹配 | `SHOW FRONTENDS` 确认存活；`telnet <fe_ip> 9030`；核对 `be.conf` 与 `log/be.log` |
| BE 显示 Alive 但无 Tablet | 数据均衡尚未完成 | 等待一段时间，新节点会自动均衡 |
| `lower_case_table_names` 无法修改 | 集群创建后禁止变更 | 初始化时即确定（建议 1） |

## 参考资料

- [Apache Doris 下载](https://doris.apache.org/zh-CN/download)
- [安装与部署](https://doris.apache.org/zh-CN/docs/4.x/install/intro/)
- [软硬件环境检查](https://doris.apache.org/zh-CN/docs/4.x/install/preparation/env-checking/)
- [手动部署存算一体集群](https://doris.apache.org/zh-CN/docs/4.x/install/deploy-manually/integrated-storage-compute-deploy-manually/)
- [明细模型](https://doris.apache.org/zh-CN/docs/4.x/table-design/data-model/duplicate)
