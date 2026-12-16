# 烧录代码

本文档提供代码烧录的步骤说明。  


## 获取源码

烧录代码之前需要先获取项目源码，可以使用 git 命令克隆仓库或直接下载仓库源码。  

使用以下 git 命令克隆项目仓库源码到本地。  

```sh
git clone https://github.com/Dancying/Air724UG-Message-Forwarding-Via-Email.git
```

如果没有安装 git 工具，也可以在浏览器中打开以下链接地址以直接下载项目仓库源码。  

```text
https://github.com/Dancying/Air724UG-Message-Forwarding-Via-Email/archive/refs/heads/main.zip
```


## 修改配置

进入已下载的项目源码目录，使用文本编辑器打开 `src\config.lua` 文件。  

编辑其中的 `USER_DEFAULT_CONFIG` 变量的字段值，以下为示例值：  

```lua
-- 用户默认配置局部常量
local USER_DEFAULT_CONFIG = {
    admin_num         = "10000",                  -- 管理员手机号码
    email_to          = "aaa@foxmail.com",        -- 收件人邮箱地址
    smtp_host         = "smtp.163.com",           -- SMTP 服务器地址
    smtp_port         = "465",                    -- SMTP 服务器端口
    smtp_user         = "bbb@163.com",            -- SMTP 登录账户
    smtp_passwd       = "AAABBBCCCDDD",           -- SMTP 登录密码
    white_list        = "话费,余额,流量",          -- 白名单（逗号分隔字符串）
    black_list        = "拒收,请回复",             -- 黑名单（逗号分隔字符串）
}
```

> 本项目开发时所用的邮箱信息如下：  
> 收件箱： 使用 qq 邮箱，该邮箱可以在微信或者 QQ 中直接收取邮件，无需额外下载客户端；  
> 发件箱： 使用 163 邮箱，该邮箱普通账户每日可发送 300 封邮件，足够满足个人用户使用；  


## 开始烧录

打开 LuaTools 工具，进入项目管理界面，按照下图步骤信息烧录 Lua 代码。  

<details>
  <summary>操作步骤（点击展开）：LuaTools 项目管理界面中烧录 Lua 代码的详细步骤</summary>
  <img alt="LuaTools 项目管理界面中烧录 Lua 代码的详细步骤" src="./images/03-luatools-burn-steps.jpg" width="100%">
</details>

若有需要，也可以参考官方烧录教程： https://doc.openluat.com/wiki/21?wiki_page_id=1923#_74
