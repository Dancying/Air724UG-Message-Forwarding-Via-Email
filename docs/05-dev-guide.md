# 开发文档

本文档提供项目开发时所用到的帮助文档和一些注意事项。  


## 禁用 RNDIS

项目开发时一定要先禁用 RNDIS 功能，否则可能会让 Windows 系统使用 Air724UG 上的 SIM 卡流量上网。  

使用 Micro USB 数据线连接 Air724UG 和 Windows 系统，并选择以下任一方式禁用 RNDIS 功能。  

方式一： 打开 **设备管理器** ，展开 **网络适配器** ，然后禁用 RNDIS 设备。  

<details>
  <summary>操作步骤（点击展开）：Windows 设备管理器中禁用 RNDIS 设备</summary>
  <img alt="Windows 设备管理器中禁用 RNDIS 设备" src="./images/05-disable-rndis-device.jpg" width="100%">
</details>

方式二： 打开 **控制面板** ，进入 **网络和 Internet** ，进入 **网络和共享中心** ，进入 **更改适配器设置** 。  

<details>
  <summary>操作步骤（点击展开）：Windows 更改适配器界面禁用 RNDIS 网络</summary>
  <img alt="Windows 更改适配器界面禁用 RNDIS 网络" src="./images/05-disable-rndis-network.jpg" width="100%">
</details>


## 固件选择

本项目需要 Air724UG 在接通电话后使用 TTS 语音播报，故需要底层 Core 支持 TTS 功能。  

同时项目所用的 SIM 卡为电信运营商，因此需要底层 Core 支持 VOLTE 功能。  

最终项目开发时只能使用 `TTS_NOLVGL_FLOAT` 的固件，非电信 SIM 卡也可以选择其他固件。  

<details>
  <summary>固件功能（点击展开）：Air724UG 底层 Core 支持的功能对比列表</summary>
  <img alt="Air724UG 底层 Core 支持的功能对比列表" src="./images/05-core-firmware-list.jpg" width="100%">
</details>


## 文档资料

Air724UG 资料包： https://doc.openluat.com/wiki/21?wiki_page_id=1913

Air724UG 所有开发文档的总入口。  

---

Lua 基础语法： https://doc.openluat.com/wiki/21?wiki_page_id=1925

学习基本的 Lua 语法，包括变量类型、分支判断、循环等基础语法。  

---

Lua 5.1 函数方法： https://www.lua.org/manual/5.1/

查询 Lua 标准库包含的模块、函数，例如字符串方法、表方法等。  

---

内部 API 接口： https://doc.openluat.com/wiki/21?wiki_page_id=2085

底层 Core 固件提供的 API 接口，这部分模块可以直接使用，无需 require 导入。  

---

外部 API 接口： https://doc.openluat.com/wiki/21?wiki_page_id=2086

基于底层 Core 封装的外部 API 接口，这部分模块需要使用 require 显式导入。  

---

外部 API 源码： https://gitee.com/openLuat/Luat_Lua_Air724U/tree/master/script_LuaTask

外部 API 接口的源码，同时还有接口文档说明、接口使用示例代码等。  


## 参考项目

Lotlab 博客： https://www.lotlab.org/2021/10/17/air724ug-sms-forwarder/

一个简单的项目，代码简单易懂，适合新手快速入门 Air724UG 开发。  

---

GitHub 仓库： https://github.com/0wQ/test-1

一个比较知名的 Air724UG 短信转发项目，作者已经删库，但还是有 forks 仓库可以查阅源码。  
