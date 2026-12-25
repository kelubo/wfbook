# Ubuntu 高可用与 Pacemaker
# Introduction to High Availability 高可用性简介 

A definition of High Availability Clusters [from Wikipedia:](https://en.wikipedia.org/wiki/High-availability_cluster)
高可用性集群的定义来自维基百科：

## High Availability Clusters 高可用性群集 

> **High-availability clusters**  (also known as  **HA clusters**  ,  **fail-over clusters**  or  **Metroclusters Active/Active** ) are groups of [computers](https://en.wikipedia.org/wiki/Computer) that support [server](https://en.wikipedia.org/wiki/Server_(computing)) [applications](https://en.wikipedia.org/wiki/Application_software) that can be reliably utilized with [a minimum amount of down-time](https://en.wikipedia.org/wiki/High_availability).
> 高可用性群集（也称为HA群集、故障转移群集或Metroclusters Active/Active）是支持服务器应用程序的计算机组，这些服务器应用程序可以在最短的停机时间内得到可靠的利用。
>
> They operate by using [high availability software](https://en.wikipedia.org/wiki/High_availability_software) to harness [redundant](https://en.wikipedia.org/wiki/Redundancy_(engineering)) computers in groups or [clusters](https://en.wikipedia.org/wiki/Computer_cluster) that provide continued service when system components fail. 
> 它们通过使用高可用性软件来管理组或集群中的冗余计算机，从而在系统组件发生故障时提供持续服务。 
>
> Without clustering, if a server running a particular application crashes, the  application will be unavailable until the crashed server is fixed. HA  clustering remedies this situation by detecting hardware/software  faults, and immediately restarting the application on another system  without requiring administrative intervention, a process known as [failover](https://en.wikipedia.org/wiki/Failover). 
> 如果没有集群，如果运行特定应用程序的服务器崩溃，则在修复崩溃的服务器之前，应用程序将不可用。HA集群通过检测硬件/软件故障，并立即在另一个系统上重新启动应用程序而无需管理干预（称为故障转移的过程）来纠正这种情况。 
>
> As part of this process, clustering software may configure the node before starting the application on it. For example, appropriate file systems  may need to be imported and mounted, network hardware may have to be  configured, and some supporting applications may need to be running as  well.
>  作为此过程的一部分，群集软件可能会在启动节点上的应用程序之前配置节点。例如，可能需要导入和挂载适当的文件系统，可能需要配置网络硬件，并且可能还需要运行某些支持应用程序。 
>
> HA clusters are often used for critical [databases](https://en.wikipedia.org/wiki/Database_management_system), file sharing on a network, business applications, and customer services such as [electronic commerce](https://en.wikipedia.org/wiki/Electronic_commerce) [websites](https://en.wikipedia.org/wiki/Websites).
> HA集群通常用于关键数据库、网络上的文件共享、业务应用程序和客户服务（如电子商务网站）。

## High Availability Cluster Heartbeat 高可用性群集心跳 

> HA cluster implementations attempt to build redundancy into a cluster to  eliminate single points of failure, including multiple network  connections and data storage which is redundantly connected via [storage area networks](https://en.wikipedia.org/wiki/Storage_area_network).
> HA集群实现尝试在集群中构建冗余以消除单点故障，包括多个网络连接和通过存储区域网络冗余连接的数据存储。
>
> HA clusters usually use a [heartbeat](https://en.wikipedia.org/wiki/Heartbeat_(computing)) private network connection which is used to monitor the health and  status of each node in the cluster. One subtle but serious condition all clustering software must be able to handle is [split-brain](https://en.wikipedia.org/wiki/Split-brain_(computing)), which occurs when all of the private links go down simultaneously, but the cluster nodes are still running. 
> HA集群通常使用心跳私有网络连接，用于监视集群中每个节点的健康和状态。所有集群软件都必须能够处理的一个微妙但严重的情况是split-brain，当所有私有链路同时断开时，会发生这种情况，但集群节点仍在运行。 
>
> If that happens, each node in the cluster may mistakenly decide that every other node has gone down and attempt to start services that other nodes are still running. Having duplicate instances of services may cause  data corruption on the shared storage.
>  如果发生这种情况，集群中的每个节点可能会错误地认为其他节点都已关闭，并尝试启动其他节点仍在运行的服务。具有重复的服务实例可能会导致共享存储上的数据损坏。 

## High Availability Cluster Quorum 高可用性群集仲裁 

> HA clusters often also use [quorum](https://en.wikipedia.org/wiki/Quorum_(distributed_computing)) witness storage (local or cloud) to avoid this scenario. A witness  device cannot be shared between two halves of a split cluster, so in the event that all cluster members cannot communicate with each other  (e.g., failed heartbeat), if a member cannot access the witness, it  cannot become active.
> HA集群通常还使用仲裁见证存储（本地或云）来避免这种情况。见证设备不能在分割集群的两半之间共享，因此在所有集群成员不能彼此通信的情况下（例如，失败的心跳），如果成员无法访问见证服务器，则它无法变为活动状态。

## Example 例如 

![2-node HA cluster](https://assets.ubuntu.com/v1/14896401-HA_intro.png)

## Fencing 击剑 

Fencing protects your data from being corrupted, and your application from  becoming unavailable, due to unintended concurrent access by rogue  nodes.
隔离保护您的数据不被破坏，并且您的应用程序不会由于流氓节点的意外并发访问而变得不可用。 

Just because a node is unresponsive doesn’t mean it has stopped accessing  your data. The only way to be 100% sure that your data is safe, is to  use fencing to ensure that the node is truly offline before allowing the data to be accessed from another node.
仅仅因为一个节点没有响应并不意味着它已经停止访问您的数据。100%确保数据安全的唯一方法是在允许从另一个节点访问数据之前使用屏蔽来确保节点真正脱机。 

Fencing also has a role to play in the event that a clustered service cannot be stopped. In this case, the cluster uses fencing to force the whole node offline, thereby making it safe to start the service
在无法停止集群服务的情况下，隔离也可以发挥作用。在这种情况下，群集使用屏蔽来强制整个节点脱机，从而使启动服务变得安全
 elsewhere. The most popular example of fencing is cutting a host’s power.
 其他地方击剑最流行的例子是切断主机的电源。

Key Benefits: 主要优点： 

- Active countermeasure taken by a functioning host to isolate a misbehaving (usually dead) host from shared data.
  正常运行的主机采取的主动对策，用于将行为异常（通常为死机）的主机与共享数据隔离。 
- **MOST CRITICAL** part of a cluster utilizing SAN or other shared storage technology (*Ubuntu HA Clusters can only be supported if the fencing mechanism is configured*).
  使用SAN或其他共享存储技术的集群的最关键部分（只有在配置了屏蔽机制的情况下才能支持Ubuntu HA集群）。
- Required by OCFS2, GFS2, cLVMd (before Ubuntu 20.04), lvmlockd (from 20.04 and beyond).
  OCFS2、GFS2、cLVMd（Ubuntu 20.04之前）、lvmlockd（从20.04及更高版本）需要。 

## Linux High Availability Projects Linux高可用性项目 

There are many upstream high availability related projects that are included  in Ubuntu Linux. This section will describe the most important ones.
Ubuntu Linux中包含许多与上游高可用性相关的项目。本节将介绍其中最重要的几个。 

The following packages are present in latest Ubuntu LTS release:
以下软件包出现在最新的Ubuntu LTS版本中： 

### Ubuntu HA Core Packages Ubuntu HA核心包 

Packages in this list are supported just like any other package available in  **[main] repository**  would be.
此列表中的包与[main]存储库中的任何其他可用包一样受支持。

| Package         | URL                                                          |
| --------------- | ------------------------------------------------------------ |
| libqb           | [Ubuntu](https://launchpad.net/ubuntu/+source/libqb) \| [Upstream](http://clusterlabs.github.io/libqb/) Ubuntu\|上游 |
| kronosnet       | [Ubuntu](https://launchpad.net/ubuntu/+source/kronosnet) \| [Upstream](https://kronosnet.org/) Ubuntu\|上游 |
| corosync        | [Ubuntu](https://launchpad.net/ubuntu/+source/corosync) \| [Upstream](http://corosync.github.io/corosync/) Ubuntu\|上游 |
| pacemaker       | [Ubuntu](https://launchpad.net/ubuntu/+source/pacemaker) \| [Upstream](https://www.clusterlabs.org/pacemaker/) Ubuntu\|上游 |
| resource-agents | [Ubuntu](https://launchpad.net/ubuntu/+source/resource-agents) \| [Upstream](https://github.com/ClusterLabs/resource-agents) Ubuntu\|上游 |
| fence-agents    | [Ubuntu](https://launchpad.net/ubuntu/+source/fence-agents) \| [Upstream](https://github.com/ClusterLabs/fence-agents) Ubuntu\|上游 |
| crmsh           | [Ubuntu](https://launchpad.net/ubuntu/+source/crmsh) \| [Upstream](https://github.com/ClusterLabs/crmsh) Ubuntu\|上游 |
| pcs*            | [Ubuntu](https://launchpad.net/ubuntu/+source/pcs) \| [Upstream](https://github.com/ClusterLabs/pcs/) Ubuntu\|上游 |
| cluster-glue    | [Ubuntu](https://launchpad.net/ubuntu/+source/cluster-glue) \| [Upstream](https://github.com/ClusterLabs/cluster-glue) Ubuntu\|上游 |
| drbd-utils      | [Ubuntu](https://launchpad.net/ubuntu/+source/drbd-utils) \| [Upstream](https://www.linbit.com/drbd/) Ubuntu\|上游 |
| dlm             | [Ubuntu](https://launchpad.net/ubuntu/+source/dlm) \| [Upstream](https://pagure.io/dlm) Ubuntu\|上游 |
| gfs2-utils      | [Ubuntu](https://launchpad.net/ubuntu/+source/gfs2-utils) \| [Upstream](https://pagure.io/gfs2-utils) Ubuntu\|上游 |
| keepalived      | [Ubuntu](https://launchpad.net/ubuntu/+source/keepalived) \| [Upstream](https://www.keepalived.org/) Ubuntu\|上游 |

- **libqb** - Library which provides a set of high performance client-server  reusable features. It offers high performance logging, tracing, IPC and  poll. Its initial features were spun off the *Corosync* cluster communication suite to make them accessible for other projects.
  libqb -提供一组高性能客户端-服务器可重用特性的库。它提供高性能的日志记录、跟踪、IPC和轮询。其最初的功能是从Corosync群集通信套件中分离出来的，以便其他项目可以使用。
- **Kronosnet** - Kronosnet, often referred to as knet, is a network abstraction layer  designed for High Availability. Corosync uses Kronosnet to provide  multiple networks for its interconnect (replacing the old [Totem Redundant Ring Protocol](https://discourse.ubuntu.com/t/corosync-and-redundant-rings/11627)) and add support for some more features like interconnect network hot-plug.
  Kronosnet - Kronosnet，通常称为knet，是为高可用性设计的网络抽象层。Corosync使用Kronosnet为其互连提供多个网络（取代旧的Totem冗余环协议），并添加对互连网络热插拔等更多功能的支持。
- **Corosync** - or *Cluster Membership Layer*, provides reliable messaging, membership and quorum information about  the cluster. Currently, Pacemaker supports Corosync as this layer.
  Corosync -或群集成员关系层，提供有关群集的可靠消息传递、成员关系和仲裁信息。目前，Pacemaker支持将Corosync作为此层。
- **Pacemaker** - or *Cluster Resource Manager*, provides the brain that processes and reacts to events that occur in  the cluster. Events might be: nodes joining or leaving the cluster,  resource events caused by failures, maintenance, or scheduled  activities. To achieve the desired availability, Pacemaker may start and stop resources and fence nodes.
  Pacemaker -或群集资源管理器，提供处理群集中发生的事件并对其作出反应的大脑。事件可能是：节点加入或离开群集，由故障、维护或计划活动引起的资源事件。为了实现所需的可用性，Pacemaker可以启动和停止资源并对节点进行防护。
- **Resource Agents** - Scripts or operating system components that start, stop or monitor  resources, given a set of resource parameters. These provide a uniform  interface between pacemaker and the managed services.
  资源代理-在给定一组资源参数的情况下，启动、停止或监视资源的代理或操作系统组件。这些在起搏器和托管服务之间提供了统一的接口。
- **Fence Agents** - Scripts that execute node fencing actions, given a target and fence device parameters.
  围栏代理-在给定目标和围栏设备参数的情况下执行节点围栏操作的代理。
- **crmsh** - Advanced command-line interface for High-Availability cluster management in GNU/Linux.
  crmsh -GNU/Linux中用于高可用性集群管理的高级命令行界面。
- **pcs** - Pacemaker command line interface and GUI. It permits users to easily view, modify and create pacemaker based clusters. `pcs` also provides `pcsd`, which operates as a GUI and remote server for `pcs`. Together `pcs` and `pcsd` form the recommended configuration tool for use with pacemaker. *NOTE: It was added to the [main] repository in Ubuntu Lunar Lobster (23.10)*.
  pcs—Pacemaker命令行界面和GUI。它允许用户轻松查看、修改和创建基于起搏器的群集。 `pcs` 还提供了 `pcsd` ，它作为 `pcs` 的GUI和远程服务器运行。 `pcs` 和 `pcsd` 一起构成了与起搏器一起使用的推荐配置工具。注意：它被添加到Ubuntu Lunar Lobster（23.10）的[main]存储库中。
- **cluster-glue** - Reusable cluster components for Linux HA. This package contains node  fencing plugins, an error reporting utility, and other reusable cluster  components from the Linux HA project.
  cluster—glue—用于Linux HA的可重用集群组件。此软件包包含节点屏蔽插件、错误报告实用程序以及来自Linux HA项目的其他可重用群集组件。
- **DRBD** - Distributed Replicated Block Device, **DRBD**  is a [distributed replicated storage system](https://en.wikipedia.org/wiki/Distributed_Replicated_Block_Device) for the Linuxplatform. It is implemented as a kernel driver, several  userspace management applications, and some shell scripts. DRBD is  traditionally used in high availability (HA) clusters.
  DRBD—分布式复制块设备，DRBD是Linux平台上的分布式复制存储系统。它被实现为一个内核驱动程序、几个用户空间管理应用程序和一些shell脚本。DRBD传统上用于高可用性（HA）集群。
- **DLM** - A distributed lock manager (DLM) runs in every machine in a cluster,  with an identical copy of a cluster-wide lock database. In this way    DLM provides software applications which are distributed across a  cluster on multiple machines with a means to synchronize their accesses  to shared resources.
  分布式锁管理器（DLM）运行在集群中的每台机器上，具有集群范围的锁数据库的相同副本。通过这种方式，DLM为跨集群分布在多台机器上的软件应用程序提供了一种同步它们对共享资源的访问的方法。
- **gfs2-utils** - Global File System 2 - filesystem tools. The Global File System  allows a cluster of machines to concurrently access shared storage  hardware like SANs or iSCSI and network block devices.
  gfs 2-utils -全局文件系统2 -文件系统工具。全局文件系统允许一个机器集群并发访问共享存储硬件，如SAN或iSCSI和网络块设备。
- **Keepalived** - Keepalived provides simple and robust facilities for loadbalancing  and high-availability to Linux system and Linux based infrastructures.  Loadbalancing framework relies on well-known and widely used [Linux Virtual Server (IPVS)](http://www.linux-vs.org/) kernel module providing Layer4 loadbalancing. Keepalived implements a  set of checkers to dynamically and adaptively maintain and manage  loadbalanced server pool according their health. On the other hand  high-availability is achieved by [VRRP](http://datatracker.ietf.org/wg/vrrp/) protocol.
  Keepalived -  Keepalived为Linux系统和基于Linux的基础架构提供简单而强大的负载平衡和高可用性工具。负载平衡框架依赖于众所周知的和广泛使用的Linux虚拟服务器（IPVS）内核模块提供第4层负载平衡。Keepalived实现了一组检查器，以根据其健康状况动态和自适应地维护和管理负载平衡的服务器池。另一方面，高可用性是通过VRRP协议来实现的。

### Ubuntu HA Community Packages Ubuntu HA社区包 

Packages in this list are supported just like any other package available in  **[universe] repository**  would be.
此列表中的包与[universe] repository中可用的任何其他包一样受支持。

| Package          | URL                                                          |
| ---------------- | ------------------------------------------------------------ |
| pcs*             | [Ubuntu](https://launchpad.net/ubuntu/+source/libqb) \| [Upstream](https://github.com/ClusterLabs/pcs) Ubuntu\|上游 |
| csync2           | [Ubuntu](https://launchpad.net/ubuntu/+source/csync2) \| [Upstream](https://github.com/LINBIT/csync2) Ubuntu\|上游 |
| corosync-qdevice | [Ubuntu](https://launchpad.net/ubuntu/+source/corosync-qdevice) \| [Upstream](https://github.com/corosync/corosync-qdevice) Ubuntu\|上游 |
| fence-virt       | [Ubuntu](https://launchpad.net/ubuntu/+source/fence-virt) \| [Upstream](https://github.com/ClusterLabs/fence-virt) Ubuntu\|上游 |
| sbd              | [Ubuntu](https://launchpad.net/ubuntu/+source/sbd) \| [Upstream](https://github.com/ClusterLabs/sbd) Ubuntu\|上游 |
| booth            | [Ubuntu](https://launchpad.net/ubuntu/+source/booth) \| [Upstream](https://github.com/ClusterLabs/booth) Ubuntu\|上游 |

- **Corosync-Qdevice** - Its primary use is for even-node clusters, operates at corosync  (quorum) layer. Corosync-Qdevice is an independent arbiter for solving  split-brain situations. (qdevice-net supports multiple algorithms).
  Corosync-Qdevice -主要用于偶数节点群集，在corosync（quorum）层运行。Corosync-Qdevice是解决裂脑情况的独立仲裁器。（qdevice-net支持多种算法）。
- **SBD** - A Fencing Block Device can be particularly useful in environments  where traditional fencing mechanisms are not possible. SBD integrates  with Pacemaker, a watchdog device and shared storage to arrange for  nodes to reliably self-terminate when  fencing is required.
  SBD -一个围栏块设备可以特别有用的环境中，传统的围栏机制是不可能的。SBD与Pacemaker、看门狗设备和共享存储集成，以安排节点在需要屏蔽时可靠地自终止。

> Note: **pcs** was added to the [main] repository in Ubuntu Lunar Lobster (23.04).
> 注意：pcs被添加到Ubuntu Lunar Lobster（23.04）的[main]存储库中。

### Ubuntu HA Deprecated Packages Ubuntu HA弃用的软件包 

Packages in this list are  **only supported by the upstream community** . All bugs opened against these agents will be forwarded to upstream IF makes sense (affected version is close to upstream).
此列表中的软件包仅受上游社区支持。所有针对这些代理打开的错误将被转发到上游（如果有意义）（受影响的版本接近上游）。

| Package     | URL                                                          |
| ----------- | ------------------------------------------------------------ |
| ocfs2-tools | [Ubuntu](https://launchpad.net/ubuntu/+source/ocfs2-tools) \| [Upstream](https://github.com/markfasheh/ocfs2-tools) Ubuntu\|上游 |

### Ubuntu HA Related Packages  Ubuntu HA相关软件包 

Packages in this list aren’t necessarily **HA** related packages, but they have a very important role in High  Availability Clusters and are supported like any other package provide  by the **[main]** repository.
此列表中的软件包不一定是HA相关的软件包，但它们在High Availability Clusters中具有非常重要的作用，并且与[main]存储库提供的任何其他软件包一样受到支持。

| Package                                 | URL                                                          |
| --------------------------------------- | ------------------------------------------------------------ |
| multipath-tools                         | [Ubuntu](https://launchpad.net/ubuntu/+source/multipath-tools) \| [Upstream](https://github.com/opensvc/multipath-tools) Ubuntu\|上游 |
| open-iscsi                              | [Ubuntu](https://launchpad.net/ubuntu/+source/open-iscsi) \| [Upstream](https://github.com/open-iscsi/open-iscsi) Ubuntu\|上游 |
| sg3-utils                               | [Ubuntu](https://launchpad.net/ubuntu/+source/sg3-utils) \| [Upstream](http://sg.danny.cz/sg/sg3_utils.html) Ubuntu\|上游 |
| tgt OR targetcli-fb* tgt或targetcli-fb* | [Ubuntu](https://launchpad.net/ubuntu/+source/tgt) \| [Upstream](https://github.com/fujita/tgt) Ubuntu\|上游 |
| lvm2                                    | [Ubuntu](https://launchpad.net/ubuntu/+source/lvm2) \| [Upstream](https://sourceware.org/lvm2/) Ubuntu\|上游 |

- LVM2

   in a Shared-Storage Cluster Scenario:

  
  共享存储群集方案中的LVM 2：

  CLVM

   \- supported before 

  Ubuntu 20.04

  
  CLVM -Ubuntu 20.04之前支持

  A distributed lock manager (DLM) is used to broker concurrent LVM  metadata accesses. Whenever a cluster node needs to modify the LVM  metadata, it must secure permission from its local  

  ```
  clvmd
  ```

   , which is in constant contact with other  

  ```
  clvmd
  ```

    daemons in the cluster and can communicate a desire to get a lock on a particular set of objects.

  
   分布式锁管理器（DLM）用于代理并发的LVM元数据访问。每当集群节点需要修改LVM元数据时，它必须从其本地 `clvmd` 获得权限，该本地 `clvmd` 与集群中的其他 `clvmd` 守护进程保持联系，并且可以传达获得特定对象集上的锁的期望。

  [lvmlockd](http://manpages.ubuntu.com/manpages/focal/man8/lvmlockd.8.html)

   \- supported after 

  Ubuntu 20.04

  
   lvmlockd -Ubuntu 20.04之后受支持

  As of 2017, a stable LVM component that is designed to replace  

  ```
  clvmd
  ```

    by making the locking of LVM objects transparent to the rest of LVM, without relying on a distributed lock manager.

  
   截至2017年，一个稳定的LVM组件，旨在通过使LVM对象的锁定对LVM的其余部分透明来取代 `clvmd` ，而不依赖于分布式锁管理器。

  The lvmlockd benefits over clvm are:

  
   lvmlockd相对于clvm的优势是：

  - lvmlockd supports two cluster locking plugins: DLM and SANLOCK. SANLOCK plugin  can supports up to ~2000 nodes that benefits LVM usage in big  virtualization / storage cluster, while DLM plugin fits HA cluster.
    lvmlockd支持两个集群锁定插件：DLM和SANLOCK。SAN插件可以支持多达2000个节点，有利于大型虚拟化/存储集群中的LVM使用，而DLM插件适合HA集群。 
  - lvmlockd has better design than clvmd. clvmd is command-line level based locking system, which means the whole LVM software will get hang if any LVM  command gets dead-locking issue.
    lvmlockd的设计比clvmd好。clvmd是基于命令行级别的锁定系统，这意味着如果任何一个LVM命令出现死锁问题，整个LVM软件都会挂起。 
  - lvmlockd can work with lvmetad.
    lvmlockd可以与lvmetad一起使用。 

> Note: **targetcli-fb (Linux LIO)** will likely replace **tgt** in future Ubuntu versions.
> 注意：targetcli-fb（Linux LIO）可能会在未来的Ubuntu版本中取代tgt。

## Upstream Documentation 上游文件 

The server guide does not have the intent to document every existing option for all the HA related softwares described in this page, but to  document recommended scenarios for Ubuntu HA Clusters. You will find  more complete documentation upstream at:
服务器指南并不打算记录本页面中描述的所有HA相关软件的每个现有选项，而是记录Ubuntu HA集群的推荐方案。您可以在上游找到更完整的文档： 

- ClusterLabs

   公司简介 

  - [Clusters From Scratch 从零开始的集群](https://clusterlabs.org/pacemaker/doc/en-US/Pacemaker/2.0/html-single/Clusters_from_Scratch/index.html)
  - [Managing Pacemaker Clusters
     管理起搏器群集](https://clusterlabs.org/pacemaker/doc/en-US/Pacemaker/2.0/html-single/Pacemaker_Administration/index.html)
  - [Pacemaker Configuration Explained
     起搏器配置说明](https://clusterlabs.org/pacemaker/doc/en-US/Pacemaker/2.0/html-single/Pacemaker_Explained/index.html)
  - [Pacemaker Remote - Scaling HA Clusters
     Pacemaker Remote -扩展HA群集](https://clusterlabs.org/pacemaker/doc/en-US/Pacemaker/2.0/html-single/Pacemaker_Remote/index.html)

- Other

   其他 

  - [Ubuntu Bionic HA in Shared Disk Environments (Azure)
     共享磁盘环境中的Ubuntu Bionic HA（Azure）](https://discourse.ubuntu.com/t/ubuntu-high-availability-corosync-pacemaker-shared-disk-environments/14874)

> A very special thanks, and all the credits, to [ClusterLabs Project](https://clusterlabs.org/) for all that detailed documentation.
> 非常特别的感谢，以及所有的学分，对所有详细的文档，QuerterLabs项目。

------



# TuneD 突尼斯 

[TuneD](https://tuned-project.org/)*1 is a service used to tune your system and optimise the performance under certain workloads. At the core of TuneD are **profiles**, which tune your system for different use cases. TuneD is distributed  with a number of predefined profiles for use cases such as:
 TuneD *1 是一项服务，用于调整您的系统并优化某些工作负载下的性能。TuneD的核心是配置文件，它针对不同的用例调整您的系统。TuneD与许多预定义的配置文件一起分发，用于用例，例如：

- High throughput 高通量 
- Low latency 低延迟 
- Saving power 节省功率 

It is possible to modify the rules defined for each profile and customise  how to tune a particular device. When you switch to another profile or  deactivate TuneD, all changes made to the system settings by the  previous profile revert back to their original state.
可以修改为每个配置文件定义的规则，并自定义如何调整特定设备。当您切换到另一个配置文件或停用TuneD时，以前的配置文件对系统设置所做的所有更改都将恢复到其原始状态。 

You can also configure TuneD to dynamically react to changes in device  usage and adjust settings to improve the performance of active devices  and reduce the power consumption of inactive devices.
您还可以将TuneD配置为动态响应设备使用情况的变化，并调整设置以提高活动设备的性能并降低非活动设备的功耗。 

Almost all tunable parameters can be good for one and bad for another type of  workload or environment. Not even the goal of tuning is the same for  everyone; do you want to improve latency, throughput, thermal or  work-per-power? The system defaults generally aim for a good compromise  on all of these, no matter what you will do with your system. The same  is true for the TuneD profiles - they are only suggestions and starting  points for a few named workload categories that allow you to react  dynamically. But those can’t be perfect either - the more you know about your workload, your system and what you want to achieve with your  tuning, the more you’ll be able to improve it to suit your needs.
几乎所有可调参数都可能对一种类型的工作负载或环境有利，而对另一种类型的工作负载或环境不利。甚至每个人的调优目标也不相同;您是想提高延迟、吞吐量、散热还是功耗比？系统默认值通常旨在对所有这些进行良好的折衷，无论您将如何处理系统。TuneD配置文件也是如此-它们只是一些命名工作负载类别的建议和起点，允许您动态响应。但是这些也不可能是完美的--您越了解您的工作负载、您的系统以及您希望通过调优实现的目标，您就越能够改进它以满足您的需求。 

## Static vs. dynamic tuning 静态调整与动态调整 

TuneD can perform two types of tuning: **static** and **dynamic**.
TuneD可以执行两种类型的调优：静态和动态。

- Static tuning mainly consists of applying predefined `sysctl` and `sysfs` settings and the one-shot activation of several configuration tools such as `ethtool`.
  静态调优主要包括应用预定义的 `sysctl` 和 `sysfs` 设置，以及一次性激活多个配置工具，如 `ethtool` 。
- In dynamic tuning, it watches how various system components are used  throughout the uptime of your system. TuneD then adjusts the system  settings dynamically based on that monitoring information. For example,  the hard drive is used heavily during startup and login, but is barely  used later when the user is mainly working with applications (e.g. web  browsers or email clients). Similarly, the CPU and network devices are  used differently at different times. TuneD monitors the activity of  these components and reacts to the changes in their use.
  在动态调优中，它观察各种系统组件在系统的整个过程中是如何使用的。TuneD然后根据该监控信息动态调整系统设置。例如，在启动和登录期间大量使用硬盘驱动器，但当用户主要使用应用程序（例如Web浏览器或电子邮件客户端）时，几乎不使用。同样，CPU和网络设备在不同时间的使用也不同。TuneD监控这些组件的活动，并对它们的使用变化做出反应。 

By default, dynamic tuning is enabled. To disable it, edit the `/etc/tuned/tuned-main.conf` file and change the `dynamic_tuning` option to `0`. TuneD then periodically analyses system statistics and uses them to  update your system tuning settings. To configure the time interval in  seconds between these updates, use the `update_interval` option. After any change in this configuration file, the systemd service needs to be restarted.
默认情况下，启用动态优化。要禁用它，请编辑 `/etc/tuned/tuned-main.conf` 文件并将 `dynamic_tuning` 选项更改为 `0` 。然后TuneD会定期分析系统统计信息，并使用它们来更新系统优化设置。要配置这些更新之间的时间间隔（以秒为单位），请使用 `update_interval` 选项。在此配置文件中进行任何更改后，需要重新启动systemd服务。

## Profiles 配置文件 

TuneD works with profiles, which are configuration files listing the tuning  plugins and their options. Many predefined profiles are already shipped  with the TuneD package, you can see them in `/usr/lib/tuned`. After installing the TuneD package, one can also use the `tuned-adm list` command to get a brief summary of all of the available profiles.
TuneD与配置文件一起工作，配置文件是列出调优插件及其选项的配置文件。许多预定义的配置文件已经与TuneD包一起提供，您可以在 `/usr/lib/tuned` 中看到它们。安装TuneD包后，还可以使用 `tuned-adm list` 命令获取所有可用配置文件的简要摘要。

Once the package is installed in a system, a profile is activated by default depending on the environment. These are the default profiles for each  type of environment:
在系统中安装软件包后，根据环境的不同，默认情况下会激活配置文件。以下是每种环境类型的默认配置文件： 

| Environment             | Default profile 默认配置文件 |
| ----------------------- | ---------------------------- |
| Compute nodes 计算节点  | `throughput-performance`     |
| Virtual Machines 虚拟机 | `virtual-guest`              |
| Containers              | `default`                    |
| Other cases             | `balanced`                   |

### Available profiles 可用配置文件 

The list of available profiles can be found using the following command:
可以使用以下命令找到可用配置文件的列表： 

```auto
root@tuned:~# tuned-adm list
Available profiles:
[...]
```

You can also check which profile is enabled:
您还可以检查启用了哪个配置文件： 

```console
root@tuned:~# tuned-adm active
Current active profile: virtual-guest
```

You can see the recommended profile:
你可以看到推荐的配置文件： 

```console
root@tuned:~# tuned-adm recommend
virtual-guest
```

And you can switch to another profile:
您可以切换到另一个配置文件： 

```console
root@tuned:~# tuned-adm profile default
root@tuned:~# tuned-adm active
Current active profile: default
```

### Customising a profile 自定义配置文件 

For some specific workloads, the predefined profiles might not be enough  and you may want to customise your own profile. In order to do that, you should follow these steps:
对于某些特定的工作负载，预定义的配置文件可能不够，您可能希望自定义自己的配置文件。为了做到这一点，你应该遵循这些步骤： 

- Inside `/etc/tuned`, create a directory with the name of your new profile.
  在 `/etc/tuned` 中，用新配置文件的名称创建一个目录。
- Inside the newly created directory, create a file called `tuned.conf`.
  在新创建的目录中，创建一个名为 `tuned.conf` 的文件。
- Write your custom configuration in the `tuned.conf` file.
  在 `tuned.conf` 文件中写入您的自定义配置。

After that, the new profile will be visible by TuneD via the `tuned-adm list` command. This is a simple example of a customised profile (it could be created in `/etc/tuned/custom-profile/tuned.conf`):
之后，TuneD将通过 `tuned-adm list` 命令看到新的配置文件。这是一个自定义配置文件的简单示例（可以在 `/etc/tuned/custom-profile/tuned.conf` 中创建）：

```plaintext
[main]
include=postgresql

[cpu]
load_threshold=0.5
latency_low=10
latency_high=10000
```

In the `[main]` section, the `include` keyword can be used to include any other predefined profile (in this example we are including the `postgresql` one).
在 `[main]` 部分， `include` 关键字可以用来包含任何其他预定义的配置文件（在本例中，我们包含 `postgresql` ）。

After the `[main]` section, the list of plugins (ways of tuning your system) can be  introduced, with all the options (here, there is just one plugin called `cpu` being used). For more information about the syntax and the list of plugins and their options, please refer to the [upstream documentation](https://github.com/redhat-performance/tuned/tree/master/doc/manual/).
在 `[main]` 部分之后，可以介绍插件列表（调优系统的方法），以及所有选项（这里，只使用了一个名为 `cpu` 的插件）。有关语法和插件列表及其选项的更多信息，请参阅上游文档。

## An example profile: hpc-compute 配置文件示例：hpc-compute 

Let’s take look at the predefined `hpc-compute` profile in more detail as an example. You can find the configuration of this profile in `/usr/lib/tuned/hpc-compute/tuned.conf`:
让我们以预定义的 `hpc-compute` 配置文件为例进行详细介绍。您可以在 `/usr/lib/tuned/hpc-compute/tuned.conf` 中找到此配置文件的配置：

```plaintext
\#
\# tuned configuration
\#

[main]
summary=Optimize for HPC compute workloads
description=Configures virtual memory, CPU governors, and network settings for HPC compute workloads.
include=latency-performance

[vm]
\# Most HPC application can take advantage of hugepages. Force them to on.
transparent_hugepages=always

[disk]
\# Increase the readahead value to support large, contiguous, files.
readahead=>4096

[sysctl]
\# Keep a reasonable amount of memory free to support large mem requests
vm.min_free_kbytes=135168

\# Most HPC applications are NUMA aware. Enabling zone reclaim ensures
\# memory is reclaimed and reallocated from local pages. Disabling
\# automatic NUMA balancing prevents unwanted memory unmapping.
vm.zone_reclaim_mode=1
kernel.numa_balancing=0

\# Busy polling helps reduce latency in the network receive path
\# by allowing socket layer code to poll the receive queue of a
\# network device, and disabling network interrupts.
\# busy_read value greater than 0 enables busy polling. Recommended
\# net.core.busy_read value is 50.
\# busy_poll value greater than 0 enables polling globally.
\# Recommended net.core.busy_poll value is 50
net.core.busy_read=50
net.core.busy_poll=50

\# TCP fast open reduces network latency by enabling data exchange
\# during the sender's initial TCP SYN. The value 3 enables fast open
\# on client and server connections.
net.ipv4.tcp_fastopen=3
```

The `[main]` section contains some metadata about this profile, a summary and  description, and whether it includes other profiles. In this case,  another profile *is* included; the `latency-performance` profile.
 `[main]` 部分包含有关此配置文件的一些元数据、摘要和描述，以及它是否包含其他配置文件。在这种情况下，包括另一个配置文件; `latency-performance` 配置文件。

The sections that follow `[main]` represent the configuration of tuning plugins.
 `[main]` 后面的部分表示调优插件的配置。

- The first one is the `vm` plugin, which is used to always make use of huge pages (useful in this HPC scenario).
  第一个是 `vm` 插件，用于始终使用巨大的页面（在此HPC场景中很有用）。
- The second plugin used is `disk`, which is used to set the `readahead` value to at least `4096`.
  使用的第二个插件是 `disk` ，用于将 `readahead` 值设置为至少 `4096` 。
- Finally, the `sysctl` plugin is configured to set several variables in `sysfs` (the comments in the example explain the rationale behind each change).
  最后， `sysctl` 插件被配置为在 `sysfs` 中设置几个变量（示例中的注释解释了每个更改背后的原理）。

The content of this profile can be overwritten if needed, by creating the file `/etc/tuned/hpc-compute/tuned.conf` with the desired content. The content in `/etc/tuned` always takes precedence over `/usr/lib/tuned`. One can also extend this profile by creating a custom profile and including `hpc-compute`.
如果需要，可以通过使用所需内容创建文件 `/etc/tuned/hpc-compute/tuned.conf` 来覆盖此配置文件的内容。 `/etc/tuned` 中的内容始终优先于 `/usr/lib/tuned` 。也可以通过创建自定义配置文件并包含 `hpc-compute` 来扩展此配置文件。

## Known issue in Ubuntu Ubuntu中的已知问题 

There is a known issue that a user should be aware of when using TuneD in Ubuntu:
在Ubuntu中使用TuneD时，用户应该注意一个已知的问题： 

- Any predefined or customised profile making use of the **scheduler** and the **irqbalance** tuning plugins will not work, because those two plugins depend on the `perf` Python module which is not provided by Ubuntu. There is a request to provide the needed Python module in [LP: #2051560](https://bugs.launchpad.net/ubuntu/+source/linux/+bug/2051560).
  任何预定义或自定义的配置文件使用调度器和irqbalance调优插件将无法工作，因为这两个插件依赖于Ubuntu不提供的 `perf` Python模块。有一个请求，要求在LP中提供所需的Python模块：#2051560。

## *1 This is a universe package  *1 这是一个宇宙包

Ubuntu ships this software as part of its [universe repository](https://canonical-ubuntu-pro-client.readthedocs-hosted.com/en/latest/explanations/about_esm/#what-are-main-and-universe), which is maintained by volunteers from the Ubuntu community. Canonical also offers [Ubuntu Pro](https://ubuntu.com/pro) – a free-for-personal-use subscription that provides a 10 year [security maintenance commitment](https://ubuntu.com/security/esm).
Ubuntu将此软件作为其universe存储库的一部分发布，该存储库由Ubuntu社区的志愿者维护。Canonical还提供Ubuntu Pro -一个免费的个人使用订阅，提供10年的安全维护承诺。

## Further reading 进一步阅读 

- [TuneD website TuneD网站](https://tuned-project.org/)
- [tuned-adm manpage tuned-adm手册页](https://manpages.ubuntu.com/manpages/noble/en/man8/tuned-adm.8.html)
- [TuneD profiles manpage TuneD profiles手册页](https://manpages.ubuntu.com/manpages/noble/en/man7/tuned-profiles.7.html)
- [TuneD daemon manpage TuneD守护程序手册页](https://manpages.ubuntu.com/manpages/noble/en/man8/tuned.8.html)
- [TuneD configuration manpage
   TuneD配置手册页](https://manpages.ubuntu.com/manpages/noble/en/man5/tuned.conf.5.html)

------

​                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      [                   Previous 先前                    Web servers: About Squid proxy servers
Web服务器：关于Squid代理服务器                  ](https://ubuntu.com/server/docs/about-squid-proxy-servers)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             [                   Next 下                    High Availability: Pacemaker resource ](https://ubuntu.com/server/docs/pacemaker-resource-agents)

# Pacemaker resource agents Pacemaker资源代理 

From the ClusterLabs definition:
根据QuestionerLabs定义： 

> Resource agents are the abstraction that allows Pacemaker to manage services it  knows nothing about. They contain the logic for what to do when the  cluster wishes to start, stop or check the health of a service. This  particular set of agents conform to the Open Cluster Framework (OCF)  specification.
> 资源代理是允许Pacemaker管理其一无所知的服务的抽象。它们包含当集群希望启动、停止或检查服务的健康状况时要做什么的逻辑。这组特定的代理符合开放集群框架（OCF）规范。 

Currently, the `resource-agents` binary package has been split into two: `resource-agents-base` and `resource-agents-extra`. The `resource-agents-base` binary package contains a set of curated agents which the Ubuntu Server team continuously runs tests on to make sure everything is working as  expected. All the other agents previously in the `resource-agents` binary package are now found in the `resource-agents-extra` package.
目前， `resource-agents` 二进制包已被分成两个： `resource-agents-base` 和 `resource-agents-extra` 。 `resource-agents-base` 二进制包包含一组策划代理，Ubuntu Server团队不断对其进行测试，以确保一切都按预期工作。以前在 `resource-agents` 二进制包中的所有其他代理现在都可以在 `resource-agents-extra` 包中找到。

The `resource-agents-base` binary package contains the following agents in the latest Ubuntu release:
在最新的Ubuntu版本中， `resource-agents-base` 二进制包包含以下代理：

- `IPaddr2`
- `iscsi`
- `iSCSILogicalUnit`
- `iSCSITarget`
- `LVM-activate`
- `systemd`

All of these agents are in `main` and are fully supported.
所有这些代理都在 `main` 中，并且完全受支持。

All other agents are in `resource-agents-extra` and while most of them are supported by upstream, they are not curated  by the Ubuntu Server team. The set of resource agents that are not  maintained by upstream is listed in `/usr/share/doc/resource-agents-extra/DEPRECATED_AGENTS`, the use of those agents is discouraged.
所有其他代理都在 `resource-agents-extra` 中，虽然它们中的大多数都由上游支持，但它们不是由Ubuntu Server团队策划的。 `/usr/share/doc/resource-agents-extra/DEPRECATED_AGENTS` 中列出了不由上游维护的资源代理集，不鼓励使用这些代理。

For the resource agents provided by `resource-agents-base`, we will briefly describe how to use them.
对于 `resource-agents-base` 提供的资源代理，我们将简要介绍如何使用它们。

> **Note**: 注意：
>  There are two well known tools used to manage fence agents, they are `crmsh` and `pcs`. Here we will present examples with both, since `crmsh` is the recommended and supported tool until Ubuntu 22.10 Kinetic Kudu, and `pcs` is the recommended and supported tool from Ubuntu 23.04 Lunar Lobster onwards. For more information on how to migrate from `crmsh` to `pcs` please [refer to this migration guide](https://ubuntu.com/server/docs/migrate-from-crmsh-to-pcs).
>  有两个众所周知的工具用于管理围栏代理，它们是 `crmsh` 和 `pcs` 。在这里，我们将展示这两个例子，因为 `crmsh` 是Ubuntu 22.10 Kinetic Kudu之前推荐和支持的工具，而 `pcs` 是Ubuntu 23.04 Lunar Lobster之后推荐和支持的工具。有关如何从 `crmsh` 迁移到 `pcs` 的更多信息，请参阅此迁移指南。

## IPaddr2 ipaddr 2的 

From its manpage: 从它的manpage： 

> This Linux-specific resource manages IP alias IP addresses. It can add an IP alias, or remove one. In addition, it can implement Cluster Alias IP  functionality if invoked as a clone resource.
> 此Linux特定资源管理IP别名IP地址。它可以添加或删除IP别名。此外，如果作为克隆资源调用，它还可以实现群集VOIP功能。 

One could configure a `IPaddr2` resource with the following command:
可以使用以下命令配置 `IPaddr2` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME ocf:heartbeat:IPaddr2 \
            ip=$IP_ADDRESS \
            cidr_netmask=$NET_MASK \
            op monitor interval=30s
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs resource create $RESOURCE_NAME ocf:heartbeat:IPaddr2 \
            ip=$IP_ADDRESS \
            cidr_netmask=$NET_MASK \
            op monitor interval=30s
```

This is one way to set up `IPaddr2`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/man7/ocf_heartbeat_IPaddr2.7.html).
这是设置 `IPaddr2` 的一种方法，有关更多信息，请参阅其手册页。

## iscsi

From its manpage: 从它的manpage： 

> Manages a local iSCSI initiator and its connections to iSCSI targets.
> 管理本地iSCSI启动器及其与iSCSI目标的连接。 

Once the iSCSI target is ready to accept connections from the initiator(s), with all the appropriate permissions, the `iscsi` resource can be configured with the following command:
一旦iSCSI目标准备好接受来自启动器的连接，并具有所有适当的权限，就可以使用以下命令配置 `iscsi` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME ocf:heartbeat:iscsi \
          target=$TARGET \
          portal=$PORTAL
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs resource create $RESOURCE_NAME ocf:heartbeat:iscsi \
          target=$TARGET \
          portal=$PORTAL
```

Where `$TARGET` is the iSCSI Qualified Name (IQN) of the iSCSI target and `$PORTAL` its address, which can be, for instance, formed by the IP address and port number used by the target daemon.
其中 `$TARGET` 是iSCSI目标的iSCSI限定名称（IQN）， `$PORTAL` 是其地址，例如，可以由目标守护程序使用的IP地址和端口号形成。

This is one way to set up `iscsi`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/en/man7/ocf_heartbeat_iscsi.7.html).
这是设置 `iscsi` 的一种方法，有关更多信息，请参阅其手册页。

## iSCSILogicalUnit iSCSI逻辑单元 

From its manpage: 从它的manpage： 

> Manages iSCSI Logical Unit. An iSCSI Logical unit is a subdivision of an SCSI  Target, exported via a daemon that speaks the iSCSI protocol.
> 管理iSCSI逻辑单元。iSCSI逻辑单元是SCSI目标的一个细分，通过使用iSCSI协议的守护程序导出。 

This agent is usually used alongside with `iSCSITarget` to manage the target itself and its Logical Units. The supported implementation of iSCSI targets is using `targetcli-fb`, due to that, make sure to use `lio-t` as the implementation type. Considering one has an iSCSI target in place, the `iSCSILogicalUnit` resource could be configured with the following command:
此代理通常与 `iSCSITarget` 一起使用，以管理目标本身及其逻辑单元。支持的iSCSI目标实现使用 `targetcli-fb` ，因此，请确保使用 `lio-t` 作为实现类型。考虑到已经有iSCSI目标，可以使用以下命令配置 `iSCSILogicalUnit` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME ocf:heartbeat:iSCSILogicalUnit \
          implementation=lio-t \
          target_iqn=$IQN_TARGET \
          path=$DEVICE \
          lun=$LUN
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs resource create $RESOURCE_NAME ocf:heartbeat:iSCSILogicalUnit \
          implementation=lio-t \
          target_iqn=$IQN_TARGET \
          path=$DEVICE \
          lun=$LUN
```

Where implementation is set to `lio-t` as mentioned before, `$IQN_TARGET` is the iSCSI Qualified Name (IQN) that this Logical Unit belongs to, `$DEVICE` is the path to the exposed block device, and `$LUN` is the number representing the Logical Unit which will be exposed to initiators.
如前所述，如果将implementation设置为 `lio-t` ，则 `$IQN_TARGET` 是此逻辑单元所属的iSCSI限定名称（IQN）， `$DEVICE` 是指向已公开数据块设备的路径， `$LUN` 是表示将向启动器公开的逻辑单元的编号。

This is one way to set up `iSCSILogicalUnit`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/man7/ocf_heartbeat_iSCSILogicalUnit.7.html).
这是设置 `iSCSILogicalUnit` 的一种方法，有关更多信息，请参阅其手册页。

## iSCSITarget iSCSI目标 

From its manpage: 从它的manpage： 

> Manages iSCSI targets. An iSCSI target is a collection of SCSI Logical Units  (LUs) exported via a daemon that speaks the iSCSI protocol.
> 管理iSCSI目标。iSCSI目标是通过使用iSCSI协议的守护程序导出的SCSI逻辑单元（LU）的集合。 

This agent is usually used alongside with `iSCSILogicalUnit` to manage the target itself and its Logical Units. The supported implementation of iSCSI targets is using `targetcli-fb`, due to that, make sure to use `lio-t` as the implementation type. With `targetcli-fb` installed on the system, the `iSCSITarget` resource can be configured with the following command:
此代理通常与 `iSCSILogicalUnit` 一起使用，以管理目标本身及其逻辑单元。支持的iSCSI目标实现使用 `targetcli-fb` ，因此，请确保使用 `lio-t` 作为实现类型。在系统上安装了 `targetcli-fb` 后，可以使用以下命令配置 `iSCSITarget` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME ocf:heartbeat:iSCSITarget \
          implementation=lio-t \
          iqn=$IQN_TARGET
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs resource create $RESOURCE_NAME ocf:heartbeat:iSCSITarget \
          implementation=lio-t \
          iqn=$IQN_TARGET
```

Where implementation is set to `lio-t` as mentioned before and `$IQN_TARGET` is the IQN of the target.
其中，如前所述，实现设置为 `lio-t` ， `$IQN_TARGET` 是目标的IQN。

This is one way to set up `iSCSITarget`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/man7/ocf_heartbeat_iSCSITarget.7.html).
这是设置 `iSCSITarget` 的一种方法，有关更多信息，请参阅其手册页。

## LVM-activate

From its manpage: 从它的manpage： 

> This agent manages LVM activation/deactivation work for a given volume group.
> 此代理管理给定卷组的LVM激活/停用工作。 

If the LVM setup is ready to be activated and deactivated by this resource agent (make sure the `system_id_resource` is set to `uname` in `/etc/lvm/lvm.conf`), the `LVM-activate` resource can be configured with the following command:
如果LVM设置准备好由此资源代理激活和停用（确保 `system_id_resource` 在 `/etc/lvm/lvm.conf` 中设置为 `uname` ），则可以使用以下命令配置 `LVM-activate` 资源：

```bash
$ crm configure primitive $RESOURCE_NAME ocf:heartbeat:LVM-activate \
             vgname=$VOLUME_GROUP \
             vg_access_mode=system_id
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs resource create $RESOURCE_NAME ocf:heartbeat:LVM-activate \
             vgname=$VOLUME_GROUP \
             vg_access_mode=system_id
```

This is one way to set up `LVM-activate`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/en/man7/ocf_heartbeat_LVM-activate.7.html).
这是设置 `LVM-activate` 的一种方法，有关更多信息，请参阅其手册页。

## Systemd

There is also a way to manage systemd unit files via a resource agent. One  need to have the systemd unit file in place (already loaded by systemd)  and configure a resource using the following command:
还有一种通过资源代理管理systemd单元文件的方法。您需要准备好systemd单元文件（已经由systemd加载），并使用以下命令配置资源： 

```auto
$ crm configure primitive $RESOURCE_NAME systemd:$SERVICE_NAME
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs resource create $RESOURCE_NAME systemd:$SERVICE_NAME
```

The `$SERVICE_NAME` can be any service managed by a systemd unit file, and it needs to be available for the cluster nodes.
 `$SERVICE_NAME` 可以是由systemd单元文件管理的任何服务，并且它需要可用于群集节点。

## Further reading 进一步阅读 

- [ClusterLabs website QuarterLabs网站](http://www.clusterlabs.org/)
- [The OCF resource-agent developer’s guide
   OCF资源代理开发人员指南](https://github.com/ClusterLabs/resource-agents/blob/master/doc/dev-guides/ra-dev-guide.asc)

------

# Pacemaker fence agents 起搏器栅栏剂 

From the ClusterLabs definition:
根据QuestionerLabs定义： 

> A **fence agent** (or **fencing agent**) is a **stonith**-class resource agent.
> 隔离代理是stonith—class资源代理。
>
> The fence agent standard provides commands (such as `off` and `reboot`) that the cluster can use to fence nodes. As with other resource agent  classes, this allows a layer of abstraction so that Pacemaker doesn’t  need any knowledge about specific fencing technologies — that knowledge  is isolated in the agent.
> 围栏代理标准提供了群集可用于围栏节点的命令（如 `off` 和 `reboot` ）。与其他资源代理类一样，这允许一个抽象层，以便Pacemaker不需要任何有关特定屏蔽技术的知识—这些知识在代理中被隔离。

Currently, the `fence-agents` binary package has been split into two: `fence-agents-base` and `fence-agents-extra`. The `fence-agents-base` binary package contains a set of curated agents which the Ubuntu Server team continuously runs tests on to make sure everything is working as  expected. All the other agents previously in the `fence-agents` binary package are now moved to the `fence-agents-extra`.
目前， `fence-agents` 二进制包已被分成两个： `fence-agents-base` 和 `fence-agents-extra` 。 `fence-agents-base` 二进制包包含一组精心策划的代理，Ubuntu Server团队不断对其进行测试，以确保一切都按预期工作。以前在 `fence-agents` 二进制包中的所有其他代理现在都移动到 `fence-agents-extra` 。

The `fence-agents-base` binary package contains the following agents in the latest Ubuntu release:
在最新的Ubuntu版本中， `fence-agents-base` 二进制包包含以下代理：

- ```
  fence_ipmilan
  ```

  - `fence_idrac`
  - `fence_ilo3`
  - `fence_ilo4`
  - `fence_ilo5`
  - `fence_imm`
  - `fence_ipmilanplus`

- `fence_mpath`

- `fence_sbd`

- `fence_scsi`

- `fence_virsh`

All of these agents are in `main` and are fully supported. All other agents, in `fence-agents-extra`, are supported by upstream but are not curated by the Ubuntu Server team.
所有这些代理都在 `main` 中，并且完全受支持。 `fence-agents-extra` 中的所有其他代理都由上游支持，但不由Ubuntu Server团队管理。

For the fence agents provided by `fence-agents-base`, we will briefly describe how to use them.
对于 `fence-agents-base` 提供的围栏代理，我们将简要介绍如何使用它们。

> **Note**: 注意：
>  There are two well known tools used to manage fence agents, they are `crmsh` and `pcs`. Here we present examples with both, since `crmsh` is the recommended and supported tool until Ubuntu 22.10 Kinetic Kudu, and `pcs` is the recommended and supported tool from Ubuntu 23.04 Lunar Lobster onwards. For more information on how to migrate from `crmsh` to `pcs` [refer to our migration guide](https://ubuntu.com/server/docs/migrate-from-crmsh-to-pcs).
>  有两个众所周知的工具用于管理围栏代理，它们是 `crmsh` 和 `pcs` 。在这里，我们展示了这两个例子，因为 `crmsh` 是Ubuntu 22.10 Kinetic Kudu之前推荐和支持的工具，而 `pcs` 是Ubuntu 23.04 Lunar Lobster之后推荐和支持的工具。有关如何从 `crmsh` 迁移到 `pcs` 的更多信息，请参阅我们的迁移指南。

## fence_ipmilan

The content of this section is also applicable to the following fence agents: `fence_idrac`, `fence_ilo3`, `fence_ilo4`, `fence_ilo5`, `fence_imm`, and `fence_ipmilanplus`. All of them are symlinks to `fence_ipmilan`.
本节的内容也适用于以下围栏代理： `fence_idrac` 、 `fence_ilo3` 、 `fence_ilo4` 、 `fence_ilo5` 、 `fence_imm` 和 `fence_ipmilanplus` 。所有这些都是符号链接到 `fence_ipmilan` 。

From its manpage: 从它的manpage： 

> fence_ipmilan is an I/O Fencing agent which can be used with machines controlled by IPMI. This agent calls support software `ipmitool`. WARNING! This fence agent might report success before the node is powered off. You should use `-m/method onoff` if your fence device works correctly with that option.
> fence_ipmilan是一个I/O Fencing代理，可用于由IPMI控制的机器。此代理调用支持软件 `ipmitool` 。警告！警告！此栅栏代理可能会在节点关闭之前报告成功。如果您的围栏设备使用该选项可以正常工作，则应使用 `-m/method onoff` 。

In a system which supports IPMI and with `ipmitool` installed, a `fence_ipmilan` resource can be configured with the following command:
在支持IPMI并安装了 `ipmitool` 的系统中，可以使用以下命令配置 `fence_ipmilan` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME stonith:fence_ipmilan \
            ip=$IP \
            ipport=$PORT \
            username=$USER \
            password=$PASSWD \
            lanplus=1 \
            action=$ACTION
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs stonith create $RESOURCE_NAME fence_ipmilan \
            ip=$IP \
            ipport=$PORT \
            username=$USER \
            password=$PASSWD \
            lanplus=1 \
            action=$ACTION
```

Where `$IP` is the IP address or hostname of fencing device, `$PORT` is the TCP/UDP port to use for connection, `$USER` is the login name and `$PASSWD` its password, and `$ACTION` is the fencing actions which by default is `reboot`.
其中 `$IP` 是屏蔽设备的IP地址或主机名， `$PORT` 是用于连接的TCP/UDP端口， `$USER` 是登录名， `$PASSWD` 是其密码， `$ACTION` 是屏蔽操作，默认情况下为 `reboot` 。

This is one way to set up `fence_ipmilan`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/en/man8/fence_ipmilan.8.html).
这是设置 `fence_ipmilan` 的一种方法，有关更多信息，请参阅其手册页。

## fence_mpath 栅栏路径 

From its manpage: 从它的manpage： 

> `fence_mpath` is an I/O fencing agent that uses SCSI-3 persistent reservations to  control access multipath devices. Underlying devices must support SCSI-3 persistent reservations (SPC-3 or greater) as well as the  “preempt-and-abort” subcommand. The `fence_mpath` agent works by having a unique key for each node that has to be set in `/etc/multipath.conf`. Once registered, a single node will become the reservation holder by  creating a “write exclusive, registrants only” reservation on the  device(s). The result is that only registered nodes may write to the  device(s). When a node failure occurs, the fence_mpath agent will remove the key belonging to the failed node from the device(s). The failed  node will no longer be able to write to the device(s). A manual reboot  is required.
>  `fence_mpath` 是一个I/O屏蔽代理，它使用SCSI-3持久保留来控制访问多路径设备。底层设备必须支持SCSI-3持久保留（SPC-3或更高版本）以及“preempt-and-abort”子命令。 `fence_mpath` 代理的工作原理是为每个节点设置一个唯一的密钥，该密钥必须在 `/etc/multipath.conf` 中设置。一旦注册，单个节点将通过在设备上创建“写独占、仅注册者”预留而成为预留保持器。结果是只有注册的节点可以写入设备。当节点发生故障时，fence_mpath代理将从设备中删除属于故障节点的密钥。发生故障的节点将无法再写入设备。需要手动重新启动。

One can configure a `fence_mpath` resource with the following command:
可以使用以下命令配置 `fence_mpath` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME stonith:fence_mpath \
            pcmk_host_map="$NODE1:$NODE1_RES_KEY;$NODE2:$NODE2_RES_KEY;$NODE3:$NODE3_RES_KEY" \
            pcmk_host_argument=key \
            pcmk_monitor_action=metadata \
            pcmk_reboot_action=off \
            devices=$MPATH_DEVICE \
            meta provides=unfencing
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs stonith create $RESOURCE_NAME fence_mpath \
            pcmk_host_map="$NODE1:$NODE1_RES_KEY;$NODE2:$NODE2_RES_KEY;$NODE3:$NODE3_RES_KEY" \
            pcmk_host_argument=key \
            pcmk_monitor_action=metadata \
            pcmk_reboot_action=off \
            devices=$MPATH_DEVICE \
            meta provides=unfencing
```

The `$NODE1_RES_KEY` is the reservation key used by this node 1 (same for the others node  with access to the multipath device), please make sure you have `reservation_key <key>` in the `default` section inside `/etc/multipath.conf` and the multipathd service was reloaded after it.
 `$NODE1_RES_KEY` 是此节点1使用的保留密钥（与访问多路径设备的其他节点相同），请确保您在 `/etc/multipath.conf` 内的 `default` 部分中具有 `reservation_key <key>` ，并且在此之后重新加载了multipathd服务。

This is one way to set up `fence_mpath`, for more information please check its manpage.
这是设置 `fence_mpath` 的一种方法，有关更多信息，请查看其手册页。

## fence_sbd 围栏_sbd 

From its manpage: 从它的manpage： 

> fence_sbd is I/O Fencing agent which can be used in environments where SBD can be used (shared storage).
> fence_sbd是I/O隔离代理，可用于可以使用SBD的环境（共享存储）。 

With STONITH Block Device (SBD) configured on a system, the `fence_sbd` resource can be configured with the following command:
在系统上配置STONITH Block Device（SBD）后，可以使用以下命令配置 `fence_sbd` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME stonith:fence_sbd devices=$DEVICE
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs stonith create $RESOURCE_NAME fence_sbd devices=$DEVICE
```

This is one way to set up `fence_sbd`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/en/man8/fence_sbd.8.html).
这是设置 `fence_sbd` 的一种方法，有关更多信息，请参阅其手册页。

## fence_scsi 栅栏_scsi 

From its manpage: 从它的manpage： 

> `fence_scsi` is an I/O fencing agent that uses SCSI-3 persistent reservations to  control access to shared storage devices. These devices must support  SCSI-3 persistent reservations (SPC-3 or greater) as well as the  “preempt-and-abort” subcommand. The `fence_scsi` agent works by having each node in the cluster register a unique key  with the SCSI device(s). Reservation key is generated from “node id”  (default) or from “node name hash” (RECOMMENDED) by adjusting  “key_value” option. Using hash is recommended to prevent issues when  removing nodes from cluster without full cluster restart. Once  registered, a single node will become the reservation holder by creating a “write exclusive, registrants only” reservation on the device(s). The result is that only registered nodes may write to the device(s). When a node failure occurs, the `fence_scsi` agent will remove the key belonging to the failed node from the  device(s). The failed node will no longer be able to write to the  device(s). A manual reboot is required.
>  `fence_scsi` 是一个I/O屏蔽代理，它使用SCSI-3持久保留来控制对共享存储设备的访问。这些设备必须支持SCSI-3持久保留（SPC-3或更高版本）以及“preempt-and-abort”子命令。 `fence_scsi`  代理的工作方式是让群集中的每个节点向SCSI设备注册一个唯一的密钥。保留键是从“节点id”（默认）或从“节点名称哈希”（推荐）通过调整“key_value”选项生成的。建议使用哈希来防止在没有完全重新启动群集的情况下从群集中删除节点时出现问题。一旦注册，单个节点将通过在设备上创建“写独占、仅注册者”预留而成为预留保持器。结果是只有注册的节点可以写入设备。当发生节点故障时， `fence_scsi` 代理将从设备中删除属于故障节点的密钥。发生故障的节点将无法再写入设备。需要手动重新启动。

A `fence_scsi` resource can be configured with the following command:
可以使用以下命令配置 `fence_scsi` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME stonith:fence_scsi \
            pcmk_host_list="$NODE1 $NODE2 $NODE3" \
            devices=$SCSI_DEVICE \
            meta provides=unfencing
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs stonith create $RESOURCE_NAME fence_scsi \
            pcmk_host_list="$NODE1 $NODE2 $NODE3" \
            devices=$SCSI_DEVICE \
            meta provides=unfencing
```

The `pcmk_host_list` parameter contains a list of cluster nodes that can access the managed SCSI device.
 `pcmk_host_list` 参数包含可以访问托管SCSI设备的群集节点列表。

This is one way to set up `fence_scsi`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/en/man8/fence_scsi.8.html).
这是设置 `fence_scsi` 的一种方法，有关更多信息，请参阅其手册页。

## fence_virsh 栅栏_virsh 

From its manpage: 从它的manpage： 

> `fence_virsh` is an I/O Fencing agent which can be used with the virtual machines  managed by libvirt. It logs via ssh to a dom0 and there run virsh  command, which does all work. By default, virsh needs root account to do properly work. So you must allow ssh login in your sshd_config.
>  `fence_virsh` 是一个I/O Fencing代理，可用于libvirt管理的虚拟机。它通过ssh登录到dom 0，并在那里运行virsh命令，该命令完成所有工作。默认情况下，virsh需要root帐户才能正常工作。所以你必须在sshd_config中允许ssh登录。

A `fence_virsh` resource can be configured with the following command:
可以使用以下命令配置 `fence_virsh` 资源：

```auto
$ crm configure primitive $RESOURCE_NAME stonith:fence_virsh \
            ip=$HOST_IP_ADDRESS \
            login=$HOST_USER \
            identity_file=$SSH_KEY \
            plug=$NODE \
            ssh=true \
            use_sudo=true
```

One can do the same using `pcs` via the following command:
可以通过以下命令使用 `pcs` 执行相同的操作：

```auto
$ pcs stonith create $RESOURCE_NAME fence_virsh \
            ip=$HOST_IP_ADDRESS \
            login=$HOST_USER \
            identity_file=$SSH_KEY \
            plug=$NODE \
            ssh=true \
            use_sudo=true
```

This is one way to set up `fence_virsh`, for more information [refer to its manpage](https://manpages.ubuntu.com/manpages/en/man8/fence_virsh.8.html).
这是设置 `fence_virsh` 的一种方法，有关更多信息，请参阅其手册页。

In order to avoid running the resource in the same node that should be fenced, we need to add a location restriction:
为了避免在同一个应该被隔离的节点上运行资源，我们需要添加一个位置限制： 

```auto
$ crm configure location fence-$NODE-location $RESOURCE_NAME -inf: $NODE
```

Using `pcs`: 使用 `pcs` ：

```auto
$ pcs constraint location $RESOURCE_NAME avoids $NODE
```

## Further reading 进一步阅读 

- [ClusterLabs website QuarterLabs网站](https://clusterlabs.org/)
- [Fence agents API documentation
   栅栏代理API文档](https://github.com/ClusterLabs/fence-agents/blob/master/doc/FenceAgentAPI.md)

