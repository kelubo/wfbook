# 树莓派 Pico 能做什么：项目点子清单

> 2027-01-01 整理。按手上型号分三档，Pico（RP2040）、Pico W（WiFi）、Pico 2（RP2350，双核 Cortex-M33/RISC-V Hazard3，520KB SRAM，3 个 PIO 块）。
> 关键差别：**有没有 W 决定能不能联网**；Pico 2 的 ADC 是 12 位，PIO 与 RP2040 基本兼容。

## 先说它的底子

| 资源 | 说明 |
|------|------|
| 双核 M0+ @133MHz（Pico 2 为 M33 @150MHz） | 裸机、MicroPython、C SDK 都行 |
| PIO（可编程 IO，8 个状态机） | 时序敏感活儿的杀手锏：发脉冲、抓 PPS、驱动 WS2812、自制总线 |
| ADC 12 位 500ksps，3 个可用通道（GP26–28） | 够测电压、电流、SWR 检波；不够做高速采样 |
| USB 1.1 设备/主机 | 可做 USB HID（键盘、鼠标、MIDI）、USB 串口设备、USB 主机读键盘鼠标 |
| 264KB SRAM + 2MB Flash | 跑不了 FFI/大缓冲，做仪器、控制、时序任务刚好 |

## 一、业余无线电 / 仪器仪表（和你库里 MySWR、NTPS、Radio 最贴）

1. **SWR 扫描桥 / 简易天线分析仪**（最推荐）
   Pico + 定向耦合器（或 AD8307 对数检波）+ Si5351/AD9833 作本振，扫 1–30MHz 出 SWR 曲线，USB CDC 或 Pico W 的网页出图。
   可复用 MySWR 的校准与显示思路，等于把"单点驻波表"升级成"扫频分析仪"。
2. **GPS 驯服 / 时间校准器**
   Pico + GPS 模块，PIO 精确捕获 PPS 上升沿（ns 级），输出诱发的 1PPS、测晶振漂移，或给 NTPS 做本地参考源/比对器。
3. **CW 电键 / Winkeyer 兼容器**
   USB HID 键盘 + 桨式电键输入，PIO 发键控波形（可带侧音），接电台 KEY 口；也能模拟 K1EL Winkey 串口协议给 N1MM/WSJT-X 用。
4. **电台 CAT 接口**
   USB 转 CI-V（ICOM）/ 串口电平转换；Pico 当 VFO 旋钮：编码器 + OLED + CAT 下发频率。
5. **频率计 / 信号源**
   PIO 做闸门计数测频（几十 MHz 以内），配合 AD9833/Si5351 做滤波器、晶体、天调的扫频测试台。
6. **WSPR / QRSS 信标发射机**
   Pico 控 Si5351 产生频移键控，GPS 定时，做 30m 波段的微功率信标（注意发射功率与执照范围）。
7. **功率/驻波数字表头**
   电流互感器/分压 + OLED 显示 功率、SWR、温度，带报警；体积比 Arduino 方案小，还能顺手联网上报。

## 二、家里 / Homelab 实用类

8. **机柜温湿度节点（Pico W）**
   DS18B20/DHT22 + MQTT 上报，接进 Prometheus/HomeAssistant，配 Ansible 统一部署，做个 Grafana 面板。
9. **Modbus 网关 / 采集器**
   Pico 做 Modbus RTU 从站采集，WiFi 转 Modbus TCP 或 MQTT，和 MyModbus 那套对接。
10. **USB 逻辑分析仪 / 调试探针**
    刷 sigrok 的 `pico-firmware`（24 通道、100MHz 级），零成本替代 Saleae；也能当 CMSIS-DAP / picoprobe 给别的板子下载调试。
11. **KVM / 一键操作盘**
    Pico 做 USB HID 键盘鼠标，配合 relais 或串口触发，一键切屏、远程开机后自动输密码。
12. **PS/2 键盘转 USB HID**
    库里 Arduino-PS2X 的 Pico 版：PIO 收 PS/2 帧，USB HID 输出，代码短、时序稳。

## 三、好玩 / 折腾向

13. **240p 复合视频或 DVI 输出**
    PIO 硬扛时序能做 320x240 的 DVI（RP2040 有个著名 demo），写个复古终端/小游戏。
14. **POV 旋转 LED 屏 / 频谱电子钟**
    PIO 驱动 WS2812 或电平转换器，旋转显示文字；或者做 8x32 点阵的音乐频谱（需外接麦克风模块）。
15. **复古 MIDI 控制器 / 音序器**
    USB MIDI 类设备，Pico 几行代码就是一块 MIDI 接口板，接按键做 loop 机。
16. **电子徽章 / 掌机**
    ST7789 屏 + 按键 + 小喇叭，复刻《Pong》《贪吃蛇》，聚会神器。
17. **USB 键盘宏 / 密码器**
    存一串密钥（注意脱敏），按一下自动敲；或做 TOTP 显示器。

## 四、电台补遗

- **老收音机数字频率显示 / VFO**：接本振测频 + OLED 显示，给 Radio 库里的矿石机、来复机、直放机加电子刻度盘。
- **传播指数显示器**：Pico W 拉 NOAA 的 SFI、Kp、A 指数，电子墨水屏常显，HF 开台前先看一眼。
- **USB 声卡 / 数字模式接口**：TinyUSB UAC 或 I2S 做电脑-电台音频接口，带 PTT 控制，用于 FT8/SSTV/RTTY。
- **RTTY / 摩尔斯音频解码**：ADC 采 8kHz 音频，Goertzel/过零判频，屏幕出字符。
- **SSTV 图片发射编码**：Pico 生成 Martin/Scottie 制式的音频，对讲机发慢扫描电视。
- **自动天线/滤波切换器**：继电器阵 + 频率跟随（CAT），波段变了自动换天线。
- **旋转器控制器**：步进 + 细分，模拟 GS-232 协议给电脑指向。
- **收发时序 + 功放保护**：TX/RX sequencer，过流/驻波联锁切断偏置。
- **场强仪 / 天线噪声比较仪**：AD8307/AD8313 + ADC，直观比较天线与前置放大器。

## 五、工作台仪器

- **T12 焊台控制器**：热电偶 ADC + 功率 MOSFET + PID + 编码器，开源方案很多。
- **简易示波器 / USB 电源监测**：ADC 500ksps 做音频段示波；INA219/INA226 记电压电流曲线。
- **LC 表 / ESR 表 / 谐振频率计**：分选 Radio 库拆机件的电容电感。
- **数控小功率电源 / 电子负载**：PWM + 闭环，低压实验够用。

## 六、天文 / 环境（贴 wfbook_天文）

- **快门线**：B 门、间隔拍摄、星轨延时。
- **星空亮度计 / 云量监测**：TSL2591 测天光，红外测温天空。
- **星野赤道仪 / 电动调焦 / 滤镜轮**：步进电机项目。
- **气象站**：风速脉冲、风向电位、雨量桶，Pico W 上报 MQTT。

## 七、Homelab / 桌面

- **串口 Console Server**：Pico W + UART 远程 console，救砖、自动复位。
- **心跳看门狗 + 电源按键**：检测主机失联后按电源键/切继电器，配 Ansible 部署。
- **断电/电池监控**：电池电压电流采样，断电事件 MQTT 上报，顺带给 NTPS 报时。
- **FIDO2/U2F 安全密钥**：刷开源 pico-fido 固件，几十元一块硬件密钥。
- **3D 打印机 Klipper MCU**：RP2040 可作 Klipper 从板/工具头板。
- **BLE 传感器**：Pico W 的 BLE 支持有限，做温湿度信标/门磁。
- **电子墨水屏桌面屏**：天气、日程、MyTodos 待办、传播指数一屏显示。

## 八、复古 / 趣味

- **小键盘 / 宏键盘**：RP2040 跑 QMK/KMK，6 键 + 旋钮。
- **USB 音频旋钮 / 剪辑控制器**：HID + 编码器调音量、剪片。
- **RFID 门禁 / 考勤**：RC522 读卡，联动 MyHome 门禁。
- **复古网络收音机**：Pico W + I2S DAC/VS1053。
- **数码管 / VFD / Nixie 时钟**：PIO 驱动 + NTP 对时。
- **自动浇花 / 鱼缸**：土壤湿度、水泵、液位。
- **声级计 / 噪声监测**：INMP441 I2S 麦 + 计权。

## 挑选建议

- 只想花一个周末出成果：**USB 逻辑分析仪**（刷固件即用）或 **PS/2 转 USB**。
- 想跟现有项目联动：**SWR 扫描桥**（衔接 MySWR）、**GPS 驯时器**（衔接 NTPS）、**机柜温湿度 MQTT 节点**（衔接 homelab）。
- 想练 PIO：**CW 键控器**或 **DVI 输出**。

## 开发环境备忘

- MicroPython：拖 UF2 进 U 盘即可，交互式 REPL，适合控制和联网。
- C/C++ SDK：pico-sdk + CMake，适合 PIO、USB 设备、时序硬活儿。
- 注意：Pico 的 3.3V IO 不耐 5V；接电台、传感器前先看电平；ADC 输入上限 3.3V，测量前分压。
