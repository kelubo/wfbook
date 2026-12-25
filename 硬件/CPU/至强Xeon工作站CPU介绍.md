# 至强Xeon工作站CPU介绍，洋垃圾为何大行其道

[![haidescs](https://picx.zhimg.com/v2-286c7b27e584abe3cf4326fcef8f2000_l.jpg?source=172ae18b)](https://www.zhihu.com/people/haidescs)

[haidescs](https://www.zhihu.com/people/haidescs)

[![知乎知识会员](https://pic1.zhimg.com/v2-57fe7feb4813331d5eca02ef731e12c9.jpg?source=88ceefae)](https://www.zhihu.com/kvip/purchase)

结构化金融与Fintech，还得教书

创作声明：包含 AI 辅助创作



23 人赞同了该文章



课堂上的结论和支撑材料，主要是与智能计算相关的选型、架构和算法方面的问题。以下材料部分来自于[ChatGPT-4o](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=ChatGPT-4o&zhida_source=entity)

、Kimi、通义千问2.5，然后我再看看改改。 

侵删！

![img](https://pic1.zhimg.com/v2-44ef509c9588594d61abdad55d6c59fa_1440w.jpg)

## 一， Sandy Bridge：V1版，由二代酷睿诞生的E3/[E5神教](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=E5神教&zhida_source=entity)

Sandy Bridge架构是英特尔在2011年推出的一个重要微架构，它带来了显著的性能提升和效率改进。以下是基于Sandy Bridge架构的Xeon E3、E5系列处理器的详细信息。需要注意的是，在Sandy Bridge时期，并没有[至强W系列](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=至强W系列&zhida_source=entity)和[Scalable](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Scalable&zhida_source=entity)

系列。

### *Xeon E3-1200系列 (Sandy Bridge)*

1. *名称：Xeon E3-1200 v1，发布年代：2011年Q1，架构名称：Sandy Bridge，nm工艺：32nm*
2. *改进点：引入了环形总线架构，提升了内存控制器性能，支持AVX指令集。*
3. *插槽类型：[LGA 1155](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=LGA+1155&zhida_source=entity)*

*主板芯片组：C204, C206等*

*缓存配置：8MB L3 Cache（以E3-1275为例）*

*[PCIe 通道](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=PCIe+通道&zhida_source=entity)*

1. *数量：16条PCI-E 2.0通道*
2. *市场评价：受到桌面级工作站用户的欢迎，提供了良好的性价比。*
3. *不足：核心数相对较少，最高为四核，对于多任务处理有一定限制。*
4. *核心数最多的型号：E3-1285（4核）*
5. *频率最高的型号：E3-1270（3.4GHz基础频率，睿频可达3.8GHz）*
6. *同时代的 AMD 和 Intel 消费级 CPU：AMD FX-8150, Intel Core i7-2600K*
7. *具体发布时间：2011年1月*

### *[Xeon E5](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Xeon+E5&zhida_source=entity)*

### *-2600/[1600系列](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=1600系列&zhida_source=entity)*

###  *(Sandy Bridge-EP)*

1. *名称：Xeon E5-2600/E5-1600 v1，发布年代：2012年Q1，架构名称：Sandy Bridge-EP，nm工艺：32nm*
2. *改进点：最多支持8个核心，支持双路配置，增强了RAS特性，提高了内存带宽和支持的内存容量。*
3. *插槽类型：[LGA 2011](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=LGA+2011&zhida_source=entity)*

1. *主板芯片组：C602/C600等*
2. *缓存配置：20MB Intel Smart Cache（以E5-2690为例）*
3. *PCIe 通道数量：40条PCI-E 3.0通道*
4. *市场评价：广泛应用于数据中心和高性能计算环境，得到了企业用户的认可。*
5. *不足：功耗较高，尤其是高核心数型号。*
6. *核心数最多的型号：E5-2690（8核）*
7. *频率最高的型号：E5-2690（2.9GHz基础频率，睿频可达3.8GHz）*
8. *同时代的 AMD 和 Intel 消费级 CPU：AMD Opteron 6200系列, Intel Core i7-3960X*
9. *具体发布时间：2012年3月*

### *Xeon Scalable系列 (Sandy Bridge)*

- *适用性：Xeon Scalable系列是在之后的[Skylake](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Skylake&zhida_source=entity)*

- *架构下推出的，因此在Sandy Bridge时期并不存在。*

### *至强W系列 (Sandy Bridge)*

- *适用性：在Sandy Bridge时期并没有至强W系列的产品。*

综上所述，Sandy Bridge架构期间有Xeon E3-1200 v1和Xeon E5-2600/E5-1600 v1系列处理器，但没有至强W系列和Xeon Scalable系列的产品。这些处理器代表了当时的技术前沿，为后来的产品奠定了基础。

| 指令集类别                                                   | 描述                                                         |
| ------------------------------------------------------------ | ------------------------------------------------------------ |
| Intel 64 (x86-64)                                            | 支持 64 位扩展，能够访问更大的内存空间。                     |
| SSE4.1 / SSE4.2                                              | 提供增强的多媒体、加密、数据处理等性能，针对不同的运算加速。 |
| AVX                                                          | 更强大的 SIMD 扩展，支持 256 位向量，提升浮点计算效率。      |
| FMA                                                          | 浮点乘法加法融合操作，能够加速浮点计算，尤其是在科学计算中。 |
| [AES-NI](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=AES-NI&zhida_source=entity) |                                                              |

| 硬件加速 AES 加密与解密操作，提高加密算法效率。 |                                                              |
| ----------------------------------------------- | ------------------------------------------------------------ |
| CLMUL                                           | 加速乘法运算，常用于加密和校验和计算。                       |
| X87                                             | 早期的[浮点指令集](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=浮点指令集&zhida_source=entity) |

| ，确保兼容性。                                               |                                                   |
| ------------------------------------------------------------ | ------------------------------------------------- |
| MMX                                                          | SIMD 扩展，优化多媒体计算（不常用，但仍然支持）。 |
| Intel VT-x / [VT-d](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=VT-d&zhida_source=entity) |                                                   |

| 硬件虚拟化技术，支持高效虚拟化和 I/O 虚拟化。                |
| ------------------------------------------------------------ |
| Intel [TSX](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=TSX&zhida_source=entity) |

提供事务性同步扩展，用于高效的并行计算。

### 总结：

![img](https://pica.zhimg.com/v2-922ad51597ab2a71ecd85b172ddb95a2_1440w.jpg)

------

## 二，[Ivy Bridge](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Ivy+Bridge&zhida_source=entity)

## ：终于走到了Bridge的彼岸，看到了桃花源

Ivy Bridge架构是英特尔在2012年推出的一个微架构，作为Sandy  Bridge的继任者，它带来了工艺上的进步（从32nm到22nm）和一些性能上的改进。以下是基于Ivy Bridge架构的Xeon  E3、E5系列处理器的详细信息。需要注意的是，在Ivy Bridge时期，并没有至强W系列和Scalable系列。

### *Xeon E3-1200 v2系列 (Ivy Bridge)*

1. *名称：Xeon E3-1200 v2，发布年代：2012年Q3，架构名称：Ivy Bridge，nm工艺：22nm*
2. *改进点：采用更先进的22nm制程技术，提升了单线程性能，支持DDR3L低电压内存，集成显卡性能显著提升。*
3. *插槽类型：LGA 1155*
4. *[主板芯片组](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=3&q=主板芯片组&zhida_source=entity)*

*：C206, C222等*

*缓存配置：8MB L3 Cache（以E3-1275 v2为例）*

*PCIe 通道数量：16条PCI-E 3.0通道*

*市场评价：受到桌面级工作站用户的欢迎，提供了更好的性价比和能效比。*

*不足：核心数仍然有限，最高为四核，对于多任务处理有一定限制。*

*核心数最多的型号：E3-1285 v2（4核）*

*频率最高的型号：E3-1275 v2（3.5GHz基础频率，睿频可达3.9GHz）*

*同时代的 AMD 和 Intel 消费级 CPU：[AMD FX-8350](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=AMD+FX-8350&zhida_source=entity)*

1. *, Intel Core i7-3770K*
2. *具体发布时间：2012年9月*

### *Xeon E5-2600/1600 v2系列 (Ivy Bridge-EP)*

1. *名称：Xeon E5-2600/E5-1600 v2，发布年代：2013年Q1，架构名称：Ivy Bridge-EP，nm工艺：22nm*
2. *改进点：采用了更先进的22nm制程技术，增加了对更多内存通道的支持，增强了RAS特性，提高了内存带宽和支持的内存容量。*
3. *插槽类型：LGA 2011*
4. *主板芯片组：C602/C600等*
5. *缓存配置：25MB Intel Smart Cache（以E5-2697 v2为例）*
6. *PCIe 通道数量：40条PCI-E 3.0通道*
7. *市场评价：广泛应用于数据中心和高性能计算环境，得到了企业用户的认可。*
8. *不足：功耗较高，尤其是高核心数型号；与上一代相比，架构变化不大，性能提升主要来自于制程优化。*
9. *核心数最多的型号：E5-2697 v2（12核）*
10. *频率最高的型号：E5-2637 v2（3.5GHz基础频率，睿频可达3.8GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD Opteron 6300系列, Intel Core i7-4960X*
12. *具体发布时间：2013年3月*

### *Xeon Scalable系列 (Ivy Bridge)*

- *适用性：Xeon Scalable系列是在之后的Skylake架构下推出的，因此在Ivy Bridge时期并不存在。*

### *至强W系列 (Ivy Bridge)*

- *适用性：在Ivy Bridge时期并没有至强W系列的产品。*

综上所述，Ivy Bridge架构期间有Xeon E3-1200 v2和Xeon E5-2600/E5-1600 v2系列处理器，但没有至强W系列和Xeon  Scalable系列的产品。这些处理器代表了当时的技术前沿，进一步巩固了英特尔在服务器和工作站市场的地位。

### **总结**

| 特性       | Sandy Bridge                | Ivy Bridge                       |
| ---------- | --------------------------- | -------------------------------- |
| 制程       | 32nm                        | 22nm                             |
| AVX        | 支持 AVX1.0                 | 支持 AVX1.0，性能更优            |
| FMA        | 支持 FMA                    | 支持 FMA，性能更优               |
| AES-NI     | 支持 AES-NI                 | 支持 AES-NI，性能提升            |
| CLMUL      | 支持 CLMUL                  | 支持 CLMUL                       |
| TSX        | 不支持                      | 支持 TSX，提升并行计算性能       |
| 集成显卡   | Intel HD Graphics 2000/3000 | Intel HD Graphics 4000，性能提升 |
| PCIe       | PCIe 2.0                    | PCIe 3.0，带宽提升               |
| 虚拟化技术 | 支持 VT-x 和 VT-d           | 支持 VT-x 和 VT-d，性能更好      |
| 总性能     | 基本性能良好，但功耗较高    | 性能提升，功耗更低               |

Ivy Bridge 在多方面进行了优化，尤其是性能和能效上，相比于 Sandy Bridge 有着显著的提升。通过更先进的 22nm 制程，Ivy Bridge 提供了更低的功耗、更高的性能和对更多现代技术的支持。

![img](https://picx.zhimg.com/v2-05cacfb11947cc46dfe183bbe22a86f5_1440w.jpg)

------

## 三，[Haswell](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Haswell&zhida_source=entity)

## ：初代Well，非常Well

Haswell架构是英特尔在2013年推出的一个重要微架构，它带来了显著的性能提升和效率改进。以下是基于Haswell架构的Xeon E3、E5系列处理器的详细信息。需要注意的是，在Haswell时期，并没有至强W系列和Scalable系列。

### *Xeon E3-1200 v3系列 (Haswell)*

1. *名称：Xeon E3-1200 v3，发布年代：2013年Q4，架构名称：Haswell，nm工艺：22nm*
2. *改进点：引入了对DDR3L内存的支持，增强了集成显卡性能，提升了单线程和多线程性能，支持更多[PCIe通道](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=PCIe通道&zhida_source=entity)*

*。*

*插槽类型：[LGA 1150](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=LGA+1150&zhida_source=entity)*

1. *主板芯片组：C226, C230等*
2. *缓存配置：8MB L3 Cache（以E3-1275 v3为例）*
3. *PCIe 通道数量：16条PCI-E 3.0通道*
4. *市场评价：受到桌面级工作站用户的欢迎，提供了良好的性价比和能效比。*
5. *不足：核心数相对有限，最高为四核，对于需要大量多线程处理的应用有一定限制。*
6. *核心数最多的型号：E3-1285L v3（4核）*
7. *频率最高的型号：E3-1231 v3（3.4GHz基础频率，睿频可达3.7GHz）*
8. *同时代的 AMD 和 Intel 消费级 CPU：AMD A10-7850K, Intel Core i7-4790K*
9. *具体发布时间：2013年10月*

### *Xeon E5-2600 v3系列 (Haswell-EP)*

1. *名称：Xeon E5-2600 v3，发布年代：2014年Q3，架构名称：Haswell-EP，nm工艺：22nm*
2. *改进点：最多支持18个核心，支持DDR4内存，增强了AVX 2.0指令集，提高了内存带宽和支持的内存容量。*
3. *插槽类型：LGA 2011-v3*
4. *主板芯片组：C612等*
5. *缓存配置：45MB Intel Smart Cache（以E5-2699 v3为例）*
6. *PCIe 通道数量：40条PCI-E 3.0通道*
7. *市场评价：广泛应用于数据中心和高性能计算环境，得到了企业用户的认可。*
8. *不足：功耗较高，尤其是高核心数型号；价格昂贵。*
9. *核心数最多的型号：E5-2699 v3（18核）*
10. *频率最高的型号：E5-2667 v3（3.2GHz基础频率，睿频可达3.6GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD FX-9590, Intel Core i7-4790K*
12. *具体发布时间：2014年9月*

### *Xeon Scalable系列 (Haswell)*

- *适用性：Xeon Scalable系列是在之后的Skylake架构下推出的，因此在Haswell时期并不存在。*

### *至强W系列 (Haswell)*

- *适用性：在Haswell时期并没有至强W系列的产品。*

综上所述，Haswell架构期间有Xeon E3-1200 v3和Xeon E5-2600 v3系列处理器，但没有至强W系列和Xeon  Scalable系列的产品。这些处理器代表了当时的技术前沿，进一步巩固了英特尔在服务器和工作站市场的地位，并为后续产品的发展奠定了基础。

| 指令集特性                                                   | Sandy Bridge           | Haswell                                              | 改进或新增功能                                           |
| ------------------------------------------------------------ | ---------------------- | ---------------------------------------------------- | -------------------------------------------------------- |
| AVX                                                          | 支持 AVX1.0            | 支持 AVX1.0 和 AVX2.0                                | AVX2.0 引入了对256位整数和浮点数向量的支持，提升计算性能 |
| FMA                                                          | 不支持                 | 支持 FMA3（Fused Multiply-Add）                      | 引入 FMA3 指令集，加速浮点数乘加运算，提升计算效率       |
| AES-NI                                                       | 支持 AES-NI            | 支持 AES-NI                                          | 无重大差异，但Haswell在整体性能和效率上有所提升          |
| CLMUL                                                        | 支持 CLMUL             | 支持 CLMUL                                           | 无重大差异，支持加速乘法运算，尤其在加密算法中使用       |
| TSX                                                          | 不支持                 | 支持 TSX（Transactional Synchronization Extensions） | 引入TSX支持，改善并行程序的事务级同步性能                |
| AVX-512                                                      | 不支持                 | 不支持                                               | AVX-512 在后续架构（如Skylake）中才引入                  |
| BMI1/BMI2                                                    | 支持 BMI1，未支持 BMI2 | 支持 BMI1 和 BMI2                                    | Haswell支持BMI2（位操作指令集增强），提高位操作效率      |
| [RDRAND](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=RDRAND&zhida_source=entity) |                        |                                                      |                                                          |

| 支持                                                         | 支持   | 两者均支持硬件随机数生成，增强加密操作 |                                       |
| ------------------------------------------------------------ | ------ | -------------------------------------- | ------------------------------------- |
| Intel SGX                                                    | 不支持 | 支持 Intel SGX                         | 引入Intel SGX，提供硬件隔离和加密支持 |
| Intel [MPX](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=MPX&zhida_source=entity) |        |                                        |                                       |

| 不支持 | 支持 Intel MPX | 引入MPX，提升内存保护，防止溢出攻击 |
| ------ | -------------- | ----------------------------------- |
|        |                |                                     |

![img](https://pic3.zhimg.com/v2-0a9c1ef9c93085bd4dd195fd764c3ddc_1440w.jpg)

------

## 四，[Broadwell](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Broadwell&zhida_source=entity)

## ：更加Well的一代

Broadwell架构是英特尔在2014-2016年间推出的微架构，主要采用了14nm制程技术。以下是基于Broadwell架构的Xeon E3、E5系列处理器的详细信息。需要注意的是，在Broadwell时期，并没有至强W系列和Scalable系列。

### *Xeon E3-1200 v4系列 (Broadwell)*

1. *名称：Xeon E3-1200 v4，发布年代：2015年Q2，架构名称：Broadwell，nm工艺：14nm*
2. *改进点：采用更先进的14nm制程技术，提升了单线程性能，支持DDR4内存，增强了集成显卡性能。*
3. *插槽类型：[LGA 1151](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=LGA+1151&zhida_source=entity)*

1. *主板芯片组：C232, C236等*
2. *缓存配置：8MB L3 Cache（以E3-1275 v4为例）*
3. *PCIe 通道数量：16条PCI-E 3.0通道*
4. *市场评价：受到桌面级工作站用户的欢迎，提供了良好的性价比和能效比。*
5. *不足：核心数相对有限，最高为四核，对于需要大量多线程处理的应用有一定限制。*
6. *核心数最多的型号：E3-1285 v4（4核）*
7. *频率最高的型号：E3-1231 v4（3.4GHz基础频率，睿频可达3.8GHz）*
8. *同时代的 AMD 和 Intel 消费级 CPU：AMD Ryzen 7 1800X, Intel Core i7-6700K*
9. *具体发布时间：2015年3月*

### *Xeon E5-2600 v4系列 (Broadwell-EP)*

1. *名称：Xeon E5-2600 v4，发布年代：2016年Q2，架构名称：Broadwell-EP，nm工艺：14nm*
2. *改进点：最多支持22个核心，进一步优化了功耗表现，支持更多内存通道（最多六个），提高了内存带宽和支持的内存容量。*
3. *插槽类型：LGA 2011-v3*
4. *主板芯片组：C612等*
5. *缓存配置：55MB Intel Smart Cache（以E5-2699 v4为例）*
6. *PCIe 通道数量：40条PCI-E 3.0通道*
7. *市场评价：广泛应用于数据中心和高性能计算环境，得到了企业用户的认可。*
8. *不足：价格昂贵，TDP较高，尤其是高核心数型号。*
9. *核心数最多的型号：E5-2699 v4（22核）*
10. *频率最高的型号：E5-2697A v4（3.6GHz基础频率，睿频可达3.8GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD Ryzen 7 1800X, Intel Core i7-6700K*
12. *具体发布时间：2016年4月*

### *Xeon Scalable系列 (Broadwell)*

- *适用性：Xeon Scalable系列是在之后的Skylake架构下推出的，因此在Broadwell时期并不存在。*

### *至强W系列 (Broadwell)*

- *适用性：在Broadwell时期并没有至强W系列的产品。*

综上所述，Broadwell架构期间有Xeon E3-1200 v4和Xeon E5-2600 v4系列处理器，但没有至强W系列和Xeon  Scalable系列的产品。这些处理器代表了当时的技术前沿，进一步巩固了英特尔在服务器和工作站市场的地位，并为后续产品的发展奠定了基础。

| 指令集特性 | Haswell架构                                          | Broadwell架构                                        | 改进或新增功能                                   |
| ---------- | ---------------------------------------------------- | ---------------------------------------------------- | ------------------------------------------------ |
| AVX        | 支持 AVX1.0 和 AVX2.0                                | 支持 AVX1.0 和 AVX2.0                                | 两者相同，AVX2支持对256位整数和浮点数向量的支持  |
| FMA        | 支持 FMA3（Fused Multiply-Add）                      | 支持 FMA3                                            | 无变化，FMA3继续加速浮点数运算，提升科学计算性能 |
| AES-NI     | 支持 AES-NI                                          | 支持 AES-NI                                          | 无变化，继续加速AES加解密操作                    |
| CLMUL      | 支持 CLMUL                                           | 支持 CLMUL                                           | 无变化，支持加速乘法运算，尤其在加密算法中使用   |
| TSX        | 支持 TSX（Transactional Synchronization Extensions） | 支持 TSX（Transactional Synchronization Extensions） | 无变化，支持硬件事务同步                         |
| AVX-512    | 不支持                                               | 不支持                                               | 两者均不支持，AVX-512指令集在Skylake开始支持     |
| BMI1/BMI2  | 支持 BMI1 和 BMI2                                    | 支持 BMI1 和 BMI2                                    | 无变化，优化位操作，如位设置、清除和加密运算     |
| RDRAND     | 支持硬件随机数生成指令                               | 支持硬件随机数生成指令                               | 无变化，增强加密算法的安全性和性能               |
| Intel SGX  | 不支持                                               | 支持 Intel SGX                                       | Broadwell新增对Intel SGX的支持，用于提高安全性   |
| Intel MPX  | 不支持                                               | 支持 Intel MPX                                       | Broadwell新增对Intel MPX的支持，用于内存保护     |

![img](https://picx.zhimg.com/v2-6821df111a8470de83b632c53525f10b_1440w.jpg)

------

## 五，Skylake：初代Lake，最全的一代，E5退出历史舞台，Scalable在混乱中接替

Skylake架构是英特尔在2015-2017年间推出的一个重要微架构，它带来了显著的性能提升和效率改进。以下是基于Skylake架构的Xeon E3、E5、W系列以及Scalable系列处理器的详细信息。

### *Xeon E3-1200 v5系列 (Skylake)*

1. *名称：Xeon E3-1200 v5，发布年代：2017年Q1，架构名称：Skylake，nm工艺：14nm*
2. *改进点：支持DDR4内存，集成显卡性能大幅提升，TDP降低，增加了对更多PCIe通道的支持。*
3. *插槽类型：LGA 1151*
4. *主板芯片组：C232, C236等*
5. *缓存配置：8MB L3 Cache（以E3-1275 v5为例）*
6. *PCIe 通道数量：16条PCI-E 3.0通道*
7. *市场评价：受到桌面级工作站用户的欢迎，提供了良好的性价比和能效比。*
8. *不足：核心数相对有限，最高为四核，对于需要大量多线程处理的应用有一定限制。*
9. *核心数最多的型号：E3-1285L v5（4核）*
10. *频率最高的型号：E3-1231 v5（3.4GHz基础频率，睿频可达3.9GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD Ryzen 7 1800X, Intel Core i7-7700K*
12. *具体发布时间：2017年3月*

### *Xeon E5-2600 v4系列 (Skylake-EP)*

- *适用性：实际上没有官方定义的“v4”版本基于Skylake架构，Xeon E5系列在此期间已过渡到Xeon Scalable系列。*

### *Xeon Scalable系列 ([Skylake-SP](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Skylake-SP&zhida_source=entity)*

### *)*

1. *名称：[Xeon Platinum](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Xeon+Platinum&zhida_source=entity)*

1. */Gold/Silver/Bronze，发布年代：2017年Q3起，架构名称：Skylake-SP，nm工艺：14nm*
2. *改进点：引入了新的命名体系，提高了安全性特性，增强了网络和存储加速功能，支持更多的核心数和更大的缓存，支持更高的内存带宽。*
3. *插槽类型：LGA 3647*
4. *主板芯片组：C620系列等*
5. *缓存配置：根据具体型号而定，最高可达38.5MB Intel Smart Cache。*
6. *PCIe 通道数量：最多48条PCI-E 3.0通道*
7. *市场评价：广泛应用于数据中心和高性能计算环境，得到了企业用户的认可。*
8. *不足：价格较高，功耗较大。*
9. *核心数最多的型号：Platinum 8280（28核）*
10. *频率最高的型号：Gold 6258R（2.7GHz基础频率，睿频可达4.0GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD EPYC 7000系列, Intel Core i9-7980XE*
12. *具体发布时间：2017年7月开始陆续推出*

### *Xeon W系列 (Skylake-X)*

1. *名称：Xeon W-2100/W-2100M，发布年代：2017年Q4，架构名称：Skylake-X，nm工艺：14nm*
2. *改进点：专为工作站设计，支持多达18个核心，具备更强的多线程处理能力，支持更高的内存带宽。*
3. *插槽类型：LGA 2066*
4. *主板芯片组：C422等*
5. *缓存配置：24.75MB Intel Smart Cache（以W-2195为例）*
6. *PCIe 通道数量：44条PCI-E 3.0通道*
7. *市场评价：受到了专业创作者和工程师的好评，适合高端工作站用户。*
8. *不足：成本较高，平台复杂度增加。*
9. *核心数最多的型号：W-2195（18核）*
10. *频率最高的型号：W-2123（3.6GHz基础频率，睿频可达4.5GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD Ryzen Threadripper 1950X, Intel Core i9-7980XE*
12. *具体发布时间：2017年10月*

综上所述，Skylake架构期间有Xeon E3-1200 v5、Xeon W系列以及Xeon Scalable系列处理器，但没有官方定义的Xeon E5  v4基于Skylake架构的产品。这些处理器代表了当时的技术前沿，进一步巩固了英特尔在服务器、工作站市场的地位，并为后续产品的发展奠定了基础。

| 指令集特性     | Broadwell架构                                        | Skylake架构                                          | 改进或新增功能                                            |
| -------------- | ---------------------------------------------------- | ---------------------------------------------------- | --------------------------------------------------------- |
| AVX            | 支持 AVX1.0 和 AVX2.0                                | 支持 AVX1.0、AVX2.0 和 AVX-512                       | 新增对AVX-512指令集的支持，提升高性能计算性能             |
| FMA            | 支持 FMA3（Fused Multiply-Add）                      | 支持 FMA3                                            | 无变化，继续加速浮点数运算，提升科学计算性能              |
| AES-NI         | 支持 AES-NI                                          | 支持 AES-NI                                          | 无变化，继续加速AES加解密操作                             |
| CLMUL          | 支持 CLMUL                                           | 支持 CLMUL                                           | 无变化，支持加速乘法运算，尤其在加密算法中使用            |
| TSX            | 支持 TSX（Transactional Synchronization Extensions） | 支持 TSX（Transactional Synchronization Extensions） | 无变化，支持硬件事务同步                                  |
| AVX-512        | 不支持                                               | 支持 AVX-512                                         | 新增对AVX-512指令集的支持，提升大规模浮点数和整数运算性能 |
| BMI1/BMI2      | 支持 BMI1 和 BMI2                                    | 支持 BMI1 和 BMI2                                    | 无变化，优化位操作，如位设置、清除和加密运算              |
| RDRAND         | 支持硬件随机数生成指令                               | 支持硬件随机数生成指令                               | 无变化，增强加密算法的安全性和性能                        |
| Intel SGX      | 支持 Intel SGX                                       | 支持 Intel SGX                                       | 无变化，继续提供硬件加密支持                              |
| Intel MPX      | 支持 Intel MPX                                       | 支持 Intel MPX                                       | 无变化，防止内存溢出问题                                  |
| Intel DL Boost | 不支持                                               | 支持 Intel DL Boost（仅限部分Skylake处理器）         | 新增对深度学习推理加速的支持，提高AI应用性能              |

![img](https://pic3.zhimg.com/v2-a530797ccdaa393331be53b2b33f3ed2_1440w.jpg)

------

## 六，[Kaby Lake](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Kaby+Lake&zhida_source=entity)

## ：为了移动而逝去的一代

Kaby Lake架构是英特尔在2016-2017年间推出的微架构，主要应用于消费级市场，特别是在笔记本电脑和桌面平台上。然而，在服务器和工作站领域，英特尔并没有推出基于Kaby Lake架构的Xeon E3、E5、W系列或Scalable系列处理器。

### 概述

对于Xeon E3、E5、W系列以及Scalable系列，英特尔选择了继续使用和改进之前的架构（如Broadwell和Skylake），而不是采用Kaby  Lake架构。这是因为服务器和工作站市场更注重多线程性能、核心数、缓存大小以及对专业工作负载的支持，而这些方面Kaby  Lake相比其前代产品并没有显著改进。

![img](https://pic3.zhimg.com/v2-3f1088a8b5d7d11355dcc1b5ab635b64_1440w.jpg)

------

## 七，[Coffee Lake](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Coffee+Lake&zhida_source=entity)

## ：E后面没有3了，从此面一代新人换旧人

Coffee Lake架构是英特尔在2017-2018年间推出的微架构，主要用于消费级市场。然而，在服务器和工作站领域，英特尔并没有推出基于Coffee  Lake架构的Xeon E5或Scalable系列处理器。不过，英特尔确实推出了基于Coffee  Lake架构的E系列处理器用于代替E3系列，也就是传说中的Xeon E3 v6系列，并且没有基于Coffee Lake架构的Xeon  W系列处理器。以下是基于Coffee Lake架构的E系列（Xeon E3 v6系列）处理器的详细信息。

### *Xeon E-2100/E-2200系列 (Coffee Lake)*

1. *名称：Xeon E-2100/E-2200，发布年代：2018年Q1-Q4，架构名称：Coffee Lake，nm工艺：14nm*
2. *改进点：增加了核心数（最多6个核心），相较于上一代产品提升了多线程性能。支持DDR4内存，提供了更高的内存带宽。集成显卡性能有所提升，支持Intel UHD Graphics 630。*
3. *插槽类型：LGA 1151*
4. *主板芯片组：C246, C232等*
5. *缓存配置：9MB L3 Cache（以E-2288G为例）*
6. *PCIe 通道数量：16条PCI-E 3.0通道*
7. *市场评价：受到了桌面级工作站用户的欢迎，特别是在图形设计、视频编辑等领域表现良好。由于性价比高，也适合中小企业使用。*
8. *不足：对于需要更多核心数的专业应用来说，6核可能仍然有限。功耗相对较高，特别是对于高频型号。*
9. *核心数最多的型号：E-2288G（6核）*
10. *频率最高的型号：E-2288G（3.7GHz基础频率，睿频可达5.0GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD：[Ryzen 7 2700X](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Ryzen+7+2700X&zhida_source=entity)*

1. *、Intel：Core i7-8700K*
2. *具体发布时间：2018年陆续推出，其中E-2100系列在2018年初，E-2200系列在2018年末*

### *Xeon Scalable系列 (Coffee Lake)*

- *适用性：Xeon Scalable系列采用了Skylake-SP和后续的[Cascade Lake](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Cascade+Lake&zhida_source=entity)*

- *-SP架构，因此没有基于Coffee Lake架构的产品。*

### *Xeon W系列 (Coffee Lake)*

- *适用性：没有基于Coffee Lake架构的Xeon W系列处理器。* 

综上所述，Coffee Lake架构期间只E系列（Xeon E3 v6系列）的Xeon E-2100/E-2200系列处理器，而没有Xeon  E5、W系列或Scalable系列处理器基于该架构的产品。这些处理器主要面向入门级工作站和小型企业用户，提供了一定程度上的性能提升和更好的性价比。

| 指令集特性     | Skylake架构                                          | Coffee Lake架构                                      | 改进或新增功能                                        |
| -------------- | ---------------------------------------------------- | ---------------------------------------------------- | ----------------------------------------------------- |
| AVX            | 支持 AVX1.0 和 AVX2.0                                | 支持 AVX1.0、AVX2.0 和 AVX-512                       | 无变化，但部分处理器支持AVX-512，适用于更高负载的任务 |
| FMA            | 支持 FMA3（Fused Multiply-Add）                      | 支持 FMA3                                            | 无变化，继续加速浮点数运算，提升科学计算性能          |
| AES-NI         | 支持 AES-NI                                          | 支持 AES-NI                                          | 无变化，继续加速AES加解密操作                         |
| CLMUL          | 支持 CLMUL                                           | 支持 CLMUL                                           | 无变化，支持加速乘法运算，尤其在加密算法中使用        |
| TSX            | 支持 TSX（Transactional Synchronization Extensions） | 支持 TSX（Transactional Synchronization Extensions） | 无变化，继续支持硬件事务同步                          |
| AVX-512        | 支持 AVX-512（仅限部分处理器）                       | 支持 AVX-512                                         | 无变化，但更多处理器支持此指令集，提升高性能计算任务  |
| BMI1/BMI2      | 支持 BMI1 和 BMI2                                    | 支持 BMI1 和 BMI2                                    | 无变化，优化位操作，如位设置、清除和加密运算          |
| RDRAND         | 支持硬件随机数生成指令                               | 支持硬件随机数生成指令                               | 无变化，增强加密算法的安全性和性能                    |
| Intel SGX      | 支持 Intel SGX                                       | 支持 Intel SGX                                       | 无变化，继续提供硬件加密支持                          |
| Intel DL Boost | 不支持                                               | 支持 Intel DL Boost（仅限部分Coffee Lake处理器）     | 新增对深度学习推理加速的支持，提高AI应用性能          |

![img](https://pic4.zhimg.com/v2-b20d668f7d0df8bebf3193a0da949ab5_1440w.jpg)

------

## 八，Whiskey Lake：为了移动而“又”逝去的一代

Whiskey Lake架构是英特尔在2018年推出的微架构，主要用于移动平台的U系列处理器。对于服务器和工作站领域，英特尔并没有推出基于Whiskey Lake架构的Xeon E3、E5、W系列或Scalable系列处理器。

### 概述

- 适用性：没有基于Whiskey Lake架构的Xeon E3、E5、W系列或Scalable系列处理器。

![img](https://pic3.zhimg.com/v2-9df7b5728f3d21fe1ff8db7aee1d89e0_1440w.jpg)

------

## 九，Cascade Lake：被分割的三代人，Coffee只有E，Cascade只有Scalable和W

Cascade Lake架构是英特尔在2019年推出的一个重要微架构，主要用于服务器和数据中心市场。以下是基于Cascade Lake架构的Xeon  E3（已被重新命名为Xeon E系列）、E5（已被重新命名为Xeon Scalable系列）、W系列的详细信息。

### *Xeon E-2200系列 (Cascade Lake)*

- *适用性：没有基于Cascade Lake架构的E系列处理器。*

### *Xeon Scalable系列 (Cascade Lake-SP)*

1. *名称：Xeon Platinum/Gold/Silver/Bronze，发布年代：2019年Q2-Q4，架构名称：Cascade Lake-SP，nm工艺：14nm*
2. *改进点：支持更多的核心数（最多28个核心），增强了多线程处理能力。提高了安全性特性，如Intel Optane DC持久内存支持。增强了网络和存储加速功能。改进了AI推理性能，支持bfloat16数据格式。*
3. *插槽类型：LGA 3647*
4. *主板芯片组：C620系列等*
5. *缓存配置：根据具体型号而定，最高可达38.5MB Intel Smart Cache。*
6. *PCIe 通道数量：最多48条PCI-E 3.0通道*
7. *市场评价：广泛应用于数据中心和高性能计算环境，得到了企业用户的认可。*
8. *不足：价格较高，功耗较大。对于某些非AI工作负载，可能不是最优选择。*
9. *核心数最多的型号：Platinum 9282（56核）*
10. *频率最高的型号：Gold 6258R（2.7GHz基础频率，睿频可达4.0GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD：EPYC 7002系列，Intel：Core i9-9980XE*
12. *具体发布时间：2019年陆续推出，其中部分型号在2019年初发布*

### *Xeon W系列 (Cascade Lake-W)*

1. *名称：Xeon W-3200/W-2200，发布年代：2019年Q4，架构名称：Cascade Lake-W，nm工艺：14nm*
2. *改进点：最多支持28个核心，大幅增强了多线程处理能力。提供了更高的内存带宽和支持的内存容量。支持更多的PCIe通道，提高了扩展性。*
3. *插槽类型：LGA 4189（W-3200）/LGA 3647（W-2200）*
4. *主板芯片组：C621等*
5. *缓存配置：最大38.5MB Intel Smart Cache（以W-3275为例）*
6. *PCIe 通道数量：最多64条PCI-E 3.0通道*
7. *市场评价：受到了专业创作者和工程师的好评，适合高端工作站用户。*
8. *不足：成本较高，平台复杂度增加。功耗较大，尤其是高核心数型号。*
9. *核心数最多的型号：W-3275（28核）*
10. *频率最高的型号：W-2295（3.0GHz基础频率，睿频可达4.5GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD：Ryzen Threadripper 3990X，Intel：Core i9-9980XE*
12. *具体发布时间：2019年11月*

综上所述，Cascade Lake架构期间推出了Xeon E-2200系列、Xeon W系列以及Xeon Scalable系列处理器。这些处理器代表了当时的技术前沿，进一步巩固了英特尔在服务器、工作站市场的地位，并为后续产品的发展奠定了基础。

| 指令集特性            | Coffee Lake架构                                      | Cascade Lake架构                                     | 改进或新增功能                                               |
| --------------------- | ---------------------------------------------------- | ---------------------------------------------------- | ------------------------------------------------------------ |
| AVX                   | 支持 AVX1.0 和 AVX2.0                                | 支持 AVX1.0、AVX2.0 和 AVX-512                       | 无变化，但更多处理器支持AVX-512，适用于更高负载的任务        |
| FMA                   | 支持 FMA3（Fused Multiply-Add）                      | 支持 FMA3                                            | 无变化，继续加速浮点数运算，提升科学计算性能                 |
| AES-NI                | 支持 AES-NI                                          | 支持 AES-NI                                          | 无变化，继续加速AES加解密操作                                |
| CLMUL                 | 支持 CLMUL                                           | 支持 CLMUL                                           | 无变化，支持加速乘法运算，尤其在加密算法中使用               |
| TSX                   | 支持 TSX（Transactional Synchronization Extensions） | 支持 TSX（Transactional Synchronization Extensions） | 无变化，继续支持硬件事务同步                                 |
| AVX-512               | 支持 AVX-512（仅限部分处理器）                       | 支持 AVX-512                                         | 无变化，但Cascade Lake的支持范围更广，特别是在数据中心处理器上 |
| BMI1/BMI2             | 支持 BMI1 和 BMI2                                    | 支持 BMI1 和 BMI2                                    | 无变化，优化位操作，如位设置、清除和加密运算                 |
| RDRAND                | 支持硬件随机数生成指令                               | 支持硬件随机数生成指令                               | 无变化，增强加密算法的安全性和性能                           |
| Intel SGX             | 支持 Intel SGX                                       | 支持 Intel SGX                                       | 无变化，继续提供硬件加密支持                                 |
| Intel DL Boost        | 支持 Intel DL Boost（仅限部分Coffee Lake处理器）     | 支持 Intel DL Boost（仅限部分Cascade Lake处理器）    | 无变化，增强对深度学习推理任务的加速支持                     |
| Intel Optane DC       | 不支持                                               | 支持 Intel Optane DC Persistent Memory               | 新增，提高大内存负载、低延迟访问的性能                       |
| DDI (Data Direct I/O) | 不支持                                               | 支持 DDI（Data Direct I/O），提高数据中心I/O性能     | 新增，提高数据中心和大规模并行计算的性能                     |

![img](https://pic1.zhimg.com/v2-96c381673b9736bfbf5acfe8039f7aa0_1440w.jpg)

------

## 十，[Ice Lake](https://zhida.zhihu.com/search?content_id=251491023&content_type=Article&match_order=1&q=Ice+Lake&zhida_source=entity)

## ：只剩Scalable的最后一代

Ice Lake架构是英特尔在2019年推出的微架构，最初应用于移动平台的U系列和Y系列处理器。随后，英特尔推出了基于Ice Lake架构的Xeon  Scalable处理器，主要用于服务器和数据中心市场。以下是基于Ice Lake架构的Xeon E3、E5（已被重新命名为Xeon  Scalable系列）、W系列以及Scalable系列处理器的详细信息。

### Xeon E系列 (Ice Lake时期)

对于Xeon E系列，在Ice Lake时期并没有推出新的E系列处理器。Xeon E系列在Ice Lake时期继续使用Coffee Lake架构的产品，直到后来的更新。

### *Xeon Scalable系列 (Ice Lake-SP)*

1. *名称：Xeon Platinum/Gold/Silver/Bronze，发布年代：2020年Q4 - 2021年Q1，架构名称：Ice Lake-SP，nm工艺：10nm*
2. *改进点：支持更多的核心数（最多40个核心），增强了多线程处理能力。提高了安全性特性，如Intel Software Guard Extensions (SGX) 和 Intel Total Memory Encryption  (TME)。增强了网络和存储加速功能。改进了AI推理性能，支持bfloat16数据格式，并引入了DL  Boost技术。支持更快的内存类型（DDR4-3200）和更高的内存容量。*
3. *插槽类型：LGA 4189*
4. *主板芯片组：C621等*
5. *缓存配置：根据具体型号而定，最高可达77MB Intel Smart Cache。*
6. *PCIe 通道数量：最多64条PCI-E 4.0通道*
7. *市场评价：广泛应用于数据中心和高性能计算环境，得到了企业用户的认可。特别是在AI推理和安全应用方面表现突出。*
8. *不足：价格较高，功耗较大。对于某些非AI工作负载，可能不是最优选择。*
9. *核心数最多的型号：Platinum 8380（40核）*
10. *频率最高的型号：Gold 6358P（2.9GHz基础频率，睿频可达4.0GHz）*
11. *同时代的 AMD 和 Intel 消费级 CPU：AMD：EPYC 7003系列（Milan）,Intel：Core i9-10980XE*
12. *具体发布时间：2020年10月开始陆续推出*

### Xeon W系列 (Ice Lake时期)

在Ice Lake时期，**Xeon W系列并没有直接采用Ice Lake架构**，而是继续使用之前的架构产品。因此，在Ice Lake时期，Xeon W系列的主要特点仍然基于Skylake-X或Cascade Lake架构。

### 总结

- **Xeon Scalable系列**确实推出了基于**Ice Lake-SP架构**的处理器，这些处理器主要面向服务器和数据中心市场。
- **Xeon W系列**和**Xeon E系列**在Ice Lake时期没有直接采用Ice Lake架构，而是继续使用之前的架构产品。

| 指令集特性      | Cascade Lake架构                                     | Ice Lake架构                                                 | 改进或新增功能                                        |
| --------------- | ---------------------------------------------------- | ------------------------------------------------------------ | ----------------------------------------------------- |
| AVX             | 支持 AVX1.0 和 AVX2.0                                | 支持 AVX1.0、AVX2.0 和 AVX-512                               | 无变化，但更多处理器支持AVX-512，适用于更高负载的任务 |
| FMA             | 支持 FMA3（Fused Multiply-Add）                      | 支持 FMA3                                                    | 无变化，继续加速浮点数运算，提升科学计算性能          |
| AES-NI          | 支持 AES-NI                                          | 支持 AES-NI                                                  | 无变化，继续加速AES加解密操作                         |
| CLMUL           | 支持 CLMUL                                           | 支持 CLMUL                                                   | 无变化，支持加速乘法运算，尤其在加密算法中使用        |
| TSX             | 支持 TSX（Transactional Synchronization Extensions） | 支持 TSX（Transactional Synchronization Extensions）         | 无变化，继续支持硬件事务同步                          |
| AVX-512         | 支持 AVX-512（仅限部分处理器）                       | 支持 AVX-512                                                 | 新增，改进了对向量并行优化和复杂计算的加速            |
| BMI1/BMI2       | 支持 BMI1 和 BMI2                                    | 支持 BMI1 和 BMI2                                            | 无变化，优化位操作，如位设置、清除和加密运算          |
| RDRAND          | 支持硬件随机数生成指令                               | 支持硬件随机数生成指令                                       | 无变化，增强加密算法的安全性和性能                    |
| Intel SGX       | 支持 Intel SGX                                       | 支持 Intel SGX                                               | 无变化，继续提供硬件加密支持                          |
| Intel DL Boost  | 支持 Intel DL Boost（仅限部分Cascade Lake处理器）    | 支持 Intel DL Boost（仅限部分Ice Lake处理器）                | 无变化，增强对深度学习推理任务的加速支持              |
| Intel Optane DC | 不支持                                               | 支持 Intel Optane DC Persistent Memory                       | 新增，提高大内存负载、低延迟访问的性能                |
| VNNI            | 不支持                                               | 支持 VNNI（Vector Neural Network Instructions），加速神经网络推理处理 | 新增，提高神经网络推理效率，特别是在AI应用中非常重要  |
| Intel Flex IT   | 不支持                                               | 支持 Flex IT（Flexible Instruction Trace），增强多线程支持   | 新增，提升高负载多线程计算场景中的性能                |

### **指令集之间的差异和关键改进总结**

![img](https://pica.zhimg.com/v2-4a80ba1c0fabe7592e97651b58af9b20_1440w.jpg)

------

## 总结语：E和W会不会从此成为洋垃圾的代名词？？？

截至2024年底，英特尔尚未推出基于Tiger Lake架构的Xeon E3、E5、W系列或Scalable系列处理器。Tiger Lake架构主要应用于消费级市场，特别是笔记本电脑和其他移动设备中的U系列和H系列处理器。

### 概述

- 适用性：没有基于Tiger Lake架构的Xeon E、W系列或Scalable系列处理器。

![img](https://pic4.zhimg.com/v2-c0153fcb115aac31278ea9180b811679_1440w.jpg)



编辑于 2024-12-14 10:56・IP 属地浙江

### 内容所属专栏

- ![智能计算：框架&算法](https://picx.zhimg.com/v2-f111d7ee1c41944859e975a712c0883b_l.jpg?source=172ae18b)

  ## [智能计算：框架&算法](https://www.zhihu.com/column/c_1763731262546956288)

  囤积一些智能计算的故事和材料

