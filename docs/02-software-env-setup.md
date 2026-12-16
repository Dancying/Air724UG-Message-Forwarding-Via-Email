# 环境搭建

本文档提供项目所需的软件环境搭建说明。  


## 软件列表

以下是项目所用的必要软件列表：  

| 序号 | 软件 | 描述 | 官方地址 |
| :---:  | :--- | :--- | :---: |
| 01 | 展锐 8910 驱动 | 用于电脑识别 Air724UG 开发板 | [Official Site][8910_drive_url] |
| 02 | LuaTools 烧录工具 | 用于烧录代码到 Air724UG 开发板 | [Official Site][luatools_drive_url] |

[8910_drive_url]: https://doc.openluat.com/wiki/21?wiki_page_id=6908#_1
[luatools_drive_url]: https://doc.openluat.com/wiki/21?wiki_page_id=6909#LuaTools__10

> LuaTools 烧录工具和展锐 8910 驱动仅支持 Windows 系统，建议使用 Windows 10 及以上的系统。  


## 驱动安装

驱动程序直接选择对应 Windows 版本的安装程序运行安装即可，注意不要错把卸载程序当安装程序。  

<details>
  <summary>驱动文件（点击展开）：展锐 8910 驱动目录文件详情</summary>
  <img alt="展锐 8910 驱动目录文件详情" src="./images/02-8910-driver-directory.jpg" width="100%">
</details>


## 烧录工具

LuaTools 工具下载完成后直接运行，此时会提示更新，并可能会重复更新两到三次直到软件为最新版本。  

更新完成后下载 Air724UG 的最新 Core 固件进行代码烧录准备（该工具还提供了下载 USB 驱动的选项）。  

LuaTools 软件主界面点击上方工具栏的 **“合宙各种资源入口”** ，下拉菜单选择 **“软件资源下载”** 并找到 Air724UG 的资源。  

<details>
  <summary>软件界面（点击展开）：LuaTools 工具主页面中下载软件资源的入口</summary>
  <img alt="LuaTools 工具主页面中下载软件资源的入口" src="./images/02-luatools-download-entry.jpg" width="100%">
</details>
<details>
  <summary>软件界面（点击展开）：LuaTools 勾选并下载 Air724UG 的最新 Core 固件</summary>
  <img alt="LuaTools 勾选并下载 Air724UG 的最新 Core 固件" src="./images/02-luatools-core-firmware.jpg" width="100%">
</details>

打开项目管理界面，新建一个用于 Air724UG 的项目备用（项目名称可以随意命名）。  

<details>
  <summary>软件界面（点击展开）：LuaTools 主界面打开项目管理的按钮操作</summary>
  <img alt="LuaTools 主界面打开项目管理的按钮操作" src="./images/02-luatools-project-manage.jpg" width="100%">
</details>
<details>
  <summary>软件界面（点击展开）：LuaTools 项目管理界面创建一个新的项目</summary>
  <img alt="LuaTools 项目管理界面创建一个新的项目" src="./images/02-luatools-create-new-project.jpg" width="100%">
</details>
