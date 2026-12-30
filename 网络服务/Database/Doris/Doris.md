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
| 操作系统 | CentOS 7+ / Ubuntu 22.04+；**本机部署环境为 Ubuntu 26.04（resolute）** |
| JDK | **17**（4.2 的 `start_fe.sh` / `start_be.sh` 强制校验 `jdk_version == 17`，装 JDK 21 等更高版本会直接退出；2.1 及之前为 Java 8） |
| CPU | 建议支持 AVX2 指令集（否则下载 `no avx2` 安装包） |
| 磁盘 | FE 建议 100GB+ SSD，BE 建议 500GB+；ext4 或 xfs |
| 网络 | 节点间互通、端口可访问；生产建议 10GbE |

Doris 4.x 官方编译文档要求 Ubuntu 24.04 及以上，Ubuntu 26.04 在支持范围内；其官方源仍提供 `openjdk-17-jdk`。在 Ubuntu 26.04 上安装依赖并检查 CPU 与 Java：

```bash
sudo apt update
sudo apt install -y openjdk-17-jdk mysql-client
cat /proc/cpuinfo | grep avx2
java -version
echo $JAVA_HOME
```

容量估算：BE 存储空间约按「总数据量 × 3（三副本）× 1.4（预留 40% compaction 空间）」规划；存算分离模式下本地盘仅作缓存。

参考配置（测试环境单台混部 1 FE + 1 BE 需 8 核 / FE 8GB / BE 16GB；生产环境 FE 16 核 64GB+ SSD 100GB+，BE 16 核 64GB+ 3 节点）。Ubuntu 26.04 下建议写入配置而非仅临时生效：

```bash
echo "vm.max_map_count=2000000" | sudo tee /etc/sysctl.d/99-doris.conf
sudo sysctl --system

sudo swapoff -a                      # 永久关闭需注释 /etc/fstab 中的 swap 行
echo "* soft nofile 1000000" | sudo tee -a /etc/security/limits.conf
echo "* hard nofile 1000000" | sudo tee -a /etc/security/limits.conf
```

重新登录后用 `ulimit -n` 与 `sysctl vm.max_map_count` 确认生效。

## 下载 Doris

官方下载页：<https://doris.apache.org/zh-CN/download>。当前维护分支为 **4.2（Latest，4.2.0）** 与 **4.1（Stable，4.1.6）**；提供 `x64 (avx2)`、`x64 (no avx2)`、`ARM64` 三种二进制包及源码包，并附 SHA-512 与 ASC 签名，部署前应校验。

```bash
wget https://apache-doris-downloads.oss-accelerate.aliyuncs.com/apache-doris-4.2.0-bin-x64.tar.gz
sha512sum apache-doris-4.2.0-bin-x64.tar.gz
tar xf apache-doris-4.2.0-bin-x64.tar.gz
cd apache-doris-4.2.0-bin-x64
```

Kubernetes 部署使用官方镜像 `apache/doris:fe-4.2.0`、`apache/doris:be-4.2.0`、`apache/doris:ms-4.2.0`；从 4.1.6 / 4.2.0 起同时提供 Ubuntu 26.04 与 Red Hat UBI 9 两种非 root 镜像（如 `apache/doris:fe-4.2.0-ubuntu26.04`，默认以 `doris` 用户 UID/GID `10001:10001` 运行），同一集群各组件须使用同一版本与基础镜像。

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
# 不要新增 JAVA_OPTS：4.2 的 start_fe.sh 只认 JAVA_OPTS_FOR_JDK_17
# 保留 fe.conf 中原有的 JAVA_OPTS_FOR_JDK_17 整行，只把 -Xmx/-Xms 按内存调小
# 如测试机：sed -i 's/-Xmx8192m -Xms8192m/-Xmx4096m -Xms4096m/' conf/fe.conf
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
# 保留 be.conf 中原有的 JAVA_OPTS_FOR_JDK_17（默认 -Xmx2048m），按内存只调整 -Xmx
# 如需要 4G：sed -i 's/-Xmx2048m/-Xmx4096m/' conf/be.conf
```

- `storage_root_path` 支持多盘，用分号分隔，可分别指定 `medium:HDD` / `medium:SSD`；目录需提前创建。
- 从 1.2 起 BE 支持 Java UDF，需配置 `JAVA_HOME`（也可在 `start_be.sh` 中导出）。
- **JVM 参数名是 `JAVA_OPTS_FOR_JDK_17`，不是 `JAVA_OPTS`**：`start_be.sh` 只读取前者，并在最后把 `JAVA_OPTS` 覆盖为计算后的值；在 `be.conf` 里写 `JAVA_OPTS` 不会生效。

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

### 开机自启（Ubuntu 26.04 systemd）

官方 [服务自动拉起](https://doris.apache.org/zh-CN/docs/4.x/admin-manual/maint-monitor/automatic-service-start) 推荐 `Type=forking` + `start_*.sh --daemon`，并配 `KillMode=none`（停止时由脚本自行结束子进程，避免 systemd 强杀）。systemd 启动时不会加载 `~/.bashrc`，须在 `fe.conf` / `be.conf` 中写明 `JAVA_HOME`（上节已配置），service 里再用 `Environment` 声明一次作双保险。

安装路径为 `/opt/apache-doris-4.2.0-bin-x64`，**分置部署时各自节点只建对应服务**：

**FE 节点：**

```bash
sudo tee /etc/systemd/system/doris-fe.service >/dev/null <<'EOF'
[Unit]
Description=Apache Doris FE
After=network-online.target
Wants=network-online.target

[Service]
Type=forking
User=root
Group=root
Environment=JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
LimitCORE=infinity
LimitNOFILE=1000000
Restart=on-failure
RestartSec=30
StartLimitInterval=120
StartLimitBurst=3
KillMode=none
ExecStart=/opt/apache-doris-4.2.0-bin-x64/fe/bin/start_fe.sh --daemon
ExecStop=/opt/apache-doris-4.2.0-bin-x64/fe/bin/stop_fe.sh

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now doris-fe
systemctl status doris-fe
curl http://127.0.0.1:8030/api/bootstrap
```

**BE 节点：**

```bash
sudo tee /etc/systemd/system/doris-be.service >/dev/null <<'EOF'
[Unit]
Description=Apache Doris BE
After=network-online.target
Wants=network-online.target

[Service]
Type=forking
User=root
Group=root
Environment=JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
LimitCORE=infinity
LimitNOFILE=1000000
Restart=on-failure
RestartSec=30
StartLimitInterval=120
StartLimitBurst=3
KillMode=none
ExecStart=/opt/apache-doris-4.2.0-bin-x64/be/bin/start_be.sh --daemon
ExecStop=/opt/apache-doris-4.2.0-bin-x64/be/bin/stop_be.sh

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now doris-be
systemctl status doris-be
```

关键点：

- **首次部署顺序不能反**：先启动 FE → 在 FE 执行 `ALTER SYSTEM ADD BACKEND "<BE_IP>:9050";` → 再启动 BE 服务；此后重启由 systemd 自动拉起，不需重复注册。BE 服务不要写 `After=doris-fe.service`，因为分置节点上并无该单元。
- 若此前已用 `start_be.sh --daemon` 手动启动过，先执行 `stop_be.sh` 再交给 systemd，避免双实例。
- **手动启动时若报 `Set max number of open file descriptors to a value greater than 60000`**：说明当前登录会话的 `ulimit -n` 仍低于 60000（`/etc/security/limits.conf` 改动需重新登录才生效）。改用 systemd 启动即可绕过该问题——service 中的 `LimitNOFILE=1000000` 独立于登录会话直接生效，可用 `systemctl show doris-be -p LimitNOFILE` 确认；若确实要手动启动，则在当前 shell 执行 `ulimit -n 524288`（Ubuntu 默认硬限制为 524288，软限制不可超过它；若需更高，root 可先 `ulimit -Hn 1000000` 再 `ulimit -n 1000000`），或修正 `/etc/security/limits.conf` 后重新 SSH 登录。
- `LimitNOFILE=1000000` 与系统 `limits.conf` 一致（官方模板为 200000）；`RestartSec=30` + `StartLimitBurst=3` 防止异常时反复重启雪崩。
- 排障：`journalctl -u doris-fe -f`、`fe/log/fe.out`、`fe/log/fe.log`（BE 对应 `be/log/be.out`、`be.log`）。若因频繁重启触发启动限流，排除故障后执行 `sudo systemctl reset-failed doris-fe`（或 `doris-be`）再启动。

## 两节点部署实操：FE 与 BE 分置（Ubuntu 26.04）

以 Apache Doris 4.2.0 为例，FE 与 BE 分置两台 Ubuntu 26.04 主机，统一安装到 `/opt/apache-doris-4.2.0-bin-x64`。下文 `<FE_IP>`、`<BE_IP>` 为两台主机实际 IP，`<网段>/24` 为其所在子网 CIDR，执行时按实际替换。

| 节点 | IP | 角色 | 需开放端口 |
| --- | --- | --- | --- |
| FE | `<FE_IP>` | Master FE | `8030`(HTTP)、`9030`(MySQL)、`9010`(EditLog)、`9020`(RPC) |
| BE | `<BE_IP>` | Backend | `8040`(HTTP)、`9050`(心跳)、`9060`、`8060`(BRPC) |

### 1. 两台机器都要执行

```bash
sudo apt update
sudo apt install -y openjdk-17-jdk mysql-client curl wget

echo "vm.max_map_count=2000000" | sudo tee /etc/sysctl.d/99-doris.conf
sudo sysctl --system
sudo swapoff -a   # 永久关闭需注释 /etc/fstab 中的 swap 行
echo "* soft nofile 1000000" | sudo tee -a /etc/security/limits.conf
echo "* hard nofile 1000000" | sudo tee -a /etc/security/limits.conf

cat /proc/cpuinfo | grep avx2   # 无输出则下载 x64-no-avx2 包
java -version

cd /tmp
wget https://apache-doris-downloads.oss-accelerate.aliyuncs.com/apache-doris-4.2.0-bin-x64.tar.gz
sha512sum apache-doris-4.2.0-bin-x64.tar.gz
tar xf apache-doris-4.2.0-bin-x64.tar.gz
sudo mv apache-doris-4.2.0-bin-x64 /opt/
sudo chown -R $USER:$USER /opt/apache-doris-4.2.0-bin-x64
```

按上表在各自节点放通防火墙，例如 FE 节点：

```bash
sudo ufw allow from <BE_IP> to any port 9010,9020,9030 proto tcp
sudo ufw allow 8030,9030/tcp
```

BE 节点：

```bash
sudo ufw allow from <FE_IP> to any port 9050,9060,8060 proto tcp
```

### 2. FE 节点（<FE_IP>）

```bash
sudo mkdir -p /data/doris-meta && sudo chown -R $USER:$USER /data/doris-meta
vi /opt/apache-doris-4.2.0-bin-x64/fe/conf/fe.conf
```

```ini
priority_networks = <网段>/24
lower_case_table_names = 1
meta_dir = /data/doris-meta
JAVA_HOME = /usr/lib/jvm/java-17-openjdk-amd64
# fe.conf 自带 JAVA_OPTS_FOR_JDK_17（默认 -Xmx8192m -Xms8192m），切勿删除或改成 JAVA_OPTS
# 测试机按内存调小：
```

```bash
sed -i 's/-Xmx8192m -Xms8192m/-Xmx4096m -Xms4096m/' /opt/apache-doris-4.2.0-bin-x64/fe/conf/fe.conf
```

```bash
/opt/apache-doris-4.2.0-bin-x64/fe/bin/start_fe.sh --daemon
curl http://127.0.0.1:8030/api/bootstrap
mysql -h<FE_IP> -P9030 -uroot -e "SHOW FRONTENDS\G"
```

### 3. BE 节点（<BE_IP>）先改配置，暂不启动

```bash
sudo mkdir -p /data/doris-be && sudo chown -R $USER:$USER /data/doris-be
vi /opt/apache-doris-4.2.0-bin-x64/be/conf/be.conf
```

```ini
priority_networks = <网段>/24
storage_root_path = /data/doris-be
JAVA_HOME = /usr/lib/jvm/java-17-openjdk-amd64
# be.conf 自带 JAVA_OPTS_FOR_JDK_17（默认 -Xmx2048m），不要写 JAVA_OPTS
```

```bash
# 需要更大堆内存时只改 -Xmx（按需，默认 2048m 通常够用）
sed -i 's/-Xmx2048m/-Xmx4096m/' /opt/apache-doris-4.2.0-bin-x64/be/conf/be.conf
```

### 4. 在 FE 上注册 BE，再启动 BE

在 FE 节点执行：

```sql
mysql -h<FE_IP> -P9030 -uroot
ALTER SYSTEM ADD BACKEND "<BE_IP>:9050";
```

然后按上节 systemd 模板在 BE 节点建 `doris-be.service` 并启动：

```bash
sudo systemctl enable --now doris-be
systemctl status doris-be
```

回到 FE 确认状态：

```sql
SHOW BACKENDS\G     -- Alive: true 即注册成功
```

### 5. 验证与自启

客户端连 FE 的 `9030` 做读写验证（改密码、建表同下节）；Stream Load 也发往 FE 的 `8030`。开机自启按上节 systemd 模板，**分别在各自节点**只启用对应服务：FE 节点 `doris-fe.service`（首次部署时先 `enable --now doris-fe`，再执行第 4 步 `ADD BACKEND`），BE 节点 `doris-be.service`（注册完成后再 `enable --now`）。

### 6. 目录裁剪（可选）

二进制包中的 `fe/` 与 `be/` 各自自带 `bin`、`conf`、`lib`，互不依赖；官方 Docker 镜像也是只取对应目录构建的（见 [apache/doris PR #42564](https://github.com/apache/doris/pull/42564/files)）。因此分开部署时可删掉本节点用不到的目录：

```bash
# FE 节点：删掉 be/
sudo rm -rf /opt/apache-doris-4.2.0-bin-x64/be

# BE 节点：删掉 fe/
sudo rm -rf /opt/apache-doris-4.2.0-bin-x64/fe
```

默认保留 `extensions/`、`ms/`、`tools/`；这三个目录都不参与 FE/BE 启动，**与 `ms/`、`tools/` 一样，`extensions/` 也可以按需删除**：

| 目录 | 作用 | 可否删除 |
| --- | --- | --- |
| `extensions/` | HDFS Broker 等扩展组件（官方 Docker 构建清单见 [apache/doris PR #42564](https://github.com/apache/doris/pull/42564/files)） | 不用 Broker 时可删 |
| `ms/` | MetaService，3.0+ 存算分离模式才需要，自带 `bin`/`conf`/`lib`，通过 FoundationDB 提供元数据服务（[存算分离编译部署](https://doris.apache.org/zh-CN/docs/compute-storage-decoupled/compilation-and-deployment)） | 存算一体时可删 |
| `tools/` | 辅助运维脚本；官方文档未单列该目录，仅[集群升级文档](https://doris.apache.org/zh-CN/docs/4.x/admin-manual/cluster-management/upgrade/)提到源码中的 `tools/legacy_date_migration/migrate_legacy_dates.py` 等迁移工具 | 可删，建议留作备用 |

如需一并清理，可在对应节点执行 `sudo rm -rf /opt/apache-doris-4.2.0-bin-x64/extensions /opt/apache-doris-4.2.0-bin-x64/ms /opt/apache-doris-4.2.0-bin-x64/tools`（或只删其中不需要的目录）。

注意事项：

- 保留 `fe/` 或 `be/` 时不要拆散其内部 `bin`、`conf`、`lib` 结构；启动脚本按自身位置推导 `DORIS_HOME`，整体目录在即可正常工作。
- FE 元数据（`/data/doris-meta`）与 BE 数据（`/data/doris-be`）在安装包之外，删除安装包内目录不影响已有数据。
- 后续版本升级需**完整替换保留组件的 `bin` 与 `lib`**（见 [Doris 1.2.0 发行说明](https://doris.apache.org/zh-CN/releases/v1.2/release-1.2.0)），建议留存对应版本的二进制包或记录版本与下载链接。
- 若将来要在同机补部署另一个角色或使用 Broker，重新解压对应目录即可。

## 验证集群与修改密码

### 检查 FE / BE 状态与关键字段解读

```sql
SHOW FRONTENDS\G    -- Alive / Join / IsMaster 均为 true
SHOW BACKENDS\G     -- Alive 为 true，ErrMsg 为空
```

`SHOW BACKENDS\G` 关键字段含义（以 4.2.0 单 BE 输出为例）：

| 字段 | 示例值 | 解读 |
| --- | --- | --- |
| `Host` / `HeartbeatPort` | `<BE_IP>` / `9050` | BE 地址与心跳端口，须与 `ALTER SYSTEM ADD BACKEND` 注册的一致 |
| `Alive` | `true` | 心跳正常；`false` 时先查网络、防火墙、`priority_networks` 与 `be.log` |
| `HeartbeatFailureCounter` | `0` | 连续心跳失败计数，非 0 说明链路不稳定 |
| `ErrMsg` | 空 | 非空即为 BE 上报的异常信息 |
| `Status` | `isQueryDisabled:false`、`isLoadDisabled:false`、`isActive:true` | 查询/导入未禁用且节点在线，可正常服务 |
| `TabletNum` | `22` | 该 BE 承载的分片数；刚启动时只有系统表分片，建表导入后增长 |
| `DataUsedCapacity` | `13.120 KB` | Doris 实际占用的数据容量（不含副本统计口径以页面为准） |
| `AvailCapacity` / `TotalCapacity` / `UsedPct` | `27.104 GB` / `47.926 GB` / `43.45 %` | **数据目录所在分区**的可用/总容量与分区已用率，不是 Doris 自身占用 |
| `Version` | `doris-4.2.0-rc06-2eed2654dac` | 官网 4.2.0 二进制包内嵌的版本标识带 `-rc06` 属正常现象；以官方 SHA-512 校验值为准，并确认 FE 与 BE 的 `Version` 一致 |
| `NodeRole` | `mix` | 存算一体混合节点；存算分离模式下会是计算节点角色 |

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

## 从 MySQL 迁移到 Doris

Doris 没有名为「MySQL 迁移工具」的独立安装包，但 4.x 内置了两条原生迁移链路，另可配合外部同步工具：

| 方案 | 适用 | 整库 / 自动建表 | 增量 CDC | 额外组件 |
| --- | --- | --- | --- | --- |
| **JDBC Catalog**（Multi-Catalog） | 一次性、周期性批量迁移，小表或稳定快照 | 需自行写 SQL（可用 `CTAS`） | 不支持 | 无 |
| **Streaming Job**（Doris 4.1+ 内置） | 持续同步 MySQL 全量 + Binlog 增量 | 支持自动建表同步 | 支持 | 无（内置 Flink CDC 读取能力） |
| **Flink Doris Connector + Flink CDC** | 已有 Flink 体系、需复杂 ETL 或多端同步 | 支持（`mysql-sync-database` 整库同步并自动同步 DDL） | 支持 INSERT/UPDATE/DELETE | Flink 集群 |
| **第三方工具**（DataX、SeaTunnel、CloudCanal、NineData） | 已有数据集成平台、需可视化运维 | 视工具而定 | 视工具而定 | 对应工具 |

> DataX 官方提供 `dorisreader` / `doriswriter`（后者基于 Stream Load），已成为离线批量导入 Doris 的可选链路；详见 `wfbook/大数据/大数据处理/DataX.md`。

> 注意：SelectDB 的 **X2Doris** 是一站式可视化迁移工具，但源端只支持 Hive / Kudu / ClickHouse / StarRocks / Doris，**不支持 MySQL**；不要把 MySQL 迁移和它混为一谈。
>
> 选型建议：只搬一次历史数据 → **JDBC Catalog**；既要历史又要持续跟 Binlog、又不想装 Flink/Kafka → **Streaming Job**；已有 Flink 或需要复杂加工 → **Flink CDC + Flink Doris Connector**。

### 一次性迁移：JDBC Catalog

1. 所有 FE / BE 节点准备 MySQL JDBC 驱动（例 `mysql-connector-j-8.3.0.jar`），放入部署目录下的 `jdbc_drivers/`（路径由 `fe.conf` / `be.conf` 的 `jdbc_drivers_dir` 控制；本机两节点即 `/opt/apache-doris-4.2.0-bin-x64/fe/jdbc_drivers/` 和 `/opt/apache-doris-4.2.0-bin-x64/be/jdbc_drivers/`）。也可用 `file://` 绝对路径或 HTTP 地址，但需遵守 `jdbc_driver_secure_path` 限制。
2. 在 Doris 建 Catalog 并检查源表类型：

```sql
CREATE CATALOG migration_mysql PROPERTIES (
    'type' = 'jdbc',
    'user' = 'migration_reader',
    'password' = '<source_password>',
    'jdbc_url' = 'jdbc:mysql://mysql-host:3306/migration_source',
    'driver_url' = 'mysql-connector-j-8.3.0.jar',
    'driver_class' = 'com.mysql.cj.jdbc.Driver'
);
DESC migration_mysql.migration_source.migration_demo;
```

3. 建目标表并导入（生产环境按 BE 数量、可靠性调整副本数和分桶数；重复执行 `INSERT` 会追加重复数据）：

```sql
CREATE DATABASE IF NOT EXISTS migration_target;
CREATE TABLE migration_target.mysql_demo (
    id BIGINT NOT NULL,
    amount DECIMAL(12,2),
    note STRING
)
DUPLICATE KEY(id)
DISTRIBUTED BY HASH(id) BUCKETS 1
PROPERTIES ('replication_num' = '1');

INSERT INTO migration_target.mysql_demo (id, amount, note)
SELECT id, amount, note FROM migration_mysql.migration_source.migration_demo;
```

4. 校验：在同一快照范围内对比源表与目标表的 `COUNT(*)`、`COUNT(col)`、`SUM(col)`，并抽查样本、NULL、精度与时区。

### 类型与限制（4.x）

- `UNSIGNED` 整数需扩宽：`INT UNSIGNED` → `BIGINT`，`BIGINT UNSIGNED` → `LARGEINT`，不能直接照搬有符号类型。
- JDBC 下 MySQL `JSON` 映射为 `STRING`（不是 `VARIANT`）；`TIME` / `ENUM` / `SET` 按 Catalog 映射处理，不要假设 JDBC 与 CDC 规则相同。`TINYINT(1)` 以实际 `DESC` 为准。
- 4.1.5 起 `TIMESTAMP` 使用 `TIMESTAMPTZ`，二进制类型使用 `VARBINARY`；`DATETIME` 仍为无时区日期时间（Doris 4.2.0 适用）。
- 主键模型、`AUTO_INCREMENT`、索引及源库约束不会随批量 `INSERT` 自动复制，需按分析场景重新设计表模型。
- JDBC Catalog 面向少量数据集成与小表关联查询，不对源库做查询加速；大批量迁移应分批按稳定键或时间范围导入，或使用 Streaming Job / Flink CDC / DataX。

### 持续同步：Streaming Job（4.1+，无需 Flink）

Streaming Job 内置 Flink CDC 读取能力，持续把 MySQL 全量与 Binlog 增量写入 Doris，分「自动建表同步」和「SQL 映射同步」两种模式。

**前置配置（MySQL 端）**：开启 Row 格式 Binlog，同步账号授予 REPLICATION 权限。

```ini
# /etc/mysql/mysql.conf.d/mysqld.cnf
[mysqld]
server-id = 1
log_bin = /var/log/mysql/mysql-bin.log
binlog_format = ROW
binlog_row_image = FULL
```

```sql
GRANT SELECT, REPLICATION SLAVE, REPLICATION CLIENT ON *.* TO '<sync-user>'@'%';
FLUSH PRIVILEGES;
```

**使用限制**：仅支持主键表（Unique Key）同步；需 Load 权限，自动建表同步首次建表还需 Create 权限；同步账号用户名不要带 `@主机` 后缀。

**模式 1：自动建表同步（4.2 实测推荐，省去预建表）**

使用 `FROM MYSQL ... TO DATABASE` 语法，目标为 Doris database，首次同步时 Doris 自动创建下游表（at-least-once）。`include_tables` 控制同步一张、多张（逗号分隔）或留空同步整库：

```sql
CREATE DATABASE IF NOT EXISTS doris_db;

CREATE JOB mysql_db_sync
ON STREAMING
FROM MYSQL (
    "jdbc_url"       = "jdbc:mysql://<mysql_host>:3306",
    "driver_url"     = "mysql-connector-j-8.3.0.jar",
    "driver_class"   = "com.mysql.cj.jdbc.Driver",
    "user"           = "<sync-user>",
    "password"       = "<sync-password>",
    "database"       = "source_db",
    "include_tables" = "source_table",
    "offset"         = "initial"
)
TO DATABASE doris_db (
    "table.create.properties.replication_num" = "1"  -- 单 BE 部署时设为 1
);
```

**模式 2：SQL 映射同步（目标表预建，支持列映射与转换）**

```sql
CREATE JOB mysql_single_sync
ON STREAMING
DO
INSERT INTO db1.tbl1
SELECT * FROM cdc_stream(
    "type" = "mysql",
    "jdbc_url" = "jdbc:mysql://127.0.0.1:3306",
    "driver_url" = "mysql-connector-j-8.3.0.jar",
    "driver_class" = "com.mysql.cj.jdbc.Driver",
    "user" = "<sync-user>",
    "password" = "<sync-password>",
    "database" = "source_db",
    "table" = "source_table",
    "offset" = "initial"
);

SELECT * FROM jobs("type"="insert") WHERE ExecuteType = "STREAMING";
```

`offset`：`initial` 全量 + 增量，`snapshot` 仅全量，`latest` 仅启动后的增量。语义随版本变化（SQL 映射同步自 4.2.1 起默认 at-least-once）；需要处理 UPDATE / DELETE 时，开启 `include_delete_sign = "true"` 并显式映射 `__DORIS_DELETE_SIGN__`（目标须为 Merge-on-Write 主键表）。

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
- [MySQL 迁移到 Doris（4.x）](https://doris.apache.org/zh-CN/docs/4.x/migration/mysql-to-doris)
- [从其他 TP 系统迁移数据](https://doris.apache.org/zh-CN/docs/4.x/data-operate/import/data-source/migrate-data-from-other-oltp/)
- [MySQL 数据源与 Streaming Job](https://doris.apache.org/zh-CN/docs/4.x/data-operate/import/data-source/mysql)
- [MySQL CDC 自动建表同步](https://doris.apache.org/zh-CN/docs/4.x/data-operate/import/import-way/streaming-job/continuous-load-mysql-database/)
- [MySQL CDC SQL 映射同步](https://doris.apache.org/zh-CN/docs/4.x/data-operate/import/import-way/streaming-job/continuous-load-mysql-table/)
- [JDBC Catalog 与驱动部署](https://doris.apache.org/zh-CN/docs/4.x/lakehouse/catalogs/jdbc-catalog-overview/)
