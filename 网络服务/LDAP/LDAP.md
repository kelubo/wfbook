# LDAP

轻量目录访问协议（Lightweight Directory Access Protocol），用于访问和维护分布式目录信息服务。
本质是一个**读多写少**的树形数据库，最适合存「组织结构 + 身份信息」这类变化不频繁、查询频繁的数据。

## 与其他方案的关系

| 方案 | 定位 | 与本协议关系 |
|---|---|---|
| **LDAP** | 目录访问**协议** | 本项目主体 |
| **OpenLDAP** | LDAP 的开源**实现**（slapd） | 最常见的服务端 |
| **389-DS** | Red Hat 系 LDAP 实现（原 Fedora Directory Server） | 性能好、Web 管理界面完整 |
| **FreeIPA** | 基于 389-DS + Kerberos + DNS 的**集成方案** | 不只是 LDAP，是完整身份管理平台 |
| **Windows AD** | 微软的 LDAP + Kerberos 实现 | 与 Windows 域深度绑定 |
| **Kerberos** | 认证**协议**（票据机制） | 常与 LDAP 配合：LDAP 存身份，Kerberos 做 SSO |

> 见本库 [`Kerberos/Kerberos.md`](../Kerberos/Kerberos.md)

## 核心概念

| 概念 | 全称 | 说明 |
|---|---|---|
| **DIT** | Directory Information Tree | 目录信息树，数据以树形组织 |
| **Entry** | — | 树上的一个节点（一条记录） |
| **DN** | Distinguished Name | 条目的唯一标识，如 `uid=zhangsan,ou=people,dc=example,dc=com` |
| **RDN** | Relative DN | DN 中最左侧那段，如 `uid=zhangsan` |
| **Base DN** | — | 搜索起点，通常是 `dc=example,dc=com` |
| **ObjectClass** | — | 条目的类型，决定可用属性（类似表结构） |
| **Attribute** | — | 属性，如 `cn`、`mail`、`uid` |
| **Schema** | — | 对象类与属性的定义集合 |
| **Bind** | — | 认证操作：用 DN + 密码向服务器验证身份 |
| **ou** | Organizational Unit | 组织单位，用于分层（部门、人员、组） |

### DN 阅读顺序

`uid=zhangsan,ou=people,dc=example,dc=com` 从**右往左**读：

```
dc=com          → 顶级域 com
  dc=example    → 域 example.com
    ou=people   → 组织单位 people
      uid=zhangsan  → 用户 zhangsan
```

## 常用对象类

| ObjectClass | 用途 | 必备属性 |
|---|---|---|
| `top` | 所有条目的根 | `objectClass` |
| `dcObject` | 域组件（构成 Base DN） | `dc` |
| `organizationalUnit` | 组织单位（ou） | `ou` |
| `inetOrgPerson` | **人员条目**（最常用） | `cn`、`sn` |
| `posixAccount` | POSIX 账号（Linux 登录用） | `uid`、`uidNumber`、`gidNumber`、`homeDirectory` |
| `groupOfNames` | 用户组 | `cn`、`member` |
| `organizationalRole` | 岗位/角色 | `cn` |

### inetOrgPerson 常用属性

| 属性 | 含义 | 备注 |
|---|---|---|
| `uid` | 用户标识 | **建议用工号**，一旦定下极难改 |
| `cn` | 通用名 | 通常放全名 |
| `sn` | 姓 | 必填 |
| `displayName` | 显示名 | 放中文姓名 |
| `mail` | 邮箱 | |
| `telephoneNumber` | 电话 | |
| `title` | 职位 | |
| `departmentNumber` | 部门编号 | |
| `employeeNumber` | 工号 | |
| `userPassword` | 密码 | **存哈希，不存明文** |

## 标准操作

### 搜索

```bash
# 匿名搜索（若允许）
ldapsearch -x -H ldap://ldap.example.com -b "dc=example,dc=com" "(uid=zhangsan)"

# 用管理员绑定后搜索
ldapsearch -x -H ldap://ldap.example.com -D "cn=admin,dc=example,dc=com" -W \
  -b "ou=people,dc=example,dc=com" "(objectClass=inetOrgPerson)" cn mail
```

常用参数：

| 参数 | 含义 |
|---|---|
| `-x` | 简单认证（不用 SASL） |
| `-H` | 服务器地址，`ldap://` 或 `ldaps://` |
| `-D` | 绑定的 DN |
| `-W` | 交互输入密码 |
| `-w` | 明文密码（**勿在命令行用，会进历史**） |
| `-b` | 搜索 Base DN |
| `-s` | 搜索范围：`base` / `one` / `sub` |
| `-LLL` | 不输出注释与版本行 |

### 添加条目

```bash
ldapadd -x -H ldap://ldap.example.com -D "cn=admin,dc=example,dc=com" -W -f user.ldif
```

LDIF 示例：

```ldif
dn: uid=zhangsan,ou=people,dc=example,dc=com
objectClass: inetOrgPerson
objectClass: posixAccount
uid: zhangsan
cn: 张三
sn: 张
displayName: 张三
mail: zhangsan@example.com
uidNumber: 10001
gidNumber: 10001
homeDirectory: /home/zhangsan
```

### 修改

```bash
ldapmodify -x -H ldap://ldap.example.com -D "cn=admin,dc=example,dc=com" -W -f change.ldif
```

```ldif
dn: uid=zhangsan,ou=people,dc=example,dc=com
changetype: modify
replace: mail
mail: newmail@example.com
```

### 删除

```bash
ldapdelete -x -H ldap://ldap.example.com -D "cn=admin,dc=example,dc=com" -W \
  "uid=zhangsan,ou=people,dc=example,dc=com"
```

### 修改密码

```bash
ldappasswd -x -H ldap://ldap.example.com -D "cn=admin,dc=example,dc=com" -W \
  -s "新密码" "uid=zhangsan,ou=people,dc=example,dc=com"
```

> ⚠️ `-s` 明文密码会留在 shell 历史。生产上应改用交互方式或通过 API 修改。

## 安全要点

### 密码存储

- `userPassword` 属性必须存**哈希**，不存明文
- 推荐 `{SSHA}`（加盐 SHA-1）或更强的算法，取决于实现支持
- 检查当前策略：`slapcat -n 0 | grep password-hash`

### 传输加密

| 方式 | 端口 | 说明 |
|---|---|---|
| `ldap://` | 389 | 明文，**密码裸奔** |
| `ldaps://` | 636 | TLS 加密（推荐） |
| StartTLS | 389 | 先明文连接再升级为 TLS |

**生产环境必须用 `ldaps://` 或 StartTLS**，否则密码在网络上是明文。

### 访问控制

- 匿名绑定（anonymous bind）应限制为**只能读公开属性**，或完全禁止
- 管理账号（`cn=admin`）的密码要强，且不与业务共用
- 各应用的查询账号应**只读**，只给需要搜索的子树权限

## 排错

| 现象 | 可能原因 | 排查 |
|---|---|---|
| `Invalid credentials (49)` | 密码错 / DN 错 / 账号被锁 | 先用 `ldapwhoami` 验证 DN 是否正确 |
| `No such object (32)` | Base DN 不存在 | `ldapsearch -b "dc=example,dc=com" -s base` 看根存不存在 |
| `Insufficient access (50)` | ACL 拒绝 | 查 `olcAccess` 配置 |
| `Can't contact LDAP server (-1)` | 网络 / 端口 / 服务未起 | `nc -zv host 389`；`systemctl status slapd` |
| `Strong(er) authentication required (8)` | 禁止匿名或明文 | 改用 `-D` 绑定，或启用 TLS |
| 中文乱码 | 未用 UTF-8 | 确认 LDIF 文件编码与 `ldapsearch` 终端编码 |

### 快速验证

```bash
# 服务是否在听
ss -lntp | grep -E '389|636'

# 能否连上并读根
ldapsearch -x -H ldap://localhost -b "" -s base "(objectclass=*)"

# 验证某个 DN 的密码是否正确
ldapwhoami -x -H ldap://ldap.example.com -D "uid=zhangsan,ou=people,dc=example,dc=com" -W
```

## 客户端集成

### Linux 登录（SSSD / nslcd）

让服务器用 LDAP 账号登录，需要 `sssd` 或 `nslcd` 做 PAM/NSS 桥接。
这比「应用接 LDAP 认证」复杂得多——涉及主机授权、UID 映射、缓存、离线登录。

> 〔待补充：SSSD 配置〕

### 应用接入（Spring Boot）

```yaml
spring:
  ldap:
    urls: ldaps://ldap.example.com:636
    base: dc=example,dc=com
    username: cn=app-reader,ou=services,dc=example,dc=com
    password: ${LDAP_PASSWORD}      # 从环境变量注入，勿明文入库
```

> 具体实现与本公司实践见 `D:/Git/Projects/IAM/`

## 备份与恢复

| 工具 | 用途 | 说明 |
|---|---|---|
| `slapcat` | 导出整个数据库为 LDIF | **服务运行中可用**，最常用 |
| `ldapsearch` | 按条件导出 | 适合导部分数据 |
| `slapadd` | 从 LDIF 导入 | **需停止服务** |
| `ldapadd` | 在线导入 | 走正常协议，有 schema 校验 |

```bash
# 全量备份
slapcat -n 1 -l backup-$(date +%F).ldif

# 恢复（先停服务）
systemctl stop slapd
slapadd -n 1 -l backup-2026-12-09.ldif
systemctl start slapd
```

---

> **本文件的定位**：LDAP 的**通用技术知识**——安装、配置、命令、排错。
> 换一台机器、换一家公司仍然成立的内容放这里。
>
> 本公司 IAM 项目的架构决策、schema 设计、系统接入方案见：
> `D:/Git/Projects/IAM/`
