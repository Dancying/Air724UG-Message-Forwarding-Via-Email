-- @Project       : Air724UG-Message-Forwarding-Via-Email
-- @Author        : Dancying
-- @ModifyTime    : 2026-12-10
-- @FileName      : sms_test.lua
-- @Desc          : 短信回调测试，模拟短信接收并处理回调


module(..., package.seeall)

require "common"
require "config"
require "listener"
require "log"
require "sys"


-- 测试所需的配置局部变量（提交代码前需要移除）
local ADMIN_NUM = "10000"
local EMAIL_TO = "aaa@foxmail.com"
local SMTP_HOST = "smtp.163.com"
local SMTP_PORT = "465"
local SMTP_USER = "bbb@163.com"
local SMTP_PASSWD = "AAABBBCCCDDD"


-- initTestConfig 初始化测试配置
local function initTestConfig()
    config.updateConfig({
        admin_num    = ADMIN_NUM,
        email_to     = EMAIL_TO,
        smtp_host    = SMTP_HOST,
        smtp_port    = SMTP_PORT,
        smtp_user    = SMTP_USER,
        smtp_passwd  = SMTP_PASSWD,
    })
    log.info("sms_test", "====> 测试配置已写入配置文件")
end

-- runSmsTest 短信回调测试逻辑
local function runSmsTest()
    local now = os.date("*t", os.time())
    local raw_datetime = string.format("%02d%02d%02d%02d%02d%02d", now.year % 100, now.month, now.day, now.hour, now.min, now.sec)
    local test_cases = {
        -- -- 普通号码短信
        -- { sender = "10001", content = "您的验证码123456，该验证码5分钟内有效，请勿泄露给他人！", raw_datetime = raw_datetime, desc = "普通号码-验证码短信" },
        -- { sender = "10001", content = "阿里云双十一活动重磅来袭，详见www.aliyun.com 。拒收请回复R", raw_datetime = raw_datetime, desc = "普通号码-普通短信" },
        -- { sender = "10001", content = "GET | status", raw_datetime = raw_datetime, desc = "普通号码-冒用管理员指令" },

        -- -- 测试 GET 指令
        { sender = ADMIN_NUM, content = "GET | status", raw_datetime = raw_datetime, desc = "管理员号码-查询设备状态" },
        -- { sender = ADMIN_NUM, content = "GET | config", raw_datetime = raw_datetime, desc = "管理员号码-查询配置内容" },

        -- -- 测试 SET 指令
        -- { sender = ADMIN_NUM, content = "SET | black_list | 拒收,请回复", raw_datetime = raw_datetime, desc = "管理员号码-设置黑名单" },
        -- { sender = ADMIN_NUM, content = "SET | white_list | 话费,余额,流量", raw_datetime = raw_datetime, desc = "管理员号码-设置白名单" },
        -- { sender = "10001", content = "阿里云双十一活动重磅来袭，详见www.aliyun.com 。拒收请回复R", raw_datetime = raw_datetime, desc = "普通号码-黑名单验证" },

        -- -- 测试 RUN 指令
        -- { sender = ADMIN_NUM, content = "RUN | sms | 10001 | 109", raw_datetime = raw_datetime, desc = "管理员号码-RUN 发送短信指令" },
        -- -- Linux 系统上执行命令: cat sms_remote_cmd.txt | nc termbin.com 9999
        -- { sender = ADMIN_NUM, content = "RUN | remote | termbin.com/5sri", raw_datetime = raw_datetime, desc = "管理员号码-RUN 远程链接指令（无https前缀）" },
        -- { sender = ADMIN_NUM, content = "RUN | remote | https://termbin.com/5sri", raw_datetime = raw_datetime, desc = "管理员号码-RUN 远程链接指令" },
        -- { sender = ADMIN_NUM, content = "RUN | update | https://github.com/yingjuanjuan2024-gh01/file-host-test/releases/download/v2.0.1/air724ug_new.bin", raw_datetime = raw_datetime, desc = "管理员号码-RUN 远程升级指令" },

        -- { sender = ADMIN_NUM, content = "SET | email_to | demo2026@demo.com", raw_datetime = raw_datetime, desc = "管理员号码-修改接收邮箱" },
        -- { sender = ADMIN_NUM, content = "SET | smtp_host | smtp.demo.com\nSET | smtp_port | 465", raw_datetime = raw_datetime, desc = "管理员号码-修改 SMTP 服务器" },
        -- { sender = ADMIN_NUM, content = "SET | smtp_user | demo@demo.com\nSET | smtp_passwd | demo123456", raw_datetime = raw_datetime, desc = "管理员号码-修改 SMTP 登录信息" },

        -- -- 测试无效指令
        -- { sender = ADMIN_NUM, content = "INVALID | command", raw_datetime = raw_datetime, desc = "管理员号码-无效指令" },
    }

    local cmd_idx = 1
    local key_pressed = nil
    local last_key_pressed = nil

    -- 按键状态标记，按下时为 true ，松开时为 nil
    rtos.on(rtos.MSG_KEYPAD, function(msg)
        if msg.pressed then key_pressed = true end
        if msg.pressed == false then key_pressed = nil end
    end)
    rtos.init_module(rtos.MOD_KEYPAD, 0, 1, 1)

    while true do
        -- 按下 USB BOOT 按键时触发，执行当前短信用例
        if key_pressed and not last_key_pressed then
            local tc = test_cases[cmd_idx]
            if tc then
                log.info("sms_test", string.format("====> 执行测试[%d/%d]: %s", cmd_idx, #test_cases, tc.desc))
                log.info("sms_test", string.format("====> 号码: %s | 内容: %s", tc.sender, tc.content))

                -- 读取执行前的配置快照
                local cfg_before = config.loadConfig()

                listener.onSmsReceived(tc.sender, common.utf8ToGb2312(tc.content), tc.raw_datetime)

                -- 读取执行后配置，对比变更项
                local cfg_after = config.loadConfig()
                for k, v in pairs(cfg_after) do
                    log.info("sms_test", string.format("====> 配置变更: %s = %s", k, tostring(v))) 
                end
                log.info("sms_test", string.format("====> 项目名称: %s", _G.PROJECT)) 
                log.info("sms_test", string.format("====> 版本信息: v%s", _G.VERSION)) 

                log.info("sms_test", string.format("====> 测试[%d] 正常完成", cmd_idx))
            end
        end

        -- 松开 USB BOOT 按键时触发，允许切换至下一用例
        if not key_pressed and last_key_pressed then cmd_idx = (cmd_idx % #test_cases) + 1 end

        last_key_pressed = key_pressed
        sys.wait(200)
    end
end

-- run 启动短信测试
function run()
    sys.taskInit(function()
        -- sys.waitUntil("NET_STATE_REGISTERED", 30000)
        log.info("sms_test", "====> 网络已注册，测试环境已就绪")
        initTestConfig()
        runSmsTest()
    end)
end
