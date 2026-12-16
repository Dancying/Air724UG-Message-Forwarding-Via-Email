-- @Project       : Air724UG-Message-Forwarding-Via-Email
-- @Author        : Dancying
-- @ModifyTime    : 2026-12-10
-- @FileName      : notify.lua
-- @Desc          : 邮件通知发送模块，负责通过 SMTP 发送格式化邮件通知


module(..., package.seeall)

require "link"
require "log"
require "socket4G"

require "config"


-- cfgCache 配置缓存变量
local cfgCache = nil


-- isNotifyAllowed 判断是否允许发送通知
local function isNotifyAllowed(sender, content)
    local cfg = cfgCache or config.loadConfig()

    if not cfg.black_list or string.match(cfg.black_list, "^%s*$") then return true end

    local whiteSet = {}
    if cfg.white_list then
        for _, rawItem in ipairs(string.split(cfg.white_list, ",")) do
            local item = string.match(rawItem, "^%s*(.-)%s*$")
            if item ~= "" then whiteSet[item] = true end
        end
        if whiteSet[sender] then return true end
        for item in pairs(whiteSet) do
            if string.find(content, item, 1, true) then return true end
        end
    end

    local blackSet = {}
    for _, rawItem in ipairs(string.split(cfg.black_list, ",")) do
        local item = string.match(rawItem, "^%s*(.-)%s*$")
        if item ~= "" then blackSet[item] = true end
    end
    if blackSet[sender] then return false end
    for item in pairs(blackSet) do
        if string.find(content, item, 1, true) then return false end
    end
    return true
end

-- loadSmtpConfig 加载并校验 SMTP 配置，关键字段为空则返回 nil
local function loadSmtpConfig()
    local cfg = cfgCache or config.loadConfig()

    if cfg.email_to == "" then return nil end
    if cfg.smtp_host == "" then return nil end
    if cfg.smtp_port == "" then return nil end
    if cfg.smtp_user == "" then return nil end
    if cfg.smtp_passwd == "" then return nil end

    return cfg
end

-- formatEmailHtml 格式化邮件正文为 HTML，添加正文前后缀
local function formatEmailHtml(sender, content)
    local bodyStyle = "margin: 0; padding: 20px; background: #f5f5f5; font-family: 'Microsoft YaHei', sans-serif; font-size: 16px;"
    local containerStyle = "display: flex; flex-direction: column; max-width: 900px; min-height: 300px; margin: 0 auto; border: 1px solid #ddd; border-radius: 8px; background: #ffffff; overflow-wrap: break-word; overflow: hidden;"
    local header = "<div style=\"padding: 16px 24px; border-bottom: 1px solid #bbdefb; background: #e3f2fd; color: #37474f; font-size: 20px; font-weight: bold; text-align: center;\">Air724UG 消息通知</div>"
    local now = os.date("*t", os.time())
    local footer = "<div style=\"margin-top: auto; padding: 12px 24px; border-top: 1px solid #e0e0e0; background: #eceff1; font-size: 14px; color: #78909c; text-align: center;\">转发时间: " .. string.format("%04d-%02d-%02d %02d:%02d:%02d", now.year, now.month, now.day, now.hour, now.min, now.sec) .. "<br>来自设备: Air724UG</div>"
    local bodyContent = content:gsub("(https?://[%w%.%~_%-]+[%w%.%~_%-/%?&=%-]*)", '<a href="%1" style="color: #1565c0; text-decoration: underline;">%1</a>')

    if sender ~= "admin" then
        local lower = content:lower()
        local kwPos = string.find(content, "验证", 1, true)
            or string.find(lower, "code", 1, true)
            or string.find(lower, "verify", 1, true)
            or string.find(content, "驗證", 1, true)

        if kwPos then
            local verifyCode = nil
            local afterKw = string.sub(content, kwPos)
            local numStart, numEnd = string.find(afterKw, "(%d+)")
            if numStart then
                local numStr = string.sub(afterKw, numStart, numEnd)
                if #numStr >= 4 and #numStr <= 8 then verifyCode = numStr end
            end

            if not verifyCode then
                local beforeKw = string.sub(content, 1, kwPos - 1)
                for num in string.gmatch(beforeKw, "(%d+)") do
                    if #num >= 4 and #num <= 8 then verifyCode = num end
                end
            end

            if verifyCode then
                local htmlBody = "<div style=\"padding: 24px 24px 0 24px; text-align: center;\">" .. "<div style=\"margin-bottom: 10px; font-size: 16px; color: #9e9e9e;\">您的验证码是</div>" .. "<span style=\"font-size: 42px; font-weight: bold; color: #212121; letter-spacing: 8px; word-wrap: break-word; word-break: break-all;\">" .. verifyCode .. "</span>" .. "</div>" .. "<div style=\"border-top: 1px dashed #bdbdbd; margin: 16px 24px 16px 24px;\"></div>" .. "<div style=\"padding: 0 24px 24px 24px; font-size: 16px; color: #9e9e9e; line-height: 1.6; white-space: pre-wrap; word-wrap: break-word; word-break: break-all;\">" .. bodyContent .. "</div>"
                return "<html><body style=\"" .. bodyStyle .. "\">" .. "<div style=\"" .. containerStyle .. "\">" .. header .. htmlBody .. footer .. "</div></body></html>"
            end
        end
    end

    local htmlBody = "<div style=\"padding: 24px; font-size: 16px; color: #333333; line-height: 1.7; white-space: pre-wrap; word-wrap: break-word; word-break: break-all;\">" .. bodyContent .. "</div>"
    return "<html><body style=\"" .. bodyStyle .. "\">" .. "<div style=\"" .. containerStyle .. "\">" .. header .. htmlBody .. footer .. "</div></body></html>"
end

-- sendEmail 使用指定 SMTP 参数发送邮件
local function sendEmail(sender, subject, content, email_to, smtp_host, smtp_port, smtp_user, smtp_passwd, email_from)
    local html_content = formatEmailHtml(sender, content)
    local socket_client = nil
    local socket_msg = {
        "HELO Air724UG",
        "AUTH LOGIN",
        crypto.base64_encode(smtp_user, string.len(smtp_user)),
        crypto.base64_encode(smtp_passwd, string.len(smtp_passwd)),
        "MAIL FROM: <" .. email_from .. ">",
        "RCPT TO: <" .. email_to .. ">",
        "DATA",
        "Subject: =?utf-8?B?" .. crypto.base64_encode(subject, string.len(subject)) .. "?=",
        "From: <" .. email_from .. ">",
        "To: <" .. email_to .. ">",
        "Content-Type: text/html; charset=\"utf-8\"",
        "Content-Transfer-Encoding: base64",
        "MIME-Version: 1.0",
        "",
        crypto.base64_encode(html_content, string.len(html_content)),
        ".",
        "QUIT",
    }

    if smtp_port == "25" then socket_client = socket4G.tcp() else socket_client = socket4G.tcp(true) end
    if not socket_client:connect(smtp_host, smtp_port) then return end

    log.info("notify", "====> SMTP socket connected")
    for i, v in ipairs(socket_msg) do
        socket_client:send(v, 15000)
        socket_client:send("\r\n", 15000)
        log.info("notify", "====> SMTP data sent: " .. v)
    end
    socket_client:close()
    log.info("notify", "====> SMTP socket disconnected")
end

-- send 统一通知发送入口
function send(sender, subject, content, skipCheck)
    cfgCache = config.loadConfig()
    if not skipCheck and not isNotifyAllowed(sender, content) then return false end

    sys.taskInit(function()
        local cfg = loadSmtpConfig()
        if not cfg then return end
        if not link.isReady() then sys.waitUntil("IP_READY_IND", 180000) end

        for _, item in ipairs(string.split(cfg.email_to, ",")) do
            item = string.match(item, "^%s*(.-)%s*$")
            if item ~= "" then sendEmail(sender, subject, content, item, cfg.smtp_host, cfg.smtp_port, cfg.smtp_user, cfg.smtp_passwd, cfg.smtp_user) end
        end
    end)
    return true
end
