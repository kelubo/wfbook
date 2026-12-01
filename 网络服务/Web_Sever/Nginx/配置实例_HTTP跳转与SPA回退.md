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

## 变量与指令细节

### `$host`、`$request_uri` 与 `$http_host`

官方文档定义：

- `$host`：按优先级取——请求行中的主机名 → `Host` 请求头中的主机名 → 匹配请求的 `server_name`。从 `Host` 头解析时去掉端口、转小写。
- `$request_uri`：完整的原始请求 URI（含参数），不随内部重定向改变。
- `$uri`：规范化后的当前 URI，内部重定向或使用 index 文件时会变化。
- `$http_host`：对应请求头 `Host` 字段（遵循 `$http_name` 通用规则：字段名转小写、横线变下划线），**原样取值**——保留端口和大小写。

以请求 `http://WAP.Example.COM:8080/app/list?id=7&from=nav` 为例：

| 变量 | 值 |
|---|---|
| `$host` | `wap.example.com` |
| `$http_host` | `WAP.Example.COM:8080` |
| `$request_uri` | `/app/list?id=7&from=nav` |
| `$uri` | `/app/list` |

因此 `return 301 https://$host$request_uri` 拼出的目标是 `https://wap.example.com/app/list?id=7&from=nav`——8080 被丢弃，跳到标准 443 端口，这通常正是想要的。

`return 301 https://$host$request_uri` 是 Nginx 官方 HTTPS 配置文档中的标准写法，多域名、多 `server_name` 时自动适配且完整保留查询串。两个例外：若该 server 块是默认主机（唯一 server 块或 `default_server`），`$host` 来自客户端 Host 头，可能是任意值，理论上存在开放重定向隐患，只服务单一域名时写死域名更稳妥；非标准端口场景需注意 `$host` 丢端口的行为。HTTP/1.0 请求可能没有 Host 头，此时 `$http_host` 为空而 `$host` 回退到 `server_name`。做 HTTPS 跳转用 `$host`，不要用 `$http_host`。

### 第 3 项：5xx 错误页

`error_page 500 502 503 504 /50x.html` 在出现这些状态码时**内部重定向**到 `/50x.html`，浏览器地址栏不变。`location = /50x.html` 中 `=` 是精确匹配，一旦命中立即终止 location 搜索（官方文档：If an exact match is found, the search terminates），因此不会被 `location /` 之类的前缀匹配抢走。`root /usr/share/nginx/html` 拼出实际文件路径 `/usr/share/nginx/html/50x.html`。

两个易忽略点：响应码**保持原始 5xx**，不会变成 200，要改码须写 `error_page 500 =200 /50x.html;`；若后面有 `proxy_pass`，后端返回的 5xx 默认**不被 `error_page` 接管**——`proxy_intercept_errors` 默认 `off`，响应原样透传，需显式开启 `on`。404 未自定义（被注释掉），走 Nginx 默认 404 页。

### 两段注释内容的执行逻辑

`try_files` 的语义是"按顺序检查文件是否存在，用第一个找到的文件处理请求；都没有就内部重定向到最后一个参数"。因此 SPA 回退依次经过三步：检查 `$uri` 文件（如 `/opt/mobile/dist/user/123`）→ 检查 `$uri/` 目录（末尾斜杠表示目录）→ 都不存在则内部重定向到命名 location `@router`，由 `rewrite ^.*$ /index.html last;` 转到 `/index.html`。`@router` 是命名 location，只能被内部重定向调用，外部 URL 无法直接访问；`last` 表示停止当前 rewrite 处理、重新搜索 location，于是回到 `location /`，这次 `try_files $uri` 命中真实的 `index.html`，交由前端框架接管路由。这样 history 模式下访问 `/user/123` 不会 404。

这段其实可以简化成一行 `try_files $uri $uri/ /index.html;`，效果相同，不必绕 `@router`。而原配置写的 `rewrite ^.*$/index.html last;` 少了空格，正则与替换串粘在一起，启用前必须修成 `rewrite ^.*$ /index.html last;`。

`location /mobileapp` 是同样的 SPA 回退，区别有两点：`alias /opt/mobileapp/dist` 会丢弃匹配到的 location 前缀——`/mobileapp/a.js` 实际读取 `/opt/mobileapp/dist/a.js`，换成 `root` 则拼接成 `/opt/mobileapp/dist/mobileapp/a.js`；`try_files` 最后一项 `/mobileapp/index.html` 是 **URI 而非文件路径**，会触发一次内部重定向重新走 location 匹配，再经 `alias` 映射到 `/opt/mobileapp/dist/index.html`。这是把第二个前端应用挂在子路径下与主应用共存的常见做法。

注意：这两段目前是注释状态；即使取消注释，server 级 `return 301` 也会先于 location 执行，HTTP 请求永远到不了它们。要让静态服务生效，必须把跳转收进 `location /`（见"更稳妥的 80 端口写法"）。
