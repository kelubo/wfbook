# Ubuntu 虚拟化与容器工具
# VM tools in the Ubuntu space Ubuntu空间中的VM工具 

Let’s take a look at some of the major tools and technologies available in  the Ubuntu virtualization stack, in order of increasing abstraction.
让我们来看看Ubuntu虚拟化堆栈中可用的一些主要工具和技术，以增加抽象的顺序。 

### KVM

**Abstraction layer**: Hardware virtualization
抽象层：硬件虚拟化

[Kernel-Based Virtual Machine (KVM)](https://www.linux-kvm.org/page/Main_Page) is a Linux kernel module that enables hardware-assisted virtualization. It is the default virtualization technology supported by Ubuntu.
 Kernel-Based Virtual Machine（KVM）是一个Linux内核模块，支持硬件辅助的虚拟化。它是Ubuntu支持的默认虚拟化技术。

For Intel and AMD hardware, KVM requires virtualization extensions in order to run. KVM is also available for IBM Z and LinuxONE, IBM POWER, and  ARM64.
对于Intel和AMD硬件，KVM需要虚拟化扩展才能运行。KVM也可用于IBM Z和LinuxONE、IBM POWER和ARM 64。 

## QEMU

**Abstraction layer**: Emulation
抽象层：仿真

[Quick Emulator (QEMU)](https://www.qemu.org/) is a versatile and powerful open source machine emulator. It emulates  complete virtual machines, which allows users to run machines with  different operating systems than the underlying host system – without  needing to purchase dedicated hardware.
 Quick Emulator（QEMU）是一个多功能且功能强大的开源机器仿真器。它模拟完整的虚拟机，允许用户运行与底层主机系统不同的操作系统的机器，而无需购买专用硬件。

QEMU primarily functions as the user-space backend for KVM. When used in  collaboration with KVM kernel components, it harnesses the hardware  virtualization capability that KVM provides in order to efficiently  virtualize guests.
QEMU主要用作KVM的用户空间后端。当与KVM内核组件协作使用时，它利用KVM提供的硬件虚拟化功能来有效地虚拟化客户机。 

It also has a [command line interface](https://qemu-project.gitlab.io/qemu/system/invocation.html) and [a monitor](https://qemu-project.gitlab.io/qemu/system/monitor.html) for interacting with running guests. However, these are typically only used for development purposes.
它还有一个命令行界面和一个监视器，用于与正在运行的客户机进行交互。然而，这些通常仅用于开发目的。

To find out how to get started with QEMU quickly, check out this guide on [how to set up QEMU](https://ubuntu.com/server/docs/virtualisation-with-qemu).
要了解如何快速开始使用QEMU，请查看如何设置QEMU的指南。

## libvirt

**Abstraction layer**: API and toolkit
抽象层：API和工具包

[libvirt](https://libvirt.org/) provides an abstraction layer away from specific versions and  hypervisors, giving users a command-line toolkit and API for managing  virtualizations.
 libvirt提供了一个脱离特定版本和虚拟机管理程序的抽象层，为用户提供了用于管理虚拟化的命令行工具包和API。

By providing an abstraction away from the underlying technologies (such as QEMU/KVM), libvirt makes it possible to manage all kinds of virtual  resources – across different platforms and hypervisors – using one  single, common interface. This can greatly simplify administration and  automation tasks.
通过提供脱离底层技术（如QEMU/KVM）的抽象，libvirt可以使用一个单一的公共接口跨不同的平台和管理程序管理各种虚拟资源。这可以大大简化管理和自动化任务。 

For details of how to get libvirt set up and the basics of how to use it, see this guide on [how to use libvirt](https://ubuntu.com/server/docs/libvirt).
有关如何设置libvirt以及如何使用它的基础知识的详细信息，请参阅如何使用libvirt的指南。

## Multipass and UVtool Multipass和UVtool

**Abstraction layer**: User-friendly, CLI-based VM management
抽象层：用户友好的基于CLI的VM管理

[Multipass](https://multipass.run/install) and [UVtool](https://launchpad.net/uvtool) provide an abstraction layer away from libvirt, using command-line  interfaces to simplify VM management. Both Multipass and UVtool are  widely used in development and testing; they are lightweight and  straightforward to use, and can greatly simplify the process of creating and managing VMs.
 Multipass和UVtool提供了一个远离libvirt的抽象层，使用命令行界面来简化VM管理。Multipass和UVtool都广泛用于开发和测试;它们是轻量级的，使用简单，可以大大简化创建和管理VM的过程。

UVtool is essentially a wrapper around libvirt, providing an additional  abstraction layer to simplify its use. Multipass is not based on  libvirt, but can be integrated with it. This means that both tools can  be used as part of a virtualization “stack” based around QEMU and  libvirt.
UVtool本质上是libvirt的包装器，提供了一个额外的抽象层来简化其使用。Multipass并不基于libvirt，但可以与之集成，这意味着这两个工具都可以作为基于QEMU和libvirt的虚拟化“堆栈”的一部分使用。 

If you want to get started with either of these tools, you can see our guides on [how to use Multipass](https://ubuntu.com/server/docs/how-to-create-a-vm-with-multipass) or [how to use UVtool](https://ubuntu.com/server/docs/create-cloud-image-vms-with-uvtool).
如果您想开始使用这些工具中的任何一个，您可以查看我们关于如何使用Multipass或如何使用UVtool的指南。

## virt-manager

**Abstraction layer**: GUI-based VM management
抽象层：基于GUI的虚拟机管理

[Virt-manager](https://virt-manager.org/), the Virtual Machine Manager, provides another high-level way to manage  VMs. Like UVtool, virt-manager uses libvirt on the backend. However,  unlike UVtool, its abstraction is presented in the form of a graphical  user interface (GUI).
 Virt-manager，即虚拟机管理器，提供了另一种管理虚拟机的高级方法。与UVtool一样，virt-manager在后端使用libvirt。然而，与UVtool不同，它的抽象是以图形用户界面（GUI）的形式呈现的。

Although in many ways this makes virt-manager easier to use than Multipass and  UVtool, it also introduces more complex tooling that supports more  advanced users.
虽然在许多方面，这使得virt-manager比Multipass和UVtool更容易使用，但它也引入了更复杂的工具来支持更高级的用户。 

To get started with virt-manager, [this how-to guide](https://ubuntu.com/server/docs/virtual-machine-manager) showcases all the basic functionality and tooling.
要开始使用virt-manager，本指南展示了所有基本功能和工具。

# Using QEMU for microVMs 将QEMU用于microVM 

MicroVMs are a special case of virtual machines (VMs), which were designed to be used in a container-like way to provide better isolation than  containers, but which are optimised for initialisation speed and minimal resource use.
MicroVM是虚拟机（VM）的一种特殊情况，它被设计成以类似容器的方式使用，以提供比容器更好的隔离，但它针对初始化速度和最小的资源使用进行了优化。 

Because they are so lightweight, they are particularly useful in dynamic  workload situations where demands change rapidly and new resources need  to be quickly provisioned or de-provisioned to meet those demands.
由于它们非常轻量级，因此在需求快速变化且需要快速调配或取消调配新资源以满足这些需求的动态工作负载情况下，它们特别有用。 

They are also useful in situations where resources are limited (e.g. in IoT  devices), or where the cost of using resources is a factor, thanks to  their small footprint and overall efficiency.
它们在资源有限的情况下也很有用（例如在物联网设备中），或者使用资源的成本是一个因素，这要归功于它们的占地面积小和整体效率。 

## QEMU microVMs QEMU微虚拟机

QEMU provides additional components that were added to support this special use case:
QEMU提供了额外的组件来支持这个特殊的用例： 

1. The [`microvm` machine type](https://www.qemu.org/docs/master/system/i386/microvm.html) `microvm` 机型
2. Alternative simple firmware (FW) that can boot linux [called `qboot`](https://github.com/bonzini/qboot)
   替代简单固件（FW），可以靴子Linux称为 `qboot` 
3. QEMU build with reduced features matching these use cases called `qemu-system-x86-microvm` (we will call this “minimised `qemu`”)
   QEMU构建，减少了与这些用例匹配的特性，称为 `qemu-system-x86-microvm` （我们称之为“最小化的 `qemu` “）

## Basic command 基本命令

As an example, if you happen to already have a stripped-down workload that has all it would execute contained in an initrd, you might run it like  this:
举个例子，如果你碰巧已经有了一个精简的工作负载，它的所有执行都包含在一个initrd中，你可以这样运行它： 

```auto
sudo qemu-system-x86_64 \
 -M ubuntu-q35 \
 -cpu host \
 -m 1024 \
 -enable-kvm \
 -serial mon:stdio \
 -nographic \
 -display curses \
 -append 'console=ttyS0,115200,8n1' \
 -kernel vmlinuz-5.4.0-21 \
 -initrd /boot/initrd.img-5.4.0-21-workload
```

### The `microvm` case `microvm` 案例

To run the same basic command with `microvm` you would run it with with type `microvm`, so we change `-M` to `-M microvm`.
要使用 `microvm` 运行相同的基本命令，您可以使用类型 `microvm` 运行它，因此我们将 `-M` 更改为 `-M microvm` 。

Our command then becomes:
我们的命令是： 

```auto
sudo qemu-system-x86_64 \
 -M microvm ubuntu-q35 \
 -cpu host \
 -m 1024 \
 -enable-kvm \
 -serial mon:stdio \
 -nographic \
 -display curses \
 -append 'console=ttyS0,115200,8n1' \
 -kernel vmlinuz-5.4.0-21 \
 -initrd /boot/initrd.img-5.4.0-21-workload
```

### The `qboot` case `qboot` 案例

To run the basic command with `qboot` instead, we would use the `qboot bios` by adding `-bios /usr/share/qemu/bios-microvm.bin`.
要使用 `qboot` 来运行基本命令，我们将通过添加 `-bios /usr/share/qemu/bios-microvm.bin` 来使用 `qboot bios` 。

```auto
sudo qemu-system-x86_64 \
 -M ubuntu-q35 \
 -cpu host \
 -m 1024 \
 -enable-kvm \
 -serial mon:stdio \
 -nographic \
 -display curses \
 -append 'console=ttyS0,115200,8n1' \
 -kernel vmlinuz-5.4.0-21 \
 -initrd /boot/initrd.img-5.4.0-21-workload \
 -bios /usr/share/qemu/bios-microvm.bin
```

### The minimised `qemu` case 最小化的 `qemu` 情况

To run the the basic command instead using the minimised `qemu`, you would first need to install the feature-minimised `qemu-system` package, with:
要使用最小化的 `qemu` 运行基本命令，您首先需要安装功能最小化的 `qemu-system` 包，其中：

```bash
sudo apt install qemu-system-x86-microvm
```

Then, our basic command will look like this:
然后，我们的基本命令看起来像这样： 

```auto
sudo qemu-system-x86_64 \
 -M microvm \
 -bios /usr/share/qemu/bios-microvm.bin \
 -cpu host \
 -m 1024 \
 -enable-kvm \
 -serial mon:stdio \
 -nographic \
 -display curses \
 -append 'console=ttyS0,115200,8n1' \
 -kernel vmlinuz-5.4.0-21 \
 -initrd /boot/initrd.img-5.4.0-21-workload
```

This will cut down the `qemu`, `bios` and `virtual-hw` initialisation time a lot. You will now – more than you already were  before – spend the majority of time inside the guest, which implies that further tuning probably has to go into that kernel and user-space  initialisation time.
这将大大减少 `qemu` 、 `bios` 和 `virtual-hw` 的初始化时间。现在，您将比以前更多地将大部分时间花在客户机内部，这意味着进一步的调优可能必须进入内核和用户空间初始化时间。

## Further considerations 进一步考虑

For now, `microvm`, the `qboot` BIOS, and other components of this are rather new upstream and not  as  verified as many other parts of the virtualisation stack.
目前， `microvm` 、 `qboot` BIOS和其他组件都是相当新的上游组件，不像虚拟化堆栈的许多其他部分那样经过验证。

Therefore, none of the above options are the default. Being the default would mean many upgraders would regress upon finding a QEMU that doesn’t have most of the features they are accustomed to using.
因此，上述选项都不是默认选项。作为默认值，这意味着许多开发者在找到一个不具备他们习惯使用的大多数特性的QEMU时会倒退。 

Because of that the `qemu-system-x86-microvm` package (the minimised `qemu` option) is intentionally a strong opt-in that conflicts with the normal `qemu-system-x86` package.
因此， `qemu-system-x86-microvm` 包（最小化的 `qemu` 选项）是一个故意的强选择，与正常的 `qemu-system-x86` 包冲突。

# Upgrading the machine type of your VM 升级VM的计算机类型 

Upgrading the machine type of a virtual machine (VM) can be thought of in the  same way as buying (virtual) hardware of the same spec but with a newer  release date. Whereas to upgrade a physical machine you might buy an  improved CPU, more RAM, or increased storage, with a virtual machine you can change the configuration to achieve the same results.
升级虚拟机（VM）的机器类型可以被认为是购买相同规格的（虚拟）硬件，但具有更新的发布日期。如果要升级物理机，您可能会购买改进的CPU、更多的RAM或增加的存储，而对于虚拟机，您可以更改配置以实现相同的结果。 

## Why should you do this for a VM? 为什么要为VM这样做？

There are several reasons why you might want to update the machine type of an existing VM. For example, to:
您可能需要更新现有VM的计算机类型的原因有几个。例如： 

- Improve performance with additional computing power
  通过额外的计算能力提高性能 
- Add a virtual GPU
  添加虚拟GPU 
- Scale up the allocated resources to cope with increased workloads
  扩大分配的资源，以科普增加的工作量 
- Obtain the latest security fixes and features
  获取最新的安全修复程序和功能 
- Continue using a guest created on a now-unsupported release
  继续使用在现在不支持的版本上创建的来宾 
- Prepare for future expansion by upgrading in advance
  提前升级，为未来扩张做好准备 

## How does this work? 这是怎么回事？

It is generally recommended to update machine types when upgrading  QEMU/KVM to a new major version. However, this can likely never be an  automated task as the change is “guest visible”; the guest devices might change in appearance, new features will be announced to the guest, and  so on.
通常建议在升级QEMU/KVM到新的主版本时更新机器类型。然而，这可能永远不会是自动化的任务，因为更改是“访客可见的”;访客设备可能会在外观上发生更改，新功能将被通知给访客，等等。 

Linux is usually very good at tolerating such changes – but, it depends so  heavily on the setup and workload of the guest that this has to be  evaluated by the owner/admin of the system.
Linux通常非常善于容忍这样的更改-但是，它严重依赖于客户机的设置和工作负载，因此必须由系统的所有者/管理员进行评估。 

Other operating systems were known to often be severely impacted by changing  the hardware. Consider a machine type change as similar to replacing all devices and firmware of a physical machine to the latest revision. **All** of the considerations that apply to firmware upgrades apply to evaluating a machine type upgrade as well.
众所周知，其他操作系统经常会受到硬件变化的严重影响。将计算机类型更改视为类似于将物理机的所有设备和固件替换为最新版本。适用于固件升级的所有注意事项也适用于评估计算机类型升级。

## Backing up guest definitions 备份来宾定义

As usual, with major configuration changes it is wise to back up your  guest definition and disk state to be able to do a rollback – just in  case something goes wrong.
像往常一样，对于主要的配置更改，明智的做法是备份客户机定义和磁盘状态，以便能够进行回滚-以防出现错误。 

## Upgrade the machine type 升级机型

There is no integrated single command to update the machine type via `virsh` or similar tools. It is a normal part of your machine definition, and therefore updated the same way as most others.
没有通过 `virsh` 或类似工具更新机器类型的集成单一命令。它是您的计算机定义的正常部分，因此以与大多数其他定义相同的方式进行更新。

### Shut down the VM 关闭虚拟机

First shutdown your machine and wait until it has reached that state:
首先关闭你的机器，等待它达到这个状态： 

```auto
virsh shutdown <your_machine>
```

You can check the status of the machine with the following command:
您可以使用以下命令检查机器的状态： 

```auto
virsh list --inactive
```

### Edit the guest definition 编辑来宾定义

Once the machine is listed as “shut off”, you can then edit the machine definition and find the type in the `type` tag given at the machine attribute.
一旦机器被列为“关闭”，您就可以编辑机器定义，并在machine属性的 `type` 标记中找到类型。

```auto
virsh edit <your_machine>
<type arch='x86_64' machine='pc-i440fx-bionic'>hvm</type>
```

Change this to the value you want. If you need to check what machine types are available via the `kvm -M ?` command first, then note that while upstream types are provided for  convenience, only Ubuntu types are supported. There you can also see  what the current default would be, as in this example:
将其更改为您想要的值。如果您需要首先通过 `kvm -M ?` 命令检查哪些机器类型可用，请注意，虽然为了方便起见提供了上游类型，但仅支持Ubuntu类型。在那里，您还可以看到当前默认值是什么，如本例所示：

```auto
$ kvm -M ?
pc-i440fx-xenial       Ubuntu 16.04 PC (i440FX + PIIX, 1996) (default)
...
pc-i440fx-bionic       Ubuntu 18.04 PC (i440FX + PIIX, 1996) (default)
...
```

We strongly recommend that you change to newer types (if possible), not  only to take advantage of newer features, but also to benefit from bug  fixes that only apply to the newer device virtualisation.
我们强烈建议您更改为较新的类型（如果可能），不仅可以利用较新的功能，还可以从仅适用于较新设备虚拟化的错误修复中受益。 

### Restart the guest 重新启动来宾

After this you can start your guest again. You can check the current machine type from guest and host depending on your needs.
之后，您可以重新启动您的客户。您可以根据自己的需要从客户机和主机检查当前的机器类型。 

```auto
virsh start <your_machine>
# check from host, via dumping the active xml definition
virsh dumpxml <your_machine> | xmllint --xpath "string(//domain/os/type/@machine)" -
# or from the guest via dmidecode (if supported)
sudo dmidecode | grep Product -A 1
        Product Name: Standard PC (i440FX + PIIX, 1996)
        Version: pc-i440fx-bionic
```

If you keep non-live definitions around – such as `.xml` files – remember to update those as well.
如果您保留了非活动定义（例如 `.xml` 文件），请记住也要更新这些定义。

## Further reading 进一步阅读

- This process is also documented along with some more constraints and considerations at the [Ubuntu Wiki](https://wiki.ubuntu.com/QemuKVMMigration#Upgrade_machine_type)
  Ubuntu Wiki中还记录了此过程沿着一些更多的限制和注意事项 

# Container tools in the Ubuntu space Ubuntu空间中的容器工具 

Let’s take a look at some of the most commonly used tools and technologies available in the Ubuntu container space.
让我们来看看Ubuntu容器空间中最常用的一些工具和技术。 

## LXC

**Container type**: System containers
容器类型：系统容器

[Linux Containers, or LXC](https://linuxcontainers.org/) (pronounced “lex-see”), is a program that creates and administers  containers on your local system. It is the foundation of several other  system container technologies and provides both an API (to allow  higher-level managers like LXD to administer containers), and an  interface through which the user can interact with kernel containment  features (often called the “userspace interface”). LXC interacts  directly with the kernel to isolate processes, resources, etc, and  provides the necessary tools - and a container runtime - for creating  and managing system containers.
 Linux  Containers或LXC（发音为“lex-see”）是一个在本地系统上创建和管理容器的程序。它是其他几种系统容器技术的基础，并提供了一个API（允许像LXD这样的高级管理器管理容器）和一个接口，用户可以通过该接口与内核容器功能进行交互（通常称为“用户空间接口”）。LXC直接与内核交互以隔离进程、资源等，并提供必要的工具和容器运行时来创建和管理系统容器。

To get started with LXC containers, check out our [how-to guide](https://ubuntu.com/server/docs/lxc-containers).
要开始使用LXC容器，请查看我们的操作指南。

## LXD

**Container type**: System containers
容器类型：系统容器

The [Linux Containers Daemon, or LXD](https://ubuntu.com/lxd) (pronounced “lex-dee”) is the lightervisor, or lightweight container  hypervisor. It is a system container management tool built on top of  LXC. Since it is an abstraction layer away from LXC it offers a more  user-friendly interface, including both a REST API and a command-line  interface. The LXD API deals with “remotes”, which serve images and  containers. In fact, it comes with a built-in image store, so that  containers can be created more quickly.
Linux Containers  Daemon或LXD（发音为“lex-dee”）是轻量级容器管理程序。它是一个构建在LXC之上的系统容器管理工具。由于它是一个远离LXC的抽象层，因此它提供了一个更加用户友好的接口，包括REST API和命令行接口。LXD API处理“remote”，它为映像和容器提供服务。事实上，它带有一个内置的镜像存储，因此可以更快地创建容器。

To get started with LXD from an Ubuntu Server administrator’s point of view, check out our [how to get started with LXD](https://ubuntu.com/server/docs/lxd-containers) guide. For a more general beginner’s introduction to LXD, we [recommend this tutorial](https://documentation.ubuntu.com/lxd/en/latest/tutorial/) from the LXD team.
要从Ubuntu服务器管理员的角度开始使用LXD，请查看我们的如何开始使用LXD指南。对于初学者更一般的LXD介绍，我们推荐LXD团队的本教程。

In addition to creating and managing containers, LXD can also be [used to create virtual machines](https://documentation.ubuntu.com/lxd/en/latest/howto/instances_create/#launch-a-virtual-machine).
除了创建和管理容器，LXD还可以用于创建虚拟机。

## Docker

**Container type**: Application containers
容器类型：应用容器

Docker is one of the most popular containerization platforms, which allows  developers to package applications - together with their dependencies -  into lightweight containers. This provides a consistently reproducible  environment for deploying applications, which makes it easy to build,  ship, and run them even in different environments. Docker includes a  command-line interface and a daemon to create and manage containers.
Docker是最流行的容器化平台之一，它允许开发人员将应用程序及其依赖项打包到轻量级容器中。这为部署应用程序提供了一个一致的可复制环境，即使在不同的环境中也可以轻松构建、交付和运行应用程序。Docker包括一个命令行界面和一个守护进程来创建和管理容器。 

Although Docker is widely used by developers, it can also be used by system  administrators to manage resources and applications. For instance, by  encapsulating applications (and their libraries and dependencies) in a  single package, and providing version control, deployment of software  and updates can be simplified. It also helps to optimise resource use -  particularly through its alignment with microservices architecture.
虽然Docker被开发人员广泛使用，但系统管理员也可以使用它来管理资源和应用程序。例如，通过将应用程序（及其库和依赖项）封装在单个包中，并提供版本控制，可以简化软件和更新的部署。它还有助于优化资源使用—特别是通过与微服务架构的一致性。 

To get started with Docker from a system administrator’s point of view, check out our [Docker guide for sysadmins](https://ubuntu.com/server/docs/docker-for-system-admins).
要从系统管理员的角度开始使用Docker，请查看我们的Docker系统管理员指南。

------

# About OpenStack 关于OpenStack 

OpenStack is the most popular open source cloud computing platform that enables  the management of distributed compute, network and storage resources in  the data centre.
OpenStack是最受欢迎的开源云计算平台，可以管理数据中心的分布式计算、网络和存储资源。 

While the reference virtualisation stack (consisting of [QEMU/KVM](https://ubuntu.com/server/docs/virtualisation-with-qemu) and [libvirt](https://ubuntu.com/server/docs/libvirt)) enables hardware virtualisation and the management of virtual machines  (VMs) on a single host, in most cases the computing, network and storage resources are distributed across multiple hosts in the data centre.
虽然参考虚拟化堆栈（由QEMU/KVM和libvirt组成）可以在单个主机上实现硬件虚拟化和虚拟机（VM）管理，但在大多数情况下，计算，网络和存储资源分布在数据中心的多个主机上。

This creates an obvious challenge with centralised management of those  resources, scheduling VMs, etc. OpenStack solves this problem by  aggregating distributed pools of resources, allocating them to VMs  on-demand and enabling automated VM provisioning through a self-service  portal.
这给集中管理这些资源、调度虚拟机等带来了明显的挑战。OpenStack通过聚合分布式资源池、按需将其分配给虚拟机并通过自助服务门户实现自动化虚拟机配置来解决这一问题。 

OpenStack consists of the following primary components:
OpenStack由以下主要组件组成： 

- **Keystone**: Keystone：
   Serves as an identity service, providing authentication and authorisation functions for the users and enabling multi-tenancy.
   作为身份服务，为用户提供身份验证和授权功能，并支持多租户。
- **Glance**: 一瞥：
   This is an image service, responsible for uploading, managing and retrieving cloud images for VMs running on OpenStack.
   这是一个映像服务，负责为运行在OpenStack上的VM上传、管理和检索云映像。
- **Nova**: 新星：
   This is the primary compute engine of OpenStack, responsible for VM scheduling, creation and termination.
   这是OpenStack的主要计算引擎，负责VM调度、创建和终止。
- **Neutron**: 中子：
   Provides network connectivity between VMs, enabling multi-VM deployments.
   提供虚拟机之间的网络连接，支持多虚拟机部署。
- **Cinder**: 煤渣：
   This is a storage component that is responsible for provisioning, management and termination of persistent block devices.
   这是一个存储组件，负责持久块设备的配置、管理和终止。
- **Swift**: 斯威夫特：
   This is another storage component that provides a highly available and scalable object storage service.
   这是另一个提供高可用性和可伸缩对象存储服务的存储组件。

There are also many other OpenStack components and supporting services  available in the OpenStack ecosystem, enabling more advanced functions,  such as load balancing, secrets management, etc.
在OpenStack生态系统中还有许多其他的OpenStack组件和支持服务，可以实现更高级的功能，例如负载平衡，秘密管理等。 

## OpenStack installation OpenStack安装

The most straightforward way to get started with OpenStack on Ubuntu is to use [MicroStack](https://microstack.run/docs/single-node) since the entire installation process requires only 2 commands and takes around 20 minutes.
在Ubuntu上开始使用OpenStack最简单的方法是使用MicroStack，因为整个安装过程只需要2个命令，大约需要20分钟。

Apart from MicroStack, multiple different installation methods for OpenStack on Ubuntu are available. These include:
除了MicroStack之外，Ubuntu上的OpenStack还有多种不同的安装方法。其中包括： 

- [OpenStack Charms OpenStack魅力](https://docs.openstack.org/project-deploy-guide/charm-deployment-guide/latest/)
- [OpenStack Ansible](https://docs.openstack.org/project-deploy-guide/openstack-ansible/latest/)
- [Manual Installation 手动安装](https://docs.openstack.org/install-guide/)
- [DevStack](https://docs.openstack.org/devstack/latest/)

------

​                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          [                   Previous 先前                    Containers: Container tools overview
容器：容器工具概述                  ](https://ubuntu.com/server/docs/container-tools-in-the-ubuntu-space)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     [                   ](https://ubuntu.com/server/docs/networking-key-concepts)

