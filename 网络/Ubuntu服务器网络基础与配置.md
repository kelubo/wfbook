# Ubuntu 服务器网络基础与配置
Networks consist of two or more devices, such as computer systems, printers, and related equipment, which are connected by either physical cabling or  wireless links for the purpose of sharing and distributing information  among the connected devices.
网络由两个或多个设备组成，如计算机系统、打印机和相关设备，它们通过物理电缆或无线链路连接，以便在连接的设备之间共享和分发信息。 

In this overview, we’ll take a look at some of the key principles involved in networks, and at some of the most popular tools available to help  you manage your networks.
在本概述中，我们将了解网络中涉及的一些关键原则，以及一些可帮助您管理网络的最流行工具。 

## Networking key concepts 联网关键概念 

If you’re new to networking, our explanatory [“Networking key concepts”](https://ubuntu.com/server/docs/networking-key-concepts) section provides an overview of some important concepts. It includes  detailed discussion of the popular network protocols: TCP/IP; IP  routing; TCP and UDP; and ICMP.
如果您是网络新手，我们的解释性“网络关键概念”部分提供了一些重要概念的概述。它包括对流行的网络协议的详细讨论：TCP/IP; IP路由; TCP和UDP;以及TCP/IP。

## Configuring networks 配置网络 

Ubuntu ships with a number of graphical utilities to configure your network devices. Our explanatory guide on [“configuring networks”](https://ubuntu.com/server/docs/configuring-networks) is geared toward server administrators focuses on managing your network on the command line.
Ubuntu附带了许多图形实用程序来配置您的网络设备。我们关于“配置网络”的解释性指南是面向服务器管理员的，侧重于在命令行上管理网络。

## Network tools and services 网络工具和服务 

### DHCP

The Dynamic Host Configuration Protocol (DHCP) enables host computers to be automatically assigned settings from a server. To learn more about DHCP and how configuration works, we have [an explanatory guide](https://ubuntu.com/server/docs/about-dynamic-host-configuration-protocol-dhcp).
动态主机配置协议（DHCP）使主机计算机能够从服务器自动分配设置。要了解更多关于DHCP和配置工作原理的信息，我们有一个解释性指南。

There are two DHCP servers available on Ubuntu. We have instructions on how to [install and configure `isc-dhcp-server`](https://ubuntu.com/server/docs/how-to-install-and-configure-isc-dhcp-server), and how to [install its replacement, `isc-kea`](https://ubuntu.com/server/docs/how-to-install-and-configure-isc-kea) (available from 23.04 onwards).
Ubuntu上有两个DHCP服务器。我们有关于如何安装和配置 `isc-dhcp-server` 以及如何安装其替代品 `isc-kea` 的说明（从2004年23月4日起提供）。

### Time synchronisation 时间同步 

Synchronising time over a network is handled by the Network Time Protocol (NTP). It  is a networking protocol that syncronises time between all computers on a network to within a few milliseconds of Coordinated Universal Time  (UTC). This explanation guide will tell you [more about time synchronisation](https://ubuntu.com/server/docs/about-time-synchronisation).
网络时间同步由网络时间协议（NTP）处理。它是一种网络协议，可以将网络上所有计算机之间的时间同步到协调世界时（UTC）的几毫秒之内。本解释指南将告诉您更多关于时间同步的信息。

In Ubuntu, time synchronisation is primarily handled by `timedatectl` and `timesyncd`, which are installed by default as part of `systemd`. To find out how to configure this service, [read our how-to guide](https://ubuntu.com/server/docs/about-time-synchronisation).
在Ubuntu中，时间同步主要由 `timedatectl` 和 `timesyncd` 处理，它们默认作为 `systemd` 的一部分安装。要了解如何配置此服务，请阅读我们的操作指南。

If you want to set up a server to *provide* NTP information, then we have a guide on [how to serve NTP using `chrony`](https://ubuntu.com/server/docs/how-to-serve-the-network-time-protocol-with-chrony).
如果你想设置一个服务器来提供NTP信息，那么我们有一个关于如何使用 `chrony` 服务NTP的指南。

### The DPDK library DPDK库 

The [Data Plane Development Kit (DPDK)](https://www.dpdk.org/) provides a set of libraries that accelerate packet processing workloads. If you would like to find out more [about DPDK and its use in Ubuntu](https://ubuntu.com/server/docs/about-dpdk), refer to our explanation page.
数据平面开发工具包（DPDK）提供了一组加速数据包处理工作负载的库。如果您想了解更多关于DPDK及其在Ubuntu中的使用，请参阅我们的解释页面。

One popular piece of software that makes use of DPDK is Open vSwitch (OVS), which can be run inside a VM and provides access to all virtual  machines in the server hypervisor layer. Check out our guide to find out [how to use DPDK with Open vSwitch](https://ubuntu.com/server/docs/how-to-use-dpdk-with-open-vswitch).
一个使用DPDK的流行软件是Open vSwitch（OVS），它可以在VM中运行，并提供对服务器管理程序层中所有虚拟机的访问。查看我们的指南，了解如何将DPDK与Open vSwitch配合使用。

## Other networking functionality 其他网络功能 

- **Samba 桑巴舞**
   If you need to network together both Ubuntu and Microsoft machines, you  will want to make use of Samba. To get started, check out our [introduction to Samba](https://ubuntu.com/server/docs/introduction-to-samba).
   如果您需要将Ubuntu和Microsoft机器联网，您将需要使用桑巴舞。要开始使用，请查看我们对桑巴舞的介绍。

------

# Networking key concepts 联网关键概念 

This section provides high-level information pertaining to networking,  including an overview of network concepts and detailed discussion of  popular network protocols.
本节提供有关网络的高级信息，包括网络概念的概述和流行网络协议的详细讨论。 

## The Transmission Control Protocol and Internet Protocol (TCP/IP) 传输控制协议和互联网协议（TCP/IP） 

The Transmission Control Protocol and Internet Protocol is a standard set  of protocols developed in the late 1970s by the Defense Advanced  Research Projects Agency (DARPA) as a means of communication between  different types of computers and computer networks. TCP/IP is the  driving force of the Internet, and thus it is the most popular set of  network protocols on Earth.
传输控制协议（英语：Transmission Control Protocol）和互联网协议（英语：Internet  Protocol）是美国国防高级研究计划局（DARPA）在1970年代后期开发的一套标准协议，作为不同类型计算机和计算机网络之间的通信手段。TCP/IP是互联网的驱动力，因此它是地球上最流行的网络协议集。 

### TCP/IP overview TCP/IP概述 

The two protocol components of TCP/IP deal with different aspects of computer networking.
TCP/IP的两个协议组件处理计算机网络的不同方面。 

- **Internet Protocol** – the “IP” of TCP/IP – is a connectionless protocol that deals only with network packet routing using the *IP Datagram* as the basic unit of networking information. The IP Datagram consists of a header followed by a message.
  互联网协议-TCP/IP的“IP”-是一种无连接协议，它只处理使用IP数据报作为网络信息基本单元的网络数据包路由。IP数据报由报头和消息组成。
- **Transmission Control Protocol** – the “TCP” of TCP/IP – enables network hosts to establish connections  that may be used to exchange data streams. TCP also guarantees that data sent between connections is delivered, and that it arrives at one  network host in the same order as sent from another network host.
  传输控制协议-TCP/IP的“TCP”-使网络主机能够建立可用于交换数据流的连接。TCP还保证在连接之间发送的数据被传递，并且它以从另一个网络主机发送的相同顺序到达一个网络主机。

### TCP/IP configuration TCP/IP配置 

The TCP/IP protocol configuration consists of several elements that must be set by editing the appropriate configuration files, or by deploying  solutions such as the Dynamic Host Configuration Protocol (DHCP) server  which can, in turn, be configured to provide the proper TCP/IP  configuration settings to network clients automatically. These  configuration values must be set correctly in order to facilitate the  proper network operation of your Ubuntu system.
TCP/IP协议配置由几个元素组成，必须通过编辑适当的配置文件或部署解决方案（如动态主机配置协议（DHCP）服务器）来设置这些元素，而动态主机配置协议（DHCP）服务器又可以配置为自动向网络客户端提供适当的TCP/IP配置设置。这些配置值必须正确设置，以促进Ubuntu系统的正常网络操作。 

The common configuration elements of TCP/IP and their purposes are as follows:
TCP/IP的常见配置元素及其用途如下： 

- **IP address**: The IP address is a unique identifying string expressed as four decimal numbers ranging from zero (0) to two-hundred and fifty-five (255),  separated by periods, with each of the four numbers representing eight  (8) bits of the address for a total length of thirty-two (32) bits for  the whole address. This format is called *dotted quad notation*.
  IP地址：IP地址是唯一的标识字符串，表示为范围从零（0）到二百五十五（255）的四个十进制数字，由句点分隔，四个数字中的每一个表示地址的八（8）位，整个地址的总长度为三十二（32）位。这种格式称为点四分表示法。
- **Netmask**: The subnet mask (or simply, *netmask*) is a local bit mask, or set of flags, which separate the portions of an IP address significant to the network from the bits significant to the *subnetwork*. For example, in a Class C network, the standard netmask is  255.255.255.0 which masks the first three bytes of the IP address and  allows the last byte of the IP address to remain available for  specifying hosts on the subnetwork.
  网络掩码：子网掩码（或简称为netmask）是一个本地位掩码，或一组标志，它将IP地址中对网络重要的部分与对子网重要的位分开。例如，在C类网络中，标准网络掩码是255.255.255.0，它屏蔽IP地址的前三个字节，并允许IP地址的最后一个字节保持可用于指定子网上的主机。
- **Network address**: The network address represents the bytes comprising the network portion of an IP address. For example, the host 12.128.1.2 in a Class A network would use 12.0.0.0 as the network address, where twelve (12) represents the first byte of the IP address, (the network part) and zeroes (0) in  all of the remaining three bytes to represent the potential host values. A network host using the private IP address 192.168.1.100 would in turn use a network address of 192.168.1.0, which specifies the first three  bytes of the Class C 192.168.1 network and a zero (0) for all the  possible hosts on the network.
  网络地址：网络地址表示组成IP地址的网络部分的字节。例如，A类网络中的主机12.0.0.0将使用  12.128.1.2作为网络地址，其中十二（12）表示IP地址的第一个字节（网络部分），并且所有剩余三个字节中的零（0）表示潜在的主机值。使用专用IP地址www.example.com的网络主机将转而使用网络地址192.168.1.0，该地址指定C类192.168.1网络的前三个字节，并为网络上所有可能的主机指定零（0）。192.168.1.100
- **Broadcast address**: The broadcast address is an IP address that allows network data to be  sent simultaneously to all hosts on a given subnetwork, rather than  specifying a particular host. The standard general broadcast address for IP networks is 255.255.255.255, but this broadcast address cannot be  used to send a broadcast message to every host on the Internet because  routers block it. A more appropriate broadcast address is set to match a specific subnetwork. For example, on the private Class C IP network,  192.168.1.0, the broadcast address is 192.168.1.255. Broadcast messages  are typically produced by network protocols such as the Address  Resolution Protocol (ARP) and the Routing Information Protocol (RIP).
  广播地址：广播地址是一个IP地址，它允许网络数据同时发送到给定子网中的所有主机，而不是指定特定的主机。IP网络的标准通用广播地址是255.255.255.255，但此广播地址不能用于向Internet上的每台主机发送广播消息，因为路由器会阻止它。设置一个更合适的广播地址以匹配特定的子网。例如，在专用C类IP网络192.168.1.0上，广播地址为192.168.1.255。广播消息通常由诸如地址解析协议（阿普）和路由信息协议（RIP）之类的网络协议产生。
- **Gateway address**: A gateway address is the IP address through which a particular network, or host on a network, may be reached. If one network host wishes to  communicate with another network host, and that host is not located on  the same network, then a *gateway* must be used. In many cases, the gateway address will be that of a  router on the same network, which will in turn pass traffic on to other  networks or hosts, such as Internet hosts. The value of the Gateway  Address setting must be correct, or your system will not be able to  reach any hosts beyond those on the same network.
  网关地址：网关地址是可以到达特定网络或网络上的主机的IP地址。如果一台网络主机希望与另一台网络主机通信，并且该主机不在同一网络上，则必须使用网关。在许多情况下，网关地址将是同一网络上的路由器的地址，该路由器又将流量传递到其他网络或主机，例如Internet主机。网关地址设置的值必须正确，否则您的系统将无法访问同一网络上的主机以外的任何主机。
- **Nameserver address**: Nameserver addresses represent the IP addresses of Domain Name Service  (DNS) systems, which resolve network hostnames into IP addresses. There  are three levels of nameserver addresses, which may be specified in  order of precedence: The *primary* nameserver, the *secondary* nameserver, and the *tertiary* nameserver. So that your system can resolve network hostnames into  their corresponding IP addresses, you must specify valid nameserver  addresses that you are authorized to use in your system’s TCP/IP  configuration. In many cases, these addresses can and will be provided  by your network service provider, but many free and publicly accessible  nameservers are available for use, such as the Level3 (Verizon) servers  with IP addresses from 4.2.2.1 to 4.2.2.6.
  服务器地址：域名服务器地址表示域名服务（DNS）系统的IP地址，DNS系统将网络主机名解析为IP地址。有三个级别的名称服务器地址，可以按优先级顺序指定：主名称服务器、次名称服务器和第三级名称服务器。为了使您的系统能够将网络主机名解析为相应的IP地址，您必须指定您有权在系统的TCP/IP配置中使用的有效名称服务器地址。在许多情况下，这些地址可以并将由您的网络服务提供商提供，但许多免费和可公开访问的名称服务器可供使用，例如IP地址从4.2.2.1到4.2.2.6的Level 3（Verizon）服务器。

> **Tip**
>  The IP address, netmask, network address, broadcast address, gateway  address, and nameserver addresses are typically specified via the  appropriate directives in the file `/etc/network/interfaces`. For more information, view the system manual page for `interfaces`, with the following command typed at a terminal prompt:
>  IP地址、网络掩码、网络地址、广播地址、网关地址和名称服务器地址通常通过文件 `/etc/network/interfaces` 中的相应指令指定。有关详细信息，请查看 `interfaces` 的系统手册页，并在终端提示符处键入以下命令：

```auto
man interfaces
```

### IP routing IP路由 

IP routing is a way of specifying and discovering paths in a TCP/IP  network that network data can be sent along. Routing uses a set of *routing tables* to direct the forwarding of network data packets from their source to  the destination, often via many intermediary network nodes known as *routers*. There are two primary forms of IP routing: *static routing* and *dynamic routing.*
IP路由是一种在TCP/IP网络中指定和发现路径的方法，网络数据可以沿着这些路径沿着发送。路由使用一组路由表来指导网络数据包从其源到目的地的转发，通常通过许多称为路由器的中间网络节点。IP路由主要有两种形式：静态路由和动态路由。

Static routing involves manually adding IP routes to the system’s routing  table, and this is usually done by manipulating the routing table with  the `route` command. Static routing enjoys many advantages over dynamic routing,  such as simplicity of implementation on smaller networks, predictability (the routing table is always computed in advance, and thus the route is precisely the same each time it is used), and low overhead on other  routers and network links due to the lack of a dynamic routing protocol. However, static routing does present some disadvantages as well. For  example, static routing is limited to small networks and does not scale  well. Static routing also fails completely to adapt to network outages  and failures along the route due to the fixed nature of the route.
静态路由涉及手动将IP路由添加到系统的路由表中，通常通过使用 `route`  命令操作路由表来完成。与动态路由相比，静态路由具有许多优点，例如在较小的网络上实现简单，可预测性（路由表总是提前计算，因此每次使用时路由都完全相同），以及由于缺乏动态路由协议而导致的其他路由器和网络链路的开销较低。然而，静态路由也存在一些缺点。例如，静态路由仅限于小型网络，并且不能很好地扩展。由于路由的固定性质，静态路由也完全无法适应路由沿着的网络中断和故障。

Dynamic routing depends on large networks with multiple possible IP routes from a source to a destination and makes use of special routing protocols,  such as the Router Information Protocol (RIP), which handle the  automatic adjustments in routing tables that make dynamic routing  possible. Dynamic routing has several advantages over static routing,  such as superior scalability and the ability to adapt to failures and  outages along network routes. Additionally, there is less manual  configuration of the routing tables, since routers learn from one  another about their existence and available routes. This trait also  prevents mistakes being introduced into the routing tables via human  error. Dynamic routing is not perfect, however, and presents  disadvantages such as heightened complexity and additional network  overhead from router communications, which does not immediately benefit  the end users but still consumes network bandwidth.
动态路由依赖于从源到目的地具有多个可能IP路由的大型网络，并使用特殊的路由协议，如路由器信息协议（RIP），它处理路由表中的自动调整，使动态路由成为可能。与静态路由相比，动态路由有几个优点，例如上级可扩展性和适应沿着网络路由的故障和中断的能力。此外，路由表的手动配置较少，因为路由器可以相互了解它们的存在和可用路由。这个特性还可以防止通过人为错误将错误引入路由表。然而，动态路由并不完美，并且存在缺点，例如路由器通信的复杂性增加和额外的网络开销，这不会立即使最终用户受益，但仍然消耗网络带宽。 

### About TCP and UDP 关于TCP和UDP 

TCP (Transmission Control Protocol) and UDP (User Datagram Protocol) are  the most common protocols used to transfer data over networks.
TCP（传输控制协议）和UDP（用户数据报协议）是用于通过网络传输数据的最常见协议。 

TCP is a connection-based protocol, offering error correction and guaranteed delivery of data via what is known as *flow control*. Flow control determines when the flow of a data stream needs to be  stopped, and previously-sent data packets should be re-sent due to  problems such as *collisions*, for example, thus ensuring complete and accurate delivery of the data.  TCP is typically used in the exchange of important information such as  database transactions.
TCP是一种基于连接的协议，通过所谓的流控制提供错误纠正和有保证的数据传输。流量控制确定何时需要停止数据流的流动，并且由于诸如冲突之类的问题，先前发送的数据分组应当被重新发送，从而确保数据的完整和准确的递送。TCP通常用于交换重要信息，如数据库事务。

UDP on the other hand, is a *connectionless* protocol which seldom deals with the transmission of important data  because it lacks flow control or any other method to ensure reliable  delivery of the data. UDP is commonly used in such applications as audio and video streaming, where it is considerably faster than TCP due to  the lack of error correction and flow control, and where the loss of a  few packets is not generally catastrophic.
另一方面，UDP是一种无连接协议，很少处理重要数据的传输，因为它缺乏流量控制或任何其他方法来确保数据的可靠传输。UDP通常用于音频和视频流等应用，由于缺乏纠错和流量控制，它比TCP快得多，并且丢失几个数据包通常不会造成灾难性后果。

### Internet Control Messaging Protocol (ICMP) 互联网控制消息协议（ICMP） 

The Internet Control Messaging Protocol is an extension to the Internet Protocol (IP) as defined in the [Request For Comments (RFC) #792](https://www.rfc-editor.org/rfc/rfc792), and supports network packets containing control, error, and  informational messages. ICMP is used by such network applications as the ping utility, which can determine the availability of a network host or device. Examples of some error messages returned by ICMP which are  useful to both network hosts and devices such as routers, include *Destination Unreachable* and *Time Exceeded*.
互联网控制消息协议是在请求注解（RFC）#792中定义的互联网协议（IP）的扩展，并且支持包含控制、错误和信息消息的网络分组。Ping实用程序等网络应用程序使用Telnet，它可以确定网络主机或设备的可用性。例如，对于网络主机和设备（如路由器）都很有用的一些错误消息，包括Destination Unreachable和Time Exceeded。

### About daemons 关于守护进程 

Daemons are special system applications which typically execute continuously in the background and await requests for the functions they provide from  other applications. Many daemons are network-centric; that is, a large  number of daemons executing in the background on an Ubuntu system may  provide network-related functionality. Such network daemons include the *Hyper Text Transport Protocol Daemon* (`httpd`), which provides web server functionality; the *Secure SHell Daemon* (`sshd`), which provides secure remote login shell and file transfer capabilities; and the *Internet Message Access Protocol Daemon* (`imapd`), which provides E-Mail services.
守护进程是特殊的系统应用程序，通常在后台连续执行，并等待其他应用程序对其提供的功能的请求。许多守护进程是以网络为中心的;也就是说，在Ubuntu系统上后台执行的大量守护进程可以提供与网络相关的功能。此类网络守护程序包括提供Web服务器功能的超文本传输协议守护程序（ `httpd` ）;提供安全远程登录外壳和文件传输功能的Secure Shell守护程序（ `sshd` ）;以及提供电子邮件服务的Internet消息访问协议守护程序（ `imapd` ）。

### Resources 资源 

- There are man pages for [TCP](https://manpages.ubuntu.com/manpages/focal/en/man7/tcp.7.html) and [IP](http://manpages.ubuntu.com/manpages/focal/man7/ip.7.html) that contain more useful information.
  TCP和IP的手册页包含更多有用的信息。
- Also, see the [TCP/IP Tutorial and Technical Overview](http://www.redbooks.ibm.com/abstracts/gg243376.html) IBM Redbook.
  另请参阅TCP/IP协议和技术概述IBM红皮书。
- Another resource is O’Reilly’s [TCP/IP Network Administration](http://oreilly.com/catalog/9780596002978/).
  另一个资源是O 'Reilly的TCP/IP网络管理。

------

# Configuring networks 配置网络 

Ubuntu ships with a number of graphical utilities to configure your network  devices. This document is geared toward server administrators and will  focus on managing your network on the command line.
Ubuntu附带了许多图形实用程序来配置您的网络设备。本文档面向服务器管理员，重点介绍如何在命令行上管理网络。 

## Ethernet interfaces 以太网接口 

Ethernet interfaces are identified by the system using predictable network interface names. These names can appear as *eno1* or *enp0s25*. However, in some cases an interface may still use the kernel *eth#* style of naming.
以太网接口由系统使用可预测的网络接口名称标识。这些名称可以显示为eno1或enp0s25。但是，在某些情况下，接口可能仍然使用内核eth#风格的命名。

### Identify Ethernet interfaces 识别以太网接口 

To quickly identify all available Ethernet interfaces, you can use the ip command as shown below.
要快速识别所有可用的以太网接口，可以使用ip命令，如下所示。 

```auto
ip a
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host
       valid_lft forever preferred_lft forever
2: enp0s25: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default qlen 1000
    link/ether 00:16:3e:e2:52:42 brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 10.102.66.200/24 brd 10.102.66.255 scope global dynamic eth0
       valid_lft 3257sec preferred_lft 3257sec
    inet6 fe80::216:3eff:fee2:5242/64 scope link
       valid_lft forever preferred_lft forever
```

Another application that can help identify all network interfaces available to your system is the `lshw` command. This command provides greater details around the hardware capabilities of specific adapters. In the example below, `lshw` shows a single Ethernet interface with the logical name of *eth4* along with bus information, driver details and all supported capabilities.
另一个可以帮助识别系统可用的所有网络接口的应用程序是 `lshw` 命令。此命令提供有关特定适配器的硬件功能的更多详细信息。在下面的示例中， `lshw` 显示了一个逻辑名称为eth4的以太网接口，沿着显示了总线信息、驱动程序详细信息和所有支持的功能。

```auto
sudo lshw -class network
  *-network
       description: Ethernet interface
       product: MT26448 [ConnectX EN 10GigE, PCIe 2.0 5GT/s]
       vendor: Mellanox Technologies
       physical id: 0
       bus info: pci@0004:01:00.0
       logical name: eth4
       version: b0
       serial: e4:1d:2d:67:83:56
       slot: U78CB.001.WZS09KB-P1-C6-T1
       size: 10Gbit/s
       capacity: 10Gbit/s
       width: 64 bits
       clock: 33MHz
       capabilities: pm vpd msix pciexpress bus_master cap_list ethernet physical fibre 10000bt-fd
       configuration: autonegotiation=off broadcast=yes driver=mlx4_en driverversion=4.0-0 duplex=full firmware=2.9.1326 ip=192.168.1.1 latency=0 link=yes multicast=yes port=fibre speed=10Gbit/s
       resources: iomemory:24000-23fff irq:481 memory:3fe200000000-3fe2000fffff memory:240000000000-240007ffffff
```

### Ethernet Interface logical names 以太网接口逻辑名称 

Interface logical names can also be configured via a Netplan configuration. If  you would like control which interface receives a particular logical  name use the `match` and `set-name` keys. The `match` key is used to find an adapter based on some criteria like MAC address, driver, etc. The `set-name` key can be used to change the device to the desired logical name.
接口逻辑名称也可以通过网络计划配置进行配置。如果你想控制哪个接口接收一个特定的逻辑名称，使用 `match` 和 `set-name` 键。 `match` 键用于根据MAC地址、驱动程序等条件查找适配器。 `set-name` 键可用于将设备更改为所需的逻辑名称。

```auto
network:
  version: 2
  renderer: networkd
  ethernets:
    eth_lan0:
      dhcp4: true
      match:
        macaddress: 00:11:22:33:44:55
      set-name: eth_lan0
```

### Ethernet Interface settings 以太网接口设置 

`ethtool` is a program that displays and changes Ethernet card settings such as  auto-negotiation, port speed, duplex mode, and Wake-on-LAN. The  following is an example of how to view the supported features and  configured settings of an Ethernet interface.
 `ethtool` 是一个显示和更改以太网卡设置（如自动协商、端口速度、双工模式和LAN唤醒）的程序。以下是如何查看以太网接口的支持功能和配置设置的示例。

```auto
sudo ethtool eth4
Settings for eth4:
    Supported ports: [ FIBRE ]
    Supported link modes:   10000baseT/Full
    Supported pause frame use: No
    Supports auto-negotiation: No
    Supported FEC modes: Not reported
    Advertised link modes:  10000baseT/Full
    Advertised pause frame use: No
    Advertised auto-negotiation: No
    Advertised FEC modes: Not reported
    Speed: 10000Mb/s
    Duplex: Full
    Port: FIBRE
    PHYAD: 0
    Transceiver: internal
    Auto-negotiation: off
    Supports Wake-on: d
    Wake-on: d
    Current message level: 0x00000014 (20)
                   link ifdown
    Link detected: yes
```

## IP addressing IP寻址 

The following section describes the process of configuring your system’s IP address and default gateway needed for communicating on a local area  network and the Internet.
以下部分介绍配置系统IP地址和默认网关的过程，这些地址和网关是在局域网和Internet上进行通信所需的。 

### Temporary IP address assignment 临时IP地址分配 

For temporary network configurations, you can use the `ip` command which is also found on most other GNU/Linux operating systems. The `ip` command allows you to configure settings which take effect immediately – however they are not persistent and will be lost after a reboot.
对于临时网络配置，您可以使用 `ip` 命令，该命令也可以在大多数其他GNU/Linux操作系统上找到。 `ip` 命令允许您配置立即生效的设置-但它们不是持久性的，并且在重新启动后会丢失。

To temporarily configure an IP address, you can use the `ip` command in the following manner. Modify the IP address and subnet mask to match your network requirements.
要临时配置IP地址，您可以按以下方式使用 `ip` 命令。修改IP地址和子网掩码以符合您的网络要求。

```auto
sudo ip addr add 10.102.66.200/24 dev enp0s25
```

The `ip` can then be used to set the link up or down.
然后，可使用 `ip` 来设置链路的接通或断开。

```auto
ip link set dev enp0s25 up
ip link set dev enp0s25 down
```

To verify the IP address configuration of `enp0s25`, you can use the `ip` command in the following manner:
要验证 `enp0s25` 的IP地址配置，您可以按以下方式使用 `ip` 命令：

```auto
ip address show dev enp0s25
10: enp0s25: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default qlen 1000
    link/ether 00:16:3e:e2:52:42 brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 10.102.66.200/24 brd 10.102.66.255 scope global dynamic eth0
       valid_lft 2857sec preferred_lft 2857sec
    inet6 fe80::216:3eff:fee2:5242/64 scope link
       valid_lft forever preferred_lft forever6
```

To configure a default gateway, you can use the `ip` command in the following manner. Modify the default gateway address to match your network requirements.
要配置默认网关，您可以按以下方式使用 `ip` 命令。修改默认网关地址以符合您的网络要求。

```auto
sudo ip route add default via 10.102.66.1
```

You can also use the `ip` command to verify your default gateway configuration, as follows:
您也可以使用 `ip` 命令验证默认网关配置，如下所示：

```auto
ip route show
default via 10.102.66.1 dev eth0 proto dhcp src 10.102.66.200 metric 100
10.102.66.0/24 dev eth0 proto kernel scope link src 10.102.66.200
10.102.66.1 dev eth0 proto dhcp scope link src 10.102.66.200 metric 100 
```

If you require DNS for your temporary network configuration, you can add DNS server IP addresses in the file `/etc/resolv.conf`. In general, editing `/etc/resolv.conf` directly is not recommended, but this is a temporary and non-persistent configuration. The example below shows how to enter two DNS servers to `/etc/resolv.conf`, which should be changed to servers appropriate for your network. A more lengthy description of the proper (persistent) way to do DNS client  configuration is in a following section.
如果临时网络配置需要DNS，可以在文件 `/etc/resolv.conf` 中添加DNS服务器IP地址。一般来说，不建议直接编辑 `/etc/resolv.conf` ，但这是一个临时的非持久性配置。下面的示例显示了如何在 `/etc/resolv.conf` 中输入两个DNS服务器，应将其更改为适合您网络的服务器。下一节将详细介绍DNS客户端配置的正确（持久）方法。

```auto
nameserver 8.8.8.8
nameserver 8.8.4.4
```

If you no longer need this configuration and wish to purge all IP configuration from an interface, you can use the `ip` command with the flush option:
如果您不再需要此配置并希望从接口清除所有IP配置，则可以使用带有flush选项的 `ip` 命令：

```auto
ip addr flush eth0
```

> **Note 注意**
>  Flushing the IP configuration using the `ip` command does not clear the contents of `/etc/resolv.conf`. You must remove or modify those entries manually (or re-boot), which should also cause `/etc/resolv.conf`, which is a symlink to `/run/systemd/resolve/stub-resolv.conf`, to be re-written.
>  使用 `ip` 命令刷新IP配置不会清除 `/etc/resolv.conf` 的内容。您必须手动删除或修改这些条目（或重新引导），这也会导致重新写入 `/etc/resolv.conf` ，它是 `/run/systemd/resolve/stub-resolv.conf` 的符号链接。

### Dynamic IP address assignment (DHCP client) 动态IP地址分配（DHCP客户端） 

To configure your server to use DHCP for dynamic address assignment, create a Netplan configuration in the file `/etc/netplan/99_config.yaml`. The following example assumes you are configuring your first Ethernet interface identified as `enp3s0`.
要将服务器配置为使用DHCP进行动态地址分配，请在文件 `/etc/netplan/99_config.yaml` 中创建网络计划配置。以下示例假定您正在配置标识为 `enp3s0` 的第一个以太网接口。

```auto
network:
  version: 2
  renderer: networkd
  ethernets:
    enp3s0:
      dhcp4: true
```

The configuration can then be applied using the `netplan` command:
然后可以使用 `netplan` 命令应用配置：

```auto
sudo netplan apply
```

### Static IP address assignment 静态IP地址分配 

To configure your system to use static address assignment, create a `netplan` configuration in the file `/etc/netplan/99_config.yaml`. The example below assumes you are configuring your first Ethernet interface identified as `eth0`. Change the `addresses`, `routes`, and `nameservers` values to meet the requirements of your network.
要将系统配置为使用静态地址分配，请在文件 `/etc/netplan/99_config.yaml` 中创建 `netplan` 配置。下面的示例假设您正在配置标识为 `eth0` 的第一个以太网接口。更改 `addresses` 、 `routes` 和 `nameservers` 值以满足您的网络要求。

```auto
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      addresses:
        - 10.10.10.2/24
      routes:
        - to: default
          via: 10.10.10.1
      nameservers:
          search: [mydomain, otherdomain]
          addresses: [10.10.10.1, 1.1.1.1]
```

The configuration can then be applied using the `netplan` command.
然后可以使用 `netplan` 命令应用配置。

```auto
sudo netplan apply
```

> **NOTE 注意**
>  `netplan` in  Ubuntu Bionic 18.04 LTS doesn’t understand the “`to: default`” syntax to specify a default route, and should use the older `gateway4: 10.10.10.1` key instead of the whole `routes:` block.
> Ubuntu Bionic 18.04 LTS中的 `netplan` 不理解指定默认路由的“ `to: default` “语法，应该使用旧的 `gateway4: 10.10.10.1` 键而不是整个 `routes:` 块。

The loopback interface is identified by the system as `lo` and has a default IP address of 127.0.0.1. It can be viewed using the `ip` command.
系统将ICMP接口标识为 `lo` ，其默认IP地址为127.0.0.1。可以使用 `ip` 命令查看。

```auto
ip address show lo
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host
       valid_lft forever preferred_lft forever
```

## Name resolution 名称解析 

Name resolution (as it relates to IP networking) is the process of mapping  hostnames to IP addresses, and vice-versa, making it easier to identify  resources on a network. The following section will explain how to  properly configure your system for name resolution using DNS and static  hostname records.
名称解析（因为它与IP网络有关）是将主机名映射到IP地址的过程，反之亦然，使其更容易识别网络上的资源。以下部分将解释如何正确配置系统，以便使用DNS和静态主机名记录进行名称解析。 

### DNS client configuration DNS客户端配置 

Traditionally, the file `/etc/resolv.conf` was a static configuration file that rarely needed to be changed, or it automatically changed via DCHP client hooks. `systemd-resolved` handles nameserver configuration, and it should be interacted with through the `systemd-resolve` command. Netplan configures `systemd-resolved` to generate a list of nameservers and domains to put in `/etc/resolv.conf`, which is a symlink:
传统上，文件 `/etc/resolv.conf` 是一个静态配置文件，很少需要更改，或者通过DCHP客户端钩子自动更改。 `systemd-resolved` 处理名称服务器配置，应该通过 `systemd-resolve` 命令进行交互。Netplan配置 `systemd-resolved` 以生成要放入 `/etc/resolv.conf` 的名称服务器和域的列表，这是一个符号链接：

```auto
/etc/resolv.conf -> ../run/systemd/resolve/stub-resolv.conf
```

To configure the resolver, add the IP addresses of the appropriate nameservers for your network to the `netplan` configuration file. You can also add optional DNS suffix search-lists  to match your network domain names. The resulting file might look like  the following:
要配置解析器，请将网络的相应名称服务器的IP地址添加到 `netplan` 配置文件中。您还可以添加可选的DNS后缀搜索列表，以匹配您的网络域名。生成的文件可能如下所示：

```auto
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s25:
      addresses:
        - 192.168.0.100/24
      routes:
        - to: default
          via: 192.168.0.1
      nameservers:
          search: [mydomain, otherdomain]
          addresses: [1.1.1.1, 8.8.8.8, 4.4.4.4]
```

The *search* option can also be used with multiple domain names so that DNS queries  will be appended in the order in which they are entered. For example,  your network may have multiple sub-domains to search; a parent domain of *`example.com`*, and two sub-domains, *`sales.example.com`* and *`dev.example.com`*.
搜索选项也可以用于多个域名，以便DNS查询将按照输入的顺序追加。例如，您的网络可能有多个要搜索的子域;父域 `example.com` 和两个子域 `sales.example.com` 和 `dev.example.com` 。

If you have multiple domains you wish to search, your configuration might look like the following:
如果您有多个域要搜索，您的配置可能如下所示： 

```auto
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s25:
      addresses:
        - 192.168.0.100/24
      routes:
        - to: default
          via: 192.168.0.1
      nameservers:
          search: [example.com, sales.example.com, dev.example.com]
          addresses: [1.1.1.1, 8.8.8.8, 4.4.4.4]
```

If you try to ping a host with the name `server1`, your system will automatically query DNS for its Fully Qualified Domain Name (FQDN) in the following order:
如果您尝试ping一个名称为 `server1` 的主机，您的系统将按以下顺序自动查询DNS以查找其完全限定域名（Fully Qualified Domain Name，简称FQDN）：

1. `server1.example.com`
2. `server1.sales.example.com`
3. `server1.dev.example.com`

If no matches are found, the DNS server will provide a result of *notfound* and the DNS query will fail.
如果没有找到匹配项，DNS服务器将提供notfound结果，DNS查询将失败。

### Static hostnames 静态主机名 

Static hostnames are locally defined hostname-to-IP mappings located in the file `/etc/hosts`. Entries in the `hosts` file will have precedence over DNS by default. This means that if your  system tries to resolve a hostname and it matches an entry in `/etc/hosts`, it will not attempt to look up the record in DNS. In some  configurations, especially when Internet access is not required, servers that communicate with a limited number of resources can be conveniently set to use static hostnames instead of DNS.
静态主机名是本地定义的主机名到IP的映射，位于文件 `/etc/hosts` 中。默认情况下， `hosts` 文件中的DNS优先于DNS。这意味着，如果您的系统尝试解析主机名，并且它与 `/etc/hosts` 中的条目匹配，则它不会尝试在DNS中查找记录。在某些配置中，特别是当不需要Internet访问时，可以方便地将与有限数量的资源通信的服务器设置为使用静态主机名而不是DNS。

The following is an example of a `hosts` file where a number of local servers have been identified by simple  hostnames, aliases and their equivalent Fully Qualified Domain Names  (FQDN’s):
以下是一个 `hosts` 文件的示例，其中许多本地服务器已通过简单的主机名、别名及其等效的完全限定域名（FullyQualified Domain Name，简称FQ）来标识：

```auto
127.0.0.1   localhost
127.0.1.1   ubuntu-server
10.0.0.11   server1 server1.example.com vpn
10.0.0.12   server2 server2.example.com mail
10.0.0.13   server3 server3.example.com www
10.0.0.14   server4 server4.example.com file
```

> **Note 注意**
>  In this example, notice that each of the servers were given aliases in addition to their proper names and FQDN’s. *Server1* has been mapped to the name *vpn*, *server2* is referred to as *mail*, *server3* as *www*, and *server4* as *file*.
>  在本例中，请注意，每个服务器除了它们的专有名称和别名之外，还被赋予了别名。服务器1被映射为名称vpn，服务器2被称为邮件，服务器3被称为www，服务器4被称为文件。

### Name Service Switch (NSS) configuration 名称服务交换机（NSS）配置 

The order in which your system selects a method of resolving hostnames to  IP addresses is controlled by the Name Service Switch (NSS)  configuration file `/etc/nsswitch.conf`. As mentioned in the previous section, typically static hostnames defined in the systems `/etc/hosts` file have precedence over names resolved from DNS. The following is an  example of the line responsible for this order of hostname lookups in  the file `/etc/nsswitch.conf`.
系统选择将主机名解析为IP地址的方法的顺序由名称服务交换机（NSS）配置文件 `/etc/nsswitch.conf` 控制。如前一节所述，系统 `/etc/hosts` 文件中定义的静态主机名通常优先于从DNS解析的名称。下面是文件 `/etc/nsswitch.conf` 中负责此主机名查找顺序的行的示例。

```auto
hosts:          files mdns4_minimal [NOTFOUND=return] dns mdns4
```

- **`files`** first tries to resolve static hostnames located in `/etc/hosts`.
   `files` 首先尝试解析位于 `/etc/hosts` 中的静态主机名。
- **`mdns4_minimal`** attempts to resolve the name using Multicast DNS.
   `mdns4_minimal` 尝试使用多播DNS解析名称。
- **`[NOTFOUND=return]`** means that any response of `notfound` by the preceding `mdns4_minimal` process should be treated as authoritative and that the system should not try to continue hunting for an answer.
   `[NOTFOUND=return]` 意味着前面的 `mdns4_minimal` 进程对 `notfound` 的任何响应都应该被视为权威的，并且系统不应该试图继续寻找答案。
- **`dns`** represents a legacy unicast DNS query.
   `dns` 表示传统单播DNS查询。
- **mdns4** represents a multicast DNS query.
  mdns4表示多播DNS查询。

To modify the order of these name resolution methods, you can simply change the `hosts:` string to the value of your choosing. For example, if you prefer to use legacy unicast DNS versus multicast DNS, you can change the string in `/etc/nsswitch.conf` as shown below:
要修改这些名称解析方法的顺序，只需将 `hosts:` 字符串更改为您选择的值。例如，如果您更喜欢使用传统单播DNS而不是多播DNS，则可以更改 `/etc/nsswitch.conf` 中的字符串，如下所示：

```auto
hosts:          files dns [NOTFOUND=return] mdns4_minimal mdns4
```

## Bridging multiple interfaces 桥接多个接口 

Bridging is a more advanced configuration, but is very useful in multiple  scenarios. One scenario is setting up a bridge with multiple network  interfaces, then using a firewall to filter traffic between two network  segments. Another scenario is using bridge on a system with one  interface to allow virtual machines direct access to the outside  network. The following example covers the latter scenario:
桥接是一种更高级的配置，但在多个场景中非常有用。一种情况是建立一个具有多个网络接口的网桥，然后使用防火墙过滤两个网段之间的流量。另一种情况是在具有一个接口的系统上使用网桥，以允许虚拟机直接访问外部网络。下面的示例涵盖了后一种情况： 

Configure the bridge by editing your `netplan` configuration found in `/etc/netplan/`, entering the appropriate values for your physical interface and network:
通过编辑在 `/etc/netplan/` 中找到的 `netplan` 配置来配置网桥，为物理接口和网络输入适当的值：

```auto
network:
  version: 2
  renderer: networkd
  ethernets:
    enp3s0:
      dhcp4: no
  bridges:
    br0:
      dhcp4: yes
      interfaces:
        - enp3s0
```

Now apply the configuration to enable the bridge:
现在应用配置以启用网桥： 

```auto
sudo netplan apply
```

The new bridge interface should now be up and running. The `brctl` provides useful information about the state of the bridge, controls which interfaces are part of the bridge, etc. See `man brctl` for more information.
新的网桥接口现在应该已经启动并运行了。 `brctl` 提供有关网桥状态的有用信息，控制哪些接口是网桥的一部分等。有关更多信息，请参见 `man brctl` 。

## networkd-dispatcher for hook scripts 钩子脚本的网络调度程序 

Users of the former  `ifupdown` may be familiar with using hook scripts (e.g., pre-up, post-up) in their interfaces file. [Netplan configuration](https://netplan.readthedocs.io/en/stable/netplan-yaml/) does not currently support hook scripts in its configuration definition.
前者 `ifupdown` 的用户可能熟悉使用钩子脚本（例如，pre-up、post-up）。网络计划配置当前在其配置定义中不支持挂钩脚本。

Instead, to achieve this functionality with the `networkd` renderer, users can use [networkd-dispatcher](http://manpages.ubuntu.com/manpages/focal/man8/networkd-dispatcher.8.html). The package provides both users and packages with hook points when  specific network states are reached, to aid in reacting to network  state.
相反，要使用 `networkd` 渲染器实现此功能，用户可以使用networkd-dispatcher。当达到特定的网络状态时，该软件包为用户和软件包提供挂钩点，以帮助对网络状态做出反应。

> **Note**: 注意：
>  If you are on Desktop (not Ubuntu Server) the network is driven by Network Manager - in that case you need [NM Dispatcher scripts](https://developer.gnome.org/NetworkManager/unstable/NetworkManager.html) instead.
>  如果你在桌面（不是Ubuntu服务器）上，网络是由网络管理器驱动的-在这种情况下，你需要NM Dispatcher脚本。

The [Netplan FAQ has a great table](https://netplan.io/faq/#use-pre-up%2C-post-up%2C-etc.-hook-scripts) that compares event timings between `ifupdown`/`systemd-networkd`/`network-manager`.
Netplan FAQ有一个很棒的表格，比较了 `ifupdown` / `systemd-networkd` / `network-manager` 之间的事件时间。

It is important to be aware that these hooks run asynchronously; i.e. they will not block transition into another state.
重要的是要知道这些钩子是异步运行的;也就是说，它们不会阻塞到另一个状态的转换。 

The [Netplan FAQ also has an example](https://netplan.io/faq/#example-for-an-ifupdown-legacy-hook-for-post-up%2Fpost-down-states) on converting an old `ifupdown` hook to `networkd-dispatcher`.
Netplan FAQ也有一个将旧的 `ifupdown` 钩子转换为 `networkd-dispatcher` 的示例。

## Resources 资源 

- The [Ubuntu Wiki Network page](https://help.ubuntu.com/community/Network) has links to articles covering more advanced network configuration.
  Ubuntu Wiki网络页面提供了一些链接，可以链接到介绍更高级网络配置的文章。
- The [Netplan website](https://netplan.io) has additional [examples](https://netplan.readthedocs.io/en/stable/netplan-yaml/#) and documentation.
  Netplan网站提供了其他示例和文档。
- The [Netplan man page](https://manpages.ubuntu.com/manpages/focal/man5/netplan.5.html) has more information on Netplan.
  Netplan手册页提供了有关Netplan的更多信息。
- The [systemd-resolved man page](https://manpages.ubuntu.com/manpages/focal/man8/systemd-resolved.8.html) has more information on systemd-resolved service.
  systemd解析的手册页提供了有关systemd解析的服务的更多信息。
- For more information on *bridging* see the [netplan.io examples page](https://netplan.readthedocs.io/en/stable/netplan-yaml/#properties-for-device-type-bridges)
  有关桥接的更多信息，请参见netplan.io示例页面

------

# About Dynamic Host Configuration Protocol (DHCP) 关于动态主机配置协议（DHCP） 

The Dynamic Host Configuration Protocol (DHCP) is a network service that  enables host computers to be automatically assigned settings from a  server as opposed to manually configuring each network host. Computers  configured to be DHCP clients have no control over the settings they  receive from the DHCP server, and the configuration is transparent to  the computer’s user.
动态主机配置协议（DHCP）是一种网络服务，它使主机计算机能够从服务器自动分配设置，而不是手动配置每个网络主机。配置为DHCP客户端的计算机无法控制它们从DHCP服务器接收的设置，并且配置对计算机的用户是透明的。 

The most common settings provided by a DHCP server to DHCP clients include:
DHCP服务器向DHCP客户端提供的最常见设置包括： 

- IP address and netmask
  IP地址和网络掩码 
- IP address of the default-gateway to use
  要使用的默认网关的IP地址 
- IP addresses of the DNS servers to use
  要使用的DNS服务器的IP地址 

However, a DHCP server can also supply configuration properties such as:
但是，DHCP服务器还可以提供配置属性，例如： 

- Hostname
- Domain name 域名 
- Time server 时间服务器 
- Print server 打印服务器 

The advantage of using DHCP is that any changes to the network, such as a  change in the DNS server address, only need to be changed at the DHCP  server, and all network hosts will be reconfigured the next time their  DHCP clients poll the DHCP server. As an added advantage, it is also  easier to integrate new computers into the network, as there is no need  to check for the availability of an IP address. Conflicts in IP address  allocation are also reduced.
使用DHCP的优点是，对网络的任何更改（如DNS服务器地址的更改）只需在DHCP服务器上更改，并且所有网络主机将在其DHCP客户端下次轮询DHCP服务器时重新配置。作为一个额外的优势，它也更容易将新计算机集成到网络中，因为不需要检查IP地址的可用性。IP地址分配中的冲突也减少了。 

## DHCP configuration DHCP配置 

A DHCP server can provide configuration settings using the following methods:
DHCP服务器可以使用以下方法提供配置设置： 

### Manual allocation (MAC address) 手动分配（MAC地址） 

This method uses DHCP to identify the unique hardware address of each  network card connected to the network, and then supplies a static  configuration each time the DHCP client makes a request to the DHCP  server using that network device. This ensures that a particular address is assigned automatically to that network card, based on its MAC  address.
此方法使用DHCP来标识连接到网络的每个网卡的唯一硬件地址，然后在每次DHCP客户端使用该网络设备向DHCP服务器发出请求时提供静态配置。这可确保根据网卡的MAC地址自动将特定地址分配给该网卡。 

### Dynamic allocation (address pool) 动态分配（地址池） 

In this method, the DHCP server assigns an IP address from a pool of  addresses (sometimes also called a range or scope) for a period of time  (known as a lease) configured on the server, or until the client informs the server that it doesn’t need the address anymore. This way, the  clients receive their configuration properties dynamically and on a  “first come, first served” basis. When a DHCP client is no longer on the network for a specified period, the configuration is expired and  released back to the address pool for use by other DHCP clients. After  the lease period expires, the client must renegotiate the lease with the server to maintain use of the same address.
在这种方法中，DHCP服务器从地址池（有时也称为范围或作用域）中分配一个IP地址，并在服务器上配置一段时间（称为租约），或者直到客户端通知服务器它不再需要该地址。这样，客户端动态地并在“先到先得”的基础上接收其配置属性。当DHCP客户端在指定的时间段内不在网络上时，配置将过期并释放回地址池供其他DHCP客户端使用。在租约到期后，客户端必须与服务器重新协商租约，以保持使用相同的地址。 

### Automatic allocation 自动分配 

Using this method, the DHCP automatically assigns an IP address permanently  to a device, selecting it from a pool of available addresses. Usually,  DHCP is used to assign a temporary address to a client, but a DHCP  server can allow an infinite lease time.
使用此方法，DHCP自动将IP地址永久分配给设备，从可用地址池中选择该地址。通常，DHCP用于为客户端分配临时地址，但DHCP服务器可以允许无限的租用时间。 

The last two methods can be considered “automatic” because in each case the DHCP server assigns an address with no extra intervention needed. The  only difference between them is in how long the IP address is leased; in other words, whether a client’s address varies over time.
最后两种方法可以被认为是“自动”的，因为在每种情况下，DHCP服务器都分配一个地址，而不需要额外的干预。它们之间的唯一区别是IP地址租用的时间;换句话说，客户端的地址是否随时间而变化。 

## Available servers 可用服务器 

Ubuntu makes two DHCP servers available:
Ubuntu提供了两个DHCP服务器： 

- `isc-dhcp-server`:
   This server installs `dhcpd`, the dynamic host configuration protocol daemon. Although Ubuntu still supports `isc-dhcp-server`, this software is [no longer supported by its vendor](https://www.isc.org/blogs/isc-dhcp-eol/).
   此服务器安装 `dhcpd` ，动态主机配置协议守护程序。虽然Ubuntu仍然支持 `isc-dhcp-server` ，但其供应商不再支持该软件。

  Find out [how to install and configure `isc-dhcp-server`](https://ubuntu.com/server/docs/how-to-install-and-configure-isc-dhcp-server).
  了解如何安装和配置 `isc-dhcp-server` 。

- `isc-kea`:
   [Kea](https://www.isc.org/kea/) was created by ISC to replace `isc-dhcp-server` – It is supported in Ubuntu releases from 23.04 onwards.
   Kea是由ISC创建的，用于替换 `isc-dhcp-server` —它在Ubuntu 23.04版本中得到支持。

  Find out [how to install and configure `isc-kea`](https://ubuntu.com/server/docs/how-to-install-and-configure-isc-kea).
  了解如何安装和配置 `isc-kea` 。

## References 引用 

- The [isc-dhcp-server Ubuntu Wiki](https://help.ubuntu.com/community/isc-dhcp-server) page has more information.
  isc—dhcp—server Ubuntu Wiki页面有更多信息。
- For more `/etc/dhcp/dhcpd.conf` options see the [dhcpd.conf man page](https://manpages.ubuntu.com/manpages/focal/en/man5/dhcpd.conf.5.html).
  有关更多 `/etc/dhcp/dhcpd.conf` 选项，请参见dhcpd. conf手册页。
- [ISC dhcp-server ISC dhcp服务器](https://www.isc.org/software/dhcp)
- [ISC Kea Documentation ISC Kea文档](https://kb.isc.org/docs/kea-administrator-reference-manual)

------

# About time synchronisation 关于时间同步 

Network Time Protocol (NTP) is a networking protocol for synchronising time  over a network. Basically, a client requests the current time from a  server, and uses it to set its own clock.
网络时间协议（NTP）是一种用于在网络上同步时间的网络协议。基本上，客户端从服务器请求当前时间，并使用它来设置自己的时钟。 

Behind this simple description, there is a lot of complexity. There are three  tiers of NTP servers; tier one NTP servers are connected to atomic  clocks, while tier two and tier three three servers spread the load of  actually handling requests across the Internet.
在这个简单的描述背后，有很多复杂性。NTP服务器有三层;第一层NTP服务器连接到原子钟，而第二层和第三层服务器将实际处理请求的负载分散在整个Internet上。 

The client software is also a lot more complex than you might expect. It  must factor in communication delays and adjust the time in a way that  does not upset all the other processes that run on the server. Luckily,  all that complexity is hidden from you!
客户端软件也比你想象的要复杂得多。它必须考虑通信延迟，并以不会扰乱服务器上运行的所有其他进程的方式调整时间。幸运的是，所有这些复杂性都隐藏在您的视线之外！ 

By default, Ubuntu uses `timedatectl`/`timesyncd` to synchronise time, and they are available by default. See our guide If you would like to know [how to configure `timedatectl` and `timesyncd`](https://ubuntu.com/server/docs/use-timedatectl-and-timesyncd).
默认情况下，Ubuntu使用 `timedatectl` / `timesyncd` 来同步时间，它们默认可用。如果您想了解如何配置 `timedatectl` 和 `timesyncd` ，请参阅我们的指南。

Users can also optionally [use `chrony` to serve NTP](https://ubuntu.com/server/docs/how-to-serve-the-network-time-protocol-with-chrony).
用户还可以选择使用 `chrony` 来提供NTP。

## How time synchronisation works 时间同步如何工作 

Since Ubuntu 16.04, `timedatectl`/`timesyncd` (which are part of `systemd`) replace most of `ntpdate`/`ntp`.
从Ubuntu 16.04开始， `timedatectl` / `timesyncd` （是 `systemd` 的一部分）取代了大部分的 `ntpdate` / `ntp` 。

### About `timesyncd` 关于 `timesyncd` 

`timesyncd` replaces not only `ntpdate`, but also the client portion of `chrony` (formerly `ntpd`). So, on top of the one-shot action that `ntpdate` provided on boot and network activation, `timesyncd` now regularly checks and keeps your local time in sync. It also stores  time updates locally, so that after reboots the time monotonically  advances (if applicable).
 `timesyncd` 不仅取代了 `ntpdate` ，还取代了 `chrony` （以前的 `ntpd` ）的客户端部分。因此，除了4 #在靴子和网络激活时提供的一次性操作之外，5 #现在还定期检查并保持本地时间同步。它还在本地存储时间更新，以便在重新启动后时间单调前进（如果适用）。

### About `timedatectl` 关于 `timedatectl` 

If `chrony` is installed, `timedatectl` steps back to let `chrony` handle timekeeping. This ensures that no two time-syncing services can conflict with each other.
如果安装了 `chrony` ，则 `timedatectl` 后退一步，让 `chrony` 处理计时。这确保了没有两个时间同步服务可以相互冲突。

`ntpdate` is now considered deprecated in favor of `timedatectl` (or `chrony`) and is no longer installed by default. `timesyncd` will generally keep your time in sync, and `chrony` will help with more complex cases. But if you had one of a few known special `ntpdate` use cases, consider the following:
 `ntpdate` 现在被认为是不推荐使用的，而支持 `timedatectl` （或 `chrony` ），并且默认情况下不再安装。 `timesyncd` 通常会让你的时间保持同步， `chrony` 将有助于更复杂的情况。但是，如果你有几个已知的特殊 `ntpdate` 用例之一，请考虑以下内容：

- If you require a one-shot sync, use: `chronyd -q`
  如果需要单次同步，请使用：用途： `chronyd -q` 
- If you require a one-shot time check (without setting the time), use: `chronyd -Q`
  如果需要一次性时间检查（不设置时间），请使用：用途： `chronyd -Q` 

While use of `ntpd` is no longer recommended, this also still applies to `ntpd` being installed to retain any previous behaviour/config that you had  through an upgrade. However, it also implies that on an upgrade from a  former release, `ntp`/`ntpdate` might still be installed and therefore renders the new `systemd`-based services disabled.
虽然不再推荐使用 `ntpd` ，但这仍然适用于安装的 `ntpd` ，以保留您通过升级获得的任何以前的行为/配置。但是，这也意味着在从以前的版本升级时，可能仍然会安装 `ntp` / `ntpdate` ，因此会禁用基于 `systemd` 的新服务。

## Further reading 进一步阅读 

- [ntp.org: home of the Network Time Protocol project
   ntp.org：网络时间协议项目的主页](http://www.ntp.org/)
- [pool.ntp.org: project of virtual cluster of timeservers
   pool.ntp.org：时间服务器虚拟集群项目](http://www.pool.ntp.org/)
- [Freedesktop.org info on timedatectl](https://www.freedesktop.org/software/systemd/man/timedatectl.html)
- [Freedesktop.org info on systemd-timesyncd service
   Freedesktop.org关于systemd-timesyncd服务的信息](https://www.freedesktop.org/software/systemd/man/systemd-timesyncd.service.html#)
- [Chrony FAQ Chrony常见问题](https://chrony.tuxfamily.org/faq.html)
- [Feeding chrony from GPSD
   来自GPSD的进食时间](https://gpsd.gitlab.io/gpsd/gpsd-time-service-howto.html#_feeding_chrony_from_gpsd)
- Also see the [Ubuntu Time wiki page](https://help.ubuntu.com/community/UbuntuTime) for more information.
  更多信息请参见Ubuntu Time wiki页面。

------

# About DPDK 关于DPDK 

The Data Plane Development Kit (DPDK) is a set of libraries and drivers for fast packet processing, which runs mostly in Linux userland. This set  of libraries provides the so-called “Environment Abstraction Layer”  (EAL). The EAL hides the details of the environment and provides a  standard programming interface. Common use cases are around special  solutions, such as network function virtualisation and advanced  high-throughput network switching.
数据平面开发工具包（DPDK）是一组用于快速数据包处理的库和驱动程序，主要运行在Linux用户环境中。这组库提供了所谓的“环境抽象层”（EAL）。EAL隐藏了环境的细节，并提供了一个标准的编程接口。常见的用例是围绕特殊解决方案，例如网络功能虚拟化和高级高吞吐量网络交换。 

The DPDK uses a run-to-completion model for fast data plane performance and accesses devices via polling to eliminate the latency of interrupt  processing, albeit with the tradeoff of higher CPU consumption. It was  designed to run on any processor. The first supported CPU was Intel x86  and it is now extended to IBM PPC64 and ARM64.
DPDK使用运行到完成模型来实现快速数据平面性能，并通过轮询访问设备以消除中断处理的延迟，尽管代价是更高的CPU消耗。它被设计为在任何处理器上运行。第一个支持的CPU是Intel x86，现在扩展到IBM PPC 64和ARM 64。 

Ubuntu provides some additional infrastructure to increase DPDK’s usability.
Ubuntu提供了一些额外的基础设施来增加DPDK的可用性。 

## Prerequisites 先决条件 

This package is currently compiled for the lowest possible CPU requirements allowed by upstream. Starting with [DPDK 17.08](https://git.dpdk.org/dpdk/commit/?id=f27769f796a0639368117ce22fb124b6030dbf73), that means it requires at least SSE4_2 and for anything else activated by -march=corei7 (in GCC) to be supported by the CPU.
这个包目前是为上游允许的最低CPU要求编译的。从DPDK 17.08开始，这意味着它至少需要SSE4_2以及由—march = corei7（在GCC中）激活的任何其他内容才能得到CPU的支持。

The list of upstream DPDK-supported network cards can be found at [supported NICs](http://dpdk.org/doc/nics). However, a lot of those are disabled by default in the upstream project as they are not yet in a stable state. The subset of network cards that DPDK has enabled in the package (as available in Ubuntu 16.04) is:
上游DPDK支持的网卡列表可以在supported URL中找到。但是，由于它们尚未处于稳定状态，因此在上游项目中默认情况下禁用了其中的许多功能。DPDK在软件包中启用的网卡子集（在Ubuntu 16.04中可用）是：

DPDK has “userspace” drivers for the cards called PMDs.
DPDK有“用户空间”驱动程序，用于称为PMD的卡。
 The packages for these follow the pattern of `librte-pmd-<type>-<version>`. Therefore the example for an Intel e1000 in 18.11 would be `librte-pmd-e1000-18.11`.
 这些包遵循 `librte-pmd-<type>-<version>` 的模式。因此，18.11中英特尔e1000的示例为 `librte-pmd-e1000-18.11` 。

The more commonly used, tested and fully supported drivers are installed as dependencies of `dpdk`. But there are [many more “in-universe”](https://help.ubuntu.com/community/Repositories/Ubuntu#The_Four_Main_Repositories) that follow the same naming pattern.
更常用、测试和完全支持的驱动程序作为 `dpdk` 的依赖项安装。但是还有更多的“宇宙中”遵循相同的命名模式。

## 

## Unassign the default kernel drivers  取消分配默认内核驱动程序 

Cards must be unassigned from their kernel driver and instead be assigned to `uio_pci_generic` of `vfio-pci`. `uio_pci_generic` is older and it’s (usually) easier to get it to work. However, it also has fewer features and less isolation.
卡必须从其内核驱动程序中取消分配，而是分配给 `vfio-pci` 中的 `uio_pci_generic` 。 `uio_pci_generic` 是旧的，它（通常）更容易让它工作。然而，它也有更少的功能和更少的隔离。

The newer VFIO-PCI requires that you activate the following kernel  parameters to enable the input-output memory management unit (IOMMU):
较新的VFIO-PCI要求您激活以下内核参数以启用输入输出内存管理单元（IOMMU）： 

```auto
iommu=pt intel_iommu=on          
```

Alternatively, on AMD: 或者，在AMD上： 

```auto
amd_iommu=pt
```

On top of VFIO-PCI, you must also configure and assign the IOMMU groups  accordingly. This is mostly done in firmware and by hardware layout –  you can check the group assignment the kernel probed in `/sys/kernel/iommu_groups/`.
在VFIO-PCI之上，您还必须相应地配置和分配IOMMU组。这主要是在固件和硬件布局中完成的-您可以检查内核在 `/sys/kernel/iommu_groups/` 中探测的组分配。

> **Note**: 注意：
>  VirtIO is special. DPDK can directly work on these devices without `vfio_pci`/`uio_pci_generic`. However, to avoid issues that might arise from the kernel and DPDK  managing the device, you still need to unassign the kernel driver.
>  Virtio很特别。DPDK可以直接在这些设备上工作，而无需 `vfio_pci` / `uio_pci_generic` 。但是，为了避免内核和DPDK管理设备时可能出现的问题，您仍然需要取消分配内核驱动程序。

Manual configuration and status checks can be done via `sysfs`, or with the tool `dpdk_nic_bind`:
手动配置和状态检查可通过 `sysfs` 或工具 `dpdk_nic_bind` 完成：

```auto
dpdk_nic_bind.py --help
```

## Usage 使用 

```auto
dpdk-devbind.py [options] DEVICE1 DEVICE2 ....

where DEVICE1, DEVICE2 etc, are specified via PCI "domain:bus:slot.func" syntax
or "bus:slot.func" syntax. For devices bound to Linux kernel drivers, they may
also be referred to by Linux interface name e.g. eth0, eth1, em0, em1, etc.

Options:
--help, --usage:
    Display usage information and quit

-s, --status:
    Print the current status of all known network, crypto, event
    and mempool devices.
    For each device, it displays the PCI domain, bus, slot and function,
    along with a text description of the device. Depending upon whether the
    device is being used by a kernel driver, the igb_uio driver, or no
    driver, other relevant information will be displayed:
    * the Linux interface name e.g. if=eth0
    * the driver being used e.g. drv=igb_uio
    * any suitable drivers not currently using that device
        e.g. unused=igb_uio
    NOTE: if this flag is passed along with a bind/unbind option, the
    status display will always occur after the other operations have taken
    place.

--status-dev:
    Print the status of given device group. Supported device groups are:
    "net", "crypto", "event", "mempool" and "compress"

-b driver, --bind=driver:
    Select the driver to use or "none" to unbind the device

-u, --unbind:
    Unbind a device (Equivalent to "-b none")

--force:
    By default, network devices which are used by Linux - as indicated by
    having routes in the routing table - cannot be modified. Using the
    --force flag overrides this behavior, allowing active links to be
    forcibly unbound.
    WARNING: This can lead to loss of network connection and should be used
    with caution.

Examples:
---------

To display current device status:
    dpdk-devbind.py --status

To display current network device status:
    dpdk-devbind.py --status-dev net

To bind eth1 from the current driver and move to use igb_uio
    dpdk-devbind.py --bind=igb_uio eth1

To unbind 0000:01:00.0 from using any driver
    dpdk-devbind.py -u 0000:01:00.0

To bind 0000:02:00.0 and 0000:02:00.1 to the ixgbe kernel driver
    dpdk-devbind.py -b ixgbe 02:00.0 02:00.1
```

## DPDK device configuration DPDK设备配置 



The package `dpdk` provides *init* scripts that ease configuration of device assignment and huge pages. It also makes them persistent across reboots.                                      

​                    重试                                       

​                    错误原因                        

The following is an example of the file `/etc/dpdk/interfaces` configuring two ports of a network card: one with `uio_pci_generic` and the other with `vfio-pci`.                                      

​                    重试                                       

​                    错误原因                        

```auto
# <bus>         Currently only "pci" is supported
# <id>          Device ID on the specified bus
# <driver>      Driver to bind against (vfio-pci or uio_pci_generic)
#
# Be aware that the two DPDK compatible drivers uio_pci_generic and vfio-pci are
# part of linux-image-extra-<VERSION> package.
# This package is not always installed by default - for example in cloud-images.
# So please install it in case you run into missing module issues.
#
# <bus> <id>     <driver>
pci 0000:04:00.0 uio_pci_generic
pci 0000:04:00.1 vfio-pci     
```

Cards are identified by their PCI-ID. If you are need to check, you can use the tool `dpdk_nic_bind.py` to show the currently available devices – and the drivers they are assigned to. For example, running the command `dpdk_nic_bind.py --status` provides the following details:                                      

​                    重试                                       

​                    错误原因                        

```auto
Network devices using DPDK-compatible driver
============================================
0000:04:00.0 'Ethernet Controller 10-Gigabit X540-AT2' drv=uio_pci_generic unused=ixgbe

Network devices using kernel driver
===================================
0000:02:00.0 'NetXtreme BCM5719 Gigabit Ethernet PCIe' if=eth0 drv=tg3 unused=uio_pci_generic *Active*
0000:02:00.1 'NetXtreme BCM5719 Gigabit Ethernet PCIe' if=eth1 drv=tg3 unused=uio_pci_generic
0000:02:00.2 'NetXtreme BCM5719 Gigabit Ethernet PCIe' if=eth2 drv=tg3 unused=uio_pci_generic
0000:02:00.3 'NetXtreme BCM5719 Gigabit Ethernet PCIe' if=eth3 drv=tg3 unused=uio_pci_generic
0000:04:00.1 'Ethernet Controller 10-Gigabit X540-AT2' if=eth5 drv=ixgbe unused=uio_pci_generic

Other network devices
=====================
<none>
```

## DPDK hugepage configuration DPDK巨页配置 

DPDK makes heavy use of hugepages to eliminate pressure on the translation  lookaside buffer (TLB). Therefore, hugepages need to be configured in  your system. The `dpdk` package has a config file and scripts that try to ease hugepage configuration for DPDK in the form of `/etc/dpdk/dpdk.conf`.
DPDK大量使用大页面来消除翻译后备缓冲区（TLB）的压力。因此，需要在系统中配置hugepages。 `dpdk` 包有一个配置文件和脚本，试图以 `/etc/dpdk/dpdk.conf` 的形式简化DPDK的大页面配置。

If you have more consumers of hugepages than just DPDK in your system – or very special requirements for how your hugepages will be set up – you  likely want to allocate/control them yourself. If not, this can be a  great simplification to get DPDK configured for your needs.
如果您的系统中有比DPDK更多的hugepage消费者-或者对如何设置hugepage有非常特殊的要求-您可能希望自己分配/控制它们。如果没有，这可以极大地简化DPDK的配置以满足您的需求。 

As an example, we can specify a configuration of 1024 hugepages of 2M each and four 1G pages in `/etc/dpdk/dpdk.conf` by adding:
例如，我们可以在 `/etc/dpdk/dpdk.conf` 中指定1024个2 M的大页面和4个1G页面的配置，方法是添加：

```auto
NR_2M_PAGES=1024
NR_1G_PAGES=4
```

This supports configuring 2M and the larger 1G hugepages (or a mix of both). It will make sure there are proper `hugetlbfs` mountpoints for DPDK to find both sizes – no matter what size your  default hugepage is. The config file itself holds more details on  certain corner cases and a few hints if you want to allocate hugepages  manually via a kernel parameter.
这支持配置2 M和更大的1G hugepages（或两者的混合）。它将确保有适当的 `hugetlbfs` 挂载点DPDK找到这两个大小-无论什么大小您的默认hugepage是。如果你想通过内核参数手动分配hugepages，配置文件本身包含了一些关于某些极端情况的细节和一些提示。

The size you want depends on your needs: 1G pages are certainly more  effective regarding TLB pressure, but there have been reports of them  fragmenting inside the DPDK memory allocations. Also, it can be harder  to find enough free space to set up a certain number of 1G pages later  in the life-cycle of a system.
您想要的大小取决于您的需求：1G页面在TLB压力方面肯定更有效，但有报告称它们在DPDK内存分配中碎片化。此外，在系统生命周期的后期，很难找到足够的可用空间来设置一定数量的1G页面。 

## Compile DPDK applications 编译DPDK应用程序 

Currently, there are not many consumers of the DPDK library that are stable and  released. Open vSwitch DPDK is an exception to that (see below) and more are appearing, but in general it may be that you will want to compile  an app against the library.
目前，没有太多的DPDK库的消费者是稳定的和发布的。Open vSwitch DPDK是一个例外（见下文），更多的出现，但一般来说，你可能会想编译一个应用程序对库。 

You will often find guides that tell you to fetch the DPDK sources, build  them to your needs and eventually build your application based on DPDK  by setting values `RTE_*` for the build system. Since Ubuntu provides an already-compiled DPDK for you can can skip all that.
你经常会发现一些指导，告诉你获取DPDK源代码，根据你的需要构建它们，并最终通过为构建系统设置值 `RTE_*` 来基于DPDK构建你的应用程序。由于Ubuntu提供了一个已经编译好的DPDK，你可以跳过这一切。

DPDK provides a [valid pkg-config file](https://people.freedesktop.org/~dbn/pkg-config-guide.html) to simplify setting the proper variables and options:
DPDK提供了有效的pkg-config文件来简化设置适当的变量和选项：

```auto
sudo apt-get install dpdk-dev libdpdk-dev
gcc testdpdkprog.c $(pkg-config --libs --cflags libdpdk) -o testdpdkprog
```

An example of a complex (auto-configure) user of pkg-config of DPDK  including fallbacks to older non pkg-config style can be seen in the [Open vSwitch build system](https://github.com/openvswitch/ovs/blob/master/acinclude.m4#L283).
在Open vSwitch构建系统中可以看到DPDK的pkg-config的复杂（自动配置）用户的示例，包括回退到旧的非pkg-config样式。

Depending on what you are building, it may be a good idea to install all DPDK  build dependencies before the make. On Ubuntu, this can be done  automatically with the following command:
根据您正在构建的内容，在make之前安装所有DPDK构建依赖项可能是一个好主意。在Ubuntu上，这可以通过以下命令自动完成： 

```auto
sudo apt-get install build-dep dpdk
```

## DPDK in KVM guests KVM来宾中的DPDK 

Even if you have no access to DPDK-supported network cards, you can still  work with DPDK by using its support for VirtIO. To do so, you must  create guests backed by hugepages (see above). In addition, you will  also need to have *at least* Streaming SIMD Extensions 3 (SSE3).
即使您无法访问支持DPDK的网卡，您仍然可以通过使用其对VirtIO的支持来使用DPDK。为此，您必须创建由hugepages支持的访客（见上文）。此外，您还需要至少具有Streaming SIMD Extensions 3（SSE 3）。

The default CPU model used by QEMU/libvirt is only up to SSE2. So, you will need to define a model that passes the proper feature flags (or use `host-passthrough`). As an example, you can add the following snippet to your virsh XML (or the equivalent virsh interface you use).
QEMU/libvirt使用的默认CPU型号最高为SSE 2。因此，您需要定义一个传递适当特征标志（或使用 `host-passthrough` ）的模型。例如，您可以将以下代码片段添加到virsh XML（或您使用的等效virsh接口）。

```auto
<cpu mode='host-passthrough'>
```

Nowadays, VirtIO supports multi-queue, which DPDK in turn can exploit for  increased speed. To modify a normal VirtIO definition to have multiple  queues, add the following snippet to your interface definition.
如今，VirtIO支持多队列，DPDK反过来可以利用它来提高速度。要修改普通VirtIO定义以拥有多个队列，请将以下代码片段添加到接口定义中。 

```auto
<driver name="vhost" queues="4"/>
```

This will enhance a normal VirtIO NIC to have multiple queues, which can later be consumed by e.g., DPDK in the guest.
这将增强普通的VirtIO NIC，使其具有多个队列，这些队列稍后可以由例如，DPDK在来宾中。 

## Use DPDK 使用DPDK 

Since DPDK itself is only a (massive) library, you most likely will continue to [Open vSwitch DPDK](https://ubuntu.com/server/docs/how-to-use-dpdk-with-open-vswitch) as an example to put it to use.
由于DPDK本身只是一个（大型）库，因此您很可能会继续使用Open vSwitch DPDK作为示例来使用它。

## Resources 资源 

- [DPDK documentation DPDK文档](http://dpdk.org/doc)
- [Release Notes matching the version packages in Ubuntu 16.04
   与Ubuntu 16.04中的版本包相匹配的发行说明](http://dpdk.org/doc/guides/rel_notes/release_2_2.html)
- [Linux DPDK user getting started
   Linux DPDK用户入门](http://dpdk.org/doc/guides/linux_gsg/index.html)
- [EAL command-line options
   EAL命令行选项](http://dpdk.org/doc/guides/testpmd_app_ug/run_app.html)
- [DPDK API documentation DPDK API文档](http://dpdk.org/doc/api/)
- [Open vSwitch DPDK installation
   打开vSwitch DPDK安装](https://github.com/openvswitch/ovs/blob/branch-2.5/INSTALL.DPDK.md)
- [Wikipedia definition of DPDK
   维基百科对DPDK的定义](https://en.wikipedia.org/wiki/Data_Plane_Development_Kit)

------

