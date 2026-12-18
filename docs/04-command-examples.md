# 指令说明

本文档提供管理员手机号码支持的一些短信指令内容示例。  


## GET 指令

管理员手机号码发送以下短信内容到 Air724UG 开发板上的 SIM 卡可以获取相关信息。  

- 获取 Air724UG 开发板上的用户参数详细配置：  
    ```text
    GET | config
    ```
- 获取 Air724UG 开发板的当前硬件状态：  
    ```text
    GET | status
    ```


## SET 指令

管理员手机号码发送以下短信内容到 Air724UG 开发板上的 SIM 卡可以修改用户参数配置。  

- 设置管理员手机号码（会有二次验证）：  
    ```text
    SET | admin_num | 10001
    ```
- 设置收件邮箱字段值：  
    ```text
    SET | email_to | aaa@foxmail.com
    ```
- 设置邮箱服务器字段值：  
    ```text
    SET | smtp_host | smtp.163.com
    SET | smtp_port | 465
    ```
- 设置发件邮箱字段值：  
    ```text
    SET | smtp_user | bbb@foxmail.com
    SET | smtp_passwd | AAABBBCCCDDD
    ```
- 设置白名单、黑名单字段值：  
    ```text
    SET | white_list | 话费,余额,流量
    SET | black_list | 拒收,请回复
    ```

> 具体支持的字段需要查询项目中 `src\config.lua` 文件的 `USER_DEFAULT_CONFIG` 变量所包含字段。  


## RUN 指令

管理员手机号码发送以下短信内容到 Air724UG 开发板上的 SIM 卡可以执行一些简单动作。  

- 查询电信 SIM 卡流量剩余：  
    ```text
    RUN | sms | 10001 | 109
    ```
- 执行远程链接中的指令：  
    ```text
    RUN | remote | termbin.com/5sri
    ```
- 执行远程固件更新操作：  
    ```text
    RUN | update | https://github.com/dancying/file-host-test/releases/download/v2.0.1/air724ug_test.bin
    ```


## 注意事项

管理员号码可以使用以下任意一个方式设置：  

- 烧录代码前编辑 `src\config.lua` 文件并设置 `admin_num` 字段值；  
- 旧管理员号码发送修改指令短信到 Air724UG 上的 SIM 卡后会触发修改流程；  
- 新管理员号码拨打电话到 Air724UG 上的 SIM 卡并等待接通，接通后长按 Air724UG 上的 USB BOOT 按键三秒；  

---

管理员号码发送的短信内容符合以下情况可能会触发运营商风控：  

- 短信内容过长，例如单条短信中包含多条指令（尽量不要包含太多指令）；  
- 短信内容包含链接地址，例如 RUN 指令的 remote 或 update 分支（可以删除链接地址中的 `https://` 前缀）；  

> 触发运营商风控后，会有一段时间 Air724UG 上的 SIM 卡无法收到普通号码的短信。  

---

RUN 指令中的 remote 分支需要 URL 返回的数据是纯文本，不能是 HTML 文本。  

例如可以使用 termbin 网站保存相关指令，步骤如下：  

1. 在一台 Linux 系统上新建包含指令内容的文本文件（不要包含账号密码等敏感内容）：  
    ```text
    SET | white_list | 话费,余额
    SET | black_list | 拒收,请回复
    GET | status
    ```
2. 将文本内容推送到 termbin 网站，推送成功后会返回一个链接地址：  
    ```sh
    cat sms_remote_cmd.txt | nc termbin.com 9999
    ```

> 该指令主要是用于应对管理员短信不能发送太长内容和不能发送链接地址的场景。  

---

RUN 指令中的 update 分支需要有对应的 `.bin` 升级文件。  

如果本项目在 GitHub 提供了 Releases 并包含 `.bin` 文件，则可以使用该文件链接地址。  

> 本项目可能不会频繁更新，所以远程升级功能不一定能用上。  
