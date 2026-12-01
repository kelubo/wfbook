# 配置实例：HTTP 跳转与单页应用回退

以一份 80 端口的 server 块为例，说明 Nginx 中 `return` 的执行时机、`try_files` 的单页应用回退写法，以及容易踩的配置陷阱。文中域名为示例域名。

## 配置原文

```nginx
server {
    listen       80;
    server_name  wap.example.com;
    return 301   https://$host$request_uri;

    # location / {
    #     root     /opt/mobile/dist;
    #     try_files $uri $uri/ @router;
    #     index    index.html index.htm;
    # }
    # location @router {
    #     rewrite ^.*$/index.html last;
    # }
    # location /mobileapp {
    #     alias    /opt/mobileapp/dist;
    #     index    index.html index.htm;
    #     try_files $uri $uri/ /mobileapp/index.html;
    # }
    # error_page 404 /404.html;

    error_page   500 502 503 504  /50x.html;
    location = /50x.html {
        root   /usr/share/nginx/html;
    }
}
```

## 实际生效的部分

**1. 虚拟主机匹配**

`listen 80` 监听 HTTP 端口；`server_name wap.example.com` 决定这个 server 块处理哪个域名的请求。

**2. 全站 HTTP → HTTPS 跳转**

`return 301 https://$host$request_uri;` 位于 server 上下文中，会在 location 匹配之前执行，因此该 server 块收到的**所有**请求都会被永久重定向：

- `$host`：规范化后的主机名，自动去掉端口、统一小写，比 `$http_host` 稳妥；
- `$request_uri`：完整原始 URI，**包含查询串**。

例如 `http://wap.example.com/app?id=1` → `https://wap.example.com/app?id=1`。

**3. 5xx 错误页**

`error_page 500 502 503 504 /50x.html` 把五种服务端错误指向 `/50x.html`；`location = /50x.html` 中的 `=` 是精确匹配，优先级最高；`root /usr/share/nginx/html` 表示实际文件为 `/usr/share/nginx/html/50x.html`（Nginx 默认安装目录）。404 页被注释掉了，因此 404 仍走默认行为。

## 被注释掉的部分（备用模板）

**`location /` + 命名 location `@router`**：典型的单页应用（Vue/React）部署。`try_files $uri $uri/ @router` 依次尝试真实文件、目录，都不存在就内部重定向到 `@router`，由 `rewrite` 转到 `/index.html`，交给前端路由处理，这样 history 模式下刷新页面不会 404。

**`location /mobileapp`**：用 `alias` 把子路径 `/mobileapp` 映射到 `/opt/mobileapp/dist`。注意 `alias` 会**丢弃**匹配到的 location 前缀——请求 `/mobileapp/a.js` 读取的是 `/opt/mobileapp/dist/a.js`；若换成 `root`，则会拼接成 `/opt/mobileapp/dist/mobileapp/a.js`。`try_files` 的最后一项 `/mobileapp/index.html` 是 URI，会重新走一遍 location 匹配。

## 需要留意的陷阱

1. **server 级 `return` 先于任何 location 执行**。哪怕把上面两段静态 `location` 的注释打开，HTTP 请求也永远命中不了它们——会先被 301 跳转走。要让 80 端口直接提供静态服务，必须去掉或改写这条 `return`。
2. **必须另有 `listen 443 ssl` 的 server 块**承接 HTTPS，否则客户端跳转后无处可去。
3. **301 是永久重定向**，浏览器会长期缓存；调试阶段建议先写 302，确认无误后再改回 301。
4. **唯一 server 块即默认主机**：其他域名访问 80 也会命中它。好在本例 `$host` 是动态的，会跳到相应域名的 HTTPS；若不希望如此，可另加 `listen 80 default_server; return 444;`。
5. **Let's Encrypt HTTP-01 续期**：`/.well-known/acme-challenge/` 也会被全局 301 跟走，最好单独开一个精确 `location` 放行该路径。
6. **`rewrite` 的参数分隔**：示例中的 `rewrite ^.*$/index.html last;` 缺少空格，正则与替换串之间应有空格（写成 `rewrite ^.*$ /index.html last;`），否则 `last` 会被当作替换串。启用前请修正。

## 更稳妥的 80 端口写法

```nginx
server {
    listen 80 default_server;
    server_name _;
    return 444;
}

server {
    listen 80;
    server_name wap.example.com;

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        return 302 https://$host$request_uri;
    }
}
```

把跳转收进 `location /`，既给证书续期留了通路，又保留了静态 `location` 的扩展空间；调试完成后把 302 改为 301 即可。
