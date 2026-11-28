local loaded_modules = {}

local ffi_enabled, ffi = pcall(require, "ffi")

local utf8 = {
  config = {},
  default = {
    debug = nil,
    logger = function(...) print(...) end,
    loadstring = CompileString or (loadstring or load),
    unpack = (unpack or table.unpack),
    cache = setmetatable({}, {
      __mode = "kv"
    }),
    locale = nil,
    int32array = function(size)
      if ffi_enabled then
        return ffi.new("uint32_t[?]", size + 1)
      else
        return {}
      end
    end,
    conversion = {
      uc_lc = nil,
      lc_uc = nil
    },
    base_dir = ""
  },
  regex = {
    compiletime = {
      charclass = {},
      begins = {},
      ends = {},
      modifier = {},
    }
  },
  util = {},
}

local function ToLuaPath(name, base_dir)
  local rel = name:gsub("%.", "/")
  if not rel:match("%.lua$") then
    rel = rel .. ".lua"
  end
  return (base_dir or "") .. rel
end

function utf8:require(name)
  local full_path = ToLuaPath(name, self.config.base_dir)
  if loaded_modules[full_path] ~= nil then
    return loaded_modules[full_path]
  end

  if SERVER then
    AddCSLuaFile(full_path)
  end

  local mod = include(full_path)
  if type(mod) == "function" then
    mod = mod(self)
  end

  loaded_modules[full_path] = mod
  return mod
end

function utf8:init()
  for k, v in pairs(self.default) do
    if self.config[k] == nil then
      self.config[k] = v
    end
  end

  self:require("util")
  self:require("primitives.init")
  self:require("functions.lua53")

  return self
end

return utf8
