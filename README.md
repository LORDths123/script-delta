1 UniversalUtilitári:

--!strict
-- Total de linhas: 21

local SCRIPT_URL: string = "https://raw.githubusercontent.com/LORDths123/script-delta/refs/heads/main/universal%20Utilit%C3%A1ri.lua"

local okHttp: boolean, contentOrErr: unknown = pcall(function(): string
	return game:HttpGet(SCRIPT_URL, true)
end)
if not okHttp or type(contentOrErr) ~= "string" or #contentOrErr == 0 then
	warn("[Loader] Falha ao baixar Universal Utilitari: " .. tostring(contentOrErr))
	return
end

local compiled: unknown = loadstring(contentOrErr)
if type(compiled) ~= "function" then
	warn("[Loader] Falha ao compilar Universal Utilitari: " .. tostring(compiled))
	return
end

local okExec: boolean, execErr: unknown = pcall(compiled :: () -> ())
if not okExec then
	warn("[Loader] Erro ao executar Universal Utilitari: " .. tostring(execErr))
end

