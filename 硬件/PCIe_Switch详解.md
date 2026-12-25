# PCIe Switch 详解
## [来，一块来了解下PCIe Switch](https://zhuanlan.zhihu.com/p/11888184041)

[![树哥谈芯](https://pic1.zhimg.com/50/v2-3507a92ef3d891319e8e53df6d794dfb_l.jpg?source=b6762063)](https://www.zhihu.com/people/conv-43)

[树哥谈芯](https://www.zhihu.com/people/conv-43)

前沿智能探索者/芯片领域践行者

54 人赞同了该文章

![来，一块来了解下PCIe Switch](https://picx.zhimg.com/v2-d926efef29c9e8658df35a2a90d65ff3_720w.jpg?source=7e7ef6e2&needBackground=1)

【按】曾经就在去年，以博通SS26为代表的PCle Switch芯片需求异常多，不仅现货少，报价还从**5500美元飙到20000美元**！这是个什么鬼，我们一块来看看

![img](https://pic3.zhimg.com/v2-34dc2ba0b72a398d60bfe4c0108e5010_1440w.jpg)

在今天的信息化和智能化社会，PCIe（Peripheral Component Interconnect Express）技术已经成为计算机硬件中不可或缺的一部分。PCIe (Peripheral  Component Interconnect Express)  ，简称PCI-E，官方简称PCIe，是继ISA和PCI总线之后的第三代I/O总线，是一种设备高速连接标准，具备数据传输速率高，抗干扰能力强，传输距离远，功耗低等优点。

PCIe  Switch，顾名思义，是一种硬件设备，它在PCIe总线中扮演着交通枢纽的角色。它不仅可以扩展系统的连接能力，允许多个设备通过单个PCIe端口接入，还能实现设备间的数据交换和通信。在高性能计算、服务器集群、数据中心等场景中，PCIe Switch的作用愈发凸显。

## ① PCIe总线的拓扑结构

PCIe采用的是树形拓扑结构， 一般由根组件(Root Complex)，交换设备(Switch)，终端设备(Endpoint)等类型的PCIe设备组成

Root Complex: 根桥设备，是PCIe最重要的一个组成部件； Root Complex主要负责PCIe报文的解析和生成。RC接受来自CPU的IO指令，生成对应的PCIe报文，或者接受来自设备的PCIe TLP报文，解析数据传输给CPU或者内存。

Switch: PCIe的转接器设备，目的是扩展PCIe总线。和PCI并行总线不同，PCIe的总线采用了高速差分总线，并采用端到端的连接方式,  因此在每一条PCIe链路中两端只能各连接一个设备，  如果需要挂载更多的PCIe设备，那就需要用到switch转接器。switch在linux下不可见，软件层面可以看到的是switch的上行口（upstream port， 靠近RC的那一侧) 和下行口(downstream port)。

一般而言，一个switch 只有一个upstream port， 可以有多个downstream port.

PCIe endponit: PCIe终端设备，是PCIe树形结构的叶子节点。比如网卡，NVME卡，显卡都是PCIe ep设备。



![img](https://pic2.zhimg.com/v2-85666f60fd70572e397a747bb484ba81_1440w.jpg)

全球PCIe交换芯片（PCIe Switch）核心厂商包括Broadcom、Microchip和Texas  Instruments等，前三大厂商占有全球大约80%的份额。亚太是最大的市场，占有大约75%的份额。产品类型而言，PCIe  3.0是最大的细分，占有大约47%的份额。就下游来说，企业级是最大的下游领域，占有约45%的份额。

 根据不同产品类型，PCIe交换芯片细分为：PCIe 2.0、PCIe 3.0、PCIe 4.0、PCIe 5.0、PCIe 6.0

## ② PCIe Switch芯片

PCIe Switch，即PCIe开关或PCIe交换机，主要作用是实现 PCIe 设备互联，像服务器要实现CPU、GPU等组件互联，就离不开它。

有了PCle Switch，PCle从端对端的连接，变成多条总线连接，有效拓展了链路，形成一个高速的PCIe互联网络，从而实现多设备通信。

PCle Switch的高可拓展性、低功耗、低延迟、高可靠性、高灵活性等优势，使之广泛应用于机器学习、人工智能、超融合部署和存储系统中。



![img](https://pica.zhimg.com/v2-47a9c3ad75fbd27c28c488329204d8d8_1440w.jpg)

英伟达A100、H100等GPU可以分PCle和NVLink两种版本，GPU互联时用的是不同通道。PCle版本的GPU互联便是通过PCIe通道完成的，借助PCIe switch，系统可以实现CPU-GPU，GPU-GPU的连接。

## ③ PCIE Switch内部结构图



![img](https://picx.zhimg.com/v2-947704a4472775bbbdfd4db52bedeb87_1440w.jpg)

## ④ PCIe Switch的六大核心功能

**连接多个设备**：PCIe Switch打破了传统的一对一连接方式，允许多个设备同时连接到主机系统，极大地扩展了系统的连接性。



![img](https://pic4.zhimg.com/v2-f932f30b40528aa18ea99517648698f1_1440w.jpg)

**数据交换**：在PCIe Switch的支持下，设备之间可以直接进行数据传输，无需经过主机处理器，从而提高了数据传输效率。



![img](https://pic1.zhimg.com/v2-17f088956f9219f9c6973ed1867cbd9c_1440w.jpg)

**动态分配**：PCIe Switch支持带宽和资源的动态分配。根据设备的需求和系统的负载情况，它可以实时调整设备间的通信速率和优先级，确保数据传输的顺畅进行。

**NTB（Non-Transparent Bridge）**技术：NTB技术使得两个或多个系统之间能够直接通信，无需经过中间转换设备。这不仅提高了数据传输的效率，还降低了系统复杂性。



![img](https://pica.zhimg.com/v2-333b84e64317aa91a6742c5a98e9faf0_1440w.jpg)

**Peer to Peer通信**：Peer to Peer通信模式使得设备之间可以直接进行数据交换，无需通过主机系统。这种通信方式减少了数据传输的延迟，提高了系统的响应速度。



![img](https://picx.zhimg.com/v2-d37de91ea0adcfb0726066a72adf4841_1440w.jpg)

**IO虚拟化支持**：PCIe Switch支持多根IO虚拟化（MRIOV）和单根IO虚拟化（SRIOV）。MRIOV允许多个根端系统共享单个PCIe设备，而SRIOV则允许单个PCIe设备被划分为多个虚拟功能，实现资源的灵活分配和管理。

## ⑤PCIe Switch的详细工作原理



![img](https://pic2.zhimg.com/v2-a8ec40576640c581199de37727e0696d_1440w.jpg)

要了解PCIe Switch的工作原理，我们首先需要了解Virtual Switch的概念。Virtual Switch是将一个物理PCIe  Switch划分为多个虚拟Switch，实现多个Host共用一个Switch的功能。这些Virtual  Switch之间互不干扰，保证了数据传输的安全性和稳定性。

在配置方面，Virtual Switch可以是静态的也可以是动态的。静态配置需要在BIOS枚举前完成初始化，而动态分配则可以根据系统的实时需求进行带宽和资源的调整。动态分配的实现需要确保在修改配置时，相关的设备处于停止状态，以避免数据丢失或系统崩溃。

Peer to Peer通信是PCIe Switch内部实现高效数据传输的关键技术。通过卸载CPU和RAM之间的压力，Peer to Peer通信使得设备间可以直接进行数据传输，从而提高了数据传输的效率和系统的响应速度。



![img](https://pic2.zhimg.com/v2-b250e27dbec907df006240cfa87293e3_1440w.jpg)

## ⑥PCIe桥接器与NTB：连接世界的桥梁

PCIe桥接器是一种用于连接和转发PCI Express总线的设备。它可以将不同的PCIe总线连接起来，实现设备之间的通信和数据交换。在复杂的系统架构中，PCIe桥接器扮演着至关重要的角色。

NTB（Non-Transparent  Bridge）是PCIe桥接器的一种特殊类型。它允许两个主机系统通过PCIe总线进行直接通信，无需经过任何中间设备。NTB技术通过将每个主机呈现为对另一个主机的设备，实现了主机间的透明通信。这使得远程机器可以生成中断、访问内存范围以及执行直接内存访问（DMA）等操作，极大地提高了数据传输的效率和灵活性。



![img](https://picx.zhimg.com/v2-3abed8044ffaa0158ef14d5550308501_1440w.jpg)

在SoC（System on a  Chip）配置中，NTB技术得到了广泛应用。通过配置具有多个PCI端点（EP）实例的SoC，NTB功能可以将一个EP控制器的事务路由到另一个EP控制器，从而实现HOST1和HOST2之间的通信。这种通信方式不仅提高了数据传输的效率，还降低了系统的复杂性和成本。

## ⑦SR-IOV：虚拟化环境中的性能利器

SR-IOV（Single Root I/O Virtualization）是一种用于提高虚拟化环境中网络和存储设备性能的技术。在虚拟化环境中，多个虚拟机共享物理资源，而SR-IOV技术则允许单个物理设备在多个虚拟机之间共享，同时保持高性能和低延迟。



![img](https://pica.zhimg.com/v2-16608bfc603c782cf00ae469f9dec098_1440w.jpg)

SR-IOV通过在物理设备上创建多个虚拟功能（Virtual  Functions，VFs）来实现资源的共享。每个VF都可以被分配给一个虚拟机，使得虚拟机可以直接访问物理设备，绕过虚拟交换机和虚拟机监视器（如Hypervisor）。这种直接访问的方式减少了数据传输的延迟，提高了系统的响应速度。

SR-IOV技术的优势在于它提供了更高的I/O性能和更低的延迟。由于虚拟机可以直接访问物理设备，无需经过额外的虚拟化层，因此数据传输的效率得到了显著提升。此外，SR-IOV还支持热插拔和动态资源分配，使得系统可以根据实际需求进行灵活的资源配置和管理。

在实际应用中，SR-IOV技术已经广泛应用于各种虚拟化场景，如云计算、大数据处理等。通过利用SR-IOV技术，企业可以构建更高效、更灵活的IT基础设施，



![img](https://pic3.zhimg.com/v2-d105b2216cb843664f20c472cedfda84_1440w.jpg)

## ⑧选择PCIe Switch时考虑


**1. 带宽和通道数**
选择 PCIe 互连交换机时，主要考虑因素是带宽和通道数。最先进的交换机提供 256 个通道，总带宽为 2,048  GB/s，为高速数据传输和可扩展性奠定了坚实的基础。此设置支持多个设备并确保它们之间的高效通信，减少瓶颈并提高整体系统性能。根据 PCI-SIG 的报告，PCIe 5.0 标准每通道支持高达 32 GT/s，显着提高了数据传输速率，凸显了高带宽交换机对于现代应用的重要性。

**2. 可扩展性**
可扩展性是确保您的投资面向未来的另一个关键因素。确保您选择的 PCIe 交换机能够随着系统的增长容纳更多设备和更高的带宽需求。例如，具有 256  个通道的交换机可提供显着的可扩展性，允许在不影响性能的情况下进行广泛的扩展。随着数据中心的发展和应用程序的要求越来越高，对可扩展 PCIe  基础设施的需求变得更加迫切，这凸显了选择能够随着您的需求而增长的交换机的重要性。

**3. 延迟**
低延迟对于需要实时数据处理的应用程序至关重要，例如金融交易平台、高性能计算 (HPC) 和数据中心工作负载。评估交换机的延迟特性以确保其满足您的应用程序的要求。高品质交换机提供最小的延迟  (<100ns)，确保高效、及时的数据传输。与前代产品相比，新一代 PCIe 5.0  交换机可以实现更低的延迟，从而增强对延迟敏感的应用程序的性能。

**4、兼容性**
与现有硬件和软件的兼容性对于避免集成问题至关重要。检查是否符合最新的 PCIe 标准（例如 PCIe 4.0 或 PCIe  5.0），并确保交换机向后兼容旧设备。这种兼容性可确保无缝集成并最大限度地提高当前基础设施的效用。 PCI-SIG  的兼容性指南强调了确保新交换机与现有系统无缝协作的重要性，以避免代价高昂的升级和停机。
**5. 可靠性和冗余性**
可靠性是不容协商的，尤其是在关键任务环境中。寻找具有内置冗余功能的交换机，例如热插拔组件和纠错码 (ECC) 支持。这些功能增强了系统弹性，最大限度地减少停机时间并确保数据完整性。 PCIe 交换机中 ECC  和冗余的实施对于在高风险环境中保持数据完整性和系统正常运行时间至关重要。

**6. 电源效率**
电源效率是现代数据中心和企业环境中日益受到关注的问题。选择能够平衡性能与功耗的 PCIe 交换机。高效的电源管理可降低运营成本并符合可持续发展目标。如今，下一代 PCIe 交换机的设计考虑了电源效率，这对于减少数据中心的整体能源足迹至关重要。
**7. 管理和监控能力**
有效的管理和监控能力对于保持最佳性能至关重要。选择具有高级管理功能的交换机，例如远程监控、诊断工具和用户友好的界面。这些功能简化了维护、故障排除和性能调整。远程管理和监控 PCIe 交换机的能力可以显着提高运营效率并降低维护成本。

**8. 面向未来**
随着数据密集型应用程序的不断发展，使您的基础设施面向未来变得越来越重要。同时支持 PCIe 和 CXL（Compute Express Link）标准的混合交换机提供了引人注目的解决方案。 CXL  是一种开放标准互连，旨在通过在数据中心 CPU、GPU 和其他加速器之间提供高速、低延迟的通信来增强这些组件的性能和效率。通过集成对 PCIe 和 CXL 的支持，混合交换机可确保与当前 PCIe 设备的兼容性，同时支持采用下一代支持 CXL  的硬件。这种双重支持最大限度地提高了灵活性和可扩展性，允许随着新技术的出现而无缝升级和扩展。此外，此类混合交换机可以优化资源利用率、提高内存一致性并减少延迟，使其成为寻求领先技术进步的数据中心和 HPC 环境的理想选择。
投资合适的 PCIe  Switch不仅仅是为了满足当今的要求；还为了满足需求。这是关于准备您的基础设施以支持下一代技术进步。选择正确的 PCIe  互连交换机是影响系统性能、可扩展性和可靠性的关键决策。通过仔细考虑所有变量，您可以做出明智的选择，以满足您当前的需求和未来的增长。

【参考文献】

1. [https://blog.51cto.com/u_16213563/11501101](https://link.zhihu.com/?target=https%3A//blog.51cto.com/u_16213563/11501101)
2. [PCIe Switch全解析：一文让你秒懂！ (webzonl.com)](https://link.zhihu.com/?target=https%3A//www.webzonl.com/cms/700.html)
3. [Selecting the Right PCIe Interconnect Switch for Today, and Tomorrow (technative.io)](https://link.zhihu.com/?target=https%3A//technative.io/selecting-the-right-pcie-interconnect-switch-for-today-and-tomorrow/)

