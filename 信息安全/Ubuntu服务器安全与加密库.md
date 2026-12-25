# Ubuntu 服务器安全与加密库
# ntroduction to security 安全介绍 

Security should always be considered when installing, deploying, and using any  type of computer system. Although a fresh installation of Ubuntu is  relatively safe for immediate use on the Internet, it is important to  have a balanced understanding of your system’s security posture based on how it will be used after deployment.
在安装、部署和使用任何类型的计算机系统时，都应始终考虑安全性。虽然Ubuntu的新安装对于在互联网上立即使用是相对安全的，但重要的是要根据部署后将如何使用系统来平衡了解系统的安全状态。 

This chapter provides an overview of security-related topics as they pertain to Ubuntu Server Edition, and outlines simple measures you may use to  protect your server and network from any number of potential security  threats.
本章概述了与Ubuntu Server Edition相关的安全相关主题，并概述了您可以用来保护您的服务器和网络免受任何潜在安全威胁的简单措施。 

## About security at Ubuntu 关于Ubuntu的安全性 

- Further information about security at Ubuntu, have a look at [Ubuntu Security](https://ubuntu.com/security)
  有关Ubuntu安全性的更多信息，请查看Ubuntu安全性

- Information about known vulnerabilities:

  
  有关已知漏洞的信息： 

  - per CVE check out the [CVE overview](https://ubuntu.com/security/cves)
    查看CVE概述
  - per Package have a look at the [Ubuntu Security Notices](https://ubuntu.com/security/notices)
    查看Ubuntu安全声明

- Reporting a security issue, have a look at the [disclosure policy](https://ubuntu.com/security/disclosure-policy)
  报告安全问题，查看披露政策

------

# Introduction to crypto libraries 加密库简介 

The cryptographic library landscape is vast and complex, and there are many crypto libraries available on an Ubuntu system. What an application  developer decides to use can be governed by many aspects, such as:
加密库环境是巨大而复杂的，Ubuntu系统上有许多加密库。应用程序开发人员决定使用什么可以由许多方面来管理，例如： 

- Technical requirements 技术要求 
- Language bindings 语言绑定 
- License 许可证 
- Community 社区 
- Ease of use 易用性 
- General availability 正式公开注册 
- Upstream maintenance 上游维护 

Among the most popular and widely used libraries and frameworks, we have:
在最流行和最广泛使用的库和框架中，我们有： 

- OpenSSL
- GnuTLS
- NSS
- GnuPG
- gcrypt

Each one of these has its own implementation details, API, behavior, configuration file, and syntax.
其中每一个都有自己的实现细节、API、行为、配置文件和语法。 

This poses a challenge to system administrators who need to determine what  cryptographic algorithms are being used on the systems they deploy. How  does one ensure no legacy crypto is being used? Or that no keys below a  certain size are ever selected or created? And which types of X509  certificates are acceptable for connecting to remote servers?
这给系统管理员提出了一个挑战，他们需要确定在他们部署的系统上使用了什么加密算法。如何确保没有使用遗留加密？或者说，没有选择或创建低于一定大小的键？哪些类型的X509证书可用于连接远程服务器？ 

One has to check all of the crypto implementations installed on the system  and their configuration. To make things even more complicated, sometimes an application implements its own crypto, without using anything  external.
必须检查系统上安装的所有加密实现及其配置。为了使事情变得更加复杂，有时应用程序实现自己的加密，而不使用任何外部的东西。 

## How do we know which library an application is using? 我们如何知道应用程序正在使用哪个库？ 

Ultimately, the only reliable way to determine how an application uses cryptography is via its documentation or inspection of source code. But the code is  not always available, and sometimes the documentation lacks this  information. When the documentation isn’t clear or enough, there are  some other practical checks that can be made.
最终，确定应用程序如何使用加密的唯一可靠方法是通过其文档或对源代码的检查。但是代码并不总是可用的，有时文档中缺少这些信息。当文档不清楚或不够时，可以进行一些其他的实际检查。 

First, let’s take a look at how an application could use crypto.
首先，让我们来看看应用程序如何使用加密。 

### Dynamic linking 动态链接 

This is the most common way, and very easy to spot via package dependencies  and helper tools. This is discussed later in this page.
这是最常见的方式，并且很容易通过包依赖项和帮助工具发现。这将在本页后面讨论。 

### Static linking 静态链接 

This is harder, as there is no dependency information in the binary package, and this usually requires inspection of the source package to see Build Dependencies. An example is shown later in this page.
这比较困难，因为二进制包中没有依赖信息，这通常需要检查源包以查看构建依赖。本页稍后将显示一个示例。 

### Plugins 插件 

The main binary of an application can not depend directly on a crypto  library, but it could load dynamic plugins which do. Usually these would be packaged separately, and then we fall under the dynamic or static  linking cases above. Note that via such a plugin mechanism, an  application could depend on multiple external cryptographic libraries.
应用程序的主二进制文件不能直接依赖于加密库，但它可以加载动态插件。通常，这些链接会被单独打包，然后我们就属于上面的动态链接或静态链接的情况。注意，通过这样的插件机制，应用程序可以依赖于多个外部加密库。 

### Execution of external binary 执行外部二进制 

The application could just plain call external binaries at runtime for its cryptographic operations, like calling out to `openssl` or `gnupg` to encrypt/decrypt data. This will hopefully be expressed in the  dependencies of the package. If it’s not, then it’s a bug that should be reported.
应用程序可以在运行时简单地调用外部二进制文件进行加密操作，比如调用 `openssl` 或 `gnupg` 来加密/解密数据。这将有望在包的依赖项中表达出来。如果不是，那么这是一个应该报告的bug。

### Indirect usage 使用状况间接 

The application could be using a third party library or executable which in turn could fall into any of the above categories.
应用程序可能使用第三方库或可执行文件，而这些库或可执行文件又可能属于上述任何类别。 

## Identify the crypto libraries used by an application 识别应用程序使用的加密库 

Here are some tips that can help identifying the crypto libraries used by an application that is installed on an Ubuntu system:
以下是一些提示，可以帮助识别安装在Ubuntu系统上的应用程序所使用的加密库： 

### Documentation 文件 

Read the application documentation. It might have crypto options directly in its own configuration files, or point at specific crypto configuration  files installed on the system. This may also clarify if the application  even uses external crypto libraries, or if it has its own  implementation.
阅读应用文档。它可能在自己的配置文件中直接包含加密选项，或者指向系统上安装的特定加密配置文件。这也可以澄清应用程序是否使用外部加密库，或者它是否有自己的实现。 

### Package dependencies 包依赖项 

The package dependencies are a good way to check what is needed at runtime by the application.
包依赖项是检查应用程序在运行时需要什么的好方法。 

To find out the package that owns a file, use `dpkg -S`. For example:
要找出拥有文件的包，请使用 `dpkg -S` 。举例来说：

```console
$ dpkg -S /usr/bin/lynx
lynx: /usr/bin/lynx
```

Then, with the package name in hand, check its dependencies. It’s best to also look for `Recommends`, as they are installed by default. Continuing with the example from before, we have:
然后，用包名检查它的依赖项。最好也查找 `Recommends` ，因为它们是默认安装的。继续前面的例子，我们有：

```console
$ dpkg -s lynx | grep -E "^(Depends|Recommends)"
Depends: libbsd0 (>= 0.0), libbz2-1.0, libc6 (>= 2.34), libgnutls30 (>= 3.7.0), libidn2-0 (>= 2.0.0), libncursesw6 (>= 6), libtinfo6 (>= 6), zlib1g (>= 1:1.1.4), lynx-common
Recommends: mime-support
```

Here we see that `lynx` links with `libgnutls30`, which answers our question: `lynx` uses the GnuTLS library for its cryptography operations.
在这里，我们看到 `lynx` 链接到 `libgnutls30` ，这回答了我们的问题： `lynx` 使用GnuTLS库进行加密操作。

### Dynamic linking, plugins 动态链接、插件 

The dynamic libraries that are needed by an application should always be  correctly identified in the list of dependencies of the application  package. When that is not the case, or if you need to identify what is  needed by some plugin that is not part of the package, you can use some  system tools to help identify the dependencies.
应用程序所需的动态库应始终在应用程序包的依赖项列表中正确标识。如果情况并非如此，或者如果您需要确定某些插件所需的内容不属于软件包的一部分，则可以使用一些系统工具来帮助确定依赖项。 

A very helpful tool that is installed in all Ubuntu systems is `ldd`. It will list all the dynamic libraries that are needed by the given  binary, including dependencies of dependencies, i.e. it’s recursive.  Going back to the `lynx` example:
一个非常有用的工具，安装在所有Ubuntu系统是 `ldd` 。它将列出给定二进制文件所需的所有动态库，包括依赖项的依赖项，即它是递归的。回到 `lynx` 的例子：

```console
$ ldd /usr/bin/lynx
    linux-vdso.so.1 (0x00007ffffd2df000)
    libz.so.1 => /lib/x86_64-linux-gnu/libz.so.1 (0x00007feb69d77000)
    libbz2.so.1.0 => /lib/x86_64-linux-gnu/libbz2.so.1.0 (0x00007feb69d64000)
    libidn2.so.0 => /lib/x86_64-linux-gnu/libidn2.so.0 (0x00007feb69d43000)
    libncursesw.so.6 => /lib/x86_64-linux-gnu/libncursesw.so.6 (0x00007feb69d07000)
    libtinfo.so.6 => /lib/x86_64-linux-gnu/libtinfo.so.6 (0x00007feb69cd5000)
    libgnutls.so.30 => /lib/x86_64-linux-gnu/libgnutls.so.30 (0x00007feb69aea000)
    libbsd.so.0 => /lib/x86_64-linux-gnu/libbsd.so.0 (0x00007feb69ad0000)
    libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6 (0x00007feb698a8000)
    libunistring.so.2 => /lib/x86_64-linux-gnu/libunistring.so.2 (0x00007feb696fe000)
    libp11-kit.so.0 => /lib/x86_64-linux-gnu/libp11-kit.so.0 (0x00007feb695c3000)
    libtasn1.so.6 => /lib/x86_64-linux-gnu/libtasn1.so.6 (0x00007feb695ab000)
    libnettle.so.8 => /lib/x86_64-linux-gnu/libnettle.so.8 (0x00007feb69565000)
    libhogweed.so.6 => /lib/x86_64-linux-gnu/libhogweed.so.6 (0x00007feb6951b000)
    libgmp.so.10 => /lib/x86_64-linux-gnu/libgmp.so.10 (0x00007feb69499000)
    /lib64/ld-linux-x86-64.so.2 (0x00007feb69fe6000)
    libmd.so.0 => /lib/x86_64-linux-gnu/libmd.so.0 (0x00007feb6948c000)
    libffi.so.8 => /lib/x86_64-linux-gnu/libffi.so.8 (0x00007feb6947f000)
```

We again see the GnuTLS library (via `libgnutls.so.30`) in the list, and can reach the same conclusion.
我们再次在列表中看到GnuTLS库（通过 `libgnutls.so.30` ），并且可以得出相同的结论。

Another way to check for such dependencies, but without the recursion, is via `objdump`. This may need to be installed via the `binutils` package, as it’s not mandatory.
另一种检查这种依赖关系的方法，但没有递归，是通过 `objdump` 。这可能需要通过 `binutils` 包安装，因为它不是强制性的。

The way to use it is to grep for the `NEEDED` string:
使用它的方法是grep获取 `NEEDED` 字符串：

```console
$ objdump -x /usr/bin/lynx|grep NEEDED
  NEEDED               libz.so.1
  NEEDED               libbz2.so.1.0
  NEEDED               libidn2.so.0
  NEEDED               libncursesw.so.6
  NEEDED               libtinfo.so.6
  NEEDED               libgnutls.so.30
  NEEDED               libbsd.so.0
  NEEDED               libc.so.6
```

Finally, if you want to see the dependency *tree*, you can use `lddtree` from the `pax-utils` package:
最后，如果你想查看依赖树，你可以使用 `pax-utils` 包中的 `lddtree` ：

```console
$ lddtree /usr/bin/lynx
lynx => /usr/bin/lynx (interpreter => /lib64/ld-linux-x86-64.so.2)
    libz.so.1 => /lib/x86_64-linux-gnu/libz.so.1
    libbz2.so.1.0 => /lib/x86_64-linux-gnu/libbz2.so.1.0
    libidn2.so.0 => /lib/x86_64-linux-gnu/libidn2.so.0
        libunistring.so.2 => /lib/x86_64-linux-gnu/libunistring.so.2
    libncursesw.so.6 => /lib/x86_64-linux-gnu/libncursesw.so.6
    libtinfo.so.6 => /lib/x86_64-linux-gnu/libtinfo.so.6
    libgnutls.so.30 => /lib/x86_64-linux-gnu/libgnutls.so.30
        libp11-kit.so.0 => /lib/x86_64-linux-gnu/libp11-kit.so.0
            libffi.so.8 => /lib/x86_64-linux-gnu/libffi.so.8
        libtasn1.so.6 => /lib/x86_64-linux-gnu/libtasn1.so.6
        libnettle.so.8 => /lib/x86_64-linux-gnu/libnettle.so.8
        libhogweed.so.6 => /lib/x86_64-linux-gnu/libhogweed.so.6
        libgmp.so.10 => /lib/x86_64-linux-gnu/libgmp.so.10
        ld-linux-x86-64.so.2 => /lib64/ld-linux-x86-64.so.2
    libbsd.so.0 => /lib/x86_64-linux-gnu/libbsd.so.0
        libmd.so.0 => /lib/x86_64-linux-gnu/libmd.so.0
    libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6
```

### Static linking 静态链接 

Identifying which libraries were used in a static build is a bit more involved.  There are two ways, and they are complementary most of the time:
识别在静态构建中使用了哪些库要复杂一些。有两种方法，它们在大多数情况下是互补的： 

- look for the `Built-Using` header in the binary package
  在二进制包中查找 `Built-Using` 头文件
- inspect the `Build-Depends` header in the source package
  检查源程序包中的 `Build-Depends` 头文件

For example, let’s try to discover which crypto libraries, if any, the `rclone` tool uses. First, let’s try the packaging dependencies:
例如，让我们尝试发现 `rclone` 工具使用哪些加密库（如果有的话）。首先，让我们尝试打包依赖项：

```console
$ dpkg -s rclone | grep -E "^(Depends|Recommends)"
Depends: libc6 (>= 2.34)
```

Uh, that’s a short list. But `rclone` definitely supports encryption, so what is going on? Turns out this is a tool written in the Go language, and that uses static linking of  libraries. So let’s try to inspect the package data more carefully, and  this time look for the `Built-Using` header:
呃，名单很短。但是 `rclone` 肯定支持加密，那么这是怎么回事呢？原来这是一个用Go语言编写的工具，它使用库的静态链接。因此，让我们尝试更仔细地检查包数据，这一次寻找 `Built-Using` 头：

```console
$ dpkg -s rclone | grep Built-Using
Built-Using: go-md2man-v2 (= 2.0.1+ds1-1), golang-1.18 (= 1.18-1ubuntu1), golang-bazil-fuse (= 0.0~git20160811.0.371fbbd-3), ...
```

Ok, this time we have a lot of information (truncated above for brevity,  since it’s all in one very long line). If we look at the full output  carefully, we can see that `rclone` was built statically using the `golang-go.crypto` package, and documentation about that package and its crypto implementations is what we should look for.
好了，这次我们有了很多信息（为了简洁，上面的信息被截断了，因为它们都在一个很长的行中）。如果我们仔细查看完整的输出，我们可以看到 `rclone` 是使用 `golang-go.crypto` 包静态构建的，我们应该寻找有关该包及其加密实现的文档。

If the `Built-Using` header was not there, or didn’t yield any clues, we could try one more  step and look for the build dependencies. These can be found in the `debian/control` file of the source package. In the case of `rclone` for Ubuntu Jammy, that can be seen at [control « debian - ubuntu/+source/rclone - [no description\]](https://git.launchpad.net/ubuntu/+source/rclone/tree/debian/control?h=ubuntu/jammy-devel#n7), and a quick look at the `Build-Depends` list shows us the `golang-golang-x-crypto-dev` build dependency, whose source package is `golang-go.crypto` as expected:
如果 `Built-Using` 头文件不在那里，或者没有产生任何线索，我们可以再尝试一步，寻找构建依赖项。这些可以在源程序包的 `debian/control` 文件中找到。在Ubuntu Jammy的 `rclone` 的情况下，可以在控制« debian - ubuntu/+source/rclone - [无描述]中看到，快速查看 `Build-Depends` 列表向我们展示了 `golang-golang-x-crypto-dev` 构建依赖项，其源代码包如预期的那样是 `golang-go.crypto` ：

```console
$ apt-cache show golang-golang-x-crypto-dev | grep ^Source:
Source: golang-go.crypto
```

> **NOTE 注意**
>  If there is no `Source:` line, then it means the name of the source package is the same as the binary package that was queried.
>  如果没有 `Source:` 行，则表示源程序包的名称与查询的二进制程序包相同。

## What’s next? 接下来呢？ 

Now that you have uncovered which library your application is using, the  following guides will help you to understand the associated  configuration files and what options you have available (including some  handy examples!).
现在你已经了解了你的应用程序正在使用哪个库，下面的指南将帮助你理解相关的配置文件以及你有哪些可用的选项（包括一些方便的例子！）。 

- [OpenSSL guide OpenSSL指南](https://ubuntu.com/server/docs/openssl)
- [GnuTLS guide GnuTLS指南](https://ubuntu.com/server/docs/gnutls)
- [Troubleshooting TLS/SSL TLS/SSL故障排除](https://ubuntu.com/server/docs/troubleshooting-tls-ssl)

------

# Certificates 证书 

One of the most common forms of cryptography today is *public-key* cryptography. Public-key cryptography utilizes a *public key* and a *private key*. The system works by encrypting information using the public key. The  information can then only be decrypted using the private key.
当今最常见的加密形式之一是公钥加密。公钥加密使用公钥和私钥。该系统通过使用公钥加密信息来工作。然后，只能使用私钥对信息进行解密。

A common use for public-key cryptography is encrypting application  traffic using a Secure Socket Layer (SSL) or Transport Layer Security  (TLS) connection. One example: configuring Apache to provide *HTTPS*, the HTTP protocol over SSL/TLS. This allows a way to encrypt traffic using a protocol that does not itself provide encryption.
公钥加密的一个常见用途是使用安全套接字层（SSL）或传输层安全性（TLS）连接对应用程序通信进行加密。一个例子：配置Apache以提供HTTPS，即SSL/TLS上的HTTP协议。这允许使用本身不提供加密的协议来加密流量。

A *certificate* is a method used to distribute a *public key* and other information about a server and the organization who is responsible for it. Certificates can be digitally signed by a *Certification Authority*, or CA. A CA is a trusted third party that has confirmed that the information contained in the certificate is accurate.
证书是一种用于分发公钥以及有关服务器和负责该服务器的组织的其他信息的方法。证书可以由证书颁发机构（CA）进行数字签名。CA是一个受信任的第三方，它已确认证书中包含的信息是准确的。

## Types of Certificates 类型的证书 

To set up a secure server using public-key cryptography, in most cases,  you send your certificate request (including your public key), proof of  your company’s identity, and payment to a CA. The CA verifies the  certificate request and your identity, and then sends back a certificate for your secure server. Alternatively, you can create your own *self-signed* certificate.
要使用公钥加密设置安全服务器，在大多数情况下，您需要向CA发送证书请求（包括公钥）、公司身份证明和付款。CA验证证书请求和您的身份，然后为您的安全服务器发回证书。或者，您可以创建自己的自签名证书。

> **Note 注意**
>
> Note that self-signed certificates should not be used in most production environments.
> 请注意，在大多数生产环境中不应使用自签名证书。 

Continuing the HTTPS example, a CA-signed certificate provides two important  capabilities that a self-signed certificate does not:
继续HTTPS示例，CA签名的证书提供了自签名证书所不具备的两个重要功能： 

- Browsers (usually) automatically recognize the CA signature and allow a secure connection to be made without prompting the user.
  浏览器（通常）自动识别CA签名，并允许在不提示用户的情况下进行安全连接。 
- When a CA issues a signed certificate, it is guaranteeing the identity of  the organization that is providing the web pages to the browser.
  当CA颁发签名证书时，它保证向浏览器提供网页的组织的身份。 

Most of the software supporting SSL/TLS have a list of CAs whose  certificates they automatically accept. If a browser encounters a  certificate whose authorizing CA is not in the list, the browser asks  the user to either accept or decline the connection. Also, other  applications may generate an error message when using a self-signed  certificate.
大多数支持SSL/TLS的软件都有一个自动接受其证书的CA列表。如果浏览器遇到其授权CA不在列表中的证书，浏览器将要求用户接受或拒绝连接。此外，其他应用程序在使用自签名证书时可能会生成错误消息。 

The process of getting a certificate from a CA is fairly easy. A quick overview is as follows:
从CA获得证书的过程相当简单。简要概述如下： 

1. Create a private and public encryption key pair.
   创建私有和公共加密密钥对。 

2. Create a certificate signing request based on the public key. The certificate  request contains information about your server and the company hosting  it.
   根据公钥创建证书签名请求。证书请求包含有关服务器及其托管公司的信息。 

3. Send the certificate request, along with documents proving your identity, to a CA. We cannot tell you which certificate authority to choose. Your  decision may be based on your past experiences, or on the experiences of your friends or colleagues, or purely on monetary factors.
   将证书请求连同证明您身份的文档沿着发送给CA。我们无法告诉您选择哪个证书颁发机构。你的决定可能是基于你过去的经验，或者你的朋友或同事的经验，或者纯粹是基于金钱因素。 

   Once you have decided upon a CA, you need to follow the instructions they provide on how to obtain a certificate from them.
   一旦你决定了一个CA，你需要遵循他们提供的关于如何从他们那里获得证书的说明。 

4. When the CA is satisfied that you are indeed who you claim to be, they send you a digital certificate.
   当CA确信您确实是您所声称的人时，他们会向您发送数字证书。 

5. Install this certificate on your secure server, and configure the appropriate applications to use the certificate.
   在安全服务器上安装此证书，并配置相应的应用程序以使用此证书。 

## Generating a Certificate Signing Request (CSR) 生成证书签名请求（CSR） 

Whether you are getting a certificate from a CA or generating your own  self-signed certificate, the first step is to generate a key.
无论您是从CA获取证书还是生成自己的自签名证书，第一步都是生成密钥。 

If the certificate will be used by service daemons, such as Apache,  Postfix, Dovecot, etc., a key without a passphrase is often appropriate. Not having a passphrase allows the services to start without manual  intervention, usually the preferred way to start a daemon.
如果证书将由服务守护进程（如Apache、Postfix、Dovecot等）使用，没有密码短语的密钥通常是合适的。没有密码允许服务在没有手动干预的情况下启动，这通常是启动守护程序的首选方式。 

This section will cover generating a key with a passphrase, and one without. The non-passphrase key will then be used to generate a certificate that can be used with various service daemons.
本节将介绍如何生成一个带密码短语的密钥和一个不带密码短语的密钥。然后将使用非密码密钥生成可用于各种服务守护进程的证书。 

> **Warning 警告**
>
> Running your secure service without a passphrase is convenient because you will not need to enter the passphrase every time you start your secure  service. But it is insecure and a compromise of the key means a  compromise of the server as well.
> 在没有密码的情况下运行安全服务非常方便，因为您不需要在每次启动安全服务时都输入密码。但它是不安全的，密钥的泄露也意味着服务器的泄露。 

To generate the *keys* for the Certificate Signing Request (CSR) run the following command from a terminal prompt:
要为证书签名请求（CSR）生成密钥，请在终端提示符下运行以下命令：

```
openssl genrsa -des3 -out server.key 2048

Generating RSA private key, 2048 bit long modulus
..........................++++++
.......++++++
e is 65537 (0x10001)
Enter pass phrase for server.key:
```

You can now enter your passphrase. For best security, it should at least  contain eight characters. The minimum length when specifying `-des3` is four characters. As a best practice it should include numbers and/or punctuation and not be a word in a dictionary. Also remember that your  passphrase is case-sensitive.
您现在可以输入您的密码。为了达到最佳安全性，它至少应该包含八个字符。指定 `-des3` 时的最小长度为四个字符。作为最佳实践，它应该包括数字和/或标点符号，而不是字典中的单词。还请记住，您的密码是区分大小写的。

Re-type the passphrase to verify. Once you have re-typed it correctly, the server key is generated and stored in the `server.key` file.
重新键入密码以进行验证。一旦您正确地重新键入它，服务器密钥将生成并存储在 `server.key` 文件中。

Now create the insecure key, the one without a passphrase, and shuffle the key names:
现在创建一个不安全的密钥，一个没有密码的密钥，然后打乱密钥名： 

```
openssl rsa -in server.key -out server.key.insecure
mv server.key server.key.secure
mv server.key.insecure server.key
```

The insecure key is now named `server.key`, and you can use this file to generate the CSR without passphrase.
不安全密钥现在命名为 `server.key` ，您可以使用此文件生成不带密码的CSR。

To create the CSR, run the following command at a terminal prompt:
要创建CSR，请在终端提示符下运行以下命令： 

```
openssl req -new -key server.key -out server.csr
```

It will prompt you enter the passphrase. If you enter the correct  passphrase, it will prompt you to enter Company Name, Site Name, Email  Id, etc. Once you enter all these details, your CSR will be created and  it will be stored in the `server.csr` file.
它会提示您输入密码。如果您输入了正确的密码，它将提示您输入公司名称、站点名称、电子邮件ID等。一旦您输入了所有这些详细信息，您的CSR将被创建并存储在 `server.csr` 文件中。

You can now submit this CSR file to a CA for processing. The CA will use  this CSR file and issue the certificate. On the other hand, you can  create self-signed certificate using this CSR.
您现在可以将此CSR文件提交给CA进行处理。CA将使用此CSR文件并颁发证书。另一方面，您可以使用此CSR创建自签名证书。 

## Creating a Self-Signed Certificate 创建自签名证书 

To create the self-signed certificate, run the following command at a terminal prompt:
要创建自签名证书，请在终端提示符下运行以下命令： 

```
openssl x509 -req -days 365 -in server.csr -signkey server.key -out server.crt
```

The above command will prompt you to enter the passphrase. Once you enter  the correct passphrase, your certificate will be created and it will be  stored in the `server.crt` file.
上面的命令将提示您输入密码。输入正确的密码后，将创建证书并将其存储在 `server.crt` 文件中。

> **Warning 警告**
>
> If your secure server is to be used in a production environment, you  probably need a CA-signed certificate. It is not recommended to use  self-signed certificate.
> 如果您的安全服务器要在生产环境中使用，您可能需要CA签名的证书。不建议使用自签名证书。 

## Installing the Certificate 安装证书 

You can install the key file `server.key` and certificate file `server.crt`, or the certificate file issued by your CA, by running following commands at a terminal prompt:
您可以在终端提示符下运行以下命令，安装密钥文件 `server.key` 和证书文件 `server.crt` ，或者安装您的CA颁发的证书文件：

```
sudo cp server.crt /etc/ssl/certs
sudo cp server.key /etc/ssl/private
```

Now simply configure any applications, with the ability to use public-key cryptography, to use the *certificate* and *key* files. For example, Apache can provide HTTPS, Dovecot can provide IMAPS and POP3S, etc.
现在，只需配置任何能够使用公钥加密的应用程序，即可使用证书和密钥文件。例如，Apache可以提供HTTPS，Dovecot可以提供IMAPS和POP 3S等。

## Certification Authority 证书颁发机构 

If the services on your network require more than a few self-signed  certificates it may be worth the additional effort to setup your own  internal Certification Authority (CA). Using certificates signed by your own CA, allows the various services using the certificates to easily  trust other services using certificates issued from the same CA.
如果您网络上的服务需要多个自签名证书，则可能值得额外设置您自己的内部证书颁发机构（CA）。使用由您自己的CA签名的证书，允许使用证书的各种服务轻松信任使用从同一CA颁发的证书的其他服务。 

First, create the directories to hold the CA certificate and related files:
首先，创建保存CA证书和相关文件的目录： 

```
sudo mkdir /etc/ssl/CA
sudo mkdir /etc/ssl/newcerts
```

The CA needs a few additional files to operate, one to keep track of the  last serial number used by the CA, each certificate must have a unique  serial number, and another file to record which certificates have been  issued:
CA需要一些额外的文件来进行操作，一个文件用于跟踪CA使用的最后一个序列号，每个证书必须具有唯一的序列号，另一个文件用于记录已颁发的证书： 

```
sudo sh -c "echo '01' > /etc/ssl/CA/serial"
sudo touch /etc/ssl/CA/index.txt
```

The third file is a CA configuration file. Though not strictly necessary,  it is very convenient when issuing multiple certificates. Edit `/etc/ssl/openssl.cnf`, and in the *[ CA_default ]* change:
第三个文件是CA配置文件。虽然不是严格必要的，但在颁发多个证书时非常方便。编辑 `/etc/ssl/openssl.cnf` ，并在[ CA_default ]中更改：

```
dir             = /etc/ssl              # Where everything is kept
database        = $dir/CA/index.txt     # database index file.
certificate     = $dir/certs/cacert.pem # The CA certificate
serial          = $dir/CA/serial        # The current serial number
private_key     = $dir/private/cakey.pem# The private key
```

Next, create the self-signed root certificate:
接下来，创建自签名根证书： 

```
openssl req -new -x509 -extensions v3_ca -keyout cakey.pem -out cacert.pem -days 3650
```

You will then be asked to enter the details about the certificate.
然后，系统将要求您输入有关证书的详细信息。 

Now install the root certificate and key:
现在安装根证书和密钥： 

```
sudo mv cakey.pem /etc/ssl/private/
sudo mv cacert.pem /etc/ssl/certs/
```

You are now ready to start signing certificates. The first item needed is a Certificate Signing Request (CSR), see [Generating a Certificate Signing Request (CSR)](https://ubuntu.com/server/docs/certificates#generating-a-csr) for details. Once you have a CSR, enter the following to generate a certificate signed by the CA:
您现在可以开始签署证书了。第一个需要的项目是证书签名请求（CSR），请参阅生成证书签名请求（CSR）了解详细信息。有了CSR后，输入以下内容以生成由CA签名的证书：

```
sudo openssl ca -in server.csr -config /etc/ssl/openssl.cnf
```

After entering the password for the CA key, you will be prompted to sign the  certificate, and again to commit the new certificate. You should then  see a somewhat large amount of output related to the certificate  creation.
输入CA密钥的密码后，系统将提示您签署证书，然后再次提交新证书。然后，您应该看到与证书创建相关的大量输出。 

There should now be a new file, `/etc/ssl/newcerts/01.pem`, containing the same output. Copy and paste everything beginning with the line: *-----BEGIN CERTIFICATE-----* and continuing through the line: *----END CERTIFICATE-----* lines to a file named after the hostname of the server where the certificate will be installed. For example `mail.example.com.crt`, is a nice descriptive name.
现在应该有一个新文件 `/etc/ssl/newcerts/01.pem` ，包含相同的输出。将以-BEGIN CERTIFICATE-行开始并一直到-END CERTIFICATE-行的所有内容复制并粘贴到一个以将安装证书的服务器的主机名命名的文件中。例如， `mail.example.com.crt` 是一个很好的描述性名称。

Subsequent certificates will be named `02.pem`, `03.pem`, etc.
后续证书将命名为 `02.pem` 、 `03.pem` 等。

> **Note 注意**
>
> Replace *mail.example.com.crt* with your own descriptive name.
> 将mail.example.com.crt替换为您自己的描述性名称。

Finally, copy the new certificate to the host that needs it, and configure the  appropriate applications to use it. The default location to install  certificates is `/etc/ssl/certs`. This enables multiple services to use the same certificate without overly complicated file permissions.
最后，将新证书复制到需要它的主机，并配置相应的应用程序来使用它。安装证书的默认位置是 `/etc/ssl/certs` 。这使得多个服务可以使用同一个证书，而无需过于复杂的文件权限。

For applications that can be configured to use a CA certificate, you should also copy the `/etc/ssl/certs/cacert.pem` file to the `/etc/ssl/certs/` directory on each server.
对于可以配置为使用CA证书的应用程序，还应将 `/etc/ssl/certs/cacert.pem` 文件复制到每台服务器上的 `/etc/ssl/certs/` 目录。

## References 引用 

- The Wikipedia [HTTPS](http://en.wikipedia.org/wiki/HTTPS) page has more information regarding HTTPS.
  Wikipedia HTTPS页面有关于HTTPS的更多信息。
- For more information on *OpenSSL* see the [OpenSSL Home Page](https://www.openssl.org/).
  有关OpenSSL的更多信息，请参阅OpenSSL主页。
- Also, O’Reilly’s [Network Security with OpenSSL](http://oreilly.com/catalog/9780596002701/) is a good in-depth reference.
  O'Reilly的Network Security with OpenSSL也是一个很好的深入参考。

------

# OpenSSL

OpenSSL is probably the most well known cryptographic library, used by thousands of projects and applications.
OpenSSL可能是最知名的加密库，被数千个项目和应用程序使用。 

The OpenSSL configuration file is located at `/etc/ssl/openssl.cnf` and is used both by the library itself and the command-line tools  included in the package. It is simple in structure, but quite complex in the details, and it won’t be fully covered here. In particular, we will only cover the settings that control which cryptographic algorithms  will be allowed by default.
OpenSSL配置文件位于 `/etc/ssl/openssl.cnf` ，由库本身和包中包含的命令行工具使用。它的结构很简单，但细节却相当复杂，这里就不一一介绍了。特别是，我们将只讨论控制默认情况下允许哪些加密算法的设置。

## Structure of the config file 配置文件的结构 

The OpenSSL configuration file is very similar to a standard INI file. It  starts with a nameless default section, not inside any `[section]` block, and after that we have the traditional `[section-name]` followed by the `key = value` lines. The [SSL config manpage](https://manpages.ubuntu.com/manpages/jammy/en/man5/config.5ssl.html) has all the details.
OpenSSL配置文件与标准INI文件非常相似。它以一个无名的默认节开始，不在任何 `[section]` 块内，之后是传统的 `[section-name]` ，后面跟着 `key = value` 行。SSL配置手册页有所有的细节。

This is what it looks like:
它看起来是这样的： 

```INI
openssl_conf = <name-of-conf-section>

[name-of-conf-section]
ssl_conf = <name-of-ssl-section>

[name-of-ssl-section]
server = <name of section>
client = <name of section>
system_default = <name of section>
```

See how it’s like a chain, where a key (`openssl_conf`) points at the name of a section, and that section has a key that points to another section, and so on.
看看它是如何像一个链，其中一个键（ `openssl_conf` ）指向一个节的名称，而该节有一个键指向另一个节，等等。

To adjust the algorithms and ciphers used in a SSL/TLS connection, we are  interested in the “SSL Configuration” section of the library, where we  can define the behavior of server, client, and the library defaults.
要调整SSL/TLS连接中使用的算法和密码，我们对库的"SSL配置"部分感兴趣，在那里我们可以定义服务器、客户端和库默认值的行为。 

For example, in an Ubuntu Jammy installation, we have (omitting unrelated entries for brevity):
例如，在Ubuntu Jammy安装中，我们有（为简洁起见，省略不相关的条目）： 

```INI
openssl_conf = openssl_init

[openssl_init]
ssl_conf = ssl_sect

[ssl_sect]
system_default = system_default_sect

[system_default_sect]
CipherString = DEFAULT:@SECLEVEL=2
```

This gives us our first information about the default set of ciphers and algorithms used by OpenSSL in an Ubuntu installation: `DEFAULT:@SECLEVEL=2`. What that means is detailed inside the [SSL_CTX_set_security_level(3) manpage](https://manpages.ubuntu.com/manpages/jammy/en/man3/SSL_CTX_set_security_level.3ssl.html).
这为我们提供了有关OpenSSL在Ubuntu安装中使用的默认密码和算法集的第一个信息： `DEFAULT:@SECLEVEL=2` 。SSL_CTX_set_security_level（3）手册页中详细介绍了这意味着什么。

> **Note**: 注意：
>  In Ubuntu Jammy, TLS versions below 1.2 are **disabled** in OpenSSL’s `SECLEVEL=2` due to [this patch](https://git.launchpad.net/ubuntu/+source/openssl/tree/debian/patches/tls1.2-min-seclevel2.patch?h=ubuntu/jammy-devel).
>  在Ubuntu Jammy中，由于此补丁，OpenSSL的 `SECLEVEL=2` 中禁用了1.2以下的TLS版本。

That default is also set at package building time, and in the case of Ubuntu, it’s [set to `SECLEVEL=2`](https://git.launchpad.net/ubuntu/+source/openssl/tree/debian/rules?h=ubuntu/jammy-devel#n15).
这个默认值也是在包构建时设置的，在Ubuntu的情况下，它被设置为 `SECLEVEL=2` 。

The list of allowed ciphers in a security level can be obtained with the [`openssl ciphers`](https://www.openssl.org/docs/man3.0/man1/openssl-ciphers.html) command (output truncated for brevity):
可以使用 `openssl ciphers` 命令获得安全级别中允许的密码列表（为简洁起见，输出被截断）：

```console
$ openssl ciphers -s -v DEFAULT:@SECLEVEL=2
TLS_AES_256_GCM_SHA384         TLSv1.3 Kx=any      Au=any   Enc=AESGCM(256)            Mac=AEAD
TLS_CHACHA20_POLY1305_SHA256   TLSv1.3 Kx=any      Au=any   Enc=CHACHA20/POLY1305(256) Mac=AEAD
TLS_AES_128_GCM_SHA256         TLSv1.3 Kx=any      Au=any   Enc=AESGCM(128)            Mac=AEAD
ECDHE-ECDSA-AES256-GCM-SHA384  TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AESGCM(256)            Mac=AEAD
(...)
```

> **Note**: 注意：
>  The `openssl ciphers` command will output even ciphers that are not allowed, unless the `-s` switch is given. That option tells the command to list only **supported** ciphers.
>  `openssl ciphers` 命令将输出不允许的密码，除非指定了 `-s` 开关。该选项告诉命令仅列出支持的密码。

All the options that can be set in the `system_default_sect` section are detailed in the [SSL_CONF_cmd manpage](https://manpages.ubuntu.com/manpages/jammy/en/man3/SSL_CONF_cmd.3ssl.html#supported configuration file commands).
SSL_CONF_cmd手册页中详细介绍了可以在 `system_default_sect` 部分中设置的所有选项。

## Cipher strings, cipher suites, cipher lists 密码串密码组密码列表 

Encrypting data (or signing it) is not a one step process. The whole  transformation applied to the source data (until it is in its encrypted  form) has several stages, and each stage typically uses a different  cryptographic algorithm. The combination of these algorithms is called a cipher suite.
加密数据（或签名）不是一个一步到位的过程。应用于源数据的整个转换（直到它处于加密形式）有几个阶段，每个阶段通常使用不同的加密算法。这些算法的组合称为密码套件。 

Similar to GnuTLS, OpenSSL also uses the concept of cipher strings to group  several algorithms and cipher suites together. The full list of cipher  strings is shown in the [`openssl ciphers`](https://www.openssl.org/docs/man3.0/man1/openssl-ciphers.html) manpage.
与GnuTLS类似，OpenSSL也使用密码字符串的概念来将几种算法和密码套件组合在一起。密码字符串的完整列表显示在 `openssl ciphers` 手册页中。

OpenSSL distinguishes the ciphers used with TLSv1.3, and those used with TLSv1.2 and older. Specifically for the `openssl ciphers` command, we have:
OpenSSL区分了TLSv1.3使用的密码和TLSv1.2及更早版本使用的密码。对于 `openssl ciphers` 命令，我们有：

- `-ciphersuites`: used for the TLSv1.3 ciphersuites. So far, there are only five listed in the [upstream documentation](https://www.openssl.org/docs/man3.0/man1/openssl-ciphers.html#TLS-v1.3-cipher-suites), and the defaults are:
   `-ciphersuites` ：用于TLSv1.3密码套件。到目前为止，上游文档中只列出了五个，默认值为：

  TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256:TLS_AES_128_GCM_SHA256
  TLS_AES_256_GCM_SHA384：TLS_CHACHA20_POLY1305_SHA256：TLS_AES_128_GCM_SHA256 

- *cipherlist*: this is a plain argument in the command line of the `openssl ciphers` command, without a specific parameter, and is expected to be a list of  cipher strings used in TLSv1.2 and lower. The default in Ubuntu Jammy  22.04 LTS is `DEFAULT:@SECLEVEL=2`.
  密码列表：这是 `openssl ciphers` 命令的命令行中的一个普通参数，没有特定的参数，预计是TLSv1.2和更低版本中使用的密码字符串列表。Ubuntu Jammy 22.04 LTS中的默认值是 `DEFAULT:@SECLEVEL=2` 。

These defaults are built-in in the library, and can be set in `/etc/ssl/openssl.cnf` via the corresponding configuration keys `CipherString` for TLSv1.2 and older, and `CipherSuites` for TLSv1.3. For example:
这些默认值内置在库中，可以在 `/etc/ssl/openssl.cnf` 中通过相应的配置键 `CipherString` （对于TLSv1.2和更早版本）和 `CipherSuites` （对于TLSv1.3）进行设置。举例来说：

```INI
[system_default_sect]
CipherString = DEFAULT:@SECLEVEL=2
CipherSuites = TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256
```

In the end, without other constraints, the library will merge both lists  into one set of supported crypto algorithms. If the crypto negotiation  in a connection settles on TLSv1.3, then the list of *CipherSuites* is considered. If it’s TLSv1.2 or lower, then *CipherString* is used.
最后，在没有其他约束的情况下，库将把两个列表合并到一组支持的加密算法中。如果连接中的加密协商解决在TLSv1.3上，则考虑CipherSuite列表。如果是TLSv1.2或更低版本，则使用CipherString。

### `openssl ciphers` examples `openssl ciphers` 示例

This will list all supported/enabled ciphers, with defaults taken from the library and `/etc/ssl/openssl.cnf`. Since no other options were given, this will include TLSv1.3 ciphersuites and TLSv1.2 and older cipher strings:
这将列出所有支持/启用的密码，默认值来自库和 `/etc/ssl/openssl.cnf` 。由于没有给出其他选项，这将包括TLSv1.3密码套件和TLSv1.2及更旧的密码字符串：

```console
$ openssl ciphers -s -v
TLS_AES_256_GCM_SHA384         TLSv1.3 Kx=any      Au=any   Enc=AESGCM(256)            Mac=AEAD
TLS_CHACHA20_POLY1305_SHA256   TLSv1.3 Kx=any      Au=any   Enc=CHACHA20/POLY1305(256) Mac=AEAD
TLS_AES_128_GCM_SHA256         TLSv1.3 Kx=any      Au=any   Enc=AESGCM(128)            Mac=AEAD
ECDHE-ECDSA-AES256-GCM-SHA384  TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AESGCM(256)            Mac=AEAD
ECDHE-RSA-AES256-GCM-SHA384    TLSv1.2 Kx=ECDH     Au=RSA   Enc=AESGCM(256)            Mac=AEAD
DHE-RSA-AES256-GCM-SHA384      TLSv1.2 Kx=DH       Au=RSA   Enc=AESGCM(256)            Mac=AEAD
ECDHE-ECDSA-CHACHA20-POLY1305  TLSv1.2 Kx=ECDH     Au=ECDSA Enc=CHACHA20/POLY1305(256) Mac=AEAD
ECDHE-RSA-CHACHA20-POLY1305    TLSv1.2 Kx=ECDH     Au=RSA   Enc=CHACHA20/POLY1305(256) Mac=AEAD
DHE-RSA-CHACHA20-POLY1305      TLSv1.2 Kx=DH       Au=RSA   Enc=CHACHA20/POLY1305(256) Mac=AEAD
ECDHE-ECDSA-AES128-GCM-SHA256  TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AESGCM(128)            Mac=AEAD
ECDHE-RSA-AES128-GCM-SHA256    TLSv1.2 Kx=ECDH     Au=RSA   Enc=AESGCM(128)            Mac=AEAD
DHE-RSA-AES128-GCM-SHA256      TLSv1.2 Kx=DH       Au=RSA   Enc=AESGCM(128)            Mac=AEAD
ECDHE-ECDSA-AES256-SHA384      TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AES(256)               Mac=SHA384
ECDHE-RSA-AES256-SHA384        TLSv1.2 Kx=ECDH     Au=RSA   Enc=AES(256)               Mac=SHA384
DHE-RSA-AES256-SHA256          TLSv1.2 Kx=DH       Au=RSA   Enc=AES(256)               Mac=SHA256
ECDHE-ECDSA-AES128-SHA256      TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AES(128)               Mac=SHA256
ECDHE-RSA-AES128-SHA256        TLSv1.2 Kx=ECDH     Au=RSA   Enc=AES(128)               Mac=SHA256
DHE-RSA-AES128-SHA256          TLSv1.2 Kx=DH       Au=RSA   Enc=AES(128)               Mac=SHA256
ECDHE-ECDSA-AES256-SHA         TLSv1   Kx=ECDH     Au=ECDSA Enc=AES(256)               Mac=SHA1
ECDHE-RSA-AES256-SHA           TLSv1   Kx=ECDH     Au=RSA   Enc=AES(256)               Mac=SHA1
DHE-RSA-AES256-SHA             SSLv3   Kx=DH       Au=RSA   Enc=AES(256)               Mac=SHA1
ECDHE-ECDSA-AES128-SHA         TLSv1   Kx=ECDH     Au=ECDSA Enc=AES(128)               Mac=SHA1
ECDHE-RSA-AES128-SHA           TLSv1   Kx=ECDH     Au=RSA   Enc=AES(128)               Mac=SHA1
DHE-RSA-AES128-SHA             SSLv3   Kx=DH       Au=RSA   Enc=AES(128)               Mac=SHA1
AES256-GCM-SHA384              TLSv1.2 Kx=RSA      Au=RSA   Enc=AESGCM(256)            Mac=AEAD
AES128-GCM-SHA256              TLSv1.2 Kx=RSA      Au=RSA   Enc=AESGCM(128)            Mac=AEAD
AES256-SHA256                  TLSv1.2 Kx=RSA      Au=RSA   Enc=AES(256)               Mac=SHA256
AES128-SHA256                  TLSv1.2 Kx=RSA      Au=RSA   Enc=AES(128)               Mac=SHA256
AES256-SHA                     SSLv3   Kx=RSA      Au=RSA   Enc=AES(256)               Mac=SHA1
AES128-SHA                     SSLv3   Kx=RSA      Au=RSA   Enc=AES(128)               Mac=SHA1
```

Let’s filter this a bit, and just as an example, remove all AES128 ciphers and SHA1 hashes:
让我们过滤一下，作为一个例子，删除所有AES 128密码和SHA1哈希： 

```console
$ openssl ciphers -s -v 'DEFAULTS:-AES128:-SHA1'
TLS_AES_256_GCM_SHA384         TLSv1.3 Kx=any      Au=any   Enc=AESGCM(256)            Mac=AEAD
TLS_CHACHA20_POLY1305_SHA256   TLSv1.3 Kx=any      Au=any   Enc=CHACHA20/POLY1305(256) Mac=AEAD
TLS_AES_128_GCM_SHA256         TLSv1.3 Kx=any      Au=any   Enc=AESGCM(128)            Mac=AEAD
ECDHE-ECDSA-AES256-GCM-SHA384  TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AESGCM(256)            Mac=AEAD
ECDHE-RSA-AES256-GCM-SHA384    TLSv1.2 Kx=ECDH     Au=RSA   Enc=AESGCM(256)            Mac=AEAD
DHE-RSA-AES256-GCM-SHA384      TLSv1.2 Kx=DH       Au=RSA   Enc=AESGCM(256)            Mac=AEAD
ECDHE-ECDSA-CHACHA20-POLY1305  TLSv1.2 Kx=ECDH     Au=ECDSA Enc=CHACHA20/POLY1305(256) Mac=AEAD
ECDHE-RSA-CHACHA20-POLY1305    TLSv1.2 Kx=ECDH     Au=RSA   Enc=CHACHA20/POLY1305(256) Mac=AEAD
DHE-RSA-CHACHA20-POLY1305      TLSv1.2 Kx=DH       Au=RSA   Enc=CHACHA20/POLY1305(256) Mac=AEAD
ECDHE-ECDSA-AES256-SHA384      TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AES(256)               Mac=SHA384
ECDHE-RSA-AES256-SHA384        TLSv1.2 Kx=ECDH     Au=RSA   Enc=AES(256)               Mac=SHA384
DHE-RSA-AES256-SHA256          TLSv1.2 Kx=DH       Au=RSA   Enc=AES(256)               Mac=SHA256
AES256-GCM-SHA384              TLSv1.2 Kx=RSA      Au=RSA   Enc=AESGCM(256)            Mac=AEAD
AES256-SHA256                  TLSv1.2 Kx=RSA      Au=RSA   Enc=AES(256)               Mac=SHA256
```

Since we didn’t use `-ciphersuites`, the TLSv1.3 list was unaffected by our filtering, and still contains the **AES128** cipher. But TLSv1.2 and older no longer have **AES128** or **SHA1**. This type of filtering with ‘`+`’, ‘`-`’ and ‘`!`’ can be done with the TLSv1.2 and older protocols and is detailed in the [`openssl ciphers` manpage](https://www.openssl.org/docs/man3.0/man1/openssl-ciphers.html#CIPHER-LIST-FORMAT).
由于我们没有使用 `-ciphersuites` ，TLSv1.3列表不受我们过滤的影响，并且仍然包含AES 128密码。但是TLSv1.2和更早的版本不再有AES 128或SHA1。使用“ `+` ”、“ `-` ”和“ `!` ”进行的这种类型的过滤可以使用TLSv1.2和更早的协议完成，在 `openssl ciphers` 手册页中有详细说明。

To filter out TLSv1.3 algorithms, there is no such mechanism, and we must list explicitly what we want by using `-ciphersuites`:
要过滤掉TLSv1.3算法，没有这样的机制，我们必须使用 `-ciphersuites` 明确列出我们想要的：

```console
$ openssl ciphers -s -v -ciphersuites TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256 'DEFAULTS:-AES128:-SHA1'
TLS_AES_256_GCM_SHA384         TLSv1.3 Kx=any      Au=any   Enc=AESGCM(256)            Mac=AEAD
TLS_CHACHA20_POLY1305_SHA256   TLSv1.3 Kx=any      Au=any   Enc=CHACHA20/POLY1305(256) Mac=AEAD
ECDHE-ECDSA-AES256-GCM-SHA384  TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AESGCM(256)            Mac=AEAD
ECDHE-RSA-AES256-GCM-SHA384    TLSv1.2 Kx=ECDH     Au=RSA   Enc=AESGCM(256)            Mac=AEAD
DHE-RSA-AES256-GCM-SHA384      TLSv1.2 Kx=DH       Au=RSA   Enc=AESGCM(256)            Mac=AEAD
ECDHE-ECDSA-CHACHA20-POLY1305  TLSv1.2 Kx=ECDH     Au=ECDSA Enc=CHACHA20/POLY1305(256) Mac=AEAD
ECDHE-RSA-CHACHA20-POLY1305    TLSv1.2 Kx=ECDH     Au=RSA   Enc=CHACHA20/POLY1305(256) Mac=AEAD
DHE-RSA-CHACHA20-POLY1305      TLSv1.2 Kx=DH       Au=RSA   Enc=CHACHA20/POLY1305(256) Mac=AEAD
ECDHE-ECDSA-AES256-SHA384      TLSv1.2 Kx=ECDH     Au=ECDSA Enc=AES(256)               Mac=SHA384
ECDHE-RSA-AES256-SHA384        TLSv1.2 Kx=ECDH     Au=RSA   Enc=AES(256)               Mac=SHA384
DHE-RSA-AES256-SHA256          TLSv1.2 Kx=DH       Au=RSA   Enc=AES(256)               Mac=SHA256
AES256-GCM-SHA384              TLSv1.2 Kx=RSA      Au=RSA   Enc=AESGCM(256)            Mac=AEAD
AES256-SHA256                  TLSv1.2 Kx=RSA      Au=RSA   Enc=AES(256)               Mac=SHA256
```

## Config file examples 配置文件示例 

Let’s see some practical examples of how we can use the configuration file to tweak the default cryptographic settings of an application linked with  OpenSSL.
让我们看一些实际的例子，看看如何使用配置文件来调整与OpenSSL链接的应用程序的默认加密设置。 

Note that applications can still override these settings: what is set in the configuration file merely acts as a default that is used when nothing  else in the application command line or its own config says otherwise.
请注意，应用程序仍然可以覆盖这些设置：配置文件中的设置仅作为默认值，当应用程序命令行或其自己的配置中没有其他内容时使用。 

### Only use TLSv1.3 仅使用TLSv1.3 

To configure the OpenSSL library to consider TLSv1.3 as the minimum acceptable protocol, we add a `MinProtocol` parameter to the `/etc/ssl/openssl.cnf` configuration file like this:
要配置OpenSSL库以将TLSv1.3视为最低可接受协议，我们向 `/etc/ssl/openssl.cnf` 配置文件添加一个 `MinProtocol` 参数，如下所示：

```INI
[system_default_sect]
CipherString = DEFAULT:@SECLEVEL=2
MinProtocol = TLSv1.3
```

If you then try to connect securely to a server that only offers, say TLSv1.2, the connection will fail:
如果您尝试安全地连接到仅提供以下服务的服务器，例如TLSv1.2，则连接将失败： 

```console
$ curl https://j-server.lxd/stats
curl: (35) error:0A00042E:SSL routines::tlsv1 alert protocol version

$ wget https://j-server.lxd/stats
--2023-01-06 13:41:50--  https://j-server.lxd/stats
Resolving j-server.lxd (j-server.lxd)... 10.0.100.87
Connecting to j-server.lxd (j-server.lxd)|10.0.100.87|:443... connected.
OpenSSL: error:0A00042E:SSL routines::tlsv1 alert protocol version
Unable to establish SSL connection.
```

### Use only AES256 with TLSv1.3 仅将AES 256与TLSv1.3配合使用 

As an additional constraint, besides forcing TLSv1.3, let’s only allow  AES256. This would do it for OpenSSL applications that do not override  this elsewhere:
作为一个额外的约束，除了强制TLSv1.3之外，我们只允许AES 256。这将适用于在其他地方没有覆盖它的OpenSSL应用程序： 

```INI
[system_default_sect]
CipherString = DEFAULT:@SECLEVEL=2
CipherSuites = TLS_AES_256_GCM_SHA384
MinProtocol = TLSv1.3
```

Since we are already forcing TLSv1.3, there is no need to tweak the `CipherString` list, since that applies only to TLSv1.2 and older.
由于我们已经强制使用TLSv1.3，因此没有必要调整 `CipherString` 列表，因为这只适用于TLSv1.2和更早的版本。

The OpenSSL `s_server` command is very handy to test this (see [the Troubleshooting section](https://ubuntu.com/server/docs/troubleshooting-tls-ssl) for details on how to use it):
OpenSSL `s_server` 命令非常方便地测试这一点（有关如何使用它的详细信息，请参阅故障排除部分）：

```bash
$ sudo openssl s_server -cert j-server.pem -key j-server.key -port 443 -www
```

> **Note**: 注意：
>  Be sure to use another system for this server, or else it will be subject to the same `/etc/ssl/openssl.cnf` constraints you are testing on the client, and this can lead to very confusing results.
>  请确保为该服务器使用另一个系统，否则它将受到您在客户机上测试的相同 `/etc/ssl/openssl.cnf` 约束的影响，这可能会导致非常混乱的结果。

As expected, a client will end up selecting TLSv1.3 and the `TLS_AES_256_GCM_SHA384` cipher suite:
正如预期的那样，客户端最终将选择TLSv1.3和 `TLS_AES_256_GCM_SHA384` 密码套件：

```console
$ wget https://j-server.lxd/stats -O /dev/stdout -q | grep Cipher -w
New, TLSv1.3, Cipher is TLS_AES_256_GCM_SHA384
    Cipher    : TLS_AES_256_GCM_SHA384
```

To be sure, we can tweak the server to only offer `TLS_CHACHA20_POLY1305_SHA256` for example:
可以肯定的是，我们可以调整服务器只提供 `TLS_CHACHA20_POLY1305_SHA256` ，例如：

```bash
$ sudo openssl s_server -cert j-server.pem -key j-server.key -port 443 -www -ciphersuites TLS_CHACHA20_POLY1305_SHA256
```

And now the client will fail:
现在客户端会失败： 

```console
$ wget https://j-server.lxd/stats -O /dev/stdout
--2023-01-06 14:20:55--  https://j-server.lxd/stats
Resolving j-server.lxd (j-server.lxd)... 10.0.100.87
Connecting to j-server.lxd (j-server.lxd)|10.0.100.87|:443... connected.
OpenSSL: error:0A000410:SSL routines::sslv3 alert handshake failure
Unable to establish SSL connection.
```

### Drop AES128 entirely 完全丢弃AES 128 

If we want to still allow TLS v1.2, but just drop AES128, then we need to  configure the ciphers separatedly for TLS v1.3 and v1.2 or lower:
如果我们仍然希望允许TLS v1.2，但只是放弃AES 128，那么我们需要分别为TLS v1.3和v1.2或更低版本配置密码： 

```INI
[system_default_sect]
CipherString = DEFAULT:@SECLEVEL=2:!AES128
CipherSuites = TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256
MinProtocol = TLSv1.2
```

To test, let’s force our test `s_server` server to only offer TLSv1.2:
为了进行测试，让我们强制测试 `s_server` 服务器只提供TLSv1.2：

```bash
$ sudo openssl s_server -cert j-server.pem -key j-server.key -port 443 -www -tls1_2
```

And our client picks AES256:
我们的客户选择AES 256： 

```console
$ wget https://j-server.lxd/stats -O /dev/stdout -q | grep Cipher -w
New, TLSv1.2, Cipher is ECDHE-RSA-AES256-GCM-SHA384
    Cipher    : ECDHE-RSA-AES256-GCM-SHA384
```

But that could also be just because AES256 is stronger than AES128. Let’s  not offer AES256 on the server, and also jump ahead and also remove  CHACHA20, which would be the next one preferable to AES128:
但这也可能只是因为AES 256比AES 128更强。让我们不要在服务器上提供AES 256，并且也跳到前面并删除CHACHA 20，这将是下一个比AES 128更好的： 

```bash
$ sudo openssl s_server -cert j-server.pem -key j-server.key -port 443 -www -tls1_2 -cipher 'DEFAULT:!AES256:!CHACHA20'
```

Surely `wget` should fail now. Well, turns out it does select AES128:
\#00000;现在已经失败了。好吧，事实证明它确实选择了AES 128：

```console
$ wget https://j-server.lxd/stats -O /dev/stdout -q | grep Cipher -w
New, TLSv1.2, Cipher is ECDHE-RSA-AES128-GCM-SHA256
    Cipher    : ECDHE-RSA-AES128-GCM-SHA256
```

It’s unclear why. Maybe it’s a safeguard, or maybe AES128 is always allowed  in TLSv1.2 and we produced an invalid configuration. This case shows how crypto is complex, and also applications can override any such  configuration setting that comes from the library. As a counter example, OpenSSL’s `s_client` tool follows the library config, and fails in this case:
原因不明。也许这是一种保护措施，或者也许在TLSv1.2中始终允许AES 128，而我们生成了一个无效的配置。这个案例显示了加密是多么复杂，而且应用程序可以覆盖来自库的任何此类配置设置。作为一个反例，OpenSSL的 `s_client` 工具遵循库配置，并在这种情况下失败：

```console
$ echo | openssl s_client -connect j-server.lxd:443  | grep -w -i cipher
4007F4F9D47F0000:error:0A000410:SSL routines:ssl3_read_bytes:sslv3 alert handshake failure:../ssl/record/rec_layer_s3.c:1584:SSL alert number 40
New, (NONE), Cipher is (NONE)
```

But we can override that as well with a command-line option and force `s_client` to allow AES128:
但是我们也可以使用命令行选项覆盖它，并强制 `s_client` 允许AES 128：

```console
$ echo | openssl s_client -connect j-server.lxd:443 --cipher DEFAULT:AES128 2>&1| grep -w -i cipher
New, TLSv1.2, Cipher is ECDHE-RSA-AES128-GCM-SHA256
    Cipher    : ECDHE-RSA-AES128-GCM-SHA256
```

## References 引用 

- [OpenSSL home page OpenSSL主页](https://www.openssl.org)
- SECLEVEL description: SECLEVEL描述： 
  - https://www.openssl.org/docs/man3.0/man3/SSL_CTX_set_security_level.html
  - https://www.feistyduck.com/library/openssl-cookbook/online/openssl-command-line/understanding-security-levels.html
- [Configuration directives that can be used in the `system_default_sect` section
  可以在 `system_default_sect` 节中使用的配置指令](https://manpages.ubuntu.com/manpages/jammy/en/man3/SSL_CONF_cmd.3ssl.html?_gl=1*1puobti*_gcl_au*MTA4Nzc1OTY4Mi4xNzA4NTkxMzIz&_ga=2.243243840.311818449.1713925671-599895355.1713925671#supported configuration file commands)

------

# GnuTLS

When initialised, the GnuTLS library tries to read its system-wide configuration file
初始化时，GnuTLS库尝试读取其系统范围的配置文件
 `/etc/gnutls/config`. If the file doesn’t exist, built-in defaults are used. To make configuration changes, the `/etc/gnutls` directory and the `config` file in it must be created manually, since they are not shipped in the Ubuntu packaging.
 `/etc/gnutls/config` 。如果文件不存在，则使用内置默认值。要进行配置更改，必须手动创建 `/etc/gnutls` 目录和其中的 `config` 文件，因为它们不在Ubuntu包中。

This config file can be used to disable (or mark as insecure) algorithms and
此配置文件可用于禁用（或标记为不安全）算法，
 protocols in a system-wide manner, overriding the library defaults. Note that,
 协议，覆盖库默认值。请注意，
 intentionally, any algorithms or protocols that were disabled or marked  as insecure cannot then be re-enabled or marked as secure.
 因此，被禁用或标记为不安全的任何算法或协议不能被重新启用或标记为安全。

There are many configuration options available for GnuTLs, and we strongly
GnuTL有很多配置选项，我们强烈建议
 recommend that you carefully read the upstream documentation listed in the
 建议您仔细阅读
 References section at the end of this page if creating this file or making changes to it.
 如果要创建此文件或对其进行更改，请在此页末尾的“引用”部分。

## Structure of the config file 配置文件的结构 

The GnuTLS configuration file is structured as an INI-style text file. There
GnuTLS配置文件的结构是一个INI风格的文本文件。那里
 are three sections, and each section contains `key = values` lines. For
 有三个部分，每个部分包含 `key = values` 行。为
 example: 例如：

```plaintext
[global]
override-mode = blocklist

[priorities]
SYSTEM = NORMAL:-MD5

[overrides]
tls-disabled-mac = sha1
```

## The `global` section `global` 部分

The `[global]` section sets the override mode used in the `[overrides]` section:
 `[global]` 部分设置 `[overrides]` 部分中使用的覆盖模式：

- `override-mode = blocklist`: the algorithms listed in `[overrides]` are disabled
   `override-mode = blocklist` ：禁用 `[overrides]` 中列出的算法
- `override-mode = allowlist`: the algorithms listed in `[overrides]` are enabled.
   `override-mode = allowlist` ：启用 `[overrides]` 中列出的算法。

Note that in the `allowlist` mode, all algorithms that should be enabled must be listed in `[overrides]`, as the library starts with marking all existing algorithms as disabled/insecure. In practice, this means that using `allowlist` tends to make the list in `[overrides]` quite large. Additionally, GnuTLS automatically constructs a `SYSTEM` keyword (that can be used in `[priorities]`) with all the allowed algorithms and ciphers specified in `[overrides]`.
请注意，在 `allowlist` 模式下，所有应该启用的算法必须在 `[overrides]` 中列出，因为库开始时会将所有现有算法标记为禁用/不安全。在实践中，这意味着使用 `allowlist` 往往会使 `[overrides]` 中的列表非常大。此外，GnuTLS自动构造一个 `SYSTEM` 关键字（可以在 `[priorities]` 中使用），其中包含 `[overrides]` 中指定的所有允许的算法和密码。

When using `allowlist`, all options in `[overrides]` will be of the `enabled` form. For example:
当使用 `allowlist` 时， `[overrides]` 中的所有选项都将是 `enabled` 形式。举例来说：

```plaintext
[global]
override-mode = allowlist

[overrides]
secure-hash = sha256
enabled-curve = secp256r1
secure-sig = ecdsa-secp256r1-sha256
enabled-version = tls1.3
tls-enabled-cipher = aes-128-gcm
tls-enabled-mac = aead
tls-enabled-group = secp256r1
```

And when using `blocklist`, all `[override]` options have the opposite meaning (i.e. `disabled`):
当使用 `blocklist` 时，所有 `[override]` 选项都具有相反的含义（即 `disabled` ）：

```plaintext
[global]
override-mode = blocklist

[overrides]
tls-disabled-cipher = aes-128-cbc
tls-disabled-cipher = aes-256-cbc
tls-disabled-mac = sha1
tls-disabled-group = group-ffdhe8192
```

For other examples and a complete list of the valid keys in the `[overrides]` section, please refer to [disabling algorithms and protocols](https://www.gnutls.org/manual/html_node/Disabling-algorithms-and-protocols.html).
有关其他示例和 `[overrides]` 部分中有效密钥的完整列表，请参阅禁用算法和协议。

## Priority strings 优先级字符串 

The `[priorities]` section is used to construct **priority strings**. These strings are a way to specify the TLS session’s handshake  algorithms and options in a compact, easy-to-use, format. Note that  priority strings are not guaranteed to imply the same set of algorithms  and protocols between different GnuTLS versions.
 `[priorities]` 部分用于构造优先级字符串。这些字符串是以紧凑、易于使用的格式指定TLS会话的握手算法和选项的一种方式。注意，优先级字符串不能保证在不同的GnuTLS版本之间使用相同的算法和协议。

The default priority string is selected at package build time by the vendor, and in the case of Ubuntu Jammy it’s [defined in `debian/rules`](https://git.launchpad.net/ubuntu/+source/gnutls28/tree/debian/rules?h=ubuntu/jammy-devel#n38) as:
默认的优先级字符串由供应商在包构建时选择，在Ubuntu Jammy的情况下，它在 `debian/rules` 中定义为：

```plaintext
NORMAL:-VERS-ALL:+VERS-TLS1.3:+VERS-TLS1.2:+VERS-DTLS1.2:%PROFILE_MEDIUM
```

A priority string can start with a single initial keyword, and then add or remove algorithms or special keywords. The `NORMAL` priority string is [defined in this table](https://gnutls.org/manual/html_node/Priority-Strings.html#tab_003aprio_002dkeywords) in the upstream documentation reference, which also includes many other useful keywords that can be used.
优先级字符串可以以单个初始关键字开始，然后添加或删除算法或特殊关键字。在上游文档参考中的这个表中定义了 `NORMAL` 优先级字符串，其中还包括许多其他可用的有用关键字。

To see the resulting list of ciphers and algorithms from a priority string, one can use the `gnutls-cli` command-line tool. For example, to list all the ciphers and algorithms allowed with the priority string `SECURE256`:
要查看优先级字符串的密码和算法的结果列表，可以使用 `gnutls-cli` 命令行工具。例如，要列出优先级字符串 `SECURE256` 允许的所有密码和算法：

```console
$ gnutls-cli --list --priority SECURE256
Cipher suites for SECURE256
TLS_AES_256_GCM_SHA384                                  0x13, 0x02      TLS1.3
TLS_CHACHA20_POLY1305_SHA256                            0x13, 0x03      TLS1.3
TLS_ECDHE_ECDSA_AES_256_GCM_SHA384                      0xc0, 0x2c      TLS1.2
TLS_ECDHE_ECDSA_CHACHA20_POLY1305                       0xcc, 0xa9      TLS1.2
TLS_ECDHE_ECDSA_AES_256_CCM                             0xc0, 0xad      TLS1.2
TLS_ECDHE_RSA_AES_256_GCM_SHA384                        0xc0, 0x30      TLS1.2
TLS_ECDHE_RSA_CHACHA20_POLY1305                         0xcc, 0xa8      TLS1.2
TLS_RSA_AES_256_GCM_SHA384                              0x00, 0x9d      TLS1.2
TLS_RSA_AES_256_CCM                                     0xc0, 0x9d      TLS1.2
TLS_DHE_RSA_AES_256_GCM_SHA384                          0x00, 0x9f      TLS1.2
TLS_DHE_RSA_CHACHA20_POLY1305                           0xcc, 0xaa      TLS1.2
TLS_DHE_RSA_AES_256_CCM                                 0xc0, 0x9f      TLS1.2

Protocols: VERS-TLS1.3, VERS-TLS1.2, VERS-TLS1.1, VERS-TLS1.0, VERS-DTLS1.2, VERS-DTLS1.0
Ciphers: AES-256-GCM, CHACHA20-POLY1305, AES-256-CBC, AES-256-CCM
MACs: AEAD
Key Exchange Algorithms: ECDHE-ECDSA, ECDHE-RSA, RSA, DHE-RSA
Groups: GROUP-SECP384R1, GROUP-SECP521R1, GROUP-FFDHE8192
PK-signatures: SIGN-RSA-SHA384, SIGN-RSA-PSS-SHA384, SIGN-RSA-PSS-RSAE-SHA384, SIGN-ECDSA-SHA384, SIGN-ECDSA-SECP384R1-SHA384, SIGN-EdDSA-Ed448, SIGN-RSA-SHA512, SIGN-RSA-PSS-SHA512, SIGN-RSA-PSS-RSAE-SHA512, SIGN-ECDSA-SHA512, SIGN-ECDSA-SECP521R1-SHA512
```

You can manipulate the resulting set by manipulating the priority string. For example, to remove `CHACHA20-POLY1305` from the `SECURE256` set:
可以通过操作优先级字符串来操作结果集。例如，要从 `SECURE256` 集合中删除 `CHACHA20-POLY1305` ：

```console
$ gnutls-cli --list --priority SECURE256:-CHACHA20-POLY1305
Cipher suites for SECURE256:-CHACHA20-POLY1305
TLS_AES_256_GCM_SHA384                                  0x13, 0x02      TLS1.3
TLS_ECDHE_ECDSA_AES_256_GCM_SHA384                      0xc0, 0x2c      TLS1.2
TLS_ECDHE_ECDSA_AES_256_CCM                             0xc0, 0xad      TLS1.2
TLS_ECDHE_RSA_AES_256_GCM_SHA384                        0xc0, 0x30      TLS1.2
TLS_RSA_AES_256_GCM_SHA384                              0x00, 0x9d      TLS1.2
TLS_RSA_AES_256_CCM                                     0xc0, 0x9d      TLS1.2
TLS_DHE_RSA_AES_256_GCM_SHA384                          0x00, 0x9f      TLS1.2
TLS_DHE_RSA_AES_256_CCM                                 0xc0, 0x9f      TLS1.2

Protocols: VERS-TLS1.3, VERS-TLS1.2, VERS-TLS1.1, VERS-TLS1.0, VERS-DTLS1.2, VERS-DTLS1.0
Ciphers: AES-256-GCM, AES-256-CBC, AES-256-CCM
MACs: AEAD
Key Exchange Algorithms: ECDHE-ECDSA, ECDHE-RSA, RSA, DHE-RSA
Groups: GROUP-SECP384R1, GROUP-SECP521R1, GROUP-FFDHE8192
PK-signatures: SIGN-RSA-SHA384, SIGN-RSA-PSS-SHA384, SIGN-RSA-PSS-RSAE-SHA384, SIGN-ECDSA-SHA384, SIGN-ECDSA-SECP384R1-SHA384, SIGN-EdDSA-Ed448, SIGN-RSA-SHA512, SIGN-RSA-PSS-SHA512, SIGN-RSA-PSS-RSAE-SHA512, SIGN-ECDSA-SHA512, SIGN-ECDSA-SECP521R1-SHA512
```

And you can give this a new name by adding the following to the `[priorities]` section:
您可以通过将以下内容添加到 `[priorities]` 部分来给予新名称：

```plaintext
[priorities]
MYSET = SECURE256:-CHACHA20-POLY1305
```

Which allows the `MYSET` priority string to be used like this:
它允许像这样使用 `MYSET` 优先级字符串：

```bash
$ gnutls-cli --list --priority @MYSET
```

## Verification profile (overrides) 验证配置文件（覆盖） 

When verifying a certificate, or TLS session parameters, GnuTLS uses a set  of profiles associated with the session to determine whether the  parameters seen in the session are acceptable. These profiles are  normally set using the `%PROFILE` priority string, but it is also possible to set a low bar that applications cannot override. This is done with the `min-verification-profile` setting in the `[overrides]` section.
在验证证书或TLS会话参数时，GnuTLS使用一组与会话关联的配置文件来确定会话中看到的参数是否可接受。这些配置文件通常使用 `%PROFILE` 优先级字符串设置，但也可以设置应用程序无法覆盖的低条。这是通过 `[overrides]` 部分中的 `min-verification-profile` 设置完成的。

For example: 举例来说，请注意： 

```plaintext
[overrides]
# do not allow applications use the LOW or VERY-WEAK profiles.
min-verification-profile = legacy
```

The list of values that can be used, and their meaning, is shown in the [key sizes and security parameters](https://gnutls.org/manual/html_node/Selecting-cryptographic-key-sizes.html#tab_003akey_002dsizes) table in the upstream documentation.
上游文档中的密钥大小和安全参数表显示了可以使用的值及其含义。

## Practical examples 实例 

Let’s see some practical examples of how we can use the configuration file to tweak the default cryptographic settings of an application linked with  GnuTLS.
让我们看一些实际的例子，看看如何使用配置文件来调整与GnuTLS链接的应用程序的默认加密设置。 

Contrary to OpenSSL, GnuTLS does not allow a cipher that was once removed to be  allowed again. So if you have a setting in the GnuTLS config file that  prohibits `CHACHA20`, an application using GnuTLS will not be able to allow it.
与OpenSSL相反，GnuTLS不允许曾经被删除的密码再次被允许。因此，如果您在GnuTLS配置文件中设置了禁止 `CHACHA20` 的设置，则使用GnuTLS的应用程序将无法允许它。

### Only use TLSv1.3 仅使用TLSv1.3 

One way to do it is to set a new default priority string that removes all TLS versions and then adds back just TLS 1.3:
一种方法是设置一个新的默认优先级字符串，删除所有TLS版本，然后只添加TLS 1.3： 

```INI
[global]
override-mode = blocklist

[overrides]
default-priority-string = NORMAL:-VERS-TLS-ALL:+VERS-TLS1.3
```

With our test server providing everything but TLSv1.3:
我们的测试服务器提供了除TLSv1.3之外的所有功能： 

```console
$ sudo openssl s_server -cert j-server.pem -key j-server.key -port 443 -no_tls1_3  -www
```

Connections will fail: 连接将失败： 

```console
$ gnutls-cli j-server.lxd
Processed 125 CA certificate(s).
Resolving 'j-server.lxd:443'...
Connecting to '10.0.100.87:443'...
*** Fatal error: A TLS fatal alert has been received.
*** Received alert [70]: Error in protocol version
```

An application linked with GnuTLS will also fail:
与GnuTLS链接的应用程序也会失败： 

```console
$ lftp -c "cat https://j-server.lxd/status"
cat: /status: Fatal error: gnutls_handshake: A TLS fatal alert has been received.
```

But an application can override these settings, because it’s only the  priority string that is being manipulated in the GnuTLS config:
但是应用程序可以覆盖这些设置，因为它只是在GnuTLS配置中操作的优先级字符串： 

```console
$ lftp -c "set ssl:priority NORMAL:+VERS-TLS-ALL; cat https://j-server.lxd/status" | grep ^New
New, TLSv1.2, Cipher is ECDHE-RSA-AES256-GCM-SHA384
```

Another way to limit the TLS versions is via specific protocol version configuration keys:
另一种限制TLS版本的方法是通过特定的协议版本配置密钥： 

```INI
[global]
override-mode = blocklist

[overrides]
disabled-version = tls1.1
disabled-version = tls1.2
disabled-version = tls1.0
```

Note that setting the same key multiple times will append the new value to the previous value(s).
请注意，多次设置相同的键将把新值附加到以前的值。 

In this scenario, the application cannot override the config anymore:
在这种情况下，应用程序不能再覆盖配置： 

```console
$ lftp -c "set ssl:priority NORMAL:+VERS-TLS-ALL; cat https://j-server.lxd/status" | grep ^New
cat: /status: Fatal error: gnutls_handshake: A TLS fatal alert has been received.
```

### Use only AES256 with TLSv1.3 仅将AES 256与TLSv1.3配合使用 

TLSv1.3 has a small list of ciphers, but it includes AES128. Let’s remove it:
TLSv1.3有一个小的密码列表，但它包括AES 128。让我们删除它： 

```INI
[global]
override-mode = blocklist

[overrides]
disabled-version = tls1.1
disabled-version = tls1.2
disabled-version = tls1.0
tls-disabled-cipher = AES-128-GCM
```

If we now connect to a server that was brought up with this config:
如果我们现在连接到一个使用此配置的服务器： 

```bash
$ sudo openssl s_server -cert j-server.pem -key j-server.key -port 443 -ciphersuites TLS_AES_128_GCM_SHA256 -www
```

Our GnuTLS client will fail:
我们的GnuTLS客户端会失败： 

```console
$ gnutls-cli j-server.lxd
Processed 126 CA certificate(s).
Resolving 'j-server.lxd:443'...
Connecting to '10.0.100.87:443'...
*** Fatal error: A TLS fatal alert has been received.
*** Received alert [40]: Handshake failed
```

And given GnuTLS’s behavior regarding re-enabling a cipher that was once  removed, we cannot allow AES128 from the command line either:
考虑到GnuTLS关于重新启用曾经被删除的密码的行为，我们也不能允许从命令行使用AES 128： 

```console
$ gnutls-cli --priority="NORMAL:+AES-128-GCM"  j-server.lxd
Processed 126 CA certificate(s).
Resolving 'j-server.lxd:443'...
Connecting to '10.0.100.87:443'...
*** Fatal error: A TLS fatal alert has been received.
*** Received alert [40]: Handshake failed
```

## References 引用 

- [System-wide configuration
   全系统配置](https://www.gnutls.org/manual/html_node/System_002dwide-configuration-of-the-library.html)
- [Priority strings 优先级字符串](https://gnutls.org/manual/html_node/Priority-Strings.html)
- [`min-verification-profile` values `min-verification-profile` 值](https://gnutls.org/manual/html_node/Selecting-cryptographic-key-sizes.html#tab_003akey_002dsizes)
- [Disabling algorithms and protocols
   禁用算法和协议](https://www.gnutls.org/manual/html_node/Disabling-algorithms-and-protocols.html)
- [Invoking the `gnutls-cli` command line tool
  禁用 `gnutls-cli` 命令行工具](https://gnutls.org/manual/html_node/gnutls_002dcli-Invocation.html)

# Network Security Services (NSS) 网络安全服务（NSS） 

Network Security Services, or NSS, is a set of libraries that was originally  developed by Netscape and later inherited by Mozilla. In Ubuntu, it’s  used mainly in Mozilla products such as Firefox and Thunderbird, but  there are modules and language bindings available for other packages to  use.
网络安全服务（Network Security  Services，简称NSS）是一组最初由Netscape开发，后来由Mozilla继承的库。在Ubuntu中，它主要用于Mozilla产品，如Firefox和Thunderbird，但也有模块和语言绑定可供其他软件包使用。 

Given its origins in the Netscape browser, this library used to be bundled  together with the applications that required it. Up to this day, for  example, the Debian package of Mozilla Thunderbird has its own copy of `libnss3`, ignoring the system-wide one shipped by the `libnss3` Debian package.
由于它起源于Netscape浏览器，这个库曾经与需要它的应用程序捆绑在一起。直到今天，例如，Mozilla Thunderbird的Debian软件包有自己的 `libnss3` 副本，忽略了 `libnss3` Debian软件包提供的系统级副本。

## Config file Config文件 

NSS doesn’t have a system-wide policy configuration file in Ubuntu ([see #2016303](https://bugs.launchpad.net/ubuntu/+source/nss/+bug/2016303) for details). That leaves the remaining location for the configuration  file to be in the NSS “database” directory. Depending on the  application, it can be in the following places by default:
NSS在Ubuntu中没有系统范围的策略配置文件（详情请参阅#2016303）。这使得配置文件的其余位置位于NSS“数据库”目录中。根据应用程序的不同，默认情况下，它可以位于以下位置：

- `~/.pki/nssdb/pkcs11.txt`
   This is where the system-provided `libnss3` library will look by default.
   默认情况下，系统提供的 `libnss3` 库将在此处查找。
- `~/snap/firefox/common/.mozilla/firefox/<random>.default/pkcs11.txt`
   This is where the Firefox snap will look.
   这就是Firefox Snap的样子。
- `~/.thunderbird/<random>.default-release/pkcs11.txt`
   Mozilla Thunderbird ships with its own copy of `libnss3`, and is configured to look into this directory to find it.
   Mozilla Thunderbird附带了自己的 `libnss3` 副本，并配置为查看此目录以找到它。
- `~/.netscape/pkcs11.txt`
   This is the default used by the NSS tools shipped in the `libnss3-tools` Debian package.
   这是 `libnss3-tools` Debian软件包中提供的NSS工具使用的默认值。

The directory where `pkcs11.txt` is looked up is also the NSS database directory. NSS will store the  certificates and private keys it imports or generates here, and the  directory will typically contain these SQLITE3 database files:
查找 `pkcs11.txt` 的目录也是NSS数据库目录。NSS将在此处存储它导入或生成的证书和私钥，该目录通常包含以下SQLITE3数据库文件：

- `cert9.db`: certificates database
   `cert9.db` ：证书数据库
- `key4.db`: private key database
   `key4.db` ：私钥数据库

With the `pkcs11.txt` file we can load PKCS#11 modules, including the one built into NSS  itself. Other examples of modules that can be loaded from there are  modules for smart cards or other hardware-based cryptographic devices.  Of interest to us here, though, is the policy module.
使用 `pkcs11.txt` 文件，我们可以加载PKCS#11模块，包括NSS本身内置的模块。可以从那里加载的模块的其他示例是用于智能卡或其他基于硬件的密码设备的模块。不过，我们在这里感兴趣的是政策模块。

## Configuring the NSS policy module 配置NSS策略模块 

The policy module is defined like this in `pkcs11.txt`:
策略模块在 `pkcs11.txt` 中定义如下：

```plaintext
library=
name=Policy
NSS=flags=policyOnly,moduleDB
config="disallow=<list> allow=<list> flags=<flags>"
```

It’s via the `config=` line that we can list which cryptographic algorithms we want to allow  and disallow. The terms in the list are separated with a colon (“`:`”) and consist of the following:
通过 `config=` 行，我们可以列出我们想要允许和不允许的加密算法。列表中的术语用冒号（“ `:` “）分隔，并由以下内容组成：

- **The special keyword “ALL”**, meaning all possible values and algorithms. It’s mostly used with `disallow`, so that a clean slate can be constructed with a following `allow` list. For example, `disallow=ALL allow=<list of allowed>` would only allow the algorithms explicitly listed in the `allow` list.
  特殊关键字“ALL”，表示所有可能的值和算法。它主要与 `disallow` 一起使用，以便可以使用以下 `allow` 列表构建一个干净的石板。例如， `disallow=ALL allow=<list of allowed>` 只允许在 `allow` 列表中明确列出的算法。
- **Algorithm name**: Standard names like `sha256`, `hmac-sha256`, `chacha20-poly1305`, `aes128-gcm` and others.
  算法名称：标准名称，如 `sha256` 、 `hmac-sha256` 、 `chacha20-poly1305` 、 `aes128-gcm` 等。
- **Version specifiers**: A minimum or maximum version for a protocol. These are the available ones:
  版本说明符：协议的最小或最大版本。这些是可用的：
  - `tls-version-min`, `tls-version-max`: Minimum and maximum version for the TLS protocol. For example, `tls-version-min=tls1.2`.
     `tls-version-min` 、 `tls-version-max` ：TLS协议的最低和最高版本。例如， `tls-version-min=tls1.2` 。
  - `dtls-version-min`, `dtls-version-max`: As above, but for DTLS (TLS over UDP)
     `dtls-version-min` 、 `dtls-version-max` ：同上，但用于DTLS（UDP上的TLS）
- **Key sizes**: Minimum size for a key:
  密钥大小：密钥的最小大小：
  - `DH-MIN`: Diffie-Helman minimum key size. For example, `DH-MIN=2048` specifies a minimum of 2048 bits.
     `DH-MIN` ：Diffie-Helman最小密钥大小。例如， `DH-MIN=2048` 指定最小值为2048位。
  - `DSA-MIN`: Digital Signature Algorithm minimum key size. For example, `DSA-MIN=2048` specifies a minimum of 2048 bits.
     `DSA-MIN` ：数字签名算法最小密钥大小。例如， `DSA-MIN=2048` 指定最小值为2048位。
  - `RSA-MIN`: RSA minimum key size. For example, `RSA-MIN=2048` specifies a minimum of 2048 bits.
     `RSA-MIN` ：RSA最小密钥大小。例如， `RSA-MIN=2048` 指定最小值为2048位。
- **Signature qualifier**: Selects the specified algorithm with a specific type of signature. For example, `sha256/cert-signature`. Here are some of the qualifiers that are available:
  签名限定符：使用特定类型的签名来限定指定的算法。例如， `sha256/cert-signature` 。以下是一些可用的限定符：
  - `/cert-signature`: Used in certificate signatures, certificate revocation lists (CRLs) and Online Certificate Status Protocol (OCSP).
     `/cert-signature` ：用于证书签名、证书撤销列表（CRL）和在线证书状态协议（OCSP）。
  - `/signature`: Used in any signature.
     `/signature` ：用于任何签名。
  - `/all`: Combines SSL, SSL key exchange, and signatures.
     `/all` ：结合SSL、SSL密钥交换和签名。
  - `/ssl-key-exchange`: Used in the SSL key exchange.
     `/ssl-key-exchange` ：用于SSL密钥交换。
  - `/ssl`: Used in the SSL record protocol.
     `/ssl` ：用于SSL记录协议。

The `disallow` rules are always parsed first, and then the `allow` ones, independent of the order in which they appear.
总是首先解析 `disallow` 规则，然后是 `allow` 规则，与它们出现的顺序无关。

There are extra flags that can be added to the `config` line as well, in a comma-separated list if more than one is specified:
如果指定了多个标记，也可以在逗号分隔的列表中将额外的标记添加到 `config` 行：

- `policy-lock`: Turn off the ability for applications to change policy with API calls.
   `policy-lock` ：关闭应用程序通过API调用更改策略的功能。
- `ssl-lock`: Turn off the ability to change the SSL defaults.
   `ssl-lock` ：关闭更改SSL默认值的功能。

## Practical examples 实例 

Let’s see some practical examples of how we can use the configuration file to tweak the default cryptographic settings of an application linked with  the system NSS libraries.
让我们看一些实际的例子，看看如何使用配置文件来调整与系统NSS库链接的应用程序的默认加密设置。 

For these examples, we will be using the configuration file located in `~/.pki/nssdb/pkcs11.txt`. As noted before, depending on the application this file can be in another directory.
对于这些示例，我们将使用位于 `~/.pki/nssdb/pkcs11.txt` 中的配置文件。如前所述，根据应用程序的不同，此文件可能位于另一个目录中。

The examples will use the `tstclnt` test application that is part of the `libnss3-tools` Debian package. For the server part, we will be using the OpenSSL test  server on the same system. Since it uses the OpenSSL library, it won’t  be affected by the changes we make to the NSS configuration.
这些示例将使用 `tstclnt` 测试应用程序，它是 `libnss3-tools` Debian软件包的一部分。对于服务器部分，我们将在同一系统上使用OpenSSL测试服务器。由于它使用OpenSSL库，因此不会受到我们对NSS配置所做更改的影响。

### Bootstrapping the NSS database 引导NSS数据库 

Install the `libnss3-tools` package which has the necessary tools we will need:
安装 `libnss3-tools` 包，其中包含我们需要的必要工具：

```bash
sudo apt install libnss3-tools
```

If you don’t have a `~/.pki/nssdb` directory yet, it will have to be created first. For that, we will use the `certutil` command, also part of the `libnss3-tools` package. This will bootstrap the NSS database in that directory, and also create the initial `pkcs11.txt` file we will tweak in the subsequent examples:
如果您还没有 `~/.pki/nssdb` 目录，则必须首先创建它。为此，我们将使用 `certutil` 命令，也是 `libnss3-tools` 包的一部分。这将在该目录中引导NSS数据库，并创建初始的 `pkcs11.txt` 文件，我们将在后续示例中进行调整：

```bash
mkdir -p ~/.pki/nssdb
certutil -d ~/.pki/nssdb -N
```

If you already have a populated `~/.pki/nssdb` directory, there is no need to run the above commands.
如果您已经有一个填充的 `~/.pki/nssdb` 目录，则不需要运行上述命令。

When running the `certutil` command as shown, you will be asked to choose a password. That password will protect the NSS database, and will be requested whenever certain  changes are made to it.
当运行如图所示的 `certutil` 命令时，系统将要求您选择密码。该密码将保护NSS数据库，并将在对其进行某些更改时请求。

In the following examples we will make changes to the `pkcs11.txt` file inside the NSS database directory. The bootstrap process above  will have created this file for us already. The changes that we will  make should be *added* to the file, and not replace it. For example, these are the contents of `~/.pki/nssdb/pkcs11.txt` right after the boostrap process:
在下面的示例中，我们将对NSS数据库目录中的 `pkcs11.txt` 文件进行更改。上面的引导过程已经为我们创建了这个文件。我们所做的更改应该添加到文件中，而不是替换它。例如，这些是引导过程之后 `~/.pki/nssdb/pkcs11.txt` 的内容：

```plaintext
library=
name=NSS Internal PKCS #11 Module
parameters=configdir='/home/ubuntu/.pki/nssdb' certPrefix='' keyPrefix='' secmod='secmod.db' flags= updatedir='' updateCertPrefix='' updateKeyPrefix='' updateid='' updateTokenDescription=''
NSS=Flags=internal,critical trustOrder=75 cipherOrder=100 slotParams=(1={slotFlags=[ECC,RSA,DSA,DH,RC2,RC4,DES,RANDOM,SHA1,MD5,MD2,SSL,TLS,AES,Camellia,SEED,SHA256,SHA512] askpw=any timeout=30})
```

When an example asks to configure the policy module, its block should be  appended to the existing configuration block in the file. For example:
当一个示例要求配置策略模块时，它的块应该附加到文件中现有的配置块。举例来说，请注意： 

```plaintext
library=
name=NSS Internal PKCS #11 Module
parameters=configdir='/home/ubuntu/.pki/nssdb' certPrefix='' keyPrefix='' secmod='secmod.db' flags= updatedir='' updateCertPrefix='' updateKeyPrefix='' updateid='' updateTokenDescription=''
NSS=Flags=internal,critical trustOrder=75 cipherOrder=100 slotParams=(1={slotFlags=[ECC,RSA,DSA,DH,RC2,RC4,DES,RANDOM,SHA1,MD5,MD2,SSL,TLS,AES,Camellia,SEED,SHA256,SHA512] askpw=any timeout=30})

library=
name=Policy
NSS=flags=policyOnly,moduleDB
config="allow=tls-version-min=tls1.3"
```

### Test setup 测试设置 

For these examples, we will be using a simple OpenSSL server on the same  system as the NSS client we are testing. For that we will have to  generate a certificate and key for the OpenSSL server to use, and then  import that into the NSS database so it can be trusted.
对于这些示例，我们将在与我们测试的NSS客户端相同的系统上使用一个简单的OpenSSL服务器。为此，我们必须为OpenSSL服务器生成一个证书和密钥，然后将其导入NSS数据库，以便它可以被信任。 

First, generate a keypair for OpenSSL:
首先，为OpenSSL生成一个密钥对： 

```bash
openssl req -new -x509 -days 30 -nodes -subj "/CN=localhost" -out localhost.pem -keyout localhost.key
```

To avoid telling `tstclnt` to ignore certification validation errors, which might mask the crypto  policy changes we are trying to demonstrate, it’s best to import this  certificate into the NSS database and mark it as trusted:
为了避免告诉 `tstclnt` 忽略证书验证错误，这可能会掩盖我们试图演示的加密策略更改，最好将此证书导入NSS数据库并将其标记为受信任：

```bash
certutil -d ~/.pki/nssdb -A -a -i localhost.pem -t TCP -n localhost
```

This command will ask you for the NSS database password that you supplied  when bootstrapping it. The command line options that were used have the  following meanings:
此命令将询问您在引导NSS数据库时提供的NSS数据库密码。所使用的命令行选项具有以下含义： 

- `-d ~/.pki/nssdb`: The path to the NSS database.
   `-d ~/.pki/nssdb` ：NSS数据库的路径。

- `-A`: Import a certificate.
   `-A` ：导入证书。

- `-a`: The certificate is in ASCII mode (PEM).
   `-a` ：证书处于ASCII模式（PEM）。

- `-i localhost.pem`: The file to read (the actual certificate).
   `-i localhost.pem` ：要读取的文件（实际证书）。

- ```
  -t TCP
  ```

  : Trust flags (see the 

  ```
  -t trustargs
  ```

   argument in the 

  certutil manpage

   for a full list).

  
   `-t TCP` ：信任标志（完整列表请参见certutil手册页中的 `-t trustargs` 参数）。 

  - `T`: Trusted CA for client authentication.
     `T` ：用于客户端身份验证的受信任CA。
  - `C`: Trusted CA. `C` ：可信CA。
  - `P`: Trusted peer. `P` ：受信任对等体。

- `-n localhost`: A nickname for this certificate, like a label. It can be used later on to select this certificate.
   `-n localhost` ：此证书的昵称，类似于标签。稍后可以使用它来选择此证书。

We are now ready to begin our tests. Unless otherwise noted, this is how it’s expected that the server will be run:
我们现在可以开始测试了。除非另有说明，否则这就是服务器的预期运行方式： 

```bash
openssl s_server -accept 4443 -cert localhost.pem -key localhost.key -www
```

### The `tstclnt` tool `tstclnt` 工具

The `libnss3-tools` package also contains the `tstclnt` tool, which is what we will use in the following examples to test our NSS configuration changes.
 `libnss3-tools` 包还包含 `tstclnt` 工具，我们将在以下示例中使用该工具来测试NSS配置更改。

This is the typical command we will use:
这是我们将使用的典型命令：用途： 

```bash
tstclnt -d ~/.pki/nssdb -h localhost -p 4443
```

Where the options have the following meanings:
其中选项具有以下含义： 

- `-d ~/.pki/nssdb`: Use the NSS database located in the `~/.pki/nssdb` directory.
   `-d ~/.pki/nssdb` ：使用位于 `~/.pki/nssdb` 目录中的NSS数据库。
- `-h localhost`: The server to connect to.
   `-h localhost` ：要连接的服务器。
- `-p 4443`: The TCP port to connect to.
   `-p 4443` ：要连接的TCP端口。

To make things a bit easier to see, since this tool prints a lot of information about the connection, we will wrap it like this:
为了让事情更容易看到，因为这个工具打印了很多关于连接的信息，我们将像这样包装它： 

```bash
echo "GET / HTTP/1.0" | tstclnt -d ~/.pki/nssdb -h localhost -p 4443 2>&1 | grep ^New

New, TLSv1.3, Cipher is TLS_AES_128_GCM_SHA256
^C
```

The above tells us that the connection was completed and that it is using `TLSv1.3`, with a `TLS_AES_128_GCM_SHA256` cipher suite.
上面告诉我们连接已经完成，并且它使用 `TLSv1.3` 和 `TLS_AES_128_GCM_SHA256` 密码套件。

It will not exit on its own, so it’s necessary to press Ctrl+C (`^C`) to get back to the shell prompt.
它不会自行退出，因此需要按 Ctrl + C （ `^C` ）返回shell提示符。

### Only use TLSv1.3 仅使用TLSv1.3 

Here is how we can restrict the TLS protocol version to 1.3 at a minimum:
下面是我们如何将TLS协议版本限制为最低1.3： 

```plaintext
library=
name=Policy
NSS=flags=policyOnly,moduleDB
config="allow=tls-version-min=tls1.3"
```

If we then start the OpenSSL server without TLSv1.3 support, like this (note the extra `no_tls1_3` at the end):
如果我们在没有TLSv1.3支持的情况下启动OpenSSL服务器，就像这样（注意最后额外的 `no_tls1_3` ）：

```bash
openssl s_server -accept 4443 -cert localhost.pem -key localhost.key -www -no_tls1_3
```

The `tstclnt` tool will fail to connect:
 `tstclnt` 工具将无法连接：

```bash
echo "GET / HTTP/1.0" | tstclnt -d ~/.pki/nssdb -h localhost -p 4443 2>&1 | grep ^New
echo $?

1
```

To see the actual error, we can remove the `grep` at the end:
要查看实际错误，我们可以删除末尾的 `grep` ：

```bash
echo "GET / HTTP/1.0" | tstclnt -d ~/.pki/nssdb -h localhost -p 4443 2>&1

tstclnt: write to SSL socket failed: SSL_ERROR_PROTOCOL_VERSION_ALERT: Peer reports incompatible or unsupported protocol version.
```

If we allow the server to offer TLSv1.3:
如果我们允许服务器提供TLSv1.3： 

```bash
openssl s_server -accept 4443 -cert localhost.pem -key localhost.key -www
```

Then the connection completes:
然后连接完成： 

```bash
echo "GET / HTTP/1.0" | tstclnt -d ~/.pki/nssdb -h localhost -p 4443 2>&1 | grep ^New

New, TLSv1.3, Cipher is TLS_AES_128_GCM_SHA256
^C
```

### Use only AES256 with TLSv1.3 仅将AES 256与TLSv1.3配合使用 

In the previous example, the connection ended up using TLSv1.3 as  expected, but AES128. To enforce AES256, we can disallow the 128-bit  version:
在前面的示例中，连接最终使用TLSv1.3，但使用的是AES 128。要强制执行AES 256，我们可以禁止128位版本： 

```plaintext
library=
name=Policy
NSS=flags=policyOnly,moduleDB
config="disallow=aes128-gcm allow=tls-version-min=tls1.3"
```

This time the client selects something else:
这一次，客户端选择了其他东西： 

```bash
echo "GET / HTTP/1.0" | tstclnt -d ~/.pki/nssdb -h localhost -p 4443  2>&1 | grep ^New

New, TLSv1.3, Cipher is TLS_CHACHA20_POLY1305_SHA256
```

We can remove that one from the list as well:
我们也可以将其从列表中删除： 

```plaintext
config="disallow=aes128-gcm:chacha20-poly1305 allow=tls-version-min=tls1.3"
```

And now we get AES256:
现在我们得到了AES 256： 

```bash
echo "GET / HTTP/1.0" | tstclnt -d ~/.pki/nssdb -h localhost -p 4443  2>&1 | grep ^New

New, TLSv1.3, Cipher is TLS_AES_256_GCM_SHA384
```

## References 引用 

Unfortunately most of the upstream Mozilla documentation is either outdated or  deprecated, and the best reference available about the policy module at  the moment is in the source code and tests.
不幸的是，大多数上游Mozilla文档要么已经过时，要么已经过时，目前关于策略模块的最佳参考资料是源代码和测试。 

- [In the source code
   在源代码中](https://git.launchpad.net/ubuntu/+source/nss/tree/nss/lib/pk11wrap/pk11pars.c#n144)
- [In the tests (policy)
   政策（Policy）](https://git.launchpad.net/ubuntu/+source/nss/tree/nss/tests/policy)
- [In the tests (SSL policy)
   在测试中（SSL策略）](https://git.launchpad.net/ubuntu/+source/nss/tree/nss/tests/ssl/sslpolicy.txt)

------

​                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      [                   Previous 先前                    GnuTLS                 ](https://ubuntu.com/server/docs/gnutls)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             [                   Next 下                    Java cryptography configuration
Java加密配置                  ](https://ubuntu.com/server/docs/java-cryptography-configuration)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  

This page was last modified a month ago. [Help improve this document in the forum](https://discourse.ubuntu.com/t/network-security-services-nss/35168).
此页面最后一次修改是在一个月前。在论坛中帮助改进此文档。

# ava cryptography configuration Java加密配置 

The Java cryptographic settings are large and complex, with many layers and policies. Here we will focus on one aspect of it, which is how to apply some basic filters to the set of cryptographic algorithms available to  applications. The references section at the end contains links to more  information.
Java加密设置庞大而复杂，有许多层和策略。在这里，我们将重点关注它的一个方面，即如何将一些基本的过滤器应用于应用程序可用的加密算法集。最后的参考资料部分包含更多信息的链接。 

There are many versions of Java available in Ubuntu. It’s best to install the “default” one, which is represented by the `default-jre` (for the Runtime Environment) or `default-jdk` (for the Development Kit). And their non-GUI counterparts `default-jre-headless` and `default-jdk-headless`, respectively.
在Ubuntu中有许多Java版本。最好安装“默认”版本，它由 `default-jre` （用于Windows环境）或 `default-jdk` （用于开发工具包）表示。以及它们的非GUI对应项 `default-jre-headless` 和 `default-jdk-headless` 。

To install the default Java Runtime on Ubuntu Server, run the following command:
要在Ubuntu Server上安装默认的Java Runtime，请运行以下命令： 

```bash
sudo apt install default-jre-headless
```

## Config file Config文件 

The Java installation in Ubuntu ships a system-wide configuration tree under `/etc/java-<VERSION>-openjdk`. In Ubuntu Jammy 22.04 LTS, the default Java version is 11, so this directory will be `/etc/java-11/openjdk`. In that directory, the file that defines Java security settings, including cryptographic algorithms, is `/etc/java-11-openjdk/security/java.security`.
Ubuntu中的Java安装在 `/etc/java-<VERSION>-openjdk` 下提供了一个系统范围的配置树。在Ubuntu Jammy 22.04 LTS中，默认的Java版本是11，所以这个目录将是 `/etc/java-11/openjdk` 。在该目录中，定义Java安全设置（包括加密算法）的文件是 `/etc/java-11-openjdk/security/java.security` 。

This is a very large file, with many options and comments. Its structure is  simple, with configuration keys and their values. For crypto algorithms, we will be looking into the following settings:
这是一个非常大的文件，有许多选项和注释。它的结构很简单，有配置键和它们的值。对于加密算法，我们将研究以下设置： 

- `jdk.certpah.disabledAlgorithms`: Restrictions on algorithms and key lengths used in certificate path processing.
   `jdk.certpah.disabledAlgorithms` ：证书路径处理中使用的算法和密钥长度限制。
- `jdk.tls.disabledAlgorithms`: Restrictions on algorithms and key lengths used in SSL/TLS connections.
   `jdk.tls.disabledAlgorithms` ：SSL/TLS连接中使用的算法和密钥长度限制。

The list of restrictions has its own format which allows for constructs  that disable whole families of algorithms, key sizes, usage, and more.  The [`java.security` configuration file](https://git.launchpad.net/ubuntu/+source/openjdk-lts/tree/src/java.base/share/conf/security/java.security?h=applied/ubuntu/jammy-devel#n520) has comments explaining this syntax with some examples.
限制列表有自己的格式，允许禁用整个算法系列、密钥大小、用法等的构造。 `java.security` 配置文件中有注释，通过一些示例解释了这种语法。

Changes to these security settings can be made directly in the `/etc/java-11-openjdk/security/java.security` file, or in an alternate file that can be specified to a Java application by setting the `java.security.properties` value. For example, if your java application is called `myapp.java`, you can invoke it as shown below to specify an additional security properties file:
对这些安全设置的更改可以直接在 `/etc/java-11-openjdk/security/java.security` 文件中进行，也可以在通过设置 `java.security.properties` 值指定给Java应用程序的备用文件中进行。例如，如果您的java应用程序名为 `myapp.java` ，则可以如下所示调用它以指定附加的安全属性文件：

```bash
java -Djava.security.properties=file://$HOME/java.security
```

When using just one equals sign (“`=`”) as above, the settings from the specified file are appended to the existing ones. If, however, we use two equals signs:
当如上所述仅使用一个等号（“ `=` “）时，指定文件中的设置将附加到现有文件中。但是，如果我们使用两个等号：

```bash
java -Djava.security.properties==file://$HOME/java.security
```

Then the settings from `$HOME/java.security` completely override the ones from the main file at `/etc/java-11-openjdk/security/java.security`.
然后， `$HOME/java.security` 中的设置完全覆盖 `/etc/java-11-openjdk/security/java.security` 中主文件中的设置。

To disable the ability to specify an additional properties file in the command line, set the key `security.overridePropertiesFile` to `false` in `/etc/java-11-openjdk/security/java.security`.
要禁用在命令行中指定其他属性文件的功能，请在 `/etc/java-11-openjdk/security/java.security` 中将键 `security.overridePropertiesFile` 设置为 `false` 。

## Practical examples 实例 

Let’s see some practical examples of how we can use the configuration file to tweak the default cryptographic settings of a Java application.
让我们看一些实际的例子，看看如何使用配置文件来调整Java应用程序的默认加密设置。 

The examples will use the Java `keytool` utility for the client part, and a simple OpenSSL test server on  localhost for the server part. Since OpenSSL has its own separate  configuration, it won’t be affected by the changes we make to the Java  security settings.
这些示例将使用Java `keytool` 实用程序作为客户端部分，使用本地主机上的一个简单OpenSSL测试服务器作为服务器部分。由于OpenSSL有自己独立的配置，因此它不会受到我们对Java安全设置所做的更改的影响。

### Test setup 测试设置 

To use the test OpenSSL server, we will have to generate a certificate and key for it to use, and then import that into the Java Certificate  Authority (CA) database so it can be trusted.
要使用测试OpenSSL服务器，我们必须生成一个证书和密钥供它使用，然后将其导入Java证书颁发机构（CA）数据库，以便它可以被信任。 

First, generate a keypair for OpenSSL:
首先，为OpenSSL生成一个密钥对： 

```bash
openssl req -new -x509 -days 30 -nodes -subj "/CN=localhost" -out localhost.pem -keyout localhost.key
```

Now let’s import this new certificate into the system-wide CA database. Execute the following commands:
现在让我们将这个新证书导入到系统范围的CA数据库中。执行以下命令： 

```bash
sudo cp localhost.pem /usr/local/share/ca-certificates/localhost-test.crt
sudo update-ca-certificates
```

For our testing purposes, this is how we will launch our OpenSSL test server:
出于测试目的，我们将以以下方式启动OpenSSL测试服务器： 

```bash
openssl s_server -accept 4443 -cert localhost.pem -key localhost.key | grep ^CIPHER
```

This will show the cipher that was selected for each connection, as it occurs.
这将显示为每个连接选择的密码。 

The client part of our setup will be using the `keytool` utility that comes with Java, but any Java application that is capable  of using SSL/TLS should suffice. We will be running the client as below:
我们设置的客户端部分将使用Java附带的 `keytool` 实用程序，但任何能够使用SSL/TLS的Java应用程序都应该足够了。我们将运行客户端如下：

```bash
keytool -J-Djava.security.properties=file://$HOME/java.security -printcert -sslserver localhost:4443 > /dev/null;echo $?
```

These are the parameters:
这些是参数： 

- `-J-Djava.security.properties=...`
   This is used to point at the configuration file snippet that has our changes. It is NOT NEEDED if you are modifying `/etc/java-11-openjdk/security/java.security` instead.
   这用于指向包含我们更改的配置文件片段。如果您正在修改 `/etc/java-11-openjdk/security/java.security` ，则不需要。
- `-printcert -sslserver localhost:4443`
   Connect to a server on localhost (`-sslserver` is a parameter to `-printcert`, so we need the latter even though we are not interested in the certificate).
   连接到localhost上的服务器（ `-sslserver` 是 `-printcert` 的参数，所以我们需要后者，即使我们对证书不感兴趣）。

The rest is just to ignore all non-error output, and show us the exit status (`0` for success, anything else for an error).
剩下的就是忽略所有非错误输出，并向我们显示退出状态（ `0` 表示成功，其他表示错误）。

> **Note**: 注意：
>  `keytool` is not really intended as a tool to test SSL/TLS connections, but being part of the Java packaging makes it convenient and it’s enough for our  purposes.
>  `keytool` 实际上并不打算作为测试SSL/TLS连接的工具，但作为Java包的一部分使其非常方便，足以满足我们的目的。

Let’s see some examples now.
我们来看看一些例子。 

### Only use TLSv1.3 仅使用TLSv1.3 

Create `$HOME/java.security` with the following content:
使用以下内容创建 `$HOME/java.security` ：

```plaintext
jdk.tls.disabledAlgorithms=TLSv1, TLSv1.1, TLSv1.2, SSLv3, SSLv2
```

Notice that TLSv1.3 is absent.
请注意，TLSv1.3不存在。 

When you then run the `keytool` utility:
当您运行 `keytool` 实用程序时：

```bash
$ keytool -J-Djava.security.properties=file://$HOME/java.security -printcert -sslserver localhost:4443 > /dev/null;echo $?

0
```

The server should log:
服务器应记录： 

```bash
$ openssl s_server -accept 4443 -key localhost.key -cert localhost.pem   | grep ^CIPHER

CIPHER is TLS_AES_256_GCM_SHA384
```

That is a TLSv1.3 cipher. To really test that TLSv1.3 is the only protocol available, we can force some failures:
这是TLSv1.3密码。为了真正测试TLSv1.3是唯一可用的协议，我们可以强制执行一些失败： 

Force the client to try to use TLSv1.2:
强制客户端尝试使用TLSv1.2： 

```bash
$ keytool \
  -J-Djava.security.properties=file://$HOME/java.security \
  -J-Djdk.tls.client.protocols=TLSv1.2 \
  -printcert -sslserver localhost:4443

keytool error: java.lang.Exception: No certificate from the SSL server
```

Restart the server with the `no_tls1_3` option, disabling TLSv1.3, and run the client again as originally (without the extra TLSv1.2 option we added above):
使用 `no_tls1_3` 选项重新启动服务器，禁用TLSv1.3，然后像原来一样再次运行客户端（没有我们上面添加的额外TLSv1.2选项）：

**Server**: 服务器：

```bash
$ openssl s_server -accept 4443 -key localhost.key -cert localhost.pem -no_tls1_3

Using default temp DH parameters
ACCEPT
ERROR
40676E75B37F0000:error:0A000102:SSL routines:tls_early_post_process_client_hello:unsupported protocol:../ssl/statem/statem_srvr.c:1657:
shutting down SSL
CONNECTION CLOSED
```

**Client**: 客户：

```bash
$ keytool -J-Djava.security.properties=file://$HOME/java.security -printcert -sslserver localhost:4443

keytool error: java.lang.Exception: No certificate from the SSL server
```

To get a little bit more verbosity in the `keytool` output, you can add the `-v` option. Then, inside the traceback that we get back, we can see an error message about an SSL protocol version:
要在 `keytool` 输出中获得更多的详细信息，可以添加 `-v` 选项。然后，在我们返回的traceback中，我们可以看到关于SSL协议版本的错误消息：

```bash
$ keytool -J-Djava.security.properties=file://$HOME/java.security -printcert -sslserver localhost:4443  -v

keytool error: java.lang.Exception: No certificate from the SSL server
java.lang.Exception: No certificate from the SSL server
        at java.base/sun.security.tools.keytool.Main.doPrintCert(Main.java:2981)
        at java.base/sun.security.tools.keytool.Main.doCommands(Main.java:1292)
        at java.base/sun.security.tools.keytool.Main.run(Main.java:421)
        at java.base/sun.security.tools.keytool.Main.main(Main.java:414)
Caused by: javax.net.ssl.SSLHandshakeException: Received fatal alert: protocol_version
...
```

### Prevent a specific cipher 防止特定密码 

The [Java Security Standard Algorithm Names](https://docs.oracle.com/en/java/javase/11/docs/specs/security/standard-names.html) page lists the names of all the cryptographic algorithms recognised by  Java. If you want to prevent a specific algorithm from being used, you  can list it in the `java.security` file.
Java Security Standard Algorithm Names（Java安全标准算法名称）页列出了Java可识别的所有加密算法的名称。如果您想阻止使用特定的算法，可以在 `java.security` 文件中列出它。

In the previous example where we allowed only TLSv1.3 we saw that the negotiated algorithm was `TLS_AES_256_GCM_SHA384`. But what happens if we block it?
在前面的例子中，我们只允许TLSv1.3，我们看到协商的算法是 `TLS_AES_256_GCM_SHA384` 。但是如果我们阻止了它会发生什么？

Add `TLS_AES_256_GCM_SHA384` to `jdk.tls.disabledAlgorithms` in `$HOME/java.security` like this:
在 `$HOME/java.security` 中添加 `TLS_AES_256_GCM_SHA384` 到 `jdk.tls.disabledAlgorithms` ，如下所示：

```plaintext
jdk.tls.disabledAlgorithms=TLSv1, TLSv1.1, TLSv1.2, SSLv3, SSLv2, TLS_AES_256_GCM_SHA384
```

If we run our client now:
如果我们现在运行客户端： 

```bash
$ keytool -J-Djava.security.properties=file://$HOME/java.security -printcert -sslserver localhost:4443 > /dev/null; echo $?

0
```

The server will show the new selected cipher:
服务器将显示新选择的密码： 

```bash
$ openssl s_server -accept 4443 -key localhost.key -cert localhost.pem | grep ^CIPHER

CIPHER is TLS_AES_128_GCM_SHA256
```

## Blocking cipher “elements” 阻塞密码“元素” 

With TLSv1.3 ciphers, we must list the exact cipher name. With TLSv1.2  ciphers, however, there is a bit more flexibility and we can list just  an “element”.
对于TLSv1.3密码，我们必须列出确切的密码名称。然而，使用TLSv1.2密码，有更多的灵活性，我们可以只列出一个“元素”。 

For example, let’s check out a case where we only allow TLSv1.2 for simplicity by once again modifying `$HOME/java.security`:
例如，让我们检查一个情况，为了简单起见，我们只允许TLSv1.2，再次修改 `$HOME/java.security` ：

```plaintext
jdk.tls.disabledAlgorithms=TLSv1, TLSv1.1, TLSv1.3, SSLv2, SSLv3
```

When we run the client:
当我们运行客户端时： 

```bash
$ keytool -J-Djava.security.properties=file://$HOME/java.security -printcert -sslserver localhost:4443  > /dev/null; echo $?

0
```

The server reports: 服务器报告： 

```bash
$ openssl s_server -accept 4443 -key localhost.key -cert localhost.pem | grep ^CIPHER

CIPHER is ECDHE-RSA-AES256-GCM-SHA384
```

We can block just the AES256 component by using:
我们可以通过使用以下命令仅阻止AES 256组件： 

```plaintext
jdk.tls.disabledAlgorithms=TLSv1, TLSv1.1, TLSv1.3, SSLv2, SSLv3, AES_256_GCM
```

And now the server reports:
现在服务器报告： 

```bash
$ openssl s_server -accept 4443 -key localhost.key -cert localhost.pem | grep ^CIPHER

CIPHER is ECDHE-RSA-CHACHA20-POLY1305
```

## References 引用 

- Additional information on [Java’s Cryptographic Algorithms settings](https://www.java.com/en/configure_crypto.html)
  有关Java加密算法设置的其他信息
- Java Security [Standard Algorithm Names](https://docs.oracle.com/en/java/javase/12/docs/specs/security/standard-names.html)
  Java安全标准算法名称
- [Keytool upstream documentation
   Keytool上游文档](https://docs.oracle.com/en/java/javase/11/tools/keytool.html)
- [`java.security` file with comments](https://git.launchpad.net/ubuntu/+source/openjdk-lts/tree/src/java.base/share/conf/security/java.security?h=applied/ubuntu/jammy-devel#n520) – links to the section which explains the crypto algorithm restrictions)
  带注释的 `java.security` 文件-指向解释加密算法限制的部分的链接）

------

# BIND 9 DNSSEC cryptography selection BIND 9 DNSSEC加密选择 

Domain Name System Security Extensions (DNSSEC), which provides a set of  security features to DNS, is a broad topic. In this article, we will  briefly show DNSSEC validation happening on a `bind9` DNS server, and then introduce the topic of how we can disable certain  cryptographic algorithms from being used in this validation.
域名系统安全扩展（DNSSEC）为DNS提供了一组安全功能，是一个广泛的主题。在本文中，我们将简要介绍在 `bind9` DNS服务器上发生的DNSSEC验证，然后介绍如何在此验证中禁用某些加密算法。

## DNSSEC validation DNSSEC验证 

Out of the box, the BIND 9 DNS server is configured to try to use DNSSEC  whenever it’s available, doing all the validation checks automatically.  This is done via the `dnssec-validation` setting in `/etc/bind/named.conf.options`:
开箱即用，BIND 9 DNS服务器被配置为尝试使用DNSSEC，只要它可用，自动执行所有验证检查。这是通过 `/etc/bind/named.conf.options` 中的 `dnssec-validation` 设置完成的：

```plaintext
options {
    (...)
    dnssec-validation auto;
    (...)
};
```

This can be quickly checked with the help of `dig`. Right after you installed `bind9`, you can probe ask it about the `isc.org` domain:
这可以在 `dig` 的帮助下快速检查。安装 `bind9` 后，您可以探测并询问 `isc.org` 域：

```bash
$ dig @127.0.0.1 isc.org +dnssec +multiline

; <<>> DiG 9.18.12-0ubuntu0.22.04.1-Ubuntu <<>> @127.0.0.1 isc.org +dnssec +multiline
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 57669
;; flags: qr rd ra ad; QUERY: 1, ANSWER: 2, AUTHORITY: 0, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags: do; udp: 1232
; COOKIE: 71aa6b4e4ca6bb4b01000000643fee81edf0840b48d28d44 (good)
;; QUESTION SECTION:
;isc.org.		IN A

;; ANSWER SECTION:
isc.org.		300 IN A 149.20.1.66
isc.org.		300 IN RRSIG A 13 2 300 (
				20230510161711 20230410161439 27566 isc.org.
				EUA5QPEjtVC0scPsvf1c/EIBKHRpS8ektiWiOqk6nb3t
				JhJAt9uCr3e0KNAcc3WDU+wJzEvqDyJrlZoELqT/pQ== )

;; Query time: 740 msec
;; SERVER: 127.0.0.1#53(127.0.0.1) (UDP)
;; WHEN: Wed Apr 19 13:37:05 UTC 2023
;; MSG SIZE  rcvd: 183
```

We can see that a `RRSIG` DNSSEC record was returned, but the key information in this output is the `ad` flag near the top. That stands for “authenticated data”, and means that the DNSSEC records in the response were validated.
我们可以看到返回了 `RRSIG` DNSSEC记录，但此输出中的关键信息是顶部附近的 `ad` 标志。这代表“经过身份验证的数据”，意味着响应中的DNSSEC记录已经过验证。

To see an example where this verification fails, we can use the `www.dnssec-failed.org` domain, which is specially crafted for this:
要查看此验证失败的示例，我们可以使用 `www.dnssec-failed.org` 域，该域为此而特制：

```bash
$ dig @127.0.0.1 www.dnssec-failed.org +dnssec +multiline

; <<>> DiG 9.18.12-0ubuntu0.22.04.1-Ubuntu <<>> @127.0.0.1 www.dnssec-failed.org +dnssec +multiline
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: SERVFAIL, id: 56056
;; flags: qr rd ra; QUERY: 1, ANSWER: 0, AUTHORITY: 0, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags: do; udp: 1232
; COOKIE: 541f6c66a216acdb01000000643fef9ebb21307fee2ea0e3 (good)
;; QUESTION SECTION:
;www.dnssec-failed.org.	IN A

;; Query time: 1156 msec
;; SERVER: 127.0.0.1#53(127.0.0.1) (UDP)
;; WHEN: Wed Apr 19 13:41:50 UTC 2023
;; MSG SIZE  rcvd: 78
```

Here we see that:
在这里我们看到： 

- There is no `IN A` IP address shown in the reply
  回复中没有显示 `IN A` IP地址
- The status is `SERVFAIL` 状态为 `SERVFAIL` 
- There is no `ad` flag
  没有 `ad` 标志

In the `bind9` logs, we will see DNSSEC validation errors:
在 `bind9` 日志中，我们将看到DNSSEC验证错误：

```bash
$ journalctl -u named.service -n 10

Apr 19 13:41:50 j named[3018]: validating dnssec-failed.org/DNSKEY: no valid signature found (DS)
Apr 19 13:41:50 j named[3018]: no valid RRSIG resolving 'dnssec-failed.org/DNSKEY/IN': 68.87.76.228#53
Apr 19 13:41:50 j named[3018]: broken trust chain resolving 'www.dnssec-failed.org/A/IN': 68.87.85.132#53
(...)
```

We can run `dig` with the `+cd` command line parameter which disables this verification, but notice that still we don’t get the `ad` flag in the reply:
我们可以使用 `+cd` 命令行参数运行 `dig` ，禁用此验证，但请注意，我们仍然没有在回复中获得 `ad` 标志：

```bash
$ dig @127.0.0.1 www.dnssec-failed.org +dnssec +multiline +cd

; <<>> DiG 9.18.12-0ubuntu0.22.04.1-Ubuntu <<>> @127.0.0.1 www.dnssec-failed.org +dnssec +multiline +cd
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 42703
;; flags: qr rd ra cd; QUERY: 1, ANSWER: 3, AUTHORITY: 0, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags: do; udp: 1232
; COOKIE: 3d6a4f4ff0014bdc01000000643ff01c3229ed7d798c5f8d (good)
;; QUESTION SECTION:
;www.dnssec-failed.org.	IN A

;; ANSWER SECTION:
www.dnssec-failed.org.	7031 IN	A 68.87.109.242
www.dnssec-failed.org.	7031 IN	A 69.252.193.191
www.dnssec-failed.org.	7074 IN	RRSIG A 5 3 7200 (
				20230505145108 20230418144608 44973 dnssec-failed.org.
				R6/u+5Gv3rH93gO8uNvz3sb9ErQNuvFKu6W5rtUleXF/
				vkqJXbNe8grMuiV6Y+CNEP6jRBu0jOBPncb5cXbfcmfo
				CoVOjpsLySxt4D1EUl4yByWm2ZAdXRrk6A8SaldIdDv8
				9t+FguTdQrZv9Si+afKrLyC7L/mltXMllq3stDI= )

;; Query time: 0 msec
;; SERVER: 127.0.0.1#53(127.0.0.1) (UDP)
;; WHEN: Wed Apr 19 13:43:56 UTC 2023
;; MSG SIZE  rcvd: 287
```

## Restricting DNSSEC algorithms 限制DNSSEC算法 

It’s possible to limit the cryptographic algorithms used by BIND to validate DNSSEC records. This is done via two configuration settings, located  inside the `options { }` block of `/etc/named/named.conf.options`:
可以限制BIND使用的加密算法来验证DNSSEC记录。这是通过两个配置设置完成的，位于 `/etc/named/named.conf.options` 的 `options { }` 块内：

- `disable-algorithms "<domain>" { a; b; ... };`
   Disables the listed algorithms for the specified domain and all subdomains of it.
   禁用指定域及其所有子域的列出算法。
- `disable-ds-digests "<domain>" { a; b; ... };`
   Disables the listed digital signature digests for the specified domain and all subdomains of it.
   禁用指定域及其所有子域的列出的数字签名验证。

For example, the following disables `RSAMD5`, `DSA` and `GOST` for all zones:
例如，以下命令将对所有分区禁用 `RSAMD5` 、 `DSA` 和 `GOST` ：

```plaintext
disable-algorithms "." {
    RSAMD5;
    DSA;
};
disable-ds-digest "." {
    GOST;
};
```

The list of algorithm names can be obtained at [DNSSEC Algorithm Numbers](https://www.iana.org/assignments/dns-sec-alg-numbers/dns-sec-alg-numbers.xhtml), in the **Mnemonic** column of the **Available Formats** table. The algorithm number is also standardised, and is part of the DNSSEC records.
算法名称列表可以在“可用的DNS”表的“助记符”列中的DNSSEC算法编号处获得。算法编号也是标准化的，并且是DNSSEC记录的一部分。

For example, if we go back to the `dig` result from before where we inspected the `isc.org` domain, the `RRSIG` record had this (showing just the first line for brevity):
例如，如果我们回到之前检查 `isc.org` 域的 `dig` 结果，则 `RRSIG` 记录如下（为了简洁起见，仅显示第一行）：

```plaintext
isc.org.        300 IN RRSIG A 13 2 300 (
```

In that record, the number `13` is the algorithm number, and in this case it means the algorithm `ECDSAP256SHA256` was used.
在该记录中，编号 `13` 是算法编号，在这种情况下，它意味着使用了算法 `ECDSAP256SHA256` 。

Just to see how BIND would react to an algorithm being disabled, let’s temporarily add `ECDSAP256SHA256` to the list of disabled algorithms:
为了看看BIND对禁用算法的反应，让我们暂时将 `ECDSAP256SHA256` 添加到禁用算法的列表中：

```plaintext
disable-algorithms "." {
   RSAMD5;
   DSA;
   ECDSAP256SHA256;
};
```

And restart BIND: 然后重新启动BIND： 

```bash
sudo systemctl restart bind9.service
```

Now the `ad` flag is gone, meaning that this answer wasn’t validated:
现在 `ad` 标志消失了，这意味着这个答案没有被验证：

```bash
$ dig @127.0.0.1 isc.org +dnssec +multiline

; <<>> DiG 9.18.1-1ubuntu1-Ubuntu <<>> @127.0.0.1 isc.org +dnssec +multiline
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 43893
;; flags: qr rd ra; QUERY: 1, ANSWER: 2, AUTHORITY: 0, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags: do; udp: 1232
; COOKIE: 6527ce585598025d01000000643ff8fa02418ce38af13fa7 (good)
;; QUESTION SECTION:
;isc.org.               IN A

;; ANSWER SECTION:
isc.org.                300 IN A 149.20.1.66
isc.org.                300 IN RRSIG A 13 2 300 (
                                20230510161711 20230410161439 27566 isc.org.
                                EUA5QPEjtVC0scPsvf1c/EIBKHRpS8ektiWiOqk6nb3t
                                JhJAt9uCr3e0KNAcc3WDU+wJzEvqDyJrlZoELqT/pQ== )

;; Query time: 292 msec
;; SERVER: 127.0.0.1#53(127.0.0.1) (UDP)
;; WHEN: Wed Apr 19 14:21:46 UTC 2023
;; MSG SIZE  rcvd: 183
```

The logs only say there was no valid signature found:
日志只说没有找到有效的签名： 

```plaintext
Apr 19 14:23:01 j-bind9 named[2786]: validating isc.org/A: no valid signature found
```

Note this is different from rejecting the response: it just means that this  response is being treated as if it didn’t have any DNSSEC components in  it, or in other words, it’s treated as “insecure”.
请注意，这与拒绝响应不同：它只是意味着该响应被视为其中没有任何DNSSEC组件，或者换句话说，它被视为“不安全”。 

In general, as always with cryptography, be careful with which algorithms  you decide to disable and remove from DNSSEC validation, as such errors  can be hard to diagnose. To help with troubleshooting, the Internet  Systems Consortium (ISC) has published a very extensive DNSSEC guide,  which contains a detailed troubleshooting section (see below).
一般来说，与加密一样，要小心决定禁用哪些算法并从DNSSEC验证中删除，因为这些错误可能很难诊断。为了帮助进行故障排除，Internet Systems Consortium（ISC）发布了一个非常广泛的DNSSEC指南，其中包含详细的故障排除部分（见下文）。 

> **Note**: 注意：
>  Remember now to remove the disabling of `ECDSAP256SHA256` from `/etc/bind/named.conf.options` and restart BIND 9. This change was just a quick test!
>  记住现在从 `/etc/bind/named.conf.options` 中删除 `ECDSAP256SHA256` 的禁用并重新启动BIND 9。这个变化，只是一个快速的测试！

## References 引用 

- [ISC’s DNSSEC Guide ISC的DNSSEC指南](https://bind9.readthedocs.io/en/v9.18.14/dnssec-guide.html)
- [DNSSEC troubleshooting section of the ISC DNSSEC guide
   ISC DNSSEC指南的DNSSEC故障排除部分](https://bind9.readthedocs.io/en/v9.18.14/dnssec-guide.html#basic-dnssec-troubleshooting)
- [Standard algorithms used for DNSSEC
   用于DNSSEC的标准算法](https://www.iana.org/assignments/dns-sec-alg-numbers/dns-sec-alg-numbers.xhtml)

------

# OpenSSH crypto configuration OpenSSH加密配置 

Establishing an SSH connection to a remote service involves multiple stages. Each  one of these stages will use some form of encryption, and there are  configuration settings that control which cryptographic algorithms can  be used at each step.
建立到远程服务的SSH连接涉及多个阶段。这些阶段中的每一个都将使用某种形式的加密，并且有配置设置来控制每个步骤可以使用哪些加密算法。 

The default selection of algorithms for each stage should be good enough  for the majority of deployment scenarios. Sometimes, however, a  compliance rule, or a set of legacy servers, or something else, requires a change in this selection. Perhaps a legacy system or piece of  hardware that is still in production is not compatible with the current  encryption schemes and requires legacy algorithms to be enabled again.  Or a compliance rule that isn’t up-to-date with the current crypto  standards doesn’t allow a more advanced cipher.
每个阶段的默认算法选择对于大多数部署场景来说应该足够好。但是，有时候，合规性规则、一组遗留服务器或其他东西需要更改此选择。可能仍在生产中的遗留系统或硬件与当前的加密方案不兼容，需要再次启用遗留算法。或者，不符合当前加密标准的合规规则不允许更高级的密码。 

> **WARNING**: ：
>  Be careful when restricting cryptographic algorithms in SSH, specially  on the server side. You can inadvertently lock yourself out of a remote  system!
>  在SSH中限制加密算法时要小心，特别是在服务器端。您可能会无意中将自己锁定在远程系统之外！

## Algorithm configuration general rules 算法配置一般规则 

Most of the configuration options that take a list of cryptographic  algorithms follow a defined set of rules. The first algorithm in the  list (that the **client** offers to the server) that matches an offer from the server, is what will be selected. The rules are as follows:
大多数采用加密算法列表的配置选项都遵循一组已定义的规则。列表中的第一个算法（客户端提供给服务器）匹配来自服务器的报价，将被选择。规则如下：

- The lists are algorithm names separated by commas. For example, `Ciphers aes128-gcm@openssh.com,aes256-gcm@openssh.com` will replace the current set of ciphers with the two named algorithms.
  这些列表是用逗号分隔的算法名称。例如， `Ciphers aes128-gcm@openssh.com,aes256-gcm@openssh.com` 将用两个命名算法替换当前密码集。
- Instead of specifying the full list, which will replace the existing default  one, some manipulations are allowed. If the list starts with:
  代替指定完整列表，这将取代现有的默认列表，允许一些操作。如果列表以以下开头： 
  - **`+`**
     The specified algorithm(s) will be appended to the end of the default set. For example, `MACs +hmac-sha2-512,hmac-sha2-256` will append *both* Message Authentication Code (MAC) algorithms to the end of the current set.
     指定的算法将附加到默认集的末尾。例如， `MACs +hmac-sha2-512,hmac-sha2-256` 会将两个消息验证码（MAC）算法都附加到当前集合的末尾。
  - **`-`**
     The specified algorithm(s) will be removed from the default set. For example, `KexAlgorithms -diffie-hellman-group1-sha1,diffie-hellman-group14-sha1` will remove *both* key exchange algorithms from the current set.
     指定的算法将从默认设置中删除。例如， `KexAlgorithms -diffie-hellman-group1-sha1,diffie-hellman-group14-sha1` 将从当前集合中删除两个密钥交换算法。
  - **`^`**
     The specified ciphers will be placed at the beginning of the default set. For example, `PubkeyAcceptedAlgorithms ^ssh-ed25519,ecdsa-sha2-nistp256` will move *both* signature algorithms to the start of the set.
     指定的密码将放在默认密码集的开头。例如， `PubkeyAcceptedAlgorithms ^ssh-ed25519,ecdsa-sha2-nistp256` 会将两个签名算法都移动到集合的开头。
  - Wildcards (**`\*`**) are also allowed, but be careful to not inadvertently include or exclude something that wasn’t intended.
    通配符（ `*` ）也是允许的，但要注意不要无意中包含或排除一些不想要的东西。

With rare exceptions, the list of algorithms can be queried by running `ssh -Q <config>`, where `<config>` is the configuration setting name. For example, `ssh -Q ciphers` will show the available list of ciphers.
除了极少数例外情况，可以通过运行 `ssh -Q <config>` 查询算法列表，其中 `<config>` 是配置设置名称。例如， `ssh -Q ciphers` 将显示可用的密码列表。

> **Note**: 注意：
>  The output of the `ssh -Q <name>` command will not take into consideration the configuration changes that may have been made. It cannot therefore be used to test the crypto  configuration changes.
>  `ssh -Q <name>` 命令的输出不会考虑可能已进行的配置更改。因此，它不能用于测试加密配置更改。

## Configuration settings 配置设置 

It’s not the goal of this documentation to repeat the excellent upstream  documentation (see the References section at the end of this page).  Instead, we will show the configuration options, and some examples of  how to use them.
本文档的目的不是重复优秀的上游文档（请参阅本页末尾的参考资料部分）。相反，我们将展示配置选项，以及如何使用它们的一些示例。 

Here are the configuration settings that control the cryptographic  algorithms selection. Unless otherwise noted, they apply to both the  server and the client.
下面是控制加密算法选择的配置设置。除非另有说明，它们适用于服务器和客户端。 

- `Ciphers`
   List of symmetric ciphers. Examples include `aes256-ctr` and `chacha20-poly1305@openssh.com`.
   对称密码列表。示例包括 `aes256-ctr` 和 `chacha20-poly1305@openssh.com` 。
- `MACs`
   List of Message Authentication Code algorithms, used for data integrity protection. The `-etm` versions calculate the MAC after encryption and are considered safer. Examples include `hmac-sha2-256` and `hmac-sha2-512-etm@openssh.com`.
   用于数据完整性保护的消息验证码算法列表。 `-etm` 版本在加密后计算MAC，被认为更安全。示例包括 `hmac-sha2-256` 和 `hmac-sha2-512-etm@openssh.com` 。
- `GSSAPIKexAlgorithms`
   This option is not available in OpenSSH upstream, and is [provided via a patch](https://git.launchpad.net/ubuntu/+source/openssh/tree/debian/patches/gssapi.patch?h=applied/ubuntu/jammy-devel) that Ubuntu and many other Linux Distributions carry. It lists the key  exchange (kex) algorithms that are offered for Generic Security Services Application Program Interface (GSSAPI) key exchange, and only applies  to connections using GSSAPI. Examples include `gss-gex-sha1-` and `gss-group14-sha256-`.
   此选项在OpenSSH上游中不可用，并且通过Ubuntu和许多其他Linux发行版携带的补丁提供。它列出了为通用安全服务应用程序接口（GSSAPI）密钥交换提供的密钥交换（kex）算法，并且仅适用于使用GSSAPI的连接。示例包括 `gss-gex-sha1-` 和 `gss-group14-sha256-` 。
- `KexAlgorithms`
   List of available key exchange (kex) algorithms. Examples include `curve25519-sha256` and `sntrup761x25519-sha512@openssh.com`.
   可用的密钥交换（Kex）算法列表。示例包括 `curve25519-sha256` 和 `sntrup761x25519-sha512@openssh.com` 。
- `HostKeyAlgorithms`
   This is a **server-only** configuration option. It lists the available host key signature algorithms that the server offers. Examples include `ssh-ed25519-cert-v01@openssh.com` and `ecdsa-sha2-nistp521-cert-v01@openssh.com`.
   这是一个仅限服务器的配置选项。它列出了服务器提供的可用主机密钥签名算法。示例包括 `ssh-ed25519-cert-v01@openssh.com` 和 `ecdsa-sha2-nistp521-cert-v01@openssh.com` 。
- `PubkeyAcceptedAlgorithms`
   List of signature algorithms that will be accepted for public key authentication. Examples include `ssh-ed25519-cert-v01@openssh.com` and `rsa-sha2-512-cert-v01@openssh.com`.
   公钥身份验证将接受的签名算法列表。示例包括 `ssh-ed25519-cert-v01@openssh.com` 和 `rsa-sha2-512-cert-v01@openssh.com` 。
- `CASignatureAlgorithms`
   List of algorithms that certificate authorities (CAs) are allowed to use to sign certificates. Certificates signed using any other algorithm  will not be accepted for public key or host-based authentication.  Examples include `ssh-ed25519` and `ecdsa-sha2-nistp384`.
   允许证书颁发机构（CA）用于签名证书的算法列表。公钥或基于主机的身份验证不接受使用任何其他算法签名的证书。示例包括 `ssh-ed25519` 和 `ecdsa-sha2-nistp384` 。

To check what effect a configuration change has on the server, it’s helpful to use the `-T` parameter and `grep` the output for the configuration key you want to inspect. For example, to check the current value of the `Ciphers` configuration setting after having set `Ciphers ^3des-cbc` in `sshd_config`:
要检查配置更改对服务器的影响，使用 `-T` 参数和 `grep` 您想要检查的配置密钥的输出会很有帮助。例如，在 `sshd_config` 中设置 `Ciphers ^3des-cbc` 后，检查 `Ciphers` 配置设置的当前值：

```console
$ sudo sshd -T | grep ciphers

ciphers 3des-cbc,chacha20-poly1305@openssh.com,aes128-ctr,aes192-ctr,aes256-ctr,aes128-gcm@openssh.com,aes256-gcm@openssh.com
```

The output will include changes made to the configuration key. There is no need to restart the service.
输出将包括对配置键所做的更改。不需要重新启动服务。 

## OpenSSH examples OpenSSH示例 

Here are some examples of how the cryptographic algorithms can be selected in OpenSSH.
下面是一些如何在OpenSSH中选择加密算法的示例。 

### Which cipher was used? 使用了哪种密码？ 

One way to examine which algorithm was selected is to add the `-v` parameter to the `ssh` client.
检查选择了哪种算法的一种方法是将 `-v` 参数添加到 `ssh` 客户端。

For example, assuming password-less public key authentication is being used (so no password prompt), we can use this command to initiate the  connection and exit right away:
例如，假设正在使用无密码公钥身份验证（因此没有密码提示），我们可以使用此命令启动连接并立即退出： 

```console
$ ssh -v <server> exit 2>&1 | grep "cipher:"

debug1: kex: server->client cipher: chacha20-poly1305@openssh.com MAC: <implicit> compression: none
debug1: kex: client->server cipher: chacha20-poly1305@openssh.com MAC: <implicit> compression: none
```

In the above case, the `chacha20` cipher was automatically selected. We can influence this decision and only offer one algorithm:
在上述情况下，自动选择 `chacha20` 密码。我们可以影响这个决定，只提供一个算法：

```console
$ ssh -v -c aes128-ctr <server> exit 2>&1 | grep "cipher:"

debug1: kex: server->client cipher: aes128-ctr MAC: umac-64-etm@openssh.com compression: none
debug1: kex: client->server cipher: aes128-ctr MAC: umac-64-etm@openssh.com compression: none
```

For the other stages in the `ssh` connection, like key exchange, or public key authentication, other expressions for the `grep` command have to be used. In general, it will all be visible in the full `-v` output.
对于 `ssh` 连接中的其他阶段，如密钥交换或公钥认证，必须使用 `grep` 命令的其他表达式。一般来说，它都将在完整的 `-v` 输出中可见。

### Remove AES 128 from server 从服务器中删除AES 128 

Let’s configure an OpenSSH server to only offer the AES 256 bit variant of symmetric ciphers for an `ssh` connection.
让我们配置一个OpenSSH服务器，只为 `ssh` 连接提供对称密码的AES 256位变体。

First, let’s see what the default is:
首先，让我们看看默认值是什么： 

```console
$ sudo sshd -T | grep ciphers

ciphers chacha20-poly1305@openssh.com,aes128-ctr,aes192-ctr,aes256-ctr,aes128-gcm@openssh.com,aes256-gcm@openssh.com
```

Now let’s make our change. On the server, we can edit `/etc/ssh/sshd_config` and add this line:
现在让我们做出改变。在服务器上，我们可以编辑 `/etc/ssh/sshd_config` 并添加这一行：

```plaintext
Ciphers -aes128*
```

And then check what is left:
然后看看剩下的是什么： 

```bash
$ sudo sshd -T | grep ciphers

ciphers chacha20-poly1305@openssh.com,aes192-ctr,aes256-ctr,aes256-gcm@openssh.com
```

To activate the change, `ssh` has to be restarted:
要激活更改，必须重新启动 `ssh` ：

```bash
$ sudo systemctl restart ssh.service
```

After we restart the service, clients will no longer be able to use AES 128 to connect to it:
在我们重新启动服务后，客户端将无法再使用AES 128连接到它： 

```console
$ ssh -c aes128-ctr <server>

Unable to negotiate with 10.0.102.49 port 22: no matching cipher found. Their offer: chacha20-poly1305@openssh.com,aes192-ctr,aes256-ctr,aes256-gcm@openssh.com
```

### Prioritise AES 256 on the client 在客户端上优先考虑AES 256 

If we just want to prioritise a particular cipher, we can use the “`^`” character to move it to the front of the list, without disabling any other cipher:
如果我们只是想优先考虑一个特定的密码，我们可以使用“ `^` “字符将其移动到列表的前面，而不禁用任何其他密码：

```console
$ ssh -c ^aes256-ctr -v <server> exit 2>&1 | grep "cipher:"

debug1: kex: server->client cipher: aes256-ctr MAC: umac-64-etm@openssh.com compression: none
debug1: kex: client->server cipher: aes256-ctr MAC: umac-64-etm@openssh.com compression: none
```

In this way, if the server we are connecting to does not support AES 256,  the negotiation will pick up the next one from the list. If we do that  on the server via `Ciphers -aes256*`, this is what the same client, with the same command line, now reports:
这样，如果我们连接的服务器不支持AES 256，协商将从列表中选择下一个。如果我们通过 `Ciphers -aes256*` 在服务器上这样做，这是同一个客户端，使用相同的命令行，现在报告：

```console
$ ssh -c ^aes256-ctr -v <server> exit 2>&1 | grep "cipher:"

debug1: kex: server->client cipher: chacha20-poly1305@openssh.com MAC: <implicit> compression: none
debug1: kex: client->server cipher: chacha20-poly1305@openssh.com MAC: <implicit> compression: none
```

## References 引用 

- [OpenSSH upstream documentation index
   OpenSSH上游文档索引](https://www.openssh.com/manual.html)
- [Ubuntu `sshd_config` man page Ubuntu `sshd_config` 手册页](https://manpages.ubuntu.com/manpages/jammy/man5/sshd_config.5.html)
- [Ubuntu `ssh_config` man page Ubuntu `ssh_config` 手册页](https://manpages.ubuntu.com/manpages/jammy/man5/ssh_config.5.html)

------

# Troubleshooting TLS/SSL 

Debugging TLS/SSL connections and protocols can be daunting due to their complexity. Here are some troubleshooting tips.
TLS/SSL连接和协议由于其复杂性而令人生畏。以下是一些故障排除提示。 

## Separate the client and server 分离客户端和服务器 

Whenever testing TLS/SSL connections over the network, it’s best to really  separate the client and the server. Remember that the crypto library  configuration file is read by the library, not just by a server or a  client. It’s read by both. Therefore having separate systems acting as  clients and servers, with their own configuration files, makes things  simpler to analyse.
无论何时在网络上测试TLS/SSL连接，最好将客户端和服务器真正分开。请记住，加密库配置文件由库读取，而不仅仅是由服务器或客户端读取。它被两个人阅读。因此，使用独立的系统作为客户端和服务器，并使用自己的配置文件，可以使分析变得更简单。 

## Tools 工具 

Here are some tools to help troubleshooting a TLS/SSL configuration.
下面是一些帮助解决TLS/SSL配置问题的工具。 

### OpenSSL server and client apps OpenSSL服务器和客户端应用程序 

The OpenSSL server and client tools are very handy to quickly bring up a  server with a selection of ciphers and protocols and test it with a  client. Being part of OpenSSL, these tools will also initialise the  library defaults directly from the OpenSSL config file, so they are very useful to test your configuration changes.
OpenSSL服务器和客户端工具非常方便，可以快速启动一个带有密码和协议选择的服务器，并使用客户端对其进行测试。作为OpenSSL的一部分，这些工具还将直接从OpenSSL配置文件初始化库默认值，因此它们对于测试您的配置更改非常有用。 

To bring up an OpenSSL server, a certificate with a private key is needed. There are many ways to generate a pair, and here is a quick one:
要启动OpenSSL服务器，需要一个带有私钥的证书。有很多方法可以生成一对，这里有一个快速的方法： 

```bash
$ openssl req -new -x509 -nodes -days 30 -out myserver.pem -keyout myserver.key
```

Answer the questions as you prefer, but the one that needs special attention is the `commonName` (`CN`) one, which should match the hostname of this server. Then bring up the OpenSSL server with this command:
根据您的喜好回答问题，但需要特别注意的是 `commonName` （ `CN` ）问题，它应该与此服务器的主机名匹配。然后使用以下命令启动OpenSSL服务器：

```bash
$ openssl s_server -cert myserver.pem -key myserver.key
```

That will bring up a TLS/SSL server on port 4433. Extra options that can be useful:
这将在端口4433上启动TLS/SSL服务器。可能有用的额外选项： 

- `-port N`: Set a port number. Remember that ports below 1024 require root privileges, so use `sudo` if that’s the case.
   `-port N` ：设置端口号。请记住，低于1024的端口需要root权限，因此在这种情况下使用 `sudo` 。
- `-www`: Will send back a summary of the connection information, like ciphers used, protocols, etc.
   `-www` ：将发送回连接信息的摘要，如使用的密码，协议等。
- `-tls1_2`, `-tls1_3`, `-no_tls1_3`, `-no_tls1_2`: Enable only the mentioned protocol version, or, with the `no_` prefix variant, disable it.
   `-tls1_2` 、 `-tls1_3` 、 `-no_tls1_3` 、 `-no_tls1_2` ：仅启用所提及的协议版本，或使用 `no_` 前缀变体禁用该版本。
- `-cipher <string>`: Use the specified cipher string for TLS1.2 and lower.
   `-cipher <string>` ：使用TLS1.2及更低版本的指定密码字符串。
- `-ciphersuite <string>`: Use the specified string for TLS1.3 ciphers.
   `-ciphersuite <string>` ：使用指定的字符串作为TLS 1.3密码。

The client connection tool can be used like this when connecting to `server`:
客户端连接工具在连接到 `server` 时可以这样使用：

```bash
$ echo | openssl s_client -connect server:port 2>&1 | grep ^New
```

That will generally show the TLS version used, and the selected cipher:
这通常会显示所使用的TLS版本和所选密码： 

```console
$ echo | openssl s_client -connect j-server.lxd:443 2>&1  | grep ^New
New, TLSv1.3, Cipher is TLS_AES_256_GCM_SHA384
```

The ciphers and protocols can also be selected with the same command line options as the server:
也可以使用与服务器相同的命令行选项选择密码和协议： 

```console
$ echo | openssl s_client -connect j-server.lxd:443 -no_tls1_3 2>&1  | grep ^New
New, TLSv1.2, Cipher is ECDHE-RSA-AES256-GCM-SHA384

$ echo | openssl s_client -connect j-server.lxd:443 -no_tls1_3 2>&1 -cipher DEFAULT:-AES256 | grep ^New
New, TLSv1.2, Cipher is ECDHE-RSA-CHACHA20-POLY1305
```

### The `sslscan` tool `sslscan` 工具

The `sslscan` tool comes from a package with the same name, and it will scan a server and list the supported algorithms and protocols. It’s super useful for  determining if your configuration has really disabled or enabled a  particular cipher or TLS version.
 `sslscan` 工具来自一个同名的包，它将扫描服务器并列出支持的算法和协议。它对于确定您的配置是否真的禁用或启用了特定的密码或TLS版本非常有用。

To use the tool, point it at the server you want to scan:
要使用该工具，请将其指向要扫描的服务器： 

```bash
$ sslscan j-server.lxd
```

And you will get a report of the ciphers and algorithms supported by that server. [Consult its manpage](https://manpages.ubuntu.com/manpages/jammy/man1/sslscan.1.html) for more details.
您将获得该服务器支持的密码和算法的报告。更多细节请参考其手册页。

## References 引用 

- [OpenSSL s_server](https://manpages.ubuntu.com/manpages/kinetic/en/man1/openssl-s_server.1ssl.html)
- [OpenSSL s_client](https://manpages.ubuntu.com/manpages/kinetic/en/man1/openssl-s_client.1ssl.html)
- [sslscan ssl扫描](https://manpages.ubuntu.com/manpages/jammy/man1/sslscan.1.html)
- [https://badssl.com](https://badssl.com/): excellent website that can be used to test a client against a multitude of certificates, algorithms, key sizes, protocol versions, and more.
   https://badssl.com

