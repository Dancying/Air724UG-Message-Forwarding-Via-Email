-- @Project       : Air724UG-Message-Forwarding-Via-Email
-- @Author        : Dancying
-- @ModifyTime    : 2026-12-10
-- @FileName      : net_test.lua
-- @Desc          : 网络事件测试，订阅并打印网络状态变更消息


module(..., package.seeall)

require "link"
require "log"
require "sys"


-- onSimStateChanged SIM卡状态变化回调
local function onSimStateChanged(state)
    local simStateMap = {
        RDY      = "SIM卡正常就绪",
        NIST     = "未检测到SIM卡",
        SIM_PIN  = "SIM卡锁PIN码",
        NORDY    = "SIM卡其他异常",
    }
    log.info("net_test", "====> SIM_IND: " .. simStateMap[state])
end

-- onNetStateRegistered 网络注册成功回调
local function onNetStateRegistered()
    log.info("net_test", "====> NET_STATE_REGISTERED: 网络注册成功")
    log.info("net_test", "====> NET_STATE_REGISTERED link.isReady: " .. tostring(link.isReady()))
end

-- onNetStateUnregister 网络注册失败回调
local function onNetStateUnregister()
    log.info("net_test", "====> NET_STATE_UNREGISTER: 网络注册失败")
end

-- onNetCellChanged 驻留小区变化回调
local function onNetCellChanged()
    log.info("net_test", "====> NET_CELL_CHANGED: 驻留小区发生变化")
end

-- onNetUpdNetMode 网络模式变化回调
local function onNetUpdNetMode()
    log.info("net_test", "====> NET_UPD_NET_MODE: 网络模式发生变化")
end

-- onFlyMode 飞行模式变化回调
local function onFlyMode(flyMode)
    if flyMode then
        log.info("net_test", "====> FLYMODE: 进入飞行模式")
    else
        log.info("net_test", "====> FLYMODE: 退出飞行模式")
    end
end

-- checkSocketReady 检测socket是否就绪
local function checkSocketReady()
    sys.taskInit(function()
        while true do
            log.info("net_test", "====> link.isReady: " .. tostring(link.isReady()))
            sys.wait(1000)
        end
    end)
end

-- onGprsAttach 数据网络附着回调
local function onGprsAttach(state)
    if state then log.info("net_test", "====> GPRS_ATTACH: 附着成功") end
    if not state then log.info("net_test", "====> GPRS_ATTACH: 附着失败") end
    log.info("net_test", "====> GPRS_ATTACH link.isReady: " .. tostring(link.isReady()))
end

-- onIpReadyInd PDP激活成功回调
local function onIpReadyInd()
    log.info("net_test", "====> IP_READY_IND: PDP激活成功，IP网络准备就绪")
    log.info("net_test", "====> IP_READY_IND link.isReady: " .. tostring(link.isReady()))
end

-- onIpErrorInd IP网络异常回调
local function onIpErrorInd()
    log.info("net_test", "====> IP_ERROR_IND: IP网络异常")
end

-- run 订阅网络相关消息
function run()
    sys.subscribe("SIM_IND", onSimStateChanged)
    sys.subscribe("NET_STATE_REGISTERED", onNetStateRegistered)
    sys.subscribe("NET_STATE_UNREGISTER", onNetStateUnregister)
    sys.subscribe("NET_CELL_CHANGED", onNetCellChanged)
    sys.subscribe("NET_UPD_NET_MODE", onNetUpdNetMode)
    sys.subscribe("FLYMODE", onFlyMode)
    sys.subscribe("GPRS_ATTACH", onGprsAttach)
    sys.subscribe("IP_READY_IND", onIpReadyInd)
    sys.subscribe("IP_ERROR_IND", onIpErrorInd)

    -- checkSocketReady()
end
