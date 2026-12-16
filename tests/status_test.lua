-- @Project       : Air724UG-Message-Forwarding-Via-Email
-- @Author        : Dancying
-- @ModifyTime    : 2026-12-10
-- @FileName      : status_test.lua
-- @Desc          : 设备状态测试，查询并打印模块硬件及网络状态


module(..., package.seeall)

require "log"
require "misc"
require "net"
require "sim"
require "rtos"
require "sys"


-- runStatusTest 执行设备状态测试
local function runStatusTest()
    local netModeMap = {[0] = "未注册", [1] = "2G GSM", [2] = "2.5G EDGE", [3] = "3G TD", [4] = "4G LTE", [5] = "3G WCDMA"}
    local poweronMap = {[0] = "按键开机", [1] = "充电开机", [2] = "闹钟开机", [3] = "软件重启", [4] = "看门狗重启", [5] = "硬件重启"}

    local netMode = net.getNetMode()
    local poweron = rtos.poweron_reason()
    local now = os.date("*t", os.time())

    local temperature = "未知"
    misc.getTemperature(function(temp) temperature = temp end)
    sys.wait(100)

    log.info("status_test", "====> 设备状态测试开始")
    log.info("status_test", "====> 项目名称: " .. _G.PROJECT)
    log.info("status_test", "====> 软件版本: v" .. _G.VERSION)
    log.info("status_test", "====> 模块型号: " .. misc.getModelType())
    log.info("status_test", "====> SIM 状态: " .. (sim.getStatus() and "正常" or "异常"))
    log.info("status_test", "====> 网络状态: " .. net.getState())
    log.info("status_test", "====> 信号强度: " .. net.getRssi())
    log.info("status_test", "====> 网络制式: " .. (netModeMap[netMode] or "" .. netMode))
    log.info("status_test", "====> ICCID: " .. (sim.getIccid() or "未知"))
    log.info("status_test", "====> IMSI: " .. (sim.getImsi() or "未知"))
    log.info("status_test", "====> IMEI: " .. misc.getImei())
    log.info("status_test", "====> SN: " .. misc.getSn())
    log.info("status_test", "====> MUID: " .. misc.getMuid())
    log.info("status_test", "====> 固件版本: " .. rtos.get_version())
    log.info("status_test", "====> 硬件版本: " .. string.gsub(rtos.get_hardware(), "[\r\n]+$", ""))
    log.info("status_test", "====> 开机原因: " .. (poweronMap[poweron] or "" .. poweron))
    log.info("status_test", "====> 电池电压: " .. misc.getVbatt() .. " mV")
    log.info("status_test", "====> VBUS 连接: " .. (misc.getVbus() and "已连接" or "未连接"))
    log.info("status_test", "====> 系统时间: " .. string.format("%04d-%02d-%02d %02d:%02d:%02d", now.year, now.month, now.day, now.hour, now.min, now.sec))
    log.info("status_test", "====> 队列使用率: " .. rtos.get_env_usage() .. "%")
    log.info("status_test", "====> 可用空间: " .. rtos.get_fs_free_size(0, 1) .. " KB")
    log.info("status_test", "====> 总空间: " .. rtos.get_fs_total_size(0, 1) .. " KB")
    log.info("status_test", "====> 模块温度: " .. temperature .. " ℃")
    log.info("status_test", "====> 设备状态测试结束")
end

-- run 启动设备状态测试
function run()
    sys.timerLoopStart(function()
        sys.taskInit(runStatusTest)
    end, 5000)
end
