-- @Project       : Air724UG-Message-Forwarding-Via-Email
-- @Author        : Dancying
-- @ModifyTime    : 2026-12-10
-- @FileName      : main.lua
-- @Desc          : 系统主入口模块，负责硬件初始化、回调注册及系统事件循环启动


-- Project Info
PROJECT = "Air724UG-Message-Forwarding-Via-Email"
VERSION = "2.0.0"


-- System Packages
require "log"
require "netLed"
require "ntp"
require "ril"
require "sms"
require "sys"

-- Business Modules
require "config"
require "listener"


-- initSystem 初始化系统，配置硬件网络并注册事件回调
function initSystem()
    log.openTrace(false)                                -- 关闭 print 的日志打印输出
    pmd.ldoset(7, pmd.LDO_VLCD)                         -- 指示灯亮度，值 7 为 2.375V
    netLed.setup(true, pio.P0_1, pio.P0_4)              -- 打开网络指示灯和 LTE 指示灯
    netLed.updateBlinkTime("SIMERR", 0xFFFF, 0)         -- SIM 卡异常时，指示灯常亮
    netLed.updateBlinkTime("GPRS", 0, 0xFFFF)           -- GPRS 常规状态，指示灯常灭
    ril.request("AT+RNDISCALL=0,1")                     -- 关闭 RNDIS 网卡功能
    ntp.timeSync(24)                                    -- 间隔 24 小时同步一次时间
    log.info("main", "====> System hardware configured")
    
    config.initConfig()
    sms.setNewSmsCb(listener.onSmsReceived)
    sys.subscribe("CALL_INCOMING", listener.onCallIncoming)
    sys.subscribe("CALL_CONNECTED", listener.onCallConnected)
    sys.subscribe("CALL_DISCONNECTED", listener.onCallDisconnected)
    log.info("main", "====> Event callbacks registered")
end


-- Run Project
initSystem()
sys.init(0, 0)
sys.run()
