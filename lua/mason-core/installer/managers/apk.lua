local Result = require "mason-core.result"
local _ = require "mason-core.functional"
local installer = require "mason-core.installer"
local log = require "mason-core.log"
local path = require "mason-core.path"
local platform = require "mason-core.platform"
local semver = require "mason-core.semver"
local spawn = require "mason-core.spawn"

local M = {}

---@async
function M.update()
    log.debug "apk: update"
    local ctx = installer.context()
    return Result.try(function(try)
        try(ctx.spawn.apk {
            "update",
        })

        ctx.stdio_sink:stdout "Updated apk repositories.\n"
    end)
end

---@async
---@param pkg string
---@param version string
---@param opts? { extra_packages?: string[] }
function M.install(pkg, version, opts)
    opts = opts or {}
    log.fmt_debug("apk: install %s %s %s", pkg, version, opts)
    local ctx = installer.context()
    ctx.stdio_sink:stdout(("Installing apk package %s@%s…\n"):format(pkg, version))
    return ctx.spawn.apk {
        "install",
        ("%s=%s"):format(pkg, version),
        opts.extra_packages or vim.NIL,
    }
end

---@async
---@param pkg string
function M.uninstall(pkg)
    local ctx = installer.context()
    ctx.stdio_sink:stdout(("Uninstalling apk package %s…\n"):format(pkg))
    return ctx.spawn.apk { "del", pkg }
end

---@param bin string
function M.bin_path(bin)
    return Result.pcall(platform.when, {
        unix = function()
            return bin
        end,
        win = function()
            return ("%s.exe"):format(bin)
        end,
    })
end

return M
