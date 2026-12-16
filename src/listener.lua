-- @Project       : Air724UG-Message-Forwarding-Via-Email
-- @Author        : Dancying
-- @ModifyTime    : 2026-12-10
-- @FileName      : listener.lua
-- @Desc          : 通信事件监听模块，处理来电与短信入口及消息路由


module(..., package.seeall)

require "audio"
require "cc"
require "common"
require "log"
require "sys"

require "admin"
require "config"
require "notify"


local active_call_number = nil
local call_start_timestamp = nil


-- onCallIncoming 处理来电事件的回调函数
function onCallIncoming(caller_num)
    if not active_call_number then
        active_call_number = caller_num
        log.info("listener", "====> Incoming call from: " .. caller_num)

        sys.taskInit(function()
            sys.waitUntil("CALL_DISCONNECTED", 15000)
            if cc.getState(caller_num) == 4 then
                cc.accept(caller_num)
            end
        end)
    end
end

-- onCallConnected 处理通话已连接的回调函数
function onCallConnected(caller_num)
    active_call_number, call_start_timestamp = caller_num, os.time()
    log.info("listener", "====> Call connected: " .. caller_num)
    audio.play(7, "TTS", "您好，本号码为无人值守状态，请使用短信留言", 7, nil, true, 2280)

    sys.taskInit(function()
        sys.waitUntil("CALL_DISCONNECTED", 30000)
        if cc.getState(caller_num) == 0 then
            cc.hangUp(caller_num)
            log.info("listener", "====> Call hangup by local: " .. caller_num)
        end
    end)

    sys.taskInit(function()
        local button_press_time = nil

        rtos.on(rtos.MSG_KEYPAD, function(msg)
            if msg.pressed then button_press_time = os.time() end
            if msg.pressed == false then button_press_time = nil end
        end)
        rtos.init_module(rtos.MOD_KEYPAD, 0, 1, 1)

        while cc.getState(caller_num) == 0 do
            if button_press_time and os.time() - button_press_time >= 3 then
                config.updateConfig({admin_num = caller_num})
                log.info("listener", "====> Admin num updated to: " .. caller_num)
                audio.play(9, "TTS", "管理员号码设置成功，可结束本次通话", 7, nil, true, 3000)
                button_press_time = nil
            end
            sys.wait(300)
        end
    end)
end

-- onCallDisconnected 处理通话已断开的回调函数
function onCallDisconnected()
    if call_start_timestamp then
        local timestamp = os.time()
        local call_duration = timestamp - call_start_timestamp
        log.info("listener", "====> Call ended normally, duration: " .. call_duration .. "s")
        audio.stop()

        local end_date = os.date("*t", timestamp)
        local subject = "[Air724UG] Call From " .. active_call_number
        local content = "来电号码: " .. active_call_number .. "\n通话时长: " .. call_duration .. " 秒\n结束时间: " .. string.format("%04d-%02d-%02d %02d:%02d:%02d", end_date.year, end_date.month, end_date.day, end_date.hour, end_date.min, end_date.sec)
        notify.send(active_call_number, subject, content, true)

        active_call_number, call_start_timestamp = nil, nil
    elseif active_call_number then
        log.info("listener", "====> Call missed or ended early")
        active_call_number = nil
    end
end

-- onSmsReceived 处理短信已接收的回调函数
function onSmsReceived(sender, content, raw_datetime)
    local data = common.gb2312ToUtf8(content)
    local datetime = "20" .. raw_datetime
    log.info("listener", "====> SMS received from: " .. sender)
    log.info("listener", "====> SMS content: " .. data)
    log.info("listener", "====> SMS received at: " .. datetime)

    local cfg = config.loadConfig()

    if sender == cfg.admin_num then
        local ok, res = pcall(admin.handleAdminCommand, data)
        if not ok then
            log.info("listener", "====> admin.handleAdminCommand error: " .. res)
            local emailBody = "Raw Content:\n" .. data .. "\n\nError Message:\n" .. res
            notify.send("admin", "[Air724UG] Admin Command Exception", emailBody, true)
        end
        return
    end

    local subject = "[Air724UG] SMS From " .. sender
    notify.send(sender, subject, data, false)
end
