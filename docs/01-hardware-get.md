# 硬件信息

本文档提供项目所用的硬件说明和一些注意事项。  


## 硬件列表

本项目所用到的硬件如下所示：  

| 序号 | 硬件名称 | 数量 | 描述 |
| :---:  | :--- | :---: | :--- |
| 01 | 银尔达 Air724UG 开发板 | 1 | 运行 Lua 代码，接收短信和发送邮件 |
| 02 | 4G FPC 天线（IPEX 接口） | 1 | 增加开发板的 SIM 卡信号强度 |
| 03 | Micro USB 数据线 | 1 | 硬件开发调试，烧录代码 |
| 04 | USB 转 XH2.54 端子供电线 | 1 | 开发板独立供电线 |
| 05 | 中国电信 SIM 卡 | 1 | 闲置手机卡，接收短信和注册网络 |


## 硬件图示

<details>
  <summary>硬件图片（点击展开）：银尔达 Air724UG 正面图</summary>
  <img alt="银尔达 Air724UG 正面图" src="./images/01-air724ug-front-view.jpg" width="100%">
</details>
<details>
  <summary>硬件图片（点击展开）：银尔达 Air724UG 背面图</summary>
  <img alt="银尔达 Air724UG 背面图" src="./images/01-air724ug-back-view.jpg" width="100%">
</details>
<details>
  <summary>硬件图片（点击展开）：银尔达 USB 转 XH2.54 供电线</summary>
  <img alt="银尔达 USB 转 XH2.54 供电线" src="./images/01-usb-power-cable.jpg" width="100%">
</details>
<details>
  <summary>硬件图片（点击展开）：Micro USB 数据线</summary>
  <img alt="Micro USB 数据线" src="./images/01-micro-usb-cable.jpg" width="100%">
</details>
<details>
  <summary>硬件图片（点击展开）：银尔达 4G FPC 天线</summary>
  <img alt="银尔达 4G FPC 天线" src="./images/01-4g-fpc-antenna.jpg" width="100%">
</details>


## 获取渠道

本项目所用的银尔达 Air724UG 开发板从某宝购入，于 2024-05-05 实付款 35.80 元。  

商品规格： Core-Air724UG-A-IPEX 套餐 7 ，AT 固件。  

> 该规格的商品已下架，目前（2026-12-10）可购买并推荐的商品规格为：  
> 商品规格： Core-Y100m-A 套餐 1 （座子），实付款 23.00 元；该套餐为裸板，不带天线，谨慎购买；  
> 商品规格： Core-Y100m-A 套餐 3 （座子），实付款 29.50 元；该套餐带有 4G 船桨天线和 XH2.54-7P 线；  

---

该开发板带有一个 Micro USB 接口，在本项目中主要用于烧录 Lua 代码和打印日志。  

一般十块钱以内就可以购买到一条比较好的 Micro USB 数据线，太贵的也没有必要。  

---

USB 转 XH2.54 供电线一般也是在五块钱以内，只需要注意和开发板的座子卡口方向。  

如果开发板不是带有座子的版本，可以使用电烙铁把 USB 内的供电线焊接到开发板上。  

---

手机 SIM 卡按需选择运营商，目前电信最低套餐 5 元，联通 8 元，移动和广电不清楚。  


## 供电接线

USB 转 XH2.54 供电线接入 Air724UG 开发板需要注意区分正负极。  

USB 线内一般带有红线和黑线，其中红线代表正极，黑线代表负极。  

**红线（正极）接开发板的 VIN 针脚；**  
**黑线（负极）接开发板的 GND 阵脚；**  

> 本项目所用的 Air724UG 只需要一个 USB 供电口即可正常运行。  
> 常见 USB 供电口有：电脑、路由器、电视机、充电宝、插线板等。  
