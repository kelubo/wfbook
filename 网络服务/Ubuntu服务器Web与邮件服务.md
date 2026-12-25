# Ubuntu 服务器 Web 与邮件服务
# Web服务器简介 

Web servers are used to serve web pages requested by client computers.  Clients typically request and view web pages using web browser  applications such as Firefox, Opera, Chromium, or Internet Explorer.
Web服务器用于为客户端计算机请求的网页提供服务。客户端通常使用Web浏览器应用程序（如Firefox、Opera、Chromium或Internet Explorer）请求和查看网页。 

If you’re new to web servers, see this page for more information [on the key concepts](https://ubuntu.com/server/docs/about-web-servers).
如果您是Web服务器新手，请参阅此页面以了解有关关键概念的更多信息。

## Squid proxy server Squid代理服务器 

Squid is a popular, open-source, proxy caching server that can help optimise  network efficiency and improve response times by saving local copies of  frequently accessed content. Read more [about Squid proxy servers](https://ubuntu.com/server/docs/about-squid-proxy-servers) and what they can do, or find out [how to install a Squid server](https://ubuntu.com/server/docs/how-to-install-a-squid-server).
Squid是一个流行的开源代理缓存服务器，可以通过保存频繁访问内容的本地副本来帮助优化网络效率并缩短响应时间。阅读更多关于Squid代理服务器及其功能的信息，或者了解如何安装Squid服务器。

## LAMP 灯 

LAMP installations (Linux + Apache + MySQL + PHP/Perl/Python) are a popular  setup for Ubuntu servers. Linux provides the operating system, while the rest of the stack is composed of a web server, a database server, and a scripting language.
LAMP安装（Linux + Apache + MySQL + PHP/Perl/Python）是Ubuntu服务器的流行设置。Linux提供操作系统，而堆栈的其余部分由Web服务器、数据库服务器和脚本语言组成。 

One advantage of LAMP is the substantial flexibility it provides for  combining different web server, database, and scripting languages.  Popular substitutes for MySQL include PostgreSQL and SQLite. Python,  Perl, and Ruby are also frequently used instead of PHP. Apache can be  replaced by Nginx, Cherokee and Lighttpd.
LAMP的一个优点是它为组合不同的Web服务器、数据库和脚本语言提供了很大的灵活性。MySQL的流行替代品包括PostgreSQL和SQLite。Python、Perl和Ruby也经常被用来代替PHP。Apache可以被Nginx、切罗基和Lighttpd取代。 

In this documentation, we can show you how to [get started with LAMP](https://ubuntu.com/server/docs/get-started-with-lamp-applications) quickly, but also how to separately install and configure some of the different tooling options in the classic LAMP stack.
在本文档中，我们将向您展示如何快速开始使用LAMP，以及如何单独安装和配置经典LAMP堆栈中的一些不同工具选项。

### Web server Web服务器 

Apache is the most commonly used web server on Linux systems, and the current  version is Apache2. It is robust, reliable, and highly configurable.  This set of guides will show you:
Apache是Linux系统上最常用的Web服务器，目前的版本是Apache2。它强大、可靠且高度可配置。这套指南将向您展示： 

- [How to install and configure Apache2
   如何安装和配置Apache 2](https://ubuntu.com/server/docs/how-to-install-apache2)
- [How to configure Apache2 for your needs
   如何根据您的需求配置Apache2](https://ubuntu.com/server/docs/how-to-configure-apache2-settings)
- [How to extend Apache2’s functionality with modules
   如何使用模块扩展Apache2的功能](https://ubuntu.com/server/docs/how-to-use-apache2-modules)

Nginx is a popular alternative web server also widely used on Linux, with a  focus on static file serving performance, ease of configuration, and use as both a web server and reverse proxy server.
Nginx是一种流行的替代Web服务器，也广泛用于Linux，专注于静态文件服务性能，易于配置，并用作Web服务器和反向代理服务器。 

- [How to install Nginx
   如何安装Nginx](https://ubuntu.com/server/docs/how-to)
- [How to configure Nginx
   如何配置Nginx](https://ubuntu.com/server/docs/how-to-configure-nginx)
- [How to use Nginx modules
   如何使用Nginx模块](https://ubuntu.com/server/docs/how-to-use-nginx-modules)

### Database server 数据库服务器 

The database server, when included in the LAMP stack, allows data for web  applications to be stored and managed. MySQL is one of the most popular  open source Relational Database Management Systems (RDBMS) available,  and you can find out in this guide [how to install MySQL](https://ubuntu.com/server/docs/install-and-configure-a-mysql-server) – or [PostgreSQL](https://ubuntu.com/server/docs/install-and-configure-postgresql), as another popular alternative.
当数据库服务器包含在LAMP堆栈中时，它允许存储和管理Web应用程序的数据。MySQL是最流行的开源关系数据库管理系统（RDBMS）之一，您可以在本指南中找到如何安装MySQL或PostgreSQL，作为另一种流行的替代方案。

### Scripting languages 脚本语言 

Server-side scripting languages allow for the creation of dynamic web content,  processing of web forms, and interacting with databases (amongst other  crucial tasks). PHP is most often used, and we can show you [how to install PHP](https://ubuntu.com/server/docs/how-to-install-and-configure-php), or if you prefer, we can show you [how to install Ruby on Rails](https://ubuntu.com/server/docs/how-to-install-and-configure-ruby-on-rails).
服务器端脚本语言允许创建动态Web内容、处理Web表单以及与数据库交互（以及其他关键任务）。PHP是最常用的，我们可以告诉你如何安装PHP，或者如果你愿意，我们可以告诉你如何安装Ruby on Rails。

Whichever scripting language you choose, you will need to have installed and  configured your web and database servers beforehand.
无论选择哪种脚本语言，都需要事先安装和配置Web和数据库服务器。 

### LAMP applications 灯应用 

Once your LAMP stack is up-and-running, you’ll need some applications to use with it. Some popular LAMP applications include wikis, management  software such as phpMyAdmin, and Content Management Systems (CMSs) like  WordPress. These guides will show you how to install and configure [phpMyAdmin](https://ubuntu.com/server/docs/how-to-install-and-configure-phpmyadmin) and [WordPress](https://ubuntu.com/server/docs/how-to-install-and-configure-wordpress) as part of your LAMP stack.
一旦您的LAMP堆栈启动并运行，您将需要一些应用程序来使用它。一些流行的LAMP应用程序包括wiki，管理软件（如phpMyAdmin）和内容管理系统（CMS）（如WordPress）。这些指南将向您展示如何安装和配置phpMyAdmin和WordPress作为LAMP堆栈的一部分。

------

# Introduction to mail services 邮件服务简介 

The process of getting an email from one person to another over a network  or the Internet involves many systems working together. Each of these  systems must be correctly configured for the process to work.
通过网络或Internet从一个人向另一个人发送电子邮件的过程涉及许多系统的协同工作。这些系统中的每一个都必须正确配置，以便流程正常工作。 

The sender uses a *Mail User Agent* (MUA), or email client, to send the message through one or more *Mail Transfer Agents* (MTA), the last of which will hand it off to a *Mail Delivery Agent* (MDA) for delivery to the recipient’s mailbox, from which it will be  retrieved by the recipient’s email client, usually via a POP3 or IMAP  server.
发件人使用邮件用户代理（MUA）或电子邮件客户端，通过一个或多个邮件传输代理（MTA）发送消息，最后一个将其移交给邮件传递代理（MDA）以传递到收件人的邮箱，收件人的电子邮件客户端通常通过POP3或IMAP服务器从邮箱中检索消息。

## Mail User Agent 邮件用户代理 

- **Thunderbird 雷鸟**
   The default MUA used by Ubuntu is [Thunderbird](https://www.thunderbird.net/). It comes pre-installed on all Ubuntu machines from Ubuntu 16.04 LTS (Xenial) onwards.
   Ubuntu使用的默认MUA是Thunderbird。它预装在Ubuntu 16.04 LTS（Xenial）以上的所有Ubuntu机器上。

  If you need to install Thunderbird manually, [this short guide](https://snapcraft.io/install/thunderbird/ubuntu) will walk you through the steps.
  如果你需要手动安装Thunderbird，这个简短的指南将引导你完成步骤。

## Mail Transfer Agent 邮件传输代理 

- **Postfix**
   On Ubuntu, [Postfix](https://www.postfix.org/) is the default supported MTA. It aims to be fast and secure, with flexibility in administration. It is compatible with the [sendmail](https://www.authsmtp.com/sendmail/index.html) MTA.
   在Ubuntu上，Postfix是默认支持的MTA。它的目标是快速和安全，管理灵活。它与Sendmail MTA兼容。

  This guide explains [how to install and configure Postfix](https://ubuntu.com/server/docs/install-and-configure-postfix), including how to configure SMTP for secure communications.
  本指南介绍如何安装和配置Postfix，包括如何配置SMTP以实现安全通信。

- **Exim4**
   [Exim4](https://www.exim.org/) was developed at the University of Cambridge for use on Unix systems  connected to the Internet. Exim can be installed in place of sendmail,  although its configuration is quite different.
   Exim 4是由剑桥大学开发的，用于连接到Internet的Unix系统。sendmail可以被安装在sendmail的位置，尽管它的配置有很大的不同。

  This guide explains [how to install and configure Exim4](https://ubuntu.com/server/docs/install-and-configure-exim4) on Ubuntu.
  本指南介绍如何在Ubuntu上安装和配置Exim4。

## Mail Delivery Agent 邮件递送代理 

- **Dovecot**
   [Dovecot](https://www.dovecot.org/) is an MDA written with security primarily in mind. It supports the [mbox](https://en.wikipedia.org/wiki/Mbox) and [Maildir](https://en.wikipedia.org/wiki/Maildir) mailbox formats.
   Dovecot是一个主要考虑安全性编写的MDA。它支持mbox和Maildir邮箱格式。

  This guide explains [how to set up Dovecot](https://ubuntu.com/server/docs/install-and-configure-dovecot) as an IMAP or POP3 server.
  本指南介绍如何将Dovecot设置为IMAP或POP3服务器。

# About web servers 关于Web服务器 

The primary function of a **web server** is to store, process and deliver **web pages** to clients. The clients communicate with the server by sending HTTP requests.
Web服务器的主要功能是存储、处理和向客户端提供网页。客户端通过发送HTTP请求与服务器通信。

Clients, mostly via **web browsers**, request specific resources and the server responds with the content of  that resource (or an error message). The response is usually a web page  in the form of HTML documents – which may include images, style sheets,  scripts, and text.
客户端（主要是通过Web浏览器）请求特定的资源，服务器用该资源的内容（或错误消息）进行响应。响应通常是HTML文档形式的网页，其中可能包括图像、样式表、脚本和文本。

## URLs 网址 

Users enter a Uniform Resource Locator (URL) to point to a web server by  means of its Fully Qualified Domain Name (FQDN) and a path to the  required resource. For example, to view the home page of the [Ubuntu Web site](https://www.ubuntu.com) a user will enter only the FQDN:
用户输入统一资源定位符（URL），通过其完全限定的域名（FQDN）和所需资源的路径指向Web服务器。例如，要查看Ubuntu网站的主页，用户只需输入以下内容：

```nohighlight
www.ubuntu.com
```

To view the [community](https://www.ubuntu.com/community) sub-page, a user will enter the FQDN followed by a path:
要查看社区子页面，用户将输入后缀，后跟路径：

```nohighlight
www.ubuntu.com/community
```

## Transfer protocols 传输协议 

The most common protocol used to transfer web pages is the Hyper Text  Transfer Protocol (HTTP). Protocols such as Hyper Text Transfer Protocol over Secure Sockets Layer (HTTPS), and File Transfer Protocol (FTP), a  protocol for uploading and downloading files, are also supported.
用于传输网页的最常见协议是超文本传输协议（HTTP）。还支持诸如安全套接字层上的超文本传输协议（HTTPS）和文件传输协议（FTP）（用于上传和下载文件的协议）之类的协议。 

### HTTP status codes HTTP状态代码 

When accessing a web server, every HTTP request received is responded to  with content and a HTTP status code. HTTP status codes are three-digit  codes, which are grouped into five different classes. The class of a  status code can be quickly identified by its first digit:
当访问Web服务器时，收到的每个HTTP请求都会得到内容和HTTP状态代码的响应。HTTP状态码是三位数的代码，分为五个不同的类。状态代码的类别可以通过其第一位数字快速识别： 

- **1xx** :  *Informational* - Request received, continuing process
  1xx：信息-收到请求，继续处理
- **2xx** :  *Success* - The action was successfully received, understood, and accepted
  2xx：成功-成功接收、理解并接受操作
- **3xx** :  *Redirection* - Further action must be taken in order to complete the request
  3xx：重定向-必须采取进一步的操作才能完成请求
- **4xx** :  *Client Error* - The request contains bad syntax or cannot be fulfilled
  4xx：客户端错误-请求包含错误语法或无法完成
- **5xx** :  *Server Error* - The server failed to fulfill an apparently valid request
  5xx：服务器错误-服务器无法完成明显有效的请求

For more information about status codes, [check the RFC 2616](https://www.w3.org/Protocols/rfc2616/rfc2616-sec6.html#sec6.1.1).
有关状态码的更多信息，请查看RFC 2616。

## Implementation 执行 

Web servers are heavily used in the deployment of websites, and there are two different implementations:
Web服务器在网站的部署中大量使用，有两种不同的实现方式： 

- **Static web server**: The content of the server’s response will be the hosted files “as-is”.
  静态Web服务器：服务器响应的内容将是托管文件“原样”。

- **Dynamic web server**:  Consists of a web server plus additional software (usually an *application server* and a *database*).
  动态Web服务器：由Web服务器和附加软件（通常是应用程序服务器和数据库）组成。

  For example, to produce the web pages you see in your web browser, the  application server might fill an HTML template with contents from a  database. We can therefore say that the content of the server’s response is generated dynamically.
  例如，为了生成您在Web浏览器中看到的网页，应用程序服务器可能会使用数据库中的内容填充HTML模板。因此，我们可以说服务器响应的内容是动态生成的。 

# About Squid proxy servers 关于Squid代理服务器 

[Squid](http://www.squid-cache.org/) is a proxy cache server which provides proxy and cache services for  Hyper Text Transport Protocol (HTTP), File Transfer Protocol (FTP), and  other popular network protocols.
 Squid是一个代理缓存服务器，它为超文本传输协议（HTTP）、文件传输协议（FTP）和其他流行的网络协议提供代理和缓存服务。

It acts as an intermediary between web servers and clients. When a client  sends a request for content, Squid fetches the content from the web  server and creates a local copy. Then, if a request is made again, it  shows the local, cached copy instead of making another request to the  web server. In this way, performance is improved and network bandwidth  is optimised. It can also filter web traffic, helping to improve  security.
它充当Web服务器和客户端之间的中介。当客户端发送内容请求时，Squid从Web服务器获取内容并创建本地副本。然后，如果再次发出请求，它会显示本地缓存副本，而不是向Web服务器发出另一个请求。通过这种方式，可以提高性能并优化网络带宽。它还可以过滤网络流量，帮助提高安全性。 

## Features 特征 

The Squid proxy cache server scales from the branch office to enterprise  level networks. It provides extensive, granular access controls, and  monitoring of critical parameters via the Simple Network Management  Protocol (SNMP).
Squid代理缓存服务器可从分支办公室扩展到企业级网络。它通过简单网络管理协议（SNMP）提供广泛的粒度访问控制和关键参数监控。 

When selecting a computer system for use as a dedicated Squid caching proxy  server, it is helpful to configure it with a large amount of physical  memory as Squid maintains an in-memory cache for increased performance.
当选择一个计算机系统作为专用Squid缓存代理服务器时，为它配置大量的物理内存是很有帮助的，因为Squid维护内存中的缓存以提高性能。 

## Caching 缓存 

Squid can implement caching and proxying of Secure Sockets Layer (SSL)  requests and caching of Domain Name Server (DNS) lookups, and perform  transparent caching. Squid also supports a wide variety of caching  protocols, such as Internet Cache Protocol (ICP), the Hyper Text Caching Protocol (HTCP), the Cache Array Routing Protocol (CARP), and the Web  Cache Coordination Protocol (WCCP).
Squid可以实现安全套接字层（SSL）请求的缓存和加密以及域名服务器（DNS）查找的缓存，并执行透明缓存。Squid还支持多种缓存协议，如Internet缓存协议（ICP）、超文本缓存协议（HTCP）、该高速缓存阵列路由协议（CARP）和Web缓存协调协议（WCCP）。 

If you would like to know how to install and configure your own Squid server, refer to [our installation guide](https://ubuntu.com/server/docs/how-to-install-a-squid-server).
如果您想了解如何安装和配置自己的Squid服务器，请参阅我们的安装指南。

## Further reading 进一步阅读 

- [The Squid website Squid网站](http://www.squid-cache.org/)
- [Ubuntu Wiki page on Squid](https://help.ubuntu.com/community/Squid).
   Squid上的Ubuntu Wiki页面

------

