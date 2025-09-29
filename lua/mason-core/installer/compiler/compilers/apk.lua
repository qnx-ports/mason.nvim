local Result = require "mason-core.result"
local _ = require "mason-core.functional"
local providers = require "mason-core.providers"

local M = {}

---@class ApkSource : RegistryPackageSource
---@field extra_packages? string[]

---@param source ApkSource
---@param purl Purl
function M.parse(source, purl)
    ---@class ParsedApkSource : ParsedPackageSource
    local parsed_source = {
        package = purl.name,
        version = purl.version,
        extra_packages = source.extra_packages,
    }

    return Result.success(parsed_source)
end

---@async
---@param ctx InstallContext
---@param source ParsedApkSource
function M.install(ctx, source)
    local apk = require "mason-core.installer.managers.apk"

    return Result.try(function(try)
        try(apk.update())
        try(apk.install(source.package, source.version, {
            extra_packages = source.extra_packages,
        }))
    end)
end

---@async
---@param purl Purl
function M.get_versions(purl)
    return providers.apk.get_all_versions(purl_to_npm(purl))
end

return M
