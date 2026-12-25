# Ubuntu 软件包与系统管理
# Choosing between the arm64 and arm64+largemem installer options 在arm64和arm64+largemem安装程序选项之间选择 

From 22.04.4 onwards, Ubuntu will provide both 4k and 64k page size kernel ISOs for ARM servers.
从22.04.4开始，Ubuntu将为ARM服务器提供4k和64k页面大小的内核ISO。 

The default **arm64** ISO will still use a 4k page size kernel, while the new 64k page size kernel ISO is named **arm64+largemem**.
默认的arm64 ISO仍然使用4k页面大小的内核，而新的64k页面大小的内核ISO被命名为arm64+largemem。

- [arm64 4k ISO download
   arm64 4k ISO下载](https://cdimage.ubuntu.com/releases/22.04/release/ubuntu-22.04.4-live-server-arm64.iso)
- [arm64+largemem ISO download
   arm 64 +largemem ISO下载](https://cdimage.ubuntu.com/releases/22.04/release/ubuntu-22.04.4-live-server-arm64+largemem.iso)

## The default arm64 (4k) option 默认的arm 64（4k）选项 

The 4k page size is the default in our arm64 ISO. It is suitable for  workloads with many small processes, or environments with tight memory  constraints. Typical use cases include (but are not limited to):
4k页面大小是我们arm 64 ISO的默认值。它适用于具有许多小进程的工作负载，或具有严格内存限制的环境。典型用例包括（但不限于）： 

- Web servers Web服务器 
- Embedded devices 嵌入式设备 
- General purpose/build systems
  通用/构建系统 

## The arm64+largemem (64k) option arm 64 +largemem（64 k）选项 

Our new **arm64+largemem** ISO includes a kernel with 64k page size. A larger page size can  increase throughput, but comes at the cost of increased memory use,  making this option more suitable for servers with plenty of memory.  Typical use cases for this ISO include:
我们新的arm64+largemem ISO包括一个64k页面大小的内核。更大的页面大小可以提高吞吐量，但代价是增加内存使用，因此此选项更适合具有大量内存的服务器。此ISO的典型用例包括：

- Machine learning 机器学习 
- Databases with many large entries
  具有许多大型条目的数据库 
- High performance computing
  高性能计算 
- etc. 等 

> **Note: 注意：**
>  It is possible to switch between these kernel options after installation by installing the other kernel alternative, rebooting, and selecting  the new kernel from the GRUB menu.
>  在安装后，可以通过安装其他内核替代品、重新引导并从GRUB菜单中选择新内核来在这些内核选项之间切换。

## Switching kernels post-installation 安装后切换内核 

To switch between the two kernels after the initial installation you can run the following commands, replacing `<desired-kernel>` with `linux-generic-64k` when swapping to 64k, or `linux-generic` when swapping to the default 4k kernel:
要在初始安装后在两个内核之间切换，您可以运行以下命令，当交换到64k时将 `<desired-kernel>` 替换为 `linux-generic-64k` ，或者当交换到默认的4k内核时将 `linux-generic` 替换为：

```bash
sudo apt update
sudo apt install <desired-kernel>
sudo reboot
```

Upon reboot you will be greeted with the GRUB menu (you may need to hold down the Shift key during the reboot for it to appear). Select “Advanced Options for  Ubuntu”, then select your desired kernel to boot into Ubuntu.
重新启动后，您将看到GRUB菜单（您可能需要在重新启动期间按住 Shift 键才能显示该菜单）。选择“Ubuntu的高级选项”，然后选择你想要的内核来靴子到Ubuntu。

To permanently change the default to your `<desired-flavour>`, replace `<desired-flavour>` with `generic` or `generic-64k` and then run the following command:
要将默认值永久更改为 `<desired-flavour>` ，请将 `<desired-flavour>` 替换为 `generic` 或 `generic-64k` ，然后运行以下命令：

```bash
echo "GRUB_FLAVOUR_ORDER=<desired-flavour>" | sudo tee /etc/default/grub.d/local-order.cfg
```

To apply your change run:
要应用更改运行，请执行以下操作： 

```bash
sudo update-grub
```

Future boots will automatically use your new desired kernel flavour. You can verify this by rebooting using:
未来的靴子将自动使用您的新的所需内核风味。您可以通过使用以下命令重新启动来验证这一点： 

```bash
sudo reboot
```

And then running the following command to display the active kernel:
然后运行以下命令以显示活动内核： 

```bash
uname -r
```

# About `apt upgrade` and phased updates 关于"apt upgrade"和分阶段更新 

You may have noticed recently that updating your system with `apt upgrade` sometimes produces a weird message about packages being kept back…like this one:
你可能已经注意到最近用 `apt upgrade` 更新你的系统有时会产生一个奇怪的消息，关于软件包被保留了.

```bash
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
Calculating upgrade... Done
The following packages have been kept back:
  (Names of <X> held back packages listed here)
0 upgraded, 0 newly installed, 0 to remove and <X> not upgraded.
```

If you’ve ever used combinations of packages from different releases or  third party repos, you may be familiar with this message already.  However, it has become a much more common occurrence due to something  called “phased updates”.
如果你曾经使用过来自不同版本或第三方仓库的包的组合，你可能已经熟悉了这个消息。然而，由于所谓的“阶段性更新”，它已经成为一种更常见的现象。 

## What are phased updates? 什么是阶段性更新？ 

Phased updates are software updates that are rolled out in stages, rather than being provided to everyone at the same time. Initially, the update is  provided only to a small subset of Ubuntu machines. As the update proves to be stable, it is provided to an ever-increasing number of users  until everyone has received it (i.e., when the update is “fully  phased”).
分阶段更新是分阶段推出的软件更新，而不是同时提供给每个人。最初，更新仅提供给Ubuntu机器的一小部分。随着更新被证明是稳定的，它被提供给越来越多的用户，直到每个人都收到它（即，当更新是“完全分阶段的”时）。 

The good news is, you don’t need to do anything about the “packages kept  back” message – you can safely ignore it. Once the update has been  deemed safe for release, you will receive the update automatically.
好消息是，您不需要对“packages kept back”消息做任何事情-您可以安全地忽略它。一旦更新被认为可以安全发布，您将自动收到更新。 

## Why is Ubuntu doing this? Ubuntu为什么要这么做？ 

Although updates are thoroughly tested before they get released at all,  sometimes bugs can be hidden well enough to escape our attention and  make it into a release – especially in highly specific use cases that we didn’t know we needed to test. This can obviously cause problems for  our users, and used to be the norm before we phased updates through `apt`.
虽然更新在发布之前已经经过了彻底的测试，但有时bug可以隐藏得很好，足以逃脱我们的注意，并将其发布-特别是在我们不知道需要测试的高度特定用例中。这显然会给我们的用户带来问题，在我们通过 `apt` 进行阶段更新之前，这是一种常态。

Update phasing makes it much easier for us to detect serious breakages early  on – before they have a chance to cause problems for the majority of our users. It gives us the opportunity to hold back the update until the  bugs are fixed.
更新阶段使我们更容易在早期发现严重的中断-在他们有机会给我们的大多数用户造成问题之前。它给了我们机会，以阻止更新，直到错误得到修复。 

In other words, it directly benefits our users by increasing the safety, stability and reliability of Ubuntu.
换句话说，它通过提高Ubuntu的安全性，稳定性和可靠性直接使我们的用户受益。 

The phasing system makes it so that different sets of users are chosen to  be the first to get the updates, so that there isn’t one group of  unlucky people who always get potentially broken updates soon after  release.
分阶段系统使得不同的用户被选择成为第一个获得更新的用户，这样就不会有一组不幸的人总是在发布后不久就获得潜在的破坏更新。 

> **Note**: 注意：
>  It should be mentioned here that security updates are *never* phased.
>  这里应该提到的是，安全更新从不分阶段进行。

## Can I turn off phased updates? 我可以关闭分阶段更新吗？ 

That depends on how stable you need your system to be. If you just want to  avoid any notices about packages being held back during `apt` updates, and you’re willing to be one of the first people to get  updates whenever they’re released, you can turn off phased updates. Be  warned, though – if an update *is* broken, you will almost always be in the first set of people to get it  (i.e., you’re basically volunteering yourself as a guinea pig for the  early update releases!). It will get rid of the “held back packages” in `apt` message, though.
这取决于您需要系统的稳定性。如果你只是想避免任何关于在 `apt` 更新期间软件包被阻止的通知，并且你愿意成为第一个在更新发布时获得更新的人之一，你可以关闭分阶段更新。不过要注意的是，如果一个更新被破坏了，你几乎总是第一批得到它的人（即，你基本上是自愿作为一个豚鼠为早期更新版本！）。不过，它将摆脱 `apt` 消息中的“保留包”。

If that doesn’t sound like something you want, leave phased updates on  (this is the default). You will still temporarily get the “held back  packages” message, but your machine will be more protected from updates  that might otherwise break it – and once the packages are ready to be  safely installed on your system, they will no longer be held back.
如果这听起来不像你想要的东西，让分阶段更新（这是默认值）。您仍然会暂时收到“holded back packages”消息，但您的计算机将受到更好的保护，免受可能破坏它的更新-一旦包准备好安全地安装在您的系统上，它们将不再被阻止。 

## Can I `apt upgrade` the individual packages? (and should I?) 我可以 `apt upgrade` 单个包吗？(and我应该吗？）

While you can *technically* get around phased updates by running `apt install` on individual held back packages, it’s not recommended. You’re unlikely to break your machine by doing this – as long as the package is being  held back due to update phasing.
虽然您可以通过在单个保留包上运行 `apt install` 来从技术上绕过分阶段更新，但不建议这样做。这样做不太可能破坏您的计算机-只要软件包由于更新阶段而被阻止。

If you want to `apt upgrade` a package, you should first carefully examine the proposed changes that `apt` would make before you proceed. If the package update was kept back for a reason unrelated to phasing, `apt` may be forced to remove packages in order to complete your request, which could then cause problems elsewhere.
如果你想 `apt upgrade` 一个包，你应该在继续之前先仔细检查 `apt` 会做的修改。如果软件包更新由于与阶段无关的原因而被保留，则 `apt` 可能会被迫删除软件包以完成您的请求，这可能会在其他地方引起问题。

## How do I turn off phased updates? 如何关闭分阶段更新？ 

If you’re sure that you want to disable phased updates, reverting to the old behaviour, you can change `apt`’s configuration by creating a file in `/etc/apt/apt.conf.d` called `99-Phased-Updates` (if `/etc/apt/apt.conf.d/99-Phased-Updates` doesn’t already exist). In the file, simply add the following lines:
如果您确定要禁用分阶段更新，恢复到旧的行为，您可以通过在 `/etc/apt/apt.conf.d` 中创建一个名为 `99-Phased-Updates` 的文件（如果 `/etc/apt/apt.conf.d/99-Phased-Updates` 不存在）来更改 `apt` 的配置。在该文件中，只需添加以下行：

```bash
Update-Manager::Always-Include-Phased-Updates true;
APT::Get::Always-Include-Phased-Updates true;
```

Again, please only do this if you really know what you’re doing and are  absolutely sure you need to do it (for instance, if you are  intentionally installing all the latest packages to help test them – and don’t mind if your system breaks). We definitely don’t recommend  turning off phased updates if you’re a newer user.
同样，请只在你真的知道你在做什么并且绝对确定你需要这样做的时候才这样做（例如，如果你有意安装所有最新的软件包来帮助测试它们-并且不介意你的系统崩溃）。如果您是新用户，我们绝对不建议您关闭分阶段更新。 

## Why is this suddenly happening now? 为什么现在突然发生这种事？ 

Phased updates have been part of the update-manager on Ubuntu Desktop for quite a while (since 13.04, in fact!), but were [implemented in APT in 21.04](https://discourse.ubuntu.com/t/phased-updates-in-apt-in-21-04/20345). It now works on all versions of Ubuntu (including Ubuntu Server,  Raspberry Pi, and containers). Since this includes the 22.04 LTS, it’s  now getting a lot more attention as a result!
分阶段更新已经成为Ubuntu桌面更新管理器的一部分很长一段时间了（事实上，从13.04开始！），但在21.04年在APT中实现。它现在适用于所有版本的Ubuntu（包括Ubuntu Server，Raspberry Pi和容器）。由于这包括22.04 LTS，因此现在得到了更多的关注！

# How does it actually work? 它实际上是如何工作的？ 

Phased updates depend on a value derived from your machine’s “Machine ID”, as  well as the package name and package version. The neat thing about this  is that phasing is determined completely at the client end; no  identifiable information (or indeed any new information at all) is ever  sent to the server to achieve update phasing.
分阶段更新取决于从计算机的“计算机ID”以及软件包名称和软件包版本派生的值。这样做的好处是，阶段完全在客户端确定;没有可识别的信息（或者实际上任何新信息）被发送到服务器以实现更新阶段。 

When the software update is released, the initial subset of machines to  receive the update first is chosen at random. Only if there are no  problems detected by the first set of users will the update be made  available to everyone.
当软件更新发布时，随机选择首先接收更新的机器的初始子集。只有当第一组用户没有检测到任何问题时，更新才会提供给所有人。 

For more detailed information, including about how changes to phasing are timed, you can check the Ubuntu [wiki page on phased updates](https://wiki.ubuntu.com/PhasedUpdates).
有关更多详细信息，包括如何对阶段化的更改进行计时，您可以查看有关阶段化更新的Ubuntu wiki页面。

## How can I find out more information about currently phased packages? 如何了解有关当前分阶段软件包的更多信息？ 

You can find out the phasing details of a package by using the `apt policy` command:
您可以通过使用 `apt policy` 命令来了解包的阶段化详细信息：

```bash
apt policy <package>
```

For example, at the time of writing, the package `libglapi-mesa` has a phased update. Running `apt policy libglapi-mesa` then produces an output like this:
例如，在撰写本文时，软件包 `libglapi-mesa` 有一个阶段性更新。运行 `apt policy libglapi-mesa` 会产生如下输出：

```bash
libglapi-mesa:
  Installed: 22.0.5-0ubuntu0.3
  Candidate: 22.2.5-0ubuntu0.1~22.04.1
  Version table:
 	22.2.5-0ubuntu0.1~22.04.1 500 (phased 20%)
    	500 http://archive.ubuntu.com/ubuntu jammy-updates/main amd64 Packages
 *** 22.0.5-0ubuntu0.3 100
    	100 /var/lib/dpkg/status
 	22.0.1-1ubuntu2 500
    	500 http://archive.ubuntu.com/ubuntu jammy/main amd64 Packages
```

In this output you can see that this package is 20% phased.
在此输出中，您可以看到此包是20%分阶段的。 

You can see the status of all packages currently being phased in Ubuntu at [Released Ubuntu SRUs](https://people.canonical.com/~ubuntu-archive/phased-updates.html)
您可以在发布的Ubuntu SRUs中查看当前在Ubuntu中分阶段运行的所有软件包的状态

> **Note**: 注意：
>  There is a bug report currently active about the fact that the “kept  back” message is not as informative as it could be, and the issue is on  our radar. If this issue also affects you, you have an Ubuntu Single  Sign-On (SSO) account and can log into Launchpad, you can click on the  link near the top of the page that says “This bug affects 85 people.  Does this bug affect you?”. If you then click on “Yes, it affects me”,  it will increase the bug heat rating, making it more significant.
>   有一个错误报告目前活跃的事实，即"保留"消息是不作为信息，因为它可以，这个问题是在我们的雷达。如果这个问题也影响到你，你有一个Ubuntu单点登录（SSO）帐户，可以登录到Launchpad，你可以点击页面顶部附近的链接，上面写着"这个错误影响85人。这个bug对你有影响吗？”如果你点击“是的，它影响了我”，它会增加错误的热度等级，使它更显着。

## Further reading 进一步阅读 

- The details in this page are based on this [excellent post on AskUbuntu](https://askubuntu.com/questions/1431940/what-are-phased-updates-and-why-does-ubuntu-use-them) by AskUbuntu user *ArrayBolt3*. This page is therefore licensed under Creative Commons Attribution-ShareAlike license, distributed under the terms of [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)
  本页的详细信息基于AskUbuntu用户ArrayBolt 3在AskUbuntu上发表的一篇优秀文章。因此，本页面采用知识共享署名-相同方式共享许可协议，并根据CC BY-SA 4.0条款分发
- You can check on the progress of the current [phasing Ubuntu Stable Release Updates](https://people.canonical.com/~ubuntu-archive/phased-updates.html).
  您可以检查当前阶段Ubuntu稳定版本更新的进度。
- There is also more detail on how phased updates work in the [Ubuntu wiki](https://wiki.ubuntu.com/PhasedUpdates), the [Error Tracker](https://wiki.ubuntu.com/ErrorTracker/PhasedUpdates), and the [`apt` preferences manpage](https://manpages.ubuntu.com/manpages/jammy/man5/apt_preferences.5.html).
  在Ubuntu wiki、Error Tracker和 `apt` preferences手册页中也有关于分阶段更新如何工作的更多细节。

------

# Third party repository usage 第三方存储库使用 

Ubuntu is an operating system with thousands of packages and snaps available  to its users, but it is humanly (and sometimes technically!) impossible  to make all software out there available in the official repositories.  There are situations where you may want to install a package that is not maintained by Ubuntu, but *is* maintained by a third party entity. We don’t recommend using third  party APT repositories, but we know that users sometimes have no other  option – so let’s take a look at some of the pitfalls, alternatives, and mitigations.
Ubuntu是一个操作系统，有成千上万的软件包和快照可供用户使用，但它是人性化的（有时是技术上的！）不可能让所有的软件都在官方仓库中可用。在某些情况下，您可能希望安装一个不是由Ubuntu维护，而是由第三方实体维护的软件包。我们不建议使用第三方APT存储库，但我们知道用户有时没有其他选择-所以让我们看看一些陷阱，替代方案和缓解措施。

## Why **not** use third party APT repositories? 为什么不使用第三方APT仓库？

While having access to the software you want to use is great, it is crucial  to understand the risks involved in using third party APT repositories.
虽然能够访问您想要使用的软件是很好的，但了解使用第三方APT存储库所涉及的风险至关重要。 

### Security risk 安全风险 

When using any software that you have not audited yourself, you must  implicitly trust the publisher of that software with your data. However, with third party APT repositories, there are additional implications of this that are less obvious.
当使用任何您自己没有审核过的软件时，您必须隐式地信任该软件的发布者。然而，对于第三方APT存储库，还有其他不太明显的影响。 

Unlike more modern packaging systems, APT repositories run code that is not  sandboxed. When using software from more than one publisher, such as  from your distribution as well as a third party, APT and dpkg provide no security boundary between them.
与更现代的打包系统不同，APT存储库运行的代码不是沙箱。当使用来自多个发行商的软件时，例如来自您的发行版以及第三方的软件，APT和dpkg在它们之间没有提供安全边界。 

This is important because in addition to trusting the publisher’s  intentions, you are also implicitly trusting the quality and competence  of the publisher’s own information security, since an adversary can  compromise your system indirectly by compromising the software  publisher’s infrastructure.
这一点很重要，因为除了信任发布者的意图之外，您还隐含地信任发布者自己的信息安全的质量和能力，因为对手可以通过损害软件发布者的基础设施来间接损害您的系统。 

For example, consider users who use applications such as games where system security isn’t much of a concern, but also use their computers for  something more security-sensitive such as online banking. A properly  sandboxed packaging system would mitigate an adversary compromising the  game publisher in order to take over their users’ online banking  sessions, since the games wouldn’t have access to those sessions. But  with APT repositories, the game can access your online banking session  as well. Your system’s security – as a whole – has been downgraded to  the level of the app publisher that has the worst security; they may not consider their information security important because they aren’t a  bank.
例如，考虑使用游戏等应用程序的用户，这些应用程序的系统安全性不是很重要，但也使用他们的计算机进行更安全敏感的操作，如在线银行。一个适当的沙箱打包系统将减轻对手为了接管用户的在线银行会话而损害游戏发行商的风险，因为游戏无法访问这些会话。但是有了APT存储库，游戏也可以访问你的在线银行会话。您的系统的安全性-作为一个整体-已被降级到具有最差安全性的应用程序发布者的级别;他们可能不认为他们的信息安全很重要，因为他们不是银行。 

### System integrity 系统完整性 

Even if you are certain that the third party APT repository can be trusted,  you also need to take into account possible conflicts that having an  external package may bring to your system. Some third party packagers –  but not all – are careful to integrate their packages into Ubuntu in a  way that they don’t conflict with official packages from the  distribution, but it is technically impossible to predict future changes that might happen in future Ubuntu releases. This means that  fundamentally there always is the possibility of conflict. The most  common cause of system upgrade failure is the use of third party  repositories that worked at the time but later conflicted with a  subsequent upgrade.
即使您确信第三方APT存储库是可信的，您也需要考虑外部软件包可能给您的系统带来的冲突。一些第三方打包者--但不是全部--小心地将他们的软件包集成到Ubuntu中，使其不与发行版的官方软件包冲突，但从技术上讲，预测未来Ubuntu版本中可能发生的变化是不可能的。这意味着，从根本上说，冲突的可能性总是存在的。系统升级失败的最常见原因是使用第三方存储库，该存储库当时可以工作，但后来与后续升级发生冲突。 

One of the most common conflicts occurs when a third party package ships  with a file that is also shipped by an official Ubuntu package. In this  case, having both packages installed simultaneously is impossible  because `dpkg` will prevent managed files from being overwritten. Another possible  (and more subtle) issue can happen when the third party software  interacts in a problematic way with an official package from Ubuntu.  This can be harder to diagnose and might cause more serious problems in  the system, such as data loss and service unavailability.
最常见的冲突之一是当第三方软件包附带的文件也由官方Ubuntu软件包附带时发生。在这种情况下，同时安装两个软件包是不可能的，因为 `dpkg` 将防止托管文件被覆盖。当第三方软件以有问题的方式与Ubuntu的官方软件包交互时，可能会发生另一个可能的（更微妙的）问题。这可能更难诊断，并可能在系统中导致更严重的问题，例如数据丢失和服务不可用。

As a general rule, if the third party package you are installing is  interacting with or is a modified version of an existing Ubuntu package, you need to be more careful and do some preliminary research before  using it in your system.
作为一般规则，如果您正在安装的第三方软件包正在与现有Ubuntu软件包进行交互，或者是现有Ubuntu软件包的修改版本，则需要更加小心，并在系统中使用它之前进行一些初步研究。 

### Lack of official Ubuntu support Ubuntu官方支持 

If you decide to install a third party package on your Ubuntu system, the  Ubuntu community will struggle to offer support for whatever failures  you may encounter as a consequence, since it is out of their control and they are unlikely to be familiar with it. In fact, if you experience a  bug in an official Ubuntu package but it is later determined that the  bug was caused by a third party package, the Ubuntu community may not be able to help you.
如果你决定在你的Ubuntu系统上安装第三方软件包，Ubuntu社区将很难为你可能遇到的任何故障提供支持，因为这超出了他们的控制范围，他们不太可能熟悉它。事实上，如果你在官方Ubuntu软件包中遇到一个bug，但后来确定这个bug是由第三方软件包引起的，Ubuntu社区可能无法帮助您。 

In other words, if you use a third party software you will have to contact its packagers for help if you experience any problem with it.
换句话说，如果您使用第三方软件，如果遇到任何问题，您将不得不联系其包装商寻求帮助。 

## A better solution to third party APT repositories: snaps 第三方APT存储库的更好解决方案：snaps 

As we have seen, third party APT repositories are not simple and should be handled carefully. But there is an alternative that is natively  supported by Ubuntu and solves some of the issues affecting third party  APT repositories: [snaps](https://ubuntu.com/core/services/guide/snaps-intro).
正如我们所看到的，第三方APT仓库并不简单，应该小心处理。但是有一种替代方案是Ubuntu原生支持的，它解决了影响第三方APT存储库的一些问题：快照。

Due to the way they are architected, snaps already carry all of their  dependencies inside them. When they are installed, they are placed in an isolated directory in the system, which means that they cannot conflict with existing Ubuntu packages (or even with other snaps).
由于它们的架构方式，快照已经在内部携带了它们的所有依赖项。当它们安装时，它们被放置在系统中的一个隔离目录中，这意味着它们不会与现有的Ubuntu包（甚至与其他快照）冲突。 

When executed, a snap application is sandboxed and has limited access to the system resources. While still vulnerable to some security threats,  snaps offer a better isolation than third party APT repositories when it comes to the damage that can be done by an application.
执行时，快照应用程序将被沙箱化，并且对系统资源的访问受到限制。虽然仍然容易受到一些安全威胁，但在涉及应用程序可能造成的损害时，快照提供了比第三方APT存储库更好的隔离。 

Finally, if a snap is [published in the snapstore](https://snapcraft.io/store), you will not need to go through the hassle of modifying `sources.list` or adding a new GPG key to the keyring. Everything will work “out of the box” when you run `snap install`.
最后，如果一个快照发布到了snapstore中，你就不需要麻烦地修改 `sources.list` 或者添加一个新的GPG密钥到密匙环中。当您运行 `snap install` 时，一切都将“开箱即用”。

## Mitigating the risks 减少风险 

If the software you want is not available as a snap, you may still need to use a third party APT repository. In that case, there are some  mitigating steps you can take to help protect your system.
如果您想要的软件不能作为快照提供，您可能仍然需要使用第三方APT存储库。在这种情况下，您可以采取一些缓解措施来帮助保护您的系统。 

### Security risk mitigation 措施减缓安全风险 

- If the package you want to install is Free Software/Open Source, then the  risk can be reduced by carefully examining the source code of the entire software, including the packaging parts. The amount of work required to do this assessment will depend on the size and complexity of the  software, and is something that needs to be performed by an expert  whenever an update is available. Realistically, this kind of evaluation  almost never happens due to the efforts and time required.
  如果您要安装的软件包是自由软件/开源软件，那么可以通过仔细检查整个软件的源代码（包括打包部分）来降低风险。进行此评估所需的工作量将取决于软件的大小和复杂性，并且需要在更新可用时由专家执行。实际上，由于所需的努力和时间，这种评估几乎从未发生过。 
- The availability and cadence of fixes to security vulnerabilities should  also be taken into account when assessing the quality and reliability of the third party APT repository. It is important to determine whether  these fixes are covered by the third party entity, and how soon they are released once they have been disclosed.
  在评估第三方APT存储库的质量和可靠性时，还应考虑安全漏洞修复的可用性和节奏。重要的是要确定这些修复程序是否由第三方实体覆盖，以及一旦它们被披露，它们将在多长时间内发布。 
- In addition, you must ensure that the packages are cryptographically  signed with the repository’s GPG key. This requirement helps to confirm  the integrity of the package you are about to install on your system.
  此外，您必须确保软件包是使用存储库的GPG密钥进行加密签名的。此要求有助于确认要安装到系统上的软件包的完整性。 

### System integrity mitigation 系统完整性缓解 

- Avoid release upgrades whenever possible, favouring redeployment onto a newer release instead. Third party APT repositories will often break at  release time, and the only way to avoid this is to wait until the  maintainers of the repository have upgraded the software to be  compatible with the release.
  尽可能避免版本升级，而是倾向于重新部署到较新的版本上。第三方APT存储库通常会在发布时中断，避免这种情况的唯一方法是等待存储库的维护者升级软件以与发布兼容。 
- Configure pinning (we show how to do this below). Pinning is a way to assign a  preference level to some (or all) packages from a certain source; in  this particular case, the intention is to reduce the preference of  packages provided by an external repository so that official Ubuntu  packages are not overwritten by mistake.
  配置固定（我们将在下面介绍如何执行此操作）。固定是一种为来自某个来源的某些（或所有）软件包分配首选项级别的方法;在这种特定情况下，其目的是减少外部存储库提供的软件包的首选项，以便官方Ubuntu软件包不会被错误覆盖。 

## Dealing with third party APT repositories in Ubuntu 在Ubuntu中处理第三方APT存储库 

Now that we have discussed the risks and mitigations of using third party  APT repositories, let’s take a look at how we can work with them in  Ubuntu. Unless otherwise noted, all commands below are to be executed as the `root` user (or using `sudo` with your regular user).
现在我们已经讨论了使用第三方APT存储库的风险和缓解措施，让我们看看如何在Ubuntu中使用它们。除非另有说明，否则以下所有命令都将以 `root` 用户（或使用常规用户的 `sudo` ）执行。

### Add the repository 添加存储库 

Several third party entities provide their own instructions on how to add their repositories to a system, but more often than not they don’t [follow best practices](https://wiki.debian.org/DebianRepository/UseThirdParty) when doing so.
一些第三方实体提供了他们自己的关于如何将他们的存储库添加到系统中的说明，但他们在这样做时往往没有遵循最佳实践。

#### Fetch the GPG key 获取GPG密钥 

The first step before adding a third party APT repository to your system is to fetch the GPG key for it. This key must be obtained from the third  party entity; it should be available at the root of the repository’s  URL, but you might need to contact them and ask for the key file.
在添加第三方APT仓库到您的系统之前的第一步是获取它的GPG密钥。该密钥必须从第三方实体获得；它应该在仓库URL的根目录下可用，但您可能需要联系他们并要求密钥文件。 

Although several third party guides instruct the user to use `apt-key` in order to add the GPG key to `apt`’s keyring, this is no longer recommended. Instead, you should explicitly list the key in the `sources.list` entry by using the `signed-by` option (see below).
虽然一些第三方指南指导用户使用 `apt-key` 来将GPG密钥添加到 `apt` 的密钥环中，但不再推荐使用此方法。相反，您应该使用 `signed-by` 选项（见下文）在 `sources.list` 条目中显式列出该键。

Third party APT repositories should also provide a special package called `REPONAME-archive-keyring` whose purpose is to provide updates to the GPG key used to sign the  archive. Because this package is signed using the GPG key that is not  present in the system when we are initially configuring the repository,  we need to manually download and put it in the right place the first  time. Assuming that `REPONAME` is `externalrepo`, something like the following should work:
第三方APT仓库还应该提供一个名为 `REPONAME-archive-keyring` 的特殊包，其目的是提供用于签名存档的GPG密钥的更新。因为这个包是使用GPG密钥签名的，当我们最初配置仓库时，系统中没有这个密钥，所以我们需要手动下载并在第一次将它放在正确的位置。假设 `REPONAME` 是 `externalrepo` ，应该可以使用以下方法：

```auto
wget -O /usr/share/keyrings/externalrepo-archive-keyring.pgp https://thirdpartyrepo.com/ubuntu/externalrepo-archive-keyring.pgp
```

#### Sources.list entry 来源.列表条目 

To add a third party APT repository to your system, you will need to create a file under `/etc/apt/sources.list.d/` with information about the external archive. This file is usually named after the repository (in our example, `externalrepo`). There are two standards the file can follow:
要将第三方APT存储库添加到您的系统中，您需要在 `/etc/apt/sources.list.d/` 下创建一个包含外部存档信息的文件。该文件通常以存储库命名（在我们的示例中为 `externalrepo` ）。文件可以遵循两个标准：

- A one-line entry, which is the most common. In this case, the extension of the file should be `.list`.
  一行输入，这是最常见的。在这种情况下，文件的扩展名应该是 `.list` 。
- The `deb822` format, which is more descriptive but less common. In this case, the extension of the file should be `.sources`.
   `deb822` 格式，更具描述性但不太常见。在这种情况下，文件的扩展名应该是 `.sources` 。

An example of a one-line entry would be the following:
单行条目的示例如下： 

```auto
deb [signed-by=/usr/share/keyrings/externalrepo-archive-keyring.pgp] https://thirdpartyrepo.com/ubuntu/ jammy main
```

An example of a `deb822` file for the same case would be the following:
以下是同一情况下的 `deb822` 文件示例：

```auto
Types: deb
URIs: https://thirdpartyrepo.com/ubuntu
Suites: jammy
Components: main
Signed-By: /usr/share/keyrings/externalrepo-archive-keyring.pgp
```

There are cases when the third party APT repository may be served using HTTPS, in which case you will also need to install the `apt-transport-https` package.
在某些情况下，第三方APT存储库可能使用HTTPS提供服务，在这种情况下，您还需要安装 `apt-transport-https` 包。

After adding the repository information, you need to run `apt update` in order to install the third party packages. Also, now that you have everything configured you should be able to install the `externalrepo-archive-keyring` package to automate the update of the GPG key.
添加存储库信息后，您需要运行 `apt update` 以安装第三方软件包。此外，现在您已经配置了所有内容，您应该能够安装 `externalrepo-archive-keyring` 包来自动更新GPG密钥。

### Configure pinning for the repository 配置存储库的固定 

In order to increase the security of your system and to prevent the  conflict issues discussed in the “System integrity” section, we  recommend that you configure pinning for the third party APT repository.
为了提高系统的安全性并防止“系统完整性”部分中讨论的冲突问题，我们建议您为第三方APT存储库配置固定。 

You can configure this preference level by creating a file under `/etc/apt/preferences.d/` that is usually named after the repository name (`externalrepo` in this case).
您可以通过在 `/etc/apt/preferences.d/` 下创建一个文件来配置此首选项级别，该文件通常以存储库名称命名（在本例中为 `externalrepo` ）。

In our example, a file named `/etc/apt/preferences.d/externalrepo` should be created with the following contents:
在我们的示例中，应创建一个名为 `/etc/apt/preferences.d/externalrepo` 的文件，其内容如下：

```auto
Package: *
Pin: origin thirdpartyrepo.com
Pin-Priority: 100
```

There are several levels of pinning you can choose here; the [Debian Reference guide](https://www.debian.org/doc/manuals/debian-reference/ch02.en.html#_tweaking_candidate_version) has good documentation about the topic. The level `100` used above means that users will be able to install packages from the  repository and that automatic package upgrades are also enabled. If you  want to be able to install packages but don’t want them to be considered for automatic upgrades, you should use the level `1`.
这里有几个级别的固定可以选择; Debian参考指南有关于这个主题的很好的文档。上面使用的级别 `100` 意味着用户将能够从存储库安装软件包，并且还启用了自动软件包升级。如果您希望能够安装软件包，但不希望它们被视为自动升级，则应该使用级别 `1` 。

### How to remove a repository 如何删除存储库 

If you have enabled a third party APT repository but found yourself in a  situation where you would like to remove it from the system, there are a few steps you need to take to make sure that the third party packages  are also uninstalled.
如果您启用了第三方APT存储库，但发现自己处于想要将其从系统中删除的情况下，则需要采取一些步骤来确保第三方软件包也被删除。 

The first step is to remove the files created in the steps above. These are:
第一步是删除在上述步骤中创建的文件。这些措施是： 

- The sources.list file, under `/etc/apt/sources.list.d/`.
  sources.list文件，在 `/etc/apt/sources.list.d/` 下。
- The package pinning preference, under `/etc/apt/preferences.d/`.
  包固定首选项，在 `/etc/apt/preferences.d/` 下。
- If the third party APT repository does not provide the GPG key in a package, then you can also remove it manually from `/usr/share/keyrings/`.
  如果第三方APT存储库没有在包中提供GPG密钥，那么您也可以从 `/usr/share/keyrings/` 手动删除它。

Before you run `apt update`, you might want to also remove the third party packages that were  installed from the repository. The following one-liner will list all  those packages:
在运行 `apt update` 之前，您可能还希望删除从存储库安装的第三方软件包。下面的一行程序将列出所有这些包：

```auto
apt remove --purge \
    $(grep "^Package: " /var/lib/apt/lists/#<SELECT_THE_FILE_FOR_YOUR_REPOSITORY>#_*_Packages \
        | cut -d " " -f2 | sort -u | \
        xargs dpkg-query -W -f='${binary:Package}\t${db:Status-Abbrev}\n' 2> /dev/null | \
        awk '/\tii $/{print $1}')
```

Make sure to replace `#<SELECT_THE_FILE_FOR_YOUR_REPOSITORY>#` with the right file for the third party APT repository.
确保将 `#<SELECT_THE_FILE_FOR_YOUR_REPOSITORY>#` 替换为第三方APT存储库的正确文件。

After that, you can safely run `apt update`.
在此之后，您可以安全地运行 `apt update` 。

## A special case: Ubuntu PPAs 一个特例：Ubuntu PPA 

Ubuntu PPAs can be considered as a special case of third party APT  repositories. In fact, there are upstream projects that choose to ship  their software through PPAs because of the existing tooling that allows  users to easily add them to their Ubuntu systems.
Ubuntu PPA可以被认为是第三方APT存储库的特殊情况。事实上，有些上游项目选择通过PPA发布软件，因为现有的工具允许用户轻松地将其添加到Ubuntu系统中。 

It is important to mention that the same points raised above regarding  security, system integrity and lack of official Ubuntu support also  apply to PPAs.
值得一提的是，上面提到的关于安全性、系统完整性和缺乏官方Ubuntu支持的问题也适用于PPA。 

If you would like to install packages from a PPA, first you will need to add it to your system. For that, you can use the `add-apt-repository` command. Suppose you want to add a PPA from user `thirdparty` named `externalrepo`. You can run:
如果您想从PPA安装软件包，首先需要将其添加到系统中。为此，您可以使用 `add-apt-repository` 命令。假设您要添加来自用户 `thirdparty` 名为 `externalrepo` 的PPA。您可以运行：

```auto
add-apt-repository ppa:thirdparty/externalrepo
```

This command will automatically set up the GPG key, as discussed above. After that, you can run `apt update` and install the third party packages provided by the PPA. Note that `add-apt-repository` will not adjust the repository pinning, so it is recommended that you go through that process manually.
如上所述，此命令将自动设置GPG密钥。之后，您可以运行 `apt update` 并安装PPA提供的第三方软件包。请注意， `add-apt-repository` 不会调整存储库固定，因此建议您手动完成该过程。

If you decide you do not want to use the PPA anymore and would like to  remove it (and its packages) from your system, the easiest way to do it  is by installing the `ppa-purge` package. You can then execute it and provide the PPA reference as its argument. In our example, that would be:
如果您决定不再使用PPA，并希望将其（及其软件包）从系统中删除，最简单的方法是安装 `ppa-purge` 软件包。然后可以执行它并提供PPA引用作为其参数。在我们的例子中，这将是：

```auto
ppa-purge ppa:thirdparty/externalrepo
```

------

# Changing package files 更改软件包文件 

Many packages in Ubuntu will create extra files when installed. These files  can contain metadata, configurations, rules for operating system  interaction, and so on. In many cases, these files will be fully managed by updates to a package, leading to issues when they are modified  manually. This page goes over some methods for changing the behavior of a package without causing conflicts in maintained files.
Ubuntu中的许多软件包在安装时会创建额外的文件。这些文件可以包含元数据、配置、操作系统交互规则等。在许多情况下，这些文件将由包的更新完全管理，从而在手动修改这些文件时导致问题。本页介绍了一些方法，用于更改包的行为，而不会在维护的文件中引起冲突。 

## Configuration files 配置文件 

Configuration files are often provided by packages. They come in many forms, but the majority can be found in the `/etc/` directory with either a `.conf` or `.cnf` extention. Most of the time, these files are managed by the package and editing them could lead to a conflict when updating. To get around  this, packages will check in additional `<config>.d/` directories where you can place personal changes.
配置文件通常由包提供。它们有多种形式，但大多数可以在 `/etc/` 目录中找到，扩展名为 `.conf` 或 `.cnf` 。大多数情况下，这些文件由软件包管理，编辑它们可能会导致更新时发生冲突。为了解决这个问题，软件包将签入额外的 `<config>.d/` 目录，您可以在其中放置个人更改。

For example, if you would like `mysql-server` to run on port 3307 instead of 3306, you can open the file `/etc/mysql/mysql.conf.d/mysqld.cnf`, and edit the port option.
例如，如果您希望 `mysql-server` 在端口3307而不是3306上运行，则可以打开文件 `/etc/mysql/mysql.conf.d/mysqld.cnf` 并编辑端口选项。

```ini
[mysqld]
#
# * Basic Settings
#
user            = mysql
# pid-file      = /var/run/mysqld/mysqld.pid
# socket        = /var/run/mysqld/mysqld.sock
port            = 3307
```

> **Note**: 注意：
>  Some packages do not automatically create files for you to edit in their `.d` directories. In these cases it is often acceptable to just create an  additional config file by any name there. When in doubt, check the  package’s documentation to confirm.
>  有些软件包不会自动在其 `.d` 目录中创建供您编辑的文件。在这些情况下，通常可以通过任何名称创建一个额外的配置文件。如果有疑问，请查看软件包的文档以进行确认。

After saving the file, restart the service.
保存文件后，重新启动服务。 

```bash
systemctl restart mysql
```

The `netstat` command shows that this was successful:
 `netstat` 命令表明这是成功的：

```bash
netstat -tunpevaW | grep -i 3307
tcp        0      0 127.0.0.1:3307          0.0.0.0:*               LISTEN      106        416022     1730/mysqld  
```

## Systemd files Systemd文件 

Many packages ship service unit files for interacting with [Systemd](https://systemd.io/). Unit files allow packages to define background tasks, initialization  behavior, and interactions with the operating system. The files, or  symlinks of them, will automatically be placed in the `/lib/systemd/system/` directory. Likewise, the files can also show up in `/etc/systemd/system`. If these are edited manually they can cause major issues when updating or even running in general.
许多包都提供了用于与Systemd交互的服务单元文件。单元文件允许包定义后台任务、初始化行为以及与操作系统的交互。这些文件或它们的符号链接将自动放置在 `/lib/systemd/system/` 目录中。同样，文件也可以显示在 `/etc/systemd/system` 中。如果这些是手动编辑的，它们可能会在更新甚至运行时导致重大问题。

Instead, if you would like to modify a unit file, do so through Systemd. It provides the command `systemctl edit <service>` which creates an override file and brings up a text editor for you to edit it.
相反，如果您想修改单元文件，请通过Systemd进行修改。它提供了命令 `systemctl edit <service>` ，该命令创建一个覆盖文件，并调出一个文本编辑器供您编辑。

For example, if you want to edit Apache2 such that it restarts after a  failure instead of just when it aborts, you can run the following:
例如，如果你想编辑Apache2，使它在失败后重新启动，而不是仅仅在中止时重新启动，你可以运行以下命令： 

```bash
sudo systemctl edit apache2
```

This will open a text editor containing:
这将打开一个文本编辑器，其中包含： 

```ini
### Editing /etc/systemd/system/apache2.service.d/override.conf
### Anything between here and the comment below will become the new contents of the file



### Lines below this comment will be discarded

### /lib/systemd/system/apache2.service
# [Unit]
# Description=The Apache HTTP Server
# After=network.target remote-fs.target nss-lookup.target
# Documentation=https://httpd.apache.org/docs/2.4/
# 
# [Service]
# Type=forking
# Environment=APACHE_STARTED_BY_SYSTEMD=true
# ExecStart=/usr/sbin/apachectl start
# ExecStop=/usr/sbin/apachectl graceful-stop
# ExecReload=/usr/sbin/apachectl graceful
# KillMode=mixed
# PrivateTmp=true
# Restart=on-abort
...
```

Override the on-abort option by adding a new line in the designated edit location.
通过在指定的编辑位置添加新行来禁用on-abort选项。 

```ini
### Editing /etc/systemd/system/apache2.service.d/override.conf
### Anything between here and the comment below will become the new contents of the file

[Service]
Restart=on-failure

### Lines below this comment will be discarded
...
```

> **Note**: 注意：
>  Some options, such as `ExecStart` are additive. If you would like to fully override them add an extra line that clears it (e.g. `ExecStart=`) before providing new options. See [Systemd’s man page](https://www.freedesktop.org/software/systemd/man/systemd.service.html) for more information.
>  某些选项（如 `ExecStart` ）是附加的。如果你想完全覆盖它们，在提供新的选项之前添加一个额外的行来清除它（例如 `ExecStart=` ）。有关更多信息，请参见Systemd的手册页。

Once the changes are saved, the override file will be created in `/etc/systemd/system/apache2.service.d/override.conf`. To apply changes, run
保存更改后，将在 `/etc/systemd/system/apache2.service.d/override.conf` 中创建覆盖文件。要应用更改，请运行

```bash
sudo systemctl daemon-reload
```

To verify the change was successful, you can run the status command.
要验证更改是否成功，可以运行status命令。 

```bash
systemctl status apache2
● apache2.service - The Apache HTTP Server
     Loaded: loaded (/lib/systemd/system/apache2.service; enabled; preset: enabled)
    Drop-In: /etc/systemd/system/apache2.service.d
             └─override.conf
             /run/systemd/system/service.d
             └─zzz-lxc-service.conf
     Active: active (running) since Fri 2023-02-17 16:39:22 UTC; 27min ago
       Docs: https://httpd.apache.org/docs/2.4/
   Main PID: 4735 (apache2)
      Tasks: 55 (limit: 76934)
     Memory: 6.5M
        CPU: 65ms
     CGroup: /system.slice/apache2.service
             ├─4735 /usr/sbin/apache2 -k start
             ├─4736 /usr/sbin/apache2 -k start
             └─4737 /usr/sbin/apache2 -k start
...
```

## AppArmor

Packages that use [AppArmor](https://ubuntu.com/server/docs/security-apparmor) will install AppArmor profiles in the `/etc/apparmor.d/` directory. These files are often named after the process being protected, such as `usr.bin.firefox` and `usr.sbin.libvirtd`.
使用AppArmor的软件包将在 `/etc/apparmor.d/` 目录中安装AppArmor配置文件。这些文件通常以受保护的进程命名，例如 `usr.bin.firefox` 和 `usr.sbin.libvirtd` 。

When these files are modified manually, it can lead to a conflict during updates. This will show up in `apt` with something like:
手动修改这些文件时，可能会导致更新期间发生冲突。这将显示在 `apt` 中，类似于：

```bash
Configuration file '/etc/apparmor.d/usr.bin.swtpm'
 ==> Modified (by you or by a script) since installation.
 ==> Package distributor has shipped an updated version.
   What would you like to do about it ?  Your options are:
    Y or I  : install the package maintainer's version
    N or O  : keep your currently-installed version
      D     : show the differences between the versions
      Z     : start a shell to examine the situation
 The default action is to keep your current version.
*** usr.bin.swtpm (Y/I/N/O/D/Z) [default=N] ?
```

Updating to the maintainer’s version will override your changes, which could  cause problems with your setup. However, using your version could cause  security issues.
更新到维护者的版本将覆盖您的更改，这可能会导致您的设置出现问题。但是，使用您的版本可能会导致安全问题。 

If you would like to modify these rules to provide the application with  additional permissions, you can instead update the local profile, most  often found in `/etc/apparmor.d/local/`.
如果您想修改这些规则以向应用程序提供额外的权限，您可以改为更新本地配置文件，最常见的是在 `/etc/apparmor.d/local/` 中。

For example, if you would like `swtpm` to access a custom directory called `/var/customtpm`, you can append the following line to `/etc/apparmor.d/local/usr.bin.swtpm` :
例如，如果您希望 `swtpm` 访问名为 `/var/customtpm` 的自定义目录，则可以将以下行附加到 `/etc/apparmor.d/local/usr.bin.swtpm` ：

```apparmor
/var/customtpm/** rwk,
```

This method will work for all [AppArmor syntax](https://ubuntu.com/tutorials/beginning-apparmor-profile-development).
此方法适用于所有AppArmor语法。

> **Note**: 注意：
>  Although most local profiles have the same name as the maintainer’s, you can often check what file is included based on the main profile’s  contents. In `swtpm`’s case, `/etc/apparmor.d/usr.bin.swtpm` contains the lines:
>  尽管大多数本地配置文件与维护者的配置文件同名，但您通常可以根据主配置文件的内容检查包含哪些文件。在 `swtpm` 的情况下， `/etc/apparmor.d/usr.bin.swtpm` 包含以下行：
>
> ```apparmor
> # Site-specific additions and overrides. See local/README for details.
> #include <local/usr.bin.swtpm>
> ```
>
> showing that the local profile is located at `/etc/apparmor.d/local/usr.bin.swtpm`
> 显示本地配置文件位于 `/etc/apparmor.d/local/usr.bin.swtpm` 

## Restoring configuration files 正在还原配置文件 

Since config files are meant to be intentional changes by the user/admin,  they are not overwritten by updates or even re-installs of the package.  However, it’s possible you might change it by accident or may just want  to go back to step one of a trial-and-error phase that you are in. In  those situations you can use `apt` to restore the original config files. Note that while we call `apt`, it is `dpkg` that actually handles the restoration.
由于配置文件是用户/管理员有意更改的，因此它们不会被更新或甚至重新安装软件包覆盖。但是，也有可能您无意中更改了它，或者可能只是想回到您所处的试错阶段的第一步。在这些情况下，您可以使用 `apt` 来恢复原始配置文件。请注意，虽然我们调用 `apt` ，但实际上是 `dpkg` 处理恢复。

If you have a particular config file, like in the example `/etc/rsyslog.conf`, you first want to find out which package owns that config file:
如果你有一个特定的配置文件，比如在示例 `/etc/rsyslog.conf` 中，你首先要找出哪个包拥有这个配置文件：

```bash
$ dpkg -S /etc/rsyslog.conf

rsyslog: /etc/rsyslog.conf
```

So we now know that the package `rsyslog` owns the config file `/etc/rsyslog.conf`.
因此，我们现在知道软件包 `rsyslog` 拥有配置文件 `/etc/rsyslog.conf` 。
 This command just queries package metadata and works even if the file has been deleted.
 此命令仅查询包元数据，即使文件已被删除也有效。

```bash
$ rm /etc/rsyslog.conf
$ dpkg -S /etc/rsyslog.conf

rsyslog: /etc/rsyslog.con
```

To restore that file you can re-install the package, telling `dpdk` to bring any missing files back.
要恢复该文件，您可以重新安装软件包，告诉 `dpdk` 将任何丢失的文件带回来。
 To do so you pass `dpkg` options through `apt` using `-o Dpkg::Options::="` and then set `--force-...` depending on what action you want. For example:
 要做到这一点，您可以使用 `-o Dpkg::Options::="` 将 `dpkg` 选项传递到 `apt` ，然后根据您想要的操作设置 `--force-...` 。举例来说：

```bash
$ sudo apt install --reinstall -o Dpkg::Options::="--force-confmiss" rsyslog
...
Preparing to unpack .../rsyslog_8.2302.0-1ubuntu3_amd64.deb ...
Unpacking rsyslog (8.2302.0-1ubuntu3) over (8.2302.0-1ubuntu3) ...
Setting up rsyslog (8.2302.0-1ubuntu3) ...

Configuration file '/etc/rsyslog.conf', does not exist on system.
Installing new config file as you requested.
```

More details on these options can be found in the [`dpkg` man page](https://manpages.ubuntu.com/manpages/jammy/en/man1/dpkg.1.html), but the most common and important ones are:
有关这些选项的更多详细信息，请参见 `dpkg` 手册页，但最常见和最重要的选项是：

- `confmiss`
   Always install the missing conffile without prompting.
   总是安装缺少的文件而不提示。
- `confnew`
   If a conffile has been modified and the version in the package changed, always install the new version without prompting.
   如果一个文件被修改了，包中的版本也改变了，总是安装新版本而不提示。
- `confold`
   If a conffile has been modified and the version in the package changed, always keep the old version without prompting.
   如果一个文件被修改了，包中的版本也改变了，那么总是保留旧版本，而不提示。
- `confdef`
   If a conffile has been modified and the version in the package changed, always choose the default action without prompting.
   如果一个文件被修改了，并且包中的版本也改变了，那么总是选择默认操作而不提示。
- `confask`
   If a conffile has been modified, always offer to replace it with the  version in the package, even if the version in the package did not  change.
   如果一个conffile被修改了，总是提供用包中的版本替换它，即使包中的版本没有改变。

So in the case of an accidental bad config entry, if you want to go back to the package default you could use `--force-confask` to check the difference and consider restoring the content.
因此，在意外的错误配置条目的情况下，如果你想回到包默认值，你可以使用 `--force-confask` 来检查差异并考虑恢复内容。

```bash
$ echo badentry >> /etc/rsyslog.conf
$ sudo apt install --reinstall -o Dpkg::Options::="--force-confask" rsyslog
...
Preparing to unpack .../rsyslog_8.2302.0-1ubuntu3_amd64.deb ...
Unpacking rsyslog (8.2302.0-1ubuntu3) over (8.2302.0-1ubuntu3) ...
Setting up rsyslog (8.2302.0-1ubuntu3) ...

Configuration file '/etc/rsyslog.conf'
 ==> Modified (by you or by a script) since installation.
     Version in package is the same as at last installation.
   What would you like to do about it ?  Your options are:
    Y or I  : install the package maintainer's version
    N or O  : keep your currently-installed version
      D     : show the differences between the versions
      Z     : start a shell to examine the situation
 The default action is to keep your current version.
*** rsyslog.conf (Y/I/N/O/D/Z) [default=N] ? D
--- /etc/rsyslog.conf   2023-04-18 07:11:50.427040350 +0000
+++ /etc/rsyslog.conf.dpkg-new  2023-02-23 16:58:03.000000000 +0000
@@ -51,4 +51,3 @@
 # Include all config files in /etc/rsyslog.d/
 #
 $IncludeConfig /etc/rsyslog.d/*.conf
-badentry

Configuration file '/etc/rsyslog.conf'
 ==> Modified (by you or by a script) since installation.
     Version in package is the same as at last installation.
   What would you like to do about it ?  Your options are:
    Y or I  : install the package maintainer's version
    N or O  : keep your currently-installed version
      D     : show the differences between the versions
      Z     : start a shell to examine the situation
 The default action is to keep your current version.
*** rsyslog.conf (Y/I/N/O/D/Z) [default=N] ? y
Installing new version of config file /etc/rsyslog.conf ...
```

The same can be used if you removed a whole directory by accident, to detect and re-install all related packages config files.
如果您意外删除了整个目录，可以使用相同的方法来检测并重新安装所有相关的软件包配置文件。 

```bash
$ rm -rf /etc/vim
$ dpkg -S /etc/vim
vim-common, vim-tiny: /etc/vim
$ sudo apt install --reinstall -o Dpkg::Options::="--force-confmiss" vim-common vim-tiny
...
Configuration file '/etc/vim/vimrc', does not exist on system.
Installing new config file as you requested.
...
Configuration file '/etc/vim/vimrc.tiny', does not exist on system.
Installing new config file as you requested.
```

------

