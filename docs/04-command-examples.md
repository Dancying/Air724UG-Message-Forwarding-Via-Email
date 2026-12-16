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

管理员手机号码发送以下短信内容到 Air724UG 开发板上的 SIM 卡可以设置用户参数配置。  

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

> 具体支持的字段值需要查询项目中的 `src\config.lua` 文件中的 `USER_DEFAULT_CONFIG` 变量。  


## RUN 指令

管理员手机号码发送以下短信内容到 Air724UG 开发板上的 SIM 卡可以执行一些简单动作。  

- 查询 SIM 卡流量剩余：  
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

- 短信内容符合以下情况可能会触发运营商风控，风控会导致 Air724UG 开发板上的 SIM 卡一段时间内无法接收该号码的短信。  
    - 短信内容过长，例如超出单条短信的最长字数限制；  
    - 短信内容中包含链接地址（建议删除指令中链接地址的 `https://` 前缀）；  
- 执行 RUN 指令中的远程指令时需要保证获取到的文本是纯文本，不能是 HTML 格式的文本，以下是使用示例。  
    - 在一台 Linux 系统上创建一个包含指令内容的文本，内容示例如下：  
        ```text
        SET | white_list | 话费,余额
        SET | black_list | 拒收,请回复
        GET | config
        ```
    - 然后将文本内容推送到 termbin 网站（发布到该网站的文本内容不要包含敏感内容，例如账号密码）：  
        ```sh
        cat sms_remote_cmd.txt | nc termbin.com 9999
        ```
- 执行 RUN 指令中的远程更新指令时，需要项目提供对应的 `.bin` 升级文件（本项目不一定会经常维护，所以不确定该功能是否能用上）。  
