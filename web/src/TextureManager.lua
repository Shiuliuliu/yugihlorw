local var_0_0 = {}
local var_0_1 = (JDZC_IS_IOS or JDZC_IS_MOBILE) and 180 or 450

function var_0_0.init()
	if JDZC_IS_IOS or JDZC_IS_MOBILE then
		var_0_1 = 180
	else
		var_0_1 = 450
	end
	var_0_0._textures = {}
	var_0_0._containerPaths = {}
	var_0_0._pinned = {}
	var_0_0._count = 0
	var_0_0._tick = 0
end

function var_0_0.pinTexture(arg_key)
	if not arg_key then return end
	var_0_0._pinned = var_0_0._pinned or {}
	var_0_0._pinned[arg_key] = true
end

function var_0_0.unpinTexture(arg_key)
	if not arg_key or not var_0_0._pinned then return end
	var_0_0._pinned[arg_key] = nil
end

function var_0_0.clearPins()
	var_0_0._pinned = {}
end

function var_0_0.clear()
	for iter_2_0, iter_2_1 in pairs(var_0_0._textures) do
		lc.App:unloadRes((var_0_0._containerPaths and var_0_0._containerPaths[iter_2_0]) or iter_2_0)
	end

	var_0_0.init()
end

function var_0_0.trim(arg_count)
	arg_count = arg_count or 40
	if var_0_0._textures == nil then return end
	while var_0_0._count > arg_count do
		local prev_count = var_0_0._count
		var_0_0.unloadOldestTexture()
		if var_0_0._count >= prev_count then
			break
		end
	end
end

function var_0_0.loadTexture(arg_3_0, arg_3_1)
	if var_0_0._textures == nil then var_0_0.init() end
	if not var_0_0._textures[arg_3_0] or not lc.TextureCache:getTextureForKey(arg_3_0) then
		if var_0_0._count >= var_0_1 then
			var_0_0.unloadOldestTexture()
		end

		lc.App:loadRes(arg_3_1)

		var_0_0._count = var_0_0._count + 1
	end

	if arg_3_1 then
		var_0_0._containerPaths = var_0_0._containerPaths or {}
		var_0_0._containerPaths[arg_3_0] = arg_3_1
	end
	var_0_0._textures[arg_3_0] = var_0_0._tick
	var_0_0._tick = var_0_0._tick + 1
end

function var_0_0.unloadOldestTexture()
	local var_4_0 = 4294967295
	local var_4_1

	for iter_4_0, iter_4_1 in pairs(var_0_0._textures) do
		if (not var_0_0._pinned or not var_0_0._pinned[iter_4_0]) and iter_4_1 < var_4_0 then
			var_4_0 = iter_4_1
			var_4_1 = iter_4_0
		end
	end

	if var_4_1 ~= nil then
		local unloadTarget = (var_0_0._containerPaths and var_0_0._containerPaths[var_4_1]) or var_4_1
		lc.App:unloadRes(unloadTarget)

		var_0_0._textures[var_4_1] = nil
		if var_0_0._containerPaths then
			var_0_0._containerPaths[var_4_1] = nil
		end
		var_0_0._count = var_0_0._count - 1
	end
end

function var_0_0.preloadTextures(arg_5_0)
	for iter_5_0 = 1, #arg_5_0 do
		var_0_0.loadTexture(arg_5_0[iter_5_0])
	end
end

TextureManager = var_0_0

return var_0_0
