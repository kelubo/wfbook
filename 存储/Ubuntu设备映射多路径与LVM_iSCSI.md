# Ubuntu 设备映射多路径、LVM 与 iSCSI
# Introduction to device mapper multipathing 设备映射程序多路径简介 

Device mapper multipathing (which we will refer to as **multipath**) allows you to configure multiple input/output (I/O) paths between  server nodes and storage arrays into a single device. These I/O paths  are physical storage area network (SAN) connections that can include  separate cables, switches, and controllers.
设备映射器多路径（我们将其称为多路径）允许您将服务器节点和存储阵列之间的多个输入/输出（I/O）路径配置到单个设备中。这些I/O路径是物理存储区域网络（SAN）连接，可以包括单独的电缆、交换机和控制器。

Multipathing aggregates the I/O paths, creating a new device that consists of those  aggregated paths. This page provides an introduction and a high-level  overview of multipath.
多路径聚合I/O路径，创建由这些聚合路径组成的新设备。本页提供多路径的介绍和高级概述。 

## Benefits of multipath 多路径的好处 

Multipath can be used to provide:
多路径可用于提供： 

- **Redundancy 冗余**
   Multipath provides failover in an active/passive configuration. In an  active/passive configuration, only half the paths are used at any time  for I/O. If any element of an I/O path (the cable, switch, or  controller) fails, multipath switches to an alternate path.
   多路径在主动/被动配置中提供故障切换。在主动/被动配置中，任何时候只有一半的路径用于I/O。如果I/O路径的任何元素（电缆、交换机或控制器）出现故障，多路径将切换到备用路径。
- **Improved performance 改进的性能**
   Multipath can be configured in active/active mode, where I/O is spread  over the paths in a round-robin fashion. In some configurations,  multipath can detect loading on the I/O paths and dynamically re-balance the load.
   多路径可以配置为主动/主动模式，其中I/O以循环方式分布在路径上。在某些配置中，多路径可以检测I/O路径上的负载并动态地重新平衡负载。

## Storage array overview 存储阵列概述 

It is a good idea to consult your storage vendor’s installation guide for  the recommended multipath configuration variables for your storage  model. The default configuration will probably work but will likely need adjustments based on your storage setup.
最好查阅存储供应商的安装指南，以了解为您的存储模型推荐的多路径配置变量。默认配置可能会起作用，但可能需要根据您的存储设置进行调整。 

## Multipath components 多径分量 

| Component                                            | Description                                                  |
| ---------------------------------------------------- | ------------------------------------------------------------ |
| `dm_multipath` kernel module `dm_multipath` 内核模块 | Reroutes I/O and supports **failover** for paths and path groups. 重新路由I/O并支持路径和路径组的故障切换。 |
| `multipath command`                                  | Lists and configures multipath devices. Normally started up with `/etc/rc.sysinit`, it can also be started up by a `udev` program whenever a block device is added, or it can be run by the `initramfs` file system. 列出并配置多路径设备。通常使用 `/etc/rc.sysinit` 启动，也可以在添加块设备时由 `udev` 程序启动，或者由 `initramfs` 文件系统运行。 |
| `multipathd` daemon `multipathd` 守护进程            | Monitors paths; as paths fail and come back, it may initiate path group  switches. Provides for interactive changes to multipath devices. This  daemon must be restarted for any changes to the `/etc/multipath.conf` file to take effect. 中断路径;当路径出现故障并恢复时，它可能会启动路径组切换。提供对多路径设备的交互式更改。要使对 `/etc/multipath.conf` 文件的任何更改生效，必须重新启动此守护程序。 |
| `kpartx` command `kpartx` 命令                       | Creates device-mapper devices for the partitions on a device. It is necessary  to use this command for DOS-based partitions with multipath. The `kpartx` is provided in its own package, but the `multipath-tools` package depends on it. 为设备上的分区创建设备映射程序设备。对于具有多路径的基于DOS的分区，必须使用此命令。 `kpartx` 在它自己的包中提供，但 `multipath-tools` 包依赖于它。 |

## Multipath setup overview  多路径设置概述 

Setting up multipath is often a simple procedure, since it includes compiled-in default settings that are suitable for common multipath configurations. The basic procedure for configuring your system with multipath is as  follows:
设置多路径通常是一个简单的过程，因为它包括编译的默认设置，适用于常见的多路径配置。使用多路径配置系统的基本步骤如下： 

1. Install the `multipath-tools` and `multipath-tools-boot` packages
   安装 `multipath-tools` 和 `multipath-tools-boot` 包
2. Create an empty config file called `/etc/multipath.conf`
   创建一个名为 `/etc/multipath.conf` 的空配置文件
3. Edit the `multipath.conf` file to modify default values and save the updated file
   编辑 `multipath.conf` 文件以修改默认值并保存更新后的文件
4. Start the multipath daemon
   启动多路径守护进程 
5. Update initial RAM disk
   更新初始RAM磁盘 

For detailed setup instructions for multipath configuration see [DM-Multipath configuration](https://ubuntu.com/server/docs/configuring-device-mapper-multipathing) and [DM-Multipath setup](https://ubuntu.com/server/docs/multipath-configuration-examples).
有关多路径配置的详细设置说明，请参阅DM-多路径配置和DM-多路径设置。

## Multipath devices 多路径设备 

Without multipath, each path from a server node to a storage controller is  treated by the system as a separate device, even when the I/O path  connects the same server node to the same storage controller. Multipath  provides a way of organizing the I/O paths logically, by creating a  single device on top of the underlying paths.
在没有多路径的情况下，从服务器节点到存储控制器的每条路径被系统视为单独的设备，即使当I/O路径将相同的服务器节点连接到相同的存储控制器时也是如此。多路径提供了一种逻辑组织I/O路径的方法，方法是在底层路径之上创建单个设备。 

### Multipath device identifiers 多路径设备标识符 

Each multipath device has a World Wide Identifier (WWID), which is  guaranteed to be globally unique and unchanging. By default, the name of a multipath device is set to its WWID. Alternatively, you can set the `user_friendly_names` option in `multipath.conf`, which causes multipath to use a **node-unique alias** of the form `mpathn` as the name.
每个多路径设备都有一个全球标识符（WWID），它保证是全球唯一的和不变的。默认情况下，多路径设备的名称设置为其WWID。或者，您可以在 `multipath.conf` 中设置 `user_friendly_names` 选项，这将导致多路径使用 `mpathn` 形式的节点唯一别名作为名称。

For example, a node with two host bus adapters (HBAs) attached to a storage controller, with two ports, via a single un-zoned FC switch sees four  devices:  `/dev/sda`, `/dev/sdb`, `/dev/sdc`, and `/dev/sdd`. Multipath creates a single device with a unique WWID that reroutes I/O  to those four underlying devices according to the multipath  configuration.
例如，通过单个未分区的FC交换机将两个主机总线适配器（Host Bus Adapter，NIC）连接到具有两个端口的存储控制器的节点可以看到四个设备： `/dev/sda` 、 `/dev/sdb` 、 `/dev/sdc` 和 `/dev/sdd` 。多路径创建一个具有唯一WWID的设备，该设备根据多路径配置将I/O重新路由到这四个基础设备。

When the `user_friendly_names` configuration option is set to ‘yes’, the name of the multipath device is set to `mpathn`. When new devices are brought under the control of multipath, the new devices may be seen in two different places under the `/dev` directory: `/dev/mapper/mpathn` and `/dev/dm-n`.
当 `user_friendly_names` 配置选项设置为“yes”时，多路径设备的名称将设置为 `mpathn` 。当新设备被置于多路径的控制下时，新设备可以在 `/dev` 目录下的两个不同的地方看到： `/dev/mapper/mpathn` 和 `/dev/dm-n` 。

- The devices in `/dev/mapper` are created early in the boot process. **Use these devices to access the multipathed devices.**
   `/dev/mapper` 中的设备是在靴子过程的早期创建的。使用这些设备访问多路径设备。
- Any devices of the form `/dev/dm-n` are for **internal use only** and should never be used directly.
  表 `/dev/dm-n` 的任何器械仅供内部使用，不得直接使用。

You can also set the name of a multipath device to a name of your choosing by using the `alias` option in the `multipaths` section of the multipath configuration file.
您还可以使用多路径配置文件 `multipaths` 部分中的 `alias` 选项将多路径设备的名称设置为您选择的名称。

> **See also**: 另请参阅：
>  For information on the multipath configuration defaults, including the `user_friendly_names` and `alias` configuration options, see [DM-Multipath configuration](https://ubuntu.com/server/docs/configuring-device-mapper-multipathing).
>  有关多路径配置默认值（包括 `user_friendly_names` 和 `alias` 配置选项）的信息，请参见DM-多路径配置。

### Consistent multipath device names in a cluster 群集中一致的多路径设备名称 

When the `user_friendly_names` configuration option is set to ‘yes’, the name of the multipath device  is unique to a node, but it is not guaranteed to be the same on all  nodes using the multipath device. Similarly, if you set the `alias` option for a device in the `multipaths` section of `/etc/multipath.conf`, the name is not automatically consistent across all nodes in the cluster.
当 `user_friendly_names` 配置选项设置为“yes”时，多路径设备的名称对于节点是唯一的，但不能保证在使用多路径设备的所有节点上都相同。同样，如果在 `/etc/multipath.conf` 的 `multipaths` 部分中为设备设置了 `alias` 选项，则群集中所有节点的名称不会自动保持一致。

This should not cause any difficulties if you [use LVM](https://ubuntu.com/server/docs/how-to-manage-logical-volumes) to create logical devices from the multipath device, but if you require that your multipath device names be consistent in every node it is  recommended that you leave the `user_friendly_names` option set to ‘no’ and that you **do not** configure aliases for the devices.
如果您使用LVM从多路径设备创建逻辑设备，这应该不会造成任何困难，但如果您要求多路径设备名称在每个节点中保持一致，建议您将 `user_friendly_names` 选项设置为“no”，并且不为设备配置别名。

If you configure an alias for a device that you would like to be  consistent across the nodes in the cluster, you should ensure that the `/etc/multipath.conf` file is the same for each node in the cluster by following the same procedure:
如果要为设备配置一个别名，并且希望该别名在群集中的节点之间保持一致，则应遵循相同的过程，确保 `/etc/multipath.conf` 文件对于群集中的每个节点都相同：

1. Configure the aliases for the multipath devices in the in the `multipath.conf` file on one machine.
   在一台计算机上的 `multipath.conf` 文件中配置多路径设备的别名。

2. Disable all of your multipath devices on your other machines by running the following commands as root:
   通过以root身份运行以下命令，禁用其他计算机上的所有多路径设备： 

   ```bash
   systemctl stop multipath-tools.service
   multipath -F
   ```

3. Copy the `/etc/multipath.conf` file from the first machine to all other machines in the cluster.
   将 `/etc/multipath.conf` 文件从第一台计算机复制到群集中的所有其他计算机。

4. Re-enable the `multipathd` daemon on all the other machines in the cluster by running the following command as root:
   通过以root身份运行以下命令，在群集中的所有其他计算机上重新启用 `multipathd` 守护程序：

   ```bash
   systemctl start multipath-tools.service
   ```

Whenever you add a new device you will need to repeat this process.
每当您添加新设备时，您都需要重复此过程。 

### Multipath device attributes 多路径设备属性 

In addition to the `user_friendly_names` and `alias` options, a multipath device has numerous attributes. You can modify  these attributes for a specific multipath device by creating an entry  for that device in the `multipaths` section of `/etc/multipath.conf`.
除了 `user_friendly_names` 和 `alias` 选项外，多路径设备还有许多属性。您可以通过在 `/etc/multipath.conf` 的 `multipaths` 部分中为特定多路径设备创建一个条目来修改该设备的这些属性。

For information on the `multipaths` section of the multipath configuration file, see [DM-Multipath configuration](https://ubuntu.com/server/docs/configuring-device-mapper-multipathing).
有关多路径配置文件的 `multipaths` 部分的信息，请参见DM-多路径配置。

### Multipath devices in logical volumes 逻辑卷中的多路径设备 

After creating multipath devices, you can use the multipath device names just as you would use a physical device name when creating an LVM physical  volume.
创建多路径设备之后，您可以使用多路径设备名称，就像在创建LVM物理卷时使用物理设备名称一样。 

For example, if `/dev/mapper/mpatha` is the name of a multipath device, the following command (run as root) will mark `/dev/mapper/mpatha` as a physical volume:
例如，如果 `/dev/mapper/mpatha` 是多路径设备的名称，则以下命令（以root身份运行）将 `/dev/mapper/mpatha` 标记为物理卷：

```bash
pvcreate /dev/mapper/mpatha
```

You can use the resulting LVM physical device when you create an LVM volume group just as you would use any other LVM physical device.
在创建LVM卷组时，可以像使用任何其他LVM物理设备一样使用生成的LVM物理设备。 

> **Note**: 注意：
>  If you try to create an LVM physical volume on a whole device on which you have configured partitions, the `pvcreate` command will fail.
>  如果您尝试在已配置分区的整个设备上创建一个LVM物理卷，则 `pvcreate` 命令将失败。

When you create an LVM logical volume that uses active/passive multipath  arrays as the underlying physical devices, you should include filters in the `lvm.conf` file to exclude the disks that underlie the multipath devices. This is  because if the array automatically changes the active path to the  passive path when it receives I/O, multipath will failover and fallback  whenever LVM scans the passive path if these devices are not filtered.
当您创建一个使用主动/被动多路径阵列作为底层物理设备的LVM逻辑卷时，您应该在 `lvm.conf` 文件中包括筛选器，以排除多路径设备底层的磁盘。这是因为，如果阵列在接收I/O时自动将主动路径更改为被动路径，则在未过滤这些设备的情况下，每当LVM扫描被动路径时，多路径将进行故障转移和回退。

For active/passive arrays that require a command to make the passive path  active, LVM prints a warning message when this occurs. To filter all  SCSI devices in the LVM configuration file (`lvm.conf`), include the following filter in the devices section of the file:
对于需要命令使被动路径成为活动路径的主动/被动阵列，当发生这种情况时，LVM将打印警告消息。要过滤LVM配置文件（ `lvm.conf` ）中的所有SCSI设备，请在文件的devices部分中包含以下过滤器：

```plaintext
filter = [ "r/block/", "r/disk/", "r/sd.*/", "a/.*/" ]
```

After updating `/etc/lvm.conf`, it’s necessary to update the `initrd` so that this file will be copied there, where the filter matters the most – during boot. Perform:
在更新了 `/etc/lvm.conf` 之后，有必要更新 `initrd` ，以便将此文件复制到那里，在那里过滤器最重要-在靴子期间。执行：

```bash
update-initramfs -u -k all
```

> **Note**: 注意：
>  Every time either `/etc/lvm.conf` or `/etc/multipath.conf` is updated, the `initrd` should be rebuilt to reflect these changes. This is imperative when **denylists** and filters are necessary to maintain a stable storage configuration.
>  每次更新 `/etc/lvm.conf` 或 `/etc/multipath.conf` 时，都应重新构建 `initrd` 以反映这些更改。当需要拒绝列表和过滤器来维护稳定的存储配置时，这是必不可少的。

------

# Introduction to backups 备份简介 

There are many ways to back up an Ubuntu installation. The most important  thing about backups is to develop a backup plan that consists of:
有很多方法可以备份Ubuntu安装。关于备份，最重要的是制定一个备份计划，其中包括： 

- What should be backed up
  应该备份什么 
- How often to back it up
  多久备份一次 
- Where backups should be stored
  备份应存储在何处 
- How to restore your backups
  如何恢复备份 

It is good practice to take backup media off-site in case of a disaster.  For backup plans involving physical tape or removable hard drives, the  tapes or drives can be manually taken off-site. However, in other cases  this may not be practical and the archives will need to be copied over a WAN link to a server in another location.
在发生灾难时，最好将备份介质带离现场。对于涉及物理磁带或可移动硬盘驱动器的备份计划，可以手动将磁带或驱动器带离现场。但是，在其他情况下，这可能不切实际，需要通过WAN链路将存档复制到另一个位置的服务器。 

## Backup options 备份选项 

On Ubuntu, two of the primary ways of backing up your system are through **backup utilities** and **shell scripts**. Wherever possible, it’s better to build redundancy into your backup  systems by combining backup methods so that you are not reliant on a  single system.
在Ubuntu上，备份系统的两种主要方法是通过备份实用程序和shell脚本。只要有可能，最好通过组合备份方法在备份系统中构建冗余，这样您就不会依赖于单个系统。

### Backup utilities 备份实用程序 

The most straightforward way to create backups is through using a dedicated tool like [Bacula](http://www.bacula.org/) or [rsnapshot](https://rsnapshot.org/). These tools offer specialised features such as automation, compression, data recovery, encryption and incremental/differential backups – but  with an easy-to-use interface or CLI to help simplify the backup  management process.
创建备份最直接的方法是使用专用工具，如Bacula或rsnapshot。这些工具提供自动化、压缩、数据恢复、加密和增量/差异备份等专业功能，但具有易于使用的界面或CLI，可帮助简化备份管理过程。

- **Bacula**
   This tool uses incremental backups, which only store changes made since  the last backup. This can significantly decrease the storage space and  backup time required. It can also manage backups of multiple systems  over a network. With more advanced features and support for additional  customisation, it is often used by users with more complex needs (e.g.  in enterprise environments).
   此工具使用增量备份，仅存储自上次备份以来所做的更改。这可以显著减少所需的存储空间和备份时间。它还可以通过网络管理多个系统的备份。它具有更高级的功能和对额外定制的支持，通常被具有更复杂需求的用户使用（例如在企业环境中）。
  - Find out [how to install and configure Bacula](https://ubuntu.com/server/docs/how-to-install-and-configure-bacula).
    了解如何安装和配置Bacula。
- **rsnapshot** uses rsync to take periodic “snapshots” of your files, which makes it  easier to access previous versions. It’s often used for local backups on a single system and is ideal for individual users or small-scale  organisations who want a simpler and more efficient solution.
  rsnapshot使用rsync定期为您的文件创建“快照”，这使得访问以前的版本更加容易。它通常用于在单个系统上进行本地备份，是想要更简单、更高效解决方案的个人用户或小型组织的理想选择。
  - Find out [how to install and configure rsnapshot](https://ubuntu.com/server/docs/how-to-install-and-configure-rsnapshot).
    了解如何安装和配置rsnapshot。

### Shell scripts Shell脚本 

Using shell scripts to manage your backups can be easy or complicated,  depending on the complexity of your setup. However, the advantage of  shell scripts over using backup utilities, is that they offer full  flexibility and customisation. Through backup shell scripts, you can  fully tailor the backup process to your specific requirements without  using third-party tools.
使用shell脚本来管理备份可能很简单，也可能很复杂，这取决于设置的复杂性。然而，shell脚本相对于使用备份实用程序的优势在于，它们提供了完全的灵活性和自定义性。通过备份shell脚本，您可以完全定制备份过程以满足您的特定要求，而无需使用第三方工具。 

Refer to this guide for instructions on [how to use shell scripts for backups](https://ubuntu.com/server/docs/how-to-back-up-using-shell-scripts) – or you can take a look at our reference examples:
有关如何使用shell脚本进行备份的说明，请参阅本指南-或者您可以查看我们的参考示例：

- [A basic backup shell script
   一个基本的备份shell脚本](https://ubuntu.com/server/docs/basic-backup-shell-script)
- [An example of archive rotation with shell scripts
   使用shell脚本的归档旋转示例](https://ubuntu.com/server/docs/archive-rotation-shell-script)

------



# About Logical Volume Management (LVM) 关于逻辑卷管理（LVM） 

[Logical Volume Management](https://en.wikipedia.org/wiki/Logical_volume_management), or LVM, provides a method of allocating and managing space on  mass-storage devices that is more advanced and flexible than the  traditional method of partitioning storage volumes.
 逻辑卷管理（LVM）提供了一种分配和管理大容量存储设备上的空间的方法，这种方法比传统的存储卷分区方法更先进、更灵活。

To find out how to set up LVM in Ubuntu, [refer to this guide](https://ubuntu.com/server/docs/how-to-manage-logical-volumes), which will also show you how to resize and move partitions, and how to create snapshots.
要了解如何在Ubuntu中设置LVM，请参阅本指南，其中还将向您展示如何调整和移动分区以及如何创建快照。

## Key concepts 关键概念 

There are 3 concepts that LVM manages:
LVM管理的概念有3个： 

- **Physical volumes**: correspond to disks. They represent the lowest abstraction level of LVM, and are used to create a volume group.
  物理卷：对应于磁盘。它们表示最低的LVM抽象级别，用于创建卷组。
- **Volume groups**: are collections of physical volumes. They are pools of disk space that logical volumes can be allocated from.
  卷组：是物理卷的集合。它们是可以从中分配逻辑卷的磁盘空间池。
- **Logical volumes**: correspond to partitions – they usually hold a filesystem. Unlike  partitions though, they can span multiple disks (because of the way  volume groups are organised) and do not have to be physically  contiguous.
  逻辑卷：对应于分区-它们通常包含文件系统。与分区不同的是，它们可以跨越多个磁盘（因为卷组的组织方式），并且不必在物理上连续。

## Resizing partitions 调整分区大小 

LVM can expand a partition while it is mounted, if the filesystem used on  it also supports that. When expanding a partition, LVM can use free  space anywhere in the volume group, even on another disk.
如果在其上使用的文件系统也支持，则LVM可以在挂载时扩展分区。在扩展分区时，LVM可以使用卷组中任何位置的可用空间，甚至可以使用另一个磁盘上的可用空间。 

When resizing LVM partitions, and especially when shrinking them, it is  important to take the same precautions you would as if you were dealing  with regular partitions. Namely, always make a backup of your data  before actually executing the commands. Although LVM will try hard to  determine whether a partition can be expanded or shrunk before actually  performing the operation, there is always the possibility of data loss.
当删除LVM分区时，特别是在缩小分区时，采取与处理常规分区相同的预防措施是很重要的。也就是说，在实际执行命令之前，始终备份数据。虽然在实际执行操作之前，LVM会努力确定分区是否可以扩展或收缩，但始终存在数据丢失的可能性。 

## Moving Partitions 移动分区 

Moving regular partitions is usually only necessary because of the requirement that partitions be physically contiguous, so you probably will not need to do this with LVM. If you do, LVM can move a partition while it is in use, and will not corrupt your data if it is interrupted. In the event  that your system crashes or loses power during the move, you can simply  restart it after rebooting and it will finish normally. Another reason  you might want to move an LVM partition is to replace an old disk with a new, larger one. You can migrate the system to the new disk while using it, and then remove the old one later.
移动常规分区通常是必要的，因为要求分区在物理上是连续的，所以您可能不需要对LVM执行此操作。如果这样做，LVM可以在分区使用时移动分区，并且在中断时不会损坏数据。如果您的系统在移动过程中崩溃或断电，您可以在重新启动后重新启动它，它将正常完成。移动LVM分区的另一个原因是用一个新的更大的磁盘替换旧磁盘。您可以在使用新磁盘时将系统迁移到新磁盘，然后再删除旧磁盘。 

## Snapshots 快照 

LVM allows you to freeze an existing logical volume in time, at any moment, even while the system is running. You can continue to use the original  volume normally, but the snapshot volume appears to be an image of the  original, frozen in time at the moment you created it. You can use this  to get a consistent filesystem image to back up, without shutting down  the system. You can also use it to save the state of the system, so that you can later return to that state if needed. You can also mount the  snapshot volume and make changes to it, without affecting the original.
LVM允许您随时冻结现有的逻辑卷，即使系统正在运行。您可以继续正常使用原始卷，但快照卷似乎是原始卷的映像，在您创建它的那一刻就被冻结了。您可以使用它来备份一致的文件系统映像，而无需关闭系统。您还可以使用它来保存系统的状态，以便以后在需要时可以返回到该状态。您还可以装载快照卷并对其进行更改，而不会影响原始卷。 

# iSCSI initiator (or client) iSCSI启动器（或客户端） 

> Wikipedia [iSCSI Definition](https://en.wikipedia.org/wiki/ISCSI):
> Wikipedia iSCSI定义：
>
> iSCSI an acronym for  **Internet Small Computer Systems Interface** , an [Internet Protocol](https://en.wikipedia.org/wiki/Internet_Protocol) (IP)-based storage networking standard for linking data storage facilities. It provides [block-level access](https://en.wikipedia.org/wiki/Block-level_storage) to [storage devices](https://en.wikipedia.org/wiki/Computer_data_storage) by carrying [SCSI](https://en.wikipedia.org/wiki/SCSI) commands over a [TCP/IP](https://en.wikipedia.org/wiki/TCP/IP) network.
> iSCSI是Internet小型计算机系统接口的首字母缩写，是一种基于Internet协议（IP）的存储网络标准，用于链接数据存储设施。它通过在TCP/IP网络上传送SCSI命令，提供对存储设备的块级访问。
>
> iSCSI is used to facilitate data transfers over [intranets](https://en.wikipedia.org/wiki/Intranet) and to manage storage over long distances. It can be used to transmit data over [local area networks](https://en.wikipedia.org/wiki/Local_area_network) (LANs), [wide area networks](https://en.wikipedia.org/wiki/Wide_area_network) (WANs), or the [Internet](https://en.wikipedia.org/wiki/Internet) and can enable location-independent data storage and retrieval.
> iSCSI用于促进内部网上的数据传输，并管理远距离存储。它可用于通过局域网（LAN）、广域网（WAN）或Internet传输数据，并支持与位置无关的数据存储和检索。
>
> The [protocol](https://en.wikipedia.org/wiki/Protocol_(computing)) allows clients (called  *initiators*) to send SCSI commands ([*CDBs*](https://en.wikipedia.org/wiki/SCSI_CDB)) to storage devices (*targets*) on remote servers.  It is a [storage area network](https://en.wikipedia.org/wiki/Storage_area_network) (SAN) protocol, allowing organizations to consolidate storage into [storage arrays](https://en.wikipedia.org/wiki/Storage_array) while providing clients (such as database and web servers) with the illusion of locally attached SCSI disks.
> 该协议允许客户端（称为启动器）向远程服务器上的存储设备（目标）发送SCSI命令（CDB）。它是一种存储区域网络（SAN）协议，允许组织将存储整合到存储阵列中，同时为客户端（如数据库和Web服务器）提供本地连接SCSI磁盘的错觉。
>
> It mainly competes with [Fibre Channel](https://en.wikipedia.org/wiki/Fibre_Channel), but unlike traditional Fibre Channel, which usually requires dedicated  cabling, iSCSI can be run over long distances using existing network  infrastructure.
> 它主要与光纤通道竞争，但与传统的光纤通道（通常需要专用电缆）不同，iSCSI可以使用现有的网络基础设施长距离运行。

Ubuntu Server can be configured as both: **iSCSI initiator** and **iSCSI target**. This guide provides commands and configuration options to setup an **iSCSI initiator** (or Client).
Ubuntu Server可以配置为iSCSI发起方和iSCSI目标。本指南提供用于设置iSCSI启动器（或客户端）的命令和配置选项。

*Note: It is assumed that **you already have an iSCSI target on your local network** and have the appropriate rights to connect to it. The instructions for  setting up a target vary greatly between hardware providers, so consult  your vendor documentation to configure your specific iSCSI target.
注意事项：假设您的本地网络上已经有一个iSCSI目标，并且具有连接到该目标的适当权限。设置目标的说明在不同的硬件提供商之间有很大的差异，因此请参阅供应商文档以配置特定的iSCSI目标。*

## Network Interfaces Configuration 网络接口配置 

Before start configuring iSCSI, make sure to have the network interfaces  correctly set and configured in order to have open-iscsi package to  behave appropriately, specially during boot time. In Ubuntu 20.04 LTS,  the default network configuration tool is [netplan.io](https://netplan.readthedocs.io/en/latest/examples/).
在开始配置iSCSI之前，请确保正确设置和配置了网络接口，以便使open-iscsi软件包能够正常工作，特别是在靴子期间。在Ubuntu 20.04 LTS中，默认的网络配置工具是netplan.io。

For all the iSCSI examples bellow please consider the following netplan configuration for my iSCSI initiator:
对于下面的所有iSCSI示例，请考虑我的iSCSI启动器的以下网络计划配置： 

> */etc/cloud/cloud.cfg.d/99-disable-network-config.cfg*
>
> ```auto
> {config: disabled}
> ```
>
> */etc/netplan/50-cloud-init.yaml*
>
> ```auto
> network:
>     ethernets:
>         enp5s0:
>             match:
>                 macaddress: 00:16:3e:af:c4:d6
>             set-name: eth0
>             dhcp4: true
>             dhcp-identifier: mac
>         enp6s0:
>             match:
>                 macaddress: 00:16:3e:50:11:9c
>             set-name: iscsi01
>             dhcp4: true
>             dhcp-identifier: mac
>             dhcp4-overrides:
>               route-metric: 300
>         enp7s0:
>             match:
>                 macaddress: 00:16:3e:b3:cc:50
>             set-name: iscsi02
>             dhcp4: true
>             dhcp-identifier: mac
>             dhcp4-overrides:
>               route-metric: 300
>     version: 2
>     renderer: networkd
> ```

With this configuration, the interfaces names change by matching their mac  addresses. This makes it easier to manage them in a server containing  multiple interfaces.
使用此配置，接口名称会通过匹配其mac地址而更改。这使得在包含多个接口的服务器中管理它们更加容易。 

From this point and beyond, 2 interfaces are going to be mentioned:  **iscsi01** and **iscsi02**. This helps to demonstrate how to configure iSCSI in a multipath  environment as well (check the Device Mapper Multipath session in this  same Server Guide).
从这一点开始，我们将提到两个接口：iscsi 01和iscsi 02。这也有助于演示如何在多路径环境中配置iSCSI（请查看同一服务器指南中的设备映射器多路径会话）。

> If you have only a single interface for the iSCSI network, make sure to follow the same instructions, but only consider the **iscsi01** interface command line examples.
> 如果iSCSI网络只有一个接口，请确保遵循相同的说明，但仅考虑iscsi 01接口命令行示例。

## iSCSI Initiator Install iSCSI启动器安装 

To configure Ubuntu Server as an iSCSI initiator install the open-iscsi package. In a terminal enter:
要将Ubuntu Server配置为iSCSI启动器，请安装open-iscsi包。在终端中输入： 

```auto
$ sudo apt install open-iscsi
```

Once the package is installed you will find the following files:
安装软件包后，您将找到以下文件： 

- /etc/iscsi/iscsid.conf
- /etc/iscsi/initiatorname.iscsi

## iSCSI Initiator Configuration iSCSI启动器配置 

Configure the main configuration file like the example bellow:
配置主配置文件，如下所示： 

> /etc/iscsi/iscsid.conf
>
> ```auto
> ### startup settings
> 
> ## will be controlled by systemd, leave as is
> iscsid.startup = /usr/sbin/iscsidnode.startup = manual
> 
> ### chap settings
> 
> # node.session.auth.authmethod = CHAP
> 
> ## authentication of initiator by target (session)
> # node.session.auth.username = username
> # node.session.auth.password = password
> 
> # discovery.sendtargets.auth.authmethod = CHAP
> 
> ## authentication of initiator by target (discovery)
> # discovery.sendtargets.auth.username = username
> # discovery.sendtargets.auth.password = password
> 
> ### timeouts
> 
> ## control how much time iscsi takes to propagate an error to the
> ## upper layer. if using multipath, having 0 here is desirable
> ## so multipath can handle path errors as quickly as possible
> ## (and decide to queue or not if missing all paths)
> node.session.timeo.replacement_timeout = 0
> 
> node.conn[0].timeo.login_timeout = 15
> node.conn[0].timeo.logout_timeout = 15
> 
> ## interval for a NOP-Out request (a ping to the target)
> node.conn[0].timeo.noop_out_interval = 5
> 
> ## and how much time to wait before declaring a timeout
> node.conn[0].timeo.noop_out_timeout = 5
> 
> ## default timeouts for error recovery logics (lu & tgt resets)
> node.session.err_timeo.abort_timeout = 15
> node.session.err_timeo.lu_reset_timeout = 30
> node.session.err_timeo.tgt_reset_timeout = 30
> 
> ### retry
> 
> node.session.initial_login_retry_max = 8
> 
> ### session and device queue depth
> 
> node.session.cmds_max = 128
> node.session.queue_depth = 32
> 
> ### performance
> 
> node.session.xmit_thread_priority = -20
> ```

and re-start the iSCSI daemon:
并重新启动iSCSI守护程序： 

```auto
$ systemctl restart iscsid.service
```

This will set basic things up for the rest of configuration.
这将为其余的配置设置基本的东西。 

The other file mentioned:
另一个文件提到： 

> /etc/iscsi/initiatorname.iscsi
>
> ```auto
> InitiatorName=iqn.2004-10.com.ubuntu:01:60f3517884c3
> ```

contains this node’s initiator name and is generated during open-iscsi package  installation. If you modify this setting, make sure that you don’t have  duplicates in the same iSCSI SAN (Storage Area Network).
包含此节点的启动器名称，并在open-iscsi软件包安装期间生成。如果修改此设置，请确保在同一iSCSI SAN（存储区域网络）中没有重复项。 

## iSCSI Network Configuration iscsi网络配置 

Before configuring the Logical Units that are going to be accessed by the  initiator, it is important to inform the iSCSI service what are the  interfaces acting as paths.
在配置将由启动器访问的逻辑单元之前，必须告知iSCSI服务充当路径的接口是什么。 

A straightforward way to do that is by:
一个简单的方法是： 

- configuring the following environment variables
  配置以下环境变量 

```auto
$ iscsi01_ip=$(ip -4 -o addr show iscsi01 | sed -r 's:.* (([0-9]{1,3}\.){3}[0-9]{1,3})/.*:\1:')
$ iscsi02_ip=$(ip -4 -o addr show iscsi02 | sed -r 's:.* (([0-9]{1,3}\.){3}[0-9]{1,3})/.*:\1:')

$ iscsi01_mac=$(ip -o link show iscsi01 | sed -r 's:.*\s+link/ether (([0-f]{2}(\:|)){6}).*:\1:g')
$ iscsi02_mac=$(ip -o link show iscsi02 | sed -r 's:.*\s+link/ether (([0-f]{2}(\:|)){6}).*:\1:g')
```

- configuring **iscsi01** interface
  配置iscsi01接口

```auto
$ sudo iscsiadm -m iface -I iscsi01 --op=new
New interface iscsi01 added
$ sudo iscsiadm -m iface -I iscsi01 --op=update -n iface.hwaddress -v $iscsi01_mac
iscsi01 updated.
$ sudo iscsiadm -m iface -I iscsi01 --op=update -n iface.ipaddress -v $iscsi01_ip
iscsi01 updated.
```

- configuring **iscsi02** interface
  配置iscsi02接口

```auto
$ sudo iscsiadm -m iface -I iscsi02 --op=new
New interface iscsi02 added
$ sudo iscsiadm -m iface -I iscsi02 --op=update -n iface.hwaddress -v $iscsi02_mac
iscsi02 updated.
$ sudo iscsiadm -m iface -I iscsi02 --op=update -n iface.ipaddress -v $iscsi02_ip
iscsi02 updated.
```

- discovering the **targets** 发现目标

```auto
$ sudo iscsiadm -m discovery -I iscsi01 --op=new --op=del --type sendtargets --portal storage.iscsi01
10.250.94.99:3260,1 iqn.2003-01.org.linux-iscsi.storage.x8664:sn.2c084c8320ca

$ sudo iscsiadm -m discovery -I iscsi02 --op=new --op=del --type sendtargets --portal storage.iscsi02
10.250.93.99:3260,1 iqn.2003-01.org.linux-iscsi.storage.x8664:sn.2c084c8320ca
```

- configuring **automatic login**
  配置自动登录

```auto
$ sudo iscsiadm -m node --op=update -n node.conn[0].startup -v automatic
$ sudo iscsiadm -m node --op=update -n node.startup -v automatic
```

- make sure needed **services** are enabled during OS initialization:
  确保在操作系统初始化期间启用所需的服务：

```auto
$ systemctl enable open-iscsi
Synchronizing state of open-iscsi.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install enable open-iscsi
Created symlink /etc/systemd/system/iscsi.service → /lib/systemd/system/open-iscsi.service.
Created symlink /etc/systemd/system/sysinit.target.wants/open-iscsi.service → /lib/systemd/system/open-iscsi.service.

$ systemctl enable iscsid
Synchronizing state of iscsid.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install enable iscsid
Created symlink /etc/systemd/system/sysinit.target.wants/iscsid.service → /lib/systemd/system/iscsid.service.
```

- restarting **iscsid** service
  重新启动iscsid服务

```auto
$ systemctl restart iscsid.service
```

- and, finally, **login in** discovered logical units
  最后，登录发现的逻辑单元

```auto
$ sudo iscsiadm -m node --loginall=automatic
Logging in to [iface: iscsi02, target: iqn.2003-01.org.linux-iscsi.storage.x8664:sn.2c084c8320ca, portal: 10.250.93.99,3260] (multiple)
Logging in to [iface: iscsi01, target: iqn.2003-01.org.linux-iscsi.storage.x8664:sn.2c084c8320ca, portal: 10.250.94.99,3260] (multiple)
Login to [iface: iscsi02, target: iqn.2003-01.org.linux-iscsi.storage.x8664:sn.2c084c8320ca, portal: 10.250.93.99,3260] successful.
Login to [iface: iscsi01, target: iqn.2003-01.org.linux-iscsi.storage.x8664:sn.2c084c8320ca, portal: 10.250.94.99,3260] successful.
```

## Accessing the Logical Units (or LUNs) 删除逻辑单元（或LUN） 

Check dmesg to make sure that the new disks have been detected:
检查dmesg以确保已检测到新磁盘： 

> dmesg
>
> ```auto
> [  166.840694] scsi 7:0:0:4: Direct-Access     LIO-ORG  TCMU device >      0002 PQ: 0 ANSI: 5
> [  166.840892] scsi 8:0:0:4: Direct-Access     LIO-ORG  TCMU device >      0002 PQ: 0 ANSI: 5
> [  166.841741] sd 7:0:0:4: Attached scsi generic sg2 type 0
> [  166.841808] sd 8:0:0:4: Attached scsi generic sg3 type 0
> [  166.842278] scsi 7:0:0:3: Direct-Access     LIO-ORG  TCMU device >      0002 PQ: 0 ANSI: 5
> [  166.842571] scsi 8:0:0:3: Direct-Access     LIO-ORG  TCMU device >      0002 PQ: 0 ANSI: 5
> [  166.843482] sd 8:0:0:3: Attached scsi generic sg4 type 0
> [  166.843681] sd 7:0:0:3: Attached scsi generic sg5 type 0
> [  166.843706] sd 8:0:0:4: [sdd] 2097152 512-byte logical blocks: > (1.07 GB/1.00 GiB)
> [  166.843884] scsi 8:0:0:2: Direct-Access     LIO-ORG  TCMU device >      0002 PQ: 0 ANSI: 5
> [  166.843971] sd 8:0:0:4: [sdd] Write Protect is off
> [  166.843972] sd 8:0:0:4: [sdd] Mode Sense: 2f 00 00 00
> [  166.844127] scsi 7:0:0:2: Direct-Access     LIO-ORG  TCMU device >      0002 PQ: 0 ANSI: 5
> [  166.844232] sd 7:0:0:4: [sdc] 2097152 512-byte logical blocks: > (1.07 GB/1.00 GiB)
> [  166.844421] sd 8:0:0:4: [sdd] Write cache: enabled, read cache: > enabled, doesn't support DPO or FUA
> [  166.844566] sd 7:0:0:4: [sdc] Write Protect is off
> [  166.844568] sd 7:0:0:4: [sdc] Mode Sense: 2f 00 00 00
> [  166.844846] sd 8:0:0:2: Attached scsi generic sg6 type 0
> [  166.845147] sd 7:0:0:4: [sdc] Write cache: enabled, read cache: > enabled, doesn't support DPO or FUA
> [  166.845188] sd 8:0:0:4: [sdd] Optimal transfer size 65536 bytes
> [  166.845527] sd 7:0:0:2: Attached scsi generic sg7 type 0
> [  166.845678] sd 8:0:0:3: [sde] 2097152 512-byte logical blocks: > (1.07 GB/1.00 GiB)
> [  166.845785] scsi 8:0:0:1: Direct-Access     LIO-ORG  TCMU device >      0002 PQ: 0 ANSI: 5
> [  166.845799] sd 7:0:0:4: [sdc] Optimal transfer size 65536 bytes
> [  166.845931] sd 8:0:0:3: [sde] Write Protect is off
> [  166.845933] sd 8:0:0:3: [sde] Mode Sense: 2f 00 00 00
> [  166.846424] scsi 7:0:0:1: Direct-Access     LIO-ORG  TCMU device >      0002 PQ: 0 ANSI: 5
> [  166.846552] sd 8:0:0:3: [sde] Write cache: enabled, read cache: > enabled, doesn't support DPO or FUA
> [  166.846708] sd 7:0:0:3: [sdf] 2097152 512-byte logical blocks: > (1.07 GB/1.00 GiB)
> [  166.847024] sd 8:0:0:1: Attached scsi generic sg8 type 0
> [  166.847029] sd 7:0:0:3: [sdf] Write Protect is off
> [  166.847031] sd 7:0:0:3: [sdf] Mode Sense: 2f 00 00 00
> [  166.847043] sd 8:0:0:3: [sde] Optimal transfer size 65536 bytes
> [  166.847133] sd 8:0:0:2: [sdg] 2097152 512-byte logical blocks: > (1.07 GB/1.00 GiB)
> [  166.849212] sd 8:0:0:2: [sdg] Write Protect is off
> [  166.849214] sd 8:0:0:2: [sdg] Mode Sense: 2f 00 00 00
> [  166.849711] sd 7:0:0:3: [sdf] Write cache: enabled, read cache: > enabled, doesn't support DPO or FUA
> [  166.849718] sd 7:0:0:1: Attached scsi generic sg9 type 0
> [  166.849721] sd 7:0:0:2: [sdh] 2097152 512-byte logical blocks: > (1.07 GB/1.00 GiB)
> [  166.853296] sd 8:0:0:2: [sdg] Write cache: enabled, read cache: > enabled, doesn't support DPO or FUA
> [  166.853721] sd 8:0:0:2: [sdg] Optimal transfer size 65536 bytes
> [  166.853810] sd 7:0:0:2: [sdh] Write Protect is off
> [  166.853812] sd 7:0:0:2: [sdh] Mode Sense: 2f 00 00 00
> [  166.854026] sd 7:0:0:3: [sdf] Optimal transfer size 65536 bytes
> [  166.854431] sd 7:0:0:2: [sdh] Write cache: enabled, read cache: > enabled, doesn't support DPO or FUA
> [  166.854625] sd 8:0:0:1: [sdi] 2097152 512-byte logical blocks: > (1.07 GB/1.00 GiB)
> [  166.854898] sd 8:0:0:1: [sdi] Write Protect is off
> [  166.854900] sd 8:0:0:1: [sdi] Mode Sense: 2f 00 00 00
> [  166.855022] sd 7:0:0:2: [sdh] Optimal transfer size 65536 bytes
> [  166.855465] sd 8:0:0:1: [sdi] Write cache: enabled, read cache: > enabled, doesn't support DPO or FUA
> [  166.855578] sd 7:0:0:1: [sdj] 2097152 512-byte logical blocks: > (1.07 GB/1.00 GiB)
> [  166.855845] sd 7:0:0:1: [sdj] Write Protect is off
> [  166.855847] sd 7:0:0:1: [sdj] Mode Sense: 2f 00 00 00
> [  166.855978] sd 8:0:0:1: [sdi] Optimal transfer size 65536 bytes
> [  166.856305] sd 7:0:0:1: [sdj] Write cache: enabled, read cache: > enabled, doesn't support DPO or FUA
> [  166.856701] sd 7:0:0:1: [sdj] Optimal transfer size 65536 bytes
> [  166.859624] sd 8:0:0:4: [sdd] Attached SCSI disk
> [  166.861304] sd 7:0:0:4: [sdc] Attached SCSI disk
> [  166.864409] sd 8:0:0:3: [sde] Attached SCSI disk
> [  166.864833] sd 7:0:0:3: [sdf] Attached SCSI disk
> [  166.867906] sd 8:0:0:2: [sdg] Attached SCSI disk
> [  166.868446] sd 8:0:0:1: [sdi] Attached SCSI disk
> [  166.871588] sd 7:0:0:1: [sdj] Attached SCSI disk
> [  166.871773] sd 7:0:0:2: [sdh] Attached SCSI disk
> ```

In the output above you will find **8 x SCSI disks** recognized. The storage server is mapping **4 x LUNs** to this node, AND the node has **2  x PATHs** to each LUN. The OS recognizes each path to each device as 1 SCSI device.
在上面的输出中，您将发现8个已识别的SCSI磁盘。存储服务器正在将4个LUN映射到此节点，并且该节点具有到每个LUN的2个PATH。操作系统将每个设备的每个路径识别为1个SCSI设备。

> You will find different output depending on the storage server your node is mapping the LUNs from, and the amount of LUNs being mapped as well.
> 根据节点映射LUN的存储服务器以及映射的LUN数量的不同，您会发现不同的输出。 

Although not the objective of this session, let’s find the 4 mapped LUNs using multipath-tools.
尽管这不是本课程的目标，但让我们使用multipath-tools查找4个映射的LUN。 

> You will find further details about multipath in “Device Mapper Multipathing” session of this same guide.
> 您将在本指南的“Device Mapper Multipathing”会话中找到有关多路径的更多详细信息。 

```auto
$ apt-get install multipath-tools
$ sudo multipath -r
$ sudo multipath -ll
mpathd (360014051a042fb7c41c4249af9f2cfbc) dm-3 LIO-ORG,TCMU device
size=1.0G features='0' hwhandler='0' wp=rw
|-+- policy='service-time 0' prio=1 status=active
| `- 7:0:0:4 sde 8:64  active ready running
`-+- policy='service-time 0' prio=1 status=enabled
  `- 8:0:0:4 sdc 8:32  active ready running
mpathc (360014050d6871110232471d8bcd155a3) dm-2 LIO-ORG,TCMU device
size=1.0G features='0' hwhandler='0' wp=rw
|-+- policy='service-time 0' prio=1 status=active
| `- 7:0:0:3 sdf 8:80  active ready running
`-+- policy='service-time 0' prio=1 status=enabled
  `- 8:0:0:3 sdd 8:48  active ready running
mpathb (360014051f65c6cb11b74541b703ce1d4) dm-1 LIO-ORG,TCMU device
size=1.0G features='0' hwhandler='0' wp=rw
|-+- policy='service-time 0' prio=1 status=active
| `- 7:0:0:2 sdh 8:112 active ready running
`-+- policy='service-time 0' prio=1 status=enabled
  `- 8:0:0:2 sdg 8:96  active ready running
mpatha (36001405b816e24fcab64fb88332a3fc9) dm-0 LIO-ORG,TCMU device
size=1.0G features='0' hwhandler='0' wp=rw
|-+- policy='service-time 0' prio=1 status=active
| `- 7:0:0:1 sdj 8:144 active ready running
`-+- policy='service-time 0' prio=1 status=enabled
  `- 8:0:0:1 sdi 8:128 active ready running
```

Now it is much easier to understand each recognized SCSI device and common  paths to same LUNs in the storage server. With the output above one can  easily see that:
现在，理解每个已识别的SCSI设备以及存储服务器中相同LUN的公共路径要容易得多。从上面的输出可以很容易地看到： 

- mpatha device

   (/dev/mapper/mpatha) is a multipath device for:

  
  mpatha设备（/dev/mapper/mpatha）是一个多路径设备，用于： 

  - /dev/sdj
  - /dev/dsi

- mpathb device

   (/dev/mapper/mpathb) is a multipath device for:

  
  mpathb设备（/dev/mapper/mpathb）是一个多路径设备，用于： 

  - /dev/sdh
  - /dev/dsg

- mpathc device

   (/dev/mapper/mpathc) is a multipath device for:

  
  mpathc设备（/dev/mapper/mpathc）是一个多路径设备，用于： 

  - /dev/sdf
  - /dev/sdd

- mpathd device

   (/dev/mapper/mpathd) is a multipath device for:

  
  mpathd设备（/dev/mapper/mpathd）是一个多路径设备，用于： 

  - /dev/sde
  - /dev/sdc

> **Do not use this in production** without checking appropriate multipath configuration options in the **Device Mapper Multipathing** session. The *default multipath configuration* is less than optimal for regular usage.
> 如果未在设备映射器多路径会话中检查相应的多路径配置选项，请勿在生产中使用此选项。默认的多路径配置对于常规使用来说不是最佳的。

Finally, to access the LUN (or remote iSCSI disk) you will:
最后，要访问LUN（或远程iSCSI磁盘），您需要： 

- If accessing through a single network interface:
  如果通过单个网络接口访问： 
  - access it through /dev/sdX where X is a letter given by the OS
    通过/dev/sdX访问它，其中X是操作系统给出的字母 
- If accessing through multiple network interfaces:
  如果通过多个网络接口访问： 
  - configure multipath and access the device through /dev/mapper/X
    配置多路径并通过/dev/mapper/X访问设备 

For everything else, the created devices are block devices and all commands used with local disks should work the same way:
对于其他所有内容，创建的设备都是块设备，所有用于本地磁盘的命令都应以相同的方式工作： 

- Creating a partition: 创建一个分区： 

```auto
$ sudo fdisk /dev/mapper/mpatha

Welcome to fdisk (util-linux 2.34).
Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table.
Created a new DOS disklabel with disk identifier 0x92c0322a.

Command (m for help): p
Disk /dev/mapper/mpatha: 1 GiB, 1073741824 bytes, 2097152 sectors
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 65536 bytes
Disklabel type: dos
Disk identifier: 0x92c0322a

Command (m for help): n
Partition type
   p   primary (0 primary, 0 extended, 4 free)
   e   extended (container for logical partitions)
Select (default p): p
Partition number (1-4, default 1):
First sector (2048-2097151, default 2048):
Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-2097151, default 2097151):

Created a new partition 1 of type 'Linux' and of size 1023 MiB.

Command (m for help): w
The partition table has been altered.
```

- Creating a filesystem: 创建一个文件系统： 

```auto
$ sudo mkfs.ext4 /dev/mapper/mpatha-part1
mke2fs 1.45.5 (07-Jan-2020)
Creating filesystem with 261888 4k blocks and 65536 inodes
Filesystem UUID: cdb70b1e-c47c-47fd-9c4a-03db6f038988
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done
```

- Mounting the block device:
  安装块设备： 

```auto
$ sudo mount /dev/mapper/mpatha-part1 /mnt
```

- Accessing the data: 搜索数据： 

```auto
$ ls /mnt
lost+found
```

Make sure to read other important sessions in Ubuntu Server Guide to follow up with concepts explored in this one.
请务必阅读Ubuntu服务器指南中的其他重要课程，以跟进本文中探索的概念。 

## References 引用 

1. [iscsid iscsid的](https://linux.die.net/man/8/iscsid)
2. [iscsi.conf](https://linux.die.net/man/5/iscsi.conf)
3. [iscsid.conf](https://github.com/open-iscsi/open-iscsi/blob/master/etc/iscsid.conf)
4. [iscsi.service](https://github.com/open-iscsi/open-iscsi/blob/master/etc/systemd/iscsi.service.template)
5. [iscsid.service](https://github.com/open-iscsi/open-iscsi/blob/master/etc/systemd/iscsid.service.template)
6. [Open-iSCSI Open—iSCSI的](http://www.open-iscsi.com/)
7. [Debian Open-iSCSI Debian Open—iSCSI系统](http://wiki.debian.org/SAN/iSCSI/open-iscsi)

# Configuring device mapper multipathing 配置设备映射程序多路径 

It is recommended that you first read the [device mapper multipathing introduction](https://ubuntu.com/server/docs/introduction-to-device-mapper-multipathing) if you are unfamiliar with the concepts and terms. For consistency, we refer to device mapper multipathing as **multipath**.
如果您不熟悉设备映射程序多路径的概念和术语，建议您先阅读这些内容。为了保持一致性，我们将设备映射器多路径称为多路径。

Multipath usually works out-of-the-box with most common storages. This doesn’t  mean the default configuration variables should be used in production:  they don’t treat important parameters your storage might need.
多路径通常与大多数常见的存储一起开箱即用。这并不意味着默认配置变量应该在生产中使用：它们不处理存储可能需要的重要参数。 

It’s a good idea to consult your storage manufacturer’s install guide for  the Linux Multipath configuration options. Storage vendors often provide the most adequate options for Linux, including minimal versions  required for kernel and multipath-tools.
最好查阅存储制造商的安装指南以了解Linux多路径配置选项。存储供应商通常为Linux提供最合适的选项，包括内核和多路径工具所需的最低版本。 

Default multipath configuration values can be overridden by editing the `/etc/multipath.conf` file and restarting the `multipathd` service. This page provides information on parsing and modifying the `multipath.conf` file.
可以通过编辑 `/etc/multipath.conf` 文件并重新启动 `multipathd` 服务来覆盖默认的多路径配置值。本页提供有关解析和修改 `multipath.conf` 文件的信息。

## Configuration file overview 配置文件概述 

The `multipath.conf` configuration file contains entries of the form:
 `multipath.conf` 配置文件包含以下格式的条目：

```auto
<section> {
       <attribute> <value>
       ...
       <subsection> {
              <attribute> <value>
              ...
       }
}
```

The following keywords are recognised:
识别以下关键字： 

- **`defaults`**: Defines default values for attributes used whenever no values are given in the appropriate device or multipath sections.
   `defaults` ：定义当在适当的设备或多路径部分中没有给出值时使用的属性的默认值。
- **`blacklist`**: Defines which devices should be excluded from the multipath topology discovery.
   `blacklist` ：定义应从多路径拓扑发现中排除哪些设备。
- **`blacklist_exceptions`**: Defines which devices should be included in the multipath topology discovery, despite being listed in the blacklist section.
   `blacklist_exceptions` ：定义哪些设备应包括在多路径拓扑发现中，尽管它们已列在黑名单部分中。
- **`multipaths`**: Defines the multipath topologies. They are indexed by a World Wide  Identifier (WWID). Attributes set in this section take precedence **over all others**.
   `multipaths` ：定义多路径拓扑。它们由万维网标识符（WWID）索引。本节中设置的属性优先于所有其他属性。
- **`devices`**: Defines the device-specific settings. Devices are identified by vendor, product, and revision.
   `devices` ：定义特定于设备的设置。器械按供应商、产品和版本识别。
- **`overrides`**: This section defines values for attributes that should override the device-specific settings for all devices.
   `overrides` ：此部分定义应覆盖所有设备的设备特定设置的属性值。

## Configuration file defaults 配置文件默认值 

Currently, the multipath configuration file ONLY includes a minor `defaults` section that sets the `user_friendly_names` parameter to ‘yes’:
当前，多路径配置文件仅包含一个次要的 `defaults` 部分，用于将 `user_friendly_names` 参数设置为“yes”：

```plaintext
defaults {
    user_friendly_names yes
}
```

This overwrites the default value of the `user_friendly_names` parameter.
这将覆盖 `user_friendly_names` 参数的默认值。

All the multipath attributes that can be set in the `defaults` section of the `multipath.conf` file can be found [in the man pages](https://manpages.ubuntu.com/manpages/en/man5/multipath.conf.5.html#defaults section) with an explanation of what they mean. The attributes are:
可以在手册页中找到可以在 `multipath.conf` 文件的 `defaults` 部分中设置的所有多路径属性，并解释了它们的含义。这些属性是：

- `verbosity`
- `polling_interval`
- `max_polling_interval`
- `reassign_maps`
- `multipath_dir`
- `path_selector`
- `path_grouping_policy`
- `uid_attrs`
- `uid_attribute`
- `getuid_callout`
- `prio`
- `prio_args`
- `features`
- `path_checker`
- `alias_prefix`
- `failback`
- `rr_min_io`
- `rr_min_io_rq`
- `max_fds`
- `rr_weight`
- `no_path_retry`
- `queue_without_daemon`
- `checker_timeout`
- `flush_on_last_del`
- `user_friendly_names`
- `fast_io_fail_tmo`
- `dev_loss_tmo`
- `bindings_file`
- `wwids_file`
- `prkeys_file`
- `log_checker_err`
- `reservation_key`
- `all_tg_pt`
- `retain_attached_hw_handler`
- `detect_prio`
- `detect_checker`
- `force_sync`
- `strict_timing`
- `deferred_remove`
- `partition_delimiter`
- `config_dir`
- `san_path_err_threshold`
- `san_path_err_forget_rate`
- `san_path_err_recovery_time`
- `marginal_path_double_failed_time`
- `marginal_path_err_sample_time`
- `marginal_path_err_rate_threshold`
- `marginal_path_err_recheck_gap_time`
- `delay_watch_checks`
- `delay_wait_checks`
- `marginal_pathgroups`
- `find_multipaths`
- `find_multipaths_timeout`
- `uxsock_timeout`
- `retrigger_tries`
- `retrigger_delay`
- `missing_uev_wait_timeout`
- `skip_kpartx`
- `disable_changed_wwids`
- `remove_retries`
- `max_sectors_kb`
- `ghost_delay`
- `enable_foreign`

> **Note**: 注意：
>  Previously, the `multipath-tools` project provided a complete configuration file with all the most  commonly used options for each of the most-used storage devices.  Currently, you can see all those default options by running `sudo multipath -t`. This will dump a used configuration file including all the embedded default options.
>  以前， `multipath-tools` 项目提供了一个完整的配置文件，其中包含每个最常用存储设备的所有最常用选项。目前，您可以通过运行 `sudo multipath -t` 来查看所有这些默认选项。这将转储包含所有嵌入默认选项的已使用配置文件。

## Configuration file blacklist and exceptions 配置文件黑名单和异常 

The blacklist section is used to exclude specific devices from the  multipath topology. It is most commonly used to exclude local disks,  non-multipathed devices, or non-disk devices.
黑名单部分用于从多路径拓扑中排除特定设备。它最常用于排除本地磁盘、非多路径设备或非磁盘设备。 

### By `devnode` 通过 `devnode` 

The default blacklist consists of the regular expressions `"^(ram|zram|raw|loop|fd|md|dm-|sr|scd|st|dcssblk)[0-9]"` and `"^(td|hd|vd)[a-z]"`. This causes virtual devices, non-disk devices, and some other device types to be excluded from multipath handling by default.
默认黑名单由正则表达式 `"^(ram|zram|raw|loop|fd|md|dm-|sr|scd|st|dcssblk)[0-9]"` 和 `"^(td|hd|vd)[a-z]"` 组成。这会导致虚拟设备、非磁盘设备和其他一些设备类型默认情况下被排除在多路径处理之外。

```plaintext
blacklist {
    devnode "^(ram|zram|raw|loop|fd|md|dm-|sr|scd|st|dcssblk)[0-9]"
    devnode "^(td|hd|vd)[a-z]"
    devnode "^cciss!c[0-9]d[0-9]*"
}
```

### By `wwid` 通过 `wwid` 

Regular expression for the World Wide Identifier of a device to be excluded/included
要排除/包含的设备的全球通用标识符的正则表达式 

### By device 由设备 

Subsection for the device description. This subsection recognises the `vendor` and `product` keywords. Both are regular expressions.
设备描述的子部分。本小节识别 `vendor` 和 `product` 关键字。两者都是正则表达式。

```plaintext
device {
    vendor "LENOVO"
    product "Universal Xport"
}
```

### By property 购物车旗下物业旗下 

Regular expression for an udev property. All devices that have matching udev  properties will be excluded/included. The handling of the property  keyword is special, because devices must have at least one whitelisted  udev property; otherwise they’re treated as blacklisted, and the message “blacklisted, udev property missing” is displayed in the logs.
udev属性的正则表达式。将排除/包括具有匹配udev属性的所有设备。对property关键字的处理是特殊的，因为设备必须至少有一个列入白名单的udev属性;否则它们将被视为列入黑名单，并在日志中显示消息“blacklisted，udev property missing”。 

### Blacklist by protocol 按协议列出黑名单 

The protocol strings that multipath recognises are `scsi:fcp`, `scsi:spi`, `scsi:ssa`, `scsi:sbp`, `scsi:srp`, `scsi:iscsi`, `scsi:sas`, `scsi:adt`, `scsi:ata`, `scsi:unspec`, `ccw`, `cciss`, `nvme`, and `undef`. The protocol that a path is using can be viewed by running:
多路径识别的协议字符串为 `scsi:fcp` 、 `scsi:spi` 、 `scsi:ssa` 、 `scsi:sbp` 、 `scsi:srp` 、 `scsi:iscsi` 、 `scsi:sas` 、 `scsi:adt` 、 `scsi:ata` 、 `scsi:unspec` 、 `ccw` 、 `cciss` 、 `nvme` 和 `undef` 。可以通过运行以下命令查看路径正在使用的协议：

```bash
multipathd show paths format "%d %P"
```

### Blacklist exceptions 黑名单例外 

The `blacklist_exceptions` section is used to revert the actions of the blacklist section. This  allows one to selectively include (“whitelist”) devices which would  normally be excluded via the blacklist section.
 `blacklist_exceptions` 部分用于恢复黑名单部分的操作。这允许选择性地包括（“白名单”）通常经由黑名单部分被排除的设备。

```plaintext
blacklist_exceptions {
    property "(SCSI_IDENT_|ID_WWN)"
}
```

> **Note**: 注意：
>  A common use is to blacklist “everything” using a catch-all regular expression, and create specific `blacklist_exceptions` entries for those devices that should be handled by `multipath-tools`.
>  一个常见的用法是使用一个catch-all正则表达式将“所有内容”列入黑名单，并为那些应该由 `multipath-tools` 处理的设备创建特定的 `blacklist_exceptions` 条目。

## Configuration file multipath section 配置文件多路径节 

The `multipaths` section allows setting attributes of **multipath maps**. The attributes set via the multipaths section (see list below) take  precedence over all other configuration settings, including those from  the overrides section.
 `multipaths` 部分允许设置多路径映射的属性。通过多路径部分设置的属性（参见下面的列表）优先于所有其他配置设置，包括来自覆盖部分的设置。

The only recognised attribute for the multipaths section is the multipath  subsection. If there is more than one multipath subsection matching a  given WWID, the contents of these sections are merged, and settings from later entries take precedence.
多路径部分的唯一公认属性是多路径子部分。如果有多个多路径子部分与给定的WWID匹配，则合并这些部分的内容，后面条目的设置优先。 

The multipath subsection recognises the following attributes:
多路径子部分识别以下属性： 

- `wwid`: (Mandatory) World Wide Identifier. Detected multipath maps are matched against this attribute. Note that, unlike the `wwid` attribute in the blacklist section, this is not a regular expression or a substring; WWIDs must match exactly inside the multipaths section.
   `wwid` ：（必填）全球通用标识符。检测到的多路径映射与此属性匹配。请注意，与blacklist部分中的 `wwid` 属性不同，这不是正则表达式或子字符串; WWID必须在multipaths部分中完全匹配。
- `alias`: Symbolic name for the multipath map. This takes precedence over an entry for the same WWID in the `bindings_file`.
   `alias` ：多路径映射的符号名称。这优先于 `bindings_file` 中相同WWID的条目。

### Optional attributes 可选属性 

The following attributes are optional; if not set, the default values are taken from the overrides, devices, or [defaults section](https://manpages.ubuntu.com/manpages/en/man5/multipath.conf.5.html#defaults section):
以下属性是可选的;如果未设置，则默认值取自覆盖、设备或默认值部分：

- `path_grouping_policy`
- `path_selector`
- `prio`
- `prio_args`
- `failback`
- `rr_weight`
- `no_path_retry`
- `rr_min_io`
- `rr_min_io_rq`
- `flush_on_last_del`
- `features`
- `reservation_key`
- `user_friendly_names`
- `deferred_remove`
- `san_path_err_threshold`
- `san_path_err_forget_rate`
- `san_path_err_recovery_time`
- `marginal_path_err_sample_time`
- `marginal_path_err_rate_threshold`
- `marginal_path_err_recheck_gap_time`
- `marginal_path_double_failed_time`
- `delay_watch_checks`
- `delay_wait_checks`
- `skip_kpartx`
- `max_sectors_kb`
- `ghost_delay`

### Example 例如 

```plaintext
multipaths {
    multipath {
        wwid                    3600508b4000156d700012000000b0000
        alias                   yellow
        path_grouping_policy    multibus
        path_selector           "round-robin 0"
        failback                manual
        rr_weight               priorities
        no_path_retry           5
    }
    multipath {
        wwid                    1DEC_____321816758474
        alias                   red
    }
}
```

## Configuration file devices section 配置文件设备部分 

`multipath-tools` has a built-in **device table** with reasonable defaults for more than 100 known multipath-capable storage devices. The `devices` section can be used to override these settings. If there are multiple  matches for a given device, the attributes of all matching entries are  applied to it. If an attribute is specified in several matching device  subsections, later entries take precedence.
 `multipath-tools` 有一个内置的设备表，为100多个已知的支持多路径的存储设备提供了合理的默认值。 `devices` 部分可用于覆盖这些设置。如果给定设备有多个匹配项，则所有匹配项的属性都将应用于该设备。如果在多个匹配设备子部分中指定了一个属性，则后面的条目优先。

The only recognised attribute for the `devices` section is the `device` subsection. Devices detected in the system are matched against the  device entries using the vendor, product, and revision fields.
 `devices` 部分的唯一可识别属性是 `device` 子部分。系统中检测到的设备将与使用供应商、产品和版本字段的设备条目进行匹配。

The vendor, product, and revision fields that multipath or `multipathd` detect for devices in a system depend on the device type. For SCSI  devices, they correspond to the respective fields of the “SCSI INQUIRY”  page. In general, the command `multipathd show paths format "%d %s"` command can be used to see the detected properties for all devices in the system.
多路径或 `multipathd` 为系统中的设备检测的供应商、产品和版本字段取决于设备类型。对于SCSI设备，它们对应于“SCSI查询”页面的各个字段。通常，命令 `multipathd show paths format "%d %s"` 命令可用于查看系统中所有设备的检测属性。

The device subsection recognises the following attributes:
器械小节确认以下属性： 

1. **`vendor`**: (Mandatory) Regular expression to match the vendor name.
    `vendor` ：（必选）匹配供应商名称的正则表达式。

2. **`product`**: (Mandatory) Regular expression to match the product name.
    `product` ：（必选）正则表达式匹配产品名称。

3. **`revision`**: Regular expression to match the product revision.
    `revision` ：匹配产品版本的正则表达式。

4. **`product_blacklist`**: Products with the given vendor matching this string are blacklisted.
    `product_blacklist` ：给定供应商与此字符串匹配的产品被列入黑名单。

5. **`alias_prefix`**: The `user_friendly_names` prefix to use for this device type, instead of the default `mpath`.
    `alias_prefix` ：用于此设备类型的 `user_friendly_names` 前缀，而不是默认的 `mpath` 。

6. `hardware_handler`

   : The hardware handler to use for this device type. The following  hardware handlers are implemented (all of these are hardware-dependent):

   
    `hardware_handler` ：用于此设备类型的硬件处理程序。实现了以下硬件处理程序（所有这些都依赖于硬件）： 

   - **`1 emc`**: Hardware handler for DGC class arrays as CLARiiON CX/AX and EMC VNX and Unity families.
      `1 emc` ：DGC类阵列（如CLARiiON CX/AX和EMC VNX以及Unity系列）的硬件处理程序。
   - **`1 rdac`**: Hardware handler for LSI / Engenio / NetApp RDAC class as NetApp  SANtricity E/EF Series, and OEM arrays from IBM DELL SGI STK and SUN.
      `1 rdac` ：用于LSI / Engenio /PSDAC类的硬件处理程序，如PSDSANtricity E/EF系列，以及来自IBM DELL SGI STK和SUN的OEM阵列。
   - **`1 hp_sw`**: Hardware handler for HP/COMPAQ/DEC HSG80 and MSA/HSV arrays with Active/Standby mode exclusively.
      `1 hp_sw` ：HP/COMPAQ/DEC HSG 80和MSA/HSV阵列的硬件处理程序，仅支持主/备用模式。
   - **`1 alua`**: Hardware handler for SCSI-3 ALUA-compatible arrays.
      `1 alua` ：SCSI-3 SATA兼容阵列的硬件处理程序。
   - **`1 ana`**: Hardware handler for NVMe ANA-compatible arrays.
      `1 ana` ：NVMe ANA兼容阵列的硬件处理程序。

### Optional attributes 可选属性 

The following attributes are optional – if not set, the default values are taken from the defaults section:
以下属性是可选的-如果未设置，则默认值取自defaults部分： 

- `path_grouping_policy`
- `uid_attribute`
- `getuid_callout`
- `path_selector`
- `path_checker`
- `prio`
- `prio_args`
- `features`
- `failback`
- `rr_weight`
- `no_path_retry`
- `rr_min_io`
- `rr_min_io_rq`
- `fast_io_fail_tmo`
- `dev_loss_tmo`
- `flush_on_last_del`
- `user_friendly_names`
- `retain_attached_hw_handler`
- `detect_prio`
- `detect_checker`
- `deferred_remove`
- `san_path_err_threshold`
- `san_path_err_forget_rate`
- `san_path_err_recovery_time`
- `marginal_path_err_sample_time`
- `marginal_path_err_rate_threshold`
- `marginal_path_err_recheck_gap_time`
- `marginal_path_double_failed_time`
- `delay_watch_checks`
- `delay_wait_checks`
- `skip_kpartx`
- `max_sectors_kb`
- `ghost_delay`
- `all_tg_pt`

### Example 例如 

```plaintext
devices {
    device {
        vendor "3PARdata"
        product "VV"
        path_grouping_policy "group_by_prio"
        hardware_handler "1 alua"
        prio "alua"
        failback "immediate"
        no_path_retry 18
        fast_io_fail_tmo 10
        dev_loss_tmo "infinity"
    }
    device {
        vendor "DEC"
        product "HSG80"
        path_grouping_policy "group_by_prio"
        path_checker "hp_sw"
        hardware_handler "1 hp_sw"
        prio "hp_sw"
        no_path_retry "queue"
    }
}
```

# Multipath configuration examples 多路径配置示例 

Before moving on with this section we suggesting reading or being familiar with the topics covered in:
在继续本节之前，我们建议您阅读或熟悉以下内容所涵盖的主题： 

1. [Introduction to device mapper multipathing
    设备映射程序多路径简介](https://ubuntu.com/server/docs/introduction-to-device-mapper-multipathing)
2. [Configuration options and overview
    配置选项和概述](https://ubuntu.com/server/docs/configuring-device-mapper-multipathing)

For consistency with those sections, we will refer here to device mapper multipathing as **multipath**.
为了与这些部分保持一致，我们在这里将设备映射器多路径称为多路径。

## Basic setup 基本设置 

Before setting up multipath on your system, ensure that your system has been updated and includes the `multipath-tools` package. If you want to boot from the storage area network (SAN), then the `multipath-tools-boot` package is also required.
在您的系统上设置多路径之前，请确保您的系统已更新并包含 `multipath-tools` 软件包。如果您希望从存储区域网络（SAN）进行靴子，则还需要 `multipath-tools-boot` 软件包。

A very simple `/etc/multipath.conf` file exists, as explained in [the configuration overview](https://ubuntu.com/server/docs/configuring-device-mapper-multipathing). All attributes not declared in `multipath.conf` are taken from the `multipath-tools` internal database and its internal blacklist.
存在一个非常简单的 `/etc/multipath.conf` 文件，如配置概述中所述。所有未在 `multipath.conf` 中声明的属性都取自 `multipath-tools` 内部数据库及其内部黑名单。

The **internal attributes** database can be acquired by running the following on the command line:
可以通过在命令行上运行以下命令来获取内部属性数据库：

```bash
sudo multipath -t
```

Multipath usually works out-of-the-box with most common storages. This **does not mean** the default configuration variables should be used in production: the  default variables don’t treat important parameters your storage might  need.
多路径通常与大多数常见的存储一起开箱即用。这并不意味着默认配置变量应该在生产中使用：默认变量不处理存储可能需要的重要参数。

With the internal attributes (described above), and the example below, you will likely be able to create your `/etc/multipath.conf` file by squashing the code blocks below. Make sure to read the `defaults` section attribute comments and make any changes based on what your environment needs.
使用内部属性（如上所述）和下面的示例，您可能能够通过压缩下面的代码块来创建 `/etc/multipath.conf` 文件。请确保阅读 `defaults` 部分属性注释，并根据您的环境需要进行任何更改。

### Example of a defaults section 默认部分的示例 

```auto
defaults {
    #
    # name    : polling_interval
    # scope   : multipathd
    # desc    : interval between two path checks in seconds. For
    #           properly functioning paths, the interval between checks
    #           will gradually increase to (4 * polling_interval).
    # values  : n > 0
    # default : 5
    #
    polling_interval 10
    
    #
    # name    : path_selector
    # scope   : multipath & multipathd
    # desc    : the default path selector algorithm to use
    #           these algorithms are offered by the kernel multipath target
    # values  : "round-robin 0"  = Loop through every path in the path group,
    #                              sending the same amount of IO to each.
    #           "queue-length 0" = Send the next bunch of IO down the path
    #                              with the least amount of outstanding IO.
    #           "service-time 0" = Choose the path for the next bunch of IO
    #                              based on the amount of outstanding IO to
    #                              the path and its relative throughput.
    # default : "service-time 0"
    #
    path_selector "round-robin 0"
    
    #
    # name    : path_grouping_policy
    # scope   : multipath & multipathd
    # desc    : the default path grouping policy to apply to unspecified
    #           multipaths
    # values  : failover           = 1 path per priority group
    #           multibus           = all valid paths in 1 priority group
    #           group_by_serial    = 1 priority group per detected serial
    #                                number
    #           group_by_prio      = 1 priority group per path priority
    #                                value
    #           group_by_node_name = 1 priority group per target node name
    # default : failover
    #
    path_grouping_policy multibus
    
    #
    # name    : uid_attribute
    # scope   : multipath & multipathd
    # desc    : the default udev attribute from which the path
    #       identifier should be generated.
    # default : ID_SERIAL
    #
    uid_attribute "ID_SERIAL"
        
    #
    # name    : getuid_callout
    # scope   : multipath & multipathd
    # desc    : the default program and args to callout to obtain a unique
    #           path identifier. This parameter is deprecated.
    #           This parameter is deprecated, superseded by uid_attribute
    # default : /lib/udev/scsi_id --whitelisted --device=/dev/%n
    #
    getuid_callout "/lib/udev/scsi_id --whitelisted --device=/dev/%n"
        
    #
    # name    : prio
    # scope   : multipath & multipathd
    # desc    : the default function to call to obtain a path
    #           priority value. The ALUA bits in SPC-3 provide an
    #           exploitable prio value for example.
    # default : const
    #
    # prio "alua"
        
    #
    # name    : prio_args
    # scope   : multipath & multipathd
    # desc    : The arguments string passed to the prio function
    #           Most prio functions do not need arguments. The
    #       datacore prioritizer need one.
    # default : (null)
    #
    # prio_args "timeout=1000 preferredsds=foo"
        
    #
    # name    : features
    # scope   : multipath & multipathd
    # desc    : The default extra features of multipath devices.
    #           Syntax is "num[ feature_0 feature_1 ...]", where `num' is the
    #           number of features in the following (possibly empty) list of
    #           features.
    # values  : queue_if_no_path = Queue IO if no path is active; consider
    #                              using the `no_path_retry' keyword instead.
    #           no_partitions    = Disable automatic partitions generation via
    #                              kpartx.
    # default : "0"
    #
    features    "0"
    #features   "1 queue_if_no_path"
    #features   "1 no_partitions"
    #features   "2 queue_if_no_path no_partitions"
        
    #
    # name    : path_checker, checker
    # scope   : multipath & multipathd
    # desc    : the default method used to determine the paths' state
    # values  : readsector0|tur|emc_clariion|hp_sw|directio|rdac|cciss_tur
    # default : directio
    #
    path_checker directio
        
    #
    # name    : rr_min_io
    # scope   : multipath & multipathd
    # desc    : the number of IO to route to a path before switching
    #           to the next in the same path group for the bio-based
    #           multipath implementation. This parameter is used for
    #           kernels version up to 2.6.31; newer kernel version
    #           use the parameter rr_min_io_rq
    # default : 1000
    #
    rr_min_io 100
        
    #
    # name    : rr_min_io_rq
    # scope   : multipath & multipathd
    # desc    : the number of IO to route to a path before switching
    #           to the next in the same path group for the request-based
    #           multipath implementation. This parameter is used for
    #           kernels versions later than 2.6.31.
    # default : 1
    #
    rr_min_io_rq 1
        
    #
    # name    : flush_on_last_del
    # scope   : multipathd
    # desc    : If set to "yes", multipathd will disable queueing when the
    #           last path to a device has been deleted.
    # values  : yes|no
    # default : no
    #
    flush_on_last_del yes
        
    #
    # name    : max_fds
    # scope   : multipathd
    # desc    : Sets the maximum number of open file descriptors for the
    #           multipathd process.
    # values  : max|n > 0
    # default : None
    #
    max_fds 8192
        
    #
    # name    : rr_weight
    # scope   : multipath & multipathd
    # desc    : if set to priorities the multipath configurator will assign
    #           path weights as "path prio * rr_min_io"
    # values  : priorities|uniform
    # default : uniform
    #
    rr_weight priorities
        
    #
    # name    : failback
    # scope   : multipathd
    # desc    : tell the daemon to manage path group failback, or not to.
    #           0 means immediate failback, values >0 means deffered
    #           failback expressed in seconds.
    # values  : manual|immediate|n > 0
    # default : manual
    #
    failback immediate
        
    #
    # name    : no_path_retry
    # scope   : multipath & multipathd
    # desc    : tell the number of retries until disable queueing, or
    #           "fail" means immediate failure (no queueing),
    #           "queue" means never stop queueing
    # values  : queue|fail|n (>0)
    # default : (null)
    #
    no_path_retry fail
        
    #
    # name    : queue_without_daemon
    # scope   : multipathd
    # desc    : If set to "no", multipathd will disable queueing for all
    #           devices when it is shut down.
    # values  : yes|no
    # default : yes
    queue_without_daemon no
        
    #
    # name    : user_friendly_names
    # scope   : multipath & multipathd
    # desc    : If set to "yes", using the bindings file
    #           /etc/multipath/bindings to assign a persistent and
    #           unique alias to the multipath, in the form of mpath<n>.
    #           If set to "no" use the WWID as the alias. In either case
    #           this be will be overriden by any specific aliases in this
    #           file.
    # values  : yes|no
    # default : no
    user_friendly_names yes
        
    #
    # name    : mode
    # scope   : multipath & multipathd
    # desc    : The mode to use for the multipath device nodes, in octal.
    # values  : 0000 - 0777
    # default : determined by the process
    mode 0644
        
    #
    # name    : uid
    # scope   : multipath & multipathd
    # desc    : The user id to use for the multipath device nodes. You
    #           may use either the numeric or symbolic uid
    # values  : <user_id>
    # default : determined by the process
    uid 0
        
    #
    # name    : gid
    # scope   : multipath & multipathd
    # desc    : The group id to user for the multipath device nodes. You
    #           may use either the numeric or symbolic gid
    # values  : <group_id>
    # default : determined by the process
    gid disk
       
    #
    # name    : checker_timeout
    # scope   : multipath & multipathd
    # desc    : The timeout to use for path checkers and prioritizers
    #           that issue scsi commands with an explicit timeout, in
    #           seconds.
    # values  : n > 0
    # default : taken from /sys/block/sd<x>/device/timeout
    checker_timeout 60
      
    #
    # name    : fast_io_fail_tmo
    # scope   : multipath & multipathd
    # desc    : The number of seconds the scsi layer will wait after a
    #           problem has been detected on a FC remote port before failing
    #           IO to devices on that remote port.
    # values  : off | n >= 0 (smaller than dev_loss_tmo)
    # default : determined by the OS
    fast_io_fail_tmo 5
       
    #
    # name    : dev_loss_tmo
    # scope   : multipath & multipathd
    # desc    : The number of seconds the scsi layer will wait after a
    #           problem has been detected on a FC remote port before
    #           removing it from the system.
    # values  : infinity | n > 0
    # default : determined by the OS
    dev_loss_tmo 120
        
    #
    # name    : bindings_file
    # scope   : multipath
    # desc    : The location of the bindings file that is used with
    #           the user_friendly_names option.
    # values  : <full_pathname>
    # default : "/var/lib/multipath/bindings"
    # bindings_file "/etc/multipath/bindings"
     
    #
    # name    : wwids_file
    # scope   : multipath
    # desc    : The location of the wwids file multipath uses to
    #           keep track of the created multipath devices.
    # values  : <full_pathname>
    # default : "/var/lib/multipath/wwids"
    # wwids_file "/etc/multipath/wwids"
      
    #
    # name    : reservation_key
    # scope   : multipath
    # desc    : Service action reservation key used by mpathpersist.
    # values  : <key>
    # default : (null)
    # reservation_key "mpathkey"
      
    #
    # name    : force_sync
    # scope   : multipathd
    # desc    : If set to yes, multipath will run all of the checkers in
    #           sync mode, even if the checker has an async mode.
    # values  : yes|no
    # default : no
    force_sync yes
        
    #
    # name    : config_dir
    # scope   : multipath & multipathd
    # desc    : If not set to an empty string, multipath will search
    #           this directory alphabetically for files ending in ".conf"
    #           and it will read configuration information from these
    #           files, just as if it was in /etc/multipath.conf
    # values  : "" or a fully qualified pathname
    # default : "/etc/multipath/conf.d"
       
    #
    # name    : delay_watch_checks
    # scope   : multipathd
    # desc    : If set to a value greater than 0, multipathd will watch
    #           paths that have recently become valid for this many
    #           checks.  If they fail again while they are being watched,
    #           when they next become valid, they will not be used until
    #           they have stayed up for delay_wait_checks checks.
    # values  : no|<n> > 0
    # default : no
    delay_watch_checks 12
        
    #
    # name    : delay_wait_checks
    # scope   : multipathd
    # desc    : If set to a value greater than 0, when a device that has
    #           recently come back online fails again within
    #           delay_watch_checks checks, the next time it comes back
    #           online, it will marked and delayed, and not used until
    #           it has passed delay_wait_checks checks.
    # values  : no|<n> > 0
    # default : no
    delay_wait_checks 12
    }
```

### Example of a multipaths section 多路径部分的示例 

> **Note**: 注意：
>  You can obtain the WWIDs for your LUNs by running: `multipath -ll`
>  您可以通过运行以下命令获取LUN的WWID： `multipath -ll` 
>  after the service `multipath-tools.service` has been restarted.
>  服务 `multipath-tools.service` 重新启动后。

```auto
multipaths {
    multipath {
        wwid 360000000000000000e00000000030001
        alias yellow
    }
    multipath {
        wwid 360000000000000000e00000000020001
        alias blue
    }
    multipath {
        wwid 360000000000000000e00000000010001
        alias red
    }
    multipath {
        wwid 360000000000000000e00000000040001
        alias green
    }
    multipath {
        wwid 360000000000000000e00000000050001
        alias purple
    }
}
```

### Example of a devices section 设备部分示例 

```auto
# devices {
#     device {
#         vendor "IBM"
#         product "2107900"
#         path_grouping_policy group_by_serial
#     }
# }
#
```

### Example of a blacklist section 黑名单部分示例 

```auto
# name    : blacklist
# scope   : multipath & multipathd
# desc    : list of device names to discard as not multipath candidates 
#
# Devices can be identified by their device node name "devnode",
# their WWID "wwid", or their vender and product strings "device"
# default : fd, hd, md, dm, sr, scd, st, ram, raw, loop, dcssblk
#
# blacklist {
#     wwid 26353900f02796769
#     devnode "^(ram|raw|loop|fd|md|dm-|sr|scd|st)[0-9]\*"
#     devnode "^hd[a-z]"
#     devnode "^dcssblk[0-9]\*"
#     device {
#         vendor DEC.\*
#         product MSA[15]00
#     }
# }
```

### Example of a blacklist exception section 黑名单例外部分示例 

```auto
# name    : blacklist_exceptions
# scope   : multipath & multipathd
# desc    : list of device names to be treated as multipath candidates
#           even if they are on the blacklist.
#
# Note: blacklist exceptions are only valid in the same class.
# It is not possible to blacklist devices using the devnode keyword
# and to exclude some devices of them using the wwid keyword.
# default : -
#
# blacklist_exceptions {
#        devnode "^dasd[c-d]+[0-9]\*"
#        wwid    "IBM.75000000092461.4d00.34"
#        wwid    "IBM.75000000092461.4d00.35"
#        wwid    "IBM.75000000092461.4d00.36"
# }
```

------

## Determining device mapper entries with dmsetup 使用dmsetup确定设备映射程序项 

You can use the `dmsetup` command to find out which device mapper entries match the multipathed  devices. The following command displays all the device mapper devices  and their major and minor numbers. The minor numbers determine the name  of the **dm** device. For example, a minor number of 1 corresponds to the `multipathd` device `/dev/dm-1`.
您可以使用 `dmsetup` 命令查找与多路径设备匹配的设备映射器条目。以下命令显示所有设备映射程序设备及其主设备号和次设备号。次要编号确定dm设备的名称。例如，次要编号1对应于 `multipathd` 设备 `/dev/dm-1` 。

```bash
$ sudo dmsetup ls
mpathb  (253:0)
mpatha  (253:1)

$ ls -lahd /dev/dm*
brw-rw---- 1 root disk 253, 0 Apr 27 14:49 /dev/dm-0
brw-rw---- 1 root disk 253, 1 Apr 27 14:47 /dev/dm-1
```

## Troubleshooting with the multipathd interactive console 使用multipathd交互式控制台进行故障排除 

The `multipathd -k` command is an interactive interface to the `multipathd` daemon. Running this command brings up an interactive multipath console where you can enter `help` to get a list of available commands, you can enter an interactive command, or you can enter Ctrl+D to quit.
 `multipathd -k` 命令是到 `multipathd` 守护进程的交互式接口。运行此命令将打开一个交互式多路径控制台，您可以在其中输入 `help` 以获取可用命令的列表，也可以输入交互式命令，或者输入 Ctrl + D 退出。

The `multipathd` interactive console can be used to troubleshoot problems with your  system. For example, the following command sequence displays the  multipath configuration, including the defaults, before exiting the  console.
 `multipathd` 交互式控制台可用于解决系统问题。例如，以下命令序列在退出控制台之前显示多路径配置（包括默认值）。

```bash
$ sudo multipathd -k
  > show config
  > CTRL-D
```

The following command sequence ensures that multipath has picked up any changes to the `multipath.conf`:
以下命令序列确保多路径已拾取对 `multipath.conf` 的任何更改：

```bash
$ sudo multipathd -k
> reconfigure
> CTRL-D
```

Use the following command sequence to ensure that the path checker is working properly:
使用以下命令序列确保路径检查器正常工作： 

```bash
$ sudo multipathd -k
> show paths
> CTRL-D
```

Commands can also be streamed into `multipathd` using STDIN like so:
也可以使用STDIN将命令流式传输到 `multipathd` 中，如下所示：

```bash
$ echo 'show config' | sudo multipathd -k
```

------
