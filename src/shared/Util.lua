local HttpService = game:GetService("HttpService")

local Util = {}

function Util.newId()
	return HttpService:GenerateGUID(false)
end

function Util.deepCopy(value)
	if type(value) ~= "table" then return value end
	local copy = {}
	for key, child in pairs(value) do copy[key] = Util.deepCopy(child) end
	return copy
end

function Util.formatNumber(number)
	number = math.floor(tonumber(number) or 0)
	if number >= 1e9 then return string.format("%.2fB", number / 1e9) end
	if number >= 1e6 then return string.format("%.2fM", number / 1e6) end
	if number >= 1e3 then return string.format("%.1fK", number / 1e3) end
	return tostring(number)
end

return Util
