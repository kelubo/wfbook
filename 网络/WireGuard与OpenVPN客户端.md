# WireGuard 与 OpenVPN 客户端
# ntroduction to WireGuard VPN WireGuard VPN简介 

WireGuard is a simple, fast and modern VPN implementation. It is widely deployed and can be used cross-platform.
WireGuard是一个简单，快速和现代的VPN实现。它被广泛部署，可以跨平台使用。 

VPNs have traditionally been hard to understand, configure and deploy.  WireGuard removed most of that complexity by focusing on its single  task, and leaving out things like key distribution and pushed  configurations. You get a network interface which encrypts and verifies  the traffic, and the remaining tasks like setting up addresses, routing, etc, are left to the usual system tools like [ip-route(8)](https://manpages.ubuntu.com/manpages/man8/ip-route.8.html) and [ip-address(8)](https://manpages.ubuntu.com/manpages/man8/ip-address.8.html).
传统上，VPN很难理解、配置和部署。WireGuard通过专注于单一任务来消除大部分复杂性，并省略了密钥分发和推送配置等内容。你得到一个网络接口，它加密和验证流量，剩下的任务，如设置地址，路由等，留给常用的系统工具，如ip-route（8）和ip-address（8）。

Setting up the cryptographic keys is very much similar to configuring SSH for  key based authentication: each side of the connection has its own  private and public key, and the peers’ public key, and this is enough to start encrypting and verifying the exchanged traffic.
设置加密密钥非常类似于为基于密钥的身份验证配置SSH：连接的每一端都有自己的私钥和公钥，以及对等方的公钥，这足以开始加密和验证交换的流量。 

For more details on how WireGuard works, and information on its  availability on other platforms, please see the references section.
有关WireGuard如何工作的更多详细信息以及有关其在其他平台上的可用性的信息，请参阅参考资料部分。 

## WireGuard concepts WireGuard概念 

It helps to think of WireGuard primarily as a network interface, like any  other. It will have the usual attributes, like IP address, CIDR, and  there will be some routing associated with it. But it also has  WireGuard-specific attributes, which handle the VPN part of things.
它有助于将WireGuard主要视为网络接口，就像其他任何接口一样。它将具有通常的属性，如IP地址，CIDR，并且将有一些与之关联的路由。但它也具有WireGuard特定的属性，这些属性处理VPN部分。 

All of this can be configured via different tools. WireGuard itself ships its own tools in the user-space package `wireguard-tools`: [`wg`](https://manpages.ubuntu.com/manpages/man8/wg.8.html) and [`wg-quick`](https://manpages.ubuntu.com/manpages/man8/wg-quick.8.html). But these are not strictly needed: any user space with the right  privileges and kernel calls can configure a WireGuard interface. For  example, `systemd-networkd` and `network-manager` can do it on their own, without the WireGuard user-space utilities.
所有这些都可以通过不同的工具进行配置。WireGuard本身在用户空间包 `wireguard-tools` 中提供了自己的工具： `wg` 和 `wg-quick` 。但这些并不是严格需要的：任何具有正确权限和内核调用的用户空间都可以配置WireGuard接口。例如， `systemd-networkd` 和 `network-manager` 可以自己完成，而不需要WireGuard用户空间实用程序。

Important attributes of a WireGuard interface are:
WireGuard接口的重要属性包括： 

- **Private key**: together with the corresponding public key, they are used to authenticate and encrypt data. This is generated with the `wg genkey` command.
  私钥：与相应的公钥一起用于验证和加密数据。这是用 `wg genkey` 命令生成的。

- **Listen port**: the UDP port that WireGuard will be listening to for incoming traffic.
  侦听端口：WireGuard将侦听传入流量的UDP端口。

- List of 

  peers

  , each one with:

  
  对等体列表，每个对等体具有： 

  - **Public key**: the public counterpart of the private key. Generated from the private key of that peer, using the `wg pubkey` command.
    公钥：私钥的公钥对应物。使用 `wg pubkey` 命令从该对等方的私钥生成。
  - **Endpoint**: where to send the encrypted traffic to. This is optional, but at least  one of the corresponding peers must have it to bootstrap the connection.
    端点：加密流量发送到的位置。这是可选的，但至少有一个相应的对等点必须有它来引导连接。
  - **Allowed IPs**: list of inner tunnel destination networks or addresses for this peer  when sending traffic, or, when receiving traffic, which source networks  or addresses are allowed to send traffic to us.
    允许的IP：发送流量时，此对等体的内部隧道目的地网络或地址列表，或者接收流量时，允许哪些源网络或地址向我们发送流量。

> **Note**: 注意：
>  Cryptography is not simple. When we say that, for example, a private key is used to decrypt or sign traffic, and a public key is used to encrypt or verify the authenticity of traffic, this is a simplification and is  hiding a lot of important details. WireGuard has a detailed explanation  of its protocols and cryptography handling [on its website](https://www.wireguard.com/protocol/).
>  密码学并不简单。例如，当我们说私钥用于解密或签名流量，公钥用于加密或验证流量的真实性时，这是一种简化，隐藏了许多重要的细节。WireGuard在其网站上对其协议和加密处理进行了详细解释。

These parameters can be set with the low-level [`wg`](https://manpages.ubuntu.com/manpages/man8/wg.8.html) tool, directly via the command line or with a configuration file. This  tool, however, doesn’t handle the non-WireGuard settings of the  interface. It won’t assign an IP address to it, for example, nor set up  routing. For this reason, it’s more common to use [`wg-quick`](https://manpages.ubuntu.com/manpages/man8/wg-quick.8.html).
这些参数可以使用低级 `wg` 工具直接通过命令行或配置文件进行设置。但是，此工具不处理接口的非WireGuard设置。例如，它不会为其分配IP地址，也不会设置路由。因此，更常见的是使用 `wg-quick` 。

`wg-quick` will handle the lifecycle of the WireGuard interface. It can bring it  up or down, set up routing, execute arbitrary commands before or after  the interface is up, and more. It augments the configuration file that `wg` can use, with its own extra settings, which is important to keep in mind when feeding that file to `wg`, as it will contain settings `wg` knows nothing about.
 `wg-quick` 将处理WireGuard接口的生命周期。它可以打开或关闭接口，设置路由，在接口打开之前或之后执行任意命令，等等。它增加了 `wg` 可以使用的配置文件，带有自己的额外设置，当将该文件提供给 `wg` 时，请记住这一点很重要，因为它将包含 `wg` 一无所知的设置。

The `wg-quick` configuration file can have an arbitrary name, and can even be placed anywhere on the system, but the best practice is to:
 `wg-quick` 配置文件可以具有任意名称，甚至可以放置在系统上的任何位置，但最佳做法是：

- Place the file in `/etc/wireguard`.
  将文件放入 `/etc/wireguard` 。
- Name it after the interface it controls.
  以它所控制的接口命名。 

For example, a file called `/etc/wireguard/wg0.conf` will have the needed configuration settings for a WireGuard network interface called `wg0`. By following this practice, you get the benefit of being able to call `wg-quick` with just the interface name:
例如，名为 `/etc/wireguard/wg0.conf` 的文件将包含名为 `wg0` 的WireGuard网络接口所需的配置设置。通过遵循此实践，您可以获得仅使用接口名称调用 `wg-quick` 的好处：

```bash
$ sudo wg-quick up wg0
```

That will bring the `wg0` interface up, give it an IP address, set up routing, and configure the  WireGuard-specific parameters for it to work. This interface is usually  called `wg0`, but can have any valid network interface name, like `office` (it doesn’t need an index number after the name), `home1`, etc. It can help to give it a meaningful name if you plan to connect to multiple peers.
这将启动 `wg0` 接口，为它给予IP地址，设置路由，并配置WireGuard特定的参数以使其工作。此接口通常称为 `wg0` ，但可以使用任何有效的网络接口名称，如 `office` （名称后不需要索引号）、 `home1` 等。如果您计划连接到多个对等体，则可以为它给予一个有意义的名称。

Let’s go over an example of such a configuration file:
让我们看一个这样的配置文件的例子： 

```auto
[Interface]
PrivateKey = eJdSgoS7BZ/uWkuSREN+vhCJPPr3M3UlB3v1Su/amWk=
ListenPort = 51000
Address = 10.10.11.10/24

[Peer]
# office
PublicKey = xeWmdxiLjgebpcItF1ouRo0ntrgFekquRJZQO+vsQVs=
Endpoint = wg.example.com:51000 # fake endpoint, just an example
AllowedIPs = 10.10.11.0/24, 10.10.10.0/24
```

In the `[Interface]` section: 在 `[Interface]` 部分中：

- **`Address`**: this is the IP address, and CIDR, that the WireGuard interface will be set up with.
   `Address` ：这是设置WireGuard接口所使用的IP地址和CIDR。
- **`ListenPort`**: the UDP port WireGuard will use for traffic (listening and sending).
   `ListenPort` ：WireGuard将用于流量（侦听和发送）的UDP端口。
- **`PrivateKey`**: the secret key used to decrypt traffic destined for this interface.
   `PrivateKey` ：用于解密发往此接口的流量的密钥。

The **peers** list, each one in its own `[Peer]` section (example above has just one), comes next:
接下来是对等体列表，每个对等体都在自己的 `[Peer]` 部分中（上面的示例只有一个）：

- **`PublicKey`**: the key that will be used to encrypt traffic to this peer.
   `PublicKey` ：将用于加密到此对等方的流量的密钥。
- **`Endpoint`**: where to send encrypted traffic to.
   `Endpoint` ：将加密流量发送到何处。
- **`AllowedIPs`**: when sending traffic, this is the list of target addresses that  identify this peer. When receiving traffic, it’s the list of addresses  that are allowed to be the source of the traffic.
   `AllowedIPs` ：发送流量时，这是标识此对等体的目标地址列表。当接收流量时，它是允许作为流量源的地址列表。

To generate the keypairs for each peer, the `wg` command is used:
要为每个对等体生成密钥对，请使用 `wg` 命令：

```bash
$ umask 077
$ wg genkey > wg0.key
$ wg pubkey < wg0.key > wg0.pub
```

And then the contents of `wg0.key` and `wg0.pub` can be used in the configuration file.
然后 `wg0.key` 和 `wg0.pub` 的内容可以在配置文件中使用。

This is what it looks like when this interface is brought up by `wg-quick`:
这是当这个接口被 `wg-quick` 打开时的样子：

```bash
$ sudo wg-quick up wg0
[#] ip link add wg0 type wireguard
[#] wg setconf wg0 /dev/fd/63
[#] ip -4 address add 10.10.11.10/24 dev wg0
[#] ip link set mtu 1420 up dev wg0
[#] ip -4 route add 10.10.10.0/24 dev wg0
```

This is what `wg-quick`:
这就是 `wg-quick` ：

- Created the WireGuard `wg0` interface.
  创建WireGuard `wg0` 接口。
- Configured it with the data from the configuration file.
  用配置文件中的数据配置了它。 
- Added the IP/CIDR from the `Address` field to the `wg0` interface.
  从 `Address` 字段添加IP/CIDR到 `wg0` 接口。
- Calculated a proper MTU (which can be overridden in the config if needed).
  计算出正确的MTU（如果需要，可以在配置中覆盖）。 
- Added a route for `AllowedIPs`.
  添加了 `AllowedIPs` 的路由。

Note that in this example `AllowedIPs` is a list of two CIDR network blocks, but `wg-quick` only added a route for `10.10.10.0/24` and skipped `10.10.11.0/24`. That’s because the `Address` was already specified as a `/24` one. Had we specified the address as `10.10.11.10/32` instead, then `wg-quick` would have added a route for `10.10.11.0/24` explicitly.
请注意，在此示例中， `AllowedIPs` 是两个CIDR网络块的列表，但 `wg-quick` 仅为 `10.10.10.0/24` 添加了路由，并跳过了 `10.10.11.0/24` 。这是因为 `Address` 已经被指定为 `/24` 。如果我们将地址指定为 `10.10.11.10/32` ，那么 `wg-quick` 将显式地为 `10.10.11.0/24` 添加一个路由。

To better understand how `AllowedIPs` work, let’s go through a quick example.
为了更好地理解 `AllowedIPs` 是如何工作的，让我们通过一个快速的例子。

Let’s say this system wants to send traffic to `10.10.10.201/24`. There is a route for it which says to use the `wg0` interface for that:
假设这个系统想要发送流量到 `10.10.10.201/24` 。有一个路由，它说使用 `wg0` 接口：

```bash
$ ip route get 10.10.10.201
10.10.10.201 dev wg0 src 10.10.11.10 uid 1000
    cache
```

Since `wg0` is a WireGuard interface, it will consult its configuration to see if any peer has that target address in the `AllowedIPs` list. Turns out one peer has it, in which case the traffic will:
由于 `wg0` 是一个WireGuard接口，它将查询其配置，以查看是否有任何对等体在 `AllowedIPs` 列表中具有该目标地址。结果是一个对等体拥有它，在这种情况下，流量将：

a) Be authenticated as us, and encrypted for that peer.
a）作为我们进行身份验证，并为该对等体加密。
 b) Sent away via the configured `Endpoint`.
 B）通过配置的 `Endpoint` 发送。

Now let’s picture the reverse. This system received traffic on the `ListenPort` UDP port. If it can be decrypted, and verified as having come from one  of the listed peers using its respective public key, and if the source  IP matches the corresponding `AllowedIPs` list, then the traffic is accepted.
现在让我们反过来想。此系统在 `ListenPort` UDP端口上接收流量。如果它可以被解密，并且被验证为来自使用其相应公钥的所列出的对等体之一，并且如果源IP与对应的 `AllowedIPs` 列表匹配，则流量被接受。

What if there is no `Endpoint`? Well, to bootstrap the VPN, at least one of the peers must have an `Endpoint`, or else it won’t know where to send the traffic to, and you will get an error saying “Destination address required” (see the [troubleshooting section](https://ubuntu.com/server/docs/troubleshooting-wireguard-vpn) for details).
如果没有 `Endpoint` 呢？好吧，要引导VPN，至少有一个对等端必须有一个 `Endpoint` ，否则它将不知道将流量发送到哪里，并且您将得到一个错误，说“需要目标地址”（请参阅故障排除部分了解详细信息）。

But once the peers know each other, the one that didn’t have an `Endpoint` setting in the interface will remember where the traffic came from, and use that address as the current endpoint. This has a very nice side  effect of automatically tracking the so called “road warrior” peer,  which keeps changing its IP. This is very common with laptops that keep  being suspended and awakened in a new network, and then try to establish the VPN again from that new address.
但是，一旦对等端相互了解，接口中没有 `Endpoint` 设置的对等端将记住流量来自何处，并将该地址用作当前端点。这有一个非常好的副作用，即自动跟踪所谓的"公路战士"对等体，它不断改变其IP。这是非常常见的笔记本电脑，保持暂停和唤醒在一个新的网络，然后尝试建立VPN再次从该新地址。

### Peers 同行 

You will notice that the term “peers” is used preferably to “server” or  “client”. Other terms used in some VPN documentation are “left” and  “right”, which is already starting to convey that the difference between a “server” and a “client” is a bit blurry. It only matters, if at all,  at the start of the traffic exchange: who sends the first packet of  data?
您会注意到，术语“对等点”最好用于“服务器”或“客户端”。一些VPN文档中使用的其他术语是“左”和“右”，这已经开始传达“服务器”和“客户端”之间的区别有点模糊。只有在流量交换开始时才有关系：谁发送第一个数据包？ 

In that sense, “servers” expect to sit idle and wait for connections to be initiated to them, and “clients” are the initiators. For example, a  laptop in a public cafe initiating a connection to the company VPN peer. The laptop needs to know the address of that peer, because it’s  initiating the exchange. But the “server” doesn’t need to know the IP of the laptop beforehand.
从这个意义上说，“服务器”期望处于空闲状态并等待与它们的连接被发起，而“客户端”是发起者。例如，公共咖啡馆中的笔记本电脑发起与公司VPN对等体的连接。笔记本电脑需要知道对等体的地址，因为它正在发起交换。但是“服务器”不需要事先知道笔记本电脑的IP。 

On a site-to-site VPN, however, when two separate networks are connected  through the tunnel, who is the server and who is the client? Both! So  it’s best to call them “peers” instead.
然而，在站点到站点VPN上，当两个独立的网络通过隧道连接时，谁是服务器，谁是客户端？两个都是所以最好叫他们“同伴”。 

## Putting it all together 把它放在一起 

Key takeaways from this introduction:
本简介的主要内容： 

- Each peer participating in the WireGuard VPN has a private key and a public key.
  参与WireGuard VPN的每个对等点都有一个私钥和一个公钥。 
- `AllowedIPs` is used as a routing key when sending traffic, and as an ACL when receiving traffic.
   `AllowedIPs` 在发送流量时用作路由键，在接收流量时用作ACL。
- To establish a VPN with a remote peer, you need its public key. Likewise, the remote peer will need your public key.
  要与远程对等体建立VPN，您需要其公钥。同样，远程对等点也需要您的公钥。 
- At least one of the peers needs an `Endpoint` configured in order to be able to initiate the VPN.
  至少有一个对等端需要配置 `Endpoint` ，以便能够启动VPN。

To help better understand these (and other) concepts, we will create some  WireGuard VPNs in the next sections, illustrating some common setups.
为了帮助更好地理解这些（和其他）概念，我们将在接下来的部分中创建一些WireGuard VPN，并说明一些常见的设置。 

### Peer-to-site 点对点 

- [About peer-to-site 关于点对点](https://ubuntu.com/server/docs/wireguard-vpn-peer-to-site)
- [Set up peer-to-site “on router”
   在路由器上设置对等站点](https://ubuntu.com/server/docs/wireguard-vpn-peer-to-site-on-router)
- [Set up peer-to-site on an internal device
   在内部设备上设置对等站点](https://ubuntu.com/server/docs/wireguard-on-an-internal-system)

### Site-to-site

- [Set up site-to-site 设置站点到站点](https://ubuntu.com/server/docs/wireguard-vpn-site-to-site)

### Default gateway 默认网关 

- [Using the VPN as the default gateway
   使用VPN作为默认网关](https://ubuntu.com/server/docs/using-the-vpn-as-the-default-gateway)

### Other common tasks, hints and tips 其他常见任务、提示和技巧 

- [Common tasks 常见任务](https://ubuntu.com/server/docs/common-tasks-in-wireguard-vpn)
- [Security tips 安全提示](https://ubuntu.com/server/docs/security-tips-for-wireguard-vpn)
- [Troubleshooting 故障排除](https://ubuntu.com/server/docs/troubleshooting-wireguard-vpn)

> **Note**: 注意：
>  Throughout this guide, we will sometimes mention a VPN “connection”.  This is technically false, as WireGuard uses UDP and there is no  persistent connection. The term is used just to facilitate  understanding, and means that the peers in the examples know each other  and have completed a handshake already.
>  在本指南中，我们有时会提到VPN“连接”。这在技术上是错误的，因为WireGuard使用UDP，并且没有持久连接。该术语仅用于促进理解，意味着示例中的对等点彼此认识并且已经完成了握手。

## Further reading 进一步阅读 

- See the [WireGuard website](https://www.wireguard.com) for more detailed information.
  请参阅WireGuard网站了解更多详细信息。
- The [WireGuard Quickstart](https://www.wireguard.com/quickstart/) has a good introduction and demo.
  WireGuard Quickstart有很好的介绍和演示。
- [wg(8)](https://manpages.ubuntu.com/manpages/jammy/man8/wg.8.html) and [wg-quick(8)](https://manpages.ubuntu.com/manpages/jammy/man8/wg-quick.8.html) manual pages.
   wg（8）和wg-quick（8）手册页。
- [Detailed explanation](https://www.wireguard.com/protocol/) of the algorithms used by WireGuard.
   WireGuard使用的算法的详细说明。

# OpenVPN client implementations OpenVPN客户端实现 

## Linux Network-Manager GUI for OpenVPN 用于OpenVPN的Linux网络管理器GUI 

Many Linux distributions (including Ubuntu Desktop variants) come with  Network Manager; a GUI to configure your network settings. It also can  manage your VPN connections. It is the default, but if in doubt make  sure you have the `network-manager-openvpn` package installed.
许多Linux发行版（包括Ubuntu Desktop变体）都带有网络管理器;一个配置网络设置的GUI。它还可以管理您的VPN连接。它是默认的，但是如果有疑问，请确保您安装了 `network-manager-openvpn` 包。

- Open the Network Manager GUI, select the VPN tab and then the ‘Add’ button
  打开网络管理器GUI，选择VPN选项卡，然后选择“添加”按钮 

- Select OpenVPN as the VPN type in the opening requester and press ‘Create’
  选择OpenVPN作为开放请求中的VPN类型，然后按“创建” 

- In the next window, add the OpenVPN’s server name as the ‘Gateway’

  
  在下一个窗口中，添加OpenVPN的服务器名称为“网关” 

  - Set ‘Type’ to ‘Certificates (TLS)’
    将“类型”设置为“证书（TLS）” 
  - Point ‘User Certificate’ to your user certificate
    将“用户证书”指向您的用户证书 
  - Point ‘CA Certificate’ to your CA certificate
    将“CA证书”指向您的CA证书 
  - Point ‘Private Key’ to your private key file.
    将“私钥”指向您的私钥文件。 

- Use the ‘advanced’ button to enable compression (e.g. `comp-lzo`), dev tap, or other special settings you want to set on the server. Now try to establish your VPN.
  使用“高级”按钮来启用压缩（例如 `comp-lzo` ）、dev tap或您想要在服务器上设置的其他特殊设置。现在尝试建立您的VPN。

## OpenVPN with GUI for Mac OS X

[Tunnelblick](https://tunnelblick.net) is an excellent free, open source implementation of a GUI for OpenVPN  for OS X. Download the latest OS X installer from there and install it.
 Tunnelblick是一个优秀的免费，开源的GUI实现OpenVPN的OS X。从那里下载最新的OS X安装程序并安装它。

It also is [recommended by upstream](https://openvpn.net/vpn-server-resources/connecting-to-access-server-with-macos/#alternative-openvpn-open-source-tunnelblick-program), which [has an alternative](https://openvpn.net/vpn-server-resources/installation-guide-for-openvpn-connect-client-on-macos/) of their own.
它也是上游公司推荐的，上游公司有自己的替代方案。

Then put your `client.ovpn` config file together with the certificates and keys in `/Users/username/Library/Application Support/Tunnelblick/Configurations/` and launch Tunnelblick from your ‘Application’ folder.
然后将 `client.ovpn` 配置文件与证书和密钥放在 `/Users/username/Library/Application Support/Tunnelblick/Configurations/` 中，并从“应用程序”文件夹中启动Tunnelblick。

Instead of downloading manually, if you have brew set up on MacOS this is as easy as running:
如果你在MacOS上设置了brew，而不是手动下载，这就像运行一样简单： 

```
brew cask install tunnelblick
```

## OpenVPN with GUI for Win OpenVPN与GUI for Win 

First, download and install the latest [OpenVPN Windows Installer](https://openvpn.net/community-downloads/). As of this writing, the management GUI is included with the Windows binary installer.
首先，下载并安装最新的OpenVPN Windows SDK。在撰写本文时，管理GUI包含在Windows二进制安装程序中。

You need to start the OpenVPN service. Go to Start > Computer >  Manage > Services and Applications > Services. Find the OpenVPN  service and start it. Set its startup type to ‘automatic’.
您需要启动OpenVPN服务。转到开始>计算机>管理>服务和应用程序>服务。找到OpenVPN服务并启动它。将其启动类型设置为“自动”。 

When you start the OpenVPN MI GUI the first time you need to run it as an  administrator. You have to right click on it and you will see that  option.
当您第一次启动OpenVPN MI GUI时，您需要以管理员身份运行它。你必须右键单击它，你会看到这个选项。 

There is an [updated guide by the upstream](https://community.openvpn.net/openvpn/wiki/Easy_Windows_Guide) project for the client on Windows.
上游项目为Windows上的客户端提供了更新的指南。

## Further reading 进一步阅读 

- See the [OpenVPN](http://openvpn.net/) website for additional information.
  请参阅OpenVPN网站以获取更多信息。
- [OpenVPN hardening security guide
   OpenVPN强化安全指南](http://openvpn.net/index.php/open-source/documentation/howto.html#security)
- Also, Pakt’s [OpenVPN: Building and Integrating Virtual Private Networks](http://www.packtpub.com/openvpn/book) is a good resource.
  此外，Pakt的OpenVPN：构建和集成虚拟专用网络是一个很好的资源。

------

