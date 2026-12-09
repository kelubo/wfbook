# Maven 构建踩坑

## JDK 23 起 `-proc` 默认为 `none`：Lombok 突然失效

### 现象

Spring Boot 3.5 + JDK 25 项目执行 `mvn clean package`，报出大量 `cannot find symbol`：

```
[ERROR] .../model/Result.java:[19,10] cannot find symbol
  symbol:   method setCode(java.lang.String)
  location: variable r of type com.company.model.Result
[ERROR] .../util/TokenUtil.java:[37,42] cannot find symbol
  symbol:   method getId()
  location: variable user of type com.company.model.SysUser
```

报错集中在 `setCode` / `getMsg` / `getId` 这类方法上，而相关类都标了 `@Data`——方法本该由 Lombok 在编译期生成，现在一个都没生成。**编译能开始**（`javac [debug parameters release 17]` 正常），只是 Lombok 这一环没跑。

### 根因

**JDK 23 起，`javac` 的注解处理开关 `-proc` 默认值由 `full` 改为 `none`。** 在此之前，只要 classpath 上有注解处理器，javac 就会自动发现并运行；新版默认不跑了。

Lombok 本质上是一个 JSR-269 注解处理器，靠它介入编译期 AST、把 `@Data` 展开成 getter/setter。默认关掉后，Lombok 没被调用，于是满屏 `cannot find symbol`。

这不是 Lombok 坏了，也不是代码问题——**是 JDK 默认值变了，而构建配置还停留在旧假设上**。所以 JDK 17 下好好的项目，升到 23/25 后突然编译失败。

### 修法

在 `maven-compiler-plugin` 的 `<configuration>` 里显式开启：

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-compiler-plugin</artifactId>
    <version>3.13.0</version>
    <configuration>
        <release>17</release>
        <parameters>true</parameters>
        <proc>full</proc>   <!-- 关键：显式开启注解处理 -->
    </configuration>
</plugin>
```

临时验证（不改文件）可用命令行：

```bash
mvn -Dmaven.compiler.proc=full clean package -DskipTests
```

若加了这个参数就能编过，说明根因确诊就是 `-proc`，Lombok 版本是够的。

### 另一个独立的坑：Lombok 版本与 JDK 对应

即使 `-proc` 打开了，Lombok 版本太老同样不认新 JDK 的编译器内部 API。**JDK 25 需要 Lombok 1.18.40 及以上**（1.18.38 支持 JDK 24，1.18.36 支持 JDK 23，以此类推）。

版本若由 Spring Boot 的 BOM 管理，需要确认 BOM 带的具体版本够不够：

```bash
mvn dependency:tree -Dincludes=org.projectlombok:lombok
```

不够时在 properties 里覆盖（保留 BOM 的统一管理思路）：

```xml
<properties>
    <lombok.version>1.18.42</lombok.version>
</properties>
```

### 排查顺序

| 步骤 | 命令 | 看什么 |
|---|---|---|
| 1 | `mvn dependency:tree -Dincludes=org.projectlombok:lombok` | Lombok 版本是否匹配 JDK |
| 2 | `mvn -Dmaven.compiler.proc=full clean package` | 开启注解处理后能否编过 |
| 3 | 都过了还不行的，看编译日志 | 是否有 `lombok.launch.AnnotationProcessor` 被加载 |

**先确认注解处理有没有开，再怀疑版本**——这次排错里连续误判了三次（JDK 版本太低、JDK 25 不支持 `--release 17`、只装了 JRE），全在猜版本，真实原因却是编译开关的默认值变更。

### 相关

- JDK 的 `--release` 支持范围：javac 25 支持 8~25，`--release 17` 完全合法，不必为此改 pom。
- 同类「配置对了却不生效」的问题：见 `程序设计/shell/Bash/Bash.md` 的「命令哈希缓存（hash 表）」一节——那次是 `PATH` 改了但命令仍走缓存的旧路径。
