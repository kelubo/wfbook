# 用debian打造自己的linux版本

A 只基于现有的Linux内核及其他源码做自己的Linux发行版
这种情况其实就是基于LFS(Linux from Scratch)制作自己的Linux发行版.由于LFS是在利用源代码的基础上,从零开始建设自己的Linux发行版,因此,采用这种方法制作自己的发行版最能使制作者深入了解Linux中各种软件之间的关系,深入了解Linux内部的一些运行机制.但这种方式耗时长,难度相对较大,适合对事情喜欢刨根问底的人士.
基于LFS制作的Linux发行版看起来都是个人玩赏的作品,闻名于大众的作品很少.

B 基于现有的其他Linux发行版制作自己的Linux发行版
这种情况就是在现有的著名的Linux发行版中,挑选自己中意的Linux发行版再按照自己的意愿进行剪裁,添加,加工,然后做成自己的Linux发行版.这种方式简单快速,适合于一般用户或者急于制作出成品的用户.现在采用这种方式制作的Linux发行版犹如恒河沙数,已经难以统计,其中著名的作品不少,是否会有一两个成为下一代的OS霸主那也难说。



Knoppix 是一套基于Debian开发的著名的LiveCD系统，使用了一些独特的技术使得在它上面的再开发又比在Debian上面开发更容易，而Morphix又是基于Knoppix开发的模块式的LiveCD，从它的名字看，Morphix的意思就是变形Linux，它是为定制个性化Linux而生的！它把定制 Linux系统的简便性又推进了一步！

但人们还是不满足，有人还在开发remaster,开发TROM等，他们的目标在于：在一个图形界面下，点几下鼠标，新的定制的发行版就产生了！这一天可能不要多久就要来到！这是令人振奋的消息还是令人恐怖的消息呢？至少我是感觉挺紧张的，我要快点写这篇文章，赶在那种软件产生之前完成这篇文章，否则的话，只要点几下鼠标就可以造出自己的发行版，谁还来看我的文章呢？

Debian- ->Knoppix-->Morphix，基于这三个发行版的定制开发越来越容易，但在我的实际运用中，基于Morphix以及更简便的 TROM工具的开发经常出错，而基于Knoppix的开发却很稳定，所以，我决定基于Knoppix开发一个中文版的GIS发行版。

二 具体的开发过程。
以下是我的具体开发过程，当然是在参照各位前贤的文章基础上写的，但根据我自己的理解，并针对新的Knoppix版本做了一些变动。文章完全是在一台Windows机器上凭记忆所写，所以有些细节上的错误。

1 准备工作：
我想准备工作的第一步就是看一下你的电脑是否足够强大！最好一G内存，二G交换分区，十G以上硬盘！当然256M内存+1G交换分区也能工作，慢一些而已。硬盘空间尽可能大，我开始的时候大手大脚地进行定制，竟然搞到8G硬盘不够空间！当然，我下面写的过程是小心翼翼地使用硬盘空间，及时地删除和卸载不用的空间，应该有3-4G硬盘空余就可以了。

然后要安装cloop的相关软件。引入cloop我想是Knoppix的最大特点，我使用的是Debian系统，那么：
#apt-get install cloop-utils
就可以了。

　　再然后就是获得最新版本的Knoppix了，当前的最新版本是3.7了，但似乎还没有正式宣布，我们就使用３.6的版本吧，后面假设我下载来的是knoppix36.iso吧。刻不刻盘不影响后面的定制工作，我就不刻盘了。

　　再就是建立工作目录，我在工作目录中建立了一个/wen的目录，其中又建立了old和new两个子目录，显然前者是存放knoppix36.iso的原有内容，而后者将存放经过我改造后的内容。

２　开始定制改造。
　　先要挂载knoppix36.iso这个滚滚盘映像文件：
　　#mount -o loop -t iso9660 /root/knoppix36.iso /mnt/cdrom
显然我下载的knoppix在root目录下而我把它挂载在/mnt/cdrom下，后面这两个参数都可以根据实际情况修改。

　　现在你可以进入到/mnt/cdrom中去看一下knoppix中到底有些什么东西了，有一个boot目录，显然这还启动有关，以后你要修改启动画面等，就要去修改这里面的东西了，我们现在暂时不理会这些。还有一个Knoppix目录，它下面有一些文件，其中一个KNOPPIX文件巨大达到近７００M！这个就是我们要修改的主体了！

　　下面我们先把/mnt/cdrom下的所有内容拷贝到/wen/new下面，因为我们需要修改的只有KNOPPIX这一个文件，等下我们会删除的，但现在还有用：
　　#cd /mnt/cdrom
# cp -R * /wen/new/
#umount /mnt/cdrom
你现在甚至可以删除knoppix36.iso文件以节约硬盘空间了。
　　　
　　下面我们要对/wen/new/KNOPPIX/KNOPPIX文件动手术了，这个文件巨达７００M，还是使用cloop压缩的，所以我们首先要解压：
　　#cd /wen/new/KNOPPIX/
#extract_compressed_fs KNOPPIX > tmp.iso
将解压的结果以tmp.iso的形式放在根目录下。注意这个解压过程极其漫长，我一般这时候烧开水，泡方便面，慢慢吃，打扫桌面，解压完了吗？
　　No!早着呢！出去运动一下吧，等你把方便面消耗得差不多了，解压就基本完成了，看一下根目录，吓你一跳，tmp.iso竟然将近２G!
现在一定要删除文件/wen/new/KNOPPIX/KNOPPIX，因为我们要对tmp.iso进行改造以生成新的KNOPPIX文件，切记！　

再挂载tmp.iso并把所有内容拷贝到/wen/old/KNOPPIX下面，你应该相当熟悉了：
　　#mount -o loop -t iso9660 /tmp.iso /mnt/cdrom
#mkdir /wen/old/KNOPPIX
　　#cd /mnt/cdrom
#cp -r * /wen/old/KNOPPIX　　
　　#umount /mnt/cdrom　　
为了节约硬盘，你现在连/tmp.iso也可以删除。

再下面就要进入具体改造工作阶段了，这里主要是使用了chroot这个命令以及Debian系统便利的apt-get的安装、卸载软件，需要注意的事情有：
　　为了使用网络，你需要在chroot环境下挂载proc，还要注意chroot环境下能够正确解析域名。后面这个问题我是这样解决的，再开一个console窗口，执行：
　　#cp /etc/apt/sources.list /wen/old/KNOPPIX/etc/apt/sources.list
#cp /etc/resolv.conf /wen/old/KNOPPIX/etc/resolv.conf
这样做的前提是你没有chroot之前你的网络是通畅的。还有一个解决方法是我先ping一下自己sources.list表中的apt源以获得IP，直接写入到chroot后的sources.list文件之中以省却DNS解析的麻烦。
#chroot /wen/old/KNOPPIX/
$ mount -t proc /proc proc

现在你就进入到旧的KNOPPIX3.6之中了，你完全可以把它当作一个普通的Debian系统来对待，使用常用的命令来改造旧的系统：
$ apt-get remove openoffice.org
$ apt-get remove kde-i18n-{es,de,fr,it,nl}
(先删除几个我不常用的大的软件包，上面可以节约300-400M空间。你可以使用命令dpkg-query -l查看安装了哪些软件包，再根据自己的意愿进行删除）
$ apt-get install grass
$ apt-get install qgis
（安装了两个我需要的软件）

简单的改造工作完成，现在再做一点清理工作就可以退出了：
$ apt-get clean
（删除刚下载的软件包，免得被包含到新的发行版中）
$ updatedb
（更新软件数据库）
$ update-menus
（更新菜单）
$ umount proc
（切记！）

下面就使用ctrl-d退出chroot环境，最后我们还要做两件事情：一是将改造后的/wen/old/KNOPPIX重新压缩为KNOPPIX文件并写入/wen/new/KNOPPIX，二是/wen/new/做成一个光盘映像文件。这两步都要使用makeisofs命令，系统中没有的话要先自行安装。这两个命令都很长，我一般把它们写成脚本文件，以方便重复使用。
#mkisofs -R -U -V "www.wen.net" -P "www.wen.net" -hide-rr-moved -cache-inodes -no-bak -pad /wen/old/KNOPPIX | nice -5 create_compressed_fs - 65536 > /wen/new/KNOPPIX/KNOPPIX
注意以上要写在一行之内，这个压缩过程需要的时间和前面解压的时间一样漫长，再吃一包方便面吧！
/wen/old目录不要删除，以后还可以在它的基础继续改造。

制作光盘映像文件：(针对3.6版本而言， 3.3版本有所差别）
#mkisofs -pad -l -r -J -v -V "WENPPIX" -no-emul-boot -boot-load-size 4 -boot-info-table -b boot/isolinux/isolinux.bin -c boot/isolinux/boot.cat -hide-rr-moved -o /home/ftp/knoppix.iso /wen/new
倒数第二个参数是指新生成的iso的位置，可自己调整。执行这个命令注意执行时的目录位置！虽然使用了绝对路径，似乎这个命令也不能在其他目录执行。

新的发行版就做好了，很简单，但是要做好就难了，我们还有许多细节的工作要做：
1 修改启动画面等
2 修改启动脚本
3 删除软件包以使自己的发行版尽量小，这可是费时费神的事情。
4 自己改造的发行版通常运行比原版的慢，要进行优化。
5 如何安装在硬盘和U盘。






目标系统：
1、打造稳定的debian系统，又尽自己的能力去保证系统的新鲜度；
2、类似Ubuntu的桌面能力，但更适合自己的喜好。
注意事项：
1、刚开始学习不要跨版本升级，就用Stable，也不要使用apt-spy这个工具；
2、编辑源列表，是关键的第一步，一定要弄清楚；
3、打开相应的deb-src地址，以备以后需要自己编译；
4、尽量从base-system开始，而不是standard-system，更不是desktop-system；
5、在tty界面下，如果想关机，可以使用shutdown -h now命令或者halt，具体用法可以再前面添加man来查看，对于其他命令，不懂的也可以man一下；

/以后使用中，如果实在懒得搞清楚依赖关系，不知道自己要装什么。可以使用tasksel再选择你所需要的环境（使用之前请参看wiki.debian.org的官方站，或者用之前man一下。tasksel意思是:task——工作任务，sel=select——选择）；/

6、base-system装完以后，如果要安装桌面环境，建议不要省略xorg，不要图xorg的精简。xorg完整的装过以后，想换别的桌面环境，都没问题。这是个基础。而且比如你图一个精简的gnome系统，而只直接装了和gnome-core及gdm关联的xorg文件，其他的没装，这样其实刚开始看起来精简，以后桌面使用的时候，还是会附带安装很多东西。也许某些软件装在你机器上之后，由于关联文件问题，部分功能会不完整，倒时候，问题解决就难受了。所以推荐精简gnome的用户安装xorg+gnome-core+gdm，其他桌面环境的类似（即xorg+桌面环境核心+登陆器）；

7、没事儿别加了testing/sid的源以后再用aptitude upgrade或者aptitude dist-upgrade，用safe-upgrade还可以接受。最折中的是stable的源加上backports的源，再apt-get -t lenny-backports install XX，或者你加了testing/sid的源以后记着别用aptitude；

8、对于软件啊，驱动啊，喜欢什么装什么，别没事儿跟着别人的教程瞎折腾。大多数像我们这种喜欢乱写教程玩儿的人都属于既折腾又装逼型。所以你最好是不出事儿就别看教程，自己找官方资料，或者看下软件说明，debianwiki里面搜一下包什么的，实在搞不定了，你再出来问问题，看我们的教程。否则后果自负，毕竟，我们的机器都不一样，条件也不一样，也许我们执行的步骤不一样，结果就不一样。

我的DebianLinux定制步骤

LiveCD安装最小系统

源设置（初学时为避免不必要的BUG麻烦，选择stable）

安装xorg + gnome-core + gdm         KDE环境类似

配置locales，并使用locales purge；

安装synaptic、update-manager；

安装ntfs-3g、pmount、gnome-volume-manager；

安装各种驱动，主要是显卡驱动，声卡的话安装ALSA和pulseaduio，

安装amarok、mplayer-nogui、smplayer；

安装字体（否则没有中文字形，只有编码，无法显示中文）；

安装浏览器iceweasel及其各种插件（据习惯）

3D桌面美化，参考

http://handyfloss.wordpress.com/2007/08/26/compiz-fusion-under-debian-lenny-on-my-home-desktop/

http://mcuos.com/viewthread.php?tid=1214

我就不多说了.

最后我的debian5.0安装笔记的地址：http://www.docin.com/p-61952285.html





1，Debian 的ISO镜像
　　从Debian官方网站或其镜像站点的FTP服务器上取得Debian的安装程序盘（businesscard.iso，大约几十M）和网络安装盘（也就是基本系统安装盘netinst.iso，一百多M)的ISO镜像，分别将其解压到(好像是用tar命令，具体记不清了)不同目录中（如 /home/installer和/home/base）
　　2，配置网络
　　在一部机器上安装Debian基本系统--用netinst.iso，配置好网络。配置方法因联网方式不同而不同，这里我们给出最常用的ADSL配置方法：安装系统时拔掉网线，安装程序提示自动配置网络失败，确定后选暂不配置网络，也可以连着网安装时自动配置网络成功后选返回再选暂不配置。安装配置好并进入系统后以root用户身份运行pppoeconf命令，按提示操作，结束后用pon dsl-provider 命令加载驱动程序模块并拨号上网，poff命令可断开与网络的连接。
　　3，获得deb包。
　　联网并配置基本系统的源（Debian独特的软件包管理机制，提供软件包池的服务器叫做源，其实是一个../pool目录）并下载需要的包。联网后运行 apt-setup命令并按提示操作设置源，apt-get install 命令从源下载并安装软件包，加-d参数是只下载不安装，这里我们列举一些必要的apt和dpkg命令
　　apt是对dpkg前端的封装，能自动满足依赖关系。Debian的apt先进的包管理机制也是我们选它的凭据之一。但Debian非常追求稳定致使软件版本不是最新，我们也不追求新花样，况且新的软件要经过一段时间beta才能投入生产。注意在这里往往是试验很多次的地方，需要重装好多次基本系统，因此建议用一张可引导软盘或光盘运行tar命令来备份整个系统。因为要试验很多次才能确定我们真正需要的包，建议用CVS（或RCS）管理我们每次下载的包（CVS不仅能管理文本文件，如源代码，还能管理二进制文件）为了达到所见即所得的效果还可以直接安装下载的包而不加-d参数。这里暂没有给出CVS命令及参数，请具体查询CVS使用手册。但我们都知道对源码文件管理的命令通过添加参数-KB便可实现对二进制文件的管理。
　　cvs 命令格式如下：
　　cvs [ global_options ] command [ command_options ] [ command_args ]
　　我们筛选的deb包现列如下：
　　桌面环境 gnome-desktop-envioroment;
　　控制台下的中文环境 zhcon；
　　编译器 automake,autorun,m4,binutils,buildessential,debhelper,cvs,rcs,make、gcc、g＋＋,subversion；
　　xserver和字体 xwindown-system-core、xfonts-100dpi、xfonts-75dpi、xlibs;
　　中文环境 zh-autoconvert、xfonts－intl－chinese，常用字体以下有介绍；
　　图片相关 gimp；
　　邮件 evolution；
　　文档处理 gedit；
　　APT前端 synaptic；
　　浏览器 mozilla-psm、mozilla-firefox、mozilla-firefox-gnome- support、mozilla-firefox- locale-zh-cn；
　　多媒体 tome；
　　选Gnome桌面环境是因为它结构更好，更稳定，稳重朴实，效率更高，各大厂商都支持它。我们选择各软件的原因是经过多方的比较，可以说他们是各方面的佼佼者。通过使用很容易发现他们均功能强大，各方面支持良好。
　　4，中文化。
　　Debian支持中文不是很好，因此我们要自己支持，除了安装ttf-arphic-bkai00mp、ttf-arphic-bsmi00lp、 ttf-arphic-gkai00mp、ttf-arphic-gbsn00lp几个字体包以外还要安装并设置通用输入法平台SCIM，安装SCIM需要至少安装scim、scim-chinese等几个包，配置它要在/etc/X11/下写一配置文件。如果你想加入非官方的字体，比如你从方正买的字体，我建议打成deb包安装，当然bin也行，只是安装程序多写一些罢了。以上我们的deb包准备全了，别忘了给他们备个份。在本次安装盘的定制过程中，我们采用了较简单的方法完成了中文环境的设置--均通过对base-config的修改来一次实现（就是base-config那个包的源码里有予配制文件，改一下，编译了替换tar出来的网络安装盘里那个）。
　　5，修改基本系统。
　　把我们第一步解压到/home/base下的基本系统进行删减（Debian的基本系统仍然是可修改的。注意：别动udeb包，那是安装程序组件！）将精选后的deb包放到某一目录下，如/home/basesys。这要凭经验进行，弄错了会造成系统不稳定，因此这一步是可选的。完成这一步后我们所需的 deb包已准备齐了。
　　6，建立软件池。
　　从/var/cache/apt/archives/和/home/basesys (基本系统的)下拷出我们的包放在同一目录下，如/home/debs-src。并把我们自己的包（包括自己编译，下载非官方的....）一并放入。使用 apt-move命令将/home/debs-src/下的deb包move到另一目录如/home/debs-dst/下。接着运行脚本1（参看附录 1），将/home/debs-dst/下的deb包全部移到/home/base/pool/下。
　　7，获得重载文件。
　　下载/debian/indices/overrides..*.gz到/home/base/pool目录的同级目录下的indices(/home/deb/indices),解压缩overrides文件，并保有原压缩文件。
　　8，生成Packages.gz 和 Release ：
　　建脚本apt.conf、customcd-di.conf、customcd.conf且均存放在custom中
　　在含有pool 和 dists文件的目录下运行以下命令：
　　apt-ftparchive -c custom/apt.conf generate custom/customcd-di.conf
　　apt-ftparchive -c custom/apt.conf release dists/sarge >dists/sarge/Release
　　apt-ftparchive -c custom/apt.conf generate custom/customcd.conf
　　脚本apt.conf、customcd-di.conf、customcd.conf请参看附录1。
　　9，md5校验：
　　cd /home/deb/
　　mv md5sum.txt md5sum.old
　　grep -v -e " f1.txt$" md5sum.old >md5sum.txt
　　md5sum isolinux/f1.txt >> md5sum.txt
　　10,生成iso：
　　cd /home/base/
　　mkisofs -T -J -R -no-emul-boot -boot-info-table -b isolinux/isolinux.bin -c boot.cat -o debian.iso /home/base/
　　11，自己修改的其他的deb包过程：tasksel,base-config:
　　Deb包的制作方法，请参看附录3。
　　Tasksel:
　　download tasksel_**.tar.gz( 注意版本),解压!我们要求在系统安装过程中只需我们选择“中文桌面”安装程序就可自动安装所有包。进入tasks,修改文件：desktop（修改后的 desktop文件参看附录4）。由于我们只希望桌面环境是GNOME,所以还要修改文件chinese-s、chinese-s-desktop,去掉其中的KDE部分。
　　打包：
　　dpkg-buildpackage -rfakeroot;
　　base-config:
　　download base-config_**.tar.gz( 注意版本),解压后我们可看一下其中的目录：主要目录有debian、lib,我们可任选其中的文件完成我们的工作如：postinst、finish等。
　　这里我们只是为满足需求，所以并没有按照官方的做法依次进行。比如修改debian什么的，我们只选择了base-config最后运行部分：finish文件，并在其中加入了以下代码：
　　#apt-get install fonts
　　apt-get install ttf-arphic-bkai00mp
　　apt-get install ttf-arphic-bsmi00lp
　　#90im-scim
　　echo -e "export LANG=zh_CN" "\nexport XMODIFIERS=@im=SCIM" "\nexport GTK_IM_MODULE=scim" "\nscim -d" >/etc/X11/Xsession.d/90im-scim
　　通过以上修改中文环境就可在系统运行时配制好了。
　　打包：
　　dpkg-buildpackage -rfakeroot;
　　不要忘了替换！
　　12，尾声。
　　我们想开发出的是嵌入式操作系统，而现在我们只完成了编译环境的设置。路还很长，我们做的还远远不够，许多工作在等我们，我们将不懈地努力。Linux世界是自由的世界，任何想圆梦的人都可在这里找到圆梦之路。谨以此文献给那些想圆梦的人，希望她能给你们带来一些帮助。
　　
脚本1
　　
　　#!/bin/bash
　　
　　function print_usage {
　　echo
　　echo "copy-new-debs-to-pool [--move] [--keep-old] dir-to-copy add-to-dir"
　　echo
　　echo "paths must be absolute"
　　echo "and must point to the directory in which the pool subdirectory resides"
　　echo "The pool directory must have main contrib and non-free subdirectories"
　　echo
　　}
　　
　　if [ "$1" = "--move" ] ; then
　　MOVE=1
　　if [ "$2" = "--keep-old" ] ; then
　　KEEP=1
　　else
　　KEEP=0
　　fi
　　else
　　MOVE=0
　　if [ "$1" = "--keep-old" ] ; then
　　KEEP=1
　　else
　　KEEP=0
　　fi
　　fi
　　
　　if [ -z "$1" ]; then
　　print_usage
　　exit
　　fi
　　
　　if [ -z "$2" ]; then
　　print_usage
　　exit
　　fi
　　
　　if [ $MOVE -eq 1 -a -z "$3" ]; then
　　print_usage
　　exit
　　else
　　if [ $KEEP -eq 1 -a -z "$3" ]; then
　　print_usage
　　exit
　　fi
　　fi
　　
　　if [ $MOVE -eq 1 -a $KEEP -eq 1 -a -z "$4" ]; then
　　print_usage
　　exit
　　fi
　　
　　if [ $MOVE -eq 0 -a $KEEP -eq 0 ]; then
　　RC1DIR=$1
　　RC2DIR=$2
　　else
　　if [ $MOVE -eq 1 -a $KEEP -eq 1 ]; then
　　RC1DIR=$3
　　RC2DIR=$4
　　else
　　RC1DIR=$2
　　RC2DIR=$3
　　fi
　　fi
　　
　　echo "Copying from $RC1DIR to $RC2DIR"
　　
　　TMPFILE=`tempfile`
　　
　　cd $RC1DIR
　　find pool -type f | sort >$TMPFILE
　　rc1base=$RC1DIR
　　rc2base=$RC2DIR
　　cd -
　　for rc1file in `cat $TMPFILE`; do
　　pkgfullname=`basename $rc1file`
　　pkgname=`echo $pkgfullname | cut -f1 -d_`
　　rc1ver=`echo $pkgfullname | cut -f2 -d_`
　　pooldir=`dirname $rc1file`
　　pkgend=`echo $pkgfullname | cut -f3 -d_`
　　rc2file=`ls $rc2base/$pooldir/$pkgname\_*\_$pkgend 2>/dev/null`
　　if [ "$rc2file" ]; then
　　rc2maxver="!!!!!!!!!!!!!!!!!"
　　rc2maxfile="!!!!!!!!!!!!!!!!"
　　for rc2match in $rc2file; do
　　rc2pkgfullname=`basename $rc2match`
　　rc2ver=`echo $rc2pkgfullname | cut -f2 -d_`
　　if [ "$rc2ver" ">" "$rc2maxver" ];
　　then rc2maxver=$rc2ver
　　rc2maxfile=$rc2match
　　fi
　　done
　　rc2file=$rc2maxfile
　　if [ $rc1ver '>' $rc2maxver ] ; then
　　echo "Copying $rc1file newer than $rc2file"
　　if [ $MOVE -eq 1 ] ; then
　　mv -f $rc1base/$rc1file `dirname $rc2base/$rc1file`
　　if [ $KEEP -eq 1 ]; then
　　echo "Not removing obsolete $rc2file"
　　else
　　echo "Removing obsolete $rc2file"
　　rm -f $rc2base/$rc2file
　　fi
　　else
　　cp $rc1base/$rc1file `dirname $rc2base/$rc1file`
　　if [ $KEEP -eq 1 ]; then
　　echo "Not removing obsolete $rc2file"
　　else
　　rm -f $rc2base/$rc2file
　　fi
　　fi
　　continue
　　fi
　　else
　　echo "Copying $pkgname not in $RC2DIR"
　　install -d $RC2DIR/`dirname $rc1file`
　　if [ $MOVE -eq 1 ]; then
　　mv -f $RC1DIR/$rc1file `dirname $RC2DIR/$rc1file`
　　else
　　cp $RC1DIR/$rc1file `dirname $RC2DIR/$rc1file`
　　fi
　　fi
　　done
　　
　　rm -f $TMPFILE
　　
　　popd
　　apt.conf:
　　
　　APT {
　　FTPArchive {
　　Release {
　　Origin "debian-cd";
　　Label "yoursarge";
　　Suite "testing";
　　Version "0.1";
　　Codename "sarge";
　　Architectures "i386";
　　Components "main contrib";
　　Description "Your Sarge CD Set";
　　};
　　};
　　};
　　customcd-di.conf:
　　
　　Dir {
　　ArchiveDir "/home/cdrom";
　　OverrideDir "indices";
　　CacheDir "/tmp";
　　};
　　
　　TreeDefault {
　　Directory "pool/";
　　};
　　
　　BinDirectory "pool/main" {
　　Packages "dists/sarge/main/debian-installer/binary-i386/Packages";
　　BinOverride "override.sarge.main";
　　ExtraOverride "override.sarge.extra.main";
　　};
　　
　　Default {
　　Packages {
　　Extensions ".udeb";
　　Compress ". gzip";
　　};
　　
　　Contents {
　　Compress "gzip";
　　};
　　};
　　
　　customcd.conf:
　　
　　Dir {
　　ArchiveDir "/home/cdrom";
　　OverrideDir "indices";
　　CacheDir "/tmp";
　　};
　　
　　TreeDefault {
　　Directory "pool/";
　　};
　　
　　BinDirectory "pool/main" {
　　Packages "dists/sarge/main/binary-i386/Packages";
　　BinOverride "override.sarge.main";
　　ExtraOverride "override.sarge.extra.main";
　　};
　　
　　BinDirectory "pool/contrib" {
　　Packages "dists/sarge/contrib/binary-i386/Packages";
　　BinOverride "override.sarge.contrib";
　　ExtraOverride "override.sarge.extra.contrib";
　　};
　　
　　BinDirectory "pool/non-free" {
　　Packages "dists/sarge/non-free/binary-i386/Packages";
　　BinOverride "override.sarge.non-free";
　　ExtraOverride "override.sarge.extra.non-free";
　　};
　　
　　Default {
　　Packages {
　　Extensions ".deb";
　　Compress ". gzip";
　　};
　　
　　Contents {
　　Compress "gzip";
　　};
　　};
　　
　　
　　脚本apt.conf：
　　APT {
　　FTPArchive {
　　Release {
　　Origin "debian-cd";
　　Label "yoursarge";
　　Suite "testing";
　　Version "0.1";
　　Codename "sarge";
　　Architectures "i386";
　　Components "main contrib";
　　Description "Your Sarge CD Set";
　　};
　　};
　　};
　　
　　脚本customcd-di.conf：
　　Dir {
　　ArchiveDir "/debian";
　　OverrideDir "indices";
　　CacheDir "/tmp";
　　};
　　
　　TreeDefault {
　　Directory "pool/";
　　};
　　
　　BinDirectory "pool/main" {
　　Packages "dists/sarge/main/debian-installer/binary-i386/Packages";
　　BinOverride "override.sarge.main";
　　ExtraOverride "override.sarge.extra.main";
　　};
　　
　　Default {
　　Packages {
　　Extensions ".udeb";
　　Compress ". gzip";
　　};
　　
　　Contents {
　　Compress "gzip";
　　};
　　};
　　
　　脚本customcd.conf ：
　　Dir {
　　ArchiveDir "/debian";
　　OverrideDir "indices";
　　CacheDir "/tmp";
　　};
　　
　　TreeDefault {
　　Directory "pool/";
　　};
　　
　　BinDirectory "pool/main" {
　　Packages "dists/sarge/main/binary-i386/Packages";
　　BinOverride "override.sarge.main";
　　ExtraOverride "override.sarge.extra.main";
　　};
　　
　　BinDirectory "pool/contrib" {
　　Packages "dists/sarge/contrib/binary-i386/Packages";
　　BinOverride "override.sarge.contrib";
　　ExtraOverride "override.sarge.extra.contrib";
　　};
　　
　　BinDirectory "pool/non-free" {
　　Packages "dists/sarge/non-free/binary-i386/Packages";
　　BinOverride "override.sarge.non-free";
　　ExtraOverride "override.sarge.extra.non-free";
　　};
　　
　　Default {
　　Packages {
　　Extensions ".deb";
　　Compress ". gzip";
　　};
　　
　　Contents {
　　Compress "gzip";
　　};
　　};
　　
　　
　　
　　附录2
　　deb包的制作:
　　首先请准备好以下工具:
　　dpkg、dpkg－deb、 dpkg－dev、dh－make、debhelper、devscripts、fakeroot、lintian
　　建立方法1（重编译Debian包好的source包）;
　　apt-get source package;
　　cd package-version;
　　cd debian;
　　编辑 rules;
　　然后退回原目录dpkg-buildpackage -rfakeroot;
　　建立方法2（编译非Debian包好的source包）;
　　获取源码后（tar.gz）untar；
　　改目录为package-version；
　　cd package-version；
　　dh－make;
　　cd debian;
　　编辑 rules;
　　然后退回原目录dpkg-buildpackage -rfakeroot;
　　
　　附录3
　　desktop文件：
　　
　　Task: desktop
　　Relevance: 8
　　Section: user
　　Description: Desktop environment
　　This task provides basic "desktop" software, including a variety
　　of session managers, file managers and web browsers. It incorporates
　　both the GNOME and KDE desktops, and provides a display manager
　　which lets the user choose between the two.
　　Key:
　　x-window-system-core
　　# The basics of gnome, not the whole thing.
　　gnome-desktop-environment
　　# This could probably be reduced more.
　　Packages:
　　gdm
　　gnome
　　planner
　　totem
　　rhythmbox
　　# gnome whines if there's no xscreensaver
　　xscreensaver
　　# a screen saver does silly things without this
　　fortune-mod
　　menu
　　mozilla-firefox
　　mozilla-psm
　　mozilla-firefox-gnome- support
　　mozilla-firefox- locale-zh-cn
　　gftp
　　gaim
　　evolution
　　# mozilla printing
　　gimp
　　# openoffice is the best word processor / office suite at the moment
　　#openoffice.org-bin
　　# openoffice.org-l10n-zh-cn
　　# commented out for reason explained in changelog 2.11
　　# openoffice.org
　　# openoffice.org-help-en
　　# openoffice.org-help-zh-cn
　　myspell-en-us
　　myspell-en-gb
　　totem
　　jfbterm
　　zhcon
　　language-env
　　zh-autoconvert
　　debian-zh-faq-s
　　manpages-zh
　　doc-linux-zh-s
　　fortune-zh
　　rxvt-ml
　　mlterm
　　rxvt-unicode-ml
　　cpanel
　　scim-chinese
　　scim-tables-zh
　　chinput
　　stardic
　　x-ttcidfont-conf
　　xfonts-intl-chinese
　　xfonts-intl-chinese-big
　　ttf-arphic-gbsn00lp
　　ttf-arphic-gkai00mp
　　unifont
　　bg5ps
　　vim
　　less
　　subversion
　　gcc
　　debhelper
　　build-essential



这个有空再整理一下吧，也就这两天的事。

上午没事，整理一下吧，做网管的盘把我都累出屎来了

1、mkdir  /file/3
拷贝现有安装盘文件到/file/3
2、平时apt-get的deb包在/var/cache/apt/archives里面
sudo apt-get install apt-move
将/etc/apt-move.conf中的设置从
COPYONLY=no
to 变为
COPYONLY=yes
以便apt-move不会删除/var/cache/apt/archives/中的软件包，
apt-move -d lenny update
默认apt-move生成的pool在/mirrors/debian中，拷贝期中的/mirrors/debian/pool/main 到/file/3/pool中
3、生成packages.gz文件
mkdir /file/scripts
cd /file/scripts
vi  apt.conf
APT {
FTPArchive {
Release {
Origin "Debian";
Label "Debian";
Suite "stable";
Codename "lenny";
Architectures "i386";
Components "main";
};
};
};

vi config_binary
Dir {
ArchiveDir  "/file/3/";
OverrideDir "/file/scripts/";
CacheDir "/file";
};

TreeDefault {
Directory "pool/";
};

BinDirectory "pool/main" {
Packages "dists/lenny/main/binary-i386/Packages";
BinOverride "override.lenny.main";
ExtraOverride "override.lenny.extra.main";
};

Default {
Packages {
Extensions ".deb";
Compress ". gzip";
};


Contents {
Compress "gzip";
};
};


vi config_installer
Dir {
ArchiveDir "/file/3/";
OverrideDir "/file/scripts/";
CacheDir "/file";
};

TreeDefault {
Directory "pool/";
};

BinDirectory "pool/main" {
Packages "dists/lenny/main/debian-installer/binary-i386/Packages";
BinOverride "override.lenny.main";
ExtraOverride "override.lenny.extra.main";
};

Default {
Packages {
Extensions ".udeb";
Compress ". gzip"
};
Contents {
Compress "gzip"
};
};

以上三个配置文件建立后

4、cd /file/3
apt-ftparchive -c /file/scripts/apt.conf generate /file/scripts/config_installer
apt-ftparchive -c /file/scripts/apt.conf generate /file/scripts/config_binary
rm dists/lenny/Release
apt-ftparchive -c /file/scripts/apt.conf release dists/lenny > ./dists/lenny/Release

rm -f md5sum.txt
find -type f -not -name md5sum -not -name boot.cat -exec md5sum {} \; >> md5sum.txt

mkisofs -o /ctmXXX.iso -r -b isolinux/isolinux.bin -c isolinux/boot.cat -no-emul-boot -boot-load-size 4 -boot-info-table /file/3
