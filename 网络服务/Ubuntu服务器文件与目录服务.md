# Ubuntu 服务器文件与目录服务（Samba/Kerberos/SSSD/OpenLDAP）
# Introduction to Samba 桑巴舞简介 

Computer networks are often comprised of diverse systems. While operating a  network made up entirely of Ubuntu desktop and server computers would  definitely be fun, some network environments require both Ubuntu and  Microsoft Windows systems working together in harmony.
计算机网络通常由不同的系统组成。虽然操作完全由Ubuntu桌面和服务器计算机组成的网络肯定会很有趣，但某些网络环境需要Ubuntu和Microsoft Windows系统协调工作。 

This is where [Samba](https://www.samba.org) comes in! Samba provides various tools for configuring your Ubuntu  Server to share network resources with Windows clients. In this  overview, we’ll look at some of the key principles, how to install and  configure the tools available, and some common Samba use cases.
这就是桑巴舞的用武之地！桑巴舞提供了各种工具来配置您的Ubuntu服务器，以便与Windows客户端共享网络资源。在本概述中，我们将了解一些关键原则、如何安装和配置可用的工具，以及一些常见的桑巴舞用例。

## Samba functionality 桑巴舞功能 

There are several services common to Windows environments that your Ubuntu  system needs to integrate with in order to set up a successful network.  These services share data and configuration details of the computers and users on the network between them, and can each be classified under one of three main categories of functionality.
为了建立一个成功的网络，Ubuntu系统需要与Windows环境中常见的几个服务集成。这些服务在它们之间共享计算机和网络上用户的数据和配置详细信息，并且每个服务都可以分为三个主要功能类别之一。 

### File and printer sharing services 文件和打印机共享服务 

These services use the Server Message Block (SMB) protocol to facilitate the  sharing of files, folders, volumes, and the sharing of printers  throughout the network.
这些服务使用服务器消息块（SMB）协议来促进文件、文件夹、卷的共享以及整个网络中打印机的共享。 

- **File server 文件服务器**
   Samba can be [configured as a file server](https://ubuntu.com/server/docs/samba-as-a-file-server) to share files with Windows clients - our guide will walk you through that process.
   桑巴舞可以配置为文件服务器，与Windows客户端共享文件-我们的指南将引导您完成该过程。
- **Print server 打印服务器**
   Samba can also be [configured as a print server](https://ubuntu.com/server/docs/samba-as-a-print-server) to share printer access with Windows clients, as detailed in this guide.
   桑巴舞还可以配置为打印服务器，以便与Windows客户端共享打印机访问，如本指南中所述。

### Directory services 目录服务 

These services share vital information about the computers and users of the  network. They use technologies like the Lightweight Directory Access  Protocol (LDAP) and Microsoft Active Directory.
这些服务共享有关计算机和网络用户的重要信息。它们使用轻量级目录访问协议（LDAP）和Microsoft Active Directory等技术。 

- **Microsoft Active Directory**
   An Active Directory domain is a collection of users, groups, or hardware components within a Microsoft Active Directory network. This guide will show you how to set up your server as a [member of an Active Directory domain](https://ubuntu.com/server/docs/member-server-in-an-active-directory-domain).
   Active Directory域是Microsoft Active Directory网络中用户、组或硬件组件的集合。本指南将向您展示如何将服务器设置为Active Directory域的成员。
- NT4 Domain Controller *(deprecated)*
  NT4域控制器（已弃用）
   This guide will show you how to configure your Samba server to appear [as a Windows NT4-style domain controller](https://ubuntu.com/server/docs/nt4-domain-controller-legacy).
   本指南将向您展示如何配置桑巴舞服务器，使其显示为Windows NT 4风格的域控制器。
- OpenLDAP backend *(deprecated)*
  OpenLDAP后端（已弃用）
   This guide will show you how to integrate Samba with [LDAP in Windows NT4 mode](https://ubuntu.com/server/docs/openldap-backend-legacy).
   本指南将向您展示如何在Windows NT 4模式下将桑巴舞与LDAP集成。

### Authentication and access 认证和访问 

These services establish the identity of a computer or network user, and  determine the level of access that should be granted to the computer or  user. The services use such principles and technologies as file  permissions, group policies, and the Kerberos authentication service.
这些服务建立计算机或网络用户的身份，并确定应授予计算机或用户的访问级别。这些服务使用文件权限、组策略和身份验证服务等原则和技术。 

- **Share access controls 共享访问控制**
   This article provides more details on controlling access to shared directories.
   本文提供了有关控制对共享目录的访问的更多详细信息。
- **AppArmor profile for Samba
  桑巴舞的AppArmor配置文件**
   This guide will briefly cover how to [set up a profile for Samba](https://ubuntu.com/server/docs/samba-apparmor-profile) using the Ubuntu security module, AppArmor.
   本指南将简要介绍如何使用Ubuntu安全模块AppArmor为桑巴舞设置配置文件。
- **Mounting CIFS shares permanently
  永久装载CIFS共享**
   This guide will show you [how to set up Common Internet File System (CIFS) shares](https://ubuntu.com/server/docs/how-to-mount-cifs-shares-permanently) to automatically provide access to network files and resources.
   本指南将介绍如何设置通用Internet文件系统（CIFS）共享，以自动提供对网络文件和资源的访问。

------

# Introduction to Kerberos 企业简介 

Kerberos is a network authentication system based on the principal of a trusted  third party. The other two parties being the user and the service the  user wishes to authenticate to. Not all services and applications can  use Kerberos, but for those that can, it brings the network environment  one step closer to being Single Sign On (SSO).
身份认证是一种基于可信第三方主体的网络认证系统。其他两方是用户和用户希望进行身份验证的服务。并非所有服务和应用程序都可以使用SSL，但对于那些可以使用SSL的服务和应用程序，它使网络环境更接近单点登录（SSO）。 

This section covers installation and configuration of a Kerberos server, and some example client configurations.
本节将介绍一个SNMP服务器的安装和配置，以及一些客户端配置示例。 

## Overview 概述 

If you are new to Kerberos there are a few terms that are good to  understand before setting up a Kerberos server. Most of the terms will  relate to things you may be familiar with in other environments:
如果你是新手，在设置一个MySQL服务器之前，有几个术语是很好的理解。大多数术语将与您在其他环境中可能熟悉的内容相关： 

- *Principal:* any users, computers, and services provided by servers need to be defined as Kerberos Principals.
  主体：服务器提供的任何用户、计算机和服务都需要被定义为服务器主体。
- *Instances:* are a variation for service principals. For example, the principal for  an NFS service will have an instance for the hostname of the server,  like `nfs/server.example.com@REALM`. Similarly admin privileges on a principal use an instance of `/admin`, like `john/admin@REALM`, differentiating it from `john@REALM`. These variations fit nicely with ACLs.
  是服务主体的一种变体。例如，NFS服务的主体将具有服务器主机名的实例，如 `nfs/server.example.com@REALM` 。类似地，主体上的管理员权限使用 `/admin` 的实例，如 `john/admin@REALM` ，将其与 `john@REALM` 区分开来。这些变化很好地适应了。
- *Realms:* the unique realm of control provided by the Kerberos installation.  Think of it as the domain or group your hosts and users belong to.  Convention dictates the realm should be in uppercase. By default, Ubuntu will use the DNS domain converted to uppercase (`EXAMPLE.COM`) as the realm.
  Realms：由Windows安装提供的唯一控制领域。将其视为您的主机和用户所属的域或组。根据惯例，王国应该在罗马。默认情况下，Ubuntu将使用转换为DNS（ `EXAMPLE.COM` ）的DNS域作为域。
- *Key Distribution Center:* (KDC) consist of three parts: a database of all principals, the  authentication server, and the ticket granting server. For each realm  there must be at least one KDC.
  密钥分发中心（KDC）由三部分组成：所有主体的数据库、认证服务器和票证授予服务器。对于每个领域，必须至少有一个KDC。
- *Ticket Granting Ticket:* issued by the Authentication Server (AS), the Ticket Granting Ticket  (TGT) is encrypted in the user’s password which is known only to the  user and the KDC. This is the starting point for a user to acquire  additional tickets for the services being accessed.
  门票授予门票：在由认证服务器（AS）发出的证书中，证书授予证书（TGT）被加密在用户的密码中，该密码仅为用户和KDC所知。这是用户获取正在访问的服务的附加票证的起点。
- *Ticket Granting Server:* (TGS) issues service tickets to clients upon request.
  票证授予服务器（TGS）根据请求向客户端发出服务票证。
- *Tickets:* confirm the identity of the two principals. One principal being a user  and the other a service requested by the user. Tickets establish an  encryption key used for secure communication during the authenticated  session.
  门票：确认两位负责人的身份。一个主体是用户，另一个主体是用户请求的服务。票证建立一个加密密钥，用于在经过身份验证的会话期间进行安全通信。
- *Keytab Files:* contain encryption keys for a service or host extracted from the KDC principal database.
  Keytab文件：包含从KDC主体数据库提取的服务或主机的加密密钥。

To put the pieces together, a Realm has at least one KDC, preferably more  for redundancy, which contains a database of Principals. When a user  principal logs into a workstation that is configured for Kerberos  authentication, the KDC issues a Ticket Granting Ticket (TGT). If the  user supplied credentials match, the user is authenticated and can then  request tickets for Kerberized services from the Ticket Granting Server  (TGS). The service tickets allow the user to authenticate to the service without entering another username and password.
为了将这些部分组合在一起，一个领域至少有一个KDC，最好有更多的冗余，它包含一个主体数据库。当用户主体登录到配置为进行身份验证的工作站时，KDC会发出一个票证授予票证（TGT）。如果用户提供的凭据匹配，则用户通过身份验证，然后可以从票证授予服务器（TGS）请求Kerberized服务的票证。服务票证允许用户在不输入其他用户名和密码的情况下对服务进行身份验证。 

## Resources 资源 

- For more information on MIT’s version of Kerberos, see the [MIT Kerberos](http://web.mit.edu/Kerberos/) site.
  有关MIT版本的JavaScript的更多信息，请参见MIT JavaScript站点。
- Also, feel free to stop by the *#ubuntu-server* and *#kerberos* IRC channels on [Libera.Chat](https://libera.chat/) if you have Kerberos questions.
  另外，请随时访问Libera上的#ubuntu-server和#kernetyIRC频道。如果您有任何问题，请与我们聊天。
- [Another guide for installing Kerberos on Debian, includes PKINIT
   另一个在Debian上安装MySQL的指南，包括PKINIT](http://techpubs.spinlocksolutions.com/dklar/kerberos.html)

------

# ntroduction to network user authentication with SSSD 使用SSSD进行网络用户身份验证简介 

The [System Security Services Daemon (SSSD)](https://sssd.io/) is actually a collection of daemons that handle authentication,  authorisation, and user and group information from a variety of network  sources. It’s a useful tool for administrators of Linux and UNIX-based  systems, particularly in enterprise systems which may need to integrate  with other directory, access control and authentication services.
系统安全服务守护程序（SSSD）实际上是一个守护程序的集合，用于处理来自各种网络源的身份验证、授权以及用户和组信息。对于Linux和基于UNIX的系统的管理员来说，它是一个有用的工具，特别是在可能需要与其他目录、访问控制和身份验证服务集成的企业系统中。

## Common deployment scenarios 常见部署场景 

At its core, SSSD has support for a variety of authorisation and identity  services, such as Active Directory, LDAP, and Kerberos. See the  following guides to discover how to set up SSSD with…
在其核心，SSSD支持各种授权和身份服务，如Active Directory、LDAP和LDAP。请参阅以下指南以了解如何使用. 

- [Active Directory](https://ubuntu.com/server/docs/how-to-set-up-sssd-with-active-directory)
- [LDAP](https://ubuntu.com/server/docs/how-to-set-up-sssd-with-ldap)
- [LDAP and Kerberos LDAP和Kerberos](https://ubuntu.com/server/docs/how-to-set-up-sssd-with-ldap-and-kerberos)

## Integration with PAM and NSS 与PAM和NSS集成 

SSSD provides Pluggable Authentication Modules (PAM) and Name Service Switch (NSS) modules to integrate these remote sources into your system. This  allows remote users to login and be recognised as valid users, including group membership. To allow for disconnected operation, SSSD also can  also cache this information, so that users can continue to login in the  event of a network failure, or other problems of the same sort.
SSSD提供了可插入身份验证模块（PAM）和名称服务交换机（NSS）模块，以将这些远程源集成到您的系统中。这允许远程用户登录并被识别为有效用户，包括组成员身份。为了允许断开连接的操作，SSSD还可以缓存此信息，以便用户在网络故障或其他同类问题时可以继续登录。 

## Troubleshooting 故障排除 

If you have problems with your SSSD setup, you can use some of the tips contained in our [SSSD troubleshooting guide](https://ubuntu.com/server/docs/troubleshooting-sssd) to discover the cause.
如果您的SSSD设置有问题，您可以使用我们的SSSD故障排除指南中包含的一些提示来查找原因。

# OpenLDAP简介 

The Lightweight Directory Access Protocol, or LDAP, is a protocol for  querying and modifying an X.500-based directory service running over  TCP/IP. The current LDAP version is LDAPv3, as defined in [RFC 4510](http://tools.ietf.org/html/rfc4510), and the implementation used in Ubuntu is OpenLDAP.
轻量级目录访问协议（LDAP）是一种用于查询和修改在TCP/IP上运行的基于X.500的目录服务的协议。当前的LDAP版本是RFC 4510中定义的LDAPv 3，Ubuntu中使用的实现是OpenLDAP。

The LDAP protocol *accesses* directories. It’s common to refer to a directory as an *LDAP directory* or *LDAP database* as a shorthand – although technically incorrect, this shorthand is so widely used
LDAP协议访问目录。通常将目录称为LDAP目录或LDAP数据库，这是一种简写--尽管从技术上讲是不正确的，但这种简写使用得非常广泛
 that it’s understood as such.
 它是这样理解的。

## Key concepts and terms 关键概念和术语 

- A **directory** is a tree of data **entries** that is hierarchical in nature; it is called the Directory Information Tree (DIT).
  目录是一个数据条目树，本质上是分层的;它被称为目录信息树（DIT）。
- An **entry** consists of a set of **attributes**.
  一个条目由一组属性组成。
- An **attribute** has a **key** (a name or description) and one or more **values**. Every attribute must be defined in at least one **objectClass**.
  属性有一个键（名称或描述）和一个或多个值。每个属性必须至少在一个objectClass中定义。
- Attributes and objectClasses are defined in **schemas** (an objectClass is considered a special kind of attribute).
  属性和objectClass在模式中定义（objectClass被认为是一种特殊的属性）。
- Each entry has a unique identifier: its **Distinguished Name** (DN or dn). This, in turn, consists of a **Relative Distinguished Name** (RDN) followed by the parent entry’s DN.
  每个条目都有一个唯一的标识符：它的可分辨名称（DN或dn）。这又由一个相对可分辨名称（RDN）和父条目的DN组成。
- The entry’s DN is not an attribute. It is not considered part of the entry itself.
  条目的DN不是属性。它不被视为条目本身的一部分。 

> **Note**: 注意事项：
>  The terms **object**, **container**, and **node** have certain connotations but they all essentially mean the same thing as **entry** (the technically correct term).
>  术语对象、容器和节点有一定的含义，但它们本质上都与条目（技术上正确的术语）的含义相同。

For example, below we have a single entry consisting of 11 attributes where the following is true:
例如，下面我们有一个由11个属性组成的条目，其中以下为真： 

- DN is `cn=John Doe,dc=example,dc=com` DN为 `cn=John Doe,dc=example,dc=com` 
- RDN is `cn=John Doe` RDN是 `cn=John Doe` 
- parent DN is `dc=example,dc=com` 父DN为 `dc=example,dc=com` 

```plaintext
 dn: cn=John Doe,dc=example,dc=com
 cn: John Doe
 givenName: John
 sn: Doe
 telephoneNumber: +1 888 555 6789
 telephoneNumber: +1 888 555 1232
 mail: john@example.com
 manager: cn=Larry Smith,dc=example,dc=com
 objectClass: inetOrgPerson
 objectClass: organizationalPerson
 objectClass: person
 objectClass: top
```

The above entry is in **LDAP Data Interchange Format** format (LDIF). Any information that you feed into your DIT must also be in such a format. It is defined in [RFC 2849](https://datatracker.ietf.org/doc/html/rfc2849).
上面的条目是LDAP数据交换格式（LDIF）。输入到DIT中的任何信息也必须采用这种格式。它在RFC 2849中定义。

A directory accessed via LDAP is good for anything that involves a large  number of access requests to a mostly-read, attribute-based (name:value) backend, and that can benefit from a hierarchical structure. Examples  include an address book, company directory, a list of email addresses,  and a mail server’s configuration.
通过LDAP访问的目录适用于任何涉及大量对大多数读取的、基于属性（名称：值）的后端的访问请求的情况，并且可以从分层结构中受益。示例包括地址簿、公司目录、电子邮件地址列表和邮件服务器的配置。 

## Our OpenLDAP guide 我们的OpenLDAP指南 

For users who want to set up OpenLDAP, we recommend following our series of guides in this order:
对于想要设置OpenLDAP的用户，我们建议按照以下顺序遵循我们的系列指南： 

- [Install and configure LDAP
   安装和配置LDAP](https://ubuntu.com/server/docs/install-and-configure-ldap)
- [LDAP Access Control LDAP访问控制](https://ubuntu.com/server/docs/ldap-access-control)
- [LDAP users and groups
   LDAP用户和组](https://ubuntu.com/server/docs/how-to-set-up-ldap-users-and-groups)
- [SSL/TLS](https://ubuntu.com/server/docs/ldap-and-transport-layer-security-tls)
- [Replication 复制](https://ubuntu.com/server/docs/openldap-replication)
- [Backup and restore 备份和还原](https://ubuntu.com/server/docs/backup-and-restore-openldap)

## References 引用 

- The [OpenLDAP administrators guide](https://openldap.org/doc/admin25/)
  OpenLDAP管理员指南
- [RFC 4515: LDAP string representation of search filters
   RFC 4515：搜索过滤器的LDAP字符串表示](http://www.rfc-editor.org/rfc/rfc4515.txt)
- Zytrax’s [LDAP for Rocket Scientists](http://www.zytrax.com/books/ldap/); a less pedantic but comprehensive treatment of LDAP
  Zytrax的LDAP for Rocket Scientists;不那么迂腐但全面的LDAP处理
   Older references that might still be useful:
   可能仍然有用的旧参考资料：
- O’Reilly’s [LDAP System Administration](http://www.oreilly.com/catalog/ldapsa/) (textbook; 2003)
  O 'Reilly的LDAP系统管理（教科书; 2003）
- Packt’s [Mastering OpenLDAP](http://www.packtpub.com/OpenLDAP-Developers-Server-Open-Source-Linux/book) (textbook; 2007)
  Packt的Mastering OpenLDAP（教科书; 2007）

------

