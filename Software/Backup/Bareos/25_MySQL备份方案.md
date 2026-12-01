# MySQL 备份方案选型

本文对比常见的 MySQL 备份方法，重点是「怎么把备份接进 Bareos」。官方操作摘录见 `HowTo.md`（Backup of a MySQL Database 一节），插件配置细节见 `14_插件.md`，本文只做选型判断和现网改造建议。

## 背景：现网的做法

公司现网走的是「客户端前置脚本导出 + Bareos 把 SQL 文件当普通文件备份」的路线：

```
Client Run Before Job → prebackup-mysql-guard.sh 导出到 /data/BACKUP → Bareos 文件备份带走 → 下次覆盖
```

脚本不是备份脚本本身，只负责在备份开始前确保数据完整落盘。2026-12-01 调整后的行为：

- 按脚本内 `DATABASES` 清单**逐库**导出 `mysql-db-<库名>.sql`，用 `--databases` 自带建库语句，单文件即可恢复该库；
- 额外导出 `mysql-grants.sql`（从 `mysql.user` 生成 `SHOW GRANTS` 并执行），恢复后需立即重置账号密码；
- 先连库取 `SHOW DATABASES` 校验清单里的库真实存在，避免写错库名却不报错；
- 每份 dump 写临时文件、校验末行 `Dump completed` 后才原子替换，不留半截文件；
- 任一库或授权导出失败 → 返回非 0 → 本次备份任务直接失败。

这条路线本身可用，缺点仍是每次全量、需要额外磁盘空间、不做 binlog 位点记录。库变大或 RPO 要求提高后，参考下文的升级路线。

## 方法分类

| 路线 | 工具 | 增量 | 锁影响 | 适用规模 |
|---|---|---|---|---|
| 逻辑备份 | `mysqldump` | 无 | `--single-transaction` 不阻塞 DML | 小库（约 20 GB 以下），要可移植 SQL |
| 逻辑备份 | `mydumper` / `myloader` | 无 | 一致性快照 | 大库，导出和恢复都并行 |
| 逻辑备份 | MySQL Shell `util.dumpInstance()` | 无 | `consistent: true` | 官方并行方案，8.0.21+，可直传对象存储 |
| 逻辑备份 | `mysqlpump` | 无 | — | **不要再用**：8.0.34 弃用，8.4 已移除 |
| 物理备份 | Percona XtraBackup | 有（仅 InnoDB） | 热备，不阻塞写入 | 大库，要增量和快速恢复 |
| 物理备份 | mariabackup | 有（仅 InnoDB） | 热备 | MariaDB 专用 |
| 物理备份 | LVM / ZFS 快照 | 靠快照链 | 瞬间读锁 | 超大库，秒级抓取 |
| 物理备份 | MySQL Enterprise Backup | 有 | 热备 | Oracle 商业版 `mysqlbackup` |
| 配套 | binlog 持续归档 | — | 无 | PITR，把 RPO 压到分钟级 |

逻辑备份导出 SQL，可跨版本、跨平台，但恢复要重放，慢；物理备份直接拷数据文件，快且能做增量，但版本强绑定、不生成可阅读的 SQL。

`mysqlpump` 是 5.7 引入的并行逻辑工具，曾经是 mysqldump 的"现代化继任者"，但官方已在 8.0.34 标记弃用、8.4 移除，新项目不要押注它。要并行就用 mydumper 或 MySQL Shell dump。

## 关键参数与常见坑

- **`--single-transaction`**：InnoDB 一致性快照，不阻塞 DML。对 MyISAM 无效——混有 MyISAM 表时要么分别处理，要么接受短暂锁表。
- **binlog 位点**：8.0.26 起用 `--source-data=2`（旧名 `--master-data=2` 仍兼容但已废弃），以注释形式写入备份文件。没有位点就无法做基于时间点的恢复。
- **GTID 环境**：`--set-gtid-purged=COMMENTED` 适合跨实例迁移，`ON` 用于新从库初始化。
- **字符集**：导出和导入都显式 `--default-character-set=utf8mb4`；BLOB 字段加 `--hex-blob`。
- **密码**：不要明文写在脚本命令行里（`ps` 可见）。现网用 `MYSQL_PWD` 环境变量传递，仍是很强的明文，客户端脚本要 `chmod 600`、属主 root；更严格的做法是用 `~/.my.cnf`（权限 600）并在脚本里只写 `--defaults-file=...`。另外 `/opt` 在备份范围内，脚本里的密码会随备份文件一起被保存，备份介质访问必须受控。
- **验证**：备份成功 ≠ 能恢复。检查 dump 结尾是否有 `Dump completed` 标记，并定期做一次真实还原演练。

## 接入 Bareos 的四种方式

### 1. 前置钩子落盘（现网方案）

`Client Run Before Job` 调脚本生成 dump 文件（`/data/BACKUP/`），FileSet 的 `/data` 覆盖该目录，随文件备份一起带走；下次执行覆盖旧文件。优点是简单、恢复就是普通文件还原；缺点是要预留本地磁盘空间，且每次全量。

如果继续用这条路，建议把 `mysqldump` 换成 `mydumper` 或 MySQL Shell dump，其余不变。现网脚本和部署细节见同目录 `配置模板.md` 第 7 节。

### 2. bpipe 插件直传（免落盘）

dump 数据不写临时文件，直接流进 Bareos；恢复时由 writer 命令导回数据库。省磁盘，导出和备份可同时开始。

```
FileSet {
  Name = "mysql"
  Include {
    Options { Signature = MD5; Compression = GZIP }
    Plugin = "bpipe:file=/MYSQL/dump.sql:reader=/usr/local/sbin/dump.sh:writer=/usr/local/sbin/restore.sh"
  }
}
```

FD 侧需要：

```
Client {
  Name = <CLIENT>-fd
  Plugin Directory = /usr/lib/bareos/plugins
  Plugin Names = "bpipe"
}
```

注意：bpipe 不用 shell 执行命令，管道、重定向要写在脚本里；`/MYSQL/dump.sql` 是虚拟路径，不要和真实文件冲突；恢复路径必须已存在。

### 3. Python 插件 `bareos_mysql_dump`

```
Plugin = "python3":module_name=bareos_mysql_dump":db=<DB_NAME>"
```

比 bpipe 灵活，但底层仍是 mysqldump，只能做全量。

### 4. `bareos_percona` 插件（要增量选这个）

走 XtraBackup 的 `xbstream` 流，支持 InnoDB 增量备份，恢复时先 `xbstream -x`，再 `xtrabackup --prepare`。版本强绑定：MySQL 8.0 用 XtraBackup 8.0，5.7 用 2.4，MariaDB 用 mariabackup。运维复杂度明显高于前三种，库大、RPO 要求高时才值得。

## 选型建议

| 库规模 / 要求 | 建议 |
|---|---|
| 20 GB 以下，变更不多 | 保持 mysqldump + binlog；优先把 `--single-transaction` 和位点参数做对 |
| 20–200 GB | mydumper 或 MySQL Shell dump；Bareos 侧用 bpipe 免落盘 |
| 200 GB 以上，或 RPO 分钟级 | XtraBackup（或 bareos_percona）+ binlog 持续归档 + 定期恢复演练 |
| MariaDB | mariabackup 或对应的 Bareos mariabackup 插件 |

无论哪种方案，binlog 归档都不要省——否则只能恢复到备份那一刻。

## 参考

- MySQL 官方备份工具文档：dev.mysql.com/doc/refman/8.0/en/backup-and-recovery.html
- MySQL Shell dump utilities：`util.dumpInstance()` / `util.dumpSchemas()` / `util.loadDump()`
- Percona XtraBackup：percona.com/software/mysql-database/percona-xtrabackup
- Bareos 官方文档 Backup of a MySQL Database：docs.bareos.org/Appendix/Howtos.html#backup-of-a-mysql-database
- Bareos bpipe / percona 插件：docs.bareos.org/TasksAndConcepts/Plugins.html
