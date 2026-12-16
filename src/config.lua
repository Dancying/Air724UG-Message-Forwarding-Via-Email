-- @Project       : Air724UG-Message-Forwarding-Via-Email
-- @Author        : Dancying
-- @ModifyTime    : 2026-12-10
-- @FileName      : config.lua
-- @Desc          : 系统配置管理模块，定义默认配置并操作本地 JSON 配置文件


module(..., package.seeall)

require "log"


-- 用户默认配置局部常量
local USER_DEFAULT_CONFIG = {
    admin_num         = "",                  -- 管理员手机号码
    email_to          = "",                  -- 收件人邮箱地址
    smtp_host         = "",                  -- SMTP 服务器地址
    smtp_port         = "",                  -- SMTP 服务器端口
    smtp_user         = "",                  -- SMTP 登录账户
    smtp_passwd       = "",                  -- SMTP 登录密码
    white_list        = "",                  -- 白名单（逗号分隔字符串）
    black_list        = "",                  -- 黑名单（逗号分隔字符串）
}

local CONFIG_FILE_PATH = "/config/config.json"


-- initConfig 初始化配置，检查并创建默认配置文件
function initConfig()
    if io.exists(CONFIG_FILE_PATH) then return end
    if not io.exists("/config") then rtos.make_dir("/config") end

    io.writeFile(CONFIG_FILE_PATH, json.encode(USER_DEFAULT_CONFIG))
    log.warn("config", "====> Config file missing, created default config")
end

-- loadConfig 读取本地 JSON 配置文件并返回配置表
function loadConfig()
    local cfg = json.decode(io.readFile(CONFIG_FILE_PATH))

    log.info("config", "====> Configuration loaded")
    return cfg
end

-- updateConfig 接收新配置表，仅替换默认配置中已存在的键并写入 JSON 文件
function updateConfig(newConfig)
    local current = loadConfig()

    for k, v in pairs(newConfig) do
        if USER_DEFAULT_CONFIG[k] ~= nil then current[k] = v end
    end

    io.writeFile(CONFIG_FILE_PATH, json.encode(current))
    log.info("config", "====> Configuration saved")
end
