# OpenSSH

[TOC]

## 概述

OpenSSH 是使用 SSH 协议进行远程登录的首要连接工具。它对所有流量进行加密，以消除窃听、连接劫持和其他攻击。此外，OpenSSH 提供了一整套安全隧道功能、多种身份验证方法和复杂的配置选项。

OpenSSH 由 OpenBSD 项目的几个开发人员开发，并在 BSD 风格的许可证下提供。

OpenSSH 被纳入许多商业产品中，但这些公司中很少有公司为 OpenSSH 提供资金支持。

## 目标

目标很简单：由于 telnet 和 rlogin 不安全，因此所有操作系统都应该包含对 SSH 协议的支持。

SSH 协议有两种不兼容的变体：SSH 1 和 SSH 2。

较旧的 SSH 1 协议有两个主要的子变体：协议 1.3 和协议 1.5 。从 [7.6 版本](https://www.openssh.com/txt/release-7.6)开始，OpenSSH 中已删除对两者的支持。 他们都使用了非对称密码学算法 [RSA](https://man.openbsd.org/RSA_generate_key) （美国专利已过期，允许所有人充分使用） 对于密钥协商和身份验证，3DES 和 [Blowfish](https://man.openbsd.org/blowfish) 保护隐私。它使用简单的 CRC 来实现数据完整性，但事实证明这是有缺陷的。

The second major variety of SSH is the SSH 2 protocol.  SSH 2 was invented to avoid the patent issues regarding RSA (patent issues which no longer apply, since the patent has expired), to fix the CRC data integrity problem that SSH1 has, and for a number of other technical reasons.  By requiring only the asymmetric [DSA](https://man.openbsd.org/DSA_generate_key) and [DH](https://man.openbsd.org/DH_generate_key) algorithms, protocol 2 avoids all patents. The CRC problem is also solved by using a real [HMAC](https://man.openbsd.org/HMAC) algorithm. The SSH 2 protocol supports many other choices for symmetric and asymmetric ciphers, as well as many other new features. 
SSH 的第二个主要变体是 SSH 2 协议。 SSH 2 是 发明是为了避免与 RSA 相关的专利问题（专利问题 不再适用，因为专利已过期），以修复 CRC 数据 SSH1 具有的完整性问题，以及许多其他技术 原因。 通过仅要求 asymmetric [DSA](https://man.openbsd.org/DSA_generate_key) 和 [DH](https://man.openbsd.org/DH_generate_key) 系列 算法，协议 2 避免了所有专利。 CRC 问题也是通过使用实数 [HMAC](https://man.openbsd.org/HMAC) 算法。SSH 2 协议支持对称和非对称密码的许多其他选择，以及许多其他新功能。

OpenSSH 的某些加密例程依赖于 [LibreSSL](https://www.libressl.org) 库，AES-GCM 就是一个例子。

Continuing that trend, the OpenBSD project members who worked on OpenSSH made a push at supporting the SSH 2 protocol as well. 
继续这一趋势，从事 OpenSSH 工作的 OpenBSD 项目成员也推动了对 SSH 2 协议的支持。这项工作主要由 Markus Friedl 完成。2000 年 5 月 4 日左右，SSH 2 协议支持已充分实现，可供使用。

## 特征

OpenSSH 是一个免费的 SSH 协议套件，为远程登录或远程文件传输等网络服务提供加密。

以下是 OpenSSH 功能的列表：

- Completely open source project with [free licensing](https://www.openbsd.org/policy.html)
  完全开源的项目 [免费许可](https://www.openbsd.org/policy.html)

  Code review ensures the bugs can be found and corrected by anyone.OpenSSH is not covered by any restrictive license. It can be used for any and all purposes, and that explicitly includes commercial use. [ The license](https://cvsweb.openbsd.org/src/usr.bin/ssh/LICENCE?rev=HEAD) is included in the distribution. We feel that the world would be better if routers, network appliances, operating systems, and all other network devices had ssh integrated into them. All components of a restrictive nature (i.e. patents) have been removed from the source code. Any licensed or patented components are chosen from external libraries (e.g. [LibreSSL](https://www.libressl.org)). 
  OpenSSH 源代码可通过 Internet 免费提供给所有人。这鼓励了代码重用和代码审计。代码审查确保错误任何人都可以找到并纠正。这将生成安全代码。OpenSSH 的 不受任何限制性许可证的约束。它可以用于任何和所有 目的，并且明确包括商业用途。 [ 许可证](https://cvsweb.openbsd.org/src/usr.bin/ssh/LICENCE?rev=HEAD)包含在分发中。我们认为世界会 如果路由器、网络设备、作系统和所有其他 网络设备集成了 SSH。限制性 nature（即专利）已从源代码中删除。任何许可或 专利组件从外部库（例如 [LibreSSL）。](https://www.libressl.org)

- 强加密技术（AES、ChaCha20、RSA、ECDSA、Ed25519...)

  加密在身份验证之前启动，并且不会以明文形式传输密码或其他信息。加密还用于防止欺骗性数据包。有许多不同的密码和密钥类型可用，而旧选项通常会在合理的时间内逐步淘汰。

- X11 转发（也加密 X Window 系统流量）

  Fake Xauthority information is automatically generated and forwarded to the remote machine; the local client automatically examines incoming X11 connections and replaces the fake authorization data with the real data (never telling the remote machine the real information). 
  X11 转发允许对远程 X Windows 流量进行加密，因此没有人可以窥探您的远程 xterms 或插入恶意命令。程序会自动在服务器计算机上设置 DISPLAY ，并通过安全通道转发任何 X11 连接。自动生成虚假的 Xauthority 信息并转发到远程机器;本地客户端自动检查传入的  X11 连接，并用真实数据替换虚假的授权数据（从不告诉远程机器真实信息）。

- 端口转发（传统协议的加密通道）

  端口转发允许通过加密通道将 TCP/IP 连接转发到远程计算机。像 POP 这样不安全的互联网应用程序可以用它来保护。

- 强身份验证（公钥、一次性密码）

  Strong authentication protects against several security problems: IP spoofing, fakes routes and DNS spoofing. Some authentication methods include public key authentication, one-time passwords with s/key and authentication using Kerberos (only in -portable). 
  强身份验证可防止多种安全问题：IP 欺骗、虚假路由和 DNS 欺骗。一些身份验证方法包括公钥身份验证、使用 s/key 的一次性密码和使用 Kerberos 的身份验证（仅在 -portable 中）。

- 代理转发

  An authentication agent, running in the user's laptop or local workstation, can be used to hold the user's authentication keys. OpenSSH automatically forwards the connection to the authentication agent over any connections, and there is no need to store the authentication keys on any machine in the network (except the user's own local machine). The authentication protocols never reveal the keys; they can only be used to verify that the user's agent has a certain key. Eventually the agent could rely on a smart card to perform all authentication computations. 
  在用户的笔记本电脑或本地工作站中运行的身份验证代理可用于保存用户的身份验证密钥。OpenSSH  通过任何连接自动将连接转发到身份验证代理，并且无需将身份验证密钥存储在网络中的任何计算机上（用户自己的本地计算机除外）。身份验证协议从不泄露密钥;它们只能用于验证用户的代理是否具有特定密钥。最终，代理可以依靠智能卡来执行所有身份验证计算。

  OpenSSH extends the original SSH agent protocol to offer some [path-based restrictions](https://www.openssh.com/agent-restrict.html) over the use of keys. 
  OpenSSH 扩展了原始的 SSH 代理协议，以提供一些 对键使用的[基于路径的限制 ](https://www.openssh.com/agent-restrict.html)。

- 互操作性

  Interoperability between implementations is a goal, but not a promise. As OpenSSH development progresses, older protocols, ciphers, key types and other options that have known weaknesses are routinely disabled. Some examples can be found on the [legacy](https://www.openssh.com/legacy.html) page. 
  实现之间的互作性是一个目标，但不是承诺。随着 OpenSSH 开发的进行，具有已知弱点的旧协议、密码、密钥类型和其他选项通常会被禁用。一些例子可以在 [legacy](https://www.openssh.com/legacy.html) 页面上找到。

- SFTP 客户端和服务器支持。

  包括完整的 SFTP 支持，使用 [sftp(1)](https://man.openbsd.org/sftp) 命令作为客户端，并将 [sftp-server(8)](https://man.openbsd.org/sftp-server) 子系统作为服务器。

- 可选的数据压缩

  加密前的数据压缩可以提高慢速网络链接的性能。

## 组成

OpenSSH 套件包含以下工具：

- 远程操作
  - ssh                          远程登录程序（SSH 客户端）
  - scp                          安全的远程文件复制程序 
  - sftp                         安全的文件传输程序
- 密钥管理
  - ssh-add                  为 `ssh-agent` 添加私钥身份
  - ssh-keysign
  - ssh-keyscan          收集 SSH 公共主机密钥
  - ssh-keygen            生成、管理并转换 `ssh` 验证密钥
  - ssh-copy-id            一个在远程 SSH 服务器的 `authorized_keys` 文件中添加本地公钥的脚本
- 服务端
  - sshd                        SSH 守护进程
  - sftp-server
  - ssh-agent               用于缓存私钥的身份验证代理

## 规范文件

OpenSSH implements the following specifications.  Where versions are noted, support for the corresponding specification was added or removed in that OpenSSH version. 
OpenSSH 实现以下规范。在注明版本的情况下，在该 OpenSSH 版本中添加或删除了对相应规范的支持。

### SSH 协议版本 2 核心 RFC

来源：[secsh 工作组](https://datatracker.ietf.org/wg/secsh/)

| 规范                                                         | 描述             |
| ------------------------------------------------------------ | ---------------- |
| [RFC4250](https://tools.ietf.org/html/rfc4250)               | SSH 协议分配号码 |
| [RFC4251](https://tools.ietf.org/html/rfc4251)               | SSH 协议架构     |
| [RFC4252](https://tools.ietf.org/html/rfc4252)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4252) | SSH 身份验证协议 |
| [RFC4253](https://tools.ietf.org/html/rfc4253)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4253) | SSH 传输层协议   |
| [RFC4254](https://tools.ietf.org/html/rfc4254)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4254) | SSH 连接协议     |

### SSH 协议版本 2 扩展 RFC

| 规范                                                         | 版本                                                         | 描述                                                         |
| ------------------------------------------------------------ | ------------------------------------------------------------ | ------------------------------------------------------------ |
| [RFC4255](https://tools.ietf.org/html/rfc4255)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4255) |                                                              | Using DNS to Securely Publish SSH Key Fingerprints (SSHFP)   使用 DNS 安全发布 SSH 密钥指纹 （SSHFP） |
| [RFC4256](https://tools.ietf.org/html/rfc4256)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4256) |                                                              | Generic Message Exchange Authentication (aka `keyboard-interactive`)   通用消息交换身份验证（又名`键盘交互 `） |
| [RFC4335](https://tools.ietf.org/html/rfc4335)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4335) |                                                              | SSH Session Channel Break Extension   SSH 会话通道中断扩展   |
| [RFC4344](https://tools.ietf.org/html/rfc4344)               |                                                              | SSH Transport Layer Encryption Modes (`aes128-ctr`,        `aes192-ctr`, `aes256-ctr`)   SSH 传输层加密模式（`aes128-ctr`、 `AES192-CTR`、`AES256-CTR`） |
| [RFC4345](https://tools.ietf.org/html/rfc4345)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4345) | [4.1](https://www.openssh.com/releasenotes.html#4.1)-[7.6](https://www.openssh.com/releasenotes.html#7.6) | Improved Arcfour Modes for the SSH Transport Layer Protocol   改进了 SSH 传输层协议的 Arcfour 模式 |
| [RFC4419](https://tools.ietf.org/html/rfc4419)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4419) |                                                              | Diffie-Hellman Group Exchange                                |
| [RFC4462](https://tools.ietf.org/html/rfc4462)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=4462) |                                                              | GSS-API Authentication and Key Exchange (only authentication implemented)   GSS-API 身份验证和密钥交换（仅实施身份验证） |
| [RFC4716](https://tools.ietf.org/html/rfc4716)               |                                                              | SSH Public Key File Format (import and export via        [ssh-keygen](https://man.openbsd.org/ssh-keygen.1) only).   SSH 公钥文件格式（导入和导出方式 [ssh-keygen](https://man.openbsd.org/ssh-keygen.1) 仅）。 |
| [RFC5656](https://tools.ietf.org/html/rfc5656)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=5656) |                                                              | Elliptic Curve Algorithm Integration in SSH   SSH 中的椭圆曲线算法集成 |
| [RFC6594](https://tools.ietf.org/html/rfc6594)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=6594) | [6.1](https://www.openssh.com/releasenotes.html#6.1)-        | SHA-256 SSHFP Resource Records   SHA-256 SSHFP 资源记录      |
| [RFC6668](https://tools.ietf.org/html/rfc6668)               | [5.9](https://www.openssh.com/releasenotes.html#5.9)-        | SHA-2 Data Integrity Algorithms (`hmac-sha2-256`,        `hmac-sha2-512`)   SHA-2 数据完整性算法（`hmac-sha2-256`、 `HMAC-SHA2-512`） |
| [RFC7479](https://tools.ietf.org/html/rfc7479)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=7479) | [6.5](https://www.openssh.com/releasenotes.html#6.5)-        | ED25519 SSHFP Resource Records   ED25519 SSHFP 资源记录      |
| [RFC8160](https://tools.ietf.org/html/rfc8160)               | [7.3](https://www.openssh.com/releasenotes.html#7.3)-        | IUTF8 Terminal Mode   IUTF8 终端模式                         |
| [RFC8270](https://tools.ietf.org/html/rfc8270)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=8270) | [7.1](https://www.openssh.com/releasenotes.html#7.2)-        | Increase Diffie-Hellman Modulus Size   增加 Diffie-Hellman 模量大小 |
| [RFC8308](https://tools.ietf.org/html/rfc8308)               | [7.2](https://www.openssh.com/releasenotes.html#7.2)-,        [9.6](https://www.openssh.com/releasenotes.html#9.6)- | Extension Negotiation in the Secure Shell (SSH) Protocol        (`ext-info-c`        added in [7.2](https://www.openssh.com/releasenotes.html#7.2),         `ext-info-s`        added in [9.6)   ](https://www.openssh.com/releasenotes.html#9.6) 安全外壳 （SSH） 协议中的扩展协商 （`ext-info-c`） 在 [7.2](https://www.openssh.com/releasenotes.html#7.2) 中添加， `ext-info-s` [9.6 ](https://www.openssh.com/releasenotes.html#9.6) 中新增） |
| [RFC8332](https://tools.ietf.org/html/rfc8332)               | [7.2](https://www.openssh.com/releasenotes.html#7.2)-        | Use of RSA Keys with SHA-2 (`rsa-sha2-256`,        `rsa-sha2-512`)    将 RSA 密钥与 SHA-2 结合使用（`rsa-sha2-256`、 `RSA-SHA2-512`） |
| [RFC8709](https://tools.ietf.org/html/rfc8709)        [(e)](https://www.rfc-editor.org/errata_search.php?rfc=8709) | [6.5](https://www.openssh.com/releasenotes.html#6.5)-        | Ed25519 and Ed448 Public Key Algorithms (`ssh-ed25519` only)   Ed25519 和 Ed448 公钥算法（仅限 `ssh-ed25519`） |
| [RFC8731](https://tools.ietf.org/html/rfc8731)               | [7.3](https://www.openssh.com/releasenotes.html#7.3)-        | Key Exchange Method Using Curve25519 and Curve448        (`curve25519-sha256` only)  使用 Curve25519 和 Curve448 的密钥交换方法（仅限 `curve25519-sha256`） |

### SSH 协议版本 2 草案规范

| 规范                                                         | 版本                                                  | 描述                                                         |
| ------------------------------------------------------------ | ----------------------------------------------------- | ------------------------------------------------------------ |
| [draft-ietf-secsh-filexfer-02](https://tools.ietf.org/html/draft-ietf-secsh-filexfer-02) |                                                       | SSH 文件传输协议版本 3                                       |
| [draft-ietf-secsh-filexfer-extensions-00](https://tools.ietf.org/html/draft-ietf-secsh-filexfer-extensions-00) | [9.0](https://www.openssh.com/releasenotes.html#9.0)- | SFTP extension      [`copy-data`](https://datatracker.ietf.org/doc/html/draft-ietf-secsh-filexfer-extensions-00#section-7) SFTP 扩展 [`复制数据`](https://datatracker.ietf.org/doc/html/draft-ietf-secsh-filexfer-extensions-00#section-7) |
| [draft-ietf-secsh-filexfer-extensions-00](https://tools.ietf.org/html/draft-ietf-secsh-filexfer-extensions-00) | [9.1](https://www.openssh.com/releasenotes.html#9.1)- | SFTP extension      [`home-directory`](https://datatracker.ietf.org/doc/html/draft-ietf-secsh-filexfer-extensions-00#section-5) SFTP 扩展 [`home-directory （主目录）`](https://datatracker.ietf.org/doc/html/draft-ietf-secsh-filexfer-extensions-00#section-5) |
| [draft-ietf-curdle-ssh-kex-sha2-03](https://tools.ietf.org/html/draft-ietf-curdle-ssh-kex-sha2-03) | [7.3](https://www.openssh.com/releasenotes.html#7.3)- | Key Exchange (KEX) Method Updates and Recommendations   密钥交换 （KEX） 方法更新和建议 |
| [draft-ietf-secsh-scp-sftp-ssh-uri-04 草稿-ietf-secsh-scp-sftp-ssh-uri-04](https://tools.ietf.org/html/draft-ietf-secsh-scp-sftp-ssh-uri-04) | [7.6](https://www.openssh.com/releasenotes.html#7.6)- | Uniform Resource Identifier (URI) Scheme for SSH and SFTP (with the      exception of fingerprint)  SSH 和 SFTP 的统一资源标识符 （URI） 方案（指纹除外） |

### SSH 协议版本 2 供应商扩展

| 规范                                                         | 版本                                                         | 描述                                                         |
| ------------------------------------------------------------ | ------------------------------------------------------------ | ------------------------------------------------------------ |
| [PROTOCOL](https://cvsweb.openbsd.org/src/usr.bin/ssh/PROTOCOL?annotate=HEAD) |                                                              | An overview of all vendor extensions detailed below, and the      specifications of the following protocol extensions:       下面详述的所有供应商扩展的概述，以及 以下协议扩展的规范：        SSH2 connection:           SSH2 连接：            `eow@openssh.com`,              `no-more-sessions@openssh.com` `eow@openssh.com`， `no-more-sessions@openssh.com`            `hostkeys-00@openssh.com`,              `hostkeys-prove-00@openssh.com` (hostkey rotation)             `hostkeys-00@openssh.com`， `hostkeys-prove-00@openssh.com` （hostkey 轮换）`tun@openssh.com` (layer 2 and 3 tunnelling)             `tun@openssh.com`（第 2 层和第 3 层隧道）`direct-streamlocal@openssh.com`,              `forwarded-streamlocal@openssh.com`,              `streamlocal-forward@openssh.com`,              `cancel-streamlocal-forward@openssh.com`              (Unix domain socket forwarding)              `direct-streamlocal@openssh.com` ,              `forwarded-streamlocal@openssh.com` ,              `streamlocal-forward@openssh.com` ,              `cancel-streamlocal-forward@openssh.com`  （Unix 域套接字转发）`INFO@openssh.com` (BSD SIGINFO)             `INFO@openssh.com` （BSD SIGINFO）`publickey-hostbound-v00@openssh.com` (host-bound              public key authentication)            `publickey-hostbound-v00@openssh.com` （主机绑定 公钥身份验证）        SSH2 transport ciphers: `aes128-gcm@openssh.com`,            `aes256-gcm@openssh.com` SSH2 传输密码：`aes128-gcm@openssh.com`、 `aes256-gcm@openssh.com`        SSH2 transport MACs: `hmac-sha1-etm@openssh.com`,            `hmac-sha1-96-etm@openssh.com`,            `hmac-sha2-256-etm@openssh.com`,            `hmac-sha2-512-etm@openssh.com`,            `hmac-md5-etm@openssh.com`,            `hmac-md5-96-etm@openssh.com`,            `umac-64-etm@openssh.com`,            `umac-128-etm@openssh.com` SSH2 传输 MAC：`hmac-sha1-etm@openssh.com`、 `hmac-sha1-96-etm@openssh.com`， `hmac-sha2-256-etm@openssh.com`， `hmac-sha2-512-etm@openssh.com`， `hmac-md5-etm@openssh.com`， `hmac-md5-96-etm@openssh.com`， `umac-64-etm@openssh.com`， `umac-128-etm@openssh.com`       SFTP: `posix-rename@openssh.com`,            `statvfs@openssh.com`, `fstatvfs@openssh.com`,            `hardlink@openssh.com`, `fsync@openssh.com`,            `lesetstat@openssh.com`, `limits@openssh.com`,            `expand-path@openssh.com` SFTP：`posix-rename@openssh.com`、 `statvfs@openssh.com`、`fstatvfs@openssh.com`、 `hardlink@openssh.com`、`fsync@openssh.com`、 `lesetstat@openssh.com`、`limits@openssh.com`、 `expand-path@openssh.com` |
| [draft-miller-ssh-agent-04 草稿米勒 SSH 代理 04](https://tools.ietf.org/html/draft-miller-ssh-agent-04) |                                                              | ssh-agent protocol (`auth-agent@openssh.com`)   ssh-agent 协议 （`auth-agent@openssh.com`） |
| [PROTOCOL.certkeys](https://cvsweb.openbsd.org/src/usr.bin/ssh/PROTOCOL.certkeys?annotate=HEAD) |                                                              | `ssh-rsa-cert-v01@openssh.com`,        `ssh-dsa-cert-v01@openssh.com`,        `ecdsa-sha2-nistp256-cert-v01@openssh.com`,        `ecdsa-sha2-nistp384-cert-v01@openssh.com`,        `ecdsa-sha2-nistp521-cert-v01@openssh.com`,        `ssh-ed25519-cert-v01@openssh.com`,        `rsa-sha2-256-cert-v01@openssh.com`,        `rsa-sha2-512-cert-v01@openssh.com` : new public         key algorithms supporting certificates.   `ssh-rsa-cert-v01@openssh.com`， `ssh-dsa-cert-v01@openssh.com`，        `ecdsa-sha2-nistp256-cert-v01@openssh.com` ,        `ecdsa-sha2-nistp384-cert-v01@openssh.com` ,        `ecdsa-sha2-nistp521-cert-v01@openssh.com` ,        `ssh-ed25519-cert-v01@openssh.com` ,        `rsa-sha2-256-cert-v01@openssh.com` , `rsa-sha2-512-cert-v01@openssh.com` ： 新公共 支持证书的关键算法。 |
| [PROTOCOL.chacha20poly1305 协议.chacha20poly1305](https://cvsweb.openbsd.org/src/usr.bin/ssh/PROTOCOL.chacha20poly1305?annotate=HEAD) |                                                              | `chacha20-poly1305@openssh.com` authenticated encryption mode.   `chacha20-poly1305@openssh.com` 已认证的加密模式。 |
| [PROTOCOL.key](https://cvsweb.openbsd.org/src/usr.bin/ssh/PROTOCOL.key?annotate=HEAD) |                                                              | OpenSSH private key format (`openssh-key-v1`).   OpenSSH 私钥格式 （`openssh-key-v1`）。 |
| [PROTOCOL.krl 协议.krl](https://cvsweb.openbsd.org/src/usr.bin/ssh/PROTOCOL.krl?annotate=HEAD) |                                                              | Key Revocation Lists for OpenSSH keys and certificates.   OpenSSH 密钥和证书的密钥吊销列表。 |
| [PROTOCOL.mux 协议.mux](https://cvsweb.openbsd.org/src/usr.bin/ssh/PROTOCOL.mux?annotate=HEAD) |                                                              | Multiplexing protocol used by ssh(1) ControlMaster connection-sharing.   ssh（1） ControlMaster 连接共享使用的多路复用协议。 |
| [draft-miller-secsh-umac-01 草稿米勒 SECSH-UMAC-01](https://tools.ietf.org/html/draft-miller-secsh-umac-01) |                                                              | Use of UMAC in SSH (`umac-64@openssh.com`,        `umac-128@openssh.com`)   在 SSH 中使用 UMAC （`umac-64@openssh.com`， `umac-128@openssh.com`） |
| [draft-miller-secsh-compression-delayed-00 draft-miller-secsh-compression-delayed-00 （草稿米勒秒压缩延迟 00）](https://tools.ietf.org/html/draft-miller-secsh-compression-delayed-00) |                                                              | Delayed compression until after authentication        (`zlib@openssh.com`)   延迟压缩到身份验证后 （`zlib@openssh.com`） |
| [curve25519-sha256@libssh.org](https://git.libssh.org/projects/libssh.git/tree/doc/curve25519-sha256@libssh.org.txt) |                                                              | `curve25519-sha256@libssh.org` key exchange method.  This is       identical to `curve25519-sha256` as later published in       [RFC8731](https://tools.ietf.org/html/rfc8731).   `curve25519-sha256@libssh.org` 密钥交换方法。这与后来发布在`` [RFC8731](https://tools.ietf.org/html/rfc8731)。 |
| [sntrup761x25519-sha512@openssh.com](https://www.ietf.org/archive/id/draft-josefsson-ntruprime-ssh-02.html) |                                                              | `sntrup761x25519-sha512@openssh.com` key exchange method.  This is       identical to `sntrup761x25519-sha512` as later published in       [the IANA Secure Shell (SSH) Protocol Parameters](https://www.iana.org/assignments/ssh-parameters/ssh-parameters.xhtml#ssh-parameters-16).    `sntrup761x25519-sha512@openssh.com` 密钥交换方法。这与后来发布在`` [IANA Secure Shell （SSH） 协议参数 ](https://www.iana.org/assignments/ssh-parameters/ssh-parameters.xhtml#ssh-parameters-16)。 |
| [draft-kampanakis-curdle-pq-ssh-00](https://tools.ietf.org/html/draft-kampanakis-curdle-pq-ssh-00) | [8.0](https://www.openssh.com/releasenotes.html#8.0)-[8.5](https://www.openssh.com/releasenotes.html#8.5) | Post-quantum public key algorithms      (`sntrup4591761x25519-sha512@tinyssh.org`)  后量子公钥算法 （ `sntrup4591761x25519-sha512@tinyssh.org` ） |

### 其他规格

| 规范                                                         | 描述                                                         |
| ------------------------------------------------------------ | ------------------------------------------------------------ |
| [socks4.protocol](https://www.openssh.com/txt/socks4.protocol) | Used for `ssh(1) DynamicForward`.   SOCKS 协议版本 4 。用于 `ssh（1） DynamicForward`。 |
| [socks4a.protocol](https://www.openssh.com/txt/socks4a.protocol) | Used for `ssh(1) DynamicForward`.   SOCKS 协议版本 4a 。用于 `ssh（1） DynamicForward`。 |
| [RFC1928](https://tools.ietf.org/html/rfc1928)               | Used for `ssh(1) DynamicForward`.   SOCKS 协议版本 5 。用于 `ssh（1） DynamicForward`。 |
| [RFC1349](https://tools.ietf.org/html/rfc1349)        [RFC8325](https://tools.ietf.org/html/rfc8325) | IP Type of Service (ToS) and Differentiated Services.        OpenSSH will automatically set the IP Type of Service according to        RFC8325 unless otherwise specified via the `IPQoS`        keyword in [ssh_config](https://man.openbsd.org/ssh_config) and [sshd_config](https://man.openbsd.org/sshd_config).        Versions 7.7 and earlier will set it per rfc1349        unless otherwise specified.  IP 服务类型 （ToS） 和差异化服务。OpenSSH 将根据 RFC8325 自动设置 IP 服务类型，除非通过 `IPQoS` 另有指定 keyword [ssh_config](https://man.openbsd.org/ssh_config) 和 [sshd_config](https://man.openbsd.org/sshd_config)。除非另有说明，否则 7.7 及更早版本将根据 rfc1349 进行设置。 |

## 项目历史

In 1999, some OpenBSD developers set to the task of freeing SSH, cleaning up the license mess, and maintaining the codebase towards the future. 
1999 年，一些 OpenBSD 开发人员开始着手释放 SSH 、清理许可证混乱并维护未来的代码库。

Parts of OpenSSH still bear Tatu's license, which was contained in that release. That version, and earlier ones, used mathematical functions from the libgmp library, which was directly included at the time. It is now made available under the Lesser GNU Public License, but versions of that era were under the regular GNU Public License. 
OpenSSH 是 Tatu Ylönen 的原始免费 ssh 1.2.12 版本的衍生产品。该版本是最后一个足够免费重复使用的版本。OpenSSH  的某些部分仍然带有 Tatu 的许可证，该许可证包含在该版本中。该版本和更早的版本都使用了 libgmp  库中的数学函数，该库当时直接包含在内。它现在在 Lesser GNU Public License 下提供，但那个时代的版本是在常规的 GNU  Public License 下。

所有作品的组合许可证可在 [ https://cvsweb.openbsd.org/src/usr.bin/ssh/LICENCE](https://cvsweb.openbsd.org/src/usr.bin/ssh/LICENCE?rev=HEAD)。

Rapidly after Tatu's 1.2.12 release, newer versions bore successively more restrictive licenses, even though libgmp was still included and necessary for using the software.  That effectively made SSH a GPL violation.  The first of the restrictive licenses forbade people from making a Windows or DOS version.  Later licenses restricted the use of ssh in a commercial environment, instead requiring companies to buy an expensive version from a company called Datafellows. 
在 Tatu 的 1.2.12 版本发布后不久，新版本接连带有更严格的许可证，尽管 libgmp 仍然包含在内并且是使用该软件所必需的。这实际上使 SSH 成为 GPL 违规。第一个限制性许可证禁止人们制作 Windows 或 DOS 版本。后来的许可证限制了 ssh  在商业环境中的使用，而是要求公司从一家名为 Datafellows 的公司购买昂贵的版本。

Word of mouth has it that OSSH was integrated at the time into some commercial products in Sweden. OSSH never graduated to SSH 2 protocol support. Björn probably ceased development as OpenSSH became mature. 
1999 年初，Björn Grönvall 重新发现了旧的免费版本 并开始修复错误。他的 ssh 版本称为 [OSSH](https://pkgserver.pdc.kth.se/pub/krypto/ossh/) ，并且仅支持 SSH 1.3 协议。口耳相传，OSSH 当时已集成到瑞典的一些商业产品中。OSSH 从未过渡到 SSH 2 协议支持。Björn 可能随着 OpenSSH 的成熟而停止了开发。

OpenBSD project members became aware of Björn's work less than two months before the [OpenBSD 2.6 release](https://www.openbsd.org/26.html). We wanted to include support for the ssh protocol in the 2.6 release, but we had to make sure that it was perfect. Therefore, we decided to immediately fork from the OSSH release, The initial import was done on Sep 26, 1999, and, at the time of release two months later, many of the source code files were already at RCS revision 1.34... some as high as 1.66.
OpenBSD 项目成员在不到两个月的时间里就知道了 Björn 的工作 在 [OpenBSD 2.6 版本 ](https://www.openbsd.org/26.html)。我们希望在 2.6 版本中包括对 ssh 协议的支持，但我们必须确保它是完美的。因此，我们决定立即从 OSSH 版本分叉出来，并使用与原始 OpenBSD 安全审计流程相同的流程进行快速开发。初始导入于 1999 年 9 月 26 日完成，在两个月后发布时，许多源代码文件已经是 RCS 修订版  1.34......有些高达 1.66。开发确实进行得非常快，因为我们有截止日期要满足。

以下团队成员参与其中：

- Theo de Raadt (CANADA) started by removing non-portabilities which made the code harder to read — the goal being simpler source code, so that security holes and other issues could be spotted easier. 
  Theo de Raadt （加拿大） 首先删除了使代码更难阅读的不可移植性 — 目标是简化源代码，以便更容易发现安全漏洞和其他问题。
- Niels Provos (GERMANY but living in USA) quickly removed the remaining cryptographic and GPL'd components by doing road trips to Canada, so that we could end up with a completely freely reusable source code base. 
  Niels Provos（德国，但居住在美国）通过前往加拿大的公路旅行，迅速删除了剩余的加密和 GPL 组件，这样我们就可以得到一个完全自由可重用的源代码库。
- Markus Friedl (GERMANY) jumped in and very quickly managed to replace the SSH 1.3 protocol code from the 1.2.12 release, with a SSH 1.5 protocol implementation compatible with the modern "ssh 1.2.27" series (this change was needed to operate with a lot of SSH-compatible Windows clients which lack support for SSH 1.3 protocol). He added SSH 1.5 protocol support in such a way that SSH 1.3 protocol support remained operational.  Later, he also added support for SSH 2 protocol and SFTP. 
  Markus Friedl（德国）加入进来，并很快设法用与现代“SSH 1.2.27”系列兼容的 SSH 1.5 协议实现替换了 1.2.12 版本中的  SSH 1.3 协议代码（此更改对于许多不支持 SSH 1.3 协议的 SSH 兼容 Windows 客户端进行作是必需的）。他添加了 SSH  1.5 协议支持，使 SSH 1.3 协议支持保持运行。后来，他还添加了对 SSH 2 协议和 SFTP 的支持。
- Bob Beck (CANADA) helped with Makefile magic to ensure that we could compile OpenSSL without patented algorithms. Because OpenBSD 2.6 was shipping before the RSA patent expiration date, we needed to ship our CD with libssl and libcrypto shared libraries which lacked RSA.  At install time, the user was able to replace these libraries via FTP/HTTP over the Internet.  Luckily this kind of hackery is no longer needed. 
  Bob Beck （加拿大） 帮助开发了 Makefile 魔术，确保我们可以在没有专利算法的情况下编译 OpenSSL。因为 OpenBSD 2.6 是在 RSA 专利到期日之前发布的，所以我们需要在发布缺少 RSA 的 libssl 和 libcrypto 共享库的 CD  上。在安装时，用户能够通过 Internet 上的 FTP/HTTP 替换这些库。幸运的是，不再需要这种黑客。
- Aaron Campbell （加拿大） 改进了许多文档缺陷和其他一些代码问题。主要是因为他，手册页如此完整。
- Dug Song (USA) helped with some authentication issues in the KerberosIV case (his changes were carefully checked to ensure they stayed away from any cryptography, and only touched on authentication issues). 
  Dug Song （USA） 帮助解决了 KerberosIV 案例中的一些身份验证问题（他的更改经过仔细检查，以确保它们远离任何加密技术，并且只涉及身份验证问题）。

Therefore, the version of OpenSSH was based on these older versions of ssh 1.2.12, but with many bugs removed and newer features re-added: 
因此，OpenSSH 的版本基于这些旧版本的 ssh 1.2.12，但删除了许多错误并重新添加了新功能：

- has all components of a restrictive nature (i.e. patents, see [ssl](https://man.openbsd.org/ssl.8)) directly removed from the source code; any licensed or patented components are chosen from external libraries. 
  直接从源代码中删除了所有具有限制性的组件（即专利，参见 [SSL](https://man.openbsd.org/ssl.8)）;任何许可或专利组件均从外部库中选择。
- supports one-time password authentication with [skey](https://man.openbsd.org/skey.1). 
  支持一次性密码身份验证 [skey](https://man.openbsd.org/skey.1) 的
- hundreds of other changes that people can spot in the new man pages, and in the source code changes. 
  人们可以在新的手册页和源代码更改中发现数百个其他更改。

这标志着 OpenSSH 1.2.2 的发布，该版本于 1999 年 12 月 1 日随 OpenBSD 2.6 一起发布。截至那时，大多数  OpenSSH 开发由 Aaron Campbell、Bob Beck、Markus Friedl、Niels Provos、Theo de  Raadt 和 Dug Song 完成。感谢那些发现错误并报告错误的人。

### 移植 OpenSSH

from the start of our own efforts, we have felt that even the original ssh code was too complicated, it simply had too many operating system dependencies to deal with.  Our approach to writing completely secure and rock solid code avoids dealing with excessive differences like that.  Thus, to make the entire development process easier on us all, we decided to split our core development efforts from portability developments. This has worked out very well for us.  (As a case in point, compare the number of lines of code between the baseline and portable versions). 
几乎在我们发布协议 1 实现后，各种非 OpenBSD 小组都非常非常感兴趣。Damien Miller、Philip Hands 和其他一些人开始将  OpenSSH 移植到 Linux 和其他各种 Unix 操作系统。从我们自己的努力开始，我们就觉得即使是原来的 ssh  代码也太复杂了，它只是有太多的作系统依赖需要处理。我们编写完全安全且坚如磐石的代码的方法避免了处理此类过多的差异。因此，为了让我们所有人的整个开发过程更轻松，我们决定将核心开发工作与可移植性开发分开。这对我们来说效果非常好。（例如，比较基线版本和可移植版本之间的代码行数）。

### SSH 2 协议支持

Slaving away for months, he managed to keep OpenSSH slim and lean, while at the same time managing to turn it into a single piece of software that could do both the SSH 1 and SSH 2 protocols.  Most of the checking of Markus' changes were done by Niels Provos and Theo de Raadt. 
随着 OpenBSD 2.6 版本的发布，Markus Friedl 决定寻求 [SSH 2 协议](https://www.openssh.com/goals.html)支持。几个月来，他设法保持 OpenSSH 的精简和精简，同时设法将其变成一个可以同时执行 SSH 1 和 SSH 2 协议的软件。这个版本称为 OpenSSH  2.0，于 2000 年 6 月 15 日随 OpenBSD 2.7 一起发布。对 Markus 更改的大部分检查是由 Niels Provos 和 Theo de Raadt 完成的。感谢 Bob Beck 将外部 SSL 库更新到较新版本。

### SFTP 支持

对 SFTP 子协议服务器端的支持由 Markus Friedl 编写，并在 2000 年 11 月的 2.3.0 版本中发布。不久之后，Damien Miller 开始开发 sftp 客户端，该客户端首次在 2.5.0 中提供。

### 扫描 SSH 服务器版本

为了便于监控已部署的 SSH 服务器，例如，对于公司网络，Niels Provos 写道 [scanssh](https://www.monkey.org/~provos/scanssh/) 工具。scanssh 扫描地址和网络列表，以查找正在运行的 SSH 服务器及其版本号。它支持从大型网络范围内随机选择 IP 地址，可用于收集有关公司或整个 Internet 中 SSH 服务器使用情况的统计信息。统计信息包括支持的 SSH 协议以及正在使用的软件版本。

## 用户

已知以下操作系统和产品将 OpenSSH 集成到基本系统中。

此列表按时间顺序排列，集成它的系统首先列出。

- [OpenBSD](https://www.openbsd.org/)
- [FreeBSD](https://www.freebsd.org/)
- BSDi BSD/OS
- [NetBSD](https://www.netbsd.org/)
- Computone
- [Stallion](https://www.lantronix.com/)
- [Cygwin](https://www.cygwin.com/)
- [Mac OS X 版本 10.1 及更高版本](https://www.apple.com/macos/)
- [HP Procurve Switch 4108GL and 2524/2512
  HP Procurve 交换机 4108GL 和 2524/2512](https://www.hpe.com/us/en/networking/switches.html)
- [IBM AIX](https://www-01.ibm.com/support/docview.wss?uid=isg1fileset2031326864)
- [Sun Solaris 9 及更高版本 ](https://www.oracle.com/sun/)（名为 [SunSSH](https://docs.oracle.com/cd/E23824_01/html/821-1456/sshuser-6.html)）
- [SmoothWall](http://www.smoothwall.org/)
- [SGI Irix](https://web.archive.org/web/20060117215707/http://www.sgi.com/products/software/irix/releases/irix6521.html)
- [ThinLinc](https://www.cendio.com/)
- [Nokia IPSO](https://www.nokia.com/)
- [ Cisco CSS11500 series content services switches
  Cisco CSS11500 系列内容服务交换机](https://www.cisco.com/c/en/us/obsolete/application-networking-services/cisco-css-11500-series-content-services-switches.html)
- [ Cisco SN 5400 series storage routers
  Cisco SN 5400 系列存储路由器](https://www.cisco.com/c/en/us/obsolete/storage-networking/cisco-sn-5400-series-storage-routers.html)
- TopLayer IDS balancers
- [NTI SSH Serial Port Switch
  NTI SSH 串换机](https://www.networktechinc.com/srvsw-term-ssh.html)
- [Bluecoat (formerly Cacheflow) Proxy SG
  Bluecoat（以前称为 Cacheflow）代理 SG](https://www.symantec.com/products/proxy-sg-and-advanced-secure-gateway)
- [Novell NetWare](http://www.novell.com/documentation/oes2/oes_implement_lx_nw/index.html?page=/documentation/oes2/oes_implement_lx_nw/data/manage-ssh.html)
- [Digi CM Console Servers](http://www.digi.com/products/consolemanagement/digicm.jsp)
- [Alcatel OmniSwitch](http://www.alcatel.com/enterprise/en/technologies/technology_ip_networking/security/ssh.html)
- [Dell PowerConnect L2 和 L3 交换机](http://www1.us.dell.com/content/products/category.aspx/networking?c=us&cs=555&l=en&s=biz)
- [HP-UX](http://www.hp.com/products1/unix/operating/index.html) (known as [HP-UX Secure Shell](http://www.docs.hp.com/en/T1471-90015/index.html)) 
  [HP-UX](http://www.hp.com/products1/unix/operating/index.html)（称为 [HP-UX 安全外壳 ](http://www.docs.hp.com/en/T1471-90015/index.html)）
- [Packeteer PacketShaper](http://www.packeteer.com/prod-sol/products/packetshaper.cfm) 6.0 及更高版本。
- [Juniper Networks JUNOS](http://www.juniper.net/products/junos/)
- 所有 Linux 系统，例如 Red Hat。
- [Microsoft Windows](https://opensource.microsoft.com/?tag=openssh)

We are certain there are many other vendors, systems, and products, but we prefer to work on the software rather than maintaining a list on a web page, so please only tell us about items missing on this list when it is important. 
我们确信还有许多其他供应商、系统和产品，但我们更喜欢在软件上工作，而不是在网页上维护列表，因此请仅在重要时告诉我们此列表中缺少的项目。

​		

现有两个 SSH 版本： 版本 1 和较新的版本 2。Red Hat Enterprise Linux 8 中的 `OpenSSH` 套件只支持 SSH 版本 2，其增强的密钥交换算法不会受到版本 1 中已知漏洞的影响。 

`OpenSSH`，作为 RHEL 核心加密子系统之一使用系统范围的加密策略。这样可确保在默认配置中禁用弱密码套件和加密算法。要调整策略，管理员必须使用 `update-crypto-policies` 命令更严格或者更松一些设置，或者手动选择不使用系统范围的加密策略。 

`OpenSSH` 套件使用两组不同的配置文件：用于客户端程序（即 `ssh`、`scp` 和 `sftp`）的配置文件，和用于服务器（`sshd` 守护进程）的配置文件。系统范围的 SSH 配置信息保存在 `/etc/ssh/` 目录中。用户特定的 SSH 配置信息保存在用户主目录中的 `~/.ssh/` 中。

Red Hat Enterprise Linux 8 包括基本的 `OpenSSH` 软件包：

* openssh
* openssh-server
* openssh-clients
* openssl-libs

主机密钥验证使用 SSH 协议的主机。主机密钥是首次安装 `OpenSSH` 时或主机第一次引导时自动生成的加密密钥。 				

**其它资源**

- 						使用 man `-k ssh 命令列出 man page`。 				
- 						[使用系统范围的加密策略](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/security_hardening/using-the-system-wide-cryptographic-policies_security-hardening)。 				
=======
OpenSSH(Open Secure Shell,开放安全Shell)
## 安装

```bash
# CentOS
yum install openssh-server openssh openssh-clients openssh-askpass

systemctl start sshd
systemctl enable sshd
```
## SSH 公钥和私钥

### 生成密钥的过程

```bash
ssh-keygen -t rsa
```

将显示以下内容：

```bash
Generating public/private rsa key pair.
Enter file in which to save the key (/root/.ssh/id_rsa):
```

按 Enter 键表示保存在默认位置。接下来，系统将显示：

```bash
Enter passphrase (empty for no passphrase):
```

只需按 Enter 键。最后，系统将要求您重新输入密码：

```bash
Enter same passphrase again:
```

最后再按一次 Enter 键。

现在，.ssh 目录中应该有一个 RSA 类型的公钥和私钥对：

```bash
ls -a .ssh/
.  ..  id_rsa  id_rsa.pub
```

需要将公钥（id_rsa.pub）发送到将要访问的每台计算机上。在执行此操作前，需要确保可以通过 SSH 连接到服务器。

可以使用 DNS 名称或 IP 地址通过 SSH 访问它们。对于每台服务器，尝试以 SSH 登入，并为每台计算机打开终端窗口：

```bash
ssh -l root web.ourourdomain.com
```

假设顺利登录到计算机上，那么下一步就是将公钥发送到每个服务器：

```bash
scp .ssh/id_rsa.pub root@web.ourourdomain.com:/root/
```

对每台计算机重复此步骤。

在每个打开的终端窗口中，输入以下命令，您应该看到 *id_rsa.pub*：

```bash
ls -a | grep id_rsa.pub
```

如果正确，现在准备在每台服务器的 *.ssh* 目录中创建或添加 *authorized_keys* 文件。在每台服务器上，输入以下命令：

```bash
ls -a .ssh
```

**重要！请务必仔细阅读以下内容。如果您不确定是否会破坏某些内容，那么在继续之前，请在每台计算机上创建 authorized_keys（如果存在）的备份副本。**

如果没有列出 *authorized_keys* 文件，那么通过在 */root* 目录中输入以下命令来创建它：

```
cat id_rsa.pub > .ssh/authorized_keys
```

如果 *authorized_keys* 已存在，那么只需要将新的公钥附加到已存在的公钥上：

```
cat id_rsa.pub >> .ssh/authorized_keys
```

将密钥添加到 *authorized_keys* 或创建的 *authorized_keys* 文件后，请再次尝试从 Rocky Linux 工作站通过 SSH 连接到服务器。此时将没有提示您输入密码。

确认无需密码即可进行 SSH 登录后，请从每台计算机的 */root* 目录中删除 id_rsa.pub 文件。

```
rm id_rsa.pub
```

### 目录和 authorized_keys 安全

在每台目标计算机上，确保应用了以下权限：

```
chmod 700 .ssh/` `chmod 600 .ssh/authorized_keys
```



## SSH 公钥和私钥

### 生成密钥的过程

```bash
ssh-keygen -t rsa
```

将显示以下内容：

```bash
Generating public/private rsa key pair.
Enter file in which to save the key (/root/.ssh/id_rsa):
```

按 Enter 键表示保存在默认位置。接下来，系统将显示：

```bash
Enter passphrase (empty for no passphrase):
```

只需按 Enter 键。最后，系统将要求您重新输入密码：

```bash
Enter same passphrase again:
```

最后再按一次 Enter 键。

现在，.ssh 目录中应该有一个 RSA 类型的公钥和私钥对：

```bash
ls -a .ssh/
.  ..  id_rsa  id_rsa.pub
```

需要将公钥（id_rsa.pub）发送到将要访问的每台计算机上。在执行此操作前，需要确保可以通过 SSH 连接到服务器。

可以使用 DNS 名称或 IP 地址通过 SSH 访问它们。对于每台服务器，尝试以 SSH 登入，并为每台计算机打开终端窗口：

```bash
ssh -l root web.ourourdomain.com
```

假设顺利登录到计算机上，那么下一步就是将公钥发送到每个服务器：

```bash
scp .ssh/id_rsa.pub root@web.ourourdomain.com:/root/
```

对每台计算机重复此步骤。

在每个打开的终端窗口中，输入以下命令，您应该看到 *id_rsa.pub*：

```bash
ls -a | grep id_rsa.pub
```

如果正确，现在准备在每台服务器的 *.ssh* 目录中创建或添加 *authorized_keys* 文件。在每台服务器上，输入以下命令：

```bash
ls -a .ssh
```

**重要！请务必仔细阅读以下内容。如果您不确定是否会破坏某些内容，那么在继续之前，请在每台计算机上创建 authorized_keys（如果存在）的备份副本。**

如果没有列出 *authorized_keys* 文件，那么通过在 */root* 目录中输入以下命令来创建它：

```
cat id_rsa.pub > .ssh/authorized_keys
```

如果 *authorized_keys* 已存在，那么只需要将新的公钥附加到已存在的公钥上：

```
cat id_rsa.pub >> .ssh/authorized_keys
```

将密钥添加到 *authorized_keys* 或创建的 *authorized_keys* 文件后，请再次尝试从 Rocky Linux 工作站通过 SSH 连接到服务器。此时将没有提示您输入密码。

确认无需密码即可进行 SSH 登录后，请从每台计算机的 */root* 目录中删除 id_rsa.pub 文件。

```
rm id_rsa.pub
```

### 目录和 authorized_keys 安全

在每台目标计算机上，确保应用了以下权限：

```
chmod 700 .ssh/` `chmod 600 .ssh/authorized_keys
```

## 服务器

**/etc/ssh/sshd_config** 

```bash
#	$OpenBSD: sshd_config,v 1.100 2016/08/15 12:32:04 naddy Exp $

# This is the sshd server system-wide configuration file.  See
# sshd_config(5) for more information.

# This sshd was compiled with PATH=/usr/local/bin:/usr/bin

# The strategy used for options in the default sshd_config shipped with
# OpenSSH is to specify options with their default value where
# possible, but leave them commented.  Uncommented options override the
# default value.

# If you want to change the port on a SELinux system, you have to tell
# SELinux about this change.
# semanage port -a -t ssh_port_t -p tcp #PORTNUMBER
#
#Port 22
# 默认端口22
#AddressFamily any
#ListenAddress 0.0.0.0
#ListenAddress ::
# 设定sshd服务端监听的IP地址

#Hostkey /etc/ssh/ssh_host_key
HostKey /etc/ssh/ssh_host_rsa_key
#HostKey /etc/ssh/ssh_host_dsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key

#ServerKeyBits 1024
# 设置服务器密钥的位数。最小值为512，默认值为1024。

# Ciphers and keying
#RekeyLimit default none

# Logging
#SyslogFacility AUTH

#LogLevel INFO

# Authentication:

#LoginGraceTime 2m
# 设置如果用户不能成功登录，在切断连接之前，服务器需要等待的时间。
#PermitRootLogin yes
# 是否允许root用户直接登录
#StrictModes yes
# 设置在接收登录请求前是否检查用户主目录和rhosts文件的权限和所有权。建议开启。
#MaxAuthTries 6
# 最大密码尝试次数
#MaxSessions 10
# 最大终端数量

#PubkeyAuthentication yes

# The default is to check both .ssh/authorized_keys and .ssh/authorized_keys2
# but this is overridden so installations will only check .ssh/authorized_keys
AuthorizedKeysFile	.ssh/authorized_keys

#AuthorizedPrincipalsFile none

#AuthorizedKeysCommand none
#AuthorizedKeysCommandUser nobody

# For this to work you will also need host keys in /etc/ssh/ssh_known_hosts
#HostbasedAuthentication no
# Change to yes if you don't trust ~/.ssh/known_hosts for
# HostbasedAuthentication
# 设置是否在进行RhostsRSAAuthentication安全认证的时候忽略用户的~/.ssh/known_hosts。
#IgnoreUserKnownHosts no
# Don't read the user's ~/.rhosts and ~/.shosts files
# 设置RhostsRSA验证和Host-based验证的时候是否使用.rhosts和.shosts文件。
#IgnoreRhosts yes

# To disable tunneled clear text passwords, change to no here!
#PermitEmptyPasswords no
# 禁止使用空密码登录


# Change to no to disable s/key passwords
#ChallengeResponseAuthentication yes
ChallengeResponseAuthentication no

# Kerberos options
#KerberosAuthentication no
#KerberosOrLocalPasswd yes
#KerberosTicketCleanup yes
#KerberosGetAFSToken no
#KerberosUseKuserok yes

# GSSAPI options
GSSAPIAuthentication yes
GSSAPICleanupCredentials no
#GSSAPIStrictAcceptorCheck yes
#GSSAPIKeyExchange no
#GSSAPIEnablek5users no

# Set this to 'yes' to enable PAM authentication, account processing,
# and session processing. If this is enabled, PAM authentication will
# be allowed through the ChallengeResponseAuthentication and
# PAM authentication via ChallengeResponseAuthentication may bypass
# the setting of "PermitRootLogin without-password".
# If you just want the PAM account and session checks to run without
# and ChallengeResponseAuthentication to 'no'.
# WARNING: 'UsePAM no' is not supported in Red Hat Enterprise Linux and may cause several
# problems.
UsePAM yes

#AllowAgentForwarding yes
#AllowTcpForwarding yes
#GatewayPorts no
X11Forwarding yes
#X11DisplayOffset 10
#X11UseLocalhost yes
#PermitTTY yes
# 是否在用户登录的时候显示/etc/motd文件中的信息。
#PrintMotd yes
#PrintLastLog yes
#TCPKeepAlive yes
#UseLogin no
#UsePrivilegeSeparation sandbox
#PermitUserEnvironment no
#Compression delayed
#ClientAliveInterval 0
#ClientAliveCountMax 3
#ShowPatchLevel no
#UseDNS yes
#PidFile /var/run/sshd.pid
#MaxStartups 10:30:100
#PermitTunnel no
#ChrootDirectory none
#VersionAddendum none

# no default banner path
#Banner none

# Accept locale-related environment variables
AcceptEnv LANG LC_CTYPE LC_NUMERIC LC_TIME LC_COLLATE LC_MONETARY LC_MESSAGES
AcceptEnv LC_PAPER LC_NAME LC_ADDRESS LC_TELEPHONE LC_MEASUREMENT
AcceptEnv LC_IDENTIFICATION LC_ALL LANGUAGE
AcceptEnv XMODIFIERS

# override default of no subsystems
Subsystem	sftp	/usr/libexec/openssh/sftp-server

# Example of overriding settings on a per-user basis
#Match User anoncvs
#	X11Forwarding no
#	AllowTcpForwarding no
#	PermitTTY no
#	ForceCommand cvs server

UseDNS no
AddressFamily inet
# 在记录来自sshd的消息时，是否给出设备代码。
SyslogFacility AUTHPRIV
PermitRootLogin yes
PasswordAuthentication no
# 不使用密码验证
```

## 客户端
查看版本号

```bash
ssh -v
```



## 安全加固
1. 强化密码登录

   使用一个密码生成工具，例如 pwgen。pwgen 有几个选项，最有用的就是密码长度的选项（例如，pwgen 12 产生一个12位字符的密码）。 
   不要重复使用密码。

2. 为 SSH 服务开启一个非默认的监听端口。  
3. 使用 Fail2ban 来动态保护服务器，使服务器免于被暴力攻击。  
4. 使用不常用的用户名。绝不能让 root 可以远程登录，并避免用户名为“admin”。

### 设置空闲超时退出

设置 SSH 空闲超时退出时间，可降低未授权用户访问其他用户 ssh 会话的风险。

编辑 /etc/ssh/sshd_config ，将 ClientAliveInterval 设置为 300 到 900，即 5 - 15 分钟，将 ClientAliveCountMax 设置为 0 - 3 之间。

```bash
ClientAliveInterval 600
ClientAliveCountMax 2
```









2.解决 Too Many Authentication Failures 报错

在（客户端的） ~/.ssh/config 文件设置强制密码登录。如果这个文件不存在，首先创个 ~/.ssh/ 目录。

    $ mkdir ~/.ssh
    $ chmod 700 ~/.ssh

然后在一个文本编辑器创建 ~/.ssh/confg 文件，输入以下行，使用你自己的远程域名替换 HostName。

    HostName remote.site.com
    PubkeyAuthentication=no

（注：这种错误发生在使用一台 Linux 机器使用 ssh 登录另外一台服务器时，你的 .ssh 目录中存储了过多的私钥文件，而 ssh 客户端在你没有指定 -i 选项时，会默认逐一尝试使用这些私钥来登录远程服务器后才会提示密码登录，如果这些私钥并不能匹配远程主机，显然会触发这样的报错，甚至拒绝连接。因此本条是通过禁用本地私钥的方式来强制使用密码登录——显然这并不可取，如果你确实要避免用私钥登录，那你应该用 -o PubkeyAuthentication=no 选项登录。显然这条和下两条是互相矛盾的，所以请无视本条即可。）

### 故障排查：PAM 模块缺失与废弃选项告警

在 RHEL 8 及以后（CentOS 8 / Rocky 8 / Alma / TencentOS 等）的 `/var/log/secure`（Ubuntu 为 `/var/log/auth.log`）中常见如下三类共存但互不相同的日志，需分开处理：

```text
PAM unable to dlopen(/usr/lib64/security/pam_tally2.so): cannot open shared object file
PAM adding faulty module: /usr/lib64/security/pam_tally2.so
rexec line 147: Deprecated option RhostsRSAAuthentication
rexec line 149: Deprecated option RSAAuthentication
Failed password for root from <ip> port <port> ssh2
```

1. **`pam_tally2.so` 缺失是真正需要修复的问题**。RHEL 8 起 pam 包已移除 `pam_tally2`，替代模块为 `pam_faillock`。银河麒麟 V10 SP3 **2403 官方发布说明 5.3.17 pam** 明确写有「移除已弃用的 pam_tally 和 pam_tally2 模块，使用 pam_faillock 代替」，因此 **2303 → 2403 就地升级即使一行配置都没改，也会因 pam 包被替换而报此错**；CentOS 7 时代的加固命令（如本库 `操作系统/Linux/安全加固.md` 与 `Ansible/playbooks/Safe_login.yml` 中的 `sed -i ... pam_tally2.so`）照搬到 8+ 同样会触发，但不是唯一原因。若该行控制标志为 `required`，密码认证的 PAM auth 栈会失败——**密码可能输对也登不上**；而公钥认证跳过 PAM 的 auth 栈（只走 account/session），所以当前若用密钥登录，会话看起来仍正常，问题不易察觉。
2. **`RhostsRSAAuthentication` / `RSAAuthentication` 仅是废弃告警**。麒麟 2403 发布说明 **5.4.1 security-tool** 写明「在 sshd 的默认配置项中删除已弃用的选项 RSAAuthentication 和 RhostsRSAAuthentication 选项」。就地升级保留旧 `sshd_config`，新版 sshd 载入时才会开始告警——配置没变，是解释器变严了。注释掉即可，不影响登录。
3. **`Failed password` 表示密码校验失败**，与前两条 PAM 日志无因果关系，需另查 `lastb`、`/var/log/secure` 判断是误输还是爆破。来源若落在 `100.64.0.0/10`，通常是云厂商 VPC 内网地址。

#### 为什么"没改配置"也会不兼容

就地升级替换的是 `/usr/lib64/security/*.so`、`/usr/sbin/sshd` 等二进制，而 `/etc/pam.d/*`、`/etc/ssh/sshd_config` 属配置文件，升级会保留原样，于是出现"配置未变、行为变了"：

- `pam_tally2` 行通常来自旧版等保加固模板（麒麟 V10 出厂 PAM 栈一般是 `pam_faillock`）；2403 删除该模块后，配置里的引用变成悬空引用。
- `RSAAuthentication` / `RhostsRSAAuthentication` 更像 2303 默认 `sshd_config` 自带的行；2403 新镜像不再放这两行，但就地升级保留旧文件，新版 sshd 载入时才开始告警。

因此「镜像/交付方按老基线做过配置 + 升级到 2403」这个解释成立；但日志本身无法区分加固方是云厂商还是前任运维，可用下列命令追溯：

```bash
cat /etc/.kyinfo
rpm -qVa pam openssh-server
grep -rn 'pam_tally2' /etc/pam.d/
ls -l --time-style=full-iso /etc/pam.d/system-auth /etc/pam.d/sshd
```

#### 处理步骤

> 全程保留一个已登录会话，另开终端验证成功后再关闭；PAM 配置错误可能直接把自己锁在门外。

```bash
# 确认环境、定位残留
cat /etc/os-release
grep -rn 'pam_tally2' /etc/pam.d/
authselect current
ls -l /usr/lib64/security/pam_faillock.so

# 备份并清理 sshd 的残留行
cp -a /etc/pam.d/sshd /etc/pam.d/sshd.bak.$(date +%F)
sed -i '/pam_tally2\.so/d' /etc/pam.d/sshd

# RHEL 8+ 首选：用 authselect 启用 faillock
authselect enable-feature with-faillock
authselect apply-changes

# 阈值写入配置文件，不要直接改生成文件 /etc/pam.d/system-auth
cat > /etc/security/faillock.conf <<'EOF'
deny = 5
unlock_time = 600
even_deny_root
root_unlock_time = 300
EOF

# 注释废弃项
sed -i '/^[[:space:]]*\(RhostsRSAAuthentication\|RSAAuthentication\)/s/^/# /' /etc/ssh/sshd_config

# 校验并生效
sshd -t
systemctl reload sshd

# 查看/解锁失败计数
faillock --user root
faillock --user root --reset
```

若系统无 `authselect`，才手工在 `/etc/pam.d/system-auth` 与 `/etc/pam.d/password-auth` 加入三行（注意顺序）：

```text
auth        required     pam_faillock.so preauth silent deny=5 unlock_time=600 even_deny_root root_unlock_time=300
auth        [default=die] pam_faillock.so authfail deny=5 unlock_time=600 even_deny_root root_unlock_time=300
account     required     pam_faillock.so
```

RHEL 8+ 的 `/etc/pam.d/system-auth` 是 `authselect` 生成的软链，手工修改会被 `authselect apply-changes` 覆盖，因此优先用 `authselect enable-feature with-faillock`；但 `/etc/pam.d/sshd` 中残留的 `pam_tally2` 行不会被 authselect 清理，必须手动删除。

#### 公网生产环境：分两步变更

升级后发现此类日志时，**不要一次性把恢复与加固叠在一起做**：

1. **先恢复可用性**：只删除/注释 `pam_tally2` 残留行 → `sshd -t` → `systemctl reload sshd` → 另开终端验证密码登录成功。此时先不启用 faillock。
2. **再补基线**：确认 `authselect current` 可用后，按上文启用 faillock 并设置阈值，再复验密码登录与 `faillock --user root`。
3. 全程保留云控制台 / VNC / 带外通道；`PermitRootLogin no`、`PasswordAuthentication no` 等收紧操作必须等密钥登录实测通过后再做。公网机器上 `Failed password` 属常见背景噪声，但应查 `lastb` 确认来源，必要时用安全组限制来源 IP。

版本依据：[银河麒麟高级服务器操作系统 V10 SP3 2403 版本发布说明](https://www.kylinos.cn/upload/1/kycms/20250617/1934912227485257728.pdf)，见 5.3.17 pam、5.4.1 security-tool。

#### 应急恢复脚本（远程已断、仅云控制台可用时）

让云服务商在控制台 root 窗口整段粘贴。只备份和注释，不删文件；PAM 配置对新连接立即生效，无需重启机器。执行完回传输出。

```bash
TS=$(date +%F-%H%M%S); D=/root/ssh-fix-$TS; mkdir -p "$D"
cp -a /etc/pam.d/system-auth /etc/pam.d/password-auth /etc/pam.d/sshd /etc/ssh/sshd_config "$D"/ 2>/dev/null
cp -a /etc/pam.d/system-auth-ac /etc/pam.d/password-auth-ac "$D"/ 2>/dev/null

echo '=== 1. 残留 pam_tally2 ==='
grep -rn 'pam_tally2' /etc/pam.d/* || echo none

echo '=== 2. 注释 pam_tally2（立即生效） ==='
for f in $(grep -rl 'pam_tally2' /etc/pam.d/* 2>/dev/null); do
  t=$(readlink -f "$f")
  sed -i '/pam_tally2/s/^/# EMERGENCY-20261211 /' "$t"
done
grep -rn 'pam_tally2' /etc/pam.d/* || echo cleaned

echo '=== 3. 清失败计数 ==='
faillock --user root --reset 2>/dev/null || echo 'faillock not active'
command -v pam_tally2 >/dev/null && pam_tally2 --user root --reset 2>/dev/null || true

echo '=== 4. 注释废弃 sshd 选项 ==='
sed -i '/^[[:space:]]*RhostsRSAAuthentication/s/^/# EMERGENCY-20261211 /' /etc/ssh/sshd_config
sed -i '/^[[:space:]]*RSAAuthentication/s/^/# EMERGENCY-20261211 /' /etc/ssh/sshd_config

echo '=== 5. 关键登录项（务必回传） ==='
grep -Ei '^[[:space:]]*(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|AllowUsers|MaxAuthTries|KbdInteractiveAuthentication|ChallengeResponseAuthentication)' /etc/ssh/sshd_config

echo '=== 6. 校验并生效 ==='
if sshd -t; then echo 'sshd -t OK'; systemctl reload sshd 2>/dev/null || systemctl restart sshd; else echo 'SSHD CONFIG ERROR - STOP'; fi
systemctl is-active sshd

echo '=== 7. 最近认证日志（务必回传） ==='
grep -E 'Accepted|Failed|error:|PAM' /var/log/secure | tail -30
echo "BACKUP=$D"
```

客户端复验：

```bash
ssh -vvv -o PreferredAuthentications=password -o PubkeyAuthentication=no root@公网IP
# 若报 no matching host key type found（2403 去掉旧算法）：
ssh -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa root@公网IP
```

若第 5 步显示 `PermitRootLogin no` 且无其他可用账号，才临时放行（恢复后必须改回并配密钥）：

```bash
sed -i 's/^PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config && sshd -t && systemctl reload sshd
```

### 故障排查：Ubuntu `ssh.service` 启动失败（exit-code / Start request repeated too quickly）

`systemctl status ssh.service` 中 `Failed with result 'exit-code'`、`A start job for unit ssh.service has failed`、`Start request repeated too quickly`、`restart counter is at 5` 都是 systemd 的笼统结果，**不包含 sshd 退出的真正原因**。先取真实错误行：

```bash
sudo systemctl reset-failed ssh.service
sudo /usr/sbin/sshd -t -e            # 校验配置并把错误打到 stderr，最常一次定位
sudo journalctl -u ssh.service -n 40 --no-pager
```

按报错对症处理：

| `sshd -t` / journalctl 的关键报错 | 原因 | 修复 |
|---|---|---|
| `/etc/ssh/sshd_config line XX: Bad configuration option ...` / `... is not allowed` | 配置语法错误或选项不被当前 OpenSSH 支持，常见于搬用旧配置，或 `/etc/ssh/sshd_config.d/*.conf` 覆盖 | 注释/修正报错行（主配置与 `sshd_config.d/` 都要查）→ `sshd -t` 通过 → `sudo systemctl restart ssh` |
| `Missing privilege separation directory: /run/sshd` | `/run/sshd` 缺失（重启后 tmpfs 清空，或 unit 的 `RuntimeDirectory=sshd` 被覆盖） | `sudo install -d -m 0755 /run/sshd` → `sudo systemctl restart ssh` |
| `Bind to port 22 on 0.0.0.0 failed: Address already in use` | 22 端口被占用；Ubuntu 上常见是 `ssh.socket` 已监听 22，与 `ssh.service` 冲突 | `sudo ss -tlnp \| grep ':22\b'`、`sudo systemctl status ssh.socket`；二选一：禁用 socket 激活（`sudo systemctl disable --now ssh.socket` 后启 `ssh.service`）或只保留 socket 激活 |
| `Could not load host key` / `no hostkeys available` | 主机密钥丢失或权限错 | `sudo ssh-keygen -A`；`sudo chmod 600 /etc/ssh/ssh_host_*_key`、`sudo chmod 644 /etc/ssh/ssh_host_*_key.pub` |
| `Bad owner or permissions on /etc/ssh/sshd_config` | 属主/权限不符（要求 root:root，且不可被组/其他人写） | `sudo chown root:root /etc/ssh/sshd_config && sudo chmod 644 /etc/ssh/sshd_config`，`sshd_config.d/` 同样检查 |
| `PAM unable to dlopen(...)` | PAM 模块缺失或升级后残留旧引用 | 见上一节 PAM 处理，或 `sudo apt install --reinstall openssh-server` |
| 以上均正常仍退出 | 软件包/依赖损坏、AppArmor 拦截 | `sudo journalctl -u ssh.service -b -o cat` 看完整行，`sudo aa-status \| grep sshd`，`sudo apt install --reinstall openssh-server` |

两点提醒：`systemctl reset-failed ssh` **只清失败计数、不修根因**，配置没改对之前反复 `restart` 仍会失败；改动前先 `sudo cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.bak`，并保留一个已登录会话（物理控制台/带外）验证新连接成功后再退出。

## 使用公钥认证

公钥认证比密码登录安全多了，因为它不受暴力密码攻击的影响。可以给你的私钥加上密码来增加一些强化保护规则。

使用 RSA 密钥对管理多个用户是一种好的方法。当一个用户离开了，只要从服务器删了他的公钥就能取消他的登录。

以下例子创建一个新的 3072 位长度的密钥对，它比默认的 2048 位更安全，而且为它起一个独一无二的名字。

```bash
ssh-keygen -t rsa -b 3072 -f keyname
```

创建两个新的密钥, id_mailserver 和 id_mailserver.pub，id_mailserver 是私钥。用 ssh-copy-id 命令安全地复制公钥到远程服务器。

```bash
ssh-copy-id -i  id_rsa.pub user@remoteserver

ssh-keyscan remoteserver >> ~/.ssh/known_hosts
#不提示保存密钥
```

ssh-copy-id 会确保你不会无意间复制了你的私钥。

```bash
ssh 'user@remoteserver'
```

取消密码登录

设置远程服务器的 /etc/sshd_config 文件。

```bash
sed -i "s/PasswordAuthentication yes/PasswordAuthentication no/g" /etc/ssh/sshd_config
# 禁用密码登录

systemctl restart sshd
```



5.设置别名 -- 这很快捷而且很有 B 格

你可以为你的远程登录设置常用的别名，来替代登录时输入的命令，例如 ssh -u username -p 2222 remote.site.with.long-name。你可以使用 ssh remote1。你的客户端机器上的 ~/.ssh/config 文件可以参照如下设置

    Host remote1
    HostName remote.site.with.long-name
    Port 2222
    User username
    PubkeyAuthentication no

如果你正在使用公钥登录，可以参照这个：

    Host remote1
    HostName remote.site.with.long-name
    Port 2222
    User username
    IdentityFile  ~/.ssh/id_remoteserver


设置 SSH 免密码登录

作为系统管理员，你计划在 Linux 上使用 OpenSSH，完成日常工作的自动化，比如文件传输、备份数据库转储文件到另一台服务器等。为实现该目标，你需要从主机 A 能自动登录到主机 B。自动登录也就是说，要在 shell 脚本中使用ssh，而无需要输入任何密码。

    什么是 ssh-keygen
    
    ssh-keygen 是一个用来生成、创建和管理 SSH 认证用的公私钥的工具。通过 ssh-keygen 命令，用户可以创建支持SSH1 和 SSH2 两个协议的密钥。ssh-keygen 为 SSH1 协议创建 RSA 密钥，SSH2 则可以是 RSA 或 DSA。
    什么是 ssh-copy-id
    
    ssh-copy-id 是用来将本地公钥拷贝到远程的 authorized_keys 文件的脚本命令，它还会将身份标识文件追加到远程机器的 ~/.ssh/authorized_keys 文件中，并给远程主机的用户主目录适当的的权限。
    SSH 密钥
    
    SSH 密钥为登录 Linux 服务器提供了更好且安全的机制。运行 ssh-keygen 后，将会生成公私密钥对。你可以将公钥放置到任意服务器，从持有私钥的客户端连接到服务器的时，会用它来解锁。两者匹配时，系统无需密码就能解除锁定。
    在 CentOS 和 RHEL 上设置免密码登录 SSH
    
    以下步骤在 CentOS 5/6/7、RHEL 5/6/7 和 Oracle Linux 6/7 上测试通过。
    
    节点1 : 192.168.0.9 节点2 : 192.168.l.10
    步骤1 :
    
    测试节点1到节点2的连接和访问：
    
        [root@node1 ~]# ssh root@192.168.0.10
        The authenticity of host '192.168.0.10 (192.168.0.10)' can't be established.
        RSA key fingerprint is 6d:8f:63:9b:3b:63:e1:72:b3:06:a4:e4:f4:37:21:42.
        Are you sure you want to continue connecting (yes/no)? yes
        Warning: Permanently added '192.168.0.10' (RSA) to the list of known hosts.
        root@192.168.0.10's password:
        Last login: Thu Dec 10 22:04:55 2015 from 192.168.0.1
        [root@node2 ~]#
    
    步骤二：
    
    使用 ssh-key-gen 命令生成公钥和私钥，这里要注意的是可以对私钥进行加密保护以增强安全性。
    
        [root@node1 ~]# ssh-keygen
        Generating public/private rsa key pair.
        Enter file in which to save the key (/root/.ssh/id_rsa):
        Enter passphrase (empty for no passphrase):
        Enter same passphrase again:
        Your identification has been saved in /root/.ssh/id_rsa.
        Your public key has been saved in /root/.ssh/id_rsa.pub.
        The key fingerprint is:
        b4:51:7e:1e:52:61:cd:fb:b2:98:4b:ad:a1:8b:31:6d root@node1.ehowstuff.local
        The key's randomart image is:
        +--[ RSA 2048]----+
        |          . ++   |
        |         o o  o  |
        |        o o o  . |
        |       . o + ..  |
        |        S   .  . |
        |         .   .. .|
        |        o E oo.o |
        |         = ooo.  |
        |        . o.o.   |
        +-----------------+
    
    步骤三：
    
    用 ssh-copy-id 命令将公钥复制或上传到远程主机，并将身份标识文件追加到节点2的 ~/.ssh/authorized_keys 中：
    
        [root@node1 ~]# ssh-copy-id -i ~/.ssh/id_rsa.pub 192.168.0.10
        root@192.168.0.10's password:
        Now try logging into the machine, with "ssh '192.168.0.10'", and check in:
        .ssh/authorized_keys
        to make sure we haven't added extra keys that you weren't expecting.
    
    步骤四：
    
    验证免密码 SSH 登录节点2：
    
        [root@node1 ~]# ssh root@192.168.0.10
        Last login: Sun Dec 13 14:03:20 2015 from www.ehowstuff.local

```bash
sed -i "s/#Protocol 2/Protocol 2/g" /etc/ssh/sshd_config
# 强制使用ssh v2

systemctl restart sshd
```

1. ​						要为 `/etc/ssh/sshd_config` 配置文件中的 `ListenAddress` 指令指定默认地址 `0.0.0.0`（IPv4）或 `::` （IPv6），并使用较慢的动态网络配置，将 `network-online.target` 目标单元的依赖关系添加到 `sshd.service` 单元文件中。要做到这一点，使用以下内容创建 `/etc/systemd/system/sshd.service.d/local.conf` 文件： 				

   ```none
   [Unit]
   Wants=network-online.target
   After=network-online.target
   ```

2. ​						查看 `/etc/ssh/sshd_config` 配置文件中的 `OpenSSH` 服务器设置是否满足您的情况要求。 				

3. ​						另外，还可通过编辑 `/etc/issue` 文件来更改您的 `OpenSSH` 服务器在客户端验证前显示的欢迎信息，例如： 				

   ```none
   Welcome to ssh-server.example.com
   Warning: By accessing this server, you agree to the referenced terms and conditions.
   ```

   ​						确保 `/etc/ssh/sshd_config` 中未注释掉 `Banner` 选项，其值包含 `/etc/issue` ： 				

   ```none
   # less /etc/ssh/sshd_config | grep Banner
   Banner /etc/issue
   ```

   ​						请注意：要在成功登录后改变显示的信息，您必须编辑服务器上的 `/etc/motd` 文件。详情请查看 `pam_motd` man page。 				

4. ​						重新载入 `systemd` 配置并重启 `sshd` 以应用更改： 				

   ```none
   # systemctl daemon-reload
   # systemctl restart sshd
   ```

**验证**

1. ​						检查 `sshd` 守护进程是否正在运行： 				

   ```none
   # systemctl status sshd
   ● sshd.service - OpenSSH server daemon
      Loaded: loaded (/usr/lib/systemd/system/sshd.service; enabled; vendor preset: enabled)
      Active: active (running) since Mon 2019-11-18 14:59:58 CET; 6min ago
        Docs: man:sshd(8)
              man:sshd_config(5)
    Main PID: 1149 (sshd)
       Tasks: 1 (limit: 11491)
      Memory: 1.9M
      CGroup: /system.slice/sshd.service
              └─1149 /usr/sbin/sshd -D -oCiphers=aes128-ctr,aes256-ctr,aes128-cbc,aes256-cbc -oMACs=hmac-sha2-256,>
   
   Nov 18 14:59:58 ssh-server-example.com systemd[1]: Starting OpenSSH server daemon...
   Nov 18 14:59:58 ssh-server-example.com sshd[1149]: Server listening on 0.0.0.0 port 22.
   Nov 18 14:59:58 ssh-server-example.com sshd[1149]: Server listening on :: port 22.
   Nov 18 14:59:58 ssh-server-example.com systemd[1]: Started OpenSSH server daemon.
   ```

2. ​						使用 SSH 客户端连接到 SSH 服务器。 				

   ```none
   # ssh user@ssh-server-example.com
   ECDSA key fingerprint is SHA256:dXbaS0RG/UzlTTku8GtXSz0S1++lPegSy31v3L/FAEc.
   Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
   Warning: Permanently added 'ssh-server-example.com' (ECDSA) to the list of known hosts.
   
   user@ssh-server-example.com's password:
   ```



- ​						已安装 `openssh-server` 软件包。 				
- ​						`sshd` 守护进程正在服务器中运行。 				

**流程**

1. ​						在文本编辑器中打开 `/etc/ssh/sshd_config` 配置，例如： 				

   ```none
   # vi /etc/ssh/sshd_config
   ```

2. ​						将 `PasswordAuthentication` 选项改为 `no`: 				

   ```none
   PasswordAuthentication no
   ```

   ​						在新默认安装以外的系统中，检查 `PubkeyAuthentication` 没有被设置，并且将 `ChallengeResponseAuthentication` 指令设为 `no`。如果您要进行远程连接，而不使用控制台或带外访问，在禁用密码验证前测试基于密钥的登录过程。 				

3. ​						要在 NFS 挂载的主目录中使用基于密钥的验证，启用 `use_nfs_home_dirs` SELinux 布尔值： 				

   ```none
   # setsebool -P use_nfs_home_dirs 1
   ```

4. ​						重新载入 `sshd` 守护进程以应用更改： 				

   ```none
   # systemctl reload sshd
   ```

**其它资源**

- ​						`sshd(8)`, `sshd_config(5)` 和 `setsebool(8)` 手册页。 				



# OpenSSH Server OpenSSH服务器 

## Introduction 介绍 

OpenSSH is a powerful collection of tools for the remote control of, and  transfer of data between, networked computers. You will also learn about some of the configuration settings possible with the OpenSSH server  application and how to change them on your Ubuntu system.
OpenSSH是一个强大的工具集合，用于远程控制和在联网计算机之间传输数据。您还将了解OpenSSH服务器应用程序可能的一些配置设置，以及如何在Ubuntu系统上更改它们。 

OpenSSH is a freely available version of the Secure Shell (SSH) protocol family of tools for remotely controlling, or transferring files between,  computers. Traditional tools used to accomplish these functions, such as telnet or rcp, are insecure and transmit the user’s password in  cleartext when used. OpenSSH provides a server daemon and client tools  to facilitate secure, encrypted remote control and file transfer  operations, effectively replacing the legacy tools.
OpenSSH是Secure  Shell（SSH）协议系列工具的免费版本，用于远程控制或在计算机之间传输文件。用于实现这些功能的传统工具，如telnet或rcp，是不安全的，在使用时会以明文形式传输用户密码。OpenSSH提供了一个服务器守护程序和客户端工具，以促进安全，加密的远程控制和文件传输操作，有效地取代了传统的工具。 

The OpenSSH server component, sshd, listens continuously for client  connections from any of the client tools. When a connection request  occurs, sshd sets up the correct connection depending on the type of  client tool connecting. For example, if the remote computer is  connecting with the ssh client application, the OpenSSH server sets up a remote control session after authentication. If a remote user connects  to an OpenSSH server with scp, the OpenSSH server daemon initiates a  secure copy of files between the server and client after authentication. OpenSSH can use many authentication methods, including plain password,  public key, and Kerberos tickets.
OpenSSH服务器组件sshd持续监听来自任何客户机工具的客户机连接。当发生连接请求时，sshd根据客户端工具连接的类型建立正确的连接。例如，如果远程计算机正在与ssh客户端应用程序连接，则OpenSSH服务器将在身份验证后建立远程控制会话。如果远程用户使用scp连接到OpenSSH服务器，则OpenSSH服务器守护程序在身份验证后在服务器和客户端之间启动文件的安全副本。OpenSSH可以使用许多身份验证方法，包括普通密码、公钥和身份验证票证。 

## Installation 安装 

Installation of the OpenSSH client and server applications is simple. To install the OpenSSH client applications on your Ubuntu system, use this command at a terminal prompt:
OpenSSH客户端和服务器应用程序的安装非常简单。要在Ubuntu系统上安装OpenSSH客户端应用程序，请在终端提示符下使用以下命令： 

```
sudo apt install openssh-client
```

To install the OpenSSH server application, and related support files, use this command at a terminal prompt:
要安装OpenSSH服务器应用程序和相关的支持文件，请在终端提示符下使用以下命令： 

```
sudo apt install openssh-server
```

## Configuration 配置 

You may configure the default behavior of the OpenSSH server application, sshd, by editing the file `/etc/ssh/sshd_config`. For information about the configuration directives used in this file,  you may view the appropriate manual page with the following command,  issued at a terminal prompt:
您可以通过编辑文件 `/etc/ssh/sshd_config` 来配置OpenSSH服务器应用程序sshd的默认行为。有关此文件中使用的配置指令的信息，您可以使用以下命令查看相应的手册页面，该命令在终端提示符下发出：

```
man sshd_config
```

There are many directives in the sshd configuration file controlling such  things as communication settings, and authentication modes. The  following are examples of configuration directives that can be changed  by editing the `/etc/ssh/sshd_config` file.
在sshd配置文件中有许多指令，用于控制通信设置和身份验证模式。以下是可以通过编辑 `/etc/ssh/sshd_config` 文件来更改的配置指令的示例。

> **Tip**
>
> Prior to editing the configuration file, you should make a copy of the  original file and protect it from writing so you will have the original  settings as a reference and to reuse as necessary.
> 在编辑配置文件之前，您应该制作原始文件的副本，并防止其写入，以便您将原始设置作为参考并在必要时重复使用。 
>
> Copy the `/etc/ssh/sshd_config` file and protect it from writing with the following commands, issued at a terminal prompt:
> 复制 `/etc/ssh/sshd_config` 文件，并使用以下命令防止其写入，在终端提示符下发出：
>
> ```
> sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.original
> sudo chmod a-w /etc/ssh/sshd_config.original
> ```

Furthermore since losing an ssh server might mean losing your way to reach a  server, check the configuration after changing it and before restarting  the server:
此外，由于失去ssh服务器可能意味着失去访问服务器的方式，请在更改配置后重新启动服务器之前检查配置： 

```
sudo sshd -t -f /etc/ssh/sshd_config
```

The following is an *example* of a configuration directive you may change:
下面是一个可以更改的配置指令的示例：

- To make your OpenSSH server display the contents of the `/etc/issue.net` file as a pre-login banner, simply add or modify this line in the `/etc/ssh/sshd_config` file:
  要让OpenSSH服务器将 `/etc/issue.net` 文件的内容显示为预登录横幅，只需在 `/etc/ssh/sshd_config` 文件中添加或修改这一行：

> Banner /etc/issue.net

After making changes to the `/etc/ssh/sshd_config` file, save the file, and restart the sshd server application to effect  the changes using the following command at a terminal prompt:
对 `/etc/ssh/sshd_config` 文件进行更改后，保存该文件，并在终端提示符下使用以下命令重新启动sshd服务器应用程序以实现更改：

```
sudo systemctl restart sshd.service
```

> **Warning 警告**
>
> Many other configuration directives for sshd are available to change the  server application’s behavior to fit your needs. Be advised, however, if your only method of access to a server is ssh, and you make a mistake  in configuring sshd via the `/etc/ssh/sshd_config` file, you may find you are locked out of the server upon restarting it. Additionally, if an incorrect configuration directive is supplied, the  sshd server may refuse to start, so be extra careful when editing this  file on a remote server.
> sshd的许多其他配置指令可用于更改服务器应用程序的行为以满足您的需要。但是，如果您访问服务器的唯一方法是ssh，并且您在通过 `/etc/ssh/sshd_config` 文件配置sshd时出错，您可能会发现在重新启动服务器时被锁定。此外，如果提供了不正确的配置指令，sshd服务器可能会拒绝启动，因此在远程服务器上编辑此文件时要格外小心。

## SSH Keys SSH Keys的 

SSH allow authentication between two hosts without the need of a password. SSH key authentication uses a *private key* and a *public key*.
SSH允许在两台主机之间进行身份验证，而无需密码。SSH密钥验证使用私钥和公钥。

To generate the keys, from a terminal prompt enter:
要生成密钥，请在终端提示符中输入： 

```
ssh-keygen -t rsa
```

This will generate the keys using the *RSA Algorithm*.  At the time of this writing, the generated keys will have 3072 bits.  You can modify the number of bits by using the `-b` option.  For example, to generate keys with 4096 bits, you can do:
这将使用RSA算法生成密钥。在撰写本文时，生成的密钥将具有3072位。您可以使用 `-b` 选项修改位数。例如，要生成4096位的密钥，您可以执行以下操作：

```
ssh-keygen -t rsa -b 4096
```

During the process you will be prompted for a password. Simply hit *Enter* when prompted to create the key.
在此过程中，系统将提示您输入密码。当提示创建密钥时，只需按Enter键即可。

By default the *public* key is saved in the file `~/.ssh/id_rsa.pub`, while `~/.ssh/id_rsa` is the *private* key. Now copy the `id_rsa.pub` file to the remote host and append it to `~/.ssh/authorized_keys` by entering:
默认情况下，公钥保存在文件 `~/.ssh/id_rsa.pub` 中，而 `~/.ssh/id_rsa` 是私钥。现在将 `id_rsa.pub` 文件复制到远程主机，并通过输入以下命令将其附加到 `~/.ssh/authorized_keys` ：

```
ssh-copy-id username@remotehost
```

Finally, double check the permissions on the `authorized_keys` file, only the authenticated user should have read and write permissions. If the permissions are not correct change them by:
最后，仔细检查 `authorized_keys` 文件上的权限，只有经过身份验证的用户才应该有读写权限。如果权限不正确，请通过以下方式更改它们：

```
chmod 600 .ssh/authorized_keys
```

You should now be able to SSH to the host without being prompted for a password.
您现在应该能够通过SSH连接到主机，而不会被提示输入密码。 

## Import keys from public keyservers 从公钥服务器导入密钥 

These days many users have already ssh keys registered with services like  launchpad or github. Those can be easily imported with:
如今，许多用户已经在launchpad或github等服务上注册了ssh密钥。这些可以很容易地导入： 

```
ssh-import-id <username-on-remote-service>
```

The prefix `lp:` is implied and means fetching from launchpad, the alternative `gh:` will make the tool fetch from github instead.
前缀 `lp:` 是隐含的，意味着从launchpad获取，替代 `gh:` 将使工具从github获取。

## Two factor authentication with U2F/FIDO U2 F/FIDO双因素身份验证 

OpenSSH 8.2 [added support for U2F/FIDO hardware authentication devices](https://www.openssh.com/txt/release-8.2). These devices are used to provide an extra layer of security on top of  the existing key-based authentication, as the hardware token needs to be present to finish the authentication.
OpenSSH 8.2增加了对U2 F/FIDO硬件认证设备的支持。这些设备用于在现有的基于密钥的身份验证之上提供额外的安全层，因为需要存在硬件令牌才能完成身份验证。

It’s very simple to use and setup. The only extra step is generate a new  keypair that can be used with the hardware device. For that, there are  two key types that can be used: `ecdsa-sk` and `ed25519-sk`. The former has broader hardware support, while the latter might need a more recent device.
它的使用和设置非常简单。唯一的额外步骤是生成一个可以与硬件设备一起使用的新密钥对。可以使用两种类型的键： `ecdsa-sk` 和 `ed25519-sk` 。前者有更广泛的硬件支持，而后者可能需要更新的设备。

Once the keypair is generated, it can be used as you would normally use any  other type of key in openssh. The only requirement is that in order to  use the private key, the U2F device has to be present on the host.
生成密钥对后，就可以像在openssh中使用任何其他类型的密钥一样使用它。唯一的要求是，为了使用私钥，U2 F设备必须存在于主机上。 

For example, plug the U2F device in and generate a keypair to use with it:
例如，插入U2F设备并生成一个密钥对来使用它： 

```
$ ssh-keygen -t ecdsa-sk
Generating public/private ecdsa-sk key pair.
You may need to touch your authenticator to authorize key generation. <-- touch device
Enter file in which to save the key (/home/ubuntu/.ssh/id_ecdsa_sk): 
Enter passphrase (empty for no passphrase): 
Enter same passphrase again: 
Your identification has been saved in /home/ubuntu/.ssh/id_ecdsa_sk
Your public key has been saved in /home/ubuntu/.ssh/id_ecdsa_sk.pub
The key fingerprint is:
SHA256:V9PQ1MqaU8FODXdHqDiH9Mxb8XK3o5aVYDQLVl9IFRo ubuntu@focal
```

Now just transfer the public part to the server to `~/.ssh/authorized_keys` and you are ready to go:
现在只需将公共部分传输到服务器 `~/.ssh/authorized_keys` ，您就可以开始了：

```
$ ssh -i .ssh/id_ecdsa_sk ubuntu@focal.server
Confirm user presence for key ECDSA-SK SHA256:V9PQ1MqaU8FODXdHqDiH9Mxb8XK3o5aVYDQLVl9IFRo <-- touch device
Welcome to Ubuntu Focal Fossa (GNU/Linux 5.4.0-21-generic x86_64)
(...)
ubuntu@focal.server:~$
```

### FIDO2 resident keys FIDO2常驻密钥 

FIDO2 private keys consist of two parts: a “key handle” part stored in the  private key file on disk, and a per-device key that is unique to each  FIDO2 token and that cannot be exported from the token hardware. These  are combined by the hardware at authentication time to derive the real  key that is used to sign authentication challenges.
FIDO2私钥由两部分组成：存储在磁盘上的私钥文件中的“密钥句柄”部分，以及每个设备的密钥，该密钥对于每个FIDO2令牌是唯一的，并且不能从令牌硬件导出。这些密钥在认证时由硬件组合以导出用于对认证质询进行签名的真实的密钥。 

For tokens that are required to move between computers, it can be  cumbersome to have to move the private key file first. To avoid this,  tokens implementing the newer FIDO2 standard support *resident keys*, where it is possible to retrieve the key handle part of the key from the hardware.
对于需要在计算机之间移动的令牌，必须先移动私钥文件可能会很麻烦。为了避免这种情况，实现较新的FIDO2标准的令牌支持驻留密钥，其中可以从硬件检索密钥的密钥句柄部分。

Using resident keys increases the likelihood of an attacker being able to use a stolen token device. For this reason, tokens normally enforce PIN  authentication before allowing download of keys, and users should set a  PIN on their tokens before creating any resident keys. This is done via  the hardware token management software.
使用驻留密钥增加了攻击者能够使用被盗令牌设备的可能性。由于这个原因，令牌通常在允许下载密钥之前强制PIN身份验证，并且用户应该在创建任何驻留密钥之前在其令牌上设置PIN。这是通过硬件令牌管理软件完成的。 

OpenSSH allows resident keys to be generated using the ssh-keygen`-O resident` flag at key generation time:
OpenSSH允许在密钥生成时使用ssh-keygen `-O resident` 标记生成驻留密钥：

```
$ ssh-keygen -t ecdsa-sk -O resident -O application=ssh:mykeyname
Generating public/private ecdsa-sk key pair.
You may need to touch your authenticator to authorize key generation.
Enter PIN for authenticator: 
Enter file in which to save the key (/home/ubuntu/.ssh/id_ecdsa_sk): mytoken
Enter passphrase (empty for no passphrase): 
Enter same passphrase again: 
Your identification has been saved in mytoken
(...)
```

This will produce a public/private key pair as usual, but it will be  possible to retrieve the private key part (the key handle) from the  token later.  This is done by running:
这将像往常一样产生一个公钥/私钥对，但稍后可以从令牌中检索私钥部分（密钥句柄）。这是通过运行： 

```
$ ssh-keygen -K
Enter PIN for authenticator: 
You may need to touch your authenticator to authorize key download.
Enter passphrase (empty for no passphrase): 
Enter same passphrase again: 
Saved ECDSA-SK key ssh:mytoken to id_ecdsa_sk_rk_mytoken
```

It will use the part after `ssh:` from the *application* parameter from before as part of the key filenames:
它将使用之前的应用程序参数中 `ssh:` 之后的部分作为关键文件名的一部分：

```
$ l id_ecdsa_sk_rk_mytoken*
-rw------- 1 ubuntu ubuntu 598 out  4 18:49 id_ecdsa_sk_rk_mytoken
-rw-r--r-- 1 ubuntu ubuntu 228 out  4 18:49 id_ecdsa_sk_rk_mytoken.pub
```

If you set a passphrase when extracting the keys from the hardware token,  and later use these keys, you will be prompted for both the key  passphrase, and the hardware key PIN, and you will also have to touch  the token:
如果您在从硬件令牌中提取密钥时设置了密码，并且稍后使用这些密钥，则系统将提示您输入密钥密码和硬件密钥PIN，并且您还必须触摸令牌： 

```
$ ssh -i ./id_ecdsa_sk_rk_mytoken ubuntu@focal.server
Enter passphrase for key './id_ecdsa_sk_rk_mytoken': 
Confirm user presence for key ECDSA-SK 
SHA256:t+l26IgTXeURY6e36wtrq7wVYJtDVZrO+iuobs1CvVQ
User presence confirmed
(...)
```

It is also possible to download and add resident keys directly to ssh-agent by running
也可以通过运行以下命令直接将驻留密钥下载并添加到ssh-agent中： 

```
$ ssh-add -K
```

In this case no file is written, and the public key can be printed by running `ssh-add -L`.
在这种情况下，不写入文件，并且可以通过运行 `ssh-add -L` 打印公钥。

> **NOTE 注意**
>  If you used the `-O verify-required` option when generating the keys, or if that option is set on the SSH server via `/etc/ssh/sshd_config`’s  `PubkeyAuthOptions verify-required`, then using the agent currently in Ubuntu 22.04 LTS won’t work.
>  如果您在生成密钥时使用了 `-O verify-required` 选项，或者如果该选项是通过 `/etc/ssh/sshd_config` 的 `PubkeyAuthOptions verify-required` 在SSH服务器上设置的，那么使用Ubuntu 22. 04 LTS中当前的代理将不起作用。

## Two factor authentication with TOTP/HOTP TOTP/HOTP双因素身份验证 

For the best two factor authentication (2FA) security, we recommend using  hardware authentication devices that support U2F/FIDO. See the previous  section for details. However, if this is not possible or practical to  implement in your case, TOTP/HOTP based 2FA is an improvement over no  two factor at all. Smartphone apps to support this type of 2FA are  common, such as Google Authenticator.
为了获得最佳的双因素身份验证（2FA）安全性，我们建议使用支持U2  F/FIDO的硬件身份验证设备。有关详细信息，请参见上一节。但是，如果这在您的情况下不可能或不实际实现，那么基于TOTP/HOTP的2FA是一个改进，而不是两个因素。支持这种2FA的智能手机应用程序很常见，例如Google Authenticator。 

### Background 背景 

The configuration presented here makes public key authentication the first  factor, the TOTP/HOTP code the second factor, and makes password  authentication unavailable. Apart from the usual setup steps required  for public key authentication, all configuration and setup takes place  on the server. No changes are required at the client end; the 2FA prompt appears in place of the password prompt.
这里介绍的配置将公钥身份验证作为第一个因素，TOTP/HOTP代码作为第二个因素，并使密码身份验证不可用。除了公钥身份验证所需的常规设置步骤外，所有配置和设置都在服务器上进行。在客户端不需要进行任何更改; 2FA提示符将出现在密码提示符的位置。 

The two supported methods are HOTP and TOTP. Generally, TOTP is preferable if the 2FA device supports it.
支持的两种方法是HOTP和TOTP。通常，如果2FA设备支持TOTP，则TOTP是优选的。 

[HOTP](https://en.wikipedia.org/wiki/HMAC-based_one-time_password) is based on a sequence predictable only to those who share a secret.  The user must take an action to cause the client to generate the next  code in the sequence, and this response is sent to the server. The  server also generates the next code, and if it matches the one supplied  by the user, then the user has proven to the server that they share the  secret. A downside of this approach is that if the user generates codes  without the server following along, such as in the case of a typo, then  the sequence generators can fall “out of sync”. Servers compensate by  allowing a gap in the sequence and considering a few subsequent codes to also be valid; if this mechanism is used, then the server “skips ahead” to sync back up. But to remain secure, this can only go so far before  the server must refuse. When HOTP falls out of sync like this, it must  be reset using some out of band method, such as authenticating using a  second backup key in order to reset the secret for the first one.
  HOTP基于一个只有那些分享秘密的人才能预测的序列。用户必须采取行动，使客户端生成序列中的下一个代码，并将此响应发送到服务器。服务器还生成下一个代码，如果它与用户提供的代码匹配，则用户已经向服务器证明他们共享秘密。这种方法的一个缺点是，如果用户生成代码而服务器没有沿着，例如在输入错误的情况下，那么序列生成器可能会"不同步"。服务器通过在序列中允许一个间隙并考虑一些后续代码也是有效的来进行补偿；如果使用这种机制，那么服务器“跳过”以同步备份。但是为了保持安全，这只能在服务器必须拒绝之前进行。当HOTP像这样失去同步时，必须使用某种带外方法重置它，例如使用第二个备份密钥进行身份验证，以便重置第一个密钥的秘密。

[TOTP](https://en.wikipedia.org/wiki/Time-based_one-time_password) avoids this downside of HOTP by using the current timezone independent  date and time to determine the appropriate position in the sequence.  However, this results in additional requirements and a different failure mode. Both devices must have the ability to tell the time, which is not practical for a USB 2FA token with no battery, for example. And both  the server and client must agree on the correct time. If their clocks  are skewed, then they will disagree on their current position in the  sequence. Servers compensate for clock skew by allowing a few codes  either side to also be valid. But like HOTP, they can only go so far  before the server must refuse. One advantage of TOTP over HOTP is that  correcting for this condition involves ensuring the clocks are correct  at both ends; an out-of-band authentication to reset unfortunate users’  secrets is not required. When using a modern smartphone app, for  example, the requirement to keep the clock correct isn’t usually a  problem since this is typically done automatically at both ends by  default.
  TOTP通过使用当前时区独立的日期和时间来确定序列中的适当位置，从而避免了HOTP的这一缺点。然而，这导致额外的要求和不同的失效模式。这两个设备都必须具有告诉时间的能力，例如，这对于没有电池的USB  2FA令牌来说是不实际的。服务器和客户端必须在正确的时间上达成一致。如果他们的时钟被扭曲，那么他们将不同意他们在序列中的当前位置。服务器通过允许两侧的一些代码也有效来补偿时钟偏差。但是像HOTP一样，它们只能在服务器必须拒绝之前走这么远。TOTP优于HOTP的一个优点是，纠正这种情况需要确保两端的时钟正确;不需要带外身份验证来重置不幸用户的秘密。 例如，在使用现代智能手机应用程序时，保持时钟正确的要求通常不是问题，因为默认情况下，这通常是在两端自动完成的。

> Note 注意 
>
> It is not recommended to configure U2F/FIDO at the same time as TOTP/HOTP. This combination has not been tested, and using the configuration  presented here, TOTP/HOTP would become mandatory for everyone, whether  or not they are also using U2F/FIDO.
> 建议不要在配置TOTP/HOTP的同时配置U2 F/FIDO。这种组合还没有经过测试，使用这里提供的配置，TOTP/HOTP将成为每个人的强制性，无论他们是否也使用U2 F/FIDO。 

### Install software 安装软件 

From a terminal prompt, install the `google-authenticator` PAM module:
在终端提示符下，安装 `google-authenticator` PAM模块：

```
sudo apt update
sudo apt install libpam-google-authenticator
```

> Note 注意 
>
> The `libpam-google-authenticator` package is in Ubuntu’s universe archive component, which receives best-effort community support only.
>  `libpam-google-authenticator` 软件包位于Ubuntu的universe存档组件中，该组件仅获得最大努力的社区支持。

### Configure users 配置用户 

Since public key authentication with TOTP/HOTP 2FA is about to be configured  to be mandatory for users, each user who wishes to continue using ssh  must first set up public key authentication and then configure their 2FA keys by running the user setup tool. If this isn’t done first, users  will not be able to do it later over ssh, since at that point they won’t have public key authentication and/or 2FA configured to authenticate  with.
由于使用TOTP/HOTP  2FA的公钥身份验证即将配置为用户强制使用，因此希望继续使用ssh的每个用户必须首先设置公钥身份验证，然后通过运行用户设置工具配置他们的2FA密钥。如果没有先完成这一步，用户将无法稍后通过ssh完成这一步，因为此时他们还没有配置公钥身份验证和/或2FA来进行身份验证。 

#### Configure users’ key-based authentication 配置用户基于密钥的身份验证 

To set up key-based authentication, see “SSH Keys” above. Once this is  done, it can be tested independently of subsequent 2FA configuration. At this stage, user authentication should work with keys only, requiring  the supply of the private key passphrase only if it was configured. If  configured correctly, the user should not be prompted for their  password.
要设置基于密钥的身份验证，请参阅上面的“SSH密钥”。完成后，可以独立于后续2FA配置进行测试。在这个阶段，用户身份验证应该只使用密钥，只有在配置了私钥密码时才需要提供私钥密码。如果配置正确，则不应提示用户输入密码。 

#### Configure users’ TOTP/HOTP 2FA secrets 配置用户的TOTP/HOTP 2FA密钥 

Each user needs to run the setup tool to configure 2FA. This will ask some  questions, generate a key, and display a QR code for the user to import  the secret into their smartphone app, such as the Google Authenticator  app on Android. The tool creates the file `~/.google-authenticator`, which contains a shared secret, emergency passcodes and per-user configuration.
每个用户都需要运行设置工具来配置2FA。这将询问一些问题，生成一个密钥，并显示一个QR码，供用户将密钥导入其智能手机应用程序，例如Android上的Google Authenticator应用程序。该工具创建文件 `~/.google-authenticator` ，其中包含共享密钥，紧急密码和每个用户的配置。

As a user that needs 2FA configured, from a terminal prompt run the following command:
作为需要配置2FA的用户，在终端提示符下运行以下命令： 

```
google-authenticator
```

Follow the prompts, scanning the QR code into your 2FA app as directed.
按照提示操作，按照指示将QR码扫描到您的2FA应用程序中。 

It’s important to plan for the eventuality that the 2FA device gets lost or  damaged. Will this lock the user out of their account? In mitigation,  it’s worth each user considering doing one or more of the following:
重要的是要为2FA设备丢失或损坏的可能性做好计划。这是否会将用户锁定在其帐户之外？在缓解方面，每个用户都应该考虑执行以下一项或多项操作： 

- Use the 2FA device’s backup or cloud sync facility if it has one.
  使用2FA设备的备份或云同步设施（如果有的话）。 
- Write down the backup codes printed by the setup tool.
  记下设置工具打印的备份代码。 
- Take a photo of the QR code.
  拍摄QR码照片。 
- (TOTP only) Scan the QR code on multiple 2FA devices. This only works for  TOTP, since multiple HOTP 2FA devices will not be able to stay in sync.
  (TOTP仅限）在多个2FA设备上扫描QR码。这只适用于TOTP，因为多个HOTP 2FA设备将无法保持同步。 
- Ensure that the user has a different authentication path to be able to rerun the setup tool if required.
  确保用户具有不同的身份验证路径，以便能够在需要时重新启动安装工具。 

Of course, any of these backup steps also negate any benefit of 2FA should someone else get access to the backup, so the steps taken to protect  any backup should be considered carefully.
当然，如果其他人可以访问备份，这些备份步骤中的任何一个也会否定2FA的任何好处，因此应该仔细考虑为保护任何备份而采取的步骤。 

### Configure the ssh server 配置ssh服务器 

Once all users are configured, configure sshd itself by editing `/etc/ssh/sshd_config`. Depending on your installation, some of these settings may be  configured already, but not necessarily with the values required for  this configuration. Check for and adjust existing occurences of these  configuration directives, or add new ones, as required:
配置完所有用户后，通过编辑 `/etc/ssh/sshd_config` 配置sshd本身。根据您的安装，其中一些设置可能已经配置，但不一定具有此配置所需的值。检查并调整这些配置指令的现有占用，或根据需要添加新的配置指令：

```
KbdInteractiveAuthentication yes
PasswordAuthentication no
AuthenticationMethods publickey,keyboard-interactive
```

> Note 注意 
>
> On Ubuntu 20.04 “Focal Fossa” and earlier, use `ChallengeResponseAuthentication yes` instead of `KbdInteractiveAUthentication yes`.
> 在Ubuntu 20.04“Focal Fossa”和更早版本中，使用 `ChallengeResponseAuthentication yes` 而不是 `KbdInteractiveAUthentication yes` 。

Restart the `ssh` service to pick up configuration changes:
重新启动 `ssh` 服务以获取配置更改：

```
sudo systemctl try-reload-or-restart ssh
```

Edit `/etc/pam.d/sshd` and replace the line:
编辑 `/etc/pam.d/sshd` 并替换行：

```
@include common-auth
```

with: 其中： 

```
auth required pam_google_authenticator.so
```

Changes to PAM configuration have immediate effect, and no separate reloading command is required.
对PAM配置的更改会立即生效，并且不需要单独的重新加载命令。 

### Log in using 2FA 使用2FA登录 

Now when you log in using ssh, in addition to the normal public key  authentication, you will be prompted for your TOTP or HOTP code:
现在，当您使用ssh登录时，除了正常的公钥身份验证外，还会提示您输入TOTP或HOTP代码： 

```
$ ssh jammy.server
Enter passphrase for key 'id_rsa':
(ubuntu@jammy.server) Verification code:
Welcome to Ubuntu Jammy Jellyfish...
(...)
ubuntu@jammy.server:~$
```

### Special cases 特殊情况 

On Ubuntu, the following settings are default in `/etc/ssh/sshd_config`, but if you have overridden them, note that they are required for this  configuration to work correctly and must be restored as follows:
在Ubuntu上，以下设置是 `/etc/ssh/sshd_config` 中的默认设置，但如果您已覆盖它们，请注意，要使此配置正确工作，必须按以下方式恢复它们：

```
UsePAM yes
PubkeyAuthentication yes
```

Remember to run `sudo systemctl try-reload-or-restart ssh` for any changes make to sshd configuration to take effect.
请记住运行 `sudo systemctl try-reload-or-restart ssh` 以使对sshd配置所做的任何更改生效。

## References 引用 

- [Ubuntu Wiki SSH](https://help.ubuntu.com/community/SSH) page.
   Ubuntu Wiki SSH页面。
- [OpenSSH Website OpenSSH网站](http://www.openssh.org/)
- [OpenSSH 8.2 release notes
   OpenSSH 8.2发行说明](https://www.openssh.com/txt/release-8.2)
- [Advanced OpenSSH Wiki Page
   高级OpenSSH Wiki页面](https://wiki.ubuntu.com/AdvancedOpenSSH)
- [Yubikey documentation for OpenSSH FIDO/FIDO2 usage
   OpenSSH FIDO/FIDO 2使用的Yubikey文档](https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html)
- [Wikipedia on TOTP](https://en.wikipedia.org/wiki/Time-based_one-time_password)
- [Wikipedia on HOTP HOTP上的维基百科](https://en.wikipedia.org/wiki/HMAC-based_one-time_password)

------



# 1.4. 生成 SSH 密钥对

​				使用这个流程在本地系统中生成 SSH 密钥对，并将生成的公钥复制到 `OpenSSH` 服务器中。如果正确配置了服务器，您可以在不提供任何密码的情况下登录到 `OpenSSH` 服务器。 		

重要

​					如果以 `root` 用户身份完成以下步骤，则只有 `root` 用户可以使用密钥。 			

**流程**

1. ​						为 SSH 协议的版本 2 生成 ECDSA 密钥对： 				

   ```none
   $ ssh-keygen -t ecdsa
   Generating public/private ecdsa key pair.
   Enter file in which to save the key (/home/joesec/.ssh/id_ecdsa):
   Enter passphrase (empty for no passphrase):
   Enter same passphrase again:
   Your identification has been saved in /home/joesec/.ssh/id_ecdsa.
   Your public key has been saved in /home/joesec/.ssh/id_ecdsa.pub.
   The key fingerprint is:
   SHA256:Q/x+qms4j7PCQ0qFd09iZEFHA+SqwBKRNaU72oZfaCI joesec@localhost.example.com
   The key's randomart image is:
   +---[ECDSA 256]---+
   |.oo..o=++        |
   |.. o .oo .       |
   |. .. o. o        |
   |....o.+...       |
   |o.oo.o +S .      |
   |.=.+.   .o       |
   |E.*+.  .  . .    |
   |.=..+ +..  o     |
   |  .  oo*+o.      |
   +----[SHA256]-----+
   ```

   ​						您还可以通过输入 `ssh-keygen -t ed25519` 命令，在 `ssh-keygen` 命令或 Ed25519 密钥对中使用 `-t rsa` 选项生成 RSA 密钥对。 				

2. ​						要将公钥复制到远程机器中： 				

   ```none
   $ ssh-copy-id joesec@ssh-server-example.com
   /usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
   joesec@ssh-server-example.com's password:
   ...
   Number of key(s) added: 1
   
   Now try logging into the machine, with: "ssh 'joesec@ssh-server-example.com'" and check to make sure that only the key(s) you wanted were added.
   ```

   ​						如果您没有在会话中使用 `ssh-agent` 程序，上一个命令会复制最新修改的 `~/.ssh/id*.pub` 公钥。要指定另一个公钥文件，或在 `ssh-agent` 内存中缓存的密钥优先选择文件中的密钥，使用带有 `-i` 选项的 `ssh-copy-id` 命令。 				

注意

​					如果重新安装您的系统并希望保留之前生成的密钥对，备份 `~/.ssh/` 目录。重新安装后，将其复制到主目录中。您可以为系统中的所有用户（包括 `root` 用户）进行此操作。 			

**验证**

1. ​						在不提供任何密码的情况下登录到 OpenSSH 服务器： 				

   ```none
   $ ssh joesec@ssh-server-example.com
   Welcome message.
   ...
   Last login: Mon Nov 18 18:28:42 2019 from ::1
   ```

**其它资源**

- ​						`ssh-keygen(1)和` `ssh-copy-id(1)` man page. 				

# 1.5. 使用保存在智能卡中的 SSH 密钥

​				Red Hat Enterprise Linux 可让您使用保存在 OpenSSH 客户端智能卡中的 RSA 和 ECDSA 密钥。使用这个步骤使用智能卡而不是使用密码启用验证。 		

**先决条件**

- ​						在客户端中安装了 `opensc` 软件包，`pcscd` 服务正在运行。 				

**流程**

1. ​						列出所有由 OpenSC PKCS #11 模块提供的密钥，包括其 PKCS #11 URIs，并将输出保存到 *key.pub* 文件： 				

   ```none
   $ ssh-keygen -D pkcs11: > keys.pub
   $ ssh-keygen -D pkcs11:
   ssh-rsa AAAAB3NzaC1yc2E...KKZMzcQZzx pkcs11:id=%02;object=SIGN%20pubkey;token=SSH%20key;manufacturer=piv_II?module-path=/usr/lib64/pkcs11/opensc-pkcs11.so
   ecdsa-sha2-nistp256 AAA...J0hkYnnsM= pkcs11:id=%01;object=PIV%20AUTH%20pubkey;token=SSH%20key;manufacturer=piv_II?module-path=/usr/lib64/pkcs11/opensc-pkcs11.so
   ```

2. ​						要使用远程服务器上的智能卡（*example.com*）启用验证，将公钥传送到远程服务器。使用带有上一步中创建的 *key.pub* 的 `ssh-copy-id` 命令： 				

   ```none
   $ ssh-copy-id -f -i keys.pub username@example.com
   ```

3. ​						要使用在第 1 步的 `ssh-keygen -D` 命令输出中的 ECDSA 密钥连接到 *example.com*，您只能使用 URI 中的一个子集，它是您的密钥的唯一参考，例如： 				

   ```none
   $ ssh -i "pkcs11:id=%01?module-path=/usr/lib64/pkcs11/opensc-pkcs11.so" example.com
   Enter PIN for 'SSH key':
   [example.com] $
   ```

4. ​						您可以使用 `~/.ssh/config` 文件中的同一 URI 字符串使配置持久： 				

   ```none
   $ cat ~/.ssh/config
   IdentityFile "pkcs11:id=%01?module-path=/usr/lib64/pkcs11/opensc-pkcs11.so"
   $ ssh example.com
   Enter PIN for 'SSH key':
   [example.com] $
   ```

   ​						因为 OpenSSH 使用 `p11-kit-proxy` wrapper 和 OpenSC PKCS #11 模块注册到 PKCS#11 Kit，所以您可以简化前面的命令： 				

   ```none
   $ ssh -i "pkcs11:id=%01" example.com
   Enter PIN for 'SSH key':
   [example.com] $
   ```

​				如果您跳过 PKCS #11 URI 的 `id=` 部分，则 OpenSSH 会加载代理模块中可用的所有密钥。这可减少输入所需的数量： 		

```none
$ ssh -i pkcs11: example.com
Enter PIN for 'SSH key':
[example.com] $
```

**其它资源**

- ​						[Fedora 28：OpenSSH 中出色的智能卡支持](https://fedoramagazine.org/fedora-28-better-smart-card-support-openssh/)。 				
- ​						`p11-kit(8)`、`opensc.conf(5)`、`pcd(8)`、`ssh(1)和 ssh` `-keygen(1)` 手册页. 				

# 1.6. 使 OpenSSH 更安全

​				以下提示可帮助您在使用 OpenSSH 时提高安全性。请注意，`/etc/ssh/sshd_config` OpenSSH 配置文件的更改需要重新载入 `sshd` 守护进程才能生效： 		

```none
# systemctl reload sshd
```

重要

​					大多数安全强化配置更改降低了与不支持最新算法或密码套件的客户端的兼容性。 			

**禁用不安全的连接协议**

- ​						要使 SSH 生效，防止使用由 `OpenSSH` 套件替代的不安全连接协议。否则，用户的密码可能只会在一个会话中被 SSH 保护，可能会在以后使用 Telnet 登录时被捕获。因此，请考虑禁用不安全的协议，如 telnet、rsh、rlogin 和 ftp。 				

**启用基于密钥的身份验证并禁用基于密码的身份验证**

- ​						禁用密码验证并只允许密钥对可减少安全攻击面，还可节省用户的时间。在客户端中，使用 `ssh-keygen` 工具生成密钥对，并使用 `ssh-copy-id` 工具从 `OpenSSH` 服务器的客户端复制公钥。要在 OpenSSH 服务器中禁用基于密码的验证，请编辑 `/etc/ssh/sshd_config`，并将 `PasswordAuthentication` 选项改为 `no`: 				

  ```none
  PasswordAuthentication no
  ```

**密钥类型**

- ​						虽然 `ssh-keygen` 命令会默认生成一组 RSA 密钥，但您可以使用 `-t` 选项指定它生成 ECDSA 或者 Ed25519 密钥。ECDSA(Elliptic Curve Digital Signature  Algorithm)能够以等效的对称密钥强度比 RSA 提供更好的性能。它还会生成较短的密钥。Ed25519 公钥算法是 TWisted  Edwards 曲线的实现，其安全性也比 RSA、DSA 和 ECDSA 更快。 				

  ​						如果没有这些密钥，OpenSSH 会自动创建 RSA、ECDSA 和 Ed25519 服务器主机密钥。要在 RHEL 8 中配置主机密钥创建，使用 `sshd-keygen@.service` 实例化服务。例如，禁用自动创建 RSA 密钥类型： 				

  ```none
  # systemctl mask sshd-keygen@rsa.service
  ```

- ​						要排除 SSH 连接的特定密钥类型，注释 `/etc/ssh/sshd_config` 中的相关行，并重新载入 `sshd` 服务。例如，只允许 Ed25519 主机密钥： 				

  ```none
  # HostKey /etc/ssh/ssh_host_rsa_key
  # HostKey /etc/ssh/ssh_host_ecdsa_key
  HostKey /etc/ssh/ssh_host_ed25519_key
  ```

**非默认端口**

- ​						默认情况下，`sshd` 守护进程侦听 TCP 端口 22。更改此端口可降低系统因自动网络扫描而受到攻击的风险，并可以提高安全性。您可以使用 `/etc/ssh/sshd_config` 配置文件中的 `Port` 指令指定端口。 				

  ​						您还必须更新默认 SELinux 策略以允许使用非默认端口。要做到这一点，使用 `policycoreutils-python-utils` 软件包中的 `semanage` 工具： 				

  ```none
  # semanage port -a -t ssh_port_t -p tcp port_number
  ```

  ​						另外，更新 `firewalld` 配置： 				

  ```none
  # firewall-cmd --add-port port_number/tcp
  # firewall-cmd --runtime-to-permanent
  ```

  ​						在前面的命令中，将 *port_number* 替换为使用 `Port` 指令指定的新端口号。 				

**没有 root 登录**

- ​						如果您的特定用例不需要作为 root 用户登录，应该考虑在 `/etc/ssh/sshd_config` 文件中将 `PermitRootLogin` 配置指令设置为 `no`。通过禁止以 root 用户身份登录，管理员可以审核哪些用户在以普通用户身份登录后运行哪些特权命令，然后获得 root 权限。 				

  ​						或者，将 `PermitRootLogin` 设置为 `prohibit-password`： 				

  ```none
  PermitRootLogin prohibit-password
  ```

  ​						这强制使用基于密钥的身份验证，而不使用密码以 root 身份登录，并通过防止暴力攻击来降低风险。 				

**使用 ⁠X 安全扩展**

- ​						Red Hat Enterprise Linux 客户端中的 X 服务器不提供 X 安全性扩展。因此，当连接到带有 X11 转发的不可信 SSH 服务器时，客户端无法请求另一个安全层。大多数应用程序都无法在启用此扩展时运行。 				

  ​						默认情况下，`/etc/ssh/ssh_config.d/05-redhat.conf` 文件中的 `ForwardX 11Trusted` 选项被设置为 `yes`，且 `ssh -X remote_machine` （不信任主机）和 `ssh -Y remote_machine` （可信主机）命令之间没有区别。 				

  ​						如果您的场景根本不需要 X11 转发功能，请将 `/etc/ssh/sshd_config` 配置文件中的 `X11Forwarding` 指令设置为 `no`。 				

**限制对特定用户、组群或者域的访问**

- ​						`/etc/ssh/sshd_config` 配置文件服务器中的 `AllowUsers` 和 `AllowGroups` 指令可让您只允许某些用户、域或组连接到您的 OpenSSH 服务器。您可以组合 `AllowUsers 和 Allow` `Groups` 来更精确地限制访问，例如： 				

  ```none
  AllowUsers *@192.168.1.*,*@10.0.0.*,!*@192.168.1.2
  AllowGroups example-group
  ```

  ​						以上配置行接受来自 192.168.1.* 和 10.0.0.* 子网中所有用户的连接，但具有 192.168.1.2 地址的系统除外。所有用户都必须位于 `example-group` 组。OpenSSH 服务器拒绝所有其他连接。 				

  ​						请注意，使用允许列表（以 Allow 开头的指令）比使用 blocklists 更安全（以 Deny 开始的选项），因为 allowlists 也会阻止新的未授权用户或组。 				

**更改系统范围的加密策略**

- ​						`OpenSSH` 使用 RHEL 系统范围的加密策略，默认的系统范围的加密策略级别为当前威胁模型提供了安全设置。要使您的加密设置更严格，请更改当前的策略级别： 				

  ```none
  # update-crypto-policies --set FUTURE
  Setting system policy to FUTURE
  ```

- ​						要为您的 `OpenSSH` 服务器选择不使用系统范围的加密策略，请使用 `/etc/sysconfig/sshd` 文件中的 `CRYPTO_POLICY=` 变量取消注释这一行。更改后，您在 `/etc/ssh/sshd_config` 文件中的 `Ciphers` `、MAC` `、KexAlgoritm s 和 GSSAPIKexAlgorithms` 部分指定的值不会被覆盖。请注意，此任务在配置加密选项时需要深入了解。 				

- ​						如需更多信息，请参阅 [RHEL 8 安全强化](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/security_hardening/)文档中的[使用系统范围的加密策略](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/security_hardening/using-the-system-wide-cryptographic-policies_security-hardening)。 				

**其它资源**

- ​						`sshd_config(5)`、`ssh-keygen(1)、` crypto `-policies(7)` 和 `update-crypto-policies(8)man` page. 				

# 1.7. 使用 SSH 跳过主机连接到远程服务器

​				使用这个步骤通过中间服务器（也称为跳过主机）将本地系统连接到远程服务器。 		

**先决条件**

- ​						跳过主机接受来自本地系统的 SSH 连接。 				
- ​						远程服务器只接受来自跳过主机的 SSH 连接。 				

**流程**

1. ​						通过编辑本地系统中的 `~/.ssh/config` 文件来定义跳过主机，例如： 				

   ```none
   Host jump-server1
     HostName jump1.example.com
   ```

   - ​								`Host` 参数定义您可以在 `ssh` 命令中使用的主机的名称或别名。该值可以匹配真实的主机名，但也可以是任意字符串。 						
   - ​								`HostName` 参数设置跳过主机的实际主机名或 IP 地址。 						

2. ​						使用 `ProxyJump` 指令将远程服务器跳过配置添加到本地系统上的 `~/.ssh/config` 文件中，例如： 				

   ```none
   Host remote-server
     HostName remote1.example.com
     ProxyJump jump-server1
   ```

3. ​						使用您的本地系统通过跳过服务器连接到远程服务器： 				

   ```none
   $ ssh remote-server
   ```

   ​						如果省略了配置步骤 1 和 2，则上一命令等同于 `ssh -J skip-server1 remote-server` 命令。 				

注意

​					您可以指定更多跳过服务器，您也可以在提供其完整主机名时跳过在配置文件中添加主机定义，例如： 			

```none
$ ssh -J jump1.example.com,jump2.example.com,jump3.example.com remote1.example.com
```

​					如果跳过服务器上的用户名或 SSH 端口与远程服务器上的名称和端口不同，请更改上一命令中的主机名或 SSH 端口，例如： 			

```none
$ ssh -J johndoe@jump1.example.com:75,johndoe@jump2.example.com:75,johndoe@jump3.example.com:75 joesec@remote1.example.com:220
```

**其它资源**

- ​						`ssh_config(5)` 和 `ssh(1)` 手册页. 				

# 1.8. 使用 ssh-agent 使用 SSH 密钥连接到远程机器

​				为了避免每次发起 SSH 连接时输入密语，您可以使用 `ssh-agent` 实用程序缓存 SSH 私钥。私钥和密语保持安全。 		

**先决条件**

- ​						您有一个远程主机正在运行 SSH 守护进程，并可通过网络访问。 				
- ​						您知道登录到远程主机的 IP 地址或者主机名以及凭证。 				
- ​						您已用密码生成了 SSH 密钥对，并将公钥传送到远程机器。如需更多信息，请参阅 [生成 SSH 密钥对](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/securing_networks/using-secure-communications-between-two-systems-with-openssh_securing-networks.xml#generating-ssh-key-pairs_using-secure-communications-between-two-systems-with-openssh)。 				

**流程**

1. ​						可选：验证您可以使用密钥在远程主机中进行身份验证： 				

   1. ​								使用 SSH 连接到远程主机： 						

      ```none
      $ ssh example.user1@198.51.100.1 hostname
      ```

   2. ​								输入您在创建密钥时设定的密码短语以授予对私钥的访问权限。 						

      ```none
      $ ssh example.user1@198.51.100.1 hostname
       host.example.com
      ```

2. ​						启动 `ssh-agent`。 				

   ```none
   $ eval $(ssh-agent)
   Agent pid 20062
   ```

3. ​						将密钥添加到 `ssh-agent`。 				

   ```none
   $ ssh-add ~/.ssh/id_rsa
   Enter passphrase for ~/.ssh/id_rsa:
   Identity added: ~/.ssh/id_rsa (example.user0@198.51.100.12)
   ```

**验证**

- ​						可选：使用 SSH 登录到主机机器。 				

  ```none
  $ ssh example.user1@198.51.100.1
  
  Last login: Mon Sep 14 12:56:37 2020
  ```

  ​						请注意您不必输入密码短语。 				

# 1.9. 其它资源

- ​						`sshd(8)`、`ssh(1)、` `sftp(1)、` `sftp(1)、` ssh `-keygen(1)、ssh` `-copy-id(1)、ssh` `_config(5)`、ssh `_config(5)`、update `-crypto-policies(8)和` `crypto-policies(7)` man page. 				
- ​						[OpenSSH 主页](http://www.openssh.com/) 。 				
- ​						[为使用非标准配置的应用程序和服务配置 SELinux](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html-single/using_selinux/index#configuring-selinux-for-applications-and-services-with-non-standard-configurations_using-selinux)。 				
- ​						[使用 firewalld 控制网络流量](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html-single/securing_networks/index#controlling-network-traffic-using-firewalld_using-and-configuring-firewalls)。 				

# 第 2 章 使用 SSH 系统角色配置安全通信

​			作为管理员，您可以使用 SSHD 系统角色来配置 SSH 服务器，使用 SSH 系统角色来通过Red Hat Ansible Automation Platform 在任意数量的 RHEL 系统上同时配置 SSH 客户端。 	

## 2.1. SSHD 系统角色变量

​				在 SSHD 系统角色 playbook 中，您可以根据您的偏好和限制来定义 SSH 配置文件的参数。 		

​				如果没有配置这些变量，系统角色会生成一个与 RHEL 默认值匹配的 `sshd_config` 文件。 		

​				在所有情况下，布尔值在 `sshd` 配置中都正确呈现为 `yes` 和 `no`。您可以使用 list 来定义多行配置项。例如： 		

```none
sshd_ListenAddress:
  - 0.0.0.0
  - '::'
```

​				呈现为： 		

```none
ListenAddress 0.0.0.0
ListenAddress ::
```

**SSHD 系统角色的变量**

- `sshd_enable`

  ​							如果设置为 `False`，则角色将被完全禁用。默认值为 `True`。 					

- `sshd_skip_defaults`

  ​							如果设置为 `True`，则系统角色不会应用默认值。相反，您可以使用 `sshd` dict 或 `sshd_Key` 变量来指定完整的配置默认值集合。默认值为 `False`。 					

- `sshd_manage_service`

  ​							如果设置为 `False`，则服务不会被管理，这意味着它不会在引导时启用，也不会启动或重新加载。除非在容器内或 AIX 中运行，否则默认为 `True`，因为 Ansible 服务模块目前不支持对 AIX 的 `启用` 。 					

- `sshd_allow_reload`

  ​							如果设置为 `False`，则`sshd` 不会在配置更改后重新加载。这可帮助进行故障排除。要应用更改后的配置，请手动重新加载 `sshd`。默认为与 `sshd_manage_service` 相同的值，但 AIX 除外，其中 `sshd_manage_service` 默认为 `False`，但 `sshd_allow_reload` 默认为 `True`。 					

- `sshd_install_service`

  ​							如果设置为 `True`，该角色将为 `sshd` 服务安装服务文件。这会覆盖操作系统中提供的文件。除非您要配置第二个实例，否则不要设置为 `True`，您也可以更改 `sshd_service` 变量，。默认值为 `False`。 					 						该角色使用以下变量指向的文件作为模板： 					`sshd_service_template_service (default: templates/sshd.service.j2) sshd_service_template_at_service (default: templates/sshd@.service.j2) sshd_service_template_socket (default: templates/sshd.socket.j2)`

- `sshd_service`

  ​							此变量更改 `sshd` 服务名称，这对于配置第二个 `sshd` 服务实例非常有用。 					

- `sshd`

  ​							包含配置的字典。例如： 					`sshd:  Compression: yes  ListenAddress:    - 0.0.0.0`

- `sshd*_OptionName*`

  ​							您可以使用由 `sshd_` 前缀和选项名称而不是 dict 组成的简单变量来定义选项。简单的变量覆盖 `sshd` 字典中的值。例如： 					`sshd_Compression: no`

- `sshd_match` 和 `sshd_match_1` 到 `sshd_match_9`

  ​							字典列表或 只是匹配部分的字典。请注意，这些变量不会覆盖 `sshd` 字典中定义的匹配块。所有源都会反映在生成的配置文件中。 					

**SSHD 系统角色的辅助变量**

​					您可以使用这些变量来覆盖与每个支持的平台对应的默认值。 			

- `sshd_packages`

  ​							您可以使用此变量来覆盖安装的软件包的默认列表。 					

- `sshd_config_owner`、`sshd_config_group` 和 `sshd_config_mode`

  ​							您可以使用这些变量为该角色生成的 `openssh` 配置文件设置所有权和权限。 					

- `sshd_config_file`

  ​							此角色保存生成的 `openssh` 服务器配置的路径。 					

- `sshd_binary`

  ​							`openssh` 的 `sshd` 可执行文件的路径。 					

- `sshd_service`

  ​							`sshd` 服务的名称。默认情况下，此变量包含目标平台所使用的 `sshd` 服务的名称。当角色使用 `sshd_install_service` 变量时，您还可以使用它来设置自定义 `sshd` 服务的名称。 					

- `sshd_verify_hostkeys`

  ​							默认值为 `auto`。当设置为 `auto` 时，这将列出生成的配置文件中存在的所有主机密钥，并生成所有不存在的路径。此外，权限和文件所有者被设置为默认值。如果该角色用于部署阶段来确保服务能够在第一次尝试时启动，则这非常有用。若要禁用此检查，可将此变量设置为空列表 `[]`。 					

- `sshd_hostkey_owner`,`sshd_hostkey_group`,`sshd_hostkey_mode`

  ​							使用这些变量来设置 `sshd_verify_hostkeys` 的主机密钥的所有权和权限。 					

- `sshd_sysconfig`

  ​							在基于 RHEL 的系统上，这个变量配置 `sshd` 服务的其它详细信息。如果设置为 `true`，则此角色还会根据以下配置来管理 `/etc/sysconfig/sshd` 配置文件：默认值为 `false`。 					

- `sshd_sysconfig_override_crypto_policy`

  ​							在 RHEL 8 中，当设置为 `true` 时，这个变量会覆盖系统范围的加密策略。默认值为 `false`。 					

- `sshd_sysconfig_use_strong_rng`

  ​							在基于 RHEL 的系统上，此变量可以强制 `sshd` 使用给定的字节数作为参数来重新设置 `openssl` 随机数字生成器的种子。默认值为 `0`，它会禁用此功能。如果系统没有硬件随机数字生成器，请不要打开此选项。 					

# 2.2. 使用 SSHD 系统角色来配置 OpenSSH 服务器

**先决条件**

- ​						可以访问一个或多个 *受管节点*，它们是您要使用 SSHD 系统角色来配置的系统。 				

- ​						*对控制节点的访问和权限*，这是 Red Hat Ansible Engine 配置其他系统的系统。 				

  ​						在控制节点上： 				

  - ​								Red Hat Ansible Engine 已安装。 						
  - ​								`rhel-system-roles` 软件包已安装。 						
  - ​								列出受管节点的清单文件。 						

**流程**

1. ​						为 SSHD 系统角色复制示例 playbook: 				

   ```none
   # cp /usr/share/doc/rhel-system-roles/sshd/example-root-login-playbook.yml path/custom-playbook.yml
   ```

2. ​						使用文本编辑器打开复制的 playbook，例如： 				

   ```none
   # vim path/custom-playbook.yml
   
   ---
   - hosts: all
     tasks:
     - name: Configure sshd to prevent root and password login except from particular subnet
       include_role:
         name: rhel-system-roles.sshd
       vars:
         sshd:
           # root login and password login is enabled only from a particular subnet
           PermitRootLogin: no
           PasswordAuthentication: no
           Match:
           - Condition: "Address 192.0.2.0/24"
             PermitRootLogin: yes
             PasswordAuthentication: yes
   ```

   ​						playbook 将受管节点配置为 SSH 服务器，以便： 				

   - ​								禁用密码和 `root` 用户登录 						
   - ​								只对子网 `192.0.2.0/24` 启用密码和 `root` 用户登录 						

   ​						您可以根据您的偏好修改变量。如需了解更多详细信息，请参阅 [SSHD 服务器系统角色变量](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/some-guide/sshd-system-role-variables_configuring-secure-communication-with-the-sshd-system-role)。 				

3. ​						可选：验证 playbook 语法。 				

   ```none
   # ansible-playbook --syntax-check path/custom-playbook.yml
   ```

4. ​						在清单文件上运行 playbook: 				

   ```none
   # ansible-playbook -i inventory_file path/custom-playbook.yml
   
   ...
   
   PLAY RECAP
   **************************************************
   
   localhost : ok=12 changed=2 unreachable=0 failed=0
   skipped=10 rescued=0 ignored=0
   ```

**验证**

1. ​						登录到 SSH 服务器： 				

   ```none
   $ ssh user1@10.1.1.1
   ```

   ​						其中： 				

   - ​								`*user1*` 是 SSH 服务器上的用户。 						
   - ​								`*10.1.1.1*` 是 SSH 服务器的 IP 地址。 						

2. ​						检查 SSH 服务器上的 `sshd_config` 文件的内容： 				

   ```none
   $ vim /etc/ssh/sshd_config
   
   # Ansible managed
   HostKey /etc/ssh/ssh_host_rsa_key
   HostKey /etc/ssh/ssh_host_ecdsa_key
   HostKey /etc/ssh/ssh_host_ed25519_key
   AcceptEnv LANG LC_CTYPE LC_NUMERIC LC_TIME LC_COLLATE LC_MONETARY LC_MESSAGES
   AcceptEnv LC_PAPER LC_NAME LC_ADDRESS LC_TELEPHONE LC_MEASUREMENT
   AcceptEnv LC_IDENTIFICATION LC_ALL LANGUAGE
   AcceptEnv XMODIFIERS
   AuthorizedKeysFile .ssh/authorized_keys
   ChallengeResponseAuthentication no
   GSSAPIAuthentication yes
   GSSAPICleanupCredentials no
   PasswordAuthentication no
   PermitRootLogin no
   PrintMotd no
   Subsystem sftp /usr/libexec/openssh/sftp-server
   SyslogFacility AUTHPRIV
   UsePAM yes
   X11Forwarding yes
   Match Address 192.0.2.0/24
     PasswordAuthentication yes
     PermitRootLogin yes
   ```

3. ​						检查您是否可以以 root 用户身份从 `192.0.2.0/24` 子网连接到服务器： 				

   1. ​								确定您的 IP 地址： 						

      ```none
      $ hostname -I
      192.0.2.1
      ```

      ​								如果 IP 地址在 `192.0.2.1` - `192.0.2.254` 范围内，您可以连接到服务器。 						

   2. ​								以 `root` 用户身份连接到服务器： 						

      ```none
      $ ssh root@10.1.1.1
      ```

**其它资源**

- ​						`/usr/share/doc/rhel-system-roles/sshd/README.md` 文件。 				
- ​						`ansible-playbook(1)` 手册页 				

# 2.3. SSH 系统角色变量

​				在 SSH 系统角色 playbook 中，您可以根据您的偏好和限制来为客户端 SSH 配置文件定义参数。 		

​				如果没有配置这些变量，系统角色会生成一个与 RHEL 默认值匹配的全局 `ssh_config` 文件。 		

​				在所有情况下，布尔值在 `ssh` 配置中都正确地呈现为 `yes` 或 `no`。您可以使用 list 来定义多行配置项。例如： 		

```none
LocalForward:
  - 22 localhost:2222
  - 403 localhost:4003
```

​				呈现为： 		

```none
LocalForward 22 localhost:2222
LocalForward 403 localhost:4003
```

注意

​					配置选项区分大小写。 			

**SSH 系统角色的变量**

- `ssh_user`

  ​							您可以定义一个现有用户名，系统角色可以为其修改用户特定的配置。用户特定配置保存在给定用户的 `~/.ssh/config` 中。默认值为 null，它会修改所有用户的全局配置。 					

- `ssh_skip_defaults`

  ​							默认值为 `auto`。如果设置为 `auto`，系统角色将会对系统范围的配置文件 `/etc/ssh/ssh_config` 进行写操作，并保留其中定义的 RHEL 默认值。例如，通过定义 `ssh_drop_in_name` 变量来创建一个 drop-in 配置文件，将自动禁用 `ssh_skip_defaults` 变量。 					

- `ssh_drop_in_name`

  ​							定义 drop-in 配置文件的名称，该文件放在系统范围的 drop-in 目录中。该名称在模板 `/etc/ssh/ssh_config.d/{ssh_drop_in_name}.conf` 中使用，以引用要修改的配置文件。如果系统不支持 drop-in 目录，则默认值为 null。如果系统支持 drop-in 目录，则默认值为 `00-ansible`。 					警告 							如果系统不支持 drop-in 目录，设置此选项将使 play 失败。 						 						建议的格式是 `NN-name`，其中 `NN` 是用于订购配置文件的两位数字，`name` 是内容或文件所有者的任何描述性名称。 					

- `ssh`

  ​							包含配置选项和其相应值的字典。 					

- `ssh*_OptionName*`

  ​							您可以使用由 `ssh_` 前缀和选项名称而不是字典组成的简单变量来定义选项。简单的变量覆盖 `ssh` 字典中的值。 					

- `ssh_additional_packages`

  ​							此角色会自动安装 `openssh` 和 `openssh-clients` 软件包，这是最常见用例所需要的。如果您需要安装其他软件包，例如 `openssh-keysign` 以用于基于主机的身份验证，您可以在此变量中指定它们。 					

- `ssh_config_file`

  ​							角色保存产生的配置文件的路径。默认值： 					 								如果系统有一个 drop-in 目录，则默认值通过模板 `/etc/ssh/ssh_config.d/{ssh_drop_in_name}.conf` 来定义。 							 								如果系统没有 drop-in 目录，则默认值为 `/etc/ssh/ssh_config`。 							 								如果定义了 `ssh_user` 变量，则默认值为 `~/.ssh/config`。 							

- `ssh_config_owner`,`ssh_config_group`,`ssh_config_mode`

  ​							所创建的配置文件的所有者、组和模式。默认情况下，文件的所有者是 `root:root`，模式是 `0644`。如果定义了 `ssh_user`，则模式为 `0600`，所有者和组派生自 `ssh_user` 变量中指定的用户名。 					

# 2.4. 使用 SSH 系统角色来配置 OpenSSH 客户端

​				您可以通过运行 Ansible playbook，使用 SSH 系统角色来配置多个 SSH 客户端。 		

**先决条件**

- ​						可以访问一个或多个 *受管节点*，它们是您要使用 SSH 系统角色来配置的系统。 				

- ​						*对控制节点的访问和权限*，这是 Red Hat Ansible Engine 配置其他系统的系统。 				

  ​						在控制节点上： 				

  - ​								Red Hat Ansible Engine 已安装。 						
  - ​								`rhel-system-roles` 软件包已安装。 						
  - ​								列出受管节点的清单文件。 						

**流程**

1. ​						使用以下内容创建新 `*playbook.yml*` 文件： 				

   ```none
   ---
   - hosts: all
     tasks:
     - name: "Configure ssh clients"
       include_role:
         name: rhel-system-roles.ssh
       vars:
         ssh_user: root
         ssh:
           Compression: true
           GSSAPIAuthentication: no
           ControlMaster: auto
           ControlPath: ~/.ssh/.cm%C
           Host:
             - Condition: example
               Hostname: example.com
               User: user1
         ssh_ForwardX11: no
   ```

   ​						此 playbook 使用以下配置在受管节点上配置 `root` 用户的 SSH 客户端首选项： 				

   - ​								压缩已启用。 						
   - ​								ControlMaster 多路复用设置为 `auto`。 						
   - ​								连接到 `*example.com*` 主机的`*example*` 别名是 `*user1*`。 						
   - ​								`*example*` 主机别名已创建，它表示使用 `*user1*` 用户名连接到 `*example.com*` 主机。 						
   - ​								X11 转发被禁用。 						

   ​						另外，您还可以根据您的偏好修改这些变量。如需了解更多详细信息，请参阅 [SSH 客户端角色变量](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/securing_networks/ssh-system-role-variables_configuring-secure-communication-with-the-ssh-system-role)。 				

2. ​						可选：验证 playbook 语法。 				

   ```none
   # ansible-playbook --syntax-check path/custom-playbook.yml
   ```

3. ​						在清单文件上运行 playbook: 				

   ```none
   # ansible-playbook -i inventory_file path/custom-playbook.yml
   ```

**验证**

- ​						通过在文本编辑器中打开 SSH 配置文件来验证受管节点是否具有正确的配置，例如： 				

  ```none
  # vi ~root/.ssh/config
  ```

  ​						在应用了上述示例 playbook 后，配置文件应具有以下内容： 				

  ```none
  # Ansible managed
  Compression yes
  ControlMaster auto
  ControlPath ~/.ssh/.cm%C
  ForwardX11 no
  GSSAPIAuthentication no
  Host example
    Hostname example.com
    User user1
  ```



# 第 3 章 计划并使用 TLS

​			 TLS（传输层安全）是用来保护网络通信的加密协议。在通过配置首选密钥交换协议、身份验证方法和加密算法来强化系统安全设置时，需要记住支持的客户端的范围越广，产生的安全性就越低。相反，严格的安全设置会导致与客户端的兼容性受限，这可能导致某些用户被锁定在系统之外。请确保以最严格的可用配置为目标，并且仅在出于兼容性原因需要时才放宽配置。 	

## 3.1. SSL 和 TLS 协议

​				安全套接字层(SSL)协议最初使由 Netscape 公司开发的，以提供一种在互联网上进行安全通信的机制。因此，该协议被互联网工程任务组(IETF)采纳，并重命名为传输层安全(TLS)。 		

​				TLS 协议位于应用协议层和可靠的传输层之间，例如 TCP/IP。它独立于应用程序协议,因此可在很多不同的协议下分层，如 HTTP、FTP、SMTP 等等。 		

| 协议版本 | 用法建议                                                     |
| -------- | ------------------------------------------------------------ |
| SSL v2   | 不要使用。具有严重的安全漏洞。从 RHEL 7 开始从核心加密库中删除了。 |
| SSL v3   | 不要使用。具有严重的安全漏洞。从 RHEL 8 开始从核心加密库中删除了。 |
| TLS 1.0  | 不建议使用。已知的无法以保证互操作性方式缓解的问题，且不支持现代密码套件。只在 `LEGACY` 系统范围的加密策配置文件中启用。 |
| TLS 1.1  | 在需要时用于互操作性.不支持现代加密套件。只在 `LEGACY` 策略中启用。 |
| TLS 1.2  | 支持现代 AEAD 密码组合。此版本在所有系统范围的加密策略中启用，但此协议的可选部分包含漏洞，TLS 1.2 也允许过时的算法。 |
| TLS 1.3  | 推荐的版本。TLS 1.3 删除了已知有问题的选项，通过加密更多协商握手来提供额外的隐私，由于使用了更有效的现代加密算法，所以可以更快。在所有系统范围的加密策略中也启用了 TLS 1.3。 |

**其它资源**

- ​						[IETF：传输层安全(TLS)协议版本 1.3](https://tools.ietf.org/html/rfc8446)。 				



# 3.2. RHEL 8 中 TLS 的安全注意事项

​				在 RHEL 8 中，由于系统范围的加密策略，与加密相关的注意事项大大简化了。`DEFAULT` 加密策略只允许 TLS 1.2 和 1.3。要允许您的系统使用早期版本的 TLS 来协商连接，您需要选择不使用应用程序中的以下加密策略，或使用 `update-crypto-policies` 命令切换到 `LEGACY` 策略。如需更多信息，请参阅[使用系统范围的加密策略](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/security_hardening/using-the-system-wide-cryptographic-policies_security-hardening)。 		

​				RHEL 8 中包含的库提供的默认设置足以满足大多数部署的需要。TLS  实现尽可能使用安全算法，而不阻止来自或到旧客户端或服务器的连接。在具有严格安全要求的环境中应用强化设置，在这些环境中，不支持安全算法或协议的旧客户端或服务器不应连接或不允许连接。 		

​				强化 TLS 配置的最简单方法是使用 `update-crypto-policies --set FUTURE` 命令将系统范围的加密策略级别切换到 `FUTURE` 。 		

​				如果您决定不遵循 RHEL 系统范围的加密策略，请在自定义配置中对首选协议、密码套件和密钥长度使用以下建议： 		

### 3.2.1. 协议

​					TLS 的最新版本提供了最佳安全机制。除非有充分的理由包含对旧版本的 TLS 的支持，否则请允许您的系统使用至少 TLS 版本 1.2 来协商连接。请注意，虽然 RHEL 8 支持 TLS 版本 1.3，但 RHEL 8 组件并不完全支持此协议的所有功能。例如，Apache 或 Nginx web 服务器尚不完全支持 0-RTT(Zero Round Trip Time)功能，该功能可降低连接延迟。 			



# 3.2.2. 密码套件

​					现代、更安全的密码套件应该优先于旧的不安全密码套件。一直禁止 eNULL 和 aNULL  密码套件的使用，它们根本不提供任何加密或身份验证。如果有可能，基于 RC4 或 HMAC-MD5  的密码套件也必须被禁用。这同样适用于所谓的出口密码套件，它们被有意地弱化了，因此很容易被破解。 			

​					虽然不会立即变得不安全，但提供安全性少于 128 位的密码套件在它们的短使用期中不应该被考虑。使用 128  位或者更高安全性的算法可以预期在至少数年内不会被破坏，因此我们强烈推荐您使用此算法。请注意，虽然 3DES 密码公告使用 168  位但它们实际只提供了 112 位的安全性。 			

​					始终优先使用支持(完美)转发保密(PFS)的密码套件，这样可确保加密数据的机密性，以防服务器密钥被泄露。此规则排除了快速 RSA 密钥交换，但允许使用 ECDHE 和 DHE。在两者中，ECDHE 更快，因此是首选。 			

​					您还应该在 CBC 模式密码之前优先使用 AEAD 密码，如 AES-GCM，因为它们不易受到 padding oracle 攻击。此外，在很多情况下，在 CBC 模式下，AES-GCM 比 AES 快，特别是当硬件具有 AES 加密加速器时。 			

​					另请注意，在使用带有 ECDSA 证书的 ECDHE 密钥交换时，事务的速度甚至比纯 RSA  密钥交换要快。为了给旧客户端提供支持，您可以在服务器上安装两对证书和密钥：一对带有 ECDSA 密钥（用于新客户端），另一对带有 RSA  密钥（用于旧密钥）。 			

# 3.2.3. 公钥长度

​					在使用 RSA 密钥时，总是首选使用至少由 SHA-256 签名的 3072 位的密钥长度，对于真实的 128 位安全性来说，这个值已经足够大。 			

警告

​						您的系统安全性仅与链中最弱的连接相同。例如，只是一个强大的密码不能保证良好安全性。密钥和证书以及认证机构(CA)用来签署您的密钥的哈希功能和密钥同样重要。 				

**其它资源**

- ​							[RHEL 8 中的系统范围的加密策略](https://access.redhat.com/articles/3666211)。 					
- ​							`update-crypto-policies(8)` man page。 					

# 3.3. 在应用程序中强化 TLS 配置

​				在 Red Hat Enterprise Linux 8 中，[系统范围的加密策略](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/security_hardening/using-the-system-wide-cryptographic-policies_security-hardening) 提供了一种便捷的方法，以确保使用加密库的应用程序不允许使用已知不安全的协议、密码或算法。 		

​				如果要使用自定义加密设置来强化与 TLS 相关的配置，您可以使用本节中描述的加密配置选项，并以最少的需求量覆盖系统范围的加密策略。 		

​				无论您选择使用什么配置，请始终确保您的服务器应用程序强制实施 *服务器端密码顺序*，以便使用的密码套件由您配置的顺序来决定。 		

### 3.3.1. 配置 `Apache HTTP 服务器`

​					`Apache HTTP 服务器` 可以使用 `OpenSSL` 和 `NSS` 库来满足其 TLS 的需求。Red Hat Enterprise Linux 8 通过 eponymous 软件包提供 `mod_ssl` 功能： 			

```none
# yum install mod_ssl
```

​					`mod_ssl` 软件包将安装 `/etc/httpd/conf.d/ssl.conf` 配置文件，该文件可用来修改 `Apache HTTP 服务器` 与 TLS 相关的设置。 			

​					安装 `httpd-manual` 软件包以获取 `Apache HTTP 服务器` 的完整文档，包括 TLS 配置。`/etc/httpd/conf.d/ssl.conf` 配置文件中的指令在 [ /usr/share/httpd/manual/mod_ssl.html](file:///usr/share/httpd/manual/mod/mod_ssl.html) 中有详细介绍。各种设置示例位于 [/usr/share/httpd/manual/ssl/ssl_howto.html](file:///usr/share/httpd/manual/ssl/ssl_howto.html)。 			

​					修改 `/etc/httpd/conf.d/ssl.conf` 配置文件中的设置时，请确保至少考虑以下三个指令： 			

- `SSLProtocol`

  ​								使用这个指令指定您要允许的 TLS 或者 SSL 版本。 						

- `SSLCipherSuite`

  ​								使用这个指令来指定您首选的密码套件或禁用您要禁止的密码套件。 						

- `SSLHonorCipherOrder`

  ​								取消注释并将此指令设置为 `on`，以确保连接的客户端遵循您指定的密码顺序。 						

​					例如，只使用 TLS 1.2 和 1.3 协议： 			

```none
SSLProtocol             all -SSLv3 -TLSv1 -TLSv1.1
```

​					如需更多信息，请参阅 [部署不同类型的服务器](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/deploying_different_types_of_servers/index) 文档中的 [在 Apache HTTP 服务器上配置 TLS 加密](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/deploying_different_types_of_servers/setting-apache-http-server_deploying-different-types-of-servers#configuring-tls-encryption-on-an-apache-http-server_setting-apache-http-server) 一章。 			

# 3.3.2. 配置 Nginx HTTP 和代理服务器

​					要在 `Nginx` 中启用 TLS 1.3 支持，请将 `TLSv1.3` 值添加到 `/etc/nginx/nginx.conf` 配置文件的 `server` 部分的 `ssl_protocols` 选项： 			

```none
server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    ....
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers
    ....
}
```

​					如需更多信息，请参阅 [部署不同类型的服务器](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/deploying_different_types_of_servers/index) 文档中的 [向 Nginx web 服务器添加 TLS 加密](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/deploying_different_types_of_servers/setting-up-and-configuring-nginx_deploying-different-types-of-servers#adding-tls-encryption-to-an-nginx-web-server_setting-up-and-configuring-nginx) 一章。 			

# 3.3.3. 配置 Dovecot 邮件服务器

​					要将 `Dovecot` 邮件服务器的安装配置为使用 TLS，请修改 `/etc/dovecot/conf.d/10-ssl.conf` 配置文件。您可以在 [/usr/share/doc/dovecot/wiki/SSL.DovecotConfiguration.txt](https://access.redhat.com/usr/share/doc/dovecot/wiki/SSL.DovecotConfiguration.txt) 文件中找到其提供的一些基本配置指令的说明，该文件与 `Dovecot` 的标准安装一起安装。 			

​					修改 `/etc/dovecot/conf.d/10-ssl.conf` 配置文件中的设置时，请确保至少考虑以下三个指令： 			

- `ssl_protocols`

  ​								使用这个指令指定您要允许或者禁用的 TLS 或者 SSL 版本。 						

- `ssl_cipher_list`

  ​								使用这个指令指定您首选的密码套件或禁用您要禁止的密码套件。 						

- `ssl_prefer_server_ciphers`

  ​								取消注释并将此指令设置为 `yes`，以确保连接的客户端遵循您指定的密码顺序。 						

​					例如，`/etc/dovecot/conf.d/10-ssl.conf` 中的以下行只允许 TLS 1.1 及之后的版本： 			

```none
ssl_protocols = !SSLv2 !SSLv3 !TLSv1
```

**其它资源**

- ​							[在 RHEL 8 上部署不同类型的服务器](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/deploying_different_types_of_servers/index) 					
- ​							`config(5)` 和 `ciphers(1)` 手册页。 					
- ​							[安全使用传输层安全性(TLS)和数据报传输层安全性(DTLS)的建议](https://tools.ietf.org/html/rfc7525)。 					
- ​							[Mozilla SSL 配置生成器](https://mozilla.github.io/server-side-tls/ssl-config-generator/)。 					
- ​							[SSL 服务器测试](https://www.ssllabs.com/ssltest/) 。 					

## CentOS 通过 yum 升级 Openssh8.x

仅 Openssh 8.8p1 经过测试。

### 制作 RPM 包

```bash
# 安装相关依赖
yum install rpm-build zlib-devel openssl-devel gcc perl-devel pam-devel unzip -y

# 创建所需目录
mkdir -p /root/rpmbuild/{SOURCES,SPECS}
cd /root/rpmbuild/SOURCES

# 下载源码包
wget http://ftp.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-8.8p1.tar.gz
wget https://src.fedoraproject.org/repo/pkgs/openssh/x11-ssh-askpass-1.2.4.1.tar.gz/8f2e41f3f7eaa8543a2440454637f3c3/x11-ssh-askpass-1.2.4.1.tar.gz

tar -xvzf openssh-8.8p1.tar.gz
tar -xvzf x11-ssh-askpass-1.2.4.1.tar.gz

# 修改配置文件
cp openssh-8.4p1/contrib/redhat/openssh.spec /root/rpmbuild/SPECS/
cd /root/rpmbuild/SPECS/

sed -i -e "s/%define no_x11_askpass 0/%define no_x11_askpass 1/g" openssh.spec
sed -i -e "s/%define no_gnome_askpass 0/%define no_gnome_askpass 1/g" openssh.spec

# 构建
rpmbuild -ba openssh.spec

# 构建成功结果如下：
Wrote: /root/rpmbuild/SRPMS/openssh-8.4p1-1.el7.src.rpm
Wrote: /root/rpmbuild/RPMS/x86_64/openssh-8.4p1-1.el7.x86_64.rpm
Wrote: /root/rpmbuild/RPMS/x86_64/openssh-clients-8.4p1-1.el7.x86_64.rpm
Wrote: /root/rpmbuild/RPMS/x86_64/openssh-server-8.4p1-1.el7.x86_64.rpm
Wrote: /root/rpmbuild/RPMS/x86_64/openssh-askpass-8.4p1-1.el7.x86_64.rpm
Wrote: /root/rpmbuild/RPMS/x86_64/openssh-askpass-gnome-8.4p1-1.el7.x86_64.rpm
Wrote: /root/rpmbuild/RPMS/x86_64/openssh-debuginfo-8.4p1-1.el7.x86_64.rpm
Executing(%clean): /bin/sh -e /var/tmp/rpm-tmp.pshj6r
+ umask 022
+ cd /root/rpmbuild/BUILD
+ cd openssh-8.4p1
+ rm -rf /root/rpmbuild/BUILDROOT/openssh-8.4p1-1.el7.x86_64
+ exit 0

# 验证软件包
ls /root/rpmbuild/RPMS/x86_64/
openssh-8.4p1-1.el7.x86_64.rpm                openssh-clients-8.4p1-1.el7.x86_64.rpm
openssh-askpass-8.4p1-1.el7.x86_64.rpm        openssh-debuginfo-8.4p1-1.el7.x86_64.rpm
openssh-askpass-gnome-8.4p1-1.el7.x86_64.rpm  openssh-server-8.4p1-1.el7.x86_64.rpm

# 构建过程报错解决
# 错误1：
error: Failed build dependencies: 	openssl-devel < 1.1 is needed by openssh-8.4p1-1.el7.x86_64
# 注释`BuildRequires: openssl-devel < 1.1`这一行
sed -i 's/BuildRequires: openssl-devel < 1.1/#&/' openssh.spec

# 错误2：
error: Failed build dependencies: 	/usr/include/X11/Xlib.h is needed by openssh-8.4p1-1.el7.x86_64
# 安装`libXt-devel imake gtk2-devel openssl-libs`
yum install libXt-devel imake gtk2-devel openssl-libs -y 
```

### 开始升级

```bash
# 备份配置文件
cp /etc/pam.d/{sshd,sshd.bck}
cp /etc/ssh/{sshd_config,sshd_config.bck}

# 安装新版本
yum update ./openssh* -y
```

### 启动ssh服务

```bash
# 恢复备份的配置文件，并重启sshd
mv /etc/ssh/sshd_config.bck /etc/ssh/sshd_config
mv /etc/pam.d/sshd.bck /etc/pam.d/sshd

sed -i "s/#PermitRootLogin yes/PermitRootLogin yes/g" /etc/ssh/sshd_config
sed -i "s/#PasswordAuthentication yes/PasswordAuthentication yes/g" /etc/ssh/sshd_config

chmod 600 /etc/ssh/*
systemctl restart sshd
```

### 验证登陆

> **注意：**请勿关闭当前窗口，另外新开窗口连接没问题，再关闭。

### 验证当前版本

```bash
ssh -V
OpenSSH_8.8p1, OpenSSL 1.0.2k-fips  26 Jan 2017
```

### build脚本

> 该脚本用于制作`openssh rpm`包
>
> 使用方法：`rpmbuild_openssh.sh 8.4`

```bash
#!/usr/bin/env bash
# @Date   :2021/1/1 15:13
# @Author :ives
# @Email  :381347268@qq.com
# @File   :rpmbuild_openssh.sh
# @Desc   :制作openssh rpm软件包，通过tar包build

openssh_version=$1
#判断是否传入正确的软件包
if [ "${openssh_version}" ] ;then
    echo -e "\033[41;37m当前build的openssh版本为: ${openssh_version}\033[0m"
else
    echo "常用版本有：8.0, 8.1, 8.2, 8.3, 8.4"
    echo
    echo -e "   请输入需要build的openssh版本号  示例: \033[36;1m$0 8.4\033[0m"
    exit 1
fi

# 安装依赖
function install_dependency() {
    yum install -y wget rpm-build zlib-devel openssl-devel gcc perl-devel pam-devel unzip libXt-devel imake gtk2-devel openssl-libs >> /dev/null && sleep 3
}

# 下载软件包
function download_package() {
    mkdir -p /root/rpmbuild/{SOURCES,SPECS}
    cd /root/rpmbuild/SOURCES
    echo -e "\033[34;1m开始下载软件包：openssh-${openssh_version}p1.tar.gz  \033[0m"
    wget http://ftp.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-${openssh_version}p1.tar.gz >> /dev/null && echo "openssh-${version}p1.tar.gz下载成功..."
    if [ $? -ne 0 ]; then
        echo "openssh-${openssh_version}p1.tar.gz下载失败...请检查网络环境或版本是否存在"
         exit 2
    else
        echo -e "\033[34;1m开始下载软件包：x11-ssh-askpass-1.2.4.1.tar.gz  \033[0m"
        wget https://src.fedoraproject.org/repo/pkgs/openssh/x11-ssh-askpass-1.2.4.1.tar.gz/8f2e41f3f7eaa8543a2440454637f3c3/x11-ssh-askpass-1.2.4.1.tar.gz >> /dev/null && echo "x11-ssh-askpass-1.2.4.1.tar.gz下载成功..." && sleep 3
        if [ $? -ne 0 ]; then
            echo "x11-ssh-askpass-1.2.4.1.tar.gz下载失败...请检查网络环境是否正常"
            exit 2
        else
            tar -xf openssh-8.4p1.tar.gz && tar -xf x11-ssh-askpass-1.2.4.1.tar.gz
        fi
    fi
}

# 修改配置文件和build
function config_and_build() {
    cp openssh-8.4p1/contrib/redhat/openssh.spec /root/rpmbuild/SPECS/
    sed -i -e "s/%define no_x11_askpass 0/%define no_x11_askpass 1/g" /root/rpmbuild/SPECS/openssh.spec
    sed -i -e "s/%define no_gnome_askpass 0/%define no_gnome_askpass 1/g" /root/rpmbuild/SPECS/openssh.spec
    sed -i 's/BuildRequires: openssl-devel < 1.1/#&/' /root/rpmbuild/SPECS/openssh.spec
    cd /root/rpmbuild/SPECS
    echo -e "\033[34;1m开始制作 openssh${openssh_version} 相关rpm软件包  \033[0m"
    rpmbuild -ba openssh.spec
    if [ $? -eq 0 ]; then
        echo -e "\033[34;1mopenssh${openssh_version} 相关rpm软件包制作成功，生成的软件包信息如下：  \033[0m"
        echo
        echo -e "\033[33;1m软件包存放路径：/root/rpmbuild/RPMS/x86_64/ \033[0m" && ls /root/rpmbuild/RPMS/x86_64/
    else
        echo -e "\033[33;1mopenssh${openssh_version} 相关rpm软件包制作失败，请根据报错信息进行解决，再重新进行编译 \033[0m"
    fi
}

function main() {
    install_dependency
    download_package
    config_and_build
}
main
```

# Rocky Linux - SSH 公钥和私钥[¶](https://docs.rockylinux.org/zh/guides/security/ssh_public_private_keys/#rocky-linux-ssh)

## 准备工作[¶](https://docs.rockylinux.org/zh/guides/security/ssh_public_private_keys/#_1)

- 熟悉命令行操作。

- 安装有 

  openssh

   的 Rocky Linux 服务器或工作站。

  - 从技术上讲，本文所述的过程在任何已安装 openssh 的 Linux 系统上都可以运行。

- 可选：熟悉 linux 文件和目录权限。

# 简介[¶](https://docs.rockylinux.org/zh/guides/security/ssh_public_private_keys/#_2)

SSH 是一种协议，通常用于通过命令行从一台计算机访问另一台计算机。使用 SSH，您可以在远程计算机和服务器上运行命令、发送文件，通常还可以从一个位置管理您所做的一切。

当您在多个位置使用多个 Rocky Linux 服务器时，或者只是想节省访问这些服务器的时间，则可以使用 SSH 公钥和私钥对。密钥对从根本上使登录远程计算机和运行命令变得更容易。

本文将指导您完成创建密钥，并设置服务器以易于访问。

### 生成密钥的过程[¶](https://docs.rockylinux.org/zh/guides/security/ssh_public_private_keys/#_3)

以下命令都是在 Rocky Linux 工作站的命令行中执行：

```
ssh-keygen -t rsa
```

将显示以下内容：

```
Generating public/private rsa key pair.
Enter file in which to save the key (/root/.ssh/id_rsa):
```

按 Enter 键表示保存在默认位置。接下来，系统将显示：

```
Enter passphrase (empty for no passphrase):
```

因此，只需按 Enter 键。最后，系统将要求您重新输入密码：

```
Enter same passphrase again:
```

最后再按一次 Enter 键。

现在，您的 .ssh 目录中应该有一个 RSA 类型的公钥和私钥对：

```
ls -a .ssh/
.  ..  id_rsa  id_rsa.pub
```

现在，需要将公钥（id_rsa.pub）发送到将要访问的每台计算机上。在执行此操作前，需要确保可以通过 SSH 连接到服务器。本示例将仅使用三台服务器。

您可以使用 DNS 名称或 IP 地址通过 SSH 访问它们，本示例将使用 DNS 名称。示例服务器是 Web、邮件和门户。对于每台服务器，尝试以 SSH 登入，并为每台计算机打开终端窗口：

```
ssh -l root web.ourourdomain.com
```

假设顺利登录到三台计算机上，那么下一步就是将公钥发送到每个服务器：

```
scp .ssh/id_rsa.pub root@web.ourourdomain.com:/root/
```

对每台计算机重复此步骤。

在每个打开的终端窗口中，输入以下命令，您应该看到 *id_rsa.pub*：

```
ls -a | grep id_rsa.pub
```

如果正确，现在准备在每台服务器的 *.ssh* 目录中创建或添加 *authorized_keys* 文件。在每台服务器上，输入以下命令：

```
ls -a .ssh
```

**重要！请务必仔细阅读以下内容。如果您不确定是否会破坏某些内容，那么在继续之前，请在每台计算机上创建 authorized_keys（如果存在）的备份副本。**

如果没有列出 *authorized_keys* 文件，那么通过在 */root* 目录中输入以下命令来创建它：

```
cat id_rsa.pub > .ssh/authorized_keys
```

如果 *authorized_keys* 已存在，那么只需要将新的公钥附加到已存在的公钥上：

```
cat id_rsa.pub >> .ssh/authorized_keys
```

将密钥添加到 *authorized_keys* 或创建的 *authorized_keys* 文件后，请再次尝试从 Rocky Linux 工作站通过 SSH 连接到服务器。此时将没有提示您输入密码。

确认无需密码即可进行 SSH 登录后，请从每台计算机的 */root* 目录中删除 id_rsa.pub 文件。

```
rm id_rsa.pub
```

### 目录和 authorized_keys 安全[¶](https://docs.rockylinux.org/zh/guides/security/ssh_public_private_keys/#authorized_keys)

在每台目标计算机上，确保应用了以下权限：

```
chmod 700 .ssh/` `chmod 600 .ssh/authorized_keys
```

# 第 32 章 使用 OpenSSH 的两个系统间使用安全通讯

​			SSH(Secure  Shell)是一种协议，它使用客户端-服务器架构在两个系统之间提供安全通信，并允许用户远程登录到服务器主机系统。和其它远程沟通协议，如 FTP 或 Telnet 不同，SSH 会加密登录会话，它会阻止入侵者从连接中收集未加密的密码。 	

​			Red Hat Enterprise Linux 包括基本的 `OpenSSH` 软件包：通用的 `openssh` 软件包、`openssh-server` 软件包以及 `openssh-clients` 软件包。请注意，`OpenSSH` 软件包需要 `OpenSSL` 软件包 `openssl-libs`，它会安装几个重要的加密库来启用 `OpenSSH` 对通讯进行加密。 	

## 32.1. SSH 和 OpenSSH

​				SSH（安全 Shell）是一个登录远程机器并在该机器上执行命令的程序。SSH 协议通过不安全的网络在两个不可信主机间提供安全加密的通讯。您还可以通过安全频道转发 X11 连接和任意 TCP/IP 端口。 		

​				当使用 SSH 协议进行远程 shell 登录或文件复制时，SSH 协议可以缓解威胁，例如，拦截两个系统之间的通信和模拟特定主机。这是因为 SSH 客户端和服务器使用数字签名来验证其身份。另外，所有客户端和服务器系统之间的沟通都是加密的。 		

​				主机密钥验证使用 SSH 协议的主机。当首次安装 OpenSSH 或主机第一次引导时，主机密钥是自动生成的加密密钥。 		

​				OpenSSH 是 Linux、UNIX 和类似操作系统支持的 SSH 协议的实现。它包括 OpenSSH 客户端和服务器需要的核心文件。OpenSSH 组件由以下用户空间工具组成： 		

- ​						`ssh` 是一个远程登录程序（SSH 客户端）. 				
- ​						`sshd` 是一个 OpenSSH SSH 守护进程。 				
- ​						`scp` 是一个安全的远程文件复制程序。 				
- ​						`sftp` 是一个安全的文件传输程序。 				
- ​						`ssh-agent` 是用于缓存私钥的身份验证代理。 				
- ​						`ssh-add` 为 `ssh-agent`添加私钥身份。 				
- ​						`ssh-keygen` 生成、管理并转换 `ssh` 验证密钥。 				
- ​						`ssh-copy-id` 是一个将本地公钥添加到远程 SSH 服务器上的 `authorized_keys` 文件中的脚本。 				
- ​						`ssh-keyscan` 可以收集 SSH 公共主机密钥。 				

注意

​					在 RHEL 9 中，安全复制协议(SCP)默认替换为 SSH 文件传输协议(SFTP)。这是因为 SCP 已经造成安全问题，如 [CVE-2020-15778](https://access.redhat.com/security/cve/CVE-2020-15778)。 			

​					如果您的环境无法使用 SFTP 或存在不兼容的情况，您可以使用 `-O` 选项来强制使用原始 SCP/RCP 协议。 			

​					如需更多信息，请参阅 [Red Hat Enterprise Linux 9 文档中的 OpenSSH SCP 协议弃用 ](https://access.redhat.com/articles/6955319)。 			

​				现有两个 SSH 版本： 版本 1 和较新的版本 2。RHEL 中的 OpenSSH 套件仅支持 SSH 版本 2。它有一个增强的密钥更改算法，它不会受到已知在版本 1 中存在的安全漏洞的影响。 		

​				OpenSSH 作为 RHEL 的核心加密子系统之一，使用系统范围的加密策略。这样可确保在默认配置中禁用弱密码套件和加密算法。要修改策略，管理员必须使用 `update-crypto-policies` 命令来调整设置，或者手动选择不使用系统范围的加密策略。 		

​				OpenSSH 套件使用两组配置文件：一个用于客户端程序（即 `ssh`、`scp` 和 `sftp`），另一个用于服务器（ `sshd` 守护进程）。 		

​				系统范围的 SSH 配置信息保存在 `/etc/ssh/` 目录中。用户特定的 SSH 配置信息保存在用户主目录中的 `~/.ssh/` 中。有关 OpenSSH 配置文件的详细列表，请查看 `sshd(8)` man page 中的 `FILES` 部分。 		

**其他资源**

- ​						使用 `man -k ssh` 命令显示 man page 				
- ​						[使用系统范围的加密策略](https://access.redhat.com/documentation/zh-cn/red_hat_enterprise_linux/9/html/security_hardening/using-the-system-wide-cryptographic-policies_security-hardening) 				

## 32.2. 配置并启动 OpenSSH 服务器

​				使用以下步骤执行您的环境以及启动 OpenSSH 服务器所需的基本配置。请注意，在默认 RHEL 安装后，`sshd` 守护进程已经启动，服务器主机密钥会自动被创建。 		

**先决条件**

- ​						已安装 `openssh-server` 软件包。 				

**流程**

1. ​						在当前会话中启动 `sshd` 守护进程，并在引导时自动启动： 				

   

   ```none
   # systemctl start sshd
   # systemctl enable sshd
   ```

2. ​						指定与默认值（`0.0.0.0` (IPv4) 或 `::`）不同的地址(IPv6) `/etc/ssh/sshd_config` 配置文件中的 `ListenAddress` 指令，并使用较慢的动态网络配置，将 `network-online.target` 目标单元的依赖关系添加到 `sshd.service` 单元文件。要做到这一点，使用以下内容创建 `/etc/systemd/system/sshd.service.d/local.conf` 文件： 				

   

   ```none
   [Unit]
   Wants=network-online.target
   After=network-online.target
   ```

3. ​						查看 `/etc/ssh/sshd_config` 配置文件中的 OpenSSH 服务器设置是否满足您的情况要求。 				

4. ​						另外，还可通过编辑 `/etc/issue` 文件来更改您的 OpenSSH 服务器在客户端验证前显示的欢迎信息，例如： 				

   

   ```none
   Welcome to ssh-server.example.com
   Warning: By accessing this server, you agree to the referenced terms and conditions.
   ```

   ​						确保 `/etc/ssh/sshd_config` 中未注释掉 `Banner` 选项，并且其值包含 `/etc/issue` ： 				

   

   ```none
   # less /etc/ssh/sshd_config | grep Banner
   Banner /etc/issue
   ```

   ​						请注意：要在成功登录后改变显示的信息，您必须编辑服务器上的 `/etc/motd` 文件。详情请查看 `pam_motd` man page。 				

5. ​						重新载入 `systemd` 配置，并重启 `sshd` 以应用修改： 				

   

   ```none
   # systemctl daemon-reload
   # systemctl restart sshd
   ```

**验证**

1. ​						检查 `sshd` 守护进程是否正在运行： 				

   

   ```none
   # systemctl status sshd
   ● sshd.service - OpenSSH server daemon
      Loaded: loaded (/usr/lib/systemd/system/sshd.service; enabled; vendor preset: enabled)
      Active: active (running) since Mon 2019-11-18 14:59:58 CET; 6min ago
        Docs: man:sshd(8)
              man:sshd_config(5)
    Main PID: 1149 (sshd)
       Tasks: 1 (limit: 11491)
      Memory: 1.9M
      CGroup: /system.slice/sshd.service
              └─1149 /usr/sbin/sshd -D -oCiphers=aes128-ctr,aes256-ctr,aes128-cbc,aes256-cbc -oMACs=hmac-sha2-256,>
   
   Nov 18 14:59:58 ssh-server-example.com systemd[1]: Starting OpenSSH server daemon...
   Nov 18 14:59:58 ssh-server-example.com sshd[1149]: Server listening on 0.0.0.0 port 22.
   Nov 18 14:59:58 ssh-server-example.com sshd[1149]: Server listening on :: port 22.
   Nov 18 14:59:58 ssh-server-example.com systemd[1]: Started OpenSSH server daemon.
   ```

2. ​						使用 SSH 客户端连接到 SSH 服务器。 				

   

   ```none
   # ssh user@ssh-server-example.com
   ECDSA key fingerprint is SHA256:dXbaS0RG/UzlTTku8GtXSz0S1++lPegSy31v3L/FAEc.
   Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
   Warning: Permanently added 'ssh-server-example.com' (ECDSA) to the list of known hosts.
   
   user@ssh-server-example.com's password:
   ```

**其他资源**

- ​						`sshd(8)` 和 `sshd_config(5)` 手册页。 				

## 32.3. 为基于密钥的身份验证设置 OpenSSH 服务器

​				要提高系统安全性，通过在 OpenSSH 服务器上禁用密码身份验证来强制进行基于密钥的身份验证。 		

**先决条件**

- ​						已安装 `openssh-server` 软件包。 				
- ​						`sshd` 守护进程正在服务器中运行。 				

**流程**

1. ​						在文本编辑器中打开 `/etc/ssh/sshd_config` 配置，例如： 				

   

   ```none
   # vi /etc/ssh/sshd_config
   ```

2. ​						将 `PasswordAuthentication` 选项改为 `no`: 				

   

   ```none
   PasswordAuthentication no
   ```

   ​						在新默认安装以外的系统中，检查 `PubkeyAuthentication` 没有被设置，并且将 `ChallengeResponseAuthentication` 指令设为 `no`。如果您要进行远程连接，而不使用控制台或带外访问，在禁用密码验证前测试基于密钥的登录过程。 				

3. ​						要在 NFS 挂载的主目录中使用基于密钥的验证，启用 `use_nfs_home_dirs` SELinux 布尔值： 				

   

   ```none
   # setsebool -P use_nfs_home_dirs 1
   ```

4. ​						重新载入 `sshd` 守护进程以应用更改： 				

   

   ```none
   # systemctl reload sshd
   ```

**其他资源**

- ​						`sshd(8)`, `sshd_config(5)` 和 `setsebool(8)` 手册页。 				

## 32.4. 生成 SSH 密钥对

​				使用这个流程在本地系统中生成 SSH 密钥对，并将生成的公钥复制到 OpenSSH 服务器中。如果正确配置了服务器，您可以在不提供任何密码的情况下登录到 OpenSSH 服务器。 		

重要

​					如果以 `root` 用户身份完成以下步骤，则只有 `root` 用户可以使用密钥。 			

**流程**

1. ​						为 SSH 协议的版本 2 生成 ECDSA 密钥对： 				

   

   ```none
   $ ssh-keygen -t ecdsa
   Generating public/private ecdsa key pair.
   Enter file in which to save the key (/home/joesec/.ssh/id_ecdsa):
   Enter passphrase (empty for no passphrase):
   Enter same passphrase again:
   Your identification has been saved in /home/joesec/.ssh/id_ecdsa.
   Your public key has been saved in /home/joesec/.ssh/id_ecdsa.pub.
   The key fingerprint is:
   SHA256:Q/x+qms4j7PCQ0qFd09iZEFHA+SqwBKRNaU72oZfaCI joesec@localhost.example.com
   The key's randomart image is:
   +---[ECDSA 256]---+
   |.oo..o=++        |
   |.. o .oo .       |
   |. .. o. o        |
   |....o.+...       |
   |o.oo.o +S .      |
   |.=.+.   .o       |
   |E.*+.  .  . .    |
   |.=..+ +..  o     |
   |  .  oo*+o.      |
   +----[SHA256]-----+
   ```

   ​						您还可以通过输入 `ssh-keygen -t ed25519` 命令，在 `ssh-keygen` 命令或 Ed25519 密钥对中使用 `-t rsa` 选项生成 RSA 密钥对。 				

2. ​						要将公钥复制到远程机器中： 				

   

   ```none
   $ ssh-copy-id joesec@ssh-server-example.com
   /usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
   joesec@ssh-server-example.com's password:
   ...
   Number of key(s) added: 1
   
   Now try logging into the machine, with: "ssh 'joesec@ssh-server-example.com'" and check to make sure that only the key(s) you wanted were added.
   ```

   ​						如果您没有在会话中使用 `ssh-agent` 程序，上一个命令会复制最新修改的 `~/.ssh/id*.pub` 公钥。要指定另一个公钥文件，或在 `ssh-agent` 内存中缓存的密钥优先选择文件中的密钥，使用带有 `-i` 选项的 `ssh-copy-id` 命令。 				

注意

​					如果重新安装您的系统并希望保留之前生成的密钥对，备份 `~/.ssh/` 目录。重新安装后，将其复制到主目录中。您可以为系统中的所有用户（包括 `root` 用户）进行此操作。 			

**验证**

1. ​						在不提供任何密码的情况下登录到 OpenSSH 服务器： 				

   

   ```none
   $ ssh joesec@ssh-server-example.com
   Welcome message.
   ...
   Last login: Mon Nov 18 18:28:42 2019 from ::1
   ```

**其他资源**

- ​						`ssh-keygen(1)` 和 `ssh-copy-id(1)` 手册页。 				

## 32.5. 使用保存在智能卡中的 SSH 密钥

​				Red Hat Enterprise Linux 可让您使用保存在 OpenSSH 客户端智能卡中的 RSA 和 ECDSA 密钥。使用这个步骤使用智能卡而不是使用密码启用验证。 		

**先决条件**

- ​						在客户端中安装了 `opensc` 软件包，`pcscd` 服务正在运行。 				

**流程**

1. ​						列出所有由 OpenSC PKCS #11 模块提供的密钥，包括其 PKCS #11 URIs，并将输出保存到 *key.pub* 文件： 				

   

   ```none
   $ ssh-keygen -D pkcs11: > keys.pub
   $ ssh-keygen -D pkcs11:
   ssh-rsa AAAAB3NzaC1yc2E...KKZMzcQZzx pkcs11:id=%02;object=SIGN%20pubkey;token=SSH%20key;manufacturer=piv_II?module-path=/usr/lib64/pkcs11/opensc-pkcs11.so
   ecdsa-sha2-nistp256 AAA...J0hkYnnsM= pkcs11:id=%01;object=PIV%20AUTH%20pubkey;token=SSH%20key;manufacturer=piv_II?module-path=/usr/lib64/pkcs11/opensc-pkcs11.so
   ```

2. ​						要使用远程服务器上的智能卡（*example.com*）启用验证，将公钥传送到远程服务器。使用带有上一步中创建的 *key.pub* 的 `ssh-copy-id` 命令： 				

   

   ```none
   $ ssh-copy-id -f -i keys.pub username@example.com
   ```

3. ​						要使用在第 1 步的 `ssh-keygen -D` 命令输出中的 ECDSA 密钥连接到 *example.com*，您只能使用 URI 中的一个子集，它是您的密钥的唯一参考，例如： 				

   

   ```none
   $ ssh -i "pkcs11:id=%01?module-path=/usr/lib64/pkcs11/opensc-pkcs11.so" example.com
   Enter PIN for 'SSH key':
   [example.com] $
   ```

4. ​						您可以使用 `~/.ssh/config` 文件中的同一 URI 字符串使配置持久： 				

   

   ```none
   $ cat ~/.ssh/config
   IdentityFile "pkcs11:id=%01?module-path=/usr/lib64/pkcs11/opensc-pkcs11.so"
   $ ssh example.com
   Enter PIN for 'SSH key':
   [example.com] $
   ```

   ​						因为 OpenSSH 使用 `p11-kit-proxy` 包装器，并且 OpenSC PKCS #11 模块是注册到 PKCS#11 Kit 的，所以您可以简化前面的命令： 				

   

   ```none
   $ ssh -i "pkcs11:id=%01" example.com
   Enter PIN for 'SSH key':
   [example.com] $
   ```

​				如果您跳过 PKCS #11 URI 的 `id=` 部分，则 OpenSSH 会加载代理模块中可用的所有密钥。这可减少输入所需的数量： 		



```none
$ ssh -i pkcs11: example.com
Enter PIN for 'SSH key':
[example.com] $
```

**其他资源**

- ​						[Fedora 28：在 OpenSSH 中更好地支持智能卡](https://fedoramagazine.org/fedora-28-better-smart-card-support-openssh/) 				
- ​						`p11-kit(8)`, `opensc.conf(5)`, `pcscd(8)`, `ssh(1)`, 和 `ssh-keygen(1)` man pages 				

## 32.6. 使 OpenSSH 更安全

​				以下提示可帮助您在使用 OpenSSH 时提高安全性。请注意，`/etc/ssh/sshd_config` OpenSSH 配置文件的更改需要重新载入 `sshd` 守护进程才能生效： 		



```none
# systemctl reload sshd
```

重要

​					大多数安全强化配置更改会降低与不支持最新算法或密码套件的客户端的兼容性。 			

**禁用不安全的连接协议**

- ​						要使 SSH 生效，防止使用由 OpenSSH 套件替代的不安全连接协议。否则，用户的密码可能只会在一个会话中被 SSH  保护，可能会在以后使用 Telnet 登录时被捕获。因此，请考虑禁用不安全的协议，如 telnet、rsh、rlogin 和 ftp。 				

**启用基于密钥的身份验证并禁用基于密码的身份验证**

- ​						禁用密码验证并只允许密钥对可减少安全攻击面，还可节省用户的时间。在客户端中，使用 `ssh-keygen` 工具生成密钥对，并使用 `ssh-copy-id` 工具从 OpenSSH 服务器的客户端复制公钥。要在 OpenSSH 服务器中禁用基于密码的验证，请编辑 `/etc/ssh/sshd_config`，并将 `PasswordAuthentication` 选项改为 `no`: 				

  

  ```none
  PasswordAuthentication no
  ```

**密钥类型**

- ​						虽然 `ssh-keygen` 命令会默认生成一组 RSA 密钥，但您可以使用 `-t` 选项指定它生成 ECDSA 或者 Ed25519 密钥。ECDSA(Elliptic Curve Digital Signature  Algorithm)能够在同等的对称密钥强度下，提供比 RSA 更好的性能。它还会生成较短的密钥。Ed25519 公钥算法是 一种变形的  Edwards 曲线的实现，其比 RSA、DSA 和 ECDSA 更安全，也更快。 				

  ​						如果没有这些密钥，OpenSSH 会自动创建 RSA、ECDSA 和 Ed25519 服务器主机密钥。要在 RHEL 中配置主机密钥创建，请使用 `sshd-keygen@.service` 实例化服务。例如，禁用自动创建 RSA 密钥类型： 				

  

  ```none
  # systemctl mask sshd-keygen@rsa.service
  ```

  注意

  ​							在启用了 `cloud-init` 的镜像中，`ssh-keygen` 单元会自动禁用。这是因为 `ssh-keygen 模板` 服务可能会干扰 `cloud-init` 工具，并导致主机密钥生成问题。要防止这些问题 `etc/systemd/system/sshd-keygen@.service.d/disable-sshd-keygen-if-cloud-init-active.conf` drop-in 配置文件禁用 `ssh-keygen` 单元（如果 `cloud-init` 正在运行）。 					

- ​						要排除 SSH 连接的特定密钥类型，注释 `/etc/ssh/sshd_config` 中的相关行，并重新载入 `sshd` 服务。例如，只允许 Ed25519 主机密钥： 				

  

  ```none
  # HostKey /etc/ssh/ssh_host_rsa_key
  # HostKey /etc/ssh/ssh_host_ecdsa_key
  HostKey /etc/ssh/ssh_host_ed25519_key
  ```

**非默认端口**

- ​						默认情况下，`sshd` 守护进程侦听 TCP 端口 22。更改端口可降低系统因自动网络扫描而受到攻击的风险，从而提高安全性。您可以使用 `/etc/ssh/sshd_config` 配置文件中的 `Port` 指令指定端口。 				

  ​						您还必须更新默认 SELinux 策略以允许使用非默认端口。要做到这一点，使用 `policycoreutils-python-utils` 软件包中的 `semanage` 工具： 				

  

  ```none
  # semanage port -a -t ssh_port_t -p tcp port_number
  ```

  ​						另外，更新 `firewalld` 配置： 				

  

  ```none
  # firewall-cmd --add-port port_number/tcp
  # firewall-cmd --runtime-to-permanent
  ```

  ​						在前面的命令中，将 *port_number* 替换为使用 `Port` 指令指定的新端口号。 				

**root 登录**

- ​						默认情况下，`PermitRootLogin` 设置为 `prohibit-password`。这强制使用基于密钥的身份验证，而不是使用密码以 root 身份登录，并通过防止暴力攻击来降低风险。 				

  小心

  ​						以 root 用户身份登录并不是一个安全的做法，因为管理员无法审核运行哪个特权命令。要使用管理命令，请登录并使用 `sudo`。 				

**使用 X 安全性扩展**

- ​						Red Hat Enterprise Linux 客户端中的 X 服务器不提供 X 安全性扩展。因此，当连接到带有 X11 转发的不可信 SSH 服务器时，客户端无法请求另一个安全层。大多数应用程序都无法在启用此扩展时运行。 				

  ​						默认情况下，`/etc/ssh/ssh_config.d/05-redhat.conf` 文件中的 `ForwardX 11Trusted` 选项被设置为 `yes`，且 `ssh -X remote_machine` （不信任主机）和 `ssh -Y remote_machine` （可信主机）命令之间没有区别。 				

  ​						如果您的场景根本不需要 X11 转发功能，请将 `/etc/ssh/sshd_config` 配置文件中的 `X11Forwarding` 指令设置为 `no`。 				

**限制对特定用户、组群或者域的访问**

- ​						`/etc/ssh/sshd_config` 配置文件服务器中的 `AllowUsers` 和 `AllowGroups` 指令可让您只允许某些用户、域或组连接到您的 OpenSSH 服务器。您可以组合 `AllowUsers` 和 `Allow Groups` 来更准确地限制访问，例如： 				

  

  ```none
  AllowUsers *@192.168.1.*,*@10.0.0.*,!*@192.168.1.2
  AllowGroups example-group
  ```

  ​						以上配置行接受来自 192.168.1.* 和 10.0.0.* 子网中所有用户的连接，但 192.168.1.2 地址的系统除外。所有用户都必须在 `example-group` 组中。OpenSSH 服务器拒绝所有其他连接。 				

  ​						请注意，使用允许列表（以 Allow 开头的指令）比使用阻止列表（以 Deny 开始的选项）更安全，因为允许列表也会阻止新的未授权的用户或组。 				

**更改系统范围的加密策略**

- ​						OpenSSH 使用 RHEL 系统范围的加密策略，默认的系统范围的加密策略级别为当前威胁模型提供了安全设置。要使您的加密设置更严格，请更改当前的策略级别： 				

  

  ```none
  # update-crypto-policies --set FUTURE
  Setting system policy to FUTURE
  ```

- ​						要为您的 OpenSSH 服务器选择不使用系统范围内的加密策略，请对 `/etc/sysconfig/sshd` 文件中的 `CRYPTO_POLICY=` 变量这一行取消注释。更改后，您在 `/etc/ssh/sshd_config` 文件中的 `Ciphers` 、`MAC` 、`KexAlgoritms` 和 `GSSAPIKexAlgorithms` 部分指定的值不会被覆盖。请注意，此任务需要在配置加密选项方面具有深厚的专业知识。 				

- ​						如需更多信息，请参阅[安全强化](https://access.redhat.com/documentation/zh-cn/red_hat_enterprise_linux/9/html/security_hardening/)中的[使用系统范围的加密策略](https://access.redhat.com/documentation/zh-cn/red_hat_enterprise_linux/9/html/security_hardening/using-the-system-wide-cryptographic-policies_security-hardening)。 				

**其他资源**

- ​						`sshd_config(5)`、`ssh-keygen(1)`、 `crypto-policies(7)` 和 `update-crypto-policies(8)` 手册页。 				

## 32.7. 使用 SSH 跳过主机连接到远程服务器

​				使用这个步骤通过中间服务器（也称为跳过主机）将本地系统连接到远程服务器。 		

**先决条件**

- ​						跳过主机接受来自本地系统的 SSH 连接。 				
- ​						远程服务器只接受来自跳过主机的 SSH 连接。 				

**流程**

1. ​						通过编辑本地系统中的 `~/.ssh/config` 文件来定义跳板主机，例如： 				

   

   ```none
   Host jump-server1
     HostName jump1.example.com
   ```

   - ​								`Host` 参数定义您可以在 `ssh` 命令中使用的主机的名称或别名。该值可以匹配真实的主机名，但也可以是任意字符串。 						
   - ​								`HostName` 参数设置跳过主机的实际主机名或 IP 地址。 						

2. ​						使用 `ProxyJump` 指令将远程服务器跳板配置添加到本地系统上的 `~/.ssh/config` 文件中，例如： 				

   

   ```none
   Host remote-server
     HostName remote1.example.com
     ProxyJump jump-server1
   ```

3. ​						使用您的本地系统通过跳过服务器连接到远程服务器： 				

   

   ```none
   $ ssh remote-server
   ```

   ​						如果省略了配置步骤 1 和 2，则上一命令等同于 `ssh -J skip-server1 remote-server` 命令。 				

注意

​					您可以指定更多的跳板服务器，您也可以在提供其完整主机名时跳过在配置文件中添加主机定义，例如： 			



```none
$ ssh -J jump1.example.com,jump2.example.com,jump3.example.com remote1.example.com
```

​					如果跳板服务器上的用户名或 SSH 端口与远程服务器上的用户名和端口不同，请只修改上一命令中的主机名表示法，例如： 			



```none
$ ssh -J johndoe@jump1.example.com:75,johndoe@jump2.example.com:75,johndoe@jump3.example.com:75 joesec@remote1.example.com:220
```

**其他资源**

- ​						`ssh_config(5)` 和 `ssh(1)` 手册页. 				

## 32.8. 通过 ssh-agent ，使用 SSH 密钥连接到远程机器

​				为了避免在每次发起 SSH 连接时输入密语，您可以使用 `ssh-agent` 工具缓存 SSH 私钥。确保私钥和密语安全。 		

**先决条件**

- ​						您有一个运行 SSH 守护进程的远程主机，并且可通过网络访问。 				
- ​						您知道登录到远程主机的 IP 地址或者主机名以及凭证。 				
- ​						您已用密码生成了 SSH 密钥对，并将公钥传送到远程机器。 				

​				如需更多信息，请参阅 [生成 SSH 密钥对](https://access.redhat.com/documentation/zh-cn/red_hat_enterprise_linux/9/html/securing_networks/assembly_using-secure-communications-between-two-systems-with-openssh_securing-networks#generating-ssh-key-pairs_assembly_using-secure-communications-between-two-systems-with-openssh)。 		

**流程**

1. ​						可选：验证您可以使用密钥向远程主机进行身份验证： 				

   1. ​								使用 SSH 连接到远程主机： 						

      

      ```none
      $ ssh example.user1@198.51.100.1 hostname
      ```

   2. ​								输入您在创建密钥时设定的密码短语以授予对私钥的访问权限。 						

      

      ```none
      $ ssh example.user1@198.51.100.1 hostname
       host.example.com
      ```

2. ​						启动 `ssh-agent`。 				

   

   ```none
   $ eval $(ssh-agent)
   Agent pid 20062
   ```

3. ​						将密钥添加到 `ssh-agent`。 				

   

   ```none
   $ ssh-add ~/.ssh/id_rsa
   Enter passphrase for ~/.ssh/id_rsa:
   Identity added: ~/.ssh/id_rsa (example.user0@198.51.100.12)
   ```

**验证**

- ​						可选：使用 SSH 登录主机机器。 				

  

  ```none
  $ ssh example.user1@198.51.100.1
  
  Last login: Mon Sep 14 12:56:37 2020
  ```

  ​						请注意您不必输入密码短语。 				