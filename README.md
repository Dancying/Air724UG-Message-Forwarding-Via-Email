<div align="center"><br>
  <h1>Air724UG-Message-Forwarding-Via-Email</h1>
  <p>本项目实现了在 Air724UG 模块上，以邮件的方式转发 SIM 卡的通知消息（来电消息 & 短信消息）。</p>
  <p>
    <a href="./docs/01-hardware-get.md">硬件信息</a>&nbsp;&nbsp;·&nbsp;&nbsp;
    <a href="./docs/02-software-env-setup.md">环境搭建</a>&nbsp;&nbsp;·&nbsp;&nbsp;
    <a href="./docs/03-code-flash.md">烧录代码</a>&nbsp;&nbsp;·&nbsp;&nbsp;
    <a href="./docs/04-command-examples.md">指令说明</a>&nbsp;&nbsp;·&nbsp;&nbsp;
    <a href="./docs/05-dev-guide.md">开发文档</a>
  </p>
</div>
<br>


## 功能特性

✅ **邮件转发 SIM 卡来电通知** : 来电号码、通话时长  
✅ **邮件转发 SIM 卡短信通知** : 短信发送人、短信内容、短信转发时间  
✅ **以 Socket 通信 SMTP 服务器** : 无需部署中转服务器即可发送邮件通知  

> [!TIP]  
> 本项目只允许将 Air724UG 收到的消息被动邮件转发，不允许 Air724UG 主动呼出电话、发送短信。  


## 消息预览

<img alt="微信邮箱提醒 - 来电消息内容预览" src="./docs/images/wechat-email-incoming-call.jpg" width="33.33%"><img alt="微信邮箱提醒 - 普通短信消息内容预览" src="./docs/images/wechat-email-sms-normal.jpg" width="33.33%"><img alt="微信邮箱提醒 - 验证码短信消息内容预览" src="./docs/images/wechat-email-sms-verification-code.jpg" width="33.33%">


## 开源协议

本项目使用 MIT 开源协议。  

```
MIT License

Copyright (c) 2024 Dancying

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
