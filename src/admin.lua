-- @Project       : Air724UG-Message-Forwarding-Via-Email
-- @Author        : Dancying
-- @ModifyTime    : 2026-12-10
-- @FileName      : admin.lua
-- @Desc          : 管理员短信命令处理模块，处理远程短信控制指令


module(..., package.seeall)

require "common"
require "http"
require "misc"
require "net"
require "sim"
require "sms"
require "sys"
require "update"

require "config"
require "notify"


-- pendingAdmin 待确认管理员更换状态
local pendingAdmin = {
    num = nil,
    code = nil,
    expire = 0,
}


-- newVerifyCode 生成 6 位数字验证码
local function newVerifyCode()
    math.randomseed(os.time() + os.clock() * 1000)
    return string.format("%06d", math.random(0, 999999))
end

-- handleGET 处理 GET 指令查询信息
local function handleGET(parts, updates)
    local subCmd = string.lower(parts[2])
    local subject = "[Air724UG] Device Query"
    local content = ""

    if subCmd == "config" then
        local cfg = config.loadConfig()
        content = "Device Config:\n" ..
                  "admin_num: " .. cfg.admin_num .. "\n" ..
                  "email_to: " .. cfg.email_to .. "\n" ..
                  "smtp_host: " .. cfg.smtp_host .. "\n" ..
                  "smtp_port: " .. cfg.smtp_port .. "\n" ..
                  "smtp_user: " .. cfg.smtp_user .. "\n" ..
                  "smtp_passwd: " .. cfg.smtp_passwd .. "\n" ..
                  "white_list: " .. cfg.white_list .. "\n" ..
                  "black_list: " .. cfg.black_list
    elseif subCmd == "status" then
        local netModeMap = {[0] = "未注册", [1] = "2G GSM", [2] = "2.5G EDGE", [3] = "3G TD", [4] = "4G LTE", [5] = "3G WCDMA"}
        local poweronMap = {[0] = "按键开机", [1] = "充电开机", [2] = "闹钟开机", [3] = "软件重启", [4] = "看门狗重启", [5] = "硬件重启"}
        local netMode = net.getNetMode()
        local poweron = rtos.poweron_reason()
        local tm = misc.getClock()
        content = "Device Status:\n" ..
                  "模块型号: " .. misc.getModelType() .. "\n" ..
                  "SIM 状态: " .. (sim.getStatus() and "正常" or "异常") .. "\n" ..
                  "网络状态: " .. net.getState() .. "\n" ..
                  "信号强度: " .. net.getRssi() .. "\n" ..
                  "网络制式: " .. (netModeMap[netMode] or "" .. netMode) .. "\n" ..
                  "ICCID: " .. (sim.getIccid() or "未知") .. "\n" ..
                  "IMSI: " .. (sim.getImsi() or "未知") .. "\n" ..
                  "IMEI: " .. misc.getImei() .. "\n" ..
                  "SN: " .. misc.getSn() .. "\n" ..
                  "MUID: " .. misc.getMuid() .. "\n" ..
                  "固件版本: " .. rtos.get_version() .. "\n" ..
                  "硬件版本: " .. string.gsub(rtos.get_hardware(), "[\r\n]+$", "") .. "\n" ..
                  "开机原因: " .. (poweronMap[poweron] or "" .. poweron) .. "\n" ..
                  "电池电压: " .. misc.getVbatt() .. " mV\n" ..
                  "VBUS 连接: " .. (misc.getVbus() and "已连接" or "未连接") .. "\n" ..
                  "系统时间: " .. string.format("%04d-%02d-%02d %02d:%02d:%02d", tm.year, tm.month, tm.day, tm.hour, tm.min, tm.sec) .. "\n" ..
                  "队列使用率: " .. rtos.get_env_usage() .. "%\n" ..
                  "可用空间: " .. rtos.get_fs_free_size(0, 1) .. "KB\n" ..
                  "总空间: " .. rtos.get_fs_total_size(0, 1) .. "KB"
    else
        content = "Unsupported keyword.\n" ..
                  "Usage:\n" ..
                  "GET | config     Query all device configuration\n" ..
                  "GET | status     Query device network and system status\n" ..
                  "Example: GET | status"
    end

    notify.send("admin", subject, content, true)
    return updates
end

-- handleRUN 处理 RUN 指令执行动作
local function handleRUN(parts, updates)
    local subCmd = string.lower(parts[2])

    if subCmd == "sms" then
        local num, msg = parts[3], parts[4]
        if not num or not msg then return updates end
        sms.send(num, common.utf8ToGb2312(msg))
    elseif subCmd == "remote" then
        local url = parts[3]
        if not url then return updates end
        local function cbFnc(result, prompt, head, body)
            if body then handleAdminCommand(body) end
            log.info("admin", "====> Remote command executed from: " .. url)
        end
        http.request("GET", url, nil, nil, nil, 30000, cbFnc)
    elseif subCmd == "update" then
        local arg = parts[3]
        if arg then
            _G.PRODUCT_KEY = ""
            update.request(nil, "###" .. arg)
        end
    end

    return updates
end

-- handleSET 处理 SET 指令更新配置字段，字段 admin_num 需要二次验证
local function handleSET(parts, updates)
    if not parts[3] then return updates end

    local field = string.lower(parts[2])
    local newValue = parts[3]
    if field == "admin_num" then
        pendingAdmin.num = newValue
        pendingAdmin.code = newVerifyCode()
        pendingAdmin.expire = os.time() + 300
        local content = "收到管理员更换申请，验证码 " .. pendingAdmin.code .. "，请使用原管理员号码发回确认"
        sms.send(newValue, common.utf8ToGb2312(content))
        log.info("admin", "====> Admin number change requested to: " .. newValue)
        return updates
    end

    updates[field] = newValue
    return updates
end

-- changeAdminNum 验证管理员更换申请的验证码，通过后更新 admin_num 并清理临时状态
local function changeAdminNum(code)
    if not pendingAdmin.num or not pendingAdmin.code then return false end

    if os.time() > pendingAdmin.expire then
        pendingAdmin.num = nil
        pendingAdmin.code = nil
        pendingAdmin.expire = 0
        log.warn("admin", "====> Admin verify code expired")
        return false
    end

    if string.match(code, "^%s*(.-)%s*$") == pendingAdmin.code then
        config.updateConfig({ admin_num = pendingAdmin.num })
        sms.send(pendingAdmin.num, common.utf8ToGb2312("管理员号码已更新为：" .. pendingAdmin.num))
        log.info("admin", "====> Admin verify code matched, number updated to: " .. pendingAdmin.num)
        pendingAdmin.num = nil
        pendingAdmin.code = nil
        pendingAdmin.expire = 0
        return true
    end

    return false
end

-- handleAdminCommand 处理多行管理员短信指令
function handleAdminCommand(rawText)
    if changeAdminNum(rawText) then return end

    local updates = {}
    local cmdHandlers = {
        GET = handleGET,
        RUN = handleRUN,
        SET = handleSET,
    }

    for _, line in ipairs(string.split(rawText, "\n")) do
        local parts = string.split(line, "|")

        for i = 1, #parts do
            parts[i] = string.match(parts[i], "^%s*(.-)%s*$")
        end

        if #parts >= 2 then
            local handler = cmdHandlers[string.upper(parts[1])]
            if handler then handler(parts, updates) end
        end
    end

    if next(updates) then config.updateConfig(updates) end
end
