local var_0_0 = class("BattleAudio")

BattleAudio = var_0_0

function var_0_0.ctor(arg_1_0, arg_1_1)
	arg_1_0._battleUi = arg_1_1
end

function var_0_0.playHeroAudio(arg_2_0, arg_2_1, arg_2_2)
	-- All hero Japanese voice lines (v_on_*) do not exist in web client; return early to prevent 404 network stalls
	return
end

function var_0_0.playSkillAudio(arg_3_0, arg_3_1, arg_3_2, arg_3_3)
	local guideOk = (P == nil) or ((P._guideID or 1000) >= 100)
	if not guideOk then
		return
	end

	local var_3_0 = Data._skillAudioInfo and Data._skillAudioInfo[arg_3_1]

	if var_3_0 ~= nil then
		if var_3_0._effect1 ~= "NULL" then
			arg_3_0:playEffect(var_3_0._effect1)
		end

		if var_3_0._effect2 ~= "NULL" then
			arg_3_3 = arg_3_3 or 0.01

			arg_3_0._battleUi:runAction(cc.Sequence:create(cc.DelayTime:create(arg_3_3), cc.CallFunc:create(function()
				arg_3_0:playEffect(var_3_0._effect2)
			end)))
		end

		if arg_3_2 and arg_3_2._owner and arg_3_2._owner._avatar then
			local var_3_1 = arg_3_2._owner._avatar % 100 ~= 0 and var_3_0._voice1 or var_3_0._voice2
			arg_3_0:playEffect(var_3_1)
		end

		-- If a spell/trap entry only had voice or NULL effects, play its type SFX
		if var_3_0._effect1 == "NULL" and var_3_0._effect2 == "NULL" and arg_3_2 then
			if arg_3_2._type == Data.CardType.magic then
				arg_3_0:playEffect("e_mofa")
			elseif arg_3_2._type == Data.CardType.trap then
				arg_3_0:playEffect("e_xianjing")
			end
		end
	elseif arg_3_2 then
		-- Fallback for custom/unmapped skills (e.g. >= 20000) not present in _skillAudioInfo
		if arg_3_2._type == Data.CardType.magic then
			arg_3_0:playEffect("e_mofa")
		elseif arg_3_2._type == Data.CardType.trap then
			arg_3_0:playEffect("e_xianjing")
		else
			arg_3_0:playEffect("e_guanghuan")
		end
	end
end

local AUDIO_EFFECT_LIST = nil
local AUDIO_EFFECT_LIST_COUNT = 0

function var_0_0.playEffect(arg_5_0, arg_5_1)
	if arg_5_1 == nil or arg_5_1 == "NULL" or arg_5_1 == "" then
		return
	end

	-- Skip missing voice files (v_*) to prevent network 404 stalls
	if string.sub(arg_5_1, 1, 2) == "v_" then
		return
	end

	if AUDIO_EFFECT_LIST == nil then
		AUDIO_EFFECT_LIST = {}
		local listStr = lc.readFile and lc.readFile("res/bat_audio/list.txt")
		if (not listStr or listStr == "") and lc.File and lc.File.getDataFromFile then
			listStr = lc.File:getDataFromFile("res/bat_audio/list.txt")
		end
		if listStr and listStr ~= "" then
			for line in string.gmatch(listStr, "[^\r\n]+") do
				AUDIO_EFFECT_LIST[line] = true
				AUDIO_EFFECT_LIST_COUNT = AUDIO_EFFECT_LIST_COUNT + 1
			end
		end
	end

	local audioPath = "res/bat_audio/" .. arg_5_1 .. ".mp3"
	local existsInManifest = lc.File and lc.File.isFileExist and lc.File:isFileExist(audioPath)
	-- Only filter via list.txt when list.txt actually loaded non-empty, allowing manifest-verified files too
	if AUDIO_EFFECT_LIST_COUNT > 0 and not AUDIO_EFFECT_LIST[arg_5_1] and not existsInManifest then
		return
	end

	if ClientData._isEffectOn ~= false then
		cc.SimpleAudioEngine:getInstance():playEffect(audioPath)
	end
end

return var_0_0
