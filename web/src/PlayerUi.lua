local var_0_0 = class("PlayerUi")

PlayerUi = var_0_0

local function isMonsterCard(c)
	if not c then return false end
	if c.isMonster and c:isMonster() then return true end
	if c.isMonsterRare and c:isMonsterRare() then return true end
	local t = c._type or (c._info and c._info._type)
	return t == Data.CardType.monster or t == Data.CardType.rare
end

local function isLabrynthCard(c)
	if not c then return false end
	if c.isKeyword and c:isKeyword(308) then return true end
	return (c._info and c._info._keyword == 308) or c._keyword == 308
end
var_0_0.GRAVE_WIDTH = 54
var_0_0.GRAVE_COUNT = 3

local var_0_1 = ClientView.SCR_CW - 28
local var_0_2 = 176

var_0_0.Pos = {
	attack_fortress_area = 500,
	use_area = 210,
	defend_fortress_area = 200,
	boss = cc.p(ClientView.SCR_CW, ClientView.SCR_CH + 180),
	attacker_fortress = cc.p(ClientView.SCR_CW, ClientView.SCR_CH - 250),
	defender_fortress = cc.p(ClientView.SCR_CW, ClientView.SCR_CH + 250),
	attacker_grave = cc.p(ClientView.SCR_CW - 524, ClientView.SCR_CH - 75),
	defender_grave = cc.p(ClientView.SCR_CW - 524, ClientView.SCR_CH + 77),
	attacker_rare = cc.p(ClientView.SCR_CW - 524, ClientView.SCR_CH - 210),
	defender_rare = cc.p(ClientView.SCR_CW - 525, ClientView.SCR_CH + 214),
	attacker_cover = cc.p(ClientView.SCR_CW + 460, ClientView.SCR_CH - 60),
	defender_cover = cc.p(ClientView.SCR_CW + 458, ClientView.SCR_CH + 58),
	attacker_gems = {
		cc.p(ClientView.SCR_CW - 458, ClientView.SCR_CH - 86),
		cc.p(ClientView.SCR_CW - 458, ClientView.SCR_CH - 150),
		cc.p(ClientView.SCR_CW - 458, ClientView.SCR_CH - 218)
	},
	defender_gems = {
		cc.p(ClientView.SCR_CW - 458, ClientView.SCR_CH + 86),
		cc.p(ClientView.SCR_CW - 458, ClientView.SCR_CH + 154),
		cc.p(ClientView.SCR_CW - 458, ClientView.SCR_CH + 218)
	},
	attacker_hand_y = ClientView.SCR_CH - 370,
	defender_hand_y = ClientView.SCR_CH + 410,
	attacker_board_x = {
		var_0_1,
		var_0_1 + var_0_2,
		var_0_1 - var_0_2,
		var_0_1 + var_0_2 * 2,
		var_0_1 - var_0_2 * 2,
		var_0_1 + var_0_2
	},
	defender_board_x = {
		var_0_1,
		var_0_1 - var_0_2,
		var_0_1 + var_0_2,
		var_0_1 - var_0_2 * 2,
		var_0_1 + var_0_2 * 2,
		var_0_1 - var_0_2
	},
	attacker_board_y = ClientView.SCR_CH - 150,
	defender_board_y = ClientView.SCR_CH + 150,
	board_pos_dy = {
		100,
		60
	},
	attacker_area = ClientView.SCR_CH + 70,
	cover_offset = cc.size(86, 86)
}
var_0_0.Action = {
	boss_attack_fortress = 214,
	update_negative_status = 332,
	fortress_atk_dec = 324,
	replace_board_card = 32,
	hp_update = 313,
	replace_hand_card = 31,
	fortress_hp_update = 311,
	times_update = 315,
	boss_hurt = 223,
	hp_dec = 326,
	fortress_hp_dec = 322,
	hp_inc = 325,
	card_hurt = 222,
	attack_card = 213,
	fortress_atk_inc = 323,
	fortress_die = 224,
	boss_attack_card = 215,
	fortress_hp_inc = 321,
	atk_inc = 327,
	atk_dec = 328,
	update_positive_status = 331,
	fortress_atk_update = 312,
	attack_boss = 212,
	avoid_attack = 341,
	fortress_hurt = 221,
	atk_update = 314,
	update_bind = 333,
	attack_fortress = 211,
	change_nature = 351,
	boss_die = 225
}
var_0_0.EventType = {
	dialog_cannot_effect = 8,
	dialog_not_enough_gem = 2,
	dialog_board_card_full = 3,
	dialog_attacker_hand_cards = 14,
	dialog_trap_existed = 10,
	dialog_adding_board_card = 9,
	dialog_defender_hand_cards = 1,
	efc_screen_fortress_hurt = 105,
	efc_camera_to = 201,
	dialog_not_your_round = 4,
	send_use_card = 401,
	update_card_pile_count = 301,
	dialog_target_unattackable = 11,
	dialog_cannot_change_posture = 13,
	dialog_cannot_attack = 12,
	dialog_special_summon_invalid = 7,
	dialog_card_need_target = 6,
	efc_screen_fortress_die = 104,
	efc_screen_attack_card = 103,
	efc_screen_to_board = 101,
	efc_screen_equip_book = 102,
	dialog_card_need_aim = 5
}
var_0_0.EVENT = "PLAYER_UI_EVENT"

function var_0_0.ctor(arg_1_0, arg_1_1, arg_1_2, arg_1_3, arg_1_4)
	arg_1_0._scene = ClientData._battleScene
	arg_1_0._battleUi = arg_1_1
	arg_1_0._audioEngine = arg_1_1._audioEngine
	arg_1_0._player = arg_1_2
	arg_1_2._playerUi = arg_1_0
	arg_1_0._isAttacker = arg_1_2._isAttacker
	arg_1_0._isController = arg_1_0._isAttacker == arg_1_0._battleUi._isAttacker
	arg_1_0._sceneType = arg_1_3
	arg_1_0._cardBackId = arg_1_4

	if not arg_1_0._cardBackId or arg_1_0._cardBackId < 7600 or not arg_1_0._isController then
		arg_1_0._cardBackId = Data.PropsId.card_back
	end

	if arg_1_0._player._privilege and P.hasPrivilege(arg_1_0._player, Data.Privilege.foot_crown) and ClientData.getServerTick() <= 2018072300 then
		arg_1_0._player._crown = {
			_infoId = 7208,
			_num = 0
		}
	elseif arg_1_0._player._privilege and (P.hasPrivilege(arg_1_0._player, Data.Privilege.arena_mvp) or P.hasPrivilege(arg_1_0._player, Data.Privilege.clash_mvp) or P.hasPrivilege(arg_1_0._player, Data.Privilege.dark_mvp)) then
		arg_1_0._player._crown = {
			_infoId = 7207,
			_num = 0
		}
	end

	arg_1_0._hideHandCards = not arg_1_0._isController

	if arg_1_0._battleUi._isObserver then
		arg_1_0._hideHandCards = true
	end

	arg_1_0._handPos = arg_1_0._isController and var_0_0.Pos.attacker_hand_y or var_0_0.Pos.defender_hand_y

	if arg_1_0._isController then
		arg_1_0._handPos = arg_1_0._handPos - (1 - arg_1_0._battleUi._scale) * 320

		if ClientData.isIPhoneX() then
			arg_1_0._handPos = arg_1_0._handPos + 12
		end
	end

	if false then
		local var_1_0 = cc.DrawNode:create()

		var_1_0:setContentSize(arg_1_0._scene:getContentSize())
		lc.addChildToCenter(arg_1_0._battleUi, var_1_0)

		for iter_1_0 = 1, 22 do
			var_1_0:drawRect(cc.p((iter_1_0 - 1) * 64, 0), cc.p((iter_1_0 - 1) * 64, 768), cc.c4f(1, 1, 1, 0.2))
		end

		for iter_1_1 = 1, 12 do
			var_1_0:drawRect(cc.p(0, (iter_1_1 - 1) * 64), cc.p(1366, (iter_1_1 - 1) * 64), cc.c4f(1, 1, 1, 0.2))
		end
	end

	arg_1_0:initBoardRects()
	arg_1_0:initUIControl()
end

function var_0_0.initUIControl(arg_2_0)
	if arg_2_0._player._fortress._type == Data.CardType.boss then
		arg_2_0:createBoss(arg_2_0._player._bossId)
	end

	local var_2_0 = arg_2_0._battleUi._layer
	local var_2_1 = lc.createSprite("bat_avatar_bg_01")
	local var_2_2 = lc.createNode(var_2_1:getContentSize(), arg_2_0._isController and cc.p(0, 0) or cc.p(ClientView.SCR_W, ClientView.SCR_H), arg_2_0._isController and cc.p(0, 0) or cc.p(1, 1))

	var_2_2._battleUi = arg_2_0._battleUi
	var_2_2._statusEfc = {}

	var_2_0:addChild(var_2_2)

	arg_2_0._avatarFrame = var_2_2

	var_2_1:setFlippedX(not arg_2_0._isController)
	var_2_1:setFlippedY(not arg_2_0._isController)
	lc.addChildToCenter(var_2_2, var_2_1)

	var_2_2._frame1 = var_2_1

	local var_2_3 = arg_2_0._battleUi._battleType

	if arg_2_0._player._crown ~= nil and arg_2_0._player._crown._infoId ~= 0 and var_2_3 ~= Data.BattleType.PVP_clash_ex then
		local var_2_4 = arg_2_0._player._crown._infoId
		local var_2_5 = arg_2_0._player._crown._num
		local var_2_6 = ClientView.createShaderButton(nil, function(arg_3_0)
			require("DescForm").create({
				_infoId = var_2_4
			}):show()
		end)

		var_2_6:setContentSize(cc.size(50, 50))
		lc.addChildToPos(var_2_2, var_2_6, arg_2_0._isController and cc.p(112, 20) or cc.p(lc.w(var_2_2) - 112, lc.h(var_2_2) - 22), 2)

		local var_2_7 = ClientView.createCrown(var_2_4, var_2_5)

		lc.addChildToPos(var_2_6, var_2_7, cc.p(lc.cw(var_2_6), 10))

		var_2_2._crown = var_2_6
	end

	if arg_2_0._player._legendCrown ~= nil and arg_2_0._player._legendCrown._infoId ~= 0 and var_2_3 ~= Data.BattleType.PVP_clash_ex then
		local var_2_8 = arg_2_0._player._legendCrown._infoId
		local var_2_9 = arg_2_0._player._legendCrown._num
		local var_2_10 = ClientView.createShaderButton(nil, function(arg_4_0)
			require("DescForm").create({
				_infoId = var_2_8
			}):show()
		end)

		var_2_10:setContentSize(cc.size(50, 50))
		lc.addChildToPos(var_2_2, var_2_10, arg_2_0._isController and cc.p(150, 20) or cc.p(lc.w(var_2_2) - 150, lc.h(var_2_2) - 22), 2)

		local var_2_11 = ClientView.createCrown(var_2_8, var_2_9)

		lc.addChildToPos(var_2_10, var_2_11, cc.p(lc.cw(var_2_10), 10))

		var_2_2._legendCrown = var_2_10
	end

	if arg_2_0._player._name then
		local var_2_12 = cc.Label:createWithTTF(arg_2_0._player._name, ClientView.TTF_FONT, 20)

		var_2_12:setRotation(14)
		lc.addChildToPos(var_2_2, var_2_12, arg_2_0._isController and cc.p(210, 30) or cc.p(lc.w(var_2_2) - 210, lc.h(var_2_2) - 30), 2)

		var_2_2._name = var_2_12

		if var_2_3 == Data.BattleType.PVP_clash_ex then
			var_2_12:setVisible(false)
		end
	end

	local var_2_13 = lc.createSprite(arg_2_0._isController and "bat_avatar_bg_03" or "bat_avatar_bg_04")

	lc.addChildToCenter(var_2_2, var_2_13, 1)

	var_2_2._frame3 = var_2_13

	local var_2_14 = ClientData.getAvatarName(arg_2_0._player._avatar)

	if lc.FrameCache:getSpriteFrame(var_2_14) == nil then
		if ClientData.isAnotherSkin() then
			var_2_14 = string.format("avatar_%02d_2", arg_2_0._player._avatar)
		elseif ClientData.isAnotherSkin2() then
			var_2_14 = string.format("avatar_%02d_3", arg_2_0._player._avatar)
		else
			var_2_14 = string.format("avatar_%02d", arg_2_0._player._avatar)
		end
	end

	if lc.FrameCache:getSpriteFrame(var_2_14) == nil then
		var_2_14 = ClientData.isAnotherSkin() and "avatar_00_2" or "avatar_00"
	end

	if var_2_3 == Data.BattleType.PVP_clash_ex then
		var_2_14 = "avatar_5101"
	end

	local var_2_15

	if not arg_2_0._battleUi._isObserver and var_2_3 ~= Data.BattleType.PVP_clash_ex then
		var_2_15 = ClientView.createShaderButton(var_2_14, function()
			arg_2_0._battleUi:showChat(arg_2_0._isController)
		end)

		var_2_15:setZoomScale(0)
	else
		var_2_15 = lc.createSprite(var_2_14)
	end

	local var_2_16 = arg_2_0._isController and cc.p(lc.w(var_2_15) / 2, lc.h(var_2_15) / 2) or cc.p(lc.w(var_2_1) - lc.w(var_2_15) / 2, lc.h(var_2_1) - lc.h(var_2_15) / 2)

	lc.addChildToPos(var_2_1, var_2_15, var_2_16)

	var_2_2._avatar = var_2_15
	arg_2_0._avatarFrame._avatarPos = var_2_16

	if arg_2_0._player._privilege and P.hasPrivilege(arg_2_0._player, Data.Privilege.dark_mvp) then
		local var_2_17 = Particle.create("touxiang")

		lc.addChildToCenter(var_2_15, var_2_17)

		arg_2_0._darkParticle = var_2_17
	end

	arg_2_0._pHpLabel = cc.Label:createWithBMFont(ClientView.BMFont.num_43, 8000)

	local var_2_18 = arg_2_0._isController and cc.p(90, 104) or cc.p(220, 40)

	arg_2_0._pHpLabel:setPosition(var_2_18)
	arg_2_0._pHpLabel:setRotation(14)
	var_2_13:addChild(arg_2_0._pHpLabel)

	arg_2_0._avatarFrame._labelPos = var_2_18

	arg_2_0:updateFortressHp()

	if arg_2_0._player._fortress._type == Data.CardType.boss and not arg_2_0._isController then
		local var_2_19 = lc.createSprite("card_atk")

		var_2_19:setScale(0.8)
		var_2_19:setPosition(ClientView.SCR_CW - 40, 800)
		var_2_0:addChild(var_2_19)

		arg_2_0._pAtkLabel = cc.Label:createWithBMFont(ClientView.BMFont.huali_32, 1000)

		arg_2_0._pAtkLabel:setPosition(ClientView.SCR_CW + 20, 800)
		var_2_0:addChild(arg_2_0._pAtkLabel)
		arg_2_0:updateFortressAtk()
	end

	local var_2_20 = arg_2_0._isController and var_0_0.Pos.attacker_cover or var_0_0.Pos.defender_cover
	local var_2_21 = var_0_0.Pos.cover_offset

	arg_2_0._coverPos = {}

	for iter_2_0 = 1, 6 do
		arg_2_0._coverPos[iter_2_0] = cc.p(var_2_20.x + var_2_21.width * ((iter_2_0 - 1) % 2), var_2_20.y + var_2_21.height * math.floor((iter_2_0 - 1) / 2) * (arg_2_0._isController and -1 or 1))
	end

	local var_2_22 = lc.createSprite("bat_pile_count")

	lc.addChildToPos(var_2_0, var_2_22, cc.p(arg_2_0._isController and ClientView.SCR_W - 60 - ClientView.SCR_EDGE or 60 + ClientView.SCR_EDGE, arg_2_0._isController and 40 or ClientView.SCR_H - 40))

	local var_2_23 = cc.Label:createWithBMFont(ClientView.BMFont.huali_26, 0)

	lc.addChildToPos(var_2_22, var_2_23, cc.p(lc.w(var_2_22) / 2 + 22, lc.h(var_2_22) / 2), 1)

	var_2_22._label = var_2_23
	arg_2_0._pile = var_2_22

	if arg_2_0._player._playerType == BattleData.PlayerType.observe then
		local var_2_24 = ClientView.createShaderButton("bat_btn_2", function(arg_6_0)
			arg_2_0:hideHandCards(arg_6_0)
		end)

		lc.addChildToPos(var_2_0, var_2_24, cc.p(lc.left(arg_2_0._battleUi._btnInitiative) - 40, lc.y(var_2_22)))

		local var_2_25 = lc.createSprite("eye_open")

		lc.addChildToCenter(var_2_24, var_2_25)

		var_2_24._eyeSpr = var_2_25
		var_2_2._hideBtn = var_2_24
	elseif arg_2_0._player._opponent._playerType == BattleData.PlayerType.observe then
		local var_2_26 = ClientView.createShaderButton("bat_btn_2", function(arg_7_0)
			arg_2_0:hideHandCards(arg_7_0)
		end)

		lc.addChildToPos(var_2_0, var_2_26, cc.p(lc.right(var_2_22) + 40, lc.y(var_2_22)))
		var_2_26:setVisible(false)

		local var_2_27 = lc.createSprite("eye_close")

		lc.addChildToCenter(var_2_26, var_2_27)

		var_2_26._eyeSpr = var_2_27
		var_2_2._hideBtn = var_2_26
	end

	local var_2_28 = ClientView.createBMFont(ClientView.BMFont.huali_32, 0)

	lc.addChildToPos(arg_2_0._battleUi, var_2_28, arg_2_0._isController and var_0_0.Pos.attacker_grave or var_0_0.Pos.defender_grave, BattleUi.ZOrder.card + 1)

	arg_2_0._pGraveLabel = var_2_28

	local var_2_29 = ClientView.createBMFont(ClientView.BMFont.huali_32, 0)

	lc.addChildToPos(arg_2_0._battleUi, var_2_29, arg_2_0._isController and var_0_0.Pos.attacker_rare or var_0_0.Pos.defender_rare, BattleUi.ZOrder.card + 1)

	arg_2_0._pRareLabel = var_2_29

	arg_2_0:updateFortressSkill()

	arg_2_0._gemStones = {}

	for iter_2_1 = 1, 3 do
		local var_2_30 = lc.createSprite("bat_gem_bg_01")

		lc.addChildToPos(arg_2_0._battleUi, var_2_30, arg_2_0._isController and var_0_0.Pos.attacker_gems[iter_2_1] or var_0_0.Pos.defender_gems[iter_2_1], BattleUi.ZOrder.ui)
		var_2_30:setVisible(false)

		arg_2_0._gemStones[#arg_2_0._gemStones + 1] = var_2_30
	end

	arg_2_0._boardLockIcons = {}

	for iter_2_2 = 1, Data.MAX_CARD_COUNT_ON_BOARD do
		local var_2_31 = lc.createSprite("efc_board_lock")
		local var_2_32 = arg_2_0._isController and var_0_0.Pos.attacker_board_x or var_0_0.Pos.defender_board_x
		local var_2_33 = arg_2_0._isController and var_0_0.Pos.attacker_board_y or var_0_0.Pos.defender_board_y

		lc.addChildToPos(arg_2_0._battleUi, var_2_31, cc.p(var_2_32[iter_2_2], var_2_33))
		var_2_31:setVisible(false)

		arg_2_0._boardLockIcons[iter_2_2] = var_2_31
	end

	if arg_2_0._player._battleType == Data.BattleType.PVP_survival or arg_2_0._player._battleType == Data.BattleType.PVP_survival_ex then
		local var_2_34 = lc.createSprite(arg_2_0._isController and "bat_survival_time_bg_1" or "bat_survival_time_bg_2")

		lc.addChildToPos(var_2_2, var_2_34, arg_2_0._isController and cc.p(lc.cw(var_2_34), lc.h(var_2_2)) or cc.p(lc.w(var_2_2) - lc.cw(var_2_34), 0), 10)

		local var_2_35 = lc.createSprite("bat_survival_clock")

		lc.addChildToPos(var_2_34, var_2_35, cc.p(lc.cw(var_2_35), 46))

		local var_2_36 = ClientView.createTTF("", ClientView.FontSize.M1)

		var_2_36:setRotation(15)
		lc.addChildToPos(var_2_34, var_2_36, cc.p(lc.cw(var_2_35) + lc.cw(var_2_34), lc.ch(var_2_34) - 3))

		function var_2_34.update(arg_8_0)
			var_2_36:setString(ClientData.formatTime(math.max(arg_2_0._player._survivalTimeStamp - arg_8_0, 0), true))
		end

		function var_2_34.startCountDown()
			var_2_34:runAction(lc.rep(lc.sequence(function()
				local var_10_0 = ClientData.getCurrentTime()

				var_2_34.update(var_10_0)
			end, 0.5)))
		end

		arg_2_0._survivalCountDown = var_2_34
	end

	if arg_2_0._player._isOnlinePvp and not arg_2_0._player._isNewRound then
		-- block empty
	end

	arg_2_0._roundTimerBg = ClientView.createProgressSector("battle_round_bar_bg")

	arg_2_0._roundTimerBg:setVisible(false)
	lc.addChildToPos(var_2_2, arg_2_0._roundTimerBg, arg_2_0._isController and cc.p(lc.cw(arg_2_0._roundTimerBg) + ClientView.SCR_EDGE, lc.h(var_2_2) + 60) or cc.p(lc.w(var_2_2) - lc.cw(arg_2_0._roundTimerBg), -10 - lc.ch(arg_2_0._roundTimerBg)), 10)

	arg_2_0._roundTimer = ClientView.createProgressSector("battle_round_bar_1")

	lc.addChildToCenter(arg_2_0._roundTimerBg, arg_2_0._roundTimer)

	arg_2_0._roundTimer2 = ClientView.createProgressSector("battle_round_bar_2")

	lc.addChildToCenter(arg_2_0._roundTimerBg, arg_2_0._roundTimer2)

	arg_2_0._roundTimer3 = ClientView.createProgressSector("battle_round_bar_3")

	lc.addChildToCenter(arg_2_0._roundTimerBg, arg_2_0._roundTimer3)

	local var_2_37 = ClientView.createBMFont(ClientView.BMFont.num_43, "")

	lc.addChildToCenter(arg_2_0._roundTimerBg, var_2_37)

	arg_2_0._roundTimerLabel = var_2_37
end

function var_0_0.hideHandCards(arg_11_0, arg_11_1)
	arg_11_0._hideHandCards = not arg_11_0._hideHandCards

	if arg_11_0._avatarFrame._hideBtn then
		arg_11_0._avatarFrame._hideBtn._eyeSpr:setSpriteFrame(not arg_11_0._hideHandCards and "eye_open" or "eye_close")
	end

	for iter_11_0, iter_11_1 in ipairs(arg_11_0._pHandCards) do
		if arg_11_0._hideHandCards then
			iter_11_1:initBack()
			iter_11_1:updateZOrder(false)
		else
			iter_11_1:initNormal()
		end
	end

	arg_11_0:updateHandCardsPos()

	for iter_11_2, iter_11_3 in ipairs(arg_11_0._pRareCards) do
		if iter_11_3 and iter_11_3.getContentSize then
			if arg_11_0._hideHandCards then
				iter_11_3:initBack()
				iter_11_3:setRotation3D({
					z = 0,
					x = 0,
					y = 0
				})
			else
				iter_11_3:initDead()
			end
		end
	end
end

function var_0_0.updateHandCardsPos(arg_12_0)
	for iter_12_0, iter_12_1 in ipairs(arg_12_0._pHandCards) do
		local var_12_0, var_12_1 = arg_12_0:calHandCardPosAndRot(iter_12_1)

		iter_12_1:setPosition(var_12_0)
		iter_12_1:setRotation3D(var_12_1)
	end
end

function var_0_0.updateBoardCardsPos(arg_13_0)
	for iter_13_0 = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
		local var_13_0 = arg_13_0._pBoardCards[iter_13_0]

		if var_13_0 ~= nil then
			local var_13_1 = arg_13_0:calBoardCardPos(var_13_0)

			if var_13_0._pFrame and var_13_0._pFrame._image then
				var_13_0._pFrame._image:stopAllActions()
				var_13_0._pFrame._image:startFloat()
				var_13_0._pFrame._image:setScale(ClientView.getCardBattleScale(var_13_0._card._infoId))
			elseif var_13_0._pFrame and var_13_0._pFrame._bones then
				var_13_0._pFrame._bones:stopAllActions()
			end
			var_13_0:setPosition(var_13_1)

			var_13_0._default._rotation = {
				z = 0,
				x = 0,
				y = 0
			}

			var_13_0:setScale(1)
			var_13_0:setRotation3D(var_13_0._default._rotation)
		end
	end
end

function var_0_0.sendEvent(arg_14_0, arg_14_1, arg_14_2)
	local var_14_0 = cc.EventCustom:new(var_0_0.EVENT)

	var_14_0._sender = arg_14_0
	var_14_0._type = arg_14_1
	var_14_0._val = arg_14_2

	lc.Dispatcher:dispatchEvent(var_14_0)
end

function var_0_0.createBoss(arg_15_0, arg_15_1)
	if arg_15_1 == 100 then
		arg_15_0._boss = arg_15_0._battleUi:createDragonBones("boss_jinchan", cc.p(ClientView.SCR_CW, 820), arg_15_0._battleUi, "wait", false, 1.3333333333333333, BattleUi.ZOrder.ui)
	else
		arg_15_0._boss = arg_15_0._battleUi:createDragonBones(string.format("boss_%d", arg_15_1 <= 112 and 101 or arg_15_1), cc.p(ClientView.SCR_CW, 520), arg_15_0._battleUi, "wait", false, 1, BattleUi.ZOrder.card_action + 1)
	end

	arg_15_0._boss._statusEfc = {}
	arg_15_0._boss._battleUi = arg_15_0._battleUi
	arg_15_0._boss._card = arg_15_0._player._fortress
end

function var_0_0.createCardSprite(arg_16_0, arg_16_1)
	local var_16_0 = CardSprite.create(arg_16_1, arg_16_0)

	var_16_0._ownerUi = arg_16_0

	var_16_0:retain()

	if arg_16_0._cardSprites[arg_16_1._id] ~= nil then
		arg_16_0:removeCardSprite(arg_16_0._cardSprites[arg_16_1._id])
	end

	arg_16_0._cardSprites[arg_16_1._id] = var_16_0

	if arg_16_1._status == BattleData.CardStatus.board then
		if arg_16_1:isMonsterRare() then
			var_16_0:initFight()
		end
	elseif arg_16_1._status == BattleData.CardStatus.grave and arg_16_1._sourceStatus ~= BattleData.CardStatus.pile then
		arg_16_0:addGraveCard(var_16_0)
	elseif arg_16_1._status == BattleData.CardStatus.rare then
		arg_16_0:addRareCard(var_16_0)
	end

	return var_16_0
end

function var_0_0.createMaskCardSprite(arg_17_0, arg_17_1)
	if arg_17_1 == nil then
		return nil
	end

	local var_17_0 = CardSprite.create(arg_17_1, arg_17_0)

	var_17_0._ownerUi = arg_17_0

	var_17_0:retain()
	var_17_0:initFight()

	var_17_0._isMask = true

	return var_17_0
end

function var_0_0.removeCardSprite(arg_18_0, arg_18_1)
	if arg_18_1 == nil then
		return
	end

	pcall(function()
		arg_18_1:stopAllActions()
		if arg_18_1._pFrame then
			if arg_18_1._pFrame._image then arg_18_1._pFrame._image:stopAllActions() end
			if arg_18_1._pFrame._bones then arg_18_1._pFrame._bones:stopAllActions() end
		end
		if arg_18_1:getParent() ~= nil then
			arg_18_1:removeFromParent()
		end
		arg_18_1:release()
	end)
end

function var_0_0.hideCardSprite(arg_19_0, arg_19_1)
	if arg_19_1 == nil then
		return
	end

	arg_19_1:setVisible(false)
end

function var_0_0.resetCardSprites(arg_20_0)
	if arg_20_0._cardSprites == nil then
		arg_20_0._cardSprites = {}

		return
	end

	for iter_20_0, iter_20_1 in pairs(arg_20_0._cardSprites) do
		arg_20_0:removeCardSprite(iter_20_1)
	end

	arg_20_0._cardSprites = {}
end

function var_0_0.resetCard(arg_21_0, arg_21_1)
	arg_21_1._pHorse = nil
	arg_21_1._pHero = nil
end

function var_0_0.resetWhenBattleStart(arg_22_0)
	arg_22_0._actionDelay = 0
	arg_22_0._pHandCards = {}
	arg_22_0._pBoardCards = {}
	arg_22_0._pGraveCards = {}
	arg_22_0._pRareCards = {}
	arg_22_0._pCoverCards = {}
	arg_22_0._pShowCards = {}
	arg_22_0._pFieldCard = nil

	arg_22_0:resetCardSprites()
	arg_22_0:updateFortressSkill()
	arg_22_0:switchBoard(true)
end

function var_0_0.resetWhenRoundBegin(arg_23_0)
	return
end

function var_0_0.resetWhenInitialDeal(arg_24_0)
	for iter_24_0 = 1, #arg_24_0._pGraveCards do
		local var_24_0 = arg_24_0._pGraveCards[iter_24_0]

		if var_24_0 ~= nil then
			var_24_0:removeFromParent()
		end
	end

	arg_24_0._pGraveCards = {}

	for iter_24_1 = 1, #arg_24_0._player._graveCards do
		local var_24_1 = arg_24_0._player._graveCards[iter_24_1]

		if var_24_1 ~= nil then
			local var_24_2 = arg_24_0:getCardSprite(var_24_1)

			arg_24_0._pGraveCards[iter_24_1] = var_24_2
		end
	end

	for iter_24_2 = 1, #arg_24_0._pRareCards do
		local var_24_4 = arg_24_0._pRareCards[iter_24_2]

		if var_24_4 ~= nil and var_24_4.removeFromParent then
			var_24_4:removeFromParent()
		end
	end

	arg_24_0._pRareCards = {}

	for iter_24_3 = 1, #arg_24_0._player._rareCards do
		local var_24_3 = arg_24_0._player._rareCards[iter_24_3]
		local var_24_4 = arg_24_0:createCardSprite(var_24_3)

		arg_24_0._battleUi:addChild(var_24_4)

		arg_24_0._pRareCards[iter_24_3] = var_24_4
	end

	arg_24_0:updateFortressHp()

	local var_24_5 = arg_24_0:getLabelColor(arg_24_0._player._fortress._hp, arg_24_0._player._fortress._maxHp)

	arg_24_0._pHpLabel:setColor(var_24_5)
	arg_24_0:updateGraveArea()
	arg_24_0:updateRareArea()
end

function var_0_0.start(arg_25_0)
	return
end

function var_0_0.finish(arg_26_0, arg_26_1)
	local var_26_0 = arg_26_0._player:getResult()

	if var_26_0 == Data.BattleResult.lose then
		if arg_26_0._player._fortress._type == Data.CardType.boss then
			arg_26_1 = arg_26_0:playAction(nil, var_0_0.Action.boss_die, arg_26_1)
		else
			arg_26_1 = arg_26_0:playAction(nil, var_0_0.Action.fortress_die, arg_26_1)
		end
	elseif var_26_0 == Data.BattleResult.win then
		if arg_26_0._opponentUi._player._fortress._type == Data.CardType.boss then
			arg_26_1 = arg_26_0._opponentUi:playAction(nil, var_0_0.Action.boss_die, arg_26_1)
		else
			arg_26_1 = arg_26_0._opponentUi:playAction(nil, var_0_0.Action.fortress_die, arg_26_1)
		end
	end

	return arg_26_1
end

function var_0_0.forward(arg_27_0)
	arg_27_0._battleUi:stopAllActions()

	for iter_27_0 = 1, #arg_27_0._player._handCards do
		local var_27_0 = arg_27_0._player._handCards[iter_27_0]
		local var_27_1 = arg_27_0:createCardSprite(var_27_0)

		arg_27_0._pHandCards[var_27_0._pos] = var_27_1

		arg_27_0._battleUi:addChild(var_27_1)
	end

	arg_27_0:doReorderHand()

	for iter_27_1 = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
		local var_27_2 = arg_27_0._player._boardCards[iter_27_1]

		if var_27_2 ~= nil and var_27_2._type ~= Data.CardType.boss then
			local var_27_3 = arg_27_0:createCardSprite(var_27_2)

			arg_27_0._pBoardCards[var_27_2._pos] = var_27_3

			arg_27_0._battleUi:addChild(var_27_3)
			var_27_3:updateZOrder()
		end
	end

	arg_27_0:switchBoard(arg_27_0._player._boardCards[Data.MAX_CARD_COUNT_ON_BOARD + 1] == nil)
	arg_27_0:doReorderBoard()
	arg_27_0._opponentUi:doReorderBoard()

	for iter_27_2 = 1, #arg_27_0._player._graveCards do
		local var_27_4 = arg_27_0._player._graveCards[iter_27_2]
		local var_27_5 = arg_27_0:createCardSprite(var_27_4)

		arg_27_0._battleUi:addChild(var_27_5)

		arg_27_0._pGraveCards[iter_27_2] = var_27_5
	end

	for iter_27_3 = 1, #arg_27_0._player._rareCards do
		local var_27_6 = arg_27_0._player._rareCards[iter_27_3]
		local var_27_7 = arg_27_0:createCardSprite(var_27_6)

		arg_27_0._battleUi:addChild(var_27_7)

		arg_27_0._pRareCards[iter_27_3] = var_27_7
	end

	for iter_27_4 = 1, Data.MAX_CARD_COUNT_ON_COVER do
		local var_27_8 = arg_27_0._player._coverCards[iter_27_4]

		if var_27_8 then
			local var_27_9 = arg_27_0:createCardSprite(var_27_8)

			arg_27_0._battleUi:addChild(var_27_9)

			arg_27_0._pCoverCards[var_27_8._pos] = var_27_9
			var_27_9._default._position = arg_27_0._coverPos[var_27_8._pos]

			var_27_9:initCover()
			var_27_9:setPosition(var_27_9._default._position)
		end
	end

	for iter_27_5 = 1, Data.MAX_CARD_COUNT_ON_COVER do
		local var_27_10 = arg_27_0._player._showCards[iter_27_5]

		if var_27_10 then
			local var_27_11 = arg_27_0:createCardSprite(var_27_10)

			arg_27_0._battleUi:addChild(var_27_11)

			arg_27_0._pShowCards[var_27_10._pos] = var_27_11
			var_27_11._default._position = arg_27_0._coverPos[var_27_10._pos]

			var_27_11:initShow()
			var_27_11:setPosition(var_27_11._default._position)
		end
	end

	local var_27_12 = arg_27_0._player._fieldCard

	if var_27_12 then
		local var_27_13 = arg_27_0:createCardSprite(var_27_12)

		arg_27_0._battleUi:addChild(var_27_13)

		arg_27_0._pFieldCard = var_27_13
		var_27_13._default._position = arg_27_0._coverPos[Data.MAX_CARD_COUNT_ON_COVER + 1]

		var_27_13:initField()
		var_27_13:setPosition(var_27_13._default._position)
	end

	arg_27_0:updateFortressHp()

	local var_27_14 = arg_27_0:getLabelColor(arg_27_0._player._fortress._hp, arg_27_0._player._fortress._maxHp)

	arg_27_0._pHpLabel:setColor(var_27_14)
	arg_27_0:updateFortressSkill()

	if arg_27_0._player == arg_27_0._player:getActionPlayer() then
		arg_27_0:updateGem()
	end

	arg_27_0:sendEvent(var_0_0.EventType.update_card_pile_count)
	arg_27_0._battleUi:updateCardZOrder()
	arg_27_0:updateGraveArea()
	arg_27_0:updateRareArea()
	arg_27_0:updateBoardCardsActive()
end

function var_0_0.roundBegin(arg_28_0)
	arg_28_0:resetWhenRoundBegin()
	arg_28_0:updateGem()
	arg_28_0:updateFortressHp()
end

function var_0_0.roundEnd(arg_29_0, arg_29_1)
	arg_29_0:updateGem()

	return arg_29_1
end

function var_0_0.action(arg_30_0)
	arg_30_0:updateGem()
end

function var_0_0.getCardSprite(arg_31_0, arg_31_1)
	if arg_31_1 == nil then
		return nil
	end

	if arg_31_0._player._fortress._type == Data.CardType.boss and arg_31_1._id == arg_31_0._player._fortress._id then
		return arg_31_0._boss
	end

	local var_31_0 = arg_31_0._cardSprites[arg_31_1._id]

	if var_31_0 == nil then
		local var_31_1, var_31_2 = arg_31_0:getRareCardSprite(arg_31_1)

		if var_31_1 ~= nil then
			arg_31_0._cardSprites[arg_31_1._id] = var_31_1
			return var_31_1
		end
	end

	return var_31_0
end

function var_0_0.getHandCardSprite(arg_32_0, arg_32_1)
	for iter_32_0 = 1, Data.MAX_CARD_COUNT_IN_HAND do
		local var_32_0 = arg_32_0._pHandCards[iter_32_0]

		if var_32_0 ~= nil and var_32_0._card == arg_32_1 then
			return var_32_0, iter_32_0
		end
	end

	return nil, 0
end

function var_0_0.getBoardCardSprite(arg_33_0, arg_33_1)
	for iter_33_0 = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
		local var_33_0 = arg_33_0._pBoardCards[iter_33_0]

		if var_33_0 ~= nil and var_33_0._card == arg_33_1 then
			return var_33_0, iter_33_0
		end
	end

	return nil, 0
end

function var_0_0.getGraveCardSprite(arg_34_0, arg_34_1)
	for iter_34_0 = 1, #arg_34_0._pGraveCards do
		local var_34_0 = arg_34_0._pGraveCards[iter_34_0]

		if var_34_0 and var_34_0._card == arg_34_1 then
			return var_34_0, iter_34_0
		end
	end

	return nil, 0
end

function var_0_0.getRareCardSprite(arg_35_0, arg_35_1)
	for iter_35_0 = 1, #arg_35_0._pRareCards do
		local var_35_0 = arg_35_0._pRareCards[iter_35_0]

		if var_35_0 ~= nil and (var_35_0._card == arg_35_1 or var_35_0 == arg_35_1 or (var_35_0._card and var_35_0._card._id == arg_35_1._id)) then
			return var_35_0, iter_35_0
		end
	end

	return nil, 0
end

function var_0_0.getHandCardSpriteByInfoId(arg_36_0, arg_36_1, arg_36_2)
	for iter_36_0 = 1, Data.MAX_CARD_COUNT_IN_HAND do
		local var_36_0 = arg_36_0._pHandCards[iter_36_0]

		if var_36_0 ~= nil and var_36_0._card:isInfoId(arg_36_1) and (not arg_36_2 or var_36_0._card._isFromEvent) then
			return var_36_0
		end
	end

	return nil
end

function var_0_0.getBoardCardSpriteByInfoId(arg_37_0, arg_37_1, arg_37_2)
	for iter_37_0 = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
		local var_37_0 = arg_37_0._pBoardCards[iter_37_0]

		if var_37_0 ~= nil and var_37_0._card:isInfoId(arg_37_1) and (not arg_37_2 or var_37_0._card._isFromEvent) then
			return var_37_0
		end
	end

	return nil
end

function var_0_0.getIsEndAllOperation(arg_38_0)
	return false
end

function var_0_0.getIsMoreOperation(arg_39_0)
	if arg_39_0._battleUi._isAddingBoardCard then
		return false
	end

	if arg_39_0._player:canUseHandCard() then
		return true
	end

	local var_39_0 = arg_39_0._player:getBoardCards()

	for iter_39_0 = 1, #var_39_0 do
		if var_39_0[iter_39_0]:canAction() then
			return true
		end
	end

	return false
end

function var_0_0.getIsShowHandCardActive(arg_40_0)
	if not arg_40_0._battleUi._isOperating then
		return false
	end

	if arg_40_0._battleUi._isAddingBoardCard then
		return false
	end

	return true
end

function var_0_0.calHandCardPosAndRot(arg_41_0, arg_41_1)
	local var_41_0 = math.max(#arg_41_0._pHandCards, (arg_41_0._player and #arg_41_0._player._handCards) or 0)
	local var_41_1 = 0

	for iter_41_0 = 1, Data.MAX_CARD_COUNT_IN_HAND do
		local var_41_2 = arg_41_0._pHandCards[iter_41_0]

		if var_41_2 ~= nil and var_41_2._card and arg_41_1 and arg_41_1._card and var_41_2._card._id == arg_41_1._card._id then
			var_41_1 = iter_41_0

			break
		end
	end

	if var_41_1 == 0 and arg_41_1 and arg_41_1._card and arg_41_1._card._pos and arg_41_1._card._pos > 0 then
		var_41_1 = arg_41_1._card._pos
	end

	if var_41_0 == 0 then
		var_41_0 = math.max(1, var_41_1)
	end

	local var_41_3 = 292 - (1 - arg_41_0._battleUi._scale) * 500
	local var_41_4 = var_41_3
	local var_41_5 = var_41_3
	local var_41_6 = -4
	local var_41_7 = ClientView.SCR_W - var_41_4 - var_41_5
	local var_41_8 = ClientView.CARD_SIZE.width * CardSprite.Scale.normal
	local var_41_9 = ClientView.CARD_SIZE.height * CardSprite.Scale.normal
	local var_41_10 = (var_41_7 - var_41_0 * var_41_8) / (var_41_0 + 1)
	local var_41_11 = var_41_4 + var_41_8 / 2 + var_41_10
	local isBottom = arg_41_0._isController

	local var_41_12 = isBottom and var_0_0.Pos.attacker_hand_y or var_0_0.Pos.defender_hand_y

	if isBottom then
		var_41_12 = var_41_12 - (1 - arg_41_0._battleUi._scale) * 320

		if ClientData.isIPhoneX() then
			var_41_12 = var_41_12 + 12
		end
	end

	local var_41_13 = (ClientView.SCR_H - var_41_9 * arg_41_0._battleUi._scale) / math.cos(ClientView.BATTLE_ROTATION_X * math.pi / 360) / arg_41_0._battleUi._scale

	if not arg_41_0._battleUi._isObserver and arg_41_0._battleUi._battleType ~= Data.BattleType.replay or not arg_41_0._isController and not arg_41_0._battleUi._isReverse then
		-- block empty
	elseif not arg_41_0._isController and arg_41_0._battleUi._isReverse then
		var_41_12 = ClientView.SCR_H - 13
	elseif arg_41_0._isController and not arg_41_0._battleUi._isReverse then
		var_41_12 = 13
	elseif arg_41_0._isController and arg_41_0._battleUi._isReverse then
		var_41_12 = lc.ch(arg_41_0._battleUi) - 328 - var_41_9 / 2
	end

	if var_41_6 < var_41_10 then
		var_41_11 = var_41_11 + (var_41_10 - var_41_6) * (var_41_0 - 1) / 2
		var_41_10 = var_41_6
	else
		var_41_11 = var_41_11 - var_41_10
		var_41_10 = var_41_10 * (var_41_0 + 1) / (var_41_0 - 1)
	end

	arg_41_1._default._position = cc.p(var_41_11 + (var_41_1 - 1) * (var_41_8 + var_41_10), var_41_12)
	arg_41_1._default._rotation = {
		z = 0,
		y = 0,
		x = arg_41_0._battleUi._battleType == Data.BattleType.layout and 0 or ClientView.BATTLE_ROTATION_X
	}

	return arg_41_1._default._position, arg_41_1._default._rotation
end

function var_0_0.calBoardCardCount(arg_42_0)
	if arg_42_0._player._isDeamon then
		return 6
	end

	local var_42_0 = Data.MAX_CARD_COUNT_ON_BOARD

	for iter_42_0 = Data.MAX_CARD_COUNT_ON_BOARD, 1, -1 do
		if arg_42_0._pBoardCards[iter_42_0] == nil then
			var_42_0 = var_42_0 - 1
		else
			break
		end
	end

	return var_42_0
end

function var_0_0.calBoardCardStep(arg_43_0)
	local var_43_0 = arg_43_0:calBoardCardCount()

	if var_43_0 == 1 then
		return 76
	else
		return 180 + (5 - var_43_0) * 20
	end
end

function var_0_0.calBoardCardPos(arg_44_0, arg_44_1)
	local var_44_0 = 0

	for iter_44_0 = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
		local var_44_1 = arg_44_0._pBoardCards[iter_44_0]

		if var_44_1 and var_44_1._card._id == arg_44_1._card._id then
			var_44_0 = iter_44_0

			break
		end
	end

	if var_44_0 == 0 and arg_44_1._card and arg_44_1._card._pos and arg_44_1._card._pos > 0 then
		var_44_0 = arg_44_1._card._pos
	end

	local isBottom = arg_44_0._isController

	local var_44_2 = isBottom and var_0_0.Pos.attacker_board_x or var_0_0.Pos.defender_board_x
	local var_44_3 = isBottom and var_0_0.Pos.attacker_board_y or var_0_0.Pos.defender_board_y

	if var_44_0 <= 0 or var_44_0 > #var_44_2 then
		var_44_0 = 1
	end

	if arg_44_1:isSmall() then
		var_44_3 = var_44_3 + (isBottom and (var_44_0 == 6 and var_0_0.Pos.board_pos_dy[1] or -var_0_0.Pos.board_pos_dy[2]) or var_44_0 == 6 and -var_0_0.Pos.board_pos_dy[1] or var_0_0.Pos.board_pos_dy[2])
	end

	arg_44_1._default._position = cc.p(var_44_2[var_44_0], var_44_3)

	return arg_44_1._default._position
end

function var_0_0.calLengthAndAngle(arg_45_0, arg_45_1, arg_45_2)
	local var_45_0 = math.sqrt((arg_45_1.x - arg_45_2.x) * (arg_45_1.x - arg_45_2.x) + (arg_45_1.y - arg_45_2.y) * (arg_45_1.y - arg_45_2.y))

	if var_45_0 == 0 then
		return 0, 0
	end

	local var_45_1 = math.deg(math.asin((arg_45_2.y - arg_45_1.y) / var_45_0))

	if arg_45_2.x < arg_45_1.x then
		if arg_45_2.y >= arg_45_1.y then
			var_45_1 = 180 - var_45_1
		else
			var_45_1 = -180 - var_45_1
		end
	end

	return var_45_0, var_45_1
end

function var_0_0.updateFortressHp(arg_46_0, arg_46_1)
	arg_46_1 = arg_46_1 or (arg_46_0._player and arg_46_0._player._fortress and arg_46_0._player._fortress._hp) or (arg_46_0._player and arg_46_0._player._fortressHp) or 8000

	if (not arg_46_0._player._fortressHp or arg_46_0._player._fortressHp == 0) and not (arg_46_0._player and arg_46_0._player._fortress and arg_46_0._player._fortress._hp) then
		arg_46_0._pHpLabel:setString("8000")
	else
		ClientView.updateValueLabel(arg_46_0._pHpLabel, arg_46_1, nil, 1.4)
	end
end

function var_0_0.updateFortressAtk(arg_47_0, arg_47_1)
	arg_47_1 = arg_47_1 ~= nil and arg_47_1 or arg_47_0._player._fortress._atk

	arg_47_0._pAtkLabel:setString(arg_47_1)
end

function var_0_0.updateFortressSkill(arg_48_0)
	return
end

function var_0_0.updateGem(arg_49_0)
	return
end

function var_0_0.updateBoardLocks(arg_50_0)
	local var_50_0 = arg_50_0._player._fortress:getBuffValue(false, BattleData.NegativeType.boardLock)
	local var_50_1 = {}

	if type(var_50_0) == "table" then
		for iter_50_0 = 1, #var_50_0 do
			var_50_1[var_50_0[iter_50_0]] = true
		end
	end

	for iter_50_1 = 1, Data.MAX_CARD_COUNT_ON_BOARD do
		if var_50_1[iter_50_1] then
			if not arg_50_0._boardLockIcons[iter_50_1]:isVisible() then
				local var_50_2 = arg_50_0:efcDragonBones2("cdtx", "effect", 1, true)
				local var_50_3, var_50_4 = arg_50_0._boardLockIcons[iter_50_1]:getPosition()

				lc.addChildToPos(arg_50_0._battleUi, var_50_2, cc.p(var_50_3 + 20, var_50_4 - 20))
				arg_50_0._boardLockIcons[iter_50_1]:setOpacity(255)
				arg_50_0._boardLockIcons[iter_50_1]:setVisible(true)
			end
		elseif arg_50_0._boardLockIcons[iter_50_1]:isVisible() then
			arg_50_0._boardLockIcons[iter_50_1]:runAction(lc.sequence(lc.fadeOut(0.5), lc.hide()))
		end
	end
end

function var_0_0.updateCardsActive(arg_51_0)
	if not arg_51_0._isController then
		return
	end

	if arg_51_0:getIsShowHandCardActive() then
		local var_51_0 = arg_51_0._player

		for iter_51_0, iter_51_1 in ipairs(arg_51_0._pHandCards) do
			local var_51_1 = iter_51_1._card

			if var_51_1:isMonsterRare() then
				iter_51_1:updateActive(var_51_0:canUseMonster(var_51_1, false))
			elseif var_51_1._type == Data.CardType.magic then
				iter_51_1:updateActive(var_51_0:canUseMagic(var_51_1, false))
			elseif var_51_1._type == Data.CardType.trap then
				iter_51_1:updateActive(var_51_0:canUseTrap(var_51_1, false))
			else
				iter_51_1:updateActive(true)
			end
		end
	else
		for iter_51_2, iter_51_3 in ipairs(arg_51_0._pHandCards) do
			iter_51_3:updateActive(false)
		end
	end

	pcall(function()
		arg_51_0:updateBoardCardsInitialSkills(true)
	end)
end

function var_0_0.updateBoardCardsActive(arg_52_0)
	for iter_52_0, iter_52_1 in pairs(arg_52_0._pBoardCards) do
		iter_52_1:updateBoardActive()
	end
end

function var_0_0.updateFortressActive(arg_53_0, arg_53_1)
	if arg_53_1 then
		if arg_53_0._boardGlow == nil then
			local var_53_0 = lc.createNode()

			lc.addChildToCenter(arg_53_0._avatarFrame, var_53_0, -1)
			arg_53_0._battleUi:createDragonBones("gjxz", cc.p(100, 60), var_53_0, "effect", false, 1)

			arg_53_0._boardGlow = var_53_0

			local var_53_1 = lc.rep(lc.sequence(cc.ScaleTo:create(0.4, 1.03), cc.ScaleTo:create(0.4, 1)))

			var_53_1:setTag(255)
			arg_53_0._avatarFrame:runAction(var_53_1)
		end
	elseif arg_53_0._boardGlow ~= nil then
		arg_53_0._boardGlow:removeFromParent()

		arg_53_0._boardGlow = nil

		arg_53_0._avatarFrame:stopActionByTag(255)
		arg_53_0._avatarFrame:setScale(1)
	end
end

function var_0_0.onChoiceDialogOpened(arg_x_0)
	if arg_x_0._battleUi and type(arg_x_0._battleUi.addPvpRoundSeconds) == "function" then
		arg_x_0._battleUi:addPvpRoundSeconds(10, 270)
	end
	if ClientData and ClientData._currentMatchId then
		local pvpNet = jsbridge and jsbridge.object("jdzcPvp")
		if pvpNet and pvpNet.sendAction then
			pcall(function()
				local jsonMod = require("json")
				local curTimeLeft = nil
				if arg_x_0._battleUi and arg_x_0._battleUi._roundRealStartTime then
					local bUi = arg_x_0._battleUi
					local totalDur = bUi._roundDuration or 90
					curTimeLeft = math.max(0, totalDur - (os.time() - bUi._roundRealStartTime))
				end
				pvpNet:sendAction(ClientData._currentMatchId, jsonMod.encode({ 999998, 0, 0, os.time() }), curTimeLeft)
			end)
		end
	end
end

function var_0_0.updateBoardCardsInitialSkills(arg_54_0, force)
	if not arg_54_0._isController then
		return
	end
	if arg_54_0._player == arg_54_0._player:getActionPlayer() and arg_54_0._battleUi and arg_54_0._battleUi._dropLayer == nil and not arg_54_0._battleUi._isAuto then
		if arg_54_0._battleUi._btnInitiative then
			arg_54_0._battleUi._btnInitiative:setEnabled(#arg_54_0._player:getBattleCardsByCanCastInitiativeSkill("BSDGHL", nil, nil, true) > 0)
		end

		local var_54_0 = #arg_54_0._player:getBattleCardsByCanCastInitiativeSkill("R", nil, nil, true) > 0

		if arg_54_0._battleUi._btnRare then
			arg_54_0._battleUi._btnRare:setEnabled(var_54_0)
		end
		if arg_54_0._battleUi._btnRare2 and arg_54_0._battleUi._btnRare2 ~= arg_54_0._battleUi._btnRare then
			arg_54_0._battleUi._btnRare2:setEnabled(var_54_0)
		end
	else
		if arg_54_0._battleUi and arg_54_0._battleUi._btnInitiative then
			arg_54_0._battleUi._btnInitiative:setEnabled(false)
		end
		if arg_54_0._battleUi and arg_54_0._battleUi._btnRare then
			arg_54_0._battleUi._btnRare:setEnabled(false)
		end
		if arg_54_0._battleUi and arg_54_0._battleUi._btnRare2 and arg_54_0._battleUi._btnRare2 ~= arg_54_0._battleUi._btnRare then
			arg_54_0._battleUi._btnRare2:setEnabled(false)
		end
	end

	if arg_54_0._battleUi and arg_54_0._battleUi._btnInitiative and arg_54_0._battleUi._btnInitiative:isEnabled() then
		if arg_54_0._battleUi._btnInitiative._particle == nil then
			arg_54_0._battleUi._btnInitiative._particle = arg_54_0:efcParticle("zhudong", cc.p(34, 18), true, false, arg_54_0._battleUi._btnInitiative)
		end
	elseif arg_54_0._battleUi and arg_54_0._battleUi._btnInitiative and arg_54_0._battleUi._btnInitiative._particle ~= nil then
		arg_54_0._battleUi._btnInitiative._particle:removeFromParent()

		arg_54_0._battleUi._btnInitiative._particle = nil
	end

	if arg_54_0._battleUi and arg_54_0._battleUi._btnRare and arg_54_0._battleUi._btnRare:isEnabled() then
		if arg_54_0._battleUi._btnRare._particle == nil then
			arg_54_0._battleUi._btnRare._particle = arg_54_0:efcParticle("zhudong", cc.p(34, 18), true, false, arg_54_0._battleUi._btnRare)
		end
	elseif arg_54_0._battleUi and arg_54_0._battleUi._btnRare and arg_54_0._battleUi._btnRare._particle ~= nil then
		arg_54_0._battleUi._btnRare._particle:removeFromParent()

		arg_54_0._battleUi._btnRare._particle = nil
	end

	if arg_54_0._battleUi and arg_54_0._battleUi._btnRare2 and arg_54_0._battleUi._btnRare2 ~= arg_54_0._battleUi._btnRare and arg_54_0._battleUi._btnRare2:isEnabled() then
		if arg_54_0._battleUi._btnRare2._particle == nil then
			arg_54_0._battleUi._btnRare2._particle = arg_54_0:efcParticle("zhudong", cc.p(34, 18), true, false, arg_54_0._battleUi._btnRare2)
		end
	elseif arg_54_0._battleUi and arg_54_0._battleUi._btnRare2 and arg_54_0._battleUi._btnRare2._particle ~= nil then
		arg_54_0._battleUi._btnRare2._particle:removeFromParent()

		arg_54_0._battleUi._btnRare2._particle = nil
	end


	for iter_54_0, iter_54_1 in pairs(arg_54_0._pBoardCards) do
		iter_54_1:updateInitiativeSkills()
	end

	if arg_54_0._pShowCards then
		for iter_show_k, iter_show_v in pairs(arg_54_0._pShowCards) do
			iter_show_v:updateInitiativeSkills()
		end
	end
end

function var_0_0.castInitiativeSkill(arg_55_0, arg_55_1, arg_55_2)
	if arg_55_0._battleUi and type(arg_55_0._battleUi.addPvpRoundSeconds) == "function" then
		arg_55_0._battleUi:addPvpRoundSeconds(8, 150)
	end
	if ClientData and ClientData._currentMatchId then
		local pvpNet = jsbridge and jsbridge.object("jdzcPvp")
		if pvpNet and pvpNet.sendAction then
			pcall(function()
				local jsonMod = require("json")
				local curTimeLeft = nil
				if arg_55_0._battleUi and arg_55_0._battleUi._roundRealStartTime then
					local bUi = arg_55_0._battleUi
					local totalDur = bUi._roundDuration or 90
					curTimeLeft = math.max(0, totalDur - (os.time() - bUi._roundRealStartTime))
				end
				pvpNet:sendAction(ClientData._currentMatchId, jsonMod.encode({ 999998, 0, 0, os.time() }), curTimeLeft)
			end)
		end
	end

	local var_55_0 = arg_55_0:getCardSprite(arg_55_1) or arg_55_0._opponentUi:getCardSprite(arg_55_1)

	if var_55_0 == nil then
		var_55_0 = arg_55_0:createCardSprite(arg_55_1)

		arg_55_0:hideCardSprite(var_55_0)
	end

	if arg_55_2 and (arg_55_2._id == 14794 or arg_55_2._id == 14804 or arg_55_2._id == 14807 or arg_55_2._id == 14809 or arg_55_2._id == 14811 or arg_55_2._id == 14812) then
		local skillIdx = arg_55_1:getSkillIndex(arg_55_2)
		if not skillIdx or skillIdx == 0 then
			skillIdx = arg_55_1:getSkillIndexById(arg_55_2._id)
		end
		if not skillIdx or skillIdx == 0 then
			if arg_55_2._id == 14811 then
				skillIdx = 2
			else
				skillIdx = 1
			end
		end
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = skillIdx * BattleData.ChoiceId.stage_3
		})
	end

	local pOwner = arg_55_1._owner or arg_55_0._player
	local var_55_1, var_55_2, var_55_3 = pOwner:isGraveSkill(arg_55_2, nil, true)
	local var_55_4 = arg_55_1:getSkillIndex(arg_55_2)
	if var_55_4 == 0 and arg_55_2 then
		var_55_4 = arg_55_1:getSkillIndexById(arg_55_2._id)
	end
	if var_55_4 == 0 then
		var_55_4 = 1
	end

	if (arg_55_1:hasSkills({
		7144,
		7373
	}) or arg_55_1._status == BattleData.CardStatus.board and arg_55_1:hasSkills({
		2243,
		2318
	}) or arg_55_1._status == BattleData.CardStatus.hand and arg_55_1:hasSkills({
		2982
	}) or arg_55_1._status == BattleData.CardStatus.grave and arg_55_1:hasSkills({
		2985
	}) or arg_55_2._id == 3705 or arg_55_2._id == 3850 or arg_55_2._id == 2324 or arg_55_2._id == 4978 or arg_55_2._id == 4980 or arg_55_2._id == 5430 or arg_55_2._id == 5431 or arg_55_2._id == 5452 or arg_55_2._id == 5470 or arg_55_2._id == 5485 or arg_55_2._id == 5544 or arg_55_2._id == 5549 or arg_55_2._id == 7673 or arg_55_2._id == 7674 or arg_55_2._id == 7732 or arg_55_2._id == 14734 or arg_55_2._id == 7785 or arg_55_2._id == 7831 or arg_55_2._id == 9796 or arg_55_2._id == 9868 or arg_55_2._id == 13119 or arg_55_2._id == 13259 or arg_55_2._id == 13264 or arg_55_2._id == 13292 or arg_55_2._id == 13348 or arg_55_2._id == 13718 or arg_55_2._id == 13736 or arg_55_2._id == 13850 or arg_55_2._id == 13920 or arg_55_2._id == 13989 or arg_55_2._id == 14390 or arg_55_2._id == 14519 or arg_55_2._id == 14487 or arg_55_2._id == 14541 or arg_55_2._id == 14555 or arg_55_2._id == 14753) then
		arg_55_0:showChoiceMerge(var_55_0, nil, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 7576 or arg_55_2._id == 14644 or B.isSkillCeremony(arg_55_2._id) then
		arg_55_0:showChoiceCeremony(var_55_0, nil, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif (arg_55_1._status == BattleData.CardStatus.rare and not arg_55_1:isXYZ() and not (arg_55_2 and arg_55_2._id == 6753) and (arg_55_1:hasSkills({
		3874,
		3885,
		2375,
		14677,
		13850
	}) or arg_55_1._infoId == 40777 or arg_55_1._infoId == 40778)) or (arg_55_2 and (arg_55_2._id == 14677 or arg_55_2._id == 2375 or arg_55_2._id == 13850)) then
		local var_55_5 = arg_55_1
		local var_55_card = (var_55_0 and var_55_0._card) or arg_55_1
		local var_55_6 = B.sortCardsByBoardPos(arg_55_0._player:getMergeCandidatesByTriggerCard(var_55_5, var_55_card))

		arg_55_0:showChoiceGrave(var_55_0, nil, var_55_6, #Data._rareInfo[var_55_5._infoId]._joinComponent, var_55_4 * BattleData.ChoiceId.stage_3 + 1, var_55_5)
	elseif arg_55_1:hasSkills({
		2437,
		2560,
		3940,
		6349,
		9453,
		9462
	}) then
		arg_55_0:showChoiceSync(var_55_0, nil, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 2611 then
		arg_55_0:showChoiceSync(var_55_0, nil, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_1._status == BattleData.CardStatus.board and arg_55_1:hasSkillFast(2781) then
		arg_55_0:showChoiceSync(var_55_0, nil, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_1._status == BattleData.CardStatus.board and arg_55_1:hasSkillFast(9685) then
		arg_55_0:showChoiceSync(var_55_0, nil, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 9507 or arg_55_2._id == 13007 or arg_55_2._id == 7824 then
		arg_55_0:showChoiceSync(var_55_0, nil, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_1._status == BattleData.CardStatus.rare and (arg_55_2 and (arg_55_2._id == 3851 or B.skillHasMode(arg_55_2, Data.SkillMode.sync))) then
		local var_55_7 = arg_55_1
		local var_55_8 = B.sortCardsByBoardPos(arg_55_0._player:getSyncCandidatesByTriggerCard(var_55_7, var_55_7))

		arg_55_0:showChoiceGrave(var_55_0, nil, var_55_8, #Data._rareInfo[var_55_7._infoId]._joinComponent, var_55_4 * BattleData.ChoiceId.stage_3 + 1, var_55_7)
	elseif arg_55_1._status == BattleData.CardStatus.rare and (arg_55_2 and (arg_55_2._id == 6753 or B.skillHasMode(arg_55_2, Data.SkillMode.xyz))) then
		local var_55_9 = arg_55_1
		local var_55_10 = B.sortCardsByBoardPos(arg_55_0._player:getXYZCandidatesByTriggerCard(var_55_9, var_55_9))
		local joinCompCount = (var_55_9._infoId == 40835 or var_55_9._infoId == 40837) and math.max(3, #var_55_10)
			or ((Data._rareInfo[var_55_9._infoId] and Data._rareInfo[var_55_9._infoId]._joinComponent and #Data._rareInfo[var_55_9._infoId]._joinComponent) or (var_55_9._info and var_55_9._info._joinComponent and #var_55_9._info._joinComponent) or 2)

		arg_55_0:showChoiceGrave(var_55_0, nil, var_55_10, joinCompCount, var_55_4 * BattleData.ChoiceId.stage_3 + 1, var_55_9)
	elseif arg_55_1._status == BattleData.CardStatus.rare and (arg_55_2 and (arg_55_2._id == 9298 or B.skillHasMode(arg_55_2, Data.SkillMode.link))) then
		local var_55_11 = arg_55_1
		local var_55_12

		if arg_55_1._infoId == 40551 or arg_55_1._infoId == 40692 or arg_55_1._infoId == 40713 then
			var_55_12 = B.sortCardsByOwnerAndBoardPos(arg_55_0._player:getLinkCandidatesByTriggerCard(var_55_11, var_55_11), var_55_11._owner._isAttacker)
		else
			var_55_12 = B.sortCardsByBoardPos(arg_55_0._player:getLinkCandidatesByTriggerCard(var_55_11, var_55_11))
		end

		local linkVal = (var_55_11._infoId == 40776 or var_55_11._infoId == 40796 or var_55_11._infoId == 40830 or (B and B.isErza40839Card and B.isErza40839Card(var_55_11))) and 5 or ((var_55_11._infoId == 40731 or var_55_11._infoId == 40805 or var_55_11._infoId == 40810 or var_55_11._infoId == 40824 or (B and B.isNatsu40832Card and B.isNatsu40832Card(var_55_11))) and 4) or (B and ((B.isSelene40831Card and B.isSelene40831Card(var_55_11)) or (B.isMalissLink3 and B.isMalissLink3(var_55_11))) and 3) or (var_55_11._linkCountNode and var_55_11._linkCountNode._subNodes and var_55_11._linkCountNode._subNodes[2] and var_55_11._linkCountNode._subNodes[2]:value()) or (var_55_11:getLink() or 1)
		arg_55_0:showChoiceGrave(var_55_0, nil, var_55_12, linkVal, var_55_4 * BattleData.ChoiceId.stage_3 + 1, var_55_11)
	elseif arg_55_1:hasSkillFast(9431) then
		arg_55_0:showChoiceNumber(var_55_0, nil, 1, math.min(3, #arg_55_0._player._pileCards), var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 20118 or arg_55_2._id == 20119 then
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	elseif arg_55_2._id == 20120 then
		-- TRAP HOLIC (30601): Chon 1 la bai Phep/Bay phe ta de pha huy
		local cands = B.getTrapHolic20120Targets(arg_55_0._player, arg_55_1)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "lab_20120_st")
		else
			return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_55_1,
				_choice = var_55_4 * BattleData.ChoiceId.stage_3
			})
		end
	elseif arg_55_2._id == 9537 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 1, 6, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 9714 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 1, 3, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 7480 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 1, 6, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 8116 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 5, 9, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 13153 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 4, 5, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 13240 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 3, 5, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 13831 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 1, 8, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 13899 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 7, 8, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 13980 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 1, 4, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 14095 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 1, 8, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 14386 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 1, 12, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif arg_55_2._id == 7791 then
		arg_55_0:showChoiceNumber(var_55_0, nil, 4, 5, var_55_4 * BattleData.ChoiceId.stage_3)
	-- Dragon Ball choice dialogs
	elseif arg_55_2._id == 20093 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("P")) do
			if c:isMonster() and (c._info._star or 0) <= 4 and c:isKeyword(306) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and #arg_55_0._player:getBoardCards() < 5 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
		elseif arg_55_2._id == 14825 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCardsByType("G", Data.CardType.monster)) do
			if c:isKeyword(304) or (c._info and c._info._keyword == 304) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and #arg_55_0._player:getBoardCards() < 5 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 14819 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isCategory(17) or (c._info and c._info._category == 17) or c._category == 17) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and #arg_55_0._player:getBoardCards() < 5 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 14831 then
		local opp = arg_55_0._player._opponent
		local cands = opp and opp:getBattleCards("BCSF") or {}
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20111 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCardsByType("H", Data.CardType.monster)) do
			if c:isKeyword(306) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and #arg_55_0._player:getBoardCards() < 5 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20109 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if (c:isMonster() or c:isMonsterRare() or (c._info and c._info._type == Data.CardType.monster)) and c:isKeyword(306) and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		local maxPick = math.min(3, math.min(#cands, 5 - #arg_55_0._player:getBoardCards()))
		if maxPick > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, maxPick, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20113 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if (c:isMagic() or c:isTrap()) and c:isKeyword(306) then
				table.insert(cands, c)
			end
		end
		if #cands >= 2 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 2, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20080 then
		local handCands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCardsByType("H", Data.CardType.monster)) do
			if c:isKeyword(306) then
				table.insert(handCands, c)
			end
		end
		local deckCands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("P")) do
			if c:isKeyword(306) then
				table.insert(deckCands, c)
			end
		end
		if #handCands > 0 and #deckCands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, handCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "discard_hand")
		end
	elseif arg_55_2._id == 20081 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCardsByType("G", Data.CardType.monster)) do
			if c:isKeyword(306) then
				table.insert(cands, c)
			end
		end
		local maxPick = math.min(2, math.min(#cands, 5 - #arg_55_0._player:getBoardCards()))
		if maxPick > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, maxPick, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20089 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCardsByType("G", Data.CardType.monster)) do
			if c:isKeyword(306) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and #arg_55_0._player:getBoardCards() < 5 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20091 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCardsByType("G", Data.CardType.monster)) do
			if c:isKeyword(306) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and #arg_55_0._player:getBoardCards() < 5 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20131 then
		local cands = {}
		local seenInfoIds = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if c:isKeyword(307) or (c._info and c._info._keyword == 307) then
				local cid = c._infoId or (c._info and c._info._id)
				if not seenInfoIds[cid] then
					seenInfoIds[cid] = true
					table.insert(cands, c)
				end
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, math.min(2, #cands), var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20135 then
		-- LABRYNTH COOCLOCK (12371): Hi sinh bản thân, lấy 1 Phép/Bẫy trên tay đối thủ vào tay phe ta
		local cands = {}
		local oppo = arg_55_0._player._opponent
		if oppo then
			for _, hc in ipairs(oppo:getBattleCards("H")) do
				if (hc:isMagic() or hc:isTrap() or hc._type == Data.CardType.magic or hc._type == Data.CardType.trap)
					and not hc:isChangingToStatus({ BattleData.CardStatus.grave, BattleData.CardStatus.leave, BattleData.CardStatus.board, BattleData.CardStatus.hand }) then
					table.insert(cands, hc)
				end
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_55_1,
				_choice = var_55_4 * BattleData.ChoiceId.stage_3
			})
		end
	elseif arg_55_2._id == 20136 then
		-- LABRYNTH COOCLOCK (12371): Hồi bản thân từ mộ về tay
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	elseif arg_55_2._id == 20137 or arg_55_2._id == 20140 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if c ~= arg_55_1 and c:canChangeToGrave() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "lab_discard_hand")
		end
	elseif arg_55_2._id == 20143 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and c:getStar() <= 4 then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20144 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if c:isKeyword(308) or (c._info and c._info._keyword == 308) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20145 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and c:getStar() <= 4 and arg_55_0._player:getEmptyBoardPos(c) ~= nil and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20146 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if c ~= arg_55_1 and c._type == Data.CardType.trap and c:canChangeToGrave() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20147 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("GP")) do
			if (c:isInfoId(12374) or c._infoId == 12374) and arg_55_0._player:getEmptyBoardPos(c) ~= nil and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20148 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if c:canChangeToLeave() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "lab_banish_grave")
		end
	elseif arg_55_2._id == 20154 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if c ~= arg_55_1 and (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and c:getStar() == 8 and arg_55_0._player:getEmptyBoardPos(c) ~= nil and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20195 then
		-- FAREWELCOME (30602): Select 1 Labrynth S/T from deck
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and (c:isMagic() or c:isTrap() or c._type == Data.CardType.magic or c._type == Data.CardType.trap) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20198 then
		-- BARRAGE (30603): Select 1 5 or 7 star Labrynth monster from deck
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToBoardCards(arg_55_0._player:getBattleCards("P"))) do
			if isMonsterCard(c) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and (c:getStar() == 5 or c:getStar() == 7) and arg_55_0._player:getEmptyBoardPos(c) ~= nil and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20199 or arg_55_2._id == 20204 then
		-- BARRAGE (20199) or WELCOME LABRYNTH (20204): direct action
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	elseif arg_55_2._id == 20207 then
		-- BIG WELCOME (30605): Select 1 oppo card on board to return to hand
		local cands = {}
		local oppo = arg_55_0._player._opponent
		if oppo then
			for _, c in ipairs(B.mergeTable({ oppo:getBoardCards(), oppo:getBattleCards("C"), oppo:getBattleCards("S") })) do
				if c:canChangeToHand() then table.insert(cands, c) end
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20208 then
		-- BIG WELCOME (30605): Select 1 Labrynth card from grave to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and c:canChangeToHand() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20211 then
		-- LABRYNTH SET-UP (21172): Select 1 <=4 star Labrynth monster from deck
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if isMonsterCard(c) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and c:getStar() <= 4 then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20212 then
		-- LABRYNTH SET-UP (21172): Select 2 cards from oppo grave to deck
		local cands = {}
		local oppo = arg_55_0._player._opponent
		if oppo then
			for _, c in ipairs(oppo:getBattleCards("G")) do
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, math.min(2, #cands), var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20215 then
		-- LABRYNTH LABYRINTH (21173): Select 1 Labrynth monster from hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if isMonsterCard(c) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and arg_55_0._player:getEmptyBoardPos(c) ~= nil and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20216 then
		-- LABRYNTH LABYRINTH (21173): Select 1 self board card then 1 oppo board card to grave
		local selfCands = B.mergeTable({ arg_55_0._player:getBoardCards(), arg_55_0._player:getBattleCards("C"), arg_55_0._player:getBattleCards("S") })
		local oppoCands = {}
		local oppo = arg_55_0._player._opponent
		if oppo then
			for _, c in ipairs(B.mergeTable({ oppo:getBoardCards(), oppo:getBattleCards("C"), oppo:getBattleCards("S") })) do
				table.insert(oppoCands, c)
			end
		end
		if #selfCands > 0 and #oppoCands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, selfCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "lab_20216_self")
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20217 then
		-- LABRYNTH LABYRINTH (21173): Select 1 Labrynth S/T from grave/leave
		local cands = {}
		for _, c in ipairs(B.mergeTable({ arg_55_0._player:getBattleCards("G"), arg_55_0._player:getBattleCards("L") })) do
			if (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and (c:isMagic() or c:isTrap() or c._type == Data.CardType.magic or c._type == Data.CardType.trap) and c:canChangeToHand() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20218 then
		-- LABRYNTH LABYRINTH (21173): Select 1 non-fusion monster from oppo grave/leave
		local cands = {}
		local oppo = arg_55_0._player._opponent
		if oppo then
			for _, c in ipairs(B.mergeTable({ oppo:getBattleCards("G"), oppo:getBattleCards("L") })) do
				if isMonsterCard(c) and not c:isMerge() and arg_55_0._player:getEmptyBoardPos(c) ~= nil and arg_55_0._player:canSpecialSummon(c) then
					table.insert(cands, c)
				end
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20155 then
		-- ARIAS (12377): Special summon 1 "Labrynth" monster from hand or deck
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if c ~= arg_55_1 and (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and c:canChangeToBoard() and arg_55_0._player:getEmptyBoardPos(c) ~= nil and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		for _, c in ipairs(arg_55_0._player:filterCanChangeToBoardCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and arg_55_0._player:getEmptyBoardPos(c) ~= nil and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		else
			if ToastManager then ToastManager.push("Không có mục tiêu phù hợp") end
			return
		end
	elseif arg_55_2._id == 20156 then
		-- ARIAS (12377): Add 1 Labrynth Spell/Trap from deck to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and (c:isMagic() or c:isTrap() or c._type == Data.CardType.magic or c._type == Data.CardType.trap) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20158 then
		-- ARIAS (12377): Choose 1 card from opponent grave to player grave
		local cands = {}
		for _, c in ipairs(arg_55_0._player._opponent:getBattleCards("G")) do
			table.insert(cands, c)
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20164 then
		-- ARCHFIEND (12378): Add 1 Labrynth Trap from deck to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and (c:isTrap() or c._type == Data.CardType.trap) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20170 then
		-- LADY (12379): Send up to 1 card on opponent board to grave
		local cands = {}
		for _, c in ipairs(arg_55_0._player._opponent:getBattleCards("B")) do
			if c:canChangeToGrave() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20171 then
		-- LADY (12379): Add 1 Trap (excluding Continuous/Eternal) from deck to hand
		local cands = B.getNonEternalDeckTraps(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20173 then
		-- LADY (12379): Randomly banish up to 2 monsters from opponent Extra Deck
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	elseif arg_55_2._id == 20175 then
		-- LADY (12379): Add 1 Labrynth Trap from Grave or Banish to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and (c:isTrap() or c._type == Data.CardType.trap) and c:canChangeToHand() then
				table.insert(cands, c)
			end
		end
		for _, c in ipairs(arg_55_0._player:getBattleCards("L")) do
			if (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and (c:isTrap() or c._type == Data.CardType.trap) and c:canChangeToHand() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20176 then
		-- LOVELY (12380): Banish 1 monster on oppo board + 1 trap in hand -> special summon
		local oppoCands = {}
		for _, c in ipairs(arg_55_0._player._opponent:getBattleCards("B")) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and c:canChangeToLeave() then
				table.insert(oppoCands, c)
			end
		end
		local handTraps = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if c ~= arg_55_1 and (c:isTrap() or c._type == Data.CardType.trap) and c:canChangeToLeave() then
				table.insert(handTraps, c)
			end
		end
		if #oppoCands > 0 and #handTraps > 0 and arg_55_0._player:getEmptyBoardPos(arg_55_1) ~= nil and arg_55_0._player:canSpecialSummon(arg_55_1) then
			return arg_55_0:showChoiceGrave(var_55_0, nil, oppoCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "lab_oppo_monster")
		end
	elseif arg_55_2._id == 20182 then
		-- LOVELY (12380): Add up to 2 Traps from Grave to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if (c:isTrap() or c._type == Data.CardType.trap) and c:canChangeToHand() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, math.min(2, #cands), var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20183 then
		-- LOVELY (12380): Add 1 Spell/Trap from Banish to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("L")) do
			if (c:isMagic() or c:isTrap() or c._type == Data.CardType.magic or c._type == Data.CardType.trap) and c:canChangeToHand() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20184 then
		-- LOVELY (12380): Add 1 Labrynth monster <= 4★ from deck to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and c:getStar() <= 4 then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20189 then
		-- PRINCESS (12381): Add 2 Traps (excluding Continuous/Eternal) from Deck/Grave/Banish to hand
		local cands = B.getNonEternalPoolTraps20189(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, math.min(2, #cands), var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20190 then
		-- PRINCESS (12381): Add 1 Labrynth monster from deck to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20223 then
		-- VIOLET (12382): Add 1 "liqi" Spell/Trap from deck to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isMagic() or c:isTrap() or c._type == Data.CardType.magic or c._type == Data.CardType.trap) and (c:isKeyword(303) or (c._info and c._info._keyword == 303)) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20225 then
		-- VE THAN CHIEN (30606): Add 1 "liqi" monster from deck to hand
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(303) or (c._info and c._info._keyword == 303)) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20193 then
		-- PRINCESS (12381): Oppo draws 1 & gains 2000 LP -> special summon self
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	elseif arg_55_2._id == 20230 then
		-- AIRI - THU NGUYEN VE THAN (12384): Sac 2 "liqi" monsters on board -> special summon self
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBoardCards()) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(303) or (c._info and c._info._keyword == 303)) then
				table.insert(cands, c)
			end
		end
		if #cands >= 2 and arg_55_0._player:canSpecialSummon(arg_55_1) then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 2, var_55_4 * BattleData.ChoiceId.stage_3)
		end
	elseif arg_55_2._id == 20232 then
		-- TEL'ANNAS (12385): Kĩ năng 1: Chọn 1 quái "liqi" <= 6 sao trên tay triệu hồi đặc biệt
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(303) or (c._info and c._info._keyword == 303)) and c:getStar() <= 6 and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and arg_55_0._player:getEmptyBoardPos() ~= nil then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "tel_hand_summon")
		end
	elseif arg_55_2._id == 20233 then
		-- TEL'ANNAS (12385): Kĩ năng 2: Two-stage (Bỏ 1 bài trên tay vào mộ -> lấy 1 quái "liqi" <= 6 sao từ deck lên tay)
		local handCands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if c:canChangeToLeave() then
				table.insert(handCands, c)
			end
		end
		local deckCands = B and B.getTelAnnas20233DeckCands and B.getTelAnnas20233DeckCands(arg_55_0._player) or {}
		if #handCands > 0 and #deckCands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, handCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "tel_discard_hand")
		end
	elseif arg_55_2._id == 20393 then
		local cands = B.getErza20393Targets(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "ft_erza_armor")
		end
	elseif arg_55_2._id == 20394 then
		local handCands = B.getErza20394HandTargets(arg_55_0._player)
		if #handCands > 0 and #B.getErza20394DeckTargets(arg_55_0._player) > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, handCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "ft_erza_hand")
		end
	elseif arg_55_2._id == 20430 then
		local handCands = B.getMinerva20430HandCands(arg_55_0._player)
		if #handCands >= 1 and #B.getMinerva20430YakumaCands(arg_55_0._player) >= 1 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, handCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "ft_minerva_hand")
		end
	elseif arg_55_2._id == 20436 then
		local oppoCands = B.getSorano20436OppoCands(arg_55_0._player, arg_55_1)
		local handCands = B.getSorano20436HandCands(arg_55_0._player, arg_55_1)
		if #oppoCands > 0 and #handCands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, oppoCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "ft_sorano_20436_oppo")
		end
	elseif arg_55_2._id == 20445 then
		local cands = B.getJupiter20445SacCands(arg_55_0._player)
		if #cands > 0 and #B.getJupiter20445DestroyCands(arg_55_0._player) > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "ft_20445_sac")
		end
	elseif arg_55_2._id == 20455 then
		local sacCands = B.getZeref20455SacCands(arg_55_0._player)
		if #sacCands >= 3 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, sacCands, 3, var_55_4 * BattleData.ChoiceId.stage_3, "ft_zeref_20455_sac")
		end
	elseif arg_55_2._id == 20673 then
		local selfCands = B.getFlo40731_20673SelfCands(arg_55_0._player)
		local oppoCands = B.getFlo40731_20673OppoCands(arg_55_0._player)
		if #selfCands >= 2 and #oppoCands >= 2 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, oppoCands, math.min(2, #oppoCands), var_55_4 * BattleData.ChoiceId.stage_3, "flo_40731_oppo")
		end
	elseif arg_55_2._id == 20635 then
		local deckCands = B.getMiraJaneSeilah20635DeckCands(arg_55_0._player)
		local stCands = B.getMiraJaneSeilah20635OppoSTCands(arg_55_0._player)
		if #deckCands > 0 and #stCands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, deckCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "ft_miraj_20635_deck")
		end
	elseif arg_55_2._id == 20396 or arg_55_2._id == 20397 or arg_55_2._id == 20399 or arg_55_2._id == 20412 or arg_55_2._id == 20421 or arg_55_2._id == 20422 or arg_55_2._id == 20424 or arg_55_2._id == 20425 or arg_55_2._id == 20426 or arg_55_2._id == 20435 or arg_55_2._id == 20438 or arg_55_2._id == 20439 or arg_55_2._id == 20442 or arg_55_2._id == 20458 then
		local ftChoiceGetters = {
			[20396] = { fn = B.getLucy20396Targets, tag = "ft_lucy_20396" },
			[20397] = { fn = B.getLucy20397Targets, tag = "ft_lucy_20397" },
			[20399] = { fn = B.getWendy20399Targets, tag = "ft_wendy_20399" },
			[20412] = { fn = B.getFairyTailFieldSearchCands, tag = "ft_hoiquan_20412" },
			[20421] = { fn = B.getTinhLinhBoardCands, tag = "ft_20421_board" },
			[20422] = { fn = B.getFairyTailSpellDeckCands, tag = "ft_20422_spell" },
			[20424] = { fn = B.getZodiacGate20424SacCands, tag = "ft_20424_sac" },
			[20425] = { fn = B.getEmblem30611GraveSummonCands, tag = "ft_20425_gy" },
			[20426] = { fn = B.getEmblem30611BoostTarget1Cands, tag = "ft_20426_t1" },
			[20435] = { fn = B.getHappy20435TrapCands, tag = "ft_happy_20435" },
			[20438] = { fn = B.getSorano20438TargetCands, tag = "ft_sorano_20438" },
			[20439] = { fn = B.getSorano20439DeckCands, tag = "ft_sorano_20439" },
			[20442] = { fn = B.getVirgo20442GraveCands, tag = "ft_virgo_20442" },
			[20458] = { fn = B.getSageIrene20458SacCands, tag = "ft_irene_20458_sac" }
		}
		local entry = ftChoiceGetters[arg_55_2._id]
		local cands = entry and entry.fn and entry.fn(arg_55_0._player, arg_55_1) or {}
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, entry.tag)
		end
	elseif arg_55_2._id == 20472 or arg_55_2._id == 20476 or arg_55_2._id == 20484 or arg_55_2._id == 20485 or arg_55_2._id == 20493 or arg_55_2._id == 20518 or arg_55_2._id == 20545 or arg_55_2._id == 20550 or arg_55_2._id == 20587 or arg_55_2._id == 20590 or arg_55_2._id == 20606 or arg_55_2._id == 20612 or arg_55_2._id == 20615 or arg_55_2._id == 20622 or arg_55_2._id == 20631 or arg_55_2._id == 20632 or arg_55_2._id == 20645 or arg_55_2._id == 20648 or arg_55_2._id == 20651 or arg_55_2._id == 20658 or arg_55_2._id == 20660 or arg_55_2._id == 20668 or arg_55_2._id == 20669 or arg_55_2._id == 20670 or arg_55_2._id == 20671 or arg_55_2._id == 20705 or arg_55_2._id == 20785 or arg_55_2._id == 20791 or arg_55_2._id == 20792 or arg_55_2._id == 20795 or arg_55_2._id == 20796 or arg_55_2._id == 20799 or arg_55_2._id == 20800 or arg_55_2._id == 20803 or arg_55_2._id == 20804 or arg_55_2._id == 20807 or arg_55_2._id == 20808 or arg_55_2._id == 20811 or arg_55_2._id == 20812 or arg_55_2._id == 20815 or arg_55_2._id == 20823 or arg_55_2._id == 20824 or arg_55_2._id == 20826 or arg_55_2._id == 20827 or arg_55_2._id == 20828 or arg_55_2._id == 20831 or arg_55_2._id == 20879 or arg_55_2._id == 20893 or arg_55_2._id == 20923 then
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_choice = var_55_4 * BattleData.ChoiceId.stage_3,
			_card = var_55_0._card
		})
	elseif arg_55_2._id == 20461 or arg_55_2._id == 20463 or arg_55_2._id == 20464 or arg_55_2._id == 20465 or arg_55_2._id == 20466 or arg_55_2._id == 20468 or arg_55_2._id == 20469 or arg_55_2._id == 20470 or arg_55_2._id == 20473 or arg_55_2._id == 20474 or arg_55_2._id == 20475 or arg_55_2._id == 20477 or arg_55_2._id == 20480 or arg_55_2._id == 20482 or arg_55_2._id == 20486 or arg_55_2._id == 20487 or arg_55_2._id == 20489 or arg_55_2._id == 20490 or arg_55_2._id == 20491 or arg_55_2._id == 20494 or arg_55_2._id == 20495 or arg_55_2._id == 20498 or arg_55_2._id == 20499 or arg_55_2._id == 20500 or arg_55_2._id == 20501 or arg_55_2._id == 20502 or arg_55_2._id == 20508 or arg_55_2._id == 20509 or arg_55_2._id == 20512 or arg_55_2._id == 20513 or arg_55_2._id == 20514 or arg_55_2._id == 20515 or arg_55_2._id == 20524 or arg_55_2._id == 20529 or arg_55_2._id == 20530 or arg_55_2._id == 20531 or arg_55_2._id == 20532 or arg_55_2._id == 20533 or arg_55_2._id == 20535 or arg_55_2._id == 20541 or arg_55_2._id == 20543 or arg_55_2._id == 20544 or arg_55_2._id == 20549 or arg_55_2._id == 20551 or arg_55_2._id == 20552 or arg_55_2._id == 20553 or arg_55_2._id == 20556 or arg_55_2._id == 20559 or arg_55_2._id == 20560 or arg_55_2._id == 20562 or arg_55_2._id == 20563 or arg_55_2._id == 20565 or arg_55_2._id == 20566 or arg_55_2._id == 20578 or arg_55_2._id == 20579 or arg_55_2._id == 20588 or arg_55_2._id == 20589 or arg_55_2._id == 20598 or arg_55_2._id == 20599 or arg_55_2._id == 20603 or arg_55_2._id == 20611 or arg_55_2._id == 20614 or arg_55_2._id == 20619 or arg_55_2._id == 20620 or arg_55_2._id == 20625 or arg_55_2._id == 20626 or arg_55_2._id == 20627 or arg_55_2._id == 20628 or arg_55_2._id == 20630 or arg_55_2._id == 20636 or arg_55_2._id == 20637 or arg_55_2._id == 20639 or arg_55_2._id == 20640 or arg_55_2._id == 20642 or arg_55_2._id == 20646 or arg_55_2._id == 20649 or arg_55_2._id == 20650 or arg_55_2._id == 20654 or arg_55_2._id == 20661 or arg_55_2._id == 20675 or arg_55_2._id == 20676 or arg_55_2._id == 20678 or arg_55_2._id == 20679 or arg_55_2._id == 20680 or arg_55_2._id == 20681 or (arg_55_2._id >= 20682 and arg_55_2._id <= 20775) or arg_55_2._id == 20778 or arg_55_2._id == 20779 or arg_55_2._id == 20780 or arg_55_2._id == 20783 or arg_55_2._id == 20784 or arg_55_2._id == 20788 or arg_55_2._id == 20790 or arg_55_2._id == 20794 or arg_55_2._id == 20798 or arg_55_2._id == 20802 or arg_55_2._id == 20806 or arg_55_2._id == 20810 or arg_55_2._id == 20813 or arg_55_2._id == 20816 or arg_55_2._id == 20818 or arg_55_2._id == 20821 or arg_55_2._id == 20822 or arg_55_2._id == 20832 or arg_55_2._id == 20833 or arg_55_2._id == 20835 or arg_55_2._id == 20836 or arg_55_2._id == 20837 or arg_55_2._id == 20838 or arg_55_2._id == 20840 or arg_55_2._id == 20841 or arg_55_2._id == 20849 or arg_55_2._id == 20850 or arg_55_2._id == 20851 or arg_55_2._id == 20854 or (arg_55_2._id >= 20858 and arg_55_2._id <= 20860) or arg_55_2._id == 20862 or (arg_55_2._id >= 20865 and arg_55_2._id <= 20869) or arg_55_2._id == 20874 or arg_55_2._id == 20877 or arg_55_2._id == 20880 or arg_55_2._id == 20881 or (arg_55_2._id >= 20883 and arg_55_2._id <= 20885) or (arg_55_2._id >= 20891 and arg_55_2._id <= 20892) or arg_55_2._id == 20898 or arg_55_2._id == 20904 or arg_55_2._id == 20906 or arg_55_2._id == 20907 or arg_55_2._id == 20909 or arg_55_2._id == 20911 or arg_55_2._id == 20912 or arg_55_2._id == 20913 or arg_55_2._id == 20914 or arg_55_2._id == 20917 or arg_55_2._id == 20918 or arg_55_2._id == 20919 or arg_55_2._id == 20920 or arg_55_2._id == 20922 or arg_55_2._id == 20924 or arg_55_2._id == 20927 or arg_55_2._id == 20928 or arg_55_2._id == 20934 or arg_55_2._id == 20935 or arg_55_2._id == 20939 or arg_55_2._id == 20940 then
		local sangenChoiceGetters = {
			[20461] = { fn = B.getSangenFuro20461Cands, tag = "sangen_20461_deck" },
			[20463] = { fn = B.getSangenFuro20463Cands, tag = "sangen_20463_gy" },
			[20464] = { fn = B.getSangenKaimen20464Cands, tag = "sangen_20464_deck" },
			[20465] = { fn = B.getSangenKaimen20465Cands, tag = "sangen_20465_hand" },
			[20466] = { fn = B.getSangenKaimen20466Cands, tag = "sangen_20466_gy" },
			[20468] = { fn = B.getSangenSummoning20468SearchCands, tag = "sangen_20468_search" },
			[20469] = { fn = B.getSangenSummoning20469Cands, tag = "sangen_20469_hand" },
			[20470] = { fn = B.getSangenSummoning20470OppoFieldCands, tag = "sangen_20470_oppo" },
			[20473] = { fn = B.getSangenKaiho20473Cands, tag = "sangen_20473_gl" },
			[20474] = { fn = B.getSangenKaiho20474Cands, tag = "sangen_20474_hand" },
			[20475] = { fn = B.getSangenKaiho20475Cands, tag = "sangen_20475_gy", maxCount = 2 },
			[20477] = { fn = B.getTenpaiChundra20477Cands, tag = "tenpai_20477_deck" },
			[20480] = { fn = B.getTenpaiFadra20480Cands, tag = "tenpai_20480_gl" },
			[20482] = { fn = B.getTenpaiPaidra20482Cands, tag = "tenpai_20482_deck" },
			[20486] = { fn = B.getTenpaiGenroku20486Cands, tag = "tenpai_20486_deck" },
			[20487] = { fn = B.getTenpaiGenroku20487Cands, tag = "tenpai_20487_oppo" },
			[20489] = { fn = B.getBident20489Cands, tag = "tenpai_20489_gl" },
			[20490] = { fn = B.getBident20490Cands, tag = "tenpai_20490_oppogy" },
			[20491] = { fn = B.getBident20491DestroyCands, tag = "tenpai_20491_oppo", allowEmptyDirect = true },
			[20494] = { fn = B.getTranscendent20494Cands, tag = "tenpai_20494_oppo" },
			[20495] = { fn = B.getTranscendent20495Cands, tag = "tenpai_20495_oppogy", maxCount = 2 },
			[20498] = { fn = B.getTrident20498DeckCands, tag = "tenpai_20498_deck" },
			[20499] = { fn = B.getTrident20499Cands, tag = "tenpai_20499_oppo", maxCount = 2 },
			[20500] = { fn = B.getTuDoNam20500Cands, tag = "tn_20500_sac" },
			[20501] = { fn = B.getTuDoNam20501Cands, tag = "tn_20501_oppo" },
			[20502] = { fn = B.getTuDoNam20502Cands, tag = "tn_20502_gy" },
			[20508] = { fn = B.getThanhThuy20508Cands, tag = "tn_20508_hand" },
			[20509] = { fn = B.getThanhThuy20509Cands, tag = "tn_20509_st", maxCount = 2 },
			[20512] = { fn = B.getSucDia20512Cands, tag = "tn_20512_hand" },
			[20513] = { fn = B.getSucDia20513Cands, tag = "tn_20513_board" },
			[20514] = { fn = B.getSucThon20514Cands, tag = "tn_20514_deck" },
			[20515] = { fn = B.getSucThon20515Cands, tag = "tn_20515_board" },
			[20524] = { fn = B.getLyNguyen20524Cands, tag = "tn_20524_trap" },
			[20529] = { fn = B.getLyNguyen20529Cands, tag = "tn_20529_banish" },
			[20530] = { fn = B.getLyNguyen20530Cands, tag = "tn_20530_traps", maxCount = 2 },
			[20531] = { allowEmptyDirect = true },
			[20532] = { fn = B.getDoKien20532Cands, tag = "tn_20532_oppo" },
			[20533] = { fn = B.getDonThien20533Cands, tag = "tn_20533_gy" },
			[20535] = { fn = B.getVuongLamPT14723OppoCands, tag = "tn_20535_target", allowEmptyDirect = true },
			[20541] = { fn = B.getZeref20541Cands, tag = "ft_zeref_20541_oppo" },
			[20543] = { fn = B.getTrungRongEnder20543Cands, tag = "mc_20543_deck" },
			[20544] = { fn = B.getEnderDragon20544Cands, tag = "mc_20544_oppo", maxCount = 2 },
			[20549] = { fn = B.getWolf20549Cands, tag = "mc_20549_sac" },
			[20551] = { fn = B.getFox20551DiscardCands, tag = "mc_20551_discard" },
			[20552] = { fn = B.getDrowned20552SacCands, tag = "mc_20552_sac" },
			[20553] = { fn = B.getSteveMiner20553Cands, tag = "mc_20553_deck", maxCount = math.min(2, math.max(1, Data.MAX_CARD_COUNT_IN_HAND - #arg_55_0._player._handCards)) },
			[20556] = { fn = B.getArmoredWolf20556Cands, tag = "mc_20556_sac" },
			[20559] = { fn = B.getWither20559Cands, tag = "mc_20559_spell" },
			[20560] = { fn = B.getHusk20560Cands, tag = "mc_20560_deck" },
			[20562] = { fn = B.getTheEnd20562Cands, tag = "mc_20562_deck" },
			[20563] = { fn = B.getMineshaft20563Cands, tag = "mc_20563_deck" },
			[20565] = { fn = B.getMineshaft20565Cands, tag = "mc_20565_deck" },
			[20566] = { fn = B.getCreeperXyz20566Cands, tag = "mc_20566_oppo" },
			[20578] = { fn = B.getDuaHau20578Cands, tag = "pvz_20578_oppo" },
			[20579] = { fn = B.getDuaHau20579HandSunCands, tag = "pvz_20579_sun" },
			[20611] = { fn = B.getDuaHauBang20611Cands, tag = "pvz_20611_oppo" },
			[20614] = { fn = B.getChomper20614Cands, tag = "pvz_20614_oppo" },
			[20588] = { fn = B.getBoomAnhDao20588Cands, tag = "pvz_20588_oppo", maxCount = 2 },
			[20589] = { fn = B.getMamCay20589Cands, tag = "pvz_20589_gy" },
			[20598] = { fn = B.getSanVuon20598Cands, tag = "pvz_20598_deck" },
			[20599] = { fn = B.getSanVuon20599Cands, tag = "pvz_20599_deck" },
			[20603] = { fn = B.getXeng20603BoardCands, tag = "pvz_20603_board" },
			[20619] = { fn = B.getHuongDuong2_20619Cands, tag = "pvz_20619_deck" },
			[20620] = { fn = B.getPtbd20620Cands, tag = "ptbd_20620_deck" },
			[20625] = { fn = B.getWitchHazel20625Cands, tag = "pvz_20625_deck" },
			[20626] = { fn = B.getWitchHazel20626Cands, tag = "pvz_20626_oppo" },
			[20627] = { fn = B.getWitchHazel20627Cands, tag = "pvz_20627_hand" },
			[20628] = { fn = B.getWitchHazel20628Cands, tag = "pvz_20628_board" },
			[20630] = { fn = B.getMiraJaneStrauss20630Cands, tag = "ft_miras_20630_gy" },
			[20636] = { fn = B.getMiraJaneSeilah20636Cands, tag = "ft_miraj_20636_oppo" },
			[20637] = { fn = B.getMiraJaneSeilah20637Cands, tag = "ft_miraj_20637_gy", maxCount = 2 },
			[20639] = { fn = B.getAcnologia20639Cands, tag = "ft_acno_20639_oppo" },
			[20640] = { fn = B.getHikari20640Cands, tag = "ba_hikari_20640_deck", allowEmptyDirect = true },
			[20642] = { fn = B.getBinNguyen20642Cands, tag = "liqi_20642_deck" },
			[20646] = { fn = B.getMomoi20646Cands, tag = "ba_momoi_20646_deck" },
			[20649] = { fn = B.getArona20649Cands, tag = "ba_arona_20649_gy" },
			[20650] = { fn = B.getArona20650Cands, tag = "ba_arona_20650_deck" },
			[20654] = { fn = B.getKanna20654Cands, tag = "ba_kanna_20654_deck" },
			[20661] = { fn = B.getTaThan8Ball20661Cands, tag = "tt8_20661_deck" },
			[20663] = { fn = B.getMirajane40823_20663Cands, tag = "ft_mira_20663_gy" },
			[20675] = { fn = B.getLauriel12394_20675Cands, tag = "liqi_20675_deck", maxCountFn = B.getLauriel12394_20675MaxCount },
			[20676] = { fn = B.getAsuna20676Cands, tag = "sao_20676_deck", maxCount = 2 },
			[20678] = { fn = B.getAsuna20678HandCands, tag = "sao_20678_hand", maxCount = 2 },
			[20679] = { fn = B.getAsuna20679Cands, tag = "sao_20679_oppo" },
			[20680] = { fn = B.getAsuna20680Cands, tag = "sao_20680_gy" },
			[20681] = { fn = B.getAsuna20681Cands, tag = "sao_20681_hand" },
			[20682] = { fn = B.getMje20682Cands, tag = "ft_mje_20682_oppo" },
			[20683] = { fn = B.getMje20683Cands, tag = "ft_mje_20683_oppo" },
			[20686] = { fn = B.getMje20686Cands, tag = "ft_mje_20686_gy", maxCount = 2 },
			[20761] = { fn = function(p, c)
				local cands = B.getMje20761TributeCands and B.getMje20761TributeCands(p) or {}
				if B.isMje20761FreeCond and B.isMje20761FreeCond(p, c) and #cands < 4 then
					return {}
				end
				return cands
			end, tag = "ft_mje_20761_tribute", maxCount = 4, allowEmptyDirect = true },
			[20762] = { allowEmptyDirect = true },
			[20763] = { allowEmptyDirect = true },
			[20767] = { fn = B.getSelene20767Cands, tag = "ft_selene_20767_gl", maxCount = 2 },
			[20778] = { fn = B.getNatsu20778Cands, tag = "ft_natsu_20778_deck" },
			[20779] = { fn = B.getThanhThuy20779Cands, tag = "tn_40810_20779_oppo" },
			[20780] = { fn = B.getHongDiep20780Cands, tag = "tn_40833_20780_deck" },
			[20783] = { fn = B.getLieuMi20783Cands, tag = "tn_12460_20783_deck" },
			[20784] = { fn = B.getLieuMi20784Cands, tag = "tn_12460_20784_hand" },
			[20788] = { fn = B.getHuaLapQuoc20788Cands, tag = "tn_12461_20788_deck" },
			[20790] = { fn = B.getPaleoCanadia20790Cands, tag = "paleo_20790_oppo" },
			[20794] = { fn = B.getPaleoDinomischus20794FieldCands, tag = "paleo_20794_field" },
			[20798] = { fn = B.getPaleoOlenoides20798Cands, tag = "paleo_20798_st" },
			[20802] = { fn = B.getPaleoMarrella20802Cands, tag = "paleo_20802_deck" },
			[20806] = { fn = B.getPaleoLeanchoilia20806Cands, tag = "paleo_20806_leave" },
			[20810] = { fn = B.getPaleoHallucigenia20810Cands, tag = "paleo_20810_oppo" },
			[20813] = { fn = B.getPaleoOpabinia20813Cands, tag = "paleo_20813_deck" },
			[20816] = { fn = B.getPaleoAnomalocaris20816Cands, tag = "paleo_20816_oppo" },
			[20818] = { fn = B.getPaleoCambroraster20818STCands, tag = "paleo_20818_st" },
			[20821] = { fn = B.getPaleoCambroraster20821Cands, tag = "paleo_20821_deck", maxCountFn = function(p) return B.getPaleoCambroraster20821MaxCount(p) end },
			[20822] = { fn = B.getPaleoPikaia20822HandCands, tag = "paleo_20822_hand" },
			[20832] = { fn = B.getPaleoIchthyostega20832Cands, tag = "paleo_20832_deck", maxCount = 2 },
			[20833] = { fn = B.getPaleoIchthyostega20833OppoCands, tag = "paleo_20833_oppo" },
			[20835] = { fn = B.getPaleoEcosystem20835GyCands, tag = "paleo_20835_gy" },
			[20836] = { fn = B.getPaleoEcosystem20836Cands, tag = "paleo_20836_board" },
			[20837] = { fn = B.getPaleoEcosystem20837LeaveCands, tag = "paleo_20837_leave", maxCountFn = function(p) return B.getPaleoEcosystem20837MaxCount(p) end },
			[20838] = { fn = B.getPaleoDunkleosteus20838Cands, tag = "paleo_20838_hand" },
			[20840] = { fn = B.getPaleoDunkleosteus20840Cands, tag = "paleo_20840_oppo" },
			[20841] = { fn = B.getPaleoDunkleosteus20841Cands, tag = "paleo_20841_leave", maxCountFn = function(p) return B.getPaleoDunkleosteus20841MaxCount(p) end },
			[20849] = { fn = B.getLaoDiec20849Cands, tag = "mtk_20849_deck" },
			[20850] = { fn = B.getLaoDiec20850Cands, tag = "mtk_20850_oppo" },
			[20851] = { fn = B.getLaoDiec20851Cands, tag = "mtk_20851_mon" },
			[20854] = { fn = B.getToMacGia20854Cands, tag = "mtk_20854_oppo_st", maxCount = 2 },
			[20858] = { fn = B.getLmuTanNuong20858Cands, tag = "tn_12473_20858_deck" },
			[20859] = { fn = B.getLmuTanNuong20859Cands, tag = "tn_12473_20859_deck" },
			[20860] = { fn = B.getLmuTanNuong20860Cands, tag = "tn_12473_20860_hand" },
			[20862] = { fn = B.getThanhSuong20862Cands, tag = "tn_40840_20862_board" },
			[20865] = { allowEmptyDirect = true },
			[20866] = { fn = B.getHongDiep20866HandCands, tag = "tn_40841_20866_hand" },
			[20867] = { allowEmptyDirect = true },
			[20868] = { allowEmptyDirect = true },
			[20869] = { fn = B.getDieuTichTuyet20869Cands, tag = "tn_12474_20869_deck" },
			[20874] = { fn = B.getVuongLamTanMa20874Cands, tag = "tn_40842_20874_oppo" },
			[20877] = { fn = B.getVuongLamTanMa20877Cands, tag = "tn_40842_20877_oppo" },
			[20879] = { allowEmptyDirect = true },
			[20880] = { fn = B.getBachPham20880Cands, tag = "tn_40843_20880_oppogy" },
			[20881] = { fn = B.getBachPham20881Cands, tag = "tn_40843_20881_oppo" },
			[20883] = { fn = B.getThienVanTu20883Cands, tag = "tn_40844_20883_self_hb" },
			[20884] = { fn = B.getThienVanTu20884Cands, tag = "tn_40844_20884_oppo_st" },
			[20885] = { fn = B.getThienVanTu20885Cands, tag = "tn_40844_20885_oppo" },
			[20891] = { fn = B.getTrickStar20891HandCands, tag = "ts_40845_20891_hand", maxCount = 2 },
			[20892] = { fn = B.getTrickStar20892Cands, tag = "ts_40845_20892_deck" },
			[20893] = { allowEmptyDirect = true },
			[20898] = { fn = B.getTrickStar20898DeckCands, tag = "ts_40846_20898_deck" },
			[20904] = { fn = B.getTrickStar20904Cands, tag = "ts_40847_20904_oppo" },
			[20906] = { fn = B.getTrickStar20906Cands, tag = "ts_40848_20906_gy", maxCount = 3 },
			[20907] = { fn = B.getTrickStar20907Cands, tag = "ts_40848_20907_gy" },
			[20909] = { fn = B.getEsKarmael20909Cands, tag = "es_40849_20909_pgl" },
			[20911] = { fn = B.getEsKarmael20911Cands, tag = "es_40849_20911_gy" },
			[20912] = { fn = B.getEsKarmael20912Cands, tag = "es_40849_20912_hg" },
			[20913] = { fn = B.getEsBetrayal20913DeckCands, tag = "es_21216_20913_deck", maxCount = 2 },
			[20914] = { fn = B.getEsBetrayal20914BoardCands, tag = "es_21216_20914_board" },
			[20917] = { fn = B.getEsStella20917DeckCands, tag = "es_12476_20917_deck" },
			[20918] = { fn = B.getEsStella20918BoardCands, tag = "es_12476_20918_board" },
			[20919] = { fn = B.getTrickStar20919BoardCands, tag = "ts_40850_20919_board" },
			[20920] = { fn = B.getTrickStar20920BoardCands, tag = "ts_40850_20920_board" },
			[20922] = { fn = B.getTrickStar20922OppoCands, tag = "ts_40850_20922_oppo" },
			[20924] = { fn = B.getTrickStar20924GyCands, tag = "ts_40851_20924_gy" },
			[20927] = { fn = B.getTrickStar20927GyCands, tag = "ts_40852_20927_gy" },
			[20928] = { fn = B.getTrickStar20928DeckCands, tag = "ts_40852_20928_deck" },
			[20934] = { fn = B.getEsDanChu20934OppoCands, tag = "es_40853_20934_oppo" },
			[20935] = { fn = B.getEsDanChu20935DeckCands, tag = "es_40853_20935_deck" },
			[20939] = { fn = B.getEsChiChiEmEm20939OppoCands, tag = "es_40854_20939_oppo", maxCount = 2 },
			[20940] = { fn = B.getEsChiChiEmEm20940DeckCands, tag = "es_40854_20940_deck", maxCount = 2 },
			[20946] = { fn = B.getEsChiChiEmEm20946GyCands, tag = "es_40854_20946_gy", maxCount = 5 },
			[20689] = { fn = B.getAdmin20689Cands, tag = "sao_admin_20689_tribute", maxCount = 3 },
			[20691] = { fn = B.getAdmin20691Cands, tag = "sao_admin_20691_oppo" },
			[20694] = { fn = B.getKirito20694Cands, tag = "sao_kirito_20694_deck", maxCount = 2 },
			[20695] = { fn = B.getYui20695Cands, tag = "sao_yui_20695_deck" },
			[20697] = { fn = B.getElucidator20697Cands, tag = "sao_elucidator_20697_gy" },
			[20699] = { fn = B.getDarkRepulser20699Cands, tag = "sao_darkrepulser_20699_oppo" },
			[20706] = { fn = B.getRadiant20706Cands, tag = "sao_radiant_20706_oppo" },
			[20708] = { fn = B.getDormouse20708Cands, tag = "maliss_dormouse_20708_deck" },
			[20711] = { fn = B.getWhiteRabbit20711Cands, tag = "maliss_whiterabbit_20711_deck" },
			[20714] = { fn = B.getChessyCat20714Cands, tag = "maliss_chessycat_20714_hand" },
			[20717] = { fn = B.getMarchHare20717Cands, tag = "maliss_marchhare_20717_hg" },
			[20718] = { fn = B.getMarchHare20718Cands, tag = "maliss_marchhare_20718_leave" },
			[20720] = { fn = B.getRedRansom20720Cands, tag = "maliss_redransom_20720_deck" },
			[20721] = { fn = B.getRedRansom20721Cands, tag = "maliss_redransom_20721_deck" },
			[20722] = { fn = B.getWhiteBinder20722Cands, tag = "maliss_whitebinder_20722_gy", maxCount = 3 },
			[20723] = { fn = B.getWhiteBinder20723Cands, tag = "maliss_whitebinder_20723_pg" },
			[20725] = { fn = B.getHeartsCrypter20725LeaveCands, tag = "maliss_heartscrypter_20725_leave" },
			[20730] = { fn = B.getProMax20730Cands, tag = "maliss_promax_20730_deck" },
			[20771] = { fn = B.getProMax20771Cands, tag = "maliss_promax_20771_gy", maxCountFn = B.getProMax20771MaxCount },
			[20732] = { fn = B.getUnderground20732Cands, tag = "maliss_underground_20732_hpg" },
			[20735] = { fn = B.getMirror20735OppoCands, tag = "maliss_mirror_20735_oppo" },
			[20736] = { fn = B.getMirror20736GyCands, tag = "maliss_mirror_20736_gy" },
			[20737] = { fn = B.getMtp07_20737Cands, tag = "maliss_mtp07_20737_deck" },
			[20738] = { fn = B.getMalissTrapGyBanishCands, tag = "maliss_trap_gy_banish" },
			[20739] = { fn = B.getGwc06_20739Cands, tag = "maliss_gwc06_20739_gl" },
			[20740] = { fn = B.getMalissTrapGyBanishCands, tag = "maliss_trap_gy_banish" },
			[20741] = { fn = B.getTb11_20741Cands, tag = "maliss_tb11_20741_pr" },
			[20742] = { fn = B.getMalissTrapGyBanishCands, tag = "maliss_trap_gy_banish" },
			[20743] = { fn = B.getTb11Promax_20743Cands, tag = "maliss_tb11promax_20743_r" },
			[20744] = { fn = B.getMalissTrapGyBanishCands, tag = "maliss_trap_gy_banish" },
			[20746] = { fn = B.getUnderground20746Cands, tag = "maliss_underground_20746_deck" },
			[20748] = { allowEmptyDirect = true },
			[20749] = { fn = B.getDormouse20749Cands, tag = "maliss_dormouse_20749_hand" },
			[20750] = { allowEmptyDirect = true },
			[20751] = { allowEmptyDirect = true },
			[20752] = { fn = B.getChessyCat20752Cands, tag = "maliss_chessycat_20752_gy" },
			[20753] = { fn = B.getChessyCat20753GyCands, tag = "maliss_chessycat_20753_gy" },
			[20754] = { allowEmptyDirect = true },
			[20755] = { fn = B.getMarchHare20755Cands, tag = "maliss_marchhare_20755_deck" },
			[20756] = { allowEmptyDirect = true },
			[20757] = { fn = B.getGwc06_20757Cands, tag = "maliss_gwc06_20757_leave" }
		}
		local entry = sangenChoiceGetters[arg_55_2._id]
		local cands = entry and entry.fn and entry.fn(arg_55_0._player, arg_55_1) or {}
		if #cands > 0 then
			local maxCnt = entry.maxCountFn and entry.maxCountFn(arg_55_0._player, arg_55_1) or entry.maxCount or 1
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, maxCnt, var_55_4 * BattleData.ChoiceId.stage_3, entry.tag)
		elseif not entry or entry.allowEmptyDirect then
			return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
				_choice = var_55_4 * BattleData.ChoiceId.stage_3,
				_card = arg_55_1
			})
		end
	elseif arg_55_2._id == 20241 then
		-- SUN (21176): 1 luot toi da 5 la, chon 1 quai "pvz" trong Bo bai phe ta them len tay
		if B and B.getSun20241Cands and B.canSun20241Use and B.canSun20241Use(arg_55_0._player, arg_55_1) then
			local cands = B.getSun20241Cands(arg_55_0._player)
			if #cands > 0 then
				return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "pvz_20241_deck")
			end
		end
	elseif arg_55_2._id == 20571 then
		-- DAU 1 (12390 / 20571): Chon 1 quai tren san doi phuong de pha huy
		if B and B.getDau1Board20571Cands then
			local cands = B.getDau1Board20571Cands(arg_55_0._player, arg_55_1)
			if #cands > 0 then
				return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "pvz_20571_oppo")
			end
		end
	elseif arg_55_2._id == 20242 then
		-- CÀ RỐT (21177): Chọn 1 quái "pvz" trong mộ triệu hồi đặc biệt
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(309) or (c._info and c._info._keyword == 309)) and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and arg_55_0._player:getEmptyBoardPos() ~= nil and not arg_55_0._player._isSummonDisabled and not arg_55_0._player._isSpecialSummonDisabled then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "pvz_carot")
		end
	elseif arg_55_2._id == 20250 then
		-- LAURIEL - THU NGUYEN VE THAN (12393): Chon 1 quai "liqi" tu deck vao mo -> trieu hoi dac biet
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("P")) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(303) or (c._info and c._info._keyword == 303)) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 and arg_55_0._player:canSpecialSummon(arg_55_1) and arg_55_0._player:getEmptyBoardPos(arg_55_1) ~= nil then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "lau_send_deck")
		end
	elseif arg_55_2._id == 20252 then
		-- LAURIEL - PHUC MONG PHON HOA (12394): Bo 1 phep/bay "liqi" tu tay vao mo -> pha huy tat ca phep/bay doi phuong
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if (c:isMagic() or c:isTrap() or c._type == Data.CardType.magic or c._type == Data.CardType.trap) and (c:isKeyword(303) or (c._info and c._info._keyword == 303)) and c:canChangeToLeave() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "lau_gr_discard_spell")
		end
	elseif arg_55_2._id == 20255 then
		-- CHIEC BINH MI XI (21179): Loai bo ban than, chon 1 la bai trong mo loai bo phe ta dua ve bo bai
		local cands = arg_55_0._player:getBattleCards("L")
		if #cands > 0 and arg_55_1:canChangeToLeave() then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "cbmx_leave_to_deck")
		end
	elseif arg_55_2._id == 20257 then
		-- SHINOBU (12395): Chon 1 quai tren san doi phuong giam 1000 ATK
		local cands = {}
		local oppo = arg_55_0._player._opponent
		if oppo then
			for _, c in ipairs(oppo:getBoardCards()) do
				if c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare then
					table.insert(cands, c)
				end
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_shinobu_atk")
		end
	elseif arg_55_2._id == 20258 then
		-- SHINOBU (12395): Two-stage GY (1 quai "Demon slayer" Deck -> Mo, roi 1 Phep/Bay "Demon slayer" Deck -> Tay)
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("P")) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare)
				and (c:isKeyword(310) or (c._info and c._info._keyword == 310)) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_shinobu_gy_mon")
		end
	elseif arg_55_2._id == 20259 then
		-- INOSUKE (12396): Chon lay 1 quai thu khac ten "Demon slayer" tu Bo bai len tay
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare)
				and (c:isKeyword(310) or (c._info and c._info._keyword == 310))
				and not c:isSameNameWith(arg_55_1) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_inosuke_search")
		end
	elseif arg_55_2._id == 20260 then
		-- TONG BO SAT QUY DOI (21180): Chon lay 1 quai "Demon slayer" tu Bo bai len tay
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare)
				and (c:isKeyword(310) or (c._info and c._info._keyword == 310)) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_tongbo_search")
		end
	elseif arg_55_2._id == 20262 or arg_55_2._id == 20266 then
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	elseif arg_55_2._id == 20268 then
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBoardCards()) do
			if B.isDemonSlayerMonster(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_hoitho")
		end
	elseif arg_55_2._id == 20270 then
		-- QUA KASUGAI TRUYEN TIN (21181): Chon 2 la "Demon slayer" duoi Mo xao vao Bo bai, sau do rut 1 la
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if c ~= arg_55_1 and B.isDemonSlayerCard(c) then
				table.insert(cands, c)
			end
		end
		if #cands >= 2 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 2, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_qua_gy")
		end
	elseif arg_55_2._id == 20294 then
		-- BINH MINH CUA SAT QUY DOAN (21182): Chon toi da 3 quai "Demon slayer" trong Mo/Mo loai bo dua ve Bo bai, sau do rut 1 la
		local cands = B.getBinhMinhRecycleCandidates(arg_55_0._player)
		if #cands >= 1 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, math.min(3, #cands), var_55_4 * BattleData.ChoiceId.stage_3, "dsl_binhminh_gy")
		end
	elseif arg_55_2._id == 20271 then
		-- NEZUKO KAMADO (12399): Chon 1 quai "Demon slayer" tren tay dua vao mo -> trieu hoi dac biet
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("H")) do
			if c ~= arg_55_1 and B.isDemonSlayerMonster(c) and c:canChangeToGrave() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_nezuko_discard")
		end
	elseif arg_55_2._id == 20272 or arg_55_2._id == 20274 or arg_55_2._id == 20282 or arg_55_2._id == 20284 or arg_55_2._id == 20288 or arg_55_2._id == 20290 or arg_55_2._id == 20331 then
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	elseif arg_55_2._id == 20278 then
		-- TENGEN UZUI (12401): Chon toi da 2 bai tren tay dua vao mo -> pha huy so bai phep tuong ung tren san doi thu
		local handCands = {}
		for _, hc in ipairs(arg_55_0._player:getBattleCards("H")) do
			if hc:canChangeToGrave() then
				table.insert(handCands, hc)
			end
		end
		local oppoSpells = arg_55_0._player._opponent and B.getUzuiOppoSpellCandidates(arg_55_0._player._opponent) or {}
		local maxPick = math.min(2, #handCands, #oppoSpells)
		if maxPick > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, handCands, maxPick, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_uzui_discard")
		end
	elseif arg_55_2._id == 20281 then
		-- KYOJURO RENGOKU (12402): Chon 1 quai "Demon slayer" trong mo phe ta, trieu hoi dac biet len san
		local cands = {}
		for _, gc in ipairs(arg_55_0._player:getBattleCards("G")) do
			if B.isDemonSlayerMonster(gc) and arg_55_0._player:canSpecialSummon(gc) then
				table.insert(cands, gc)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_kyojuro_gy")
		end
	elseif arg_55_2._id == 20286 then
		-- MITSURI KANROJI (12404): Chon 1 quai "Demon slayer" trong mo/tren tay phe ta, trieu hoi dac biet len san trong the thu
		local cands = {}
		for _, c in ipairs(B.mergeTable({ arg_55_0._player:getBattleCards("G"), arg_55_0._player:getBattleCards("H") })) do
			if B.isDemonSlayerMonster(c) and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_mitsuri_gh")
		end
	elseif arg_55_2._id == 20289 then
		-- IGURO OBANAI (12405): Chon 1 quai thu ngua mat doi phuong de pha huy (xuyen 12008), doi phuong chiu 500 thiet hai
		local cands = {}
		local oppo = arg_55_0._player._opponent
		if oppo then
			for _, c in ipairs(oppo:getBoardCards()) do
				if B.isAnyMonster(c) and B.canDestroyMonsterBypass12008(c) then
					table.insert(cands, c)
				end
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_iguro_destroy")
		end
	elseif arg_55_2._id == 20291 then
		-- GYOMEI HIMEJIMA (40784): 1 luot 1 lan, bo 1 la tren tay, chon 1 la tren san doi thu gui xuong Mo (khong tinh la tieu diet)
		local handCands = {}
		for _, hc in ipairs(arg_55_0._player:getBattleCards("H")) do
			if hc:canChangeToGrave() then
				table.insert(handCands, hc)
			end
		end
		local oppoCands = arg_55_0._player._opponent and B.getGyomeiOppoFieldCandidates(arg_55_0._player._opponent) or {}
		if #handCands > 0 and #oppoCands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, handCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "dsl_gyomei_discard")
		end
	elseif arg_55_2._id == 20296 then
		-- MAI HARPIE LADY (12407): Chon 5 quai "harpie" trong mo phe ta de loai bo -> trieu hoi dac biet
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("G")) do
			if B.isHarpieMonster(c) and c:canChangeToLeave() then
				table.insert(cands, c)
			end
		end
		arg_55_1._byMaiHarpieSummon = true
		local canSp = (arg_55_0._player:getEmptyBoardPos(arg_55_1) ~= nil and arg_55_0._player:canSpecialSummon(arg_55_1))
		arg_55_1._byMaiHarpieSummon = nil
		if #cands >= 5 and canSp then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 5, var_55_4 * BattleData.ChoiceId.stage_3, "mai_harpie_banish5")
		end
	elseif arg_55_2._id == 20297 then
		-- MAI HARPIE LADY (12407): Lay 1 la bai phep co tu khoa "harpie" tu bo bai len tay
		local cands = {}
		for _, c in ipairs(arg_55_0._player:filterCanChangeToHandCards(arg_55_0._player:getBattleCards("P"))) do
			if B.isHarpieSpell(c) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "mai_harpie_spell")
		end
	elseif arg_55_2._id == 20298 then
		-- MAI HARPIE LADY (12407): Chon toi da 2 quai co tu khoa "harpie" tu bo bai trieu hoi dac biet len san
		local freeCount = arg_55_0._player:getEmptyBoardPosCount()
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBattleCards("P")) do
			if B.isHarpieMonster(c) and arg_55_0._player:canSpecialSummon(c) then
				table.insert(cands, c)
			end
		end
		local maxPick = math.min(2, freeCount, #cands)
		if maxPick > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, maxPick, var_55_4 * BattleData.ChoiceId.stage_3, "mai_harpie_sp2")
		end
	elseif arg_55_2._id == 20307 then
		-- KOKUSHIBO (40787): Chon toi da 2 la bai tren san doi thu tieu diet (xuyen 12008)
		local cands = B.getKokushiboOppoFieldCandidates(arg_55_0._player._opponent)
		local maxPick = math.min(2, #cands)
		if maxPick > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, maxPick, var_55_4 * BattleData.ChoiceId.stage_3, "koku_20307_targets")
		end
	elseif arg_55_2._id == 20310 then
		-- MUZAN (40788): Chon 1 quai "demon slayer" tren san phe ta nhan 6318 Nhip Dieu Synchro
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBoardCards()) do
			if B.isAlive(c) and B.isDemonSlayerMonster(c) and not c:hasSkillFast(6318) then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "muzan_20310_tuner")
		end
	elseif arg_55_2._id == 20402 then
		local cands = B.getIrene20402Targets(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "ft_irene_20402")
		end
	elseif arg_55_2._id == 20407 then
		local wendyCands = B.getWendy40804WendyCands(arg_55_0._player)
		if #wendyCands > 0 and #B.getWendy40804DragonCands(arg_55_0._player) > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, wendyCands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "ft_wendy40804_w")
		end
	elseif arg_55_2._id == 20311 then
		-- MUZAN (40788): Chon hy sinh 1 quai "demon slayer" tren san phe ta
		local cands = {}
		for _, c in ipairs(arg_55_0._player:getBoardCards()) do
			if c ~= arg_55_1._card and B.isAlive(c) and B.isDemonSlayerMonster(c) and c:canBeSacrificed() and c:canChangeToGrave() then
				table.insert(cands, c)
			end
		end
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "muzan_20311_sac")
		end
	elseif arg_55_2._id == 20317 then
		local cands = B.getShin20317HandMonsters(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "shin_20317_discard")
		end
	elseif arg_55_2._id == 20319 then
		local cands = B.getShin20319ExtraMonsters(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "shin_20319_banish_extra")
		end
	elseif arg_55_2._id == 20321 then
		local cands = B.getOnePiece20321GraveCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20321_gy")
		end
	elseif arg_55_2._id == 20328 then
		local cands = B.getOnePiece20328ExtraCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20328_extra")
		end
	elseif arg_55_2._id == 20332 then
		local cands = B.getOnePiece20332OppoMonsterCands(arg_55_0._player._opponent, arg_55_1)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20332_destroy")
		end
	elseif arg_55_2._id == 20333 then
		local cands = B.getOnePieceByInfoIdDeckCands(arg_55_0._player, 12413)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20333_sabo")
		end
	elseif arg_55_2._id == 20335 then
		local cands = B.getOnePieceByInfoIdDeckCands(arg_55_0._player, 12412)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20335_luffy")
		end
	elseif arg_55_2._id == 20338 then
		local cands = B.getKaidoDestroyOppoMonsterCands(arg_55_0._player._opponent, arg_55_1)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20338_destroy")
		end
	elseif arg_55_2._id == 20339 then
		local cands = B.getOnePieceHandSacrificeCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20339_sac")
		end
	elseif arg_55_2._id == 20341 then
		local cands = B.getKaidoDestroyOppoMonsterCands(arg_55_0._player._opponent, arg_55_1)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20341_destroy")
		end
	elseif arg_55_2._id == 20342 then
		local cands = B.getOnePieceHandSacrificeCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20342_sac")
		end
	elseif arg_55_2._id == 20344 then
		local cands = B.getKaidoDestroyOppoMonsterCands(arg_55_0._player._opponent, arg_55_1)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20344_destroy")
		end
	elseif arg_55_2._id == 20349 then
		local cands = B.getShankNegateOppoMonsterCands(arg_55_0._player._opponent, arg_55_1)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20349_negate")
		end
	elseif arg_55_2._id == 20352 then
		local cands = B.getMakinoSearchMonsterCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20352_mon4")
		end
	elseif arg_55_2._id == 20353 or arg_55_2._id == 20360 then
		local cands = B.getOnePieceSpellSearchCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_onepiece_spell")
		end
	elseif arg_55_2._id == 20355 then
		local cands = B.getTube20355HandDiscardCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20355_discard")
		end
	elseif arg_55_2._id == 20356 then
		local cands = B.getVivreSearchMonsterCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20356_mon_gp")
		end
	elseif arg_55_2._id == 20357 then
		local cands = B.getVivreHandSpecialCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20357_sp_hand")
		end
	elseif arg_55_2._id == 20364 or arg_55_2._id == 20365 or arg_55_2._id == 20366 or arg_55_2._id == 20367 then
		local dbSacParams = {
			[20364] = "db_20364_sac",
			[20365] = "db_20365_sac",
			[20366] = "db_20366_sac",
			[20367] = "db_20367_sac"
		}
		local cands = B.getDragonBallHandSacrificeCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, dbSacParams[arg_55_2._id])
		end
	elseif arg_55_2._id == 20359 or arg_55_2._id == 20361 or arg_55_2._id == 20363 or arg_55_2._id == 20368 or arg_55_2._id == 20372 or arg_55_2._id == 20377 or arg_55_2._id == 20379 or arg_55_2._id == 20383 or arg_55_2._id == 20384 or arg_55_2._id == 20392 or arg_55_2._id == 20395 or arg_55_2._id == 20398 or arg_55_2._id == 20403 or arg_55_2._id == 20409 or arg_55_2._id == 20429 or arg_55_2._id == 20434 or arg_55_2._id == 20453 then
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	elseif arg_55_2._id == 20362 or arg_55_2._id == 20370 then
		local cands = B.getZoro20362HandCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20362_hand_mon")
		end
	elseif arg_55_2._id == 20371 then
		local cands = B.getNami20371HandMagicCands(arg_55_0._player)
		if #cands > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, 1, var_55_4 * BattleData.ChoiceId.stage_3, "op_20371_discard")
		end
	elseif arg_55_2._id == 20373 then
		local cands = B.getLaw20373GraveCands(arg_55_0._player)
		local freeSlots = math.max(0, Data.MAX_CARD_COUNT_ON_BOARD - #arg_55_0._player:getBoardCards())
		local maxPick = math.min(2, freeSlots, #cands)
		if #cands > 0 and maxPick > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, maxPick, var_55_4 * BattleData.ChoiceId.stage_3, "op_20373_gy")
		end
	elseif arg_55_2._id == 20629 then
		local cands = B.getNewgate20629Cands(arg_55_0._player)
		local freeSlots = math.max(0, Data.MAX_CARD_COUNT_ON_BOARD - #arg_55_0._player:getBoardCards())
		local maxPick = math.min(3, freeSlots, #cands)
		if #cands > 0 and maxPick > 0 then
			return arg_55_0:showChoiceGrave(var_55_0, nil, cands, maxPick, var_55_4 * BattleData.ChoiceId.stage_3, "op_20629_ss")
		end
	elseif var_55_1 then
		arg_55_0:showChoiceGrave(var_55_0, nil, var_55_2, var_55_3, var_55_4 * BattleData.ChoiceId.stage_3)
	elseif B.isSkillChoiceSkill(arg_55_2) then
		arg_55_0:showChoiceSkill(var_55_0, nil, nil, var_55_4 * BattleData.ChoiceId.stage_3)
	else
		return arg_55_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_55_1,
			_choice = var_55_4 * BattleData.ChoiceId.stage_3
		})
	end
end

function var_0_0.getMaskCardSprites(arg_56_0)
	local var_56_0 = {}

	for iter_56_0 = 1, Data.MAX_CARD_COUNT_ON_BOARD do
		local var_56_1 = arg_56_0._pBoardCards[iter_56_0]

		if var_56_1 ~= nil and var_56_1._mask then
			table.insert(var_56_0, var_56_1._mask)
		end
	end

	return var_56_0
end

function var_0_0.updateGraveArea(arg_57_0)
	local var_57_0 = #arg_57_0._pGraveCards

	arg_57_0._pGraveLabel:setVisible(var_57_0 > 0)
	arg_57_0._pGraveLabel:setString(var_57_0)

	for iter_57_0 = 1, var_57_0 do
		arg_57_0._pGraveCards[iter_57_0]:setVisible(iter_57_0 == var_57_0)
	end
end

function var_0_0.updateRareArea(arg_58_0)
	if arg_58_0._updatingRareArea then return end
	arg_58_0._updatingRareArea = true

	local var_58_0 = #arg_58_0._pRareCards

	if arg_58_0._pRareLabel then
		arg_58_0._pRareLabel:setVisible(var_58_0 > 0)
		arg_58_0._pRareLabel:setString(var_58_0)
	end

	for iter_58_0 = 1, var_58_0 do
		local spr = arg_58_0._pRareCards[iter_58_0]
		if spr and spr.setVisible then
			spr:setVisible(iter_58_0 == var_58_0)
		end
	end

	arg_58_0._updatingRareArea = nil
end

function var_0_0.createChoiceMaskLayer(arg_59_0, arg_59_1, arg_59_2, arg_59_3, arg_59_4)
	pcall(function() arg_59_0:onChoiceDialogOpened() end)
	local var_59_0 = lc.createMaskLayer(200, lc.Color3B.black, ClientView.SCR_SIZE)

	lc.addChildToPos(arg_59_0._scene, var_59_0, cc.p(0, 0), BattleScene.ZOrder.form)

	var_59_0._pCard = arg_59_1
	var_59_0._pTargetCard = arg_59_2
	var_59_0._skill = arg_59_3
	var_59_0._choiceBase = arg_59_4 or 0

	var_59_0:addTouchEventListener(function(arg_60_0, arg_60_1)
		if arg_60_1 == ccui.TouchEventType.ended then
			arg_60_0:cancelChoice(sender)
		end
	end)

	arg_59_0._battleUi._choiceMaskLayer = var_59_0

	function var_59_0.cancelChoice(arg_61_0)
		local var_61_0 = arg_61_0._pCard
		local var_61_1 = arg_61_0._pTargetCard

		if var_61_0._card._status == BattleData.CardStatus.hand then
			var_61_0:setVisible(true)
			arg_59_0:playAction(var_61_0, var_0_0.Action.replace_hand_card, 0, 1)
		end

		arg_61_0:endChoice()
	end

	function var_59_0.endChoice(arg_62_0)
		arg_59_0._battleUi._choiceMaskLayer = nil

		arg_62_0:removeFromParent()

		if arg_59_0._battleUi then
			arg_59_0._battleUi._isAddingBoardCard = false
			arg_59_0:updateCardsActive()
			arg_59_0:updateBoardCardsInitialSkills(true)
			arg_59_0._battleUi:updateRoundButton()
		end
	end

	if arg_59_1._card._status == BattleData.CardStatus.hand then
		arg_59_1:setVisible(false)
	end

	arg_59_0._choiceBtns = {}

	return var_59_0
end

function var_0_0.showChoiceSummon(arg_63_0, arg_63_1, arg_63_2)
	local var_63_0 = arg_63_1._card
	local var_63_1 = var_63_0._owner
	local var_63_2, var_63_3, var_63_4, var_63_5 = var_63_1:canUseMonsterSpecific(var_63_0)

	if var_63_2 then
		return arg_63_0:showChoiceSkill(arg_63_1, arg_63_2, nil, var_63_4)
	end

	local var_63_6, var_63_7, var_63_8, var_63_9 = var_63_1:canUseMonsterSpecial(var_63_0)

	if not var_63_6 and not var_63_0:hasNoGemSkill() then
		return arg_63_0:showChoiceSacrifice(arg_63_1, arg_63_2, var_63_0:hasSkillFast(3271) and 4 or 1, nil)
	end

	local var_63_10 = arg_63_0:createChoiceMaskLayer(arg_63_1, arg_63_2, var_63_9, 0)

	function var_63_10.cancelChoice(arg_64_0)
		for iter_64_0 = 1, 2 do
			local var_64_0 = arg_63_0._choiceBtns[iter_64_0]
			local var_64_1 = iter_64_0 == 1 and "effect09" or "effect05"
			local var_64_2 = var_64_0._bones
			local var_64_3 = var_64_2:getAnimationDuration(var_64_1)

			var_64_0:runAction(lc.sequence(function()
				var_64_2:gotoAndPlay(var_64_1)
			end, var_64_3, function()
				if iter_64_0 == 1 then
					local var_66_0 = arg_64_0._pCard
					local var_66_1 = arg_64_0._pTargetCard

					var_66_0:setVisible(true)
					arg_63_0:playAction(var_66_0, var_0_0.Action.replace_hand_card, 0, 1)
					arg_64_0:endChoice()
				end
			end))
		end
	end

	local var_63_11 = ClientView.createTTF(Str(STR.CHOICE_TITLE_SPECIAL_SUMMON), ClientView.FontSize.M1)

	var_63_11:runAction(lc.rep(lc.sequence(lc.scaleTo(1.5, 1.05), lc.scaleTo(1.5, 1))))
	lc.addChildToPos(var_63_10, var_63_11, cc.p(lc.w(var_63_10) / 2, 700))

	for iter_63_0 = 1, 2 do
		local var_63_12 = ClientView.createShaderButton(nil, function(arg_67_0)
			arg_63_0:onChoiceSummon(arg_67_0, var_63_10)
		end)

		var_63_12._index = iter_63_0

		var_63_12:setContentSize(200, 200)

		arg_63_0._choiceBtns[#arg_63_0._choiceBtns + 1] = var_63_12

		local var_63_13 = "effect01"
		local var_63_14 = iter_63_0 == 1 and "effect06" or "effect02"
		local var_63_15 = iter_63_0 == 1 and "effect07" or "effect03"

		if iter_63_0 == 2 and var_63_0:hasSkills({
			3572,
			3799,
			3811,
			6302,
			6705
		}) then
			var_63_14, var_63_15 = "effect10", "effect11"
		end

		local var_63_16 = arg_63_0:efcDragonBones2("zhxz", var_63_13, 1, false)

		lc.addChildToCenter(var_63_12, var_63_16)

		var_63_12._bones = var_63_16

		local var_63_17 = var_63_16:getAnimationDuration(var_63_13)
		local var_63_18 = var_63_16:getAnimationDuration(var_63_14)

		var_63_16:runAction(lc.sequence(var_63_17, function()
			var_63_16:gotoAndPlay(var_63_14)
		end, var_63_18, function()
			var_63_16:gotoAndPlay(var_63_15)
		end))
	end

	lc.addNodesToCenter(var_63_10, arg_63_0._choiceBtns, 400)
end

function var_0_0.onChoiceSummon(arg_70_0, arg_70_1, arg_70_2)
	local var_70_0 = arg_70_1._index
	local var_70_1 = arg_70_2._pCard._card

	for iter_70_0 = 1, 2 do
		local var_70_2 = arg_70_0._choiceBtns[iter_70_0]
		local var_70_3 = var_70_2 == arg_70_1 and (iter_70_0 == 1 and "effect08" or "effect04") or iter_70_0 == 1 and "effect09" or "effect05"

		if iter_70_0 == 2 and var_70_1:hasSkills({
			3572,
			3799,
			3811,
			6302
		}) then
			var_70_3 = "effect12"
		end

		local var_70_4 = var_70_2._bones
		local var_70_5 = var_70_4:getAnimationDuration(var_70_3)

		var_70_2:runAction(lc.sequence(function()
			var_70_4:gotoAndPlay(var_70_3)
		end, var_70_5, function()
			if iter_70_0 == 1 then
				local var_72_0 = arg_70_2._pCard
				local var_72_1 = arg_70_2._pTargetCard

				var_72_0:setVisible(true)
				arg_70_2:endChoice()

				if var_70_0 == 1 then
					if not arg_70_0._player:canUseMonsterNormal(var_72_0._card) then
						arg_70_0:sendEvent(var_0_0.EventType.dialog_not_enough_gem)
						arg_70_0:playAction(var_72_0, var_0_0.Action.replace_hand_card, 0, 1)
					else
						if var_72_0._card:hasSkills({
							3537,
							3896
						}) then
							local var_72_2, var_72_3, var_72_4, var_72_5 = var_72_0._card._owner:isGraveSkill(var_72_0._card._skills[1], nil, false)

							if var_72_2 then
								return arg_70_0:showChoiceGrave(var_72_0, var_72_1, var_72_3, var_72_4, var_70_0)
							end
						end

						return arg_70_0:showChoiceSacrifice(var_72_0, var_72_1, var_70_0, nil)
					end
				elseif var_72_0._card:hasSkills({
					3572,
					6302
				}) then
					if not arg_70_0._player:canUseMonsterNormal(var_72_0._card, false, false, -2) then
						arg_70_0:sendEvent(var_0_0.EventType.dialog_not_enough_gem)
						arg_70_0:playAction(var_72_0, var_0_0.Action.replace_hand_card, 0, 1)
					else
						arg_70_0:sendEvent(var_0_0.EventType.send_use_card, {
							_choice = 5,
							_card = var_72_0._card,
							_target = var_72_1 ~= nil and var_72_1._card or nil
						})
					end
				elseif var_72_0._card:hasSkillFast(3799) then
					if not arg_70_0._player:canUseMonsterNormalToOppo(var_72_0._card) then
						arg_70_0:sendEvent(var_0_0.EventType.dialog_not_enough_gem)
						arg_70_0:playAction(var_72_0, var_0_0.Action.replace_hand_card, 0, 1)
					else
						return arg_70_0:showChoiceSacrifice(var_72_0, var_72_1, 4, nil)
					end
				elseif var_72_0._card:hasSkillFast(3811) then
					if not arg_70_0._player:canUseMonsterNormal(var_72_0._card, false, false, -1) then
						arg_70_0:sendEvent(var_0_0.EventType.dialog_not_enough_gem)
						arg_70_0:playAction(var_72_0, var_0_0.Action.replace_hand_card, 0, 1)
					else
						return arg_70_0:showChoiceSacrifice(var_72_0, var_72_1, 5, -1)
					end
				elseif not arg_70_0._player:canUseMonsterSpecial(var_72_0._card) then
					arg_70_0:sendEvent(var_0_0.EventType.dialog_special_summon_invalid)
					arg_70_0:playAction(var_72_0, var_0_0.Action.replace_hand_card, 0, 1)
				elseif var_72_0._card:hasSkillFast(20121) or var_72_0._card:hasSkillFast(20131) or var_72_0._card:hasSkillFast(20222) or var_72_0._card:hasSkillFast(20230)
					or var_72_0._card:hasSkillFast(20135) or var_72_0._card:hasSkillFast(20137) or var_72_0._card:hasSkillFast(20140) or var_72_0._card:hasSkillFast(20143)
					or var_72_0._card:hasSkillFast(20146) or var_72_0._card:hasSkillFast(20149) or var_72_0._card:hasSkillFast(20155) or var_72_0._card:hasSkillFast(20163)
					or var_72_0._card:hasSkillFast(20166) or var_72_0._card:hasSkillFast(20176) or var_72_0._card:hasSkillFast(20185) or var_72_0._card:hasSkillFast(20232)
					or var_72_0._card:hasSkillFast(20233) or var_72_0._card:hasSkillFast(20235) or var_72_0._card:hasSkillFast(20238) or var_72_0._card:hasSkillFast(20239) or var_72_0._card:hasSkillFast(20240)
					or var_72_0._card:hasSkillFast(20241) or var_72_0._card:hasSkillFast(20242) or var_72_0._card:hasSkillFast(20247) or var_72_0._card:hasSkillFast(20250) or var_72_0._card:hasSkillFast(20252) or var_72_0._card:hasSkillFast(20256) or var_72_0._card:hasSkillFast(20257) or var_72_0._card:hasSkillFast(20258) or var_72_0._card:hasSkillFast(20259) or var_72_0._card:hasSkillFast(20260) or var_72_0._card:hasSkillFast(20262) or var_72_0._card:hasSkillFast(20266) or var_72_0._card:hasSkillFast(20270) or var_72_0._card:hasSkillFast(20271) or var_72_0._card:hasSkillFast(20274) or var_72_0._card:hasSkillFast(20282) or var_72_0._card:hasSkillFast(20284) or (var_72_0._card:hasSkillFast(20290) and arg_70_0._player:canUseInitiativeSkill(var_72_0._card, var_72_0._card:getSkillById(20290))) or var_72_0._card:hasSkillFast(20296) or var_72_0._card:hasSkillFast(20331) or var_72_0._card:hasSkillFast(20359) or var_72_0._card:hasSkillFast(20361) or var_72_0._card:hasSkillFast(20372) or (var_72_0._card:hasSkillFast(20379) and arg_70_0._player:canUseInitiativeSkill(var_72_0._card, var_72_0._card:getSkillById(20379))) or (var_72_0._card:hasSkillFast(20384) and arg_70_0._player:canUseInitiativeSkill(var_72_0._card, var_72_0._card:getSkillById(20384))) or var_72_0._card:hasSkillFast(20392) or var_72_0._card:hasSkillFast(20395) or var_72_0._card:hasSkillFast(20398) or var_72_0._card:hasSkillFast(20409) or var_72_0._card:hasSkillFast(20429) or var_72_0._card:hasSkillFast(20434) or var_72_0._card:hasSkillFast(20436) or (var_72_0._card:hasSkillFast(20500) and B and B.canTuDoNam20500Use and B.canTuDoNam20500Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20524) and B and B.canLyNguyen20524Use and B.canLyNguyen20524Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20531) and B and B.canVuongLam20531Use and B.canVuongLam20531Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20535) and B and B.canVuongLamPT20535Use and B.canVuongLamPT20535Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20590) and B and B.canOtCay20590Use and B.canOtCay20590Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20615) and B and B.canChomper20615Use and B.canChomper20615Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20622) and B and B.canArisu20622Use and B.canArisu20622Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20640) and B and B.canHikari20640Use and B.canHikari20640Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20668) and B and B.canChopper20668Use and B.canChopper20668Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20669) and B and B.canTelAnnas20669Use and B.canTelAnnas20669Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20670) and B and B.canDolia20670Use and B.canDolia20670Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20754) and B and B.canMarchHare20754Use and B.canMarchHare20754Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20717) and B and B.canMarchHare20717Use and B.canMarchHare20717Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20748) and B and B.canDormouse20748Use and B.canDormouse20748Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20750) and B and B.canWhiteRabbit20750Use and B.canWhiteRabbit20750Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20752) and B and B.canChessyCat20752Use and B.canChessyCat20752Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20761) and B and B.canMje20761Use and B.canMje20761Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20783) and B and B.canLieuMi20783Use and B.canLieuMi20783Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20788) and B and B.canHuaLapQuoc20788Use and B.canHuaLapQuoc20788Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20848) and B and B.canLaoDiec20848Use and B.canLaoDiec20848Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20858) and B and B.canLmuTanNuong20858Use and B.canLmuTanNuong20858Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20868) and B and B.canDieuTichTuyet20868Use and B.canDieuTichTuyet20868Use(arg_70_0._player, var_72_0._card)) or (var_72_0._card:hasSkillFast(20917) and B and B.canEsStella20917Use and B.canEsStella20917Use(arg_70_0._player, var_72_0._card)) then
					local var_sk_custom = nil
					for _, sid in ipairs({ 20121, 20131, 20222, 20230, 20135, 20137, 20140, 20143, 20146, 20149, 20155, 20163, 20166, 20176, 20185, 20232, 20233, 20235, 20238, 20239, 20240, 20241, 20242, 20247, 20250, 20252, 20256, 20257, 20258, 20259, 20260, 20262, 20266, 20270, 20271, 20274, 20282, 20284, 20290, 20296, 20331, 20359, 20361, 20372, 20379, 20384, 20392, 20395, 20398, 20409, 20429, 20434, 20436, 20500, 20524, 20531, 20535, 20590, 20615, 20622, 20640, 20668, 20669, 20670, 20754, 20717, 20748, 20750, 20752, 20761, 20783, 20788, 20848, 20858, 20868, 20917 }) do
						if var_72_0._card:hasSkillFast(sid) then
							local candSk = var_72_0._card:getSkillById(sid)
							if candSk and B and B.skillHasMode and B.skillHasMode(candSk, Data.SkillMode.initiative_hand) then
								var_sk_custom = candSk
								if arg_70_0._player and arg_70_0._player:canUseInitiativeSkill(var_72_0._card, candSk) then
									break
								end
							end
						end
					end
					if not var_sk_custom then
						for _, sid in ipairs({ 20121, 20131, 20222, 20230, 20135, 20137, 20140, 20143, 20146, 20149, 20155, 20163, 20166, 20176, 20185, 20232, 20233, 20235, 20238, 20239, 20240, 20241, 20242, 20247, 20250, 20252, 20256, 20257, 20258, 20259, 20260, 20262, 20266, 20270, 20271, 20274, 20282, 20284, 20290, 20296, 20331, 20359, 20361, 20372, 20379, 20384, 20392, 20395, 20398, 20409, 20429, 20434, 20436, 20500, 20524, 20531, 20535, 20590, 20615, 20622, 20640, 20668, 20669, 20670, 20754, 20717, 20748, 20750, 20752, 20761, 20783, 20788, 20848, 20858, 20868, 20917 }) do
							if var_72_0._card:hasSkillFast(sid) then
								var_sk_custom = var_72_0._card:getSkillById(sid)
								if var_sk_custom then break end
							end
						end
					end
					var_sk_custom = var_sk_custom or (var_72_0._card._skills and var_72_0._card._skills[1])
					return arg_70_0:castInitiativeSkill(var_72_0._card, var_sk_custom)
				elseif var_72_0._card:hasSkillFast(3896) then
					return arg_70_0:sendEvent(var_0_0.EventType.send_use_card, {
						_card = var_72_0._card,
						_target = var_72_1 ~= nil and var_72_1._card or nil,
						_choice = var_70_0
					})
				else
					local var_72_6 = (var_72_0._card:hasSkills({
						3492,
						3537
					}) or var_72_0._card._infoId == 10084 or var_72_0._card:hasSkillFast(14622)) and 2 or 1
					local var_72_sk = var_72_0._card:getSkillById(14747)
						or var_72_0._card:getSkillById(14731)
						or var_72_0._card:getSkillById(14716)
						or var_72_0._card:getSkillById(14703)
						or var_72_0._card:getSkillById(14698)
						or var_72_0._card:getSkillById(14687)
						or var_72_0._card:getSkillById(14654)
						or var_72_0._card:getSkillById(14618)
						or var_72_0._card:getSkillById(14627)
						or var_72_0._card:getSkillById(14622)
						or var_72_0._card._skills[var_72_6]
					local var_72_7, var_72_8, var_72_9, var_72_10 = var_72_0._card._owner:isGraveSkill(var_72_sk, nil, false)

					if var_72_7 then
						return arg_70_0:showChoiceGrave(var_72_0, var_72_1, var_72_8, var_72_9, var_70_0)
					elseif var_72_0._card:hasSkills({
						3491,
						3651
					}) or var_72_0._card._infoId == 11364 or var_72_0._card:hasSkillFast(14621) or var_72_0._card:hasSkillFast(14618) or var_72_0._card:hasSkillFast(14627) or var_72_0._card:hasSkillFast(14747) or var_72_0._card._infoId == 12333 then
						return arg_70_0:sendEvent(var_0_0.EventType.send_use_card, {
							_card = var_72_0._card,
							_target = var_72_1 ~= nil and var_72_1._card or nil,
							_choice = var_70_0
						})
					else
						return arg_70_0:showChoiceSkill(var_72_0, var_72_1, nil, var_70_0)
					end
				end
			end
		end))
	end
end

function var_0_0.showChoiceMerge(arg_73_0, arg_73_1, arg_73_2, arg_73_3)
	local var_73_0 = arg_73_0:createChoiceMaskLayer(arg_73_1, arg_73_2, arg_73_1._card._skills[1], arg_73_3 or 0)
	local var_73_1 = ClientView.createTTF(Str(STR.CHOICE_TITLE_MERGE), ClientView.FontSize.M1)

	var_73_1:runAction(lc.rep(lc.sequence(lc.scaleTo(1.5, 1.05), lc.scaleTo(1.5, 1))))
	lc.addChildToPos(var_73_0, var_73_1, cc.p(lc.w(var_73_0) / 2, 700))

	local var_73_2 = require("CardInfoPanel")
	local var_73_3 = arg_73_0._player:getValidMergeResultInfoIdsByTriggerCard(arg_73_1._card, (arg_73_1._card._infoId == 30429 or arg_73_1._card._infoId == 21067) and math.floor(arg_73_3 / BattleData.ChoiceId.stage_3) or (arg_73_1._card._infoId == 20991 or arg_73_1._card._infoId == 30113 or arg_73_1._card._infoId == 30442 or arg_73_1._card._infoId == 30467 or arg_73_1._card._infoId == 30469 or arg_73_1._card._infoId == 30510 or arg_73_1._card:isSkillAtIndex(13264, math.floor((arg_73_3 or 0) / BattleData.ChoiceId.stage_3)) or arg_73_1._card:isSkillAtIndex(7732, math.floor((arg_73_3 or 0) / BattleData.ChoiceId.stage_3)) or arg_73_1._card:isSkillAtIndex(14734, math.floor((arg_73_3 or 0) / BattleData.ChoiceId.stage_3)) or arg_73_1._card:isSkillAtIndex(7785, math.floor((arg_73_3 or 0) / BattleData.ChoiceId.stage_3)) or arg_73_1._card:isSkillAtIndex(7831, math.floor((arg_73_3 or 0) / BattleData.ChoiceId.stage_3)) or arg_73_1._card:isSkillAtIndex(14487, math.floor((arg_73_3 or 0) / BattleData.ChoiceId.stage_3)) or arg_73_1._card:isSkillAtIndex(14541, math.floor((arg_73_3 or 0) / BattleData.ChoiceId.stage_3)) or arg_73_1._card:isSkillAtIndex(14753, math.floor((arg_73_3 or 0) / BattleData.ChoiceId.stage_3))) and 2 or nil)

	for iter_73_0 = 1, #var_73_3 do
		local var_73_4 = ccui.Layout:create()

		var_73_4:setAnchorPoint(0.5, 0.5)
		var_73_4:setContentSize(ClientView.CARD_SIZE.width, ClientView.CARD_SIZE.height + 100)

		local var_73_5 = ClientView.createShaderButton(nil, function(arg_74_0)
			var_73_2.create(var_73_3[iter_73_0], 1, var_73_2.OperateType.na):show()
		end)

		var_73_5:setContentSize(ClientView.CARD_SIZE)
		lc.addChildToPos(var_73_4, var_73_5, cc.p(lc.cw(var_73_4), lc.h(var_73_4) - lc.ch(var_73_5)))

		local var_73_6 = B.createCard(var_73_3[iter_73_0], 1)

		var_73_6._originOwner = arg_73_0._player

		local var_73_7 = CardSprite.create(var_73_6, arg_73_0)

		var_73_7:initNormal()
		var_73_7:setRotation3D({
			z = 0,
			x = 0,
			y = 0
		})
		var_73_7._pCardArea:setScale(1)
		var_73_7:setCameraMask(1)
		lc.addChildToCenter(var_73_5, var_73_7)

		local var_73_8 = arg_73_0:efcDragonBones2("xuanzhong", "effect1", 2, false)

		lc.addChildToCenter(var_73_7, var_73_8, -1)

		local var_73_9 = ClientView.createScale9ShaderButton("img_btn_1", function(arg_75_0)
			arg_73_0:onChoiceMerge(arg_75_0, var_73_0)
		end, ClientView.CRECT_BUTTON, 150)

		var_73_9._index = iter_73_0

		var_73_9:addLabel(Str(STR.SELECT))
		lc.addChildToPos(var_73_4, var_73_9, cc.p(lc.cw(var_73_4), lc.ch(var_73_9)))

		arg_73_0._choiceBtns[#arg_73_0._choiceBtns + 1] = var_73_4
	end

	local var_73_10 = 40

	if (ClientView.CARD_SIZE.width + var_73_10) * #arg_73_0._choiceBtns < ClientView.SCR_W then
		lc.addNodesToCenter(var_73_0, arg_73_0._choiceBtns, var_73_10)
	else
		local var_73_11 = lc.List.createH(cc.size(ClientView.SCR_W, ClientView.CARD_SIZE.height + 200), var_73_10, var_73_10)

		var_73_11:setAnchorPoint(cc.p(0.5, 0.5))
		lc.addChildToCenter(var_73_0, var_73_11)
		lc.offset(var_73_11, 0, -30)

		for iter_73_1 = 1, #arg_73_0._choiceBtns do
			var_73_11:pushBackCustomItem(arg_73_0._choiceBtns[iter_73_1])
		end
	end
end

function var_0_0.onChoiceMerge(arg_76_0, arg_76_1, arg_76_2)
	local var_76_0 = arg_76_1._index
	local var_76_1 = arg_76_2._pCard
	local var_76_2 = arg_76_2._pTargetCard
	local var_76_3 = arg_76_2._choiceBase

	var_76_1:setVisible(true)
	arg_76_2:endChoice()

	local var_76_4 = arg_76_0._player:getValidMergeResultInfoIdsByTriggerCard(var_76_1._card, (var_76_1._card._infoId == 30429 or var_76_1._card._infoId == 21067) and math.floor(var_76_3 / BattleData.ChoiceId.stage_3) or (var_76_1._card._infoId == 20991 or var_76_1._card._infoId == 30113 or var_76_1._card._infoId == 30442 or var_76_1._card._infoId == 30467 or var_76_1._card._infoId == 30469 or var_76_1._card._infoId == 30510 or var_76_1._card:isSkillAtIndex(7732, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(14734, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(7785, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(7831, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(14487, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(14541, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(14753, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3))) and 2 or nil)[var_76_0]
	local var_76_5 = arg_76_0._player:getBattleCardsByInfoId("R", var_76_4)[1]
	local var_76_6 = B.sortCardsByBoardPos(arg_76_0._player:getMergeCandidatesByTriggerCard(var_76_5, var_76_1._card, (var_76_1._card._infoId == 30429 or var_76_1._card._infoId == 21067) and math.floor(var_76_3 / BattleData.ChoiceId.stage_3) or (var_76_1._card._infoId == 20991 or var_76_1._card._infoId == 30113 or var_76_1._card._infoId == 30442 or var_76_1._card._infoId == 30467 or var_76_1._card._infoId == 30469 or var_76_1._card._infoId == 30510 or var_76_1._card:isSkillAtIndex(13264, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(7732, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(14734, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(7785, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(7831, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(14487, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(14541, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3)) or var_76_1._card:isSkillAtIndex(14753, math.floor((var_76_3 or 0) / BattleData.ChoiceId.stage_3))) and 2 or nil))

	if var_76_0 >= 10 then
		var_76_0 = var_76_0 * 10
	end

	arg_76_0:showChoiceGrave(var_76_1, var_76_2, var_76_6, #Data._rareInfo[var_76_4]._joinComponent, var_76_0 + var_76_3, var_76_5)
end

function var_0_0.showChoiceCeremony(arg_77_0, arg_77_1, arg_77_2, arg_77_3)
	if arg_77_1._card:hasSkills({
		4199,
		4388,
		4576
	}) and arg_77_3 == 0 then
		return arg_77_0:showChoiceSkill(arg_77_1, arg_77_2, nil, 0)
	end

	local var_77_0 = arg_77_0:createChoiceMaskLayer(arg_77_1, arg_77_2, arg_77_1._card._skills[1], arg_77_3)
	local var_77_1

	if arg_77_1._card._skills[1]._id ~= 4382 then
		var_77_1 = ClientView.createTTF(Str(STR.CHOICE_TITLE_CEREMONY, ClientView.FontSize.M1))
	else
		var_77_1 = ClientView.createTTF(string.format(Str(STR.CHOICE_TITLE_CHOICE), 1), ClientView.FontSize.M1)
	end

	var_77_1:runAction(lc.rep(lc.sequence(lc.scaleTo(1.5, 1.05), lc.scaleTo(1.5, 1))))
	lc.addChildToPos(var_77_0, var_77_1, cc.p(lc.w(var_77_0) / 2, 700))

	local var_77_2 = require("CardInfoPanel")
	local var_77_3 = arg_77_0._player:getValidCeremonyResultCardsByTriggerCard(arg_77_1._card)
	local var_77_4 = math.floor(arg_77_3 / BattleData.ChoiceId.stage_3)

	for iter_77_0 = 1, #var_77_3 do
		if arg_77_0._player:isValidCeremonyResultByTriggerCard(var_77_3[iter_77_0], arg_77_1._card, var_77_4) then
			local var_77_5 = ccui.Layout:create()

			var_77_5:setAnchorPoint(0.5, 0.5)
			var_77_5:setContentSize(ClientView.CARD_SIZE.width, ClientView.CARD_SIZE.height + 140)

			local var_77_6 = ClientView.createShaderButton(nil, function(arg_78_0)
				var_77_2.create(var_77_3[iter_77_0]._infoId, 1, var_77_2.OperateType.na):show()
			end)

			var_77_6:setContentSize(ClientView.CARD_SIZE)
			lc.addChildToPos(var_77_5, var_77_6, cc.p(lc.cw(var_77_5), lc.h(var_77_5) - lc.ch(var_77_6)))

			local var_77_7 = B.createCard(var_77_3[iter_77_0]._infoId, 1)

			var_77_7._originOwner = arg_77_0._player

			local var_77_8 = CardSprite.create(var_77_7, arg_77_0)

			var_77_8:initNormal()
			var_77_8:setRotation3D({
				z = 0,
				x = 0,
				y = 0
			})
			var_77_8._pCardArea:setScale(1)
			var_77_8:setCameraMask(1)
			lc.addChildToCenter(var_77_6, var_77_8)

			local var_77_9 = arg_77_0:efcDragonBones2("xuanzhong", "effect1", 2, false)

			lc.addChildToCenter(var_77_8, var_77_9, -1)

			local var_77_10 = ClientView.createScale9ShaderButton("img_btn_1", function(arg_79_0)
				arg_77_0:onChoiceCeremony(arg_79_0, var_77_0)
			end, ClientView.CRECT_BUTTON, 150)

			var_77_10._index = iter_77_0

			var_77_10:addLabel(Str(STR.SELECT))
			lc.addChildToPos(var_77_5, var_77_10, cc.p(lc.cw(var_77_5), lc.ch(var_77_10)))

			local var_77_11 = Str(var_77_3[iter_77_0]._owner == arg_77_0._player and STR.SELF or STR.OPPONENT) or ""
			local var_77_12 = {
				[BattleData.CardStatus.board] = STR.BATTLE_BOARD,
				[BattleData.CardStatus.hand] = STR.BATTLE_HAND,
				[BattleData.CardStatus.grave] = STR.BATTLE_GRAVE,
				[BattleData.CardStatus.pile] = STR.TROOP,
				[BattleData.CardStatus.cover] = STR.BATTLE_CS,
				[BattleData.CardStatus.show] = STR.BATTLE_CS,
				[BattleData.CardStatus.field] = STR.BATTLE_FIELD,
				[BattleData.CardStatus.leave] = STR.BATTLE_LEAVE,
				[BattleData.CardStatus.rare] = STR.BATTLE_EXCARD_LIST
			}
			local var_77_13 = ClientView.createBMFont(ClientView.BMFont.huali_26, var_77_11 .. (var_77_12[var_77_3[iter_77_0]._status] and Str(var_77_12[var_77_3[iter_77_0]._status]) or ""))

			lc.addChildToPos(var_77_5, var_77_13, cc.p(lc.cw(var_77_5), lc.ch(var_77_10) + 64))

			arg_77_0._choiceBtns[#arg_77_0._choiceBtns + 1] = var_77_5
		end
	end

	if #arg_77_0._choiceBtns == 0 then
		var_77_0:removeFromParent()
		if arg_77_1 and arg_77_1._card and arg_77_1._card._status == BattleData.CardStatus.hand then
			arg_77_0:playAction(arg_77_1, var_0_0.Action.replace_hand_card, 0, 1)
		end
		return
	end

	local var_77_14 = 40

	if (ClientView.CARD_SIZE.width + var_77_14) * #arg_77_0._choiceBtns < ClientView.SCR_W then
		lc.addNodesToCenter(var_77_0, arg_77_0._choiceBtns, var_77_14)
	else
		local var_77_15 = lc.List.createH(cc.size(ClientView.SCR_W, ClientView.CARD_SIZE.height + 200), var_77_14, var_77_14)

		var_77_15:setAnchorPoint(cc.p(0.5, 0.5))
		lc.addChildToCenter(var_77_0, var_77_15)
		lc.offset(var_77_15, 0, -30)

		for iter_77_1 = 1, #arg_77_0._choiceBtns do
			var_77_15:pushBackCustomItem(arg_77_0._choiceBtns[iter_77_1])
		end
	end
end

function var_0_0.onChoiceCeremony(arg_80_0, arg_80_1, arg_80_2)
	local var_80_0 = arg_80_1._index
	local var_80_1 = arg_80_2._pCard
	local var_80_2 = arg_80_2._pTargetCard
	local var_80_3 = arg_80_2._choiceBase
	local var_80_4 = var_80_3 and math.floor(var_80_3 / BattleData.ChoiceId.stage_3) % BattleData.ChoiceId.stage_size_3 or 0

	var_80_1:setVisible(true)
	arg_80_2:endChoice()

	local var_80_5 = arg_80_0._player:getValidCeremonyResultCardsByTriggerCard(var_80_1._card)[var_80_0]
	if (var_80_1._card:isInfoId(21138) or var_80_1._card:hasSkillFast(14644)) and #arg_80_0._player:getBattleCardsByInfoId("B", 12320) > 0 then
		return arg_80_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_80_1._card,
			_target = var_80_2 ~= nil and var_80_2._card or nil,
			_choice = var_80_0 + var_80_3
		})
	end
	local var_80_6

	if var_80_1._card:hasSkillFast(4214) then
		var_80_6 = arg_80_0._player:getCeremonyPileCandidatesByTriggerCard(var_80_5, var_80_1._card)
	elseif var_80_1._card:hasSkillFast(4382) then
		var_80_6 = B.filterInStatusCards(arg_80_0._player:getCeremonyCandidatesByTriggerCard(var_80_5, var_80_1._card), BattleData.CardStatus.board)
	elseif var_80_1._card:hasSkillFast(4504) then
		var_80_6 = arg_80_0._player:get4504CeremonyCandidatesByTriggerCard(var_80_5, var_80_1._card)
	elseif var_80_4 == 2 and var_80_1._card._infoId ~= 21024 then
		if var_80_1._card:hasSkillFast(4199) then
			var_80_6 = arg_80_0._player:getCeremonyGraveCandidatesByTriggerCard(var_80_5, var_80_1._card)
		elseif var_80_1._card:hasSkillFast(4576) then
			var_80_6 = arg_80_0._player:get4576CeremonyCandidatesByTriggerCard(var_80_5, var_80_1._card)
		else
			var_80_6 = arg_80_0._player:get4388CeremonyCandidatesByTriggerCard(var_80_5, var_80_1._card)
		end
	elseif var_80_1._card:hasSkillFast(4585) then
		var_80_6 = arg_80_0._player:get4585CeremonyCandidatesByTriggerCard(var_80_5, var_80_1._card)
	elseif var_80_1._card:hasSkillFast(4597) then
		var_80_6 = arg_80_0._player:get4597CeremonyCandidatesByTriggerCard(var_80_5, var_80_1._card)
	elseif var_80_1._card:hasSkillFast(4648) then
		var_80_6 = arg_80_0._player:get4648CeremonyCandidatesByTriggerCard(var_80_5, var_80_1._card)
	else
		var_80_6 = arg_80_0._player:getCeremonyCandidatesByTriggerCard(var_80_5, var_80_1._card)
	end

	local var_80_7 = {}
	local var_80_8 = {}

	for iter_80_0 = 1, #var_80_6 do
		if var_80_6[iter_80_0]._owner == arg_80_0._player then
			var_80_8[#var_80_8 + 1] = var_80_6[iter_80_0]
		else
			var_80_7[#var_80_7 + 1] = var_80_6[iter_80_0]
		end
	end

	local var_80_9 = B.mergeTable({
		B.sortCardsByBoardPos(var_80_7),
		B.sortCardsByBoardPos(var_80_8)
	})

	arg_80_0:showChoiceGrave(var_80_1, var_80_2, var_80_9, 0, var_80_0 + var_80_3, var_80_5)
end

function var_0_0.showChoiceSync(arg_81_0, arg_81_1, arg_81_2, arg_81_3)
	local var_81_0 = arg_81_0:createChoiceMaskLayer(arg_81_1, arg_81_2, arg_81_1._card._skills[1], arg_81_3 or 0)
	local var_81_1 = ClientView.createTTF(Str(STR.CHOICE_TITLE_SYNC), ClientView.FontSize.M1)

	var_81_1:runAction(lc.rep(lc.sequence(lc.scaleTo(1.5, 1.05), lc.scaleTo(1.5, 1))))
	lc.addChildToPos(var_81_0, var_81_1, cc.p(lc.w(var_81_0) / 2, 700))

	local var_81_2 = require("CardInfoPanel")
	local var_81_3 = arg_81_0._player:getValidSyncResultInfoIdsByTriggerCard(arg_81_1._card)

	for iter_81_0 = 1, #var_81_3 do
		local var_81_4 = ccui.Layout:create()

		var_81_4:setAnchorPoint(0.5, 0.5)
		var_81_4:setContentSize(ClientView.CARD_SIZE.width, ClientView.CARD_SIZE.height + 100)

		local var_81_5 = ClientView.createShaderButton(nil, function(arg_82_0)
			var_81_2.create(var_81_3[iter_81_0], 1, var_81_2.OperateType.na):show()
		end)

		var_81_5:setContentSize(ClientView.CARD_SIZE)
		lc.addChildToPos(var_81_4, var_81_5, cc.p(lc.cw(var_81_4), lc.h(var_81_4) - lc.ch(var_81_5)))

		local var_81_6 = B.createCard(var_81_3[iter_81_0], 1)

		var_81_6._originOwner = arg_81_0._player

		local var_81_7 = CardSprite.create(var_81_6, arg_81_0)

		var_81_7:initNormal()
		var_81_7:setRotation3D({
			z = 0,
			x = 0,
			y = 0
		})
		var_81_7._pCardArea:setScale(1)
		var_81_7:setCameraMask(1)
		lc.addChildToCenter(var_81_5, var_81_7)

		local var_81_8 = arg_81_0:efcDragonBones2("xuanzhong", "effect1", 2, false)

		lc.addChildToCenter(var_81_7, var_81_8, -1)

		local var_81_9 = ClientView.createScale9ShaderButton("img_btn_1", function(arg_83_0)
			arg_81_0:onChoiceSync(arg_83_0, var_81_0)
		end, ClientView.CRECT_BUTTON, 150)

		var_81_9._index = iter_81_0

		var_81_9:addLabel(Str(STR.SELECT))
		lc.addChildToPos(var_81_4, var_81_9, cc.p(lc.cw(var_81_4), lc.ch(var_81_9)))

		arg_81_0._choiceBtns[#arg_81_0._choiceBtns + 1] = var_81_4
	end

	local var_81_10 = 40

	if (ClientView.CARD_SIZE.width + var_81_10) * #arg_81_0._choiceBtns < ClientView.SCR_W then
		lc.addNodesToCenter(var_81_0, arg_81_0._choiceBtns, var_81_10)
	else
		local var_81_11 = lc.List.createH(cc.size(ClientView.SCR_W, ClientView.CARD_SIZE.height + 200), var_81_10, var_81_10)

		var_81_11:setAnchorPoint(cc.p(0.5, 0.5))
		lc.addChildToCenter(var_81_0, var_81_11)
		lc.offset(var_81_11, 0, -30)

		for iter_81_1 = 1, #arg_81_0._choiceBtns do
			var_81_11:pushBackCustomItem(arg_81_0._choiceBtns[iter_81_1])
		end
	end
end

function var_0_0.onChoiceSync(arg_84_0, arg_84_1, arg_84_2)
	local var_84_0 = arg_84_1._index
	local var_84_1 = arg_84_2._pCard
	local var_84_2 = arg_84_2._pTargetCard
	local var_84_3 = arg_84_2._choiceBase

	if not var_84_1._card:hasSkillFast(9507) then
		var_84_1:setVisible(true)
	end

	arg_84_2:endChoice()

	local var_84_4 = arg_84_0._player:getValidSyncResultInfoIdsByTriggerCard(var_84_1._card)[var_84_0]
	local var_84_5 = arg_84_0._player:getBattleCardsByInfoId("R", var_84_4)[1]
	local var_84_6 = B.sortCardsByBoardPos(arg_84_0._player:getSyncCandidatesByTriggerCard(var_84_5, var_84_1._card))

	if var_84_0 >= 10 then
		var_84_0 = var_84_0 * 10
	end

	arg_84_0:showChoiceGrave(var_84_1, var_84_2, var_84_6, #Data._rareInfo[var_84_4]._joinComponent, var_84_0 + var_84_3, var_84_5)
end

function var_0_0.showChoiceGrave(arg_85_0, arg_85_1, arg_85_2, arg_85_3, arg_85_4, arg_85_5, arg_85_6)
	pcall(function() arg_85_0:onChoiceDialogOpened() end)
	arg_85_4 = arg_85_4 or 1
	arg_85_3 = arg_85_3 or {}
	local var_85_0
	local var_85_1
	local var_85_2

	if arg_85_1 and arg_85_1._card and arg_85_1._card:hasSkills({
		4048,
		4171,
		4186,
		4207,
		4290,
		4454,
		4497,
		4521,
		4735,
		4736,
		4740,
		4748,
		4836,
		7144,
		7373,
		7693
	}) or arg_85_1._card._status == BattleData.CardStatus.rare and not arg_85_1._card:isXYZ() and (arg_85_1._card:hasSkills({
		3874,
		3885,
		2375,
		14677,
		13850
	}) or arg_85_1._card._infoId == 40777 or arg_85_1._card._infoId == 40778) or arg_85_1._card._status == BattleData.CardStatus.board and arg_85_1._card:hasSkills({
		2243,
		2318
	}) or arg_85_1._card._status == BattleData.CardStatus.grave and arg_85_1._card:hasSkills({
		2985
	}) or arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkills({
		2982,
		4305,
		4511,
		4514,
		4526,
		4530,
		4861,
		4957,
		4979,
		5244,
		5280,
		5298,
		7544,
		7579,
		7622,
		7631,
		20102,
		20104,
		7731,
		14733,
		14743,
		7753
	}) and (arg_85_5 == nil or (not arg_85_1._card:isSkillAtIndex(7733, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) and not arg_85_1._card:isSkillAtIndex(14735, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)))) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3705, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3850, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2324, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4978, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4980, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5430, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5431, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5452, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5470, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5485, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5544, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5549, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7673, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7674, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7732, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14734, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7785, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7831, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9796, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9868, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13119, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13259, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13264, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13292, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13348, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13718, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13736, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13850, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13920, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13989, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14390, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14487, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14519, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14541, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14555, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14753, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.merge
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_MERGE_COMPONENT), arg_85_4)
	elseif arg_85_1._card._status == BattleData.CardStatus.rare and arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3851, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.sync
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_SYNC_COMPONENT), arg_85_1._card:getStar())
	elseif arg_85_1._card:hasSkills({
		2437,
		2560,
		2781,
		3940,
		6349,
		9453,
		9462
	}) then
		var_85_0 = BattleListDialog.Mode.sync
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_SYNC_COMPONENT), arg_85_6:getStar())
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2611, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.sync
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_SYNC_COMPONENT), arg_85_6:getStar())
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9507, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.sync
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_SYNC_COMPONENT), arg_85_6:getStar())
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9685, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.sync
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_SYNC_COMPONENT), arg_85_6:getStar())
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13007, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.sync
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_SYNC_COMPONENT), arg_85_6:getStar())
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7824, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.sync
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_SYNC_COMPONENT), arg_85_6:getStar())
	elseif arg_85_1._card._status == BattleData.CardStatus.rare and arg_85_1._card:isSkillAtIndex(6753, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.xyz

		local var_85_3 = (arg_85_1._card._info._joinComponent and arg_85_1._card._info._joinComponent[1]) or 8
		local var_85_4 = (arg_85_1._card._info._joinComponent and #arg_85_1._card._info._joinComponent) or 3

		if arg_85_1._card._infoId == 40835 or arg_85_1._card._infoId == 40837 then
			var_85_1 = "Chọn 3 quái thú Cấp 2 trở lên (từ 3 lá)"
		elseif var_85_3 ~= 0 then
			var_85_1 = string.format(Str(STR.CHOICE_TITLE_XYZ_COMPONENT), var_85_4, var_85_3)
		else
			var_85_1 = string.format(Str(STR.CHOICE_TITLE_XYZ_COMPONENT_IGNORE_STAR), var_85_4)
		end
	elseif arg_85_1._card._status == BattleData.CardStatus.rare and (arg_85_1._card:isSkillAtIndex(9298, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20096, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.link
		local descText = Str(arg_85_1._card._info._descSid)
		local matText = string.match(descText, "Nguyên liệu:[^\r\n]+")
		if not matText or matText == "" then
			local lines = string.splitByChar(descText, "\n")
			matText = lines[2] or lines[1] or descText
		end
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_LINK_COMPONENT), arg_85_1._card:getLink(), matText)
	elseif arg_85_1._card._status == BattleData.CardStatus.hand and B.isSkillCeremony(arg_85_1._card._skills[1]._id) then
		var_85_0 = BattleListDialog.Mode.ceremony
		var_85_1 = Str(arg_85_1._card._skills[1]._id ~= 4382 and STR.CHOICE_TITLE_CEREMONY_COMPONENT or STR.CHOICE_TITLE_CHOICE_0)
	elseif arg_85_1._card:hasSkillFast(14716) or arg_85_1._card:isInfoId(21140) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú Thánh Kỵ trong Mộ"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14731, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_1._card:hasSkillFast(14731) and arg_85_1._card._status == BattleData.CardStatus.hand) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá <Vương Lâm> từ Bộ bài lên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14732, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_1._card:hasSkillFast(14732) and arg_85_1._card._status == BattleData.CardStatus.grave) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá <Vương Lâm> từ trên tay để triệu hồi đặc biệt"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14742, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_1._card:hasSkillFast(14742) and arg_85_1._card._status == BattleData.CardStatus.grave) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú [Hiệp sĩ mặt nạ] từ Bộ bài lên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14748, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_1._card:hasSkillFast(14748) and arg_85_1._card._status == BattleData.CardStatus.board) or arg_85_1._card:isInfoId(12334) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép [Hiệp sĩ mặt nạ] từ Bộ bài hoặc Mộ lên tay"
	elseif arg_85_1._card:hasSkillFast(14729) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14729, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú có từ khóa \"Tiên nghịch\" trên sân"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14774, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14774) or arg_85_1._card:isInfoId(40742) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú Dung Hợp Harpie/Amazon từ Bộ bài thêm"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14776, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14776) or arg_85_1._card:isInfoId(40743) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú [Kiếm Phá Hủy] từ Bộ bài để Triệu hồi Đặc biệt"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14779, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14779) or (arg_85_1._card:isInfoId(11961) and arg_85_1._card._status == BattleData.CardStatus.grave) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú [Kiếm Phá Hủy] từ Bộ bài lên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14781, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14781) or (arg_85_1._card:isInfoId(11959) and arg_85_1._card._status == BattleData.CardStatus.grave) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Bẫy [Kiếm Phá Hủy] từ Bộ bài lên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14783, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14783) or (arg_85_1._card:isInfoId(11960) and arg_85_1._card._status == BattleData.CardStatus.grave) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép [Kiếm Phá Hủy] từ Bộ bài lên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14784, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14784) or (arg_85_1._card:isInfoId(40744) and arg_85_1._card._status == BattleData.CardStatus.rare) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái tộc Rồng trên sân đối phương đưa vào Mộ"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20226, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20226) or arg_85_1._card:isInfoId(21174) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn tối đa 2 quái thú 'liqi' trên tay đưa vào Mộ"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20230, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20230) or arg_85_1._card:isInfoId(12384) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 2 quái thú 'liqi' trên sân để hi sinh"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20241, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20241) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú 'pvz' trong Bộ bài để thêm lên tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20571, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái trên sân đối phương để phá hủy"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20242, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20242) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú 'pvz' trong Mộ để Triệu hồi Đặc biệt"
	elseif arg_85_6 == "tel_discard_hand" or arg_85_6 == "tel_stage2" or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20233, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20233) and not arg_85_1._card:hasSkillFast(20232)) then
		var_85_0 = BattleListDialog.Mode.choice
		if arg_85_6 == "tel_discard_hand" then
			var_85_1 = "Chọn 1 lá bài trên tay đưa vào Mộ"
		else
			var_85_1 = "Chọn 1 quái thú 'liqi' 6 sao trở xuống từ Bộ bài lên tay"
		end
	elseif arg_85_6 == "tel_hand_summon" or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20232, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20232)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú 'liqi' 6 sao trở xuống từ trên tay để Triệu hồi Đặc biệt"
	elseif arg_85_6 == "ft_erza_armor" or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20393, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 Giáp <Erza Scarlet> từ Bộ bài thêm để Triệu hồi Đặc biệt"
	elseif arg_85_6 == "ft_erza_hand" or arg_85_6 == "ft_erza_deck" or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20394, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		if arg_85_6 == "ft_erza_hand" then
			var_85_1 = "Chọn 1 quái thú \"Fairy Tail\" trên tay đưa về Bộ bài"
		else
			var_85_1 = "Chọn 1 quái thú \"Fairy Tail\" từ Bộ bài lên tay"
		end
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20407, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20407) then
		var_85_0 = BattleListDialog.Mode.choice
		if arg_85_6 == "ft_wendy40804_w" then
			var_85_1 = "Chọn hy sinh 1 <Wendy Marvell> từ Bộ bài vào Mộ"
		else
			var_85_1 = "Chọn hy sinh 1 quái tộc Rồng từ Bộ bài vào Mộ"
		end
	elseif arg_85_6 == "ft_20421_board" or arg_85_6 == "ft_20421_hand_gy" or arg_85_6 == "ft_20422_spell" or arg_85_6 == "ft_20423_ss" or arg_85_6 == "ft_20424_sac" or arg_85_6 == "ft_20424_deck" or arg_85_6 == "ft_20425_gy" or arg_85_6 == "ft_20426_t1" or arg_85_6 == "ft_20426_t2" or arg_85_6 == "ft_minerva_hand" or arg_85_6 == "ft_minerva_yakuma" or arg_85_6 == "ft_happy_20435" or arg_85_6 == "ft_sorano_20436_oppo" or arg_85_6 == "ft_sorano_20436_hand" or arg_85_6 == "ft_sorano_20438" or arg_85_6 == "ft_sorano_20439" or arg_85_6 == "ft_virgo_20442" or arg_85_6 == "ft_20445_sac" or arg_85_6 == "ft_20445_destroy" or arg_85_6 == "ft_zeref_20455_sac" or arg_85_6 == "ft_irene_20458_sac" or arg_85_6 == "sangen_20461_deck" or arg_85_6 == "sangen_20463_gy" or arg_85_6 == "sangen_20464_deck" or arg_85_6 == "sangen_20465_hand" or arg_85_6 == "sangen_20466_gy" or arg_85_6 == "sangen_20468_search" or arg_85_6 == "sangen_20468_discard" or arg_85_6 == "sangen_20469_hand" or arg_85_6 == "sangen_20470_oppo" or arg_85_6 == "sangen_20473_gl" or arg_85_6 == "sangen_20474_hand" or arg_85_6 == "sangen_20475_gy" or arg_85_6 == "tenpai_20477_deck" or arg_85_6 == "tenpai_20480_gl" or arg_85_6 == "tenpai_20482_deck" or arg_85_6 == "tenpai_20486_deck" or arg_85_6 == "tenpai_20487_oppo" or arg_85_6 == "tenpai_20489_gl" or arg_85_6 == "tenpai_20490_oppogy" or arg_85_6 == "tenpai_20491_oppo" or arg_85_6 == "tenpai_20494_oppo" or arg_85_6 == "tenpai_20495_oppogy" or arg_85_6 == "tenpai_20498_deck" or arg_85_6 == "tenpai_20498_oppo" or arg_85_6 == "tenpai_20499_oppo" or arg_85_6 == "tn_20500_sac" or arg_85_6 == "tn_20501_oppo" or arg_85_6 == "tn_20502_gy" or arg_85_6 == "tn_20508_hand" or arg_85_6 == "tn_20509_st" or arg_85_6 == "tn_20512_hand" or arg_85_6 == "tn_20513_board" or arg_85_6 == "tn_20514_deck" or arg_85_6 == "tn_20515_board" or arg_85_6 == "tn_20524_trap" or arg_85_6 == "tn_20529_banish" or arg_85_6 == "tn_20532_oppo" or arg_85_6 == "tn_20533_gy" or arg_85_6 == "tn_20535_target" or arg_85_6 == "ft_zeref_20541_oppo" or arg_85_6 == "mc_20543_deck" or arg_85_6 == "mc_20544_oppo" or arg_85_6 == "mc_20549_sac" or arg_85_6 == "mc_20551_discard" or arg_85_6 == "mc_20551_spell" or arg_85_6 == "mc_20552_sac" or arg_85_6 == "mc_20553_deck" or arg_85_6 == "mc_20556_sac" or arg_85_6 == "mc_20559_spell" or arg_85_6 == "mc_20560_deck" or arg_85_6 == "mc_20562_deck" or arg_85_6 == "mc_20563_deck" or arg_85_6 == "mc_20565_deck" or arg_85_6 == "mc_20566_oppo" or arg_85_6 == "pvz_20578_oppo" or arg_85_6 == "pvz_20579_sun" or arg_85_6 == "pvz_20588_oppo" or arg_85_6 == "pvz_20589_gy" or arg_85_6 == "pvz_20598_deck" or arg_85_6 == "pvz_20599_deck" or arg_85_6 == "pvz_20603_board" or arg_85_6 == "pvz_20611_oppo" or arg_85_6 == "pvz_20614_oppo" or arg_85_6 == "pvz_20619_deck" or arg_85_6 == "ptbd_20620_deck" or arg_85_6 == "pvz_20625_deck" or arg_85_6 == "pvz_20626_oppo" or arg_85_6 == "pvz_20627_hand" or arg_85_6 == "pvz_20628_board" or arg_85_6 == "op_20629_ss" or arg_85_6 == "ft_miras_20630_gy" or arg_85_6 == "ft_miraj_20635_deck" or arg_85_6 == "ft_miraj_20635_st" or arg_85_6 == "ft_miraj_20636_oppo" or arg_85_6 == "ft_miraj_20637_gy" or arg_85_6 == "ft_acno_20639_oppo" or arg_85_6 == "liqi_20642_deck" or arg_85_6 == "ba_hikari_20640_deck" or arg_85_6 == "ba_momoi_20646_deck" or arg_85_6 == "ba_arona_20649_gy" or arg_85_6 == "ba_arona_20650_deck" or arg_85_6 == "ba_kanna_20654_deck" or arg_85_6 == "flo_40731_oppo" or arg_85_6 == "flo_40731_self" or arg_85_6 == "liqi_20675_deck" or arg_85_6 == "maliss_dormouse_20708_deck" or arg_85_6 == "maliss_whiterabbit_20711_deck" or arg_85_6 == "maliss_chessycat_20714_hand" or arg_85_6 == "maliss_marchhare_20717_hg" or arg_85_6 == "maliss_marchhare_20718_leave" or arg_85_6 == "maliss_redransom_20720_deck" or arg_85_6 == "maliss_redransom_20721_deck" or arg_85_6 == "maliss_whitebinder_20722_gy" or arg_85_6 == "maliss_whitebinder_20723_pg" or arg_85_6 == "maliss_heartscrypter_20725_leave" or arg_85_6 == "maliss_heartscrypter_20725_oppo" or arg_85_6 == "maliss_promax_20730_deck" or arg_85_6 == "maliss_underground_20732_hpg" or arg_85_6 == "maliss_mirror_20735_oppo" or arg_85_6 == "maliss_mirror_20735_hb" or arg_85_6 == "maliss_mirror_20736_gy" or arg_85_6 == "maliss_mirror_20736_deck" or arg_85_6 == "maliss_mtp07_20737_deck" or arg_85_6 == "maliss_gwc06_20739_gl" or arg_85_6 == "maliss_tb11_20741_pr" or arg_85_6 == "maliss_tb11promax_20743_r" or arg_85_6 == "maliss_trap_gy_banish" or arg_85_6 == "maliss_underground_20746_deck" or arg_85_6 == "maliss_dormouse_20749_hand" or arg_85_6 == "maliss_chessycat_20752_gy" or arg_85_6 == "maliss_chessycat_20753_gy" or arg_85_6 == "maliss_chessycat_20753_deck" or arg_85_6 == "maliss_marchhare_20755_deck" or arg_85_6 == "maliss_gwc06_20757_leave" or arg_85_6 == "ft_mje_20682_oppo" or arg_85_6 == "ft_mje_20683_oppo" or arg_85_6 == "ft_mje_20686_gy" or arg_85_6 == "ft_mje_20761_tribute" or arg_85_6 == "sao_yui_20695_deck" or arg_85_6 == "sao_radiant_20706_oppo" or arg_85_6 == "ft_natsu_20778_deck" or arg_85_6 == "tn_40810_20779_oppo" or arg_85_6 == "tn_40833_20780_deck" or arg_85_6 == "tn_12460_20783_deck" or arg_85_6 == "tn_12460_20784_hand" or arg_85_6 == "tn_12461_20788_deck" or arg_85_6 == "paleo_20790_oppo" or arg_85_6 == "paleo_20794_field" or arg_85_6 == "paleo_20794_hand" or arg_85_6 == "paleo_20798_st" or arg_85_6 == "paleo_20802_deck" or arg_85_6 == "paleo_20806_leave" or arg_85_6 == "paleo_20810_oppo" or arg_85_6 == "paleo_20813_deck" or arg_85_6 == "paleo_20816_oppo" or arg_85_6 == "paleo_20818_st" or arg_85_6 == "paleo_20818_deck" or arg_85_6 == "paleo_20821_deck" or arg_85_6 == "paleo_20822_hand" or arg_85_6 == "paleo_20832_deck" or arg_85_6 == "paleo_20833_oppo" or arg_85_6 == "paleo_20833_deck" or arg_85_6 == "paleo_20835_gy" or arg_85_6 == "paleo_20835_hand" or arg_85_6 == "paleo_20836_board" or arg_85_6 == "paleo_20837_leave" or arg_85_6 == "paleo_20838_hand" or arg_85_6 == "paleo_20840_oppo" or arg_85_6 == "paleo_20841_leave" or arg_85_6 == "mtk_20849_deck" or arg_85_6 == "mtk_20850_oppo" or arg_85_6 == "mtk_20851_mon" or arg_85_6 == "mtk_20854_oppo_st" or arg_85_6 == "tn_40840_20862_board" or arg_85_6 == "tn_40841_20866_hand" or arg_85_6 == "tn_40841_20866_deck" or arg_85_6 == "tn_12474_20869_deck" or arg_85_6 == "tn_40842_20874_oppo" or arg_85_6 == "tn_40842_20877_oppo" or arg_85_6 == "tn_40843_20880_oppogy" or arg_85_6 == "tn_40843_20881_oppo" or arg_85_6 == "tn_40844_20883_self_hb" or arg_85_6 == "tn_40844_20884_oppo_st" or arg_85_6 == "tn_40844_20885_oppo" or arg_85_6 == "ts_40845_20891_hand" or arg_85_6 == "ts_40845_20891_deck" or arg_85_6 == "ts_40845_20892_deck" or arg_85_6 == "ts_40846_20898_deck" or arg_85_6 == "ts_40847_20904_oppo" or arg_85_6 == "ts_40848_20906_gy" or arg_85_6 == "ts_40848_20907_gy" or arg_85_6 == "ts_40850_20919_board" or arg_85_6 == "ts_40850_20920_board" or arg_85_6 == "ts_40850_20922_oppo" or arg_85_6 == "ts_40851_20924_gy" or arg_85_6 == "ts_40851_20924_deck" or arg_85_6 == "ts_40852_20927_gy" or arg_85_6 == "ts_40852_20928_deck" or arg_85_6 == "es_40853_20934_oppo" or arg_85_6 == "es_40853_20935_deck" or arg_85_6 == "es_40854_20939_oppo" or arg_85_6 == "es_40854_20940_deck" or arg_85_6 == "es_40854_20946_gy" then
		local ftParamPrompts = {
			flo_40731_oppo = "Chọn tối đa 2 quái thú trên sân đối phương để đưa vào Mộ",
			flo_40731_self = "Chọn 2 quái thú có từ khóa \"liqi\" trên sân phe ta để đưa vào Mộ và Triệu hồi Đặc biệt",
			liqi_20675_deck = "Chọn lấy tối đa 1 lá Phép và 1 lá Bẫy có từ khóa \"liqi\" từ Bộ bài lên tay",
			lab_20216_self = "Chọn 1 lá bài trên sân phe ta để đưa vào Mộ",
			lab_20216_oppo = "Chọn 1 lá bài trên sân đối phương để đưa vào Mộ (bỏ qua Tường Chắn Phép)",
			ft_20421_board = "Chọn 1 quái thú \"Fairy Tail\" trên sân phe ta để trả về tay",
			ft_20421_hand_gy = "Chọn 1 quái thú \"Fairy Tail\" khác tên từ trên tay hoặc Mộ để Triệu hồi Đặc biệt",
			ft_20422_spell = "Chọn 1 lá Phép \"Fairy Tail\" từ Bộ bài lên tay",
			ft_20423_ss = "Chọn 1 quái thú Thiên Sứ \"Fairy Tail\" từ Bộ bài/Mộ/tay để Triệu hồi Đặc biệt",
			ft_20424_sac = "Chọn 1 quái thú Thiên Sứ \"Fairy Tail\" trên sân để hi sinh",
			ft_20424_deck = "Chọn 1 quái thú \"Fairy Tail\" khác tộc Thiên Sứ (từ 7 sao trở lên) trong Bộ bài để Triệu hồi Đặc biệt",
			ft_20425_gy = "Chọn 1 quái thú \"Fairy Tail\" trong Mộ để Triệu hồi Đặc biệt ở thế Thủ",
			ft_20426_t1 = "Chọn 1 quái thú \"Fairy Tail\" bạn điều khiển để tăng ATK",
			ft_20426_t2 = "Chọn 1 quái thú \"Fairy Tail\" khác trên sân để cộng ATK gốc (quái này không thể tấn công lượt này)",
			ft_minerva_hand = "Chọn hy sinh 1 lá bài trên tay để tìm <Thập bát chiến thần - Yakuma> rồi rút 1 lá",
			ft_minerva_yakuma = "Chọn 1 lá <Thập bát chiến thần - Yakuma> từ Bộ bài hoặc Mộ bài lên tay",
			ft_happy_20435 = "Chọn 1 lá Bẫy \"Fairy Tail\" từ Bộ bài lên tay",
			ft_sorano_20436_oppo = "Chọn 1 quái thú trên sân đối phương để đưa vào Mộ loại bỏ",
			ft_sorano_20436_hand = "Chọn 1 lá bài khác trên tay phe ta để đưa vào Mộ loại bỏ",
			ft_sorano_20438 = "Chọn 1 quái thú trên sân đối phương để giảm một nửa ATK",
			ft_sorano_20439 = "Chọn 1 quái thú Thiên Sứ \"Fairy Tail\" từ Bộ bài lên tay",
			ft_virgo_20442 = "Chọn 1 bài Phép hoặc Bẫy \"Fairy Tail\" từ Mộ phe ta về tay",
			ft_20445_sac = "Chọn hy sinh 1 quái thú \"Fairy Tail\" trên sân phe ta",
			ft_20445_destroy = "Chọn phá hủy 1 quái thú trên sân đối phương",
			ft_zeref_20455_sac = "Chọn hy sinh 3 quái thú \"Fairy Tail\" trên sân phe ta để triệu hồi",
			ft_zeref_20541_oppo = "Chọn 1 quái thú trên sân đối phương đưa vào Mộ (xuyên Tường Chắn Quái)",
			ft_irene_20458_sac = "Chọn hy sinh 1 quái thú \"Fairy Tail\" trên sân phe ta để cộng Công",
			sangen_20461_deck = "Chọn 1 lá Phép/Bẫy \"Sangen\" từ Bộ bài lên tay",
			sangen_20463_gy = "Chọn 1 lá Phép/Bẫy \"Sangen\" trong Mộ về Bộ bài",
			sangen_20464_deck = "Chọn 1 quái thú Rồng hệ Lửa cấp 4 trở xuống từ Bộ bài lên tay",
			sangen_20465_hand = "Chọn 1 quái thú Rồng hệ Lửa trên tay để Triệu hồi Đặc biệt",
			sangen_20466_gy = "Chọn 1 quái thú Rồng hệ Lửa trong Mộ để Triệu hồi Đặc biệt",
			sangen_20468_search = "Chọn 1 quái thú \"Tenpai Dragon\" từ Bộ bài lên tay",
			sangen_20468_discard = "Chọn 1 lá bài trên tay để bỏ vào Mộ",
			sangen_20469_hand = "Chọn 1 quái thú \"Tenpai Dragon\" trên tay để Triệu hồi Đặc biệt",
			sangen_20470_oppo = "Chọn 1 lá bài trên sân đối thủ đưa vào Mộ",
			sangen_20473_gl = "Chọn 1 lá \"Tenpai Dragon\" từ Mộ hoặc Mộ Loại Bỏ lên tay",
			sangen_20474_hand = "Chọn 1 quái thú \"Tenpai Dragon\" trên tay để Triệu hồi Đặc biệt",
			sangen_20475_gy = "Chọn tối đa 2 lá \"Tenpai Dragon\" hoặc \"Sangen\" trong Mộ về Bộ bài",
			tenpai_20477_deck = "Chọn 1 quái thú tộc Rồng hệ Hỏa 4 sao trở xuống từ Bộ bài để Triệu hồi Đặc biệt",
			tenpai_20480_gl = "Chọn 1 quái thú tộc Rồng hệ Hỏa 4 sao trở xuống từ Mộ hoặc Mộ Loại Bỏ để Triệu hồi Đặc biệt",
			tenpai_20482_deck = "Chọn 1 lá Phép/Bẫy \"Sangen\" từ Bộ bài lên tay",
			tenpai_20486_deck = "Chọn 1 quái thú \"Tenpai Dragon\" khác \"Tenpai Dragon Genroku\" từ Bộ bài để Triệu hồi Đặc biệt",
			tenpai_20487_oppo = "Chọn 1 quái thú trên sân đối thủ để giảm ATK về 0",
			tenpai_20489_gl = "Chọn 1 quái thú tộc Rồng hệ Hỏa trong Mộ hoặc Mộ Loại Bỏ để Triệu hồi Đặc biệt",
			tenpai_20490_oppogy = "Chọn 1 quái thú không phải Dung Hợp hoặc Đồng Bộ trong Mộ đối thủ để Triệu hồi Đặc biệt",
			tenpai_20491_oppo = "Chọn 1 lá bài trên sân đối thủ để phá hủy (ưu tiên Phép/Bẫy)",
			tenpai_20494_oppo = "Chọn 1 quái thú trên sân đối thủ để phá hủy",
			tenpai_20495_oppogy = "Chọn tối đa 2 lá bài trong Mộ đối thủ đưa vào Mộ phe ta",
			tenpai_20498_deck = "Chọn 1 quái thú tộc Rồng hệ Hỏa từ Bộ bài để hy sinh",
			tenpai_20498_oppo = "Chọn 1 lá bài trên sân đối thủ đưa vào Mộ",
			tenpai_20499_oppo = "Chọn tối đa 2 quái thú trên sân đối thủ để phá hủy",
			tn_20500_sac = "Chọn hy sinh 1 quái thú \"Tiên nghịch\" trên sân phe ta để Triệu hồi Đặc biệt",
			tn_20501_oppo = "Chọn 1 quái thú trên sân đối phương để phá hủy (xuyên Tường Chắn Quái) và hồi LP",
			tn_20502_gy = "Chọn 1 quái thú trong Mộ 2 bên để loại bỏ (+ATK & miễn nhiễm 1 lượt)",
			tn_20508_hand = "Chọn đưa 1 lá bài trên tay vào Mộ để triệu hồi 1 Token Đậu Binh ở thế Thủ",
			tn_20509_st = "Chọn tối đa 2 lá Phép/Bẫy trên sân đối phương trả về tay",
			tn_20512_hand = "Chọn 1 quái thú \"Tiên nghịch\" từ Bộ bài để Triệu hồi Đặc biệt",
			tn_20513_board = "Chọn 1 quái thú \"Tiên nghịch\" trong Mộ phe ta trả về tay",
			tn_20514_deck = "Chọn 1 quái thú \"Tiên nghịch\" từ Bộ bài thêm để Triệu hồi Đặc biệt (nhận Khiên Chắn Hiệu Quả)",
			tn_20515_board = "Chọn 1 quái tộc Phù Thủy \"Tiên nghịch\" trên sân phe ta trả về tay",
			tn_20524_trap = "Chọn lấy 1 lá bài Bẫy có từ khóa \"Tiên nghịch\" trong Bộ bài lên tay",
			tn_20529_banish = "Chọn loại bỏ 1 lá bài Bẫy có từ khóa \"Tiên nghịch\" trong Mộ để rút 1 lá",
			tn_20530_traps = "Chọn 2 lá bài Bẫy trong Mộ / Mộ loại bỏ (ít nhất 1 lá \"Tiên nghịch\") đẩy về Bộ bài",
			tn_20532_oppo = "Chọn 1 quái thú trên sân đối phương để giảm ATK và phá hủy nếu thấp hơn ATK bản thân",
			tn_20533_gy = "Chọn 1 quái thú \"Tiên nghịch\" trong Mộ phe ta để Triệu hồi Đặc biệt (nhận Quá Tải)",
			tn_20535_target = "Chọn 1 quái thú trên sân đối phương để Định Thân Thuật (thủ & vô hiệu 1 lượt)",
			tn_14723_enter = "Chọn 1 quái thú trên sân đối phương để Định Thân Thuật (thủ & vô hiệu 1 lượt)",
			vl_14709_oppo = "Chọn 1 quái thú trên sân đối phương để phá hủy (xuyên Tường Chắn Quái)",
			mc_20543_deck = "Chọn 1 quái thú có từ khóa \"minecraft\" trong Bộ bài phe ta lên tay",
			mc_20544_oppo = "Chọn tối đa 2 lá bài trên sân đối phương đưa vào Mộ",
			mc_20549_sac = "Chọn hy sinh 1 <Skeleton> trên sân phe ta",
			mc_20551_discard = "Chọn bỏ 1 lá bài trên tay phe ta vào Mộ",
			mc_20551_spell = "Chọn 1 lá bài Phép có từ khóa \"minecraft\" từ Bộ bài lên tay",
			mc_20552_sac = "Chọn hy sinh 1 quái thú tộc Xác Sống trên sân phe ta",
			mc_20553_deck = "Chọn 2 lá bài có từ khóa \"minecraft\" từ Bộ bài lên tay",
			mc_20556_sac = "Chọn hy sinh 1 quái thú trên sân phe ta (ngoại trừ <Sói mặc giáp>)",
			mc_20559_spell = "Chọn 1 lá bài Phép có từ khóa \"minecraft\" từ Bộ bài lên tay",
			mc_20560_deck = "Chọn 1 quái thú tộc Xác Sống từ 4 sao trở xuống có từ khóa \"minecraft\" trong Bộ bài để Triệu hồi Đặc biệt",
			mc_20562_deck = "Chọn lấy 1 lá <Ender Dragon> hoặc <Enderman> từ Bộ bài lên tay",
			mc_20563_deck = "Chọn lấy 1 lá bài có từ khóa \"minecraft\" từ Bộ bài lên tay",
			mc_20565_deck = "Chọn lấy 1 quái thú tộc Xác Sống có từ khóa \"minecraft\" từ Bộ bài lên tay",
			mc_20566_oppo = "Chọn phá hủy 1 quái thú trên sân đối phương",
			pvz_20578_oppo = "Chọn 1 quái thú trên sân đối phương giảm 2000 ATK (phá hủy nếu <= 2000)",
			pvz_20579_sun = "Chọn hy sinh 1 lá <Sun> trên tay phe ta để nhận 1 chỉ thị XYZ",
			pvz_20588_oppo = "Chọn 2 quái thú trên sân đối phương để phá hủy (xuyên Tường Chắn Quái)",
			pvz_20589_gy = "Chọn 1 quái thú \"pvz\" trong Mộ phe ta để lấy lên tay",
			pvz_20598_deck = "Chọn lấy 1 quái thú có từ khóa \"pvz\" từ Bộ bài lên tay",
			pvz_20599_deck = "Chọn lấy 1 lá Phép/Bẫy có từ khóa \"pvz\" từ Bộ bài lên tay",
			pvz_20603_board = "Chọn 1 quái thú \"pvz\" tộc Cây Cối trên sân phe ta để trả về tay",
			pvz_20611_oppo = "Chọn 1 quái thú trên sân đối phương để vô hiệu hóa hiệu quả",
			pvz_20614_oppo = "Chọn 1 quái thú trên sân đối phương để đưa vào Mộ phe ta (xuyên Tường Chắn Quái)",
			pvz_20619_deck = "Chọn lấy 1 lá bài Phép có từ khóa \"pvz\" từ Bộ bài lên tay",
			ptbd_20620_deck = "Chọn lấy 1 lá bài Phép có từ khóa \"phù thủy đen\" từ Bộ bài lên tay",
			pvz_20625_deck = "Chọn lấy 1 lá bài Phép có từ khóa \"pvz\" từ Bộ bài lên tay",
			pvz_20626_oppo = "Chọn 1 quái thú trên sân đối phương để chiếm quyền điều khiển lượt này (xuyên qua Tường Chắn Quái)",
			pvz_20627_hand = "Chọn 1 quái thú trên tay phe ta để Triệu hồi Đặc biệt lên sân",
			pvz_20628_board = "Chọn 1 quái thú \"pvz\" tộc Cây Cối trên sân phe ta để chuyển thành 4 sao",
			op_20629_ss = "Chọn tối đa 3 quái \"one piece\" (<= 7 sao) từ Tay / Mộ / Bộ bài để triệu hồi đặc biệt",
			ft_miras_20630_gy = "Chọn 1 quái thú có từ khóa \"Fairy Tail\" trong Mộ phe ta để Triệu hồi Đặc biệt",
			ft_miraj_20635_deck = "Chọn 1 quái thú có từ khóa \"Fairy Tail\" trong Bộ bài phe ta đưa vào Mộ",
			ft_miraj_20635_st = "Chọn 1 bài Phép/Bẫy trên sân đối phương đưa vào Mộ",
			ft_miraj_20636_oppo = "Chọn 1 quái thú trên sân đối phương để chiếm quyền điều khiển (xuyên qua 12008)",
			ft_miraj_20637_gy = "Chọn tối đa 2 lá bài có từ khóa \"Fairy Tail\" từ Mộ phe ta lấy lên tay",
			ft_acno_20639_oppo = "Chọn 1 quái thú tộc Rồng có ATK >= 4500 trên sân đối phương đưa vào Mộ (xuyên qua 12008)",
			liqi_20642_deck = "Chọn lấy 1 lá bài không cùng tên có từ khóa \"liqi\" từ Bộ bài lên tay",
			ba_hikari_20640_deck = "Chọn lấy 1 lá bài có từ khóa \"Blue Archive\" từ Bộ bài lên tay",
			ba_momoi_20646_deck = "Chọn lấy 1 lá bài khác tên có từ khóa \"Blue Archive\" từ Bộ bài lên tay",
			ba_arona_20649_gy = "Chọn 1 quái thú có từ khóa \"Blue Archive\" trong Mộ phe ta để Triệu hồi Đặc biệt (nhận 4339)",
			ba_arona_20650_deck = "Chọn 1 quái thú có từ khóa \"Blue Archive\" từ Bộ bài đưa vào Mộ phe ta",
			ba_kanna_20654_deck = "Chọn lấy 1 lá bài có từ khóa \"Blue Archive\" từ Bộ bài lên tay",
			tt8_20661_deck = "Chọn lấy 1 lá bài trong Bộ bài có cùng tên với bài trên sân/mộ đối phương",
			ft_mira_20663_gy = "Chọn 1 quái thú thuộc tính Ám hoặc tộc Quỷ trong Mộ 2 bên để loại bỏ và nhận 1 chỉ thị Xyz",
			sao_20676_deck = "Chọn lấy 2 lá bài có từ khóa \"SAO\" từ Bộ bài lên tay",
			sao_20678_hand = "Chọn hy sinh 2 lá bài có từ khóa \"SAO\" trên tay phe ta",
			sao_20679_oppo = "Chọn 1 quái thú trên sân đối phương để phá hủy (xuyên qua 12002, 12008)",
			sao_20680_gy = "Chọn 1 quái thú có từ khóa \"SAO\" trong Mộ phe ta để Triệu hồi Đặc biệt",
			sao_20681_hand = "Chọn 1 quái thú có từ khóa \"SAO\" trên tay phe ta để Triệu hồi Đặc biệt",
			sao_yui_20695_deck = "Chọn lấy 1 quái thú từ UR trở xuống từ Bộ bài lên tay",
			sao_radiant_20706_oppo = "Chọn phá hủy 1 quái thú trên sân đối thủ (xuyên qua 12002, 12008) và khóa ô",
			maliss_dormouse_20708_deck = "Chọn loại bỏ 1 quái thú \"Maliss\" từ Bộ bài",
			maliss_whiterabbit_20711_deck = "Chọn lấy 1 bài Bẫy \"Maliss\" từ Bộ bài lên tay",
			maliss_chessycat_20714_hand = "Chọn loại bỏ 1 lá bài \"Maliss\" từ trên tay để rút 2 lá",
			maliss_marchhare_20717_hg = "Chọn loại bỏ 1 lá bài \"Maliss\" khác từ Tay hoặc Mộ phe ta để Triệu hồi Đặc biệt",
			maliss_marchhare_20718_leave = "Chọn 1 quái thú \"Maliss\" đang bị loại bỏ của bạn để đưa lên tay",
			maliss_redransom_20720_deck = "Chọn lấy 1 bài Phép \"Maliss\" từ Bộ bài lên tay",
			maliss_redransom_20721_deck = "Chọn loại bỏ 1 quái thú Cyberse từ Bộ bài để Triệu hồi Đặc biệt",
			maliss_whitebinder_20722_gy = "Chọn tối đa 3 lá bài ở bất kỳ Mộ nào để loại bỏ",
			maliss_whitebinder_20723_pg = "Chọn lấy 1 bài Bẫy \"Maliss\" từ Bộ bài hoặc Mộ lên tay",
			maliss_heartscrypter_20725_leave = "Chọn 1 quái thú \"Maliss\" trong Mộ loại bỏ đưa về Bộ bài",
			maliss_heartscrypter_20725_oppo = "Chọn 1 lá bài trên sân đối phương để loại bỏ",
			maliss_promax_20730_deck = "Chọn 1 quái thú tộc Cyberse trong Bộ bài để loại bỏ",
			maliss_underground_20732_hpg = "Chọn 1 lá bài \"Maliss\" từ tay, Bộ bài hoặc Mộ để loại bỏ",
			maliss_mirror_20735_oppo = "Chọn 1 quái thú trên sân đối phương để vô hiệu hóa hiệu ứng",
			maliss_mirror_20735_hb = "Chọn 1 quái thú \"Maliss\" trên tay hoặc trên sân của bạn để loại bỏ",
			maliss_mirror_20736_gy = "Chọn 1 lá bài \"Maliss\" trong Mộ của bạn để loại bỏ",
			maliss_mirror_20736_deck = "Chọn 1 lá bài \"Maliss\" cùng loại từ Bộ bài lên tay",
			maliss_mtp07_20737_deck = "Chọn 1 quái thú \"Maliss\" từ Bộ bài lên tay",
			maliss_gwc06_20739_gl = "Chọn 1 quái thú \"Maliss\" từ Mộ hoặc Mộ loại bỏ để Triệu hồi Đặc biệt",
			maliss_tb11_20741_pr = "Chọn 1 quái thú \"Maliss\" để Triệu hồi Đặc biệt",
			maliss_tb11promax_20743_r = "Chọn 1 quái thú Link-3 \"Maliss\" từ Extra Deck để Triệu hồi Đặc biệt",
			maliss_trap_gy_banish = "Chọn 1 quái thú \"Maliss\" trên sân của bạn để loại bỏ",
			maliss_underground_20746_deck = "Chọn 1 quái thú \"Maliss\" từ Bộ bài để Triệu hồi Đặc biệt",
			maliss_dormouse_20749_hand = "Chọn bỏ 1 lá bài Phép hoặc Bẫy \"Maliss\" từ trên tay vào Mộ",
			maliss_chessycat_20752_gy = "Chọn 1 lá bài \"Maliss\" trong Mộ phe ta để trả về Bộ bài",
			maliss_chessycat_20753_gy = "Chọn 1 quái thú \"Maliss\" trong Mộ phe ta để loại bỏ",
			maliss_chessycat_20753_deck = "Chọn 1 quái thú \"Maliss\" từ Bộ bài đưa vào Mộ",
			maliss_marchhare_20755_deck = "Chọn 1 quái thú \"Maliss\" 3 sao từ Bộ bài để Triệu hồi Đặc biệt",
			maliss_gwc06_20757_leave = "Chọn 1 quái thú \"Maliss\" trong Mộ loại bỏ phe ta để Triệu hồi Đặc biệt",
			ft_mje_20682_oppo = "Chọn 1 quái thú trên sân đối phương để vô hiệu hóa hiệu ứng (nhận 1/2 ATK)",
			ft_mje_20683_oppo = "Chọn 1 quái thú trên sân đối phương để phá hủy (xuyên qua 12002, 12008)",
			ft_mje_20686_gy = "Chọn 2 quái thú trong Mộ phe ta để đưa về Bộ bài",
			ft_mje_20761_tribute = "Chọn 4 quái thú để hy sinh, hoặc bỏ trống rồi Xác nhận (nếu đối phương hơn 4+ quái)",
			ft_selene_20767_gl = "Chọn tối đa 2 lá bài có từ khóa \"Fairy Tail\" từ Mộ bài hoặc Mộ bài loại bỏ để đưa về tay",
			ft_natsu_20778_deck = "Chọn lấy 1 lá bài Phép từ UR trở xuống có từ khóa \"Fairy Tail\" từ Bộ bài lên tay",
			tn_40810_20779_oppo = "Chọn 1 quái thú trên sân đối phương để loại bỏ (xuyên qua Khiên Chắn Quái và Tường Chắn Quái)",
			tn_40833_20780_deck = "Chọn lấy 1 lá bài Phép có từ khóa \"Tiên nghịch\" từ Bộ bài lên tay",
			tn_12460_20783_deck = "Chọn lấy 1 quái thú có từ khóa \"Tiên nghịch\" từ Bộ bài lên tay",
			tn_12460_20784_hand = "Chọn hy sinh 1 quái thú có từ khóa \"Tiên nghịch\" trên tay phe ta để rút 1 lá",
			tn_12461_20788_deck = "Chọn lấy 1 lá <Tiên kiếm> từ Bộ bài lên tay",
			paleo_20790_oppo = "Chọn 1 quái thú trên sân đối phương để chuyển sang thế phòng thủ",
			paleo_20794_field = "Chọn mục tiêu 1 lá bài trên sân để loại bỏ khỏi trận đấu",
			paleo_20794_hand = "Chọn hy sinh 1 lá bài trên tay phe ta để loại bỏ lá bài mục tiêu",
			paleo_20798_st = "Chọn 1 lá bài Phép hoặc Bẫy trên sân để phá hủy",
			paleo_20802_deck = "Chọn 1 lá bài Bẫy trong Bộ bài đưa vào Mộ",
			paleo_20806_leave = "Chọn 1 lá bài trong Mộ loại bỏ phe ta để trả về Bộ bài và rút 1 lá",
			paleo_20810_oppo = "Chọn 1 quái thú trên sân đối phương để giảm 1/2 ATK và 1/2 DEF",
			paleo_20813_deck = "Chọn thêm 1 lá bài Bẫy \"Đại Cổ sinh\" từ Bộ bài lên tay",
			paleo_20816_oppo = "Chọn 1 lá bài trên sân đối phương để phá hủy (xuyên qua Tường Chắn Quái)",
			paleo_20818_st = "Chọn 1 lá bài Phép hoặc Bẫy trên sân 2 bên để phá hủy",
			paleo_20818_deck = "Chọn lấy 1 lá bài Bẫy \"Đại Cổ sinh\" từ Bộ bài lên tay",
			paleo_20821_deck = "Chọn tối đa 2 lá bài Bẫy \"Đại Cổ sinh\" từ Bộ bài thêm vào tay",
			paleo_20822_hand = "Chọn 1 lá bài Bẫy \"Đại Cổ sinh\" trên tay phe ta đưa vào Mộ",
			paleo_20832_deck = "Chọn 2 lá bài Bẫy \"Đại Cổ sinh\" từ Bộ bài phe ta đưa vào Mộ",
			paleo_20833_oppo = "Chọn 1 quái thú trên sân đối phương để phá hủy (xuyên qua Tường Chắn Quái)",
			paleo_20833_deck = "Chọn 1 lá bài Bẫy \"Đại Cổ sinh\" trong Bộ bài phe ta đưa vào Mộ",
			paleo_20835_gy = "Chọn 1 lá bài Bẫy \"Đại Cổ sinh\" trong Bộ bài phe ta đưa vào Mộ",
			paleo_20835_hand = "Chọn 1 lá bài Bẫy \"Đại Cổ sinh\" trong Bộ bài phe ta lấy lên tay",
			paleo_20836_board = "Chọn 1 quái thú \"Đại Cổ sinh\" trên sân phe ta để nhận +800 ATK, 1 tầng Khiên Chắn Công và Liên Trảm",
			paleo_20837_leave = "Chọn tối đa 5 lá bài Bẫy \"Đại Cổ sinh\" từ Mộ bài loại bỏ phe ta đưa về Bộ bài rồi rút 2 lá",
			paleo_20838_hand = "Chọn 1 quái thú trên tay phe ta để loại bỏ và rút 1 lá",
			paleo_20840_oppo = "Chọn 1 quái thú trên sân đối phương để phá hủy (xuyên qua Khiên Chắn Quái), tăng ATK và rút 1 lá",
			paleo_20841_leave = "Chọn tối đa 3 lá bài Bẫy \"Đại Cổ sinh\" trong Mộ loại bỏ phe ta trả về Bộ bài",
			mtk_20849_deck = "Chọn 1 lá bài Phép/Bẫy có từ khóa \"Mục thần ký\" trong Bộ bài phe ta lên tay",
			mtk_20850_oppo = "Chọn 1 lá bài Phép/Bẫy trên sân hoặc trong Mộ đối phương để sao chép lên tay",
			mtk_20851_mon = "Chọn 1 quái thú có từ khóa \"Mục thần ký\" trên tay hoặc Bộ bài phe ta đưa vào Mộ để triệu hồi Token",
			mtk_20854_oppo_st = "Chọn tối đa 2 lá bài Phép/Bẫy trên sân đối phương để phá hủy",
			tn_12473_20858_deck = "Chọn 1 <Vương Lâm - phân thân> hoặc <Vương Lâm - bản tôn cổ thần> từ Bộ bài để Triệu hồi Đặc biệt cùng bản thân",
			tn_12473_20859_deck = "Chọn lấy 1 lá bài Phép/Bẫy từ khóa \"Tiên nghịch\" từ Bộ bài lên tay",
			tn_12473_20860_hand = "Chọn 1 quái thú từ khóa \"Tiên nghịch\" trên tay phe ta để Triệu hồi Đặc biệt lên sân",
			tn_40840_20862_board = "Chọn 1 quái thú từ khóa \"Tiên nghịch\" trên sân phe ta nhận 12002, 12003, 12004 trong 1 lượt",
			tn_40841_20866_hand = "Chọn 1 quái thú từ khóa \"Tiên nghịch\" trên tay phe ta để đưa vào Mộ",
			tn_40841_20866_deck = "Chọn lấy 1 quái thú từ khóa \"Tiên nghịch\" 3 sao từ Bộ bài lên tay",
			tn_12474_20869_deck = "Chọn lấy 1 quái thú từ khóa \"Tiên nghịch\" trong Bộ bài phe ta lên tay",
			tn_40842_20874_oppo = "Chọn phá hủy 1 quái thú trên sân đối phương (xuyên qua 12002) và nhận 1 chỉ thị Xyz",
			tn_40842_20877_oppo = "Chọn 1 quái thú trên sân đối phương đưa vào Mộ (xuyên qua 12002) và Triệu hồi Đặc biệt bản thân",
			tn_40843_20880_oppogy = "Chọn 1 quái thú trong Mộ đối phương để loại bỏ và triệu hồi Token mục tiêu",
			tn_40843_20881_oppo = "Chọn phá hủy 1 quái thú trên sân đối phương (xuyên qua 12002) và khóa ô đó 2 lượt",
			tn_40844_20883_self_hb = "Chọn hy sinh - loại bỏ 1 quái \"Tiên nghịch\" trên tay hoặc sân phe ta để nhận 12002, 12003, 12004 trong 1 lượt",
			tn_40844_20884_oppo_st = "Chọn 1 lá Phép/Bẫy trên sân đối phương để trả về tay (không thể ngăn cản)",
			tn_40844_20885_oppo = "Chọn 1 quái ATK >= 3500 trên sân đối phương để đưa vào Mộ phe ta (xuyên qua 12002) và nhận +1000 ATK",
			ts_40845_20891_hand = "Chọn 2 lá bài trên tay đưa vào Mộ",
			ts_40845_20891_deck = "Chọn 3 quái \"TrickStar\" 4 sao trong Bộ bài đưa vào Mộ",
			ts_40845_20892_deck = "Chọn 1 quái \"TrickStar\" trong Bộ bài để Triệu hồi Đặc biệt",
			ts_40846_20898_deck = "Chọn 1 quái \"TrickStar\" trong Bộ bài phe ta để đặt lên trên cùng Bộ bài đối thủ",
			ts_40847_20904_oppo = "Chọn 1 quái trên sân đối thủ đưa vào Mộ (xuyên qua 12008)",
			ts_40848_20906_gy = "Chọn tối đa 3 quái \"TrickStar\" trong Mộ phe ta đưa về Bộ bài",
			ts_40848_20907_gy = "Chọn 1 quái \"TrickStar\" không phải Link/Xyz trong Mộ phe ta để Triệu hồi Đặc biệt",
			es_40849_20909_pgl = "Chọn 1 lá Phép/Bẫy có từ khóa \"CS\" từ Bộ bài / Mộ / Mộ loại bỏ lên tay",
			es_40849_20911_gy = "Chọn 1 lá bài có từ khóa \"CS\" trong Mộ phe ta lấy lên tay",
			es_40849_20912_hg = "Chọn 1 quái \"CS\" không phải Link/Xyz trên tay / Mộ phe ta để Triệu hồi Đặc biệt",
			es_21216_20913_deck = "Chọn 2 quái \"CS\" từ Bộ bài lên tay",
			es_21216_20913_discard = "Chọn bỏ 1 lá bài trên tay xuống Mộ",
			es_21216_20914_board = "Chọn 1 quái thú \"CS\" (không phải Xyz/Link) trên sân phe ta",
			es_21216_20914_hand = "Chọn 1 quái thú cùng tên từ trên tay để Triệu hồi Thường thêm 1 lần",
			es_12476_20917_deck = "Chọn 1 quái \"CS\" trong Bộ bài phe ta lên tay",
			es_12476_20918_board = "Chọn 1 quái thú Xyz \"CS\" trên sân phe ta nhận 1 chỉ thị Xyz",
			ts_40850_20919_board = "Chọn hy sinh 1 quái Xyz \"TrickStar\" chưa hành động trên sân phe ta",
			ts_40850_20920_board = "Chọn hy sinh 1 quái \"TrickStar\" trên sân phe ta",
			ts_40850_20922_oppo = "Chọn phá hủy 1 quái trên sân đối phương (xuyên qua 12008)",
			ts_40851_20924_gy = "Chọn 1 quái \"TrickStar\" trong Mộ phe ta đưa về Bộ bài",
			ts_40851_20924_deck = "Chọn 1 quái \"TrickStar\" 2 sao từ Bộ bài lên tay",
			ts_40852_20927_gy = "Chọn loại bỏ 1 quái từ khóa \"TrickStar\" trong Mộ phe ta",
			ts_40852_20928_deck = "Chọn 1 quái \"TrickStar\" trong Bộ bài để Triệu hồi Đặc biệt",
			es_40853_20934_oppo = "Chọn 1 quái thú trên sân đối phương để phá hủy (xuyên qua 12002)",
			es_40853_20935_deck = "Chọn 1 quái thú \"ES\" từ Bộ bài lên tay",
			es_40854_20939_oppo = "Chọn tối đa 2 quái trên sân đối thủ để phá hủy (xuyên qua 12002)",
			es_40854_20940_deck = "Chọn tối đa 2 quái thú \"ES\" từ Bộ bài đưa vào Mộ và rút bài",
			es_40854_20946_gy = "Chọn tối đa 5 quái thú có từ khóa \"CS\" trong Mộ phe ta đưa về Bộ bài",
			maliss_promax_20771_gy = "Chọn tối đa 2 quái thú \"Maliss\" trong Mộ phe ta để Triệu hồi Đặc biệt lên sân"
		}
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = ftParamPrompts[arg_85_6]
	elseif arg_85_5 ~= nil and (arg_85_1._card:isSkillAtIndex(20396, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20397, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20399, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20402, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20412, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		local ftPrompts = {
			[20396] = "Chọn 1 lá Phép \"Fairy Tail\" từ Bộ bài lên tay",
			[20397] = "Chọn 1 quái thú \"Fairy Tail\" từ Bộ bài lên tay",
			[20399] = "Chọn 1 quái thú \"Fairy Tail\" ngửa mặt bạn điều khiển",
			[20402] = "Chọn 1 quái thú \"Fairy Tail\" có số sao trên sân phe ta để nhận Nhịp Điệu Synchro",
			[20412] = "Chọn 1 quái thú \"Fairy Tail\" từ Bộ bài lên tay"
		}
		local idx3 = math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)
		for fSid, fMsg in pairs(ftPrompts) do
			if arg_85_1._card:isSkillAtIndex(fSid, idx3) then
				var_85_0 = BattleListDialog.Mode.choice
				var_85_1 = fMsg
				break
			end
		end
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14785, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14785) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn tối đa 2 quái thú [Kiếm hủy diệt] từ Bộ bài lên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14786, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14786) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái [Kiếm sĩ diệt rồng] trong Bộ bài để Triệu hồi Đặc biệt"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14793, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14793) or (arg_85_1._card:isInfoId(40747) and arg_85_1._card._status == BattleData.CardStatus.rare) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú Skeleton trong Mộ để loại bỏ"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20092, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20092) or (arg_85_1._card:isInfoId(40775) and arg_85_1._card._status == BattleData.CardStatus.rare) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú [7 Viên Ngọc Rồng] trong Mộ để loại bỏ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13765, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trên sân để kích hoạt kỹ năng" 
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14819, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_1._card._status == BattleData.CardStatus.board and (arg_85_1._card:hasSkillFast(14819) or arg_85_1._card:isInfoId(40750))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú Xác Sống trong Mộ để loại bỏ"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14824, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_1._card._status == BattleData.CardStatus.board and (arg_85_1._card:hasSkillFast(14824) or arg_85_1._card:isInfoId(40751))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép hoặc Bẫy [Minecraft] từ Bộ bài lên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14823, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14823) or arg_85_1._card:isInfoId(21150) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú [Minecraft] trên tay để đưa vào Mộ" 
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14770, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(14770) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trên sân đối phương để loại bỏ"
	elseif arg_85_1._card:hasSkillFast(14724) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14724, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trong Mộ để triệu hồi đặc biệt"
	elseif arg_85_1._card:hasSkillFast(14738) or arg_85_1._card:isInfoId(21141) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14738, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 <Vương Lâm - Phân Thân> trong Mộ để triệu hồi đặc biệt"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14764, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = string.format("Chọn tối đa %d quái thú [Hiệp sĩ mặt nạ] để Triệu hồi Đặc biệt", arg_85_4 or 3)
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14761, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_1._card:hasSkillFast(14761) and arg_85_1._card._status == BattleData.CardStatus.grave) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú đối phương để giành quyền điều khiển"
	elseif arg_85_1._card:hasSkillFast(14752) or arg_85_1._card:isInfoId(21145) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14752, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Harpie\" từ Bộ bài lên tay"
	elseif arg_85_1._card:hasSkillFast(14757) or arg_85_1._card:isInfoId(21146) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14757, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Harpie\" hoặc \"Amazoness\" từ Mộ/Trục xuất để Triệu hồi Đặc biệt"
	elseif arg_85_1._card:hasSkillFast(14758) or arg_85_1._card:isInfoId(30595) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14758, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Harpie\" hoặc \"Amazoness\" để Triệu hồi Đặc biệt"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20093, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20093)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú 4 sao trở xuống có từ khóa \"7 viên ngọc rồng\""
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20111, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20111)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú có từ khóa \"7 viên ngọc rồng\" trên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20109, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20109)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = string.format("Chọn tối đa %d quái thú có từ khóa \"7 viên ngọc rồng\" từ mộ", arg_85_4 or 3)
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20113, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20113)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 2 lá bài Phép/Bẫy có từ khóa \"7 viên ngọc rồng\" trong mộ"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20080, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20080)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = (arg_85_6 == "discard_hand") and "Chọn 1 quái thú có từ khóa \"7 viên ngọc rồng\" trên tay để bỏ bài" or "Chọn 1 lá bài có từ khóa \"7 viên ngọc rồng\" từ bộ bài lên tay"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20081, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20081)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = string.format("Chọn tối đa %d quái thú có từ khóa \"7 viên ngọc rồng\" trong mộ để hồi sinh", arg_85_4 or 2)
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20089, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20089)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú có từ khóa \"7 viên ngọc rồng\" trong mộ để hồi sinh"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20091, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or (arg_85_5 == nil and arg_85_1._card:hasSkillFast(20091)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú có từ khóa \"7 viên ngọc rồng\" từ mộ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20135, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép/Bẫy trên tay đối thủ để lấy về tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20137, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = (arg_85_6 == "lab_discard_hand") and "Chọn 1 lá bài trên tay đưa vào mộ" or "Chọn 1 lá Phép/Bẫy \"Labrynth\" từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20140, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = (arg_85_6 == "lab_discard_hand") and "Chọn 1 lá bài trên tay đưa vào mộ" or "Chọn 1 lá Bẫy (không phải Bẫy vĩnh cửu) từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20143, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"Labrynth\" 4 sao trở xuống từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20144, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài \"Labrynth\" từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20145, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"Labrynth\" 4 sao trở xuống từ mộ để triệu hồi"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20146, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá Bẫy trên tay để hi sinh"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20147, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 ARIANNA THE LABRYNTH SERVANT từ mộ hoặc bộ bài"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20148, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = (arg_85_6 == "lab_banish_grave") and "Chọn 1 lá bài trong mộ để loại bỏ" or "Chọn 1 quái \"Labrynth\" bị loại bỏ về bộ bài"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20154, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"Labrynth\" 8 sao trong mộ để triệu hồi"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20120, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20120) or arg_85_1._card:isInfoId(30601) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = (arg_85_6 == "lab_stage2") and "Chọn 1 lá bài Bẫy từ bộ bài vào tay (trừ Trap Holic và Bẫy vĩnh cửu)" or "Chọn 1 lá bài Phép/Bẫy phe ta để phá hủy"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20202, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20202) or arg_85_1._card:isInfoId(30604) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú [Labrynth] từ Bộ bài để Triệu hồi Đặc biệt"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20206, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20206) or arg_85_1._card:isInfoId(30605) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú [Labrynth] để Triệu hồi Đặc biệt"
	elseif (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20210, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) or arg_85_1._card:hasSkillFast(20210) or arg_85_1._card:isInfoId(21172) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn lá bài Phép/Bẫy [Labrynth] trong Mộ/Loại bỏ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20195, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép/Bẫy \"Labrynth\" từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20198, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Labrynth\" 5 hoặc 7 sao từ bộ bài lên sân"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20207, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài trên sân đối thủ để trả về tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20208, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài \"Labrynth\" từ mộ vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20211, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Labrynth\" 4 sao trở xuống từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20212, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 2 lá bài trong mộ đối thủ để trộn vào bộ bài"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20215, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Labrynth\" từ trên tay lên sân"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20216, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		if arg_85_6 == "lab_20216_self" then
			var_85_1 = "Chọn 1 lá bài trên sân phe ta để đưa vào Mộ"
		else
			var_85_1 = "Chọn 1 lá bài trên sân đối phương để đưa vào Mộ (bỏ qua Tường Chắn Phép)"
		end
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20217, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép/Bẫy \"Labrynth\" từ mộ/loại bỏ vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20218, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú từ mộ/loại bỏ đối thủ triệu hồi về sân phe ta"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20155, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Labrynth\" từ tay hoặc bộ bài"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20156, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép/Bẫy \"Labrynth\" từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20158, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài trong mộ đối thủ đưa về mộ phe ta"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20164, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Bẫy \"Labrynth\" từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20170, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn tối đa 1 lá bài trên sân đối thủ để đưa vào mộ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20171, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Bẫy (không phải Bẫy vĩnh cửu) từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20173, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn tối đa 2 quái vật từ bộ bài phụ đối thủ để trục xuất"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20175, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Bẫy \"Labrynth\" từ mộ hoặc vùng loại bỏ vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20176, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = (arg_85_6 == "lab_oppo_monster") and "Chọn 1 quái thú trên sân đối thủ để loại bỏ" or "Chọn 1 lá bài Bẫy trên tay để loại bỏ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20182, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn tối đa 2 lá bài Bẫy từ mộ vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20183, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép/Bẫy từ vùng loại bỏ vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20184, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Labrynth\" 4 sao trở xuống từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20189, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 2 lá bài Bẫy (không phải Bẫy vĩnh cửu) từ bộ bài, mộ hoặc vùng loại bỏ vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20190, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Labrynth\" từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20223, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép/Bẫy \"liqi\" từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20225, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"liqi\" từ bộ bài vào tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20255, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài trong mộ loại bỏ để đưa về bộ bài"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20257, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trên sân đối phương giảm 1000 ATK"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20258, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		if arg_85_6 == "dsl_shinobu_gy_mon" then
			var_85_1 = "Chọn 1 quái thú 'Demon slayer' từ Bộ bài đưa vào Mộ"
		else
			var_85_1 = "Chọn 1 lá bài Phép/Bẫy 'Demon slayer' từ Bộ bài lên tay"
		end
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20259, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú khác tên 'Demon slayer' từ Bộ bài lên tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20260, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú 'Demon slayer' từ Bộ bài lên tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20268, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Demon slayer\" trên sân phe ta"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20269, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		if arg_85_6 == "dsl_qua_discard" then
			var_85_1 = "Chọn 1 lá bài trên tay để bỏ"
		else
			var_85_1 = "Chọn 1 quái thú \"Demon slayer\" từ Bộ bài lên tay"
		end
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20270, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 2 lá bài \"Demon slayer\" dưới Mộ để xào vào Bộ bài"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20294, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = string.format("Chọn tối đa %d quái \"Demon slayer\" trong Mộ/Mộ loại bỏ về Bộ bài", arg_85_4 or 3)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20271, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Demon slayer\" trên tay đưa vào Mộ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20278, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		if arg_85_6 == "dsl_uzui_discard" then
			var_85_1 = string.format("Chọn tối đa %d lá bài trên tay đưa vào Mộ", arg_85_4 or 2)
		else
			var_85_1 = string.format("Chọn %d lá bài Phép trên sân đối thủ để phá hủy", arg_85_4 or 1)
		end
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20281, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Demon slayer\" trong Mộ để Triệu hồi Đặc biệt"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20286, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Demon slayer\" trong Mộ hoặc trên tay để Triệu hồi Đặc biệt (thế Thủ)"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20289, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trên sân đối phương để phá hủy (xuyên Tường Chắn Quái)"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20291, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		if arg_85_6 == "dsl_gyomei_discard" then
			var_85_1 = "Chọn 1 lá bài trên tay để bỏ vào Mộ"
		else
			var_85_1 = "Chọn 1 lá bài trên sân đối thủ để gửi xuống Mộ"
		end
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20296, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 5 quái thú \"Harpie\" dưới Mộ để loại bỏ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20297, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép \"Harpie\" từ Bộ bài lên tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20298, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = string.format("Chọn tối đa %d quái thú \"Harpie\" từ Bộ bài để Triệu hồi Đặc biệt", arg_85_4 or 2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20307, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = string.format("Chọn tối đa %d lá bài trên sân đối thủ để tiêu diệt", arg_85_4 or 2)
	elseif arg_85_1._card:hasSkillFast(20310) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20310, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Demon slayer\" trên sân phe ta để nhận Nhịp Điệu Synchro"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20311, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"Demon slayer\" trên sân phe ta để hy sinh"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20317, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trên tay để bỏ vào Mộ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20319, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trong Bộ bài thêm để loại bỏ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20321, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"one piece\" trong Mộ để Triệu hồi Đặc biệt"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20328, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 <Monkey D. Luffy gear> từ Bộ bài thêm để Triệu hồi Đặc biệt"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20329, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"one piece\" trên sân hoặc trên tay để loại bỏ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20332, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trên sân đối phương để phá hủy"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20333, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 <Sabo> trong Bộ bài để Triệu hồi Đặc biệt"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20335, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 <Monkey D. Luffy> trong Bộ bài để Triệu hồi Đặc biệt ở thế thủ"
	elseif arg_85_1._card:hasSkillFast(20336) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 3 quái \"one piece\" trên sân để hiến tế"
	elseif arg_85_5 ~= nil and (arg_85_1._card:isSkillAtIndex(20338, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20341, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20344, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trên sân đối phương để phá hủy"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20339, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"one piece\" trên tay để hy sinh triệu hồi <Kaido bán long>"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20342, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"one piece\" trên tay để hy sinh triệu hồi <Kaido hóa long>"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20364, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"7 viên ngọc rồng\" trên tay để hy sinh triệu hồi <Goku - SSJ 1>"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20365, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"7 viên ngọc rồng\" trên tay để hy sinh triệu hồi <Goku - SSJ 2>"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20366, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"7 viên ngọc rồng\" trên tay để hy sinh triệu hồi <Goku - SSJ 3>"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20367, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"7 viên ngọc rồng\" trên tay để hy sinh triệu hồi <Goku - SSJ Blue>"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20349, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú trên sân đối phương để vô hiệu hóa hiệu quả"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20352, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"one piece\" từ 4 sao trở xuống từ Bộ bài lên tay"
	elseif arg_85_5 ~= nil and (arg_85_1._card:isSkillAtIndex(20353, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20360, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài phép có từ khóa \"one piece\" từ Bộ bài lên tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20355, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài trên tay đưa vào Mộ để lấy <Tu bi con tờ neo>"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20356, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái thú \"one piece\" từ Mộ hoặc Bộ bài lên tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20357, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"one piece\" trên tay để Triệu hồi Đặc biệt"
	elseif arg_85_5 ~= nil and (arg_85_1._card:isSkillAtIndex(20362, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(20370, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 quái \"one piece\" từ 4 sao trở xuống trên tay để Triệu hồi Đặc biệt"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20371, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép \"one piece\" trên tay để bỏ vào Mộ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20373, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn tối đa 2 quái \"one piece\" trong Mộ để Triệu hồi Đặc biệt ở thế thủ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(20193, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 2 lá bài trong mộ đối thủ để loại bỏ"
	elseif arg_85_1._card:hasSkillFast(14756) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14756, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá bài Phép/Bẫy \"Harpie\" từ Mộ/Trục xuất lên tay"
	elseif arg_85_1._card:hasSkillFast(14662) or arg_85_1._card:hasSkillFast(14638) or arg_85_1._card:hasSkillFast(14654) or arg_85_1._card:hasSkillFast(14672) or (arg_85_5 ~= nil and (arg_85_1._card:isSkillAtIndex(14638, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(14654, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(14672, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE), arg_85_4 or 1)
	elseif arg_85_1._card:hasSkillFast(14656) or (arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14656, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = arg_85_6 == nil and "Chọn 1 Ma pháp/Cạm bẫy trong Mộ để trục xuất" or "Chọn 1 lá bài đối thủ để tiêu diệt"
	elseif arg_85_1._card:hasSkills({
		3034,
		3035,
		3127,
		3247,
		3473,
		3474,
		3484
	}) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3034_1 or STR.CHOICE_TITLE_3034_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3320, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3320_1 or STR.CHOICE_TITLE_3320_2)
	elseif arg_85_1._card:hasSkills({
		3538
	}) and arg_85_5 ~= nil and arg_85_5 % BattleData.ChoiceId.stage_size_1 == 2 then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3538_1 or STR.CHOICE_TITLE_3538_2)
	elseif arg_85_1._card:hasSkills({
		3540
	}) and arg_85_1._card._status == BattleData.CardStatus.grave then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3538_1 or STR.CHOICE_TITLE_3538_2)
	elseif arg_85_1._card:hasSkills({
		3555
	}) and arg_85_1._card._status == BattleData.CardStatus.board then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3555_1 or STR.CHOICE_TITLE_3555_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3714, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3714_1 or STR.CHOICE_TITLE_3714_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3737, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3737_1 or STR.CHOICE_TITLE_3737_2)
	elseif arg_85_1._card:hasSkills({
		3835
	}) and arg_85_1._card._status == BattleData.CardStatus.board then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3835_1 or STR.CHOICE_TITLE_3835_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3950, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3950_1 or STR.CHOICE_TITLE_3950_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3957, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3957_1 or STR.CHOICE_TITLE_3957_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(3974, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_3974_1 or STR.CHOICE_TITLE_3974_2)
	elseif arg_85_1._card:hasSkills({
		4411
	}) and arg_85_1._card._status == BattleData.CardStatus.field then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4411_1 or STR.CHOICE_TITLE_4411_2)
	elseif arg_85_1._card:hasSkills({
		4431
	}) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4431_1 or STR.CHOICE_TITLE_4431_2)
	elseif arg_85_1._card:hasSkills({
		4095,
		4318
	}) then
		var_85_0 = BattleListDialog.Mode.exchange
		var_85_1 = Str(STR.CHOICE_TITLE_EXCHANGE)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4465, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4465_1 or STR.CHOICE_TITLE_4465_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4798, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4465_1 or STR.CHOICE_TITLE_4465_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4486, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4486_1 or STR.CHOICE_TITLE_4486_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4529, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4529_1 or STR.CHOICE_TITLE_4529_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4572, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4572_1 or STR.CHOICE_TITLE_4572_2)
	elseif arg_85_1._card:hasSkillFast(4589) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4589_1 or STR.CHOICE_TITLE_4589_2)
	elseif arg_85_1._card:hasSkillFast(4594) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4594_1 or STR.CHOICE_TITLE_4594_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4596, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4596_1 or STR.CHOICE_TITLE_4596_2)
	elseif arg_85_1._card:hasSkillFast(4628) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4628_1 or STR.CHOICE_TITLE_4628_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4631, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4631_1 or STR.CHOICE_TITLE_4631_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4633, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4633_1 or STR.CHOICE_TITLE_4633_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4678, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4678_1 or STR.CHOICE_TITLE_4678_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4728, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice

		local var_85_5 = Data._skillInfo[4728]
		local var_85_6 = B.filterFirstCards(arg_85_0._player._pileCards, 3)
		local var_85_7 = arg_85_0._player:filterCanChangeToHandCards(B.mergeTable({
			B.filterEqualInfoIdCards(var_85_6, var_85_5._refCards[2]),
			B.filterInKeywordCards(B.filterInTypeGroupCards(var_85_6, {
				Data.CardType.magic,
				Data.CardType.trap
			}), var_85_5._refCards[1])
		}))

		var_85_1 = Str(arg_85_6 == nil and (#var_85_7 > 0 and STR.CHOICE_TITLE_4728_1_1 or STR.CHOICE_TITLE_4728_1_2) or STR.CHOICE_TITLE_4728_2)
	elseif arg_85_1._card:hasSkillFast(4753) then
		var_85_0 = BattleListDialog.Mode.choice

		local var_85_8 = Data._skillInfo[4753]

		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4753_1 or arg_85_0._player:getCardById(arg_85_6)._info._category == var_85_8._refCards[1] and STR.CHOICE_TITLE_4753_2_1 or STR.CHOICE_TITLE_4753_2_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4804, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4804_1 or STR.CHOICE_TITLE_4804_2)
	elseif arg_85_1._card:hasSkillFast(4816) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4816_1 or STR.CHOICE_TITLE_4816_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4821, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(STR.CHOICE_TITLE_4821)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4827, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4827_1 or STR.CHOICE_TITLE_4827_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4840, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4840_1 or STR.CHOICE_TITLE_4840_2)
	elseif arg_85_1._card:hasSkillFast(4872) then
		var_85_0 = BattleListDialog.Mode.choice

		if arg_85_6 == nil then
			var_85_1 = Str(STR.CHOICE_TITLE_4872_1)
		else
			var_85_1 = string.format(Str(STR.CHOICE_TITLE_4872_2), arg_85_0._player:getCardById(arg_85_6):getStar())
		end
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4941, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4941_1 or STR.CHOICE_TITLE_4941_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4942, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4942_1 or STR.CHOICE_TITLE_4942_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4944, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4944_1 or STR.CHOICE_TITLE_4944_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4983, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4983_1 or STR.CHOICE_TITLE_4983_2)
	elseif arg_85_1._card:hasSkillFast(4984) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_2 == nil and STR.CHOICE_TITLE_4984_1 or STR.CHOICE_TITLE_4984_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4991, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4991_1 or STR.CHOICE_TITLE_4991_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4993, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4993_1 or STR.CHOICE_TITLE_4993_2)
	elseif arg_85_1._card:hasSkills({
		5118
	}) and arg_85_5 ~= nil and arg_85_5 % BattleData.ChoiceId.stage_size_1 == 1 then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5118_1 or STR.CHOICE_TITLE_5118_2)
	elseif arg_85_1._card:hasSkillFast(5232) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5232_1 or STR.CHOICE_TITLE_5232_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5285, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5285_1 or STR.CHOICE_TITLE_5285_2)
	elseif arg_85_1._card:hasSkillFast(5332) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5332_1 or STR.CHOICE_TITLE_5332_2)
	elseif arg_85_1._card:hasSkillFast(5343) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5343_1 or STR.CHOICE_TITLE_5343_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5440, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5440_1 or STR.CHOICE_TITLE_5440_2)
	elseif arg_85_1._card:hasSkillFast(5445) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5445_1 or STR.CHOICE_TITLE_5445_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5450, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and (arg_85_2 == nil and STR.CHOICE_TITLE_5450_1 or STR.CHOICE_TITLE_5450_2) or STR.CHOICE_TITLE_5450_3)
	elseif arg_85_1._card:hasSkillFast(5461) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5461_1 or STR.CHOICE_TITLE_5461_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5463, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5463_1 or STR.CHOICE_TITLE_5463_2)
	elseif arg_85_1._card:hasSkillFast(5472) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5472_1 or STR.CHOICE_TITLE_5472_2)
	elseif arg_85_1._card:hasSkillFast(5476) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5476_1 or STR.CHOICE_TITLE_5476_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5502, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5502_1 or STR.CHOICE_TITLE_5502_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5505, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(STR.CHOICE_TITLE_4821)
	elseif arg_85_1._card:hasSkillFast(5508) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5508_1 or STR.CHOICE_TITLE_5508_2)
	elseif arg_85_1._card:hasSkillFast(5517) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5517_1 or STR.CHOICE_TITLE_5517_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5539, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5539_1 or STR.CHOICE_TITLE_5539_2)
	elseif arg_85_1._card:hasSkillFast(5543) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5543_1 or STR.CHOICE_TITLE_5543_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5561, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5561_1 or STR.CHOICE_TITLE_5561_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5566, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5566_1 or STR.CHOICE_TITLE_5566_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5571, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5571_1 or STR.CHOICE_TITLE_5571_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5572, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5572_1 or STR.CHOICE_TITLE_5572_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5597, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5597_1 or STR.CHOICE_TITLE_5597_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5603, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5603_1 or STR.CHOICE_TITLE_5603_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5605, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5605_1 or STR.CHOICE_TITLE_5605_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5614, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5614_1 or STR.CHOICE_TITLE_5614_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5617, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5617_1 or STR.CHOICE_TITLE_5617_2)
	elseif arg_85_1._card:hasSkillFast(5622) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5622_1 or STR.CHOICE_TITLE_5622_2)
	elseif arg_85_1._card:hasSkillFast(5624) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = arg_85_2 == nil and Str(STR.CHOICE_TITLE_5624_1) or string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5646, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5646_1 or STR.CHOICE_TITLE_5646_2)
	elseif arg_85_1._card:hasSkills({
		6265
	}) and arg_85_5 ~= nil and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6265_1 or STR.CHOICE_TITLE_6265_2)
	elseif arg_85_1._card:hasSkills({
		6286
	}) and arg_85_1._card._status == BattleData.CardStatus.board then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6286_1 or STR.CHOICE_TITLE_6286_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6365, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6365_1 or STR.CHOICE_TITLE_6365_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6396, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6396_1 or STR.CHOICE_TITLE_6396_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6507, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6507_1 or STR.CHOICE_TITLE_6507_2)
	elseif arg_85_1._card:hasSkills({
		6616
	}) and arg_85_1._card._status == BattleData.CardStatus.grave then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6616_1 or STR.CHOICE_TITLE_6616_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6618, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6618_1 or STR.CHOICE_TITLE_6618_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6619, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6619_1 or STR.CHOICE_TITLE_6619_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6679, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6679_1 or STR.CHOICE_TITLE_6679_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6732, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6732_1 or STR.CHOICE_TITLE_6732_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6733, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6733_1 or STR.CHOICE_TITLE_6733_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6735, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6735_1 or STR.CHOICE_TITLE_6735_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6746, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6746_1 or STR.CHOICE_TITLE_6746_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6772, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6772_1 or STR.CHOICE_TITLE_6772_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6795, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6795_1 or STR.CHOICE_TITLE_6795_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6841, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6841_1 or STR.CHOICE_TITLE_6841_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6848, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6848_1 or STR.CHOICE_TITLE_6848_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6921, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6921_1 or STR.CHOICE_TITLE_6921_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6964, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6964_1 or STR.CHOICE_TITLE_6964_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6978, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6978_1 or STR.CHOICE_TITLE_6978_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6982, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_6982_1 or STR.CHOICE_TITLE_6982_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2111, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2111_1 or STR.CHOICE_TITLE_2111_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2112, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2112_1 or STR.CHOICE_TITLE_2112_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2117, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2117_1 or STR.CHOICE_TITLE_2117_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2135, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2135_1 or STR.CHOICE_TITLE_2135_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2155, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2155_1 or STR.CHOICE_TITLE_2155_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2196, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2196_1 or STR.CHOICE_TITLE_2196_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2203, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2203_1 or STR.CHOICE_TITLE_2203_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2209, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2209_1 or STR.CHOICE_TITLE_2209_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2212, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2212_1 or STR.CHOICE_TITLE_2212_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2279, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2279_1 or STR.CHOICE_TITLE_2279_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2320, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2320_1 or STR.CHOICE_TITLE_2320_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2341, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2341_1 or STR.CHOICE_TITLE_2341_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2359, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2359_1 or STR.CHOICE_TITLE_2359_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2389, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2389_1 or STR.CHOICE_TITLE_2389_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2392, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2392_1 or STR.CHOICE_TITLE_2392_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2400, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2400_1 or STR.CHOICE_TITLE_2400_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2409, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2409_1 or STR.CHOICE_TITLE_2409_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2429, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2429_1 or STR.CHOICE_TITLE_2429_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2430, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2430_1 or STR.CHOICE_TITLE_2430_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2434, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2434_1 or STR.CHOICE_TITLE_2434_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2441, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2441_1 or STR.CHOICE_TITLE_2441_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2449, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2449_1 or STR.CHOICE_TITLE_2449_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2450, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2450_1 or STR.CHOICE_TITLE_2450_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2486, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2486_1 or STR.CHOICE_TITLE_2486_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2487, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2487_1 or STR.CHOICE_TITLE_2487_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2534, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2534_1 or STR.CHOICE_TITLE_2534_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2562, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2562_1 or STR.CHOICE_TITLE_2562_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2578, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2578_1 or STR.CHOICE_TITLE_2578_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2585, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2585_1 or STR.CHOICE_TITLE_2585_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2586, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2586_1 or STR.CHOICE_TITLE_2586_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2587, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2585_1 or STR.CHOICE_TITLE_2585_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2588, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2588_1 or STR.CHOICE_TITLE_2588_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2598, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2598_1 or STR.CHOICE_TITLE_2598_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2599, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2599_1 or STR.CHOICE_TITLE_2599_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2602, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2598_1 or STR.CHOICE_TITLE_2598_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2615, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2615_1 or STR.CHOICE_TITLE_2615_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2739, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2739_1 or STR.CHOICE_TITLE_2739_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2750, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2750_1 or STR.CHOICE_TITLE_2750_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2772, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2772_1 or STR.CHOICE_TITLE_2772_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2774, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2774_1 or STR.CHOICE_TITLE_2774_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2776, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2776_1 or STR.CHOICE_TITLE_2776_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2785, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2785_1 or STR.CHOICE_TITLE_2785_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2787, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2787_1 or STR.CHOICE_TITLE_2787_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2789, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2789_1 or STR.CHOICE_TITLE_2789_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2806, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2806_1 or STR.CHOICE_TITLE_2806_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2811, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2811_1 or STR.CHOICE_TITLE_2811_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2813, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2813_1 or STR.CHOICE_TITLE_2813_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2838, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2838_1 or STR.CHOICE_TITLE_2838_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2867, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2867_1 or STR.CHOICE_TITLE_2867_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2886, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2886_1 or STR.CHOICE_TITLE_2886_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2915, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2915_1 or STR.CHOICE_TITLE_2915_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2928, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2928_1 or STR.CHOICE_TITLE_2928_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2930, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2930_1 or STR.CHOICE_TITLE_2930_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2942, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2942_1 or STR.CHOICE_TITLE_2942_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2951, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2951_1 or STR.CHOICE_TITLE_2951_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2959, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2959_1 or STR.CHOICE_TITLE_2959_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2963, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2963_1 or STR.CHOICE_TITLE_2963_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2969, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2969_1 or STR.CHOICE_TITLE_2969_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2986, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_2986_1 or STR.CHOICE_TITLE_2986_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9009, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9009_1 or STR.CHOICE_TITLE_9009_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9034, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9034_1 or STR.CHOICE_TITLE_9034_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9051, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9051_1 or STR.CHOICE_TITLE_9051_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9052, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9051_1 or STR.CHOICE_TITLE_9051_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9072, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9072_1 or STR.CHOICE_TITLE_9072_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9092, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9092_1 or STR.CHOICE_TITLE_9092_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9124, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9124_1 or STR.CHOICE_TITLE_9124_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9168, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9168_1 or STR.CHOICE_TITLE_9168_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9189, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9189_1 or STR.CHOICE_TITLE_9189_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9198, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9198_1 or STR.CHOICE_TITLE_9198_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9204, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9204_1 or STR.CHOICE_TITLE_9204_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9213, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9213_1 or STR.CHOICE_TITLE_9213_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9214, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9214_1 or STR.CHOICE_TITLE_9214_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9218, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9218_1 or STR.CHOICE_TITLE_9218_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9220, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9220_1 or STR.CHOICE_TITLE_9220_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9230, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9230_1 or STR.CHOICE_TITLE_9230_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9258, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9258_1 or STR.CHOICE_TITLE_9258_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9260, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9260_1 or STR.CHOICE_TITLE_9260_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9269, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9269_1 or STR.CHOICE_TITLE_9269_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9282, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9282_1 or STR.CHOICE_TITLE_9282_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9305, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9305_1 or STR.CHOICE_TITLE_9305_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9306, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9306_1 or STR.CHOICE_TITLE_9306_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9314, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9314_1 or STR.CHOICE_TITLE_9314_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9320, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9320_1 or STR.CHOICE_TITLE_9320_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9373, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9373_1 or STR.CHOICE_TITLE_9373_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9375, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9375_1 or STR.CHOICE_TITLE_9375_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9378, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9378_1 or STR.CHOICE_TITLE_9378_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9392, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9378_1 or STR.CHOICE_TITLE_9378_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9382, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9382_1 or STR.CHOICE_TITLE_9382_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9396, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9396_1 or STR.CHOICE_TITLE_9396_2)
	elseif arg_85_5 ~= nil and (arg_85_1._card:isSkillAtIndex(9480, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(9481, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9480_1 or STR.CHOICE_TITLE_9480_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9485, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9485_1 or STR.CHOICE_TITLE_9485_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9489, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.check
		var_85_1 = Str(STR.CHOICE_TITLE_9489)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9497, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9497_1 or STR.CHOICE_TITLE_9497_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9518, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9518_1 or STR.CHOICE_TITLE_9518_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9523, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9523_1 or STR.CHOICE_TITLE_9523_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9552, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.check_ignore_cancel
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_9552), #B.filterAdjustCards(arg_85_3, true))
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9556, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9556_1 or STR.CHOICE_TITLE_9556_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9563, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9563_1 or STR.CHOICE_TITLE_9563_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9593, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9593_1 or STR.CHOICE_TITLE_9593_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9600, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9600_1 or STR.CHOICE_TITLE_9600_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9614, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9614_1 or STR.CHOICE_TITLE_9614_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9615, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9615_1 or STR.CHOICE_TITLE_9615_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9638, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9638_1 or STR.CHOICE_TITLE_9638_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9712, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9712_1 or STR.CHOICE_TITLE_9712_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9721, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9721_1 or STR.CHOICE_TITLE_9721_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9733, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9733_1 or STR.CHOICE_TITLE_9733_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9739, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9739_1 or STR.CHOICE_TITLE_9739_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9763, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_2 == nil and STR.CHOICE_TITLE_9763_1 or STR.CHOICE_TITLE_9763_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9768, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = string.format(Str(STR.CHOICE_TITLE_9768), Data._skillInfo[9768]._val[1])
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9785, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9785_1 or STR.CHOICE_TITLE_9785_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9786, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9786_1 or STR.CHOICE_TITLE_9786_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9815, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9815_1 or STR.CHOICE_TITLE_9815_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9841, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9841_1 or STR.CHOICE_TITLE_9841_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9851, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9851_1 or STR.CHOICE_TITLE_9851_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9867, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9867_1 or STR.CHOICE_TITLE_9867_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9916, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9916_1 or STR.CHOICE_TITLE_9916_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9917, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9917_1 or STR.CHOICE_TITLE_9917_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9918, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9918_1 or STR.CHOICE_TITLE_9918_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9934, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9934_1 or STR.CHOICE_TITLE_9934_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9944, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		local var_85_9 = Data._skillInfo[9944]

		var_85_0 = BattleListDialog.Mode.choice

		if #B.filterInNatureCards(arg_85_3, var_85_9._refCards[1]) > 0 or #B.filterInNatureCards(arg_85_3, var_85_9._refCards[2]) > 0 then
			var_85_1 = Str(STR.CHOICE_TITLE_9944_1)
		else
			var_85_1 = Str(STR.CHOICE_TITLE_9944_2)
			var_85_2 = true
		end
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9956, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9956_1 or STR.CHOICE_TITLE_9956_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9965, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9965_1 or STR.CHOICE_TITLE_9965_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9960, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9960_1 or STR.CHOICE_TITLE_9960_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9983, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9983_1 or STR.CHOICE_TITLE_9983_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9984, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_9984_1 or STR.CHOICE_TITLE_9984_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13002, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13002_1 or STR.CHOICE_TITLE_13002_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13039, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5539_1 or STR.CHOICE_TITLE_5539_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13044, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(STR.CHOICE_TITLE_4821)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13045, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(STR.CHOICE_TITLE_4821)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13054, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13054_1 or STR.CHOICE_TITLE_13054_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13068, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13068_1 or STR.CHOICE_TITLE_13068_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13072, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13072_1 or STR.CHOICE_TITLE_13072_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13155, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13155_1 or STR.CHOICE_TITLE_13155_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13156, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13156_1 or STR.CHOICE_TITLE_13156_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13157, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13157_1 or STR.CHOICE_TITLE_13157_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13165, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13165_1 or STR.CHOICE_TITLE_13165_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13168, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13168_1 or STR.CHOICE_TITLE_13168_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13185, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13185_1 or STR.CHOICE_TITLE_13185_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13218, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13218_1 or STR.CHOICE_TITLE_13218_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13220, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13220_1 or STR.CHOICE_TITLE_13220_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13221, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13220_1 or STR.CHOICE_TITLE_13220_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13275, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13276, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.exchange
		var_85_1 = Str(STR.CHOICE_TITLE_EXCHANGE)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13296, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13296_1 or STR.CHOICE_TITLE_13296_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13318, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13318_1 or STR.CHOICE_TITLE_13318_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13321, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13321_1 or STR.CHOICE_TITLE_13321_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13330, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13330_1 or STR.CHOICE_TITLE_13330_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13332, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13332_1 or STR.CHOICE_TITLE_13332_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13365, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13365_1 or STR.CHOICE_TITLE_13365_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13367, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13367_1 or STR.CHOICE_TITLE_13367_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13373, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13373_1 or STR.CHOICE_TITLE_13373_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13380, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13380_1 or STR.CHOICE_TITLE_13380_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13398, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13398_1 or STR.CHOICE_TITLE_13398_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13401, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13401_1 or STR.CHOICE_TITLE_13401_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13405, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13405_1 or STR.CHOICE_TITLE_13405_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13408, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13408_1 or STR.CHOICE_TITLE_13408_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13411, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13411_1 or STR.CHOICE_TITLE_13411_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13430, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13430_1 or STR.CHOICE_TITLE_13430_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13432, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13432_1 or STR.CHOICE_TITLE_13432_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13452, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13452_1 or STR.CHOICE_TITLE_13452_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13468, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13468_1 or STR.CHOICE_TITLE_13468_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13538, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13538_1 or STR.CHOICE_TITLE_13538_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13552, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13552_1 or STR.CHOICE_TITLE_13552_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13553, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13553_1 or STR.CHOICE_TITLE_13553_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13572, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13572_1 or STR.CHOICE_TITLE_13572_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13602, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13602_1 or STR.CHOICE_TITLE_13602_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13607, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13607_1 or STR.CHOICE_TITLE_13607_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13576, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice

		local var_85_10 = Data._skillInfo[13576]
		local var_85_11 = B.filterFirstCards(arg_85_0._player._pileCards, 3)
		local var_85_12 = arg_85_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(var_85_11, var_85_10._refCards[2]))

		var_85_1 = Str(arg_85_6 == nil and (#var_85_12 > 0 and STR.CHOICE_TITLE_4728_1_1 or STR.CHOICE_TITLE_4728_1_2) or STR.CHOICE_TITLE_4728_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13618, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13618_1 or STR.CHOICE_TITLE_13618_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13626, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13626_1 or STR.CHOICE_TITLE_13626_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13697, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(STR.CHOICE_TITLE_4821)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13703, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13703_1 or STR.CHOICE_TITLE_13703_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13710, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13710_1 or STR.CHOICE_TITLE_13710_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13719, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.exchange
		var_85_1 = Str(STR.CHOICE_TITLE_EXCHANGE)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13764, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13764_1 or STR.CHOICE_TITLE_13764_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13766, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13766_1 or STR.CHOICE_TITLE_13766_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13767, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13767_1 or STR.CHOICE_TITLE_13767_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13792, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13792_1 or STR.CHOICE_TITLE_13792_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13793, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13793_1 or STR.CHOICE_TITLE_13793_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13847, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13847_1 or STR.CHOICE_TITLE_13847_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13959, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13959_1 or STR.CHOICE_TITLE_13959_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13995, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_13995_1 or STR.CHOICE_TITLE_13995_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14020, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14020_1 or STR.CHOICE_TITLE_14020_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14047, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14047_1 or STR.CHOICE_TITLE_14047_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14163, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14163_1 or STR.CHOICE_TITLE_14163_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14176, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14176_1 or STR.CHOICE_TITLE_14176_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14185, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14185_1 or STR.CHOICE_TITLE_14185_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14337, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14337_1 or STR.CHOICE_TITLE_14337_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14411, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14411_1 or STR.CHOICE_TITLE_14411_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14441, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14441_1 or STR.CHOICE_TITLE_14441_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14474, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14474_1 or STR.CHOICE_TITLE_14474_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14534, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14534_1 or STR.CHOICE_TITLE_14534_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14561, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14561_1 or STR.CHOICE_TITLE_14561_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14570, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14570_1 or STR.CHOICE_TITLE_14570_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14579, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14579_1 or STR.CHOICE_TITLE_14579_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14701, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn tối đa 2 quái thú trên sân để hiến tế"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14709, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá Phép/Bẫy trên tay đưa vào Mộ"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14703, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 Phù Thủy hệ Ám trên sân để hiến tế"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14704, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = "Chọn 1 lá Luyện Hồn Tông từ Bộ Bài lên tay"
	elseif arg_85_5 ~= nil and (arg_85_1._card:isSkillAtIndex(14698, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(14634, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(14678, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(14684, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(14685, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(14687, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) or arg_85_1._card:isSkillAtIndex(14689, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3))) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = (STR.CHOICE_TITLE_CARD and Str(STR.CHOICE_TITLE_CARD)) or "Chọn 1 lá bài"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14588, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14588_1 or STR.CHOICE_TITLE_14588_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14598, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14598_1 or STR.CHOICE_TITLE_14598_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14604, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_14604_1 or STR.CHOICE_TITLE_14604_2)
	elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkills({
		4100
	}) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4100_1 or STR.CHOICE_TITLE_4100_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9694, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(STR.CHOICE_TITLE_9694)
	elseif arg_85_1._card._status == BattleData.CardStatus.grave and arg_85_1._card:hasSkills({
		4157
	}) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_4157_1 or STR.CHOICE_TITLE_4157_2)
	elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkills({
		5104
	}) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_5104_1 or STR.CHOICE_TITLE_5104_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7234, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7234_1 or STR.CHOICE_TITLE_7234_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7244, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7244_1 or STR.CHOICE_TITLE_7244_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7309, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7309_1 or STR.CHOICE_TITLE_7309_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7310, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7310_1 or STR.CHOICE_TITLE_7310_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7328, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7328_1 or STR.CHOICE_TITLE_7328_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7336, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7336_1 or STR.CHOICE_TITLE_7336_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7337, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7337_1 or STR.CHOICE_TITLE_7337_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7338, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7338_1 or STR.CHOICE_TITLE_7338_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7365, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7365_1 or STR.CHOICE_TITLE_7365_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7374, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7374_1 or STR.CHOICE_TITLE_7374_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7380, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7380_1 or STR.CHOICE_TITLE_7380_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7404, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7404_1 or STR.CHOICE_TITLE_7404_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7408, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7408_1 or STR.CHOICE_TITLE_7408_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7429, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7429_1 or STR.CHOICE_TITLE_7429_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7433, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7433_1 or STR.CHOICE_TITLE_7433_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7454, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7454_1 or STR.CHOICE_TITLE_7454_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7534, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7534_1 or STR.CHOICE_TITLE_7534_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7551, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7551_1 or STR.CHOICE_TITLE_7551_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7566, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7566_1 or STR.CHOICE_TITLE_7566_2)
	elseif arg_85_1._card:hasSkillFast(7574) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7574_1 or STR.CHOICE_TITLE_7574_2)
	elseif arg_85_1._card:hasSkillFast(7578) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7578_1 or STR.CHOICE_TITLE_7578_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7582, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7582_1 or STR.CHOICE_TITLE_7582_2)
	elseif arg_85_1._card:hasSkillFast(7628) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_2 == nil and STR.CHOICE_TITLE_7628_1 or STR.CHOICE_TITLE_7628_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7635, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7635_1 or STR.CHOICE_TITLE_7635_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7640, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7640_1 or STR.CHOICE_TITLE_7640_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7646, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7646_1 or STR.CHOICE_TITLE_7646_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7669, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7669_1 or STR.CHOICE_TITLE_7669_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7686, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7686_1 or STR.CHOICE_TITLE_7686_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7687, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7687_1 or STR.CHOICE_TITLE_7687_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7705, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7705_1 or STR.CHOICE_TITLE_7705_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7706, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7706_1 or STR.CHOICE_TITLE_7706_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7722, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7722_1 or STR.CHOICE_TITLE_7722_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14735, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = arg_85_6 == nil and "Chọn 1 quái thú \"Tiên nghịch\" từ trên tay đưa vào Mộ" or "Chọn 1 quái thú \"Tiên nghịch\" từ Bộ bài lên tay"
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7733, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7733_1 or STR.CHOICE_TITLE_7733_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7742, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7742_1 or STR.CHOICE_TITLE_7742_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7772, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7772_1 or STR.CHOICE_TITLE_7772_2)
	elseif arg_85_1._card:hasSkillFast(7774) and arg_85_1._card._status == BattleData.CardStatus.hand then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_2 == nil and STR.CHOICE_TITLE_7774_1 or STR.CHOICE_TITLE_7774_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7792, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7792_1 or STR.CHOICE_TITLE_7792_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7794, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7794_1 or STR.CHOICE_TITLE_7794_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7818, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7818_1 or STR.CHOICE_TITLE_7818_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7819, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7819_1 or STR.CHOICE_TITLE_7819_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7828, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_7828_1 or STR.CHOICE_TITLE_7828_2)
	elseif arg_85_1._card:hasSkills({
		8056
	}) and arg_85_1._card._status == BattleData.CardStatus.show then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8056_1 or STR.CHOICE_TITLE_8056_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8077, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8077_1 or STR.CHOICE_TITLE_8077_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8082, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8082_1 or STR.CHOICE_TITLE_8082_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8083, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8083_1 or STR.CHOICE_TITLE_8083_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8084, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8084_1 or STR.CHOICE_TITLE_8084_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8094, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8094_1 or STR.CHOICE_TITLE_8094_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8145, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8094_1 or STR.CHOICE_TITLE_8094_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8111, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8111_1 or STR.CHOICE_TITLE_8111_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8123, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8123_1 or STR.CHOICE_TITLE_8123_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8124, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8124_1 or STR.CHOICE_TITLE_8124_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8126, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8126_1 or STR.CHOICE_TITLE_8126_2)
	elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(8131, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
		var_85_0 = BattleListDialog.Mode.choice
		var_85_1 = Str(arg_85_6 == nil and STR.CHOICE_TITLE_8131_1 or STR.CHOICE_TITLE_8131_2)
	else
		local var_85_13, var_85_14 = arg_85_1._card:hasSkills({
			3073,
			3248,
			3331,
			3344,
			3365,
			3406,
			3428,
			3480,
			3573,
			3594,
			3707,
			3726,
			3735,
			3741,
			3768,
			3774,
			3775,
			3901,
			3912,
			3935,
			3937,
			3943,
			4117,
			4169,
			4170,
			4174,
			4205,
			4213,
			4238,
			4262,
			4263,
			4288,
			4302,
			4367,
			4413,
			4416,
			4430,
			4436,
			4443,
			4445,
			4463,
			4464,
			4490,
			4495,
			4507,
			4519,
			4532,
			4534,
			4559,
			4644,
			4645,
			4653,
			4655,
			4665,
			4674,
			4684,
			4723,
			4747,
			4750,
			4771,
			4783,
			4816,
			5049,
			5067,
			5107,
			5127,
			5156,
			5191,
			5193,
			5237,
			5363,
			5382,
			5403,
			5410,
			5443,
			6274,
			6338,
			6436,
			6437,
			6440,
			6451,
			6452,
			6454,
			6465,
			6476,
			6509,
			6510,
			6511,
			6549,
			6579,
			6598,
			6631,
			6673,
			6675,
			6707,
			6810,
			6894,
			6923,
			6934,
			6946,
			7192,
			7235,
			8018,
			8019,
			8046
		})

		if var_85_13 then
			var_85_0 = BattleListDialog.Mode.choice
			var_85_1 = Str(STR["CHOICE_TITLE_" .. var_85_14[1]._id .. (arg_85_6 == nil and "_1" or "_2")])
		else
			var_85_0 = BattleListDialog.Mode.choice

			if arg_85_4 == 0 then
				var_85_1 = Str(STR.CHOICE_TITLE_CHOICE_0)
			elseif arg_85_1._card:hasSkillFast(4722) then
				var_85_1 = string.format(Str(arg_85_4 == 2 and STR.CHOICE_TITLE_4722_1 or STR.CHOICE_TITLE_4722_2))
			elseif arg_85_1._card:hasSkills({
				3866,
				4350,
				4384,
				4390,
				4408,
				4424,
				4425,
				4510,
				4558,
				4689,
				4701,
				4730,
				4853,
				4870,
				4939,
				4943,
				5204,
				5267,
				5309,
				5400,
				6528,
				6684,
				2352,
				2354,
				2384,
				2404,
				2431,
				2878,
				9067,
				9142,
				7199,
				7305,
				8071
			}) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4458, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(4797, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5283, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkills({
				5284,
				6833
			}) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5285, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) and arg_85_4 == 2 then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkills({
				5324
			}) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
				var_85_2 = true
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5393, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5447, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkillFast(5517) and arg_85_4 == 2 then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5570, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkillFast(5595) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5641, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkillFast(5642) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5650, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5651, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkillFast(5652) and arg_85_4 == 2 then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(5653, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkillFast(5656) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6468, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.board and arg_85_1._card:hasSkills({
				6497,
				6605
			}) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6860, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_4 == 2 and arg_85_1._card:hasSkills({
				6558
			}) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(6984, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7555, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7556, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkillFast(7644) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7681, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7682, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7735, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7736, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_1._card._status == BattleData.CardStatus.hand and arg_85_1._card:hasSkillFast(7737) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7744, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX_7744), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7767, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7776, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(7822, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2113, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2142, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2310, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2807, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2879, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2929, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(2966, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9287, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9288, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9289, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9330, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9343, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9287, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9288, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9289, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9419, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9578, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9580, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9581, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9701, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9757, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9758, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9865, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(9886, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13009, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13094, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13103, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13106, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13138, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13147, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13149, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13178, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13182, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13301, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13311, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13370, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13371, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13444, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13465, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13596, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13599, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13614, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13619, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13635, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13661, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13662, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13701, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13702, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13733, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13815, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13838, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13868, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13870, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13886, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13917, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13925, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13926, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13933, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13962, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(13994, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14001, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14010, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14015, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14018, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14097, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14098, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14125, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14143, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14154, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14158, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14174, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14201, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14202, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14224, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14251, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14260, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14261, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14302, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14308, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14412, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14418, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14452, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14489, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14528, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			elseif arg_85_5 ~= nil and arg_85_1._card:isSkillAtIndex(14591, math.floor(arg_85_5 / BattleData.ChoiceId.stage_3)) then
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE_MAX), arg_85_4)
			else
				var_85_1 = string.format(Str(STR.CHOICE_TITLE_CHOICE), arg_85_4 or 1)
			end
		end
	end

	if arg_85_1 and arg_85_1._card and arg_85_1._card:hasSkills({
		6401
	}) and arg_85_1._card._status == BattleData.CardStatus.board then
		arg_85_3 = arg_85_0:uiRandomTable(arg_85_3, #arg_85_3)
	end

	local var_85_15 = BattleListDialog.create(arg_85_0._battleUi, arg_85_3, var_85_0, var_85_1, arg_85_0, arg_85_1._card)

	var_85_15._choiceBase = arg_85_5 or arg_85_1._card:hasSkills({
		3202,
		3361,
		3363,
		3368,
		3391,
		3456,
		3468,
		3470,
		3481,
		3670,
		3809,
		3822,
		3834,
		3914,
		3919,
		6321,
		6333,
		6484,
		6559,
		6598,
		6650,
		6691,
		6692,
		20336,
		6754,
		6882,
		6883,
		6897,
		2406
	}) and 3 or arg_85_1._card:hasSkills({
		3492,
		3606,
		3892,
		14625
	}) and 2 or 1
	var_85_15._choiceParam = arg_85_6
	var_85_15._alreadySatisfied = var_85_2

	var_85_15:setChoiceFunction(function(arg_86_0)
		return arg_85_0:checkChoiceGrave(arg_86_0, arg_85_1, arg_85_2, arg_85_4)
	end, function(arg_87_0)
		return arg_85_0:onChoiceGrave(arg_87_0, arg_85_1, arg_85_2)
	end, function(arg_88_0)
		return arg_85_0:cancelChoiceGrave(arg_88_0, arg_85_1, arg_85_2)
	end)
	if arg_85_6 == "ft_mje_20761_tribute" and var_85_15.updateView then
		var_85_15:updateView()
	end
	var_85_15:show()

	arg_85_0._battleUi._choiceGraveDialog = var_85_15
end

function var_0_0.onChoiceGrave(arg_89_0, arg_89_1, arg_89_2, arg_89_3)
	local var_89_0 = arg_89_1:getSelectedCards()

	arg_89_0._battleUi._choiceGraveDialog = nil

	if arg_89_2._card._status ~= BattleData.CardStatus.leave then
		arg_89_2:setVisible(true)
	end

	local var_89_1 = 0

	if arg_89_1 and arg_89_1._mode ~= nil and BattleListDialog and BattleListDialog.Mode and BattleListDialog.Mode.sync ~= nil and arg_89_1._mode == BattleListDialog.Mode.sync then
		local syncCard = arg_89_1._choiceParam
		if syncCard then
			local syncCands = arg_89_0._player:getSyncCandidatesByTriggerCard(syncCard, arg_89_2._card)
			var_89_1 = B.getChoiceByCandidatePos(syncCands, var_89_0)
			if arg_89_1._choiceBase and arg_89_1._choiceBase % 10 == 0 then
				var_89_1 = var_89_1 * 100
			end
		end
		if arg_89_2._card._status == BattleData.CardStatus.rare and arg_89_1._choiceBase and arg_89_2._card:isSkillAtIndex(3851, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
			return arg_89_0:showChoicePos(arg_89_2, arg_89_3, nil, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase, {
				arg_89_2._card
			}, B.filterBoardCards(arg_89_0._player._boardCards, var_89_0), BattlePosDialog.Mode.sync)
		end
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
		})
	end

	if arg_89_1._choiceBase and arg_89_2._card:isSkillAtIndex(14764, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local id1 = (var_89_0 and var_89_0[1]) and var_89_0[1]._id or 0
		local id2 = (var_89_0 and var_89_0[2]) and var_89_0[2]._id or 0
		local thirdCard = (var_89_0 and var_89_0[3]) or (arg_89_3 ~= nil and arg_89_3._card) or nil
		local var_choice = id2 * BattleData.UseCardId.id_group + id1

		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = thirdCard,
			_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
		})
	end

	-- Dragon Ball skills multi-choice (20109, 20113, 20081, 20086, 20087)
	if arg_89_1._choiceBase and (arg_89_2._card:isSkillAtIndex(20109, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20113, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20081, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card._infoId == 21165 or arg_89_2._card._infoId == 21166 or arg_89_2._card:hasSkillFast(20086) or arg_89_2._card:hasSkillFast(20087)) then
		local id1 = (var_89_0 and var_89_0[1]) and var_89_0[1]._id or 0
		local id2 = (var_89_0 and var_89_0[2]) and var_89_0[2]._id or 0
		local thirdCard = (var_89_0 and var_89_0[3]) or (arg_89_3 ~= nil and arg_89_3._card) or nil
		local var_choice = id2 * BattleData.UseCardId.id_group + id1
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = thirdCard,
			_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
		})
	end

	-- Dragon Ball skill 20080 two-stage choice (discard hand -> search deck)
	if arg_89_1._choiceBase and arg_89_2._card:isSkillAtIndex(20080, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		if arg_89_1._choiceParam == "discard_hand" then
			if var_89_0 and #var_89_0 > 0 then
				arg_89_2._card._dbDiscardHandId = var_89_0[1]._id
			end
			local deckCands = {}
			for _, c in ipairs(arg_89_0._player:getBattleCards("P")) do
				if c:isKeyword(306) then
					table.insert(deckCands, c)
				end
			end
			if #deckCands > 0 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, deckCands, 1, arg_89_1._choiceBase, "search_deck")
			end
		end

		local handId = arg_89_2._card._dbDiscardHandId or 0
		local deckId = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
		arg_89_2._card._dbDiscardHandId = nil
		local var_choice = deckId * BattleData.UseCardId.id_group + handId

		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
		})
	end

	-- Tel'Annas skills (20232, 20233)
	if arg_89_1._choiceBase then
		local telIdx = math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)
		if arg_89_1._choiceParam == "tel_discard_hand" or arg_89_1._choiceParam == "tel_stage2" or (telIdx > 0 and arg_89_2._card:isSkillAtIndex(20233, telIdx)) then
			if arg_89_1._choiceParam == "tel_discard_hand" then
				arg_89_2._card._telStage1Id = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				local stage2Cands = B and B.getTelAnnas20233DeckCands and B.getTelAnnas20233DeckCands(arg_89_0._player) or {}
				if #stage2Cands > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, "tel_stage2")
				end
				local s1 = arg_89_2._card._telStage1Id or 0
				arg_89_2._card._telStage1Id = nil
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = s1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
					_extra = { [9] = { s1, 0 } }
				})
			else
				local s1 = arg_89_2._card._telStage1Id or 0
				local s2 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				arg_89_2._card._telStage1Id = nil
				local var_choice = s2 * BattleData.UseCardId.id_group + s1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
					_extra = { [9] = { s1, s2 } }
				})
			end
		elseif arg_89_1._choiceParam == "tel_hand_summon" or (telIdx > 0 and arg_89_2._card:isSkillAtIndex(20232, telIdx)) or (telIdx == 0 and arg_89_2._card:hasSkillFast(20232))
			or arg_89_2._card:isSkillAtIndex(20241, telIdx) or arg_89_2._card:hasSkillFast(20241)
			or arg_89_2._card:isSkillAtIndex(20242, telIdx) or arg_89_2._card:hasSkillFast(20242)
			or arg_89_1._choiceParam == "pvz_20241_deck"
			or arg_89_1._choiceParam == "pvz_20571_oppo" then
			local targetCard = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local chVal = targetCard and targetCard._id or 0
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = targetCard,
				_choice = chVal * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif arg_89_1._choiceParam == "ft_erza_armor" or arg_89_2._card:isSkillAtIndex(20393, telIdx) then
			local targetArmor = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local var_choice = targetArmor and targetArmor._id or 0
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = targetArmor or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif arg_89_1._choiceParam == "ft_erza_hand" or arg_89_1._choiceParam == "ft_erza_deck" or arg_89_2._card:isSkillAtIndex(20394, telIdx) then
			if arg_89_1._choiceParam == "ft_erza_hand" then
				arg_89_2._card._erzaStage1Id = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				local stage2Cands = B.getErza20394DeckTargets(arg_89_0._player)
				if #stage2Cands > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, "ft_erza_deck")
				end
				local s1 = arg_89_2._card._erzaStage1Id or 0
				arg_89_2._card._erzaStage1Id = nil
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = s1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			else
				local s1 = arg_89_2._card._erzaStage1Id or 0
				local s2 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				arg_89_2._card._erzaStage1Id = nil
				local var_choice = s2 * BattleData.UseCardId.id_group + s1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			end
		elseif arg_89_2._card:isSkillAtIndex(20407, telIdx) or arg_89_2._card:hasSkillFast(20407) then
			if arg_89_1._choiceParam == "ft_wendy40804_w" then
				local wendyCard = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
				arg_89_2._card._wendy40804Stage1Id = wendyCard and wendyCard._id or 0
				local stage2Cands = B.getWendy40804DragonCands(arg_89_0._player, wendyCard)
				if #stage2Cands > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, "ft_wendy40804_d")
				end
				local s1 = arg_89_2._card._wendy40804Stage1Id or 0
				arg_89_2._card._wendy40804Stage1Id = nil
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = s1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			else
				local s1 = arg_89_2._card._wendy40804Stage1Id or 0
				local s2 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				arg_89_2._card._wendy40804Stage1Id = nil
				local var_choice = s2 * BattleData.UseCardId.id_group + s1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			end
		elseif arg_89_1._choiceParam == "ft_minerva_hand" then
			local picks = var_89_0 or {}
			local h1 = picks[1] and picks[1]._id or 0
			arg_89_2._card._ftMinerva20430Ids = { h1, 0 }
			local stage2Cands = B.getMinerva20430YakumaCands(arg_89_0._player)
			if #stage2Cands > 0 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, "ft_minerva_yakuma")
			end
			arg_89_2._card._ftMinerva20430Ids = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = h1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [2] = { h1, 0 } }
			})
		elseif arg_89_1._choiceParam == "ft_minerva_yakuma" then
			local handIds = arg_89_2._card._ftMinerva20430Ids or {}
			arg_89_2._card._ftMinerva20430Ids = nil
			local h1 = handIds[1] or 0
			local yPick = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local yId = yPick and yPick._id or 0
			arg_89_2._card._ftMinerva20430Ids = { h1, yId }
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = yPick or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = h1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [2] = { h1, yId } }
			})
		elseif arg_89_1._choiceParam == "ft_20421_board" or arg_89_1._choiceParam == "ft_20424_sac" or arg_89_1._choiceParam == "ft_20426_t1" or arg_89_1._choiceParam == "ft_20445_sac" then
			local stage2Map = {
				ft_20421_board = { key = "_ft20421Stage1Id", fn = B.getTinhLinhHandGraveCands, tag = "ft_20421_hand_gy" },
				ft_20424_sac = { key = "_ft20424Stage1Id", fn = B.getZodiacGate20424DeckCands, tag = "ft_20424_deck" },
				ft_20426_t1 = { key = "_ft20426Stage1Id", fn = B.getEmblem30611DonateTarget2Cands, tag = "ft_20426_t2" },
				ft_20445_sac = { key = "_ft20445Stage1Id", fn = B.getJupiter20445DestroyCands, tag = "ft_20445_destroy" }
			}
			local cfg = stage2Map[arg_89_1._choiceParam]
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			arg_89_2._card[cfg.key] = s1Card and s1Card._id or 0
			local stage2Cands = cfg.fn(arg_89_0._player, s1Card)
			if #stage2Cands > 0 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, cfg.tag)
			end
			arg_89_2._card[cfg.key] = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = (s1Card and s1Card._id or 0) * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif arg_89_1._choiceParam == "ft_sorano_20436_oppo" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			arg_89_2._card._ft20436Stage1Id = s1Card and s1Card._id or 0
			local stage2Cands = B.getSorano20436HandCands(arg_89_0._player, arg_89_2._card)
			if #stage2Cands > 0 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, "ft_sorano_20436_hand")
			end
			arg_89_2._card._ft20436Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = (s1Card and s1Card._id or 0) * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif arg_89_1._choiceParam == "ft_20421_hand_gy" or arg_89_1._choiceParam == "ft_20424_deck" or arg_89_1._choiceParam == "ft_20426_t2" or arg_89_1._choiceParam == "ft_sorano_20436_hand" or arg_89_1._choiceParam == "ft_20445_destroy" then
			local keyMap = { ft_20421_hand_gy = "_ft20421Stage1Id", ft_20424_deck = "_ft20424Stage1Id", ft_20426_t2 = "_ft20426Stage1Id", ft_sorano_20436_hand = "_ft20436Stage1Id", ft_20445_destroy = "_ft20445Stage1Id" }
			local sKey = keyMap[arg_89_1._choiceParam]
			local s1 = arg_89_2._card[sKey] or 0
			local s2 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
			arg_89_2._card[sKey] = nil
			local var_choice = s2 * BattleData.UseCardId.id_group + s1
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif arg_89_1._choiceParam == "ft_20423_ss" or arg_89_1._choiceParam == "ft_happy_20435" or arg_89_1._choiceParam == "ft_sorano_20438" or arg_89_1._choiceParam == "ft_sorano_20439" or arg_89_1._choiceParam == "ft_virgo_20442" or arg_89_1._choiceParam == "ft_irene_20458_sac" or arg_89_2._card:isSkillAtIndex(20257, telIdx) or arg_89_2._card:isSkillAtIndex(20259, telIdx) or arg_89_2._card:isSkillAtIndex(20260, telIdx) or arg_89_2._card:isSkillAtIndex(20268, telIdx) or arg_89_2._card:isSkillAtIndex(20271, telIdx) or arg_89_2._card:isSkillAtIndex(20281, telIdx) or arg_89_2._card:isSkillAtIndex(20286, telIdx) or arg_89_2._card:isSkillAtIndex(20289, telIdx) or arg_89_2._card:isSkillAtIndex(20297, telIdx) or arg_89_2._card:isSkillAtIndex(20310, telIdx) or arg_89_2._card:isSkillAtIndex(20311, telIdx) or arg_89_2._card:isSkillAtIndex(20317, telIdx) or arg_89_2._card:isSkillAtIndex(20319, telIdx) or arg_89_2._card:isSkillAtIndex(20321, telIdx) or arg_89_2._card:isSkillAtIndex(20328, telIdx) or arg_89_2._card:isSkillAtIndex(20329, telIdx) or arg_89_2._card:isSkillAtIndex(20332, telIdx) or arg_89_2._card:isSkillAtIndex(20333, telIdx) or arg_89_2._card:isSkillAtIndex(20335, telIdx) or arg_89_2._card:isSkillAtIndex(20338, telIdx) or arg_89_2._card:isSkillAtIndex(20339, telIdx) or arg_89_2._card:isSkillAtIndex(20341, telIdx) or arg_89_2._card:isSkillAtIndex(20342, telIdx) or arg_89_2._card:isSkillAtIndex(20344, telIdx) or arg_89_2._card:isSkillAtIndex(20349, telIdx) or arg_89_2._card:isSkillAtIndex(20352, telIdx) or arg_89_2._card:isSkillAtIndex(20353, telIdx) or arg_89_2._card:isSkillAtIndex(20355, telIdx) or arg_89_2._card:isSkillAtIndex(20356, telIdx) or arg_89_2._card:isSkillAtIndex(20357, telIdx) or arg_89_2._card:isSkillAtIndex(20360, telIdx) or arg_89_2._card:isSkillAtIndex(20362, telIdx) or arg_89_2._card:isSkillAtIndex(20364, telIdx) or arg_89_2._card:isSkillAtIndex(20365, telIdx) or arg_89_2._card:isSkillAtIndex(20366, telIdx) or arg_89_2._card:isSkillAtIndex(20367, telIdx) or arg_89_2._card:isSkillAtIndex(20370, telIdx) or arg_89_2._card:isSkillAtIndex(20371, telIdx) or arg_89_2._card:isSkillAtIndex(20372, telIdx) or arg_89_2._card:isSkillAtIndex(20396, telIdx) or arg_89_2._card:isSkillAtIndex(20397, telIdx) or arg_89_2._card:isSkillAtIndex(20399, telIdx) or arg_89_2._card:isSkillAtIndex(20402, telIdx) or arg_89_2._card:isSkillAtIndex(20412, telIdx) or arg_89_2._card:isSkillAtIndex(20422, telIdx) or arg_89_2._card:isSkillAtIndex(20423, telIdx) or arg_89_2._card:isSkillAtIndex(20425, telIdx) or arg_89_2._card:isSkillAtIndex(20435, telIdx) or arg_89_2._card:isSkillAtIndex(20438, telIdx) or arg_89_2._card:isSkillAtIndex(20439, telIdx) or arg_89_2._card:isSkillAtIndex(20442, telIdx) or arg_89_2._card:isSkillAtIndex(20458, telIdx) then
			local targetCard = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local chVal = targetCard and targetCard._id or 0
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = targetCard,
				_choice = chVal * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif arg_89_1._choiceParam == "mc_20551_discard" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._mc20551Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getFox20551SpellCands(arg_89_0._player), 1, arg_89_1._choiceBase or 0, "mc_20551_spell")
		elseif arg_89_1._choiceParam == "mc_20551_spell" then
			local s1Id = arg_89_2._card._mc20551Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._mc20551Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "sangen_20468_search" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._sangen20468Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getSangenSummoning20468DiscardCands(arg_89_0._player, s1Card), 1, arg_89_1._choiceBase or 0, "sangen_20468_discard")
		elseif arg_89_1._choiceParam == "sangen_20468_discard" then
			local s1Id = arg_89_2._card._sangen20468Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._sangen20468Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "tenpai_20498_deck" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._tenpai20498Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getTrident20498OppoFieldCands(arg_89_0._player), 1, arg_89_1._choiceBase or 0, "tenpai_20498_oppo")
		elseif arg_89_1._choiceParam == "tenpai_20498_oppo" then
			local s1Id = arg_89_2._card._tenpai20498Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._tenpai20498Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "ft_miraj_20635_deck" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._ftMiraj20635Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getMiraJaneSeilah20635OppoSTCands(arg_89_0._player), 1, arg_89_1._choiceBase or 0, "ft_miraj_20635_st")
		elseif arg_89_1._choiceParam == "ft_miraj_20635_st" then
			local s1Id = arg_89_2._card._ftMiraj20635Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._ftMiraj20635Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "maliss_heartscrypter_20725_leave" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._maliss20725Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getHeartsCrypter20725OppoCands(arg_89_0._player, arg_89_2._card), 1, arg_89_1._choiceBase or 0, "maliss_heartscrypter_20725_oppo")
		elseif arg_89_1._choiceParam == "maliss_heartscrypter_20725_oppo" then
			local s1Id = arg_89_2._card._maliss20725Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._maliss20725Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "maliss_mirror_20735_oppo" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._maliss20735Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getMirror20735SelfCands(arg_89_0._player), 1, arg_89_1._choiceBase or 0, "maliss_mirror_20735_hb")
		elseif arg_89_1._choiceParam == "maliss_mirror_20735_hb" then
			local s1Id = arg_89_2._card._maliss20735Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._maliss20735Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "maliss_mirror_20736_gy" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._maliss20736Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getMirror20736SearchCands(arg_89_0._player, s1Card), 1, arg_89_1._choiceBase or 0, "maliss_mirror_20736_deck")
		elseif arg_89_1._choiceParam == "maliss_mirror_20736_deck" then
			local s1Id = arg_89_2._card._maliss20736Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._maliss20736Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "maliss_chessycat_20753_gy" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._maliss20753Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getChessyCat20753DeckCands(arg_89_0._player), 1, arg_89_1._choiceBase or 0, "maliss_chessycat_20753_deck")
		elseif arg_89_1._choiceParam == "maliss_chessycat_20753_deck" then
			local s1Id = arg_89_2._card._maliss20753Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._maliss20753Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "paleo_20794_field" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._paleo20794Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getPaleoDinomischus20794HandCands(arg_89_0._player, arg_89_2._card), 1, arg_89_1._choiceBase or 0, "paleo_20794_hand")
		elseif arg_89_1._choiceParam == "paleo_20794_hand" then
			local s1Id = arg_89_2._card._paleo20794Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._paleo20794Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "paleo_20818_st" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._paleo20818Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getPaleoCambroraster20818DeckCands(arg_89_0._player), 1, arg_89_1._choiceBase or 0, "paleo_20818_deck")
		elseif arg_89_1._choiceParam == "paleo_20818_deck" then
			local s1Id = arg_89_2._card._paleo20818Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._paleo20818Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "paleo_20833_oppo" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._paleo20833Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getPaleoIchthyostega20833DeckCands(arg_89_0._player), 1, arg_89_1._choiceBase or 0, "paleo_20833_deck")
		elseif arg_89_1._choiceParam == "paleo_20833_deck" then
			local s1Id = arg_89_2._card._paleo20833Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._paleo20833Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "paleo_20835_gy" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._paleo20835Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getPaleoEcosystem20835HandCands(arg_89_0._player, s1Card), 1, arg_89_1._choiceBase or 0, "paleo_20835_hand")
		elseif arg_89_1._choiceParam == "paleo_20835_hand" then
			local s1Id = arg_89_2._card._paleo20835Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._paleo20835Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "es_21216_20913_deck" then
			if not var_89_0 or #var_89_0 < 2 then return end
			arg_89_2._card._es20913PickedIds = { var_89_0[1]._id, var_89_0[2]._id }
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getEsBetrayal20913DiscardCands(arg_89_0._player, { var_89_0[1], var_89_0[2] }), 1, arg_89_1._choiceBase or 0, "es_21216_20913_discard")
		elseif arg_89_1._choiceParam == "es_21216_20913_discard" then
			local ids = arg_89_2._card._es20913PickedIds or {}
			local d1Id = ids[1] or 0
			local d2Id = ids[2] or 0
			local discCard = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local discId = discCard and discCard._id or 0
			arg_89_2._card._es20913PickedIds = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = discCard or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = d1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { d1Id, d2Id, discId } }
			})
		elseif arg_89_1._choiceParam == "es_21216_20914_board" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._es20914Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getEsBetrayal20914HandCands(arg_89_0._player, s1Card), 1, arg_89_1._choiceBase or 0, "es_21216_20914_hand")
		elseif arg_89_1._choiceParam == "es_21216_20914_hand" then
			local s1Id = arg_89_2._card._es20914Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._es20914Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "tn_40841_20866_hand" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._tn20866Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getHongDiep20866DeckCands(arg_89_0._player, arg_89_2._card), 1, arg_89_1._choiceBase or 0, "tn_40841_20866_deck")
		elseif arg_89_1._choiceParam == "tn_40841_20866_deck" then
			local s1Id = arg_89_2._card._tn20866Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._tn20866Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "ts_40851_20924_gy" then
			local s1Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if not s1Card then return end
			arg_89_2._card._ts20924Stage1Id = s1Card._id
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getTrickStar20924DeckCands(arg_89_0._player, arg_89_2._card, s1Card), 1, arg_89_1._choiceBase or 0, "ts_40851_20924_deck")
		elseif arg_89_1._choiceParam == "ts_40851_20924_deck" then
			local s1Id = arg_89_2._card._ts20924Stage1Id or 0
			local s2Card = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local s2Id = s2Card and s2Card._id or 0
			arg_89_2._card._ts20924Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = s2Card or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = s1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { s1Id, s2Id } }
			})
		elseif arg_89_1._choiceParam == "ts_40845_20891_hand" then
			local handIds = {}
			for _, c in ipairs(var_89_0 or {}) do
				table.insert(handIds, c._id)
			end
			if #handIds < 2 then return end
			local deckCands = B.getTrickStar20891DeckCands(arg_89_0._player, arg_89_2._card)
			if #deckCands < 3 then return end
			arg_89_2._card._ts20891HandIds = handIds
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, deckCands, 3, arg_89_1._choiceBase or 0, "ts_40845_20891_deck")
		elseif arg_89_1._choiceParam == "ts_40845_20891_deck" then
			local handIds = arg_89_2._card._ts20891HandIds or {}
			arg_89_2._card._ts20891HandIds = nil
			local allIds = {}
			for _, hid in ipairs(handIds) do
				table.insert(allIds, hid)
			end
			for _, c in ipairs(var_89_0 or {}) do
				table.insert(allIds, c._id)
			end
			if #allIds < 5 then return end
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = (var_89_0 and var_89_0[1]) or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = (allIds[1] or 0) * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = allIds }
			})
		elseif arg_89_1._choiceParam == "flo_40731_oppo" then
			local oppoIds = {}
			for _, c in ipairs(var_89_0 or {}) do
				table.insert(oppoIds, c._id)
			end
			arg_89_2._card._flo40731OppoIds = oppoIds
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getFlo40731_20673SelfCands(arg_89_0._player), 2, arg_89_1._choiceBase or 0, "flo_40731_self")
		elseif arg_89_1._choiceParam == "flo_40731_self" then
			local oppoIds = arg_89_2._card._flo40731OppoIds or {}
			arg_89_2._card._flo40731OppoIds = nil
			local selfIds = {}
			local allIds = {}
			for _, oid in ipairs(oppoIds) do
				table.insert(allIds, oid)
			end
			for _, c in ipairs(var_89_0 or {}) do
				table.insert(selfIds, c._id)
				table.insert(allIds, c._id)
			end
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = (var_89_0 and var_89_0[1]) or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = (selfIds[1] or 0) * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = allIds }
			})
		elseif arg_89_1._choiceParam == "sangen_20475_gy" or arg_89_1._choiceParam == "tenpai_20495_oppogy" or arg_89_1._choiceParam == "tenpai_20499_oppo" or arg_89_1._choiceParam == "tn_20509_st" or arg_89_1._choiceParam == "mc_20544_oppo" or arg_89_1._choiceParam == "mc_20553_deck" or arg_89_1._choiceParam == "pvz_20588_oppo" or arg_89_1._choiceParam == "op_20629_ss" or arg_89_1._choiceParam == "ft_miraj_20637_gy" or arg_89_1._choiceParam == "liqi_20675_deck" or arg_89_1._choiceParam == "sao_20676_deck" or arg_89_1._choiceParam == "sao_20678_hand" or arg_89_1._choiceParam == "maliss_whitebinder_20722_gy" or arg_89_1._choiceParam == "ft_mje_20686_gy" or arg_89_1._choiceParam == "ft_mje_20761_tribute" or arg_89_1._choiceParam == "ft_selene_20767_gl" or arg_89_1._choiceParam == "maliss_promax_20771_gy" or arg_89_1._choiceParam == "paleo_20821_deck" or arg_89_1._choiceParam == "paleo_20832_deck" or arg_89_1._choiceParam == "paleo_20836_board" or arg_89_1._choiceParam == "paleo_20837_leave" or arg_89_1._choiceParam == "paleo_20841_leave" or arg_89_1._choiceParam == "mtk_20854_oppo_st" or arg_89_1._choiceParam == "ts_40848_20906_gy" or arg_89_1._choiceParam == "es_40854_20939_oppo" or arg_89_1._choiceParam == "es_40854_20940_deck" or arg_89_1._choiceParam == "es_40854_20946_gy" then
			local picks = var_89_0 or {}
			local pIds = {}
			for _, c in ipairs(picks) do
				table.insert(pIds, c._id)
			end
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = picks[1] or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = (pIds[1] or 0) * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = pIds }
			})
		elseif arg_89_1._choiceParam == "vl_14709_oppo" then
			local stage1Id = arg_89_2._card._vl14709Stage1Id or 0
			local oppTarget = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local oppId = oppTarget and oppTarget._id or 0
			arg_89_2._card._vl14709Stage1Id = nil
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = oppTarget or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = stage1Id * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { oppId } }
			})
		elseif arg_89_1._choiceParam == "tn_14723_enter" then
			local targetCard = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			if arg_89_2 and arg_89_2._card then
				arg_89_2._card._vlpt14723TargetId = targetCard and targetCard._id or nil
			end
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = targetCard or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = arg_89_1._choiceBase or 0
			})
		elseif arg_89_1._choiceParam == "sangen_20461_deck" or arg_89_1._choiceParam == "sangen_20463_gy" or arg_89_1._choiceParam == "sangen_20464_deck" or arg_89_1._choiceParam == "sangen_20465_hand" or arg_89_1._choiceParam == "sangen_20466_gy" or arg_89_1._choiceParam == "sangen_20469_hand" or arg_89_1._choiceParam == "sangen_20470_oppo" or arg_89_1._choiceParam == "sangen_20473_gl" or arg_89_1._choiceParam == "sangen_20474_hand" or arg_89_1._choiceParam == "tenpai_20477_deck" or arg_89_1._choiceParam == "tenpai_20480_gl" or arg_89_1._choiceParam == "tenpai_20482_deck" or arg_89_1._choiceParam == "tenpai_20486_deck" or arg_89_1._choiceParam == "tenpai_20487_oppo" or arg_89_1._choiceParam == "tenpai_20489_gl" or arg_89_1._choiceParam == "tenpai_20490_oppogy" or arg_89_1._choiceParam == "tenpai_20491_oppo" or arg_89_1._choiceParam == "tenpai_20494_oppo" or arg_89_1._choiceParam == "tn_20500_sac" or arg_89_1._choiceParam == "tn_20501_oppo" or arg_89_1._choiceParam == "tn_20502_gy" or arg_89_1._choiceParam == "tn_20508_hand" or arg_89_1._choiceParam == "tn_20512_hand" or arg_89_1._choiceParam == "tn_20513_board" or arg_89_1._choiceParam == "tn_20514_deck" or arg_89_1._choiceParam == "tn_20515_board" or arg_89_1._choiceParam == "tn_20532_oppo" or arg_89_1._choiceParam == "tn_20533_gy" or arg_89_1._choiceParam == "tn_20535_target" or arg_89_1._choiceParam == "tn_20524_trap" or arg_89_1._choiceParam == "tn_20529_banish" or arg_89_1._choiceParam == "ft_zeref_20541_oppo" or arg_89_1._choiceParam == "mc_20543_deck" or arg_89_1._choiceParam == "mc_20549_sac" or arg_89_1._choiceParam == "mc_20552_sac" or arg_89_1._choiceParam == "mc_20556_sac" or arg_89_1._choiceParam == "mc_20559_spell" or arg_89_1._choiceParam == "mc_20560_deck" or arg_89_1._choiceParam == "mc_20562_deck" or arg_89_1._choiceParam == "mc_20563_deck" or arg_89_1._choiceParam == "mc_20565_deck" or arg_89_1._choiceParam == "mc_20566_oppo" or arg_89_1._choiceParam == "pvz_20578_oppo" or arg_89_1._choiceParam == "pvz_20579_sun" or arg_89_1._choiceParam == "pvz_20589_gy" or arg_89_1._choiceParam == "pvz_20598_deck" or arg_89_1._choiceParam == "pvz_20599_deck" or arg_89_1._choiceParam == "pvz_20603_board" or arg_89_1._choiceParam == "pvz_20611_oppo" or arg_89_1._choiceParam == "pvz_20614_oppo" or arg_89_1._choiceParam == "pvz_20619_deck" or arg_89_1._choiceParam == "ptbd_20620_deck" or arg_89_1._choiceParam == "pvz_20625_deck" or arg_89_1._choiceParam == "pvz_20626_oppo" or arg_89_1._choiceParam == "pvz_20627_hand" or arg_89_1._choiceParam == "pvz_20628_board" or arg_89_1._choiceParam == "ft_miras_20630_gy" or arg_89_1._choiceParam == "ft_miraj_20636_oppo" or arg_89_1._choiceParam == "ft_acno_20639_oppo" or arg_89_1._choiceParam == "liqi_20642_deck" or arg_89_1._choiceParam == "ba_hikari_20640_deck" or arg_89_1._choiceParam == "ba_momoi_20646_deck" or arg_89_1._choiceParam == "ba_arona_20649_gy" or arg_89_1._choiceParam == "ba_arona_20650_deck" or arg_89_1._choiceParam == "ba_kanna_20654_deck" or arg_89_1._choiceParam == "tt8_20661_deck" or arg_89_1._choiceParam == "sao_20679_oppo" or arg_89_1._choiceParam == "sao_20680_gy" or arg_89_1._choiceParam == "sao_20681_hand" or arg_89_1._choiceParam == "maliss_dormouse_20708_deck" or arg_89_1._choiceParam == "maliss_whiterabbit_20711_deck" or arg_89_1._choiceParam == "maliss_chessycat_20714_hand" or arg_89_1._choiceParam == "maliss_marchhare_20717_hg" or arg_89_1._choiceParam == "maliss_marchhare_20718_leave" or arg_89_1._choiceParam == "maliss_redransom_20720_deck" or arg_89_1._choiceParam == "maliss_redransom_20721_deck" or arg_89_1._choiceParam == "maliss_whitebinder_20723_pg" or arg_89_1._choiceParam == "maliss_promax_20730_deck" or arg_89_1._choiceParam == "maliss_underground_20732_hpg" or arg_89_1._choiceParam == "maliss_mtp07_20737_deck" or arg_89_1._choiceParam == "maliss_gwc06_20739_gl" or arg_89_1._choiceParam == "maliss_tb11_20741_pr" or arg_89_1._choiceParam == "maliss_tb11promax_20743_r" or arg_89_1._choiceParam == "maliss_trap_gy_banish" or arg_89_1._choiceParam == "maliss_underground_20746_deck" or arg_89_1._choiceParam == "maliss_dormouse_20749_hand" or arg_89_1._choiceParam == "maliss_chessycat_20752_gy" or arg_89_1._choiceParam == "maliss_marchhare_20755_deck" or arg_89_1._choiceParam == "maliss_gwc06_20757_leave" or arg_89_1._choiceParam == "ft_mje_20682_oppo" or arg_89_1._choiceParam == "ft_mje_20683_oppo" or arg_89_1._choiceParam == "ft_natsu_20778_deck" or arg_89_1._choiceParam == "tn_40810_20779_oppo" or arg_89_1._choiceParam == "tn_40833_20780_deck" or arg_89_1._choiceParam == "tn_12460_20783_deck" or arg_89_1._choiceParam == "tn_12460_20784_hand" or arg_89_1._choiceParam == "tn_12461_20788_deck" or arg_89_1._choiceParam == "sao_yui_20695_deck" or arg_89_1._choiceParam == "sao_radiant_20706_oppo" or arg_89_1._choiceParam == "paleo_20790_oppo" or arg_89_1._choiceParam == "paleo_20798_st" or arg_89_1._choiceParam == "paleo_20802_deck" or arg_89_1._choiceParam == "paleo_20806_leave" or arg_89_1._choiceParam == "paleo_20810_oppo" or arg_89_1._choiceParam == "paleo_20813_deck" or arg_89_1._choiceParam == "paleo_20816_oppo" or arg_89_1._choiceParam == "paleo_20822_hand" or arg_89_1._choiceParam == "paleo_20838_hand" or arg_89_1._choiceParam == "paleo_20840_oppo" or arg_89_1._choiceParam == "mtk_20849_deck" or arg_89_1._choiceParam == "mtk_20850_oppo" or arg_89_1._choiceParam == "mtk_20851_mon" or arg_89_1._choiceParam == "tn_40840_20862_board" or arg_89_1._choiceParam == "tn_40844_20883_self_hb" or arg_89_1._choiceParam == "tn_40844_20884_oppo_st" or arg_89_1._choiceParam == "tn_40844_20885_oppo" or arg_89_1._choiceParam == "ts_40845_20892_deck" or arg_89_1._choiceParam == "ts_40846_20898_deck" or arg_89_1._choiceParam == "ts_40847_20904_oppo" or arg_89_1._choiceParam == "ts_40848_20907_gy" or arg_89_1._choiceParam == "ts_40850_20919_board" or arg_89_1._choiceParam == "ts_40850_20920_board" or arg_89_1._choiceParam == "ts_40850_20922_oppo" or arg_89_1._choiceParam == "ts_40852_20927_gy" or arg_89_1._choiceParam == "ts_40852_20928_deck" or arg_89_1._choiceParam == "es_40853_20934_oppo" or arg_89_1._choiceParam == "es_40853_20935_deck" then
			local targetCard = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or nil
			local chVal = targetCard and targetCard._id or 0
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = targetCard,
				_choice = chVal * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [9] = { chVal } }
			})
		elseif arg_89_1._choiceParam == "ft_zeref_20455_sac" then
			local picks = var_89_0 or {}
			local pIds = {}
			for _, c in ipairs(picks) do
				table.insert(pIds, c._id)
			end
			arg_89_2._card._ftZeref20455Ids = pIds
			local var_choice = (pIds[1] or 0) + (pIds[2] or 0) * BattleData.UseCardId.id_group
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = picks[1] or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [2] = pIds }
			})
		elseif arg_89_2._card:isSkillAtIndex(20296, telIdx) then
			local picks = var_89_0 or {}
			local pIds = {}
			for _, c in ipairs(picks) do
				table.insert(pIds, c._id)
			end
			arg_89_2._card._maiHarpieBanishIds = pIds
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = arg_89_1._choiceBase or 0,
				_extra = { [2] = pIds }
			})
		elseif arg_89_2._card:isSkillAtIndex(20298, telIdx) then
			local picks = var_89_0 or {}
			local pIds = {}
			for _, c in ipairs(picks) do
				table.insert(pIds, c._id)
			end
			arg_89_2._card._maiHarpieSp2Ids = pIds
			local var_choice = (pIds[1] or 0) + (pIds[2] or 0) * BattleData.UseCardId.id_group
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = picks[1] or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [2] = pIds }
			})
		elseif arg_89_2._card:isSkillAtIndex(20373, telIdx) then
			local picks = var_89_0 or {}
			local pIds = {}
			for _, c in ipairs(picks) do
				table.insert(pIds, c._id)
			end
			arg_89_2._card._law20373Ids = pIds
			local var_choice = (pIds[1] or 0) + (pIds[2] or 0) * BattleData.UseCardId.id_group
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = picks[1] or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [2] = pIds }
			})
		elseif arg_89_2._card:isSkillAtIndex(20307, telIdx) then
			local picks = var_89_0 or {}
			local pIds = {}
			for _, c in ipairs(picks) do
				table.insert(pIds, c._id)
			end
			arg_89_2._card._koku20307Ids = pIds
			local var_choice = (pIds[1] or 0) + (pIds[2] or 0) * BattleData.UseCardId.id_group
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = picks[1] or (arg_89_3 ~= nil and arg_89_3._card or nil),
				_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0),
				_extra = { [2] = pIds }
			})
		elseif arg_89_2._card:isSkillAtIndex(20278, telIdx) then
			if arg_89_1._choiceParam == "dsl_uzui_discard" then
				arg_89_2._card._dslUzuiStage1 = var_89_0 or {}
				local reqSpells = #(arg_89_2._card._dslUzuiStage1)
				local stage2Cands = arg_89_0._player._opponent and B.getUzuiOppoSpellCandidates(arg_89_0._player._opponent) or {}
				if reqSpells > 0 and #stage2Cands >= reqSpells then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, reqSpells, arg_89_1._choiceBase, "dsl_uzui_spells")
				end
				arg_89_2._card._dslUzuiStage1 = nil
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = arg_89_1._choiceBase or 0
				})
			else
				local stage1Cards = arg_89_2._card._dslUzuiStage1 or {}
				local stage2Cards = var_89_0 or {}
				arg_89_2._card._dslUzuiStage1 = nil
				local dIds, sIds = {}, {}
				for _, c in ipairs(stage1Cards) do table.insert(dIds, c._id) end
				for _, c in ipairs(stage2Cards) do table.insert(sIds, c._id) end
				arg_89_2._card._dslUzuiChoices = { discards = dIds, spells = sIds }
				local var_choice = 0
				if #stage1Cards == 1 then
					var_choice = (sIds[1] or 0) * BattleData.UseCardId.id_group + (dIds[1] or 0)
				elseif #stage1Cards >= 2 then
					local handList = {}
					for _, hc in ipairs(arg_89_0._player:getBattleCards("H")) do
						if hc:canChangeToGrave() then table.insert(handList, hc) end
					end
					local spellList = arg_89_0._player._opponent and B.getUzuiOppoSpellCandidates(arg_89_0._player._opponent) or {}
					local function idxOf(tbl, target)
						for i, v in ipairs(tbl) do if v == target then return i end end
						return 0
					end
					local h1 = idxOf(handList, stage1Cards[1])
					local h2 = idxOf(handList, stage1Cards[2])
					local s1 = idxOf(spellList, stage2Cards[1])
					local s2 = idxOf(spellList, stage2Cards[2])
					var_choice = 9000000 + h1 + h2 * 30 + s1 * 900 + s2 * 27000
				end
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = stage2Cards[1] or (arg_89_3 ~= nil and arg_89_3._card or nil),
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			end
		elseif arg_89_2._card:isSkillAtIndex(20291, telIdx) then
			if arg_89_1._choiceParam == "dsl_gyomei_discard" then
				arg_89_2._card._telStage1Id = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				local stage2Cands = arg_89_0._player._opponent and B.getGyomeiOppoFieldCandidates(arg_89_0._player._opponent) or {}
				if arg_89_2._card._telStage1Id > 0 and #stage2Cands > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, "dsl_gyomei_send")
				end
				arg_89_2._card._telStage1Id = nil
			else
				local s1 = arg_89_2._card._telStage1Id or 0
				local s2 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				arg_89_2._card._telStage1Id = nil
				local var_choice = s2 * BattleData.UseCardId.id_group + s1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = (var_89_0 and #var_89_0 > 0) and var_89_0[1] or (arg_89_3 ~= nil and arg_89_3._card or nil),
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			end
		elseif arg_89_2._card:isSkillAtIndex(20294, telIdx) then
			local picks = var_89_0 or {}
			local candList = B.getBinhMinhRecycleCandidates(arg_89_0._player)
			local function idxOfCand(tbl, target)
				for i, v in ipairs(tbl) do
					if v == target then
						return i
					end
				end
				return 0
			end
			local pIds, idxs = {}, {}
			for _, c in ipairs(picks) do
				table.insert(pIds, c._id)
				table.insert(idxs, idxOfCand(candList, c))
			end
			arg_89_2._card._dslBinhMinhPicks = pIds
			local var_choice = (idxs[1] or 0) + (idxs[2] or 0) * 100 + (idxs[3] or 0) * 10000
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif arg_89_2._card:isSkillAtIndex(20269, telIdx) then
			if arg_89_1._choiceParam == "dsl_qua_discard" then
				arg_89_2._card._dslStage1Id = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				local stage2Cands = {}
				for _, c in ipairs(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCards("P"))) do
					if B.isDemonSlayerMonster(c) then
						table.insert(stage2Cands, c)
					end
				end
				if #stage2Cands > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, "dsl_qua_search")
				end
				local s1 = arg_89_2._card._dslStage1Id or 0
				arg_89_2._card._dslStage1Id = nil
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = s1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			else
				local s1 = arg_89_2._card._dslStage1Id or 0
				local s2 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				arg_89_2._card._dslStage1Id = nil
				local var_choice = s2 * BattleData.UseCardId.id_group + s1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			end
		elseif arg_89_2._card:isSkillAtIndex(20258, telIdx) then
			if arg_89_1._choiceParam == "dsl_shinobu_gy_mon" then
				arg_89_2._card._dslStage1Id = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				local stage2Cands = {}
				for _, c in ipairs(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCards("P"))) do
					if (c:isMagic() or c:isTrap() or c._type == Data.CardType.magic or c._type == Data.CardType.trap)
						and (c:isKeyword(310) or (c._info and c._info._keyword == 310)) then
						table.insert(stage2Cands, c)
					end
				end
				if #stage2Cands > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, "dsl_shinobu_gy_st")
				end
				local s1 = arg_89_2._card._dslStage1Id or 0
				arg_89_2._card._dslStage1Id = nil
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = s1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			else
				local s1 = arg_89_2._card._dslStage1Id or 0
				local s2 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				arg_89_2._card._dslStage1Id = nil
				local var_choice = s2 * BattleData.UseCardId.id_group + s1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			end
		end
	end

	-- Labrynth two-stage choices (20137, 20140, 20148)
	if arg_89_1._choiceBase then
		local labIdx = math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)
		local is20120 = arg_89_2._card:isSkillAtIndex(20120, labIdx) or (labIdx == 0 and (arg_89_2._card:hasSkillFast(20120) or arg_89_2._card:isInfoId(30601)))
		if is20120 or arg_89_2._card:isSkillAtIndex(20137, labIdx) or arg_89_2._card:isSkillAtIndex(20140, labIdx) or arg_89_2._card:isSkillAtIndex(20148, labIdx) or arg_89_2._card:isSkillAtIndex(20176, labIdx) or arg_89_2._card:isSkillAtIndex(20216, labIdx) then
			if arg_89_1._choiceParam == "lab_discard_hand" or arg_89_1._choiceParam == "lab_banish_grave" or arg_89_1._choiceParam == "lab_oppo_monster" or arg_89_1._choiceParam == "lab_20216_self" or arg_89_1._choiceParam == "lab_20120_st" or (is20120 and arg_89_1._choiceParam ~= "lab_stage2") then
				arg_89_2._card._labStage1Id = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				local stage2Cands = {}
				if is20120 then
					stage2Cands = B.getTrapHolic20120DeckTraps(arg_89_0._player)
				elseif arg_89_2._card:isSkillAtIndex(20137, labIdx) then
					for _, c in ipairs(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCards("P"))) do
						if (c:isKeyword(308) or (c._info and c._info._keyword == 308)) and (c._type == Data.CardType.magic or c._type == Data.CardType.trap) then
							table.insert(stage2Cands, c)
						end
					end
				elseif arg_89_2._card:isSkillAtIndex(20140, labIdx) then
					stage2Cands = B.getNonEternalDeckTraps(arg_89_0._player)
				elseif arg_89_2._card:isSkillAtIndex(20148, labIdx) then
					for _, c in ipairs(arg_89_0._player:getBattleCards("L")) do
						if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) then
							table.insert(stage2Cands, c)
						end
					end
				elseif arg_89_2._card:isSkillAtIndex(20176, labIdx) then
					for _, c in ipairs(arg_89_0._player:getBattleCards("H")) do
						if c ~= arg_89_2._card and (c:isTrap() or c._type == Data.CardType.trap) and c:canChangeToLeave() then
							table.insert(stage2Cands, c)
						end
					end
				elseif arg_89_2._card:isSkillAtIndex(20216, labIdx) then
					local oppo = arg_89_0._player._opponent
					if oppo then
						for _, c in ipairs(B.mergeTable({ oppo:getBoardCards(), oppo:getBattleCards("C"), oppo:getBattleCards("S") })) do
							table.insert(stage2Cands, c)
						end
					end
				end
				if #stage2Cands > 0 then
					local stage2Param = arg_89_2._card:isSkillAtIndex(20216, labIdx) and "lab_20216_oppo" or "lab_stage2"
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, stage2Cands, 1, arg_89_1._choiceBase, stage2Param)
				end
				local s1 = arg_89_2._card._labStage1Id or 0
				arg_89_2._card._labStage2Id = 0
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = s1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			else
				local s1 = arg_89_2._card._labStage1Id or 0
				local s2 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				arg_89_2._card._labStage2Id = s2
				local var_choice = s2 * BattleData.UseCardId.id_group + s1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			end
		elseif arg_89_2._card:isSkillAtIndex(20173, labIdx) or arg_89_2._card:isSkillAtIndex(20182, labIdx) or arg_89_2._card:isSkillAtIndex(20189, labIdx) or arg_89_2._card:isSkillAtIndex(20212, labIdx) or arg_89_2._card:isSkillAtIndex(20210, labIdx) then
			local id1 = (var_89_0 and var_89_0[1]) and var_89_0[1]._id or 0
			local id2 = (var_89_0 and var_89_0[2]) and var_89_0[2]._id or 0
			local var_choice = id2 * BattleData.UseCardId.id_group + id1
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif arg_89_2._card:isSkillAtIndex(20135, labIdx) or arg_89_2._card:hasSkillFast(20135) or arg_89_2._card:isSkillAtIndex(20143, labIdx) or arg_89_2._card:isSkillAtIndex(20144, labIdx) or arg_89_2._card:isSkillAtIndex(20145, labIdx) or arg_89_2._card:isSkillAtIndex(20146, labIdx) or arg_89_2._card:isSkillAtIndex(20147, labIdx) or arg_89_2._card:isSkillAtIndex(20154, labIdx) or arg_89_2._card:isSkillAtIndex(20155, labIdx) or arg_89_2._card:isSkillAtIndex(20156, labIdx) or arg_89_2._card:isSkillAtIndex(20158, labIdx) or arg_89_2._card:isSkillAtIndex(20164, labIdx) or arg_89_2._card:isSkillAtIndex(20170, labIdx) or arg_89_2._card:isSkillAtIndex(20171, labIdx) or arg_89_2._card:isSkillAtIndex(20175, labIdx) or arg_89_2._card:isSkillAtIndex(20183, labIdx) or arg_89_2._card:isSkillAtIndex(20184, labIdx) or arg_89_2._card:isSkillAtIndex(20190, labIdx) or arg_89_2._card:isSkillAtIndex(20195, labIdx) or arg_89_2._card:isSkillAtIndex(20198, labIdx) or arg_89_2._card:isSkillAtIndex(20207, labIdx) or arg_89_2._card:isSkillAtIndex(20208, labIdx) or arg_89_2._card:isSkillAtIndex(20211, labIdx) or arg_89_2._card:isSkillAtIndex(20215, labIdx) or arg_89_2._card:isSkillAtIndex(20217, labIdx) or arg_89_2._card:isSkillAtIndex(20218, labIdx) or arg_89_2._card:isSkillAtIndex(20223, labIdx) or arg_89_2._card:isSkillAtIndex(20225, labIdx) or arg_89_2._card:isSkillAtIndex(20202, labIdx) or arg_89_2._card:isSkillAtIndex(20206, labIdx) or arg_89_2._card:isSkillAtIndex(20210, labIdx) or arg_89_2._card:hasSkillFast(20202) or arg_89_2._card:hasSkillFast(20206) or arg_89_2._card:hasSkillFast(20210) then
			var_89_1 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
			arg_89_2._card._labChosenId = var_89_1
			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_3 ~= nil and arg_89_3._card or nil,
				_choice = var_89_1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
			})
		elseif (arg_89_2._card._infoId >= 30598 and arg_89_2._card._infoId <= 30605) or (arg_89_2._card._infoId >= 21172 and arg_89_2._card._infoId <= 21173) or (arg_89_2._card._infoId >= 12371 and arg_89_2._card._infoId <= 12381) then
			if var_89_0 and #var_89_0 > 1 then
				local id1 = var_89_0[1]._id or 0
				local id2 = var_89_0[2]._id or 0
				local var_choice = id2 * BattleData.UseCardId.id_group + id1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_choice * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			else
				var_89_1 = (var_89_0 and #var_89_0 > 0) and var_89_0[1]._id or 0
				arg_89_2._card._labChosenId = var_89_1
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_89_1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
				})
			end
		end
	end

	-- Dragon Ball skills single choice (20093, 20111, 20089, 20091)
	if (arg_89_2._card._status ~= BattleData.CardStatus.rare) and ((arg_89_1._choiceBase and (arg_89_2._card:isSkillAtIndex(20093, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20111, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20089, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20091, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))))
		or arg_89_2._card:hasSkillFast(20093) or arg_89_2._card:hasSkillFast(20111) or arg_89_2._card:hasSkillFast(20089) or arg_89_2._card:hasSkillFast(20091)
		or arg_89_2._card._infoId == 12360) then
		var_89_1 = 0
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end
		arg_89_2._card._dbChosenId = var_89_1
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
		})
	end

	if (arg_89_2._card._status ~= BattleData.CardStatus.rare) and (arg_89_2._card:hasSkillFast(14805) or arg_89_2._card:isInfoId(12341) or (arg_89_1._choiceBase and (arg_89_2._card:isSkillAtIndex(14825, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14831, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20255, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))))) then
		var_89_1 = 0
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
		})
	end

	if arg_89_2._card:hasSkillFast(14785) or arg_89_2._card:hasSkillFast(20226) or arg_89_2._card:isInfoId(21174) or arg_89_2._card:hasSkillFast(20270) or (arg_89_1._choiceBase ~= nil and (arg_89_2._card:isSkillAtIndex(14785, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20226, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20270, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)))) then
		var_89_1 = 0
		if var_89_0 and #var_89_0 > 0 then
			local id1 = var_89_0[1]._id
			local id2 = var_89_0[2] and var_89_0[2]._id or 0
			var_89_1 = id2 * BattleData.UseCardId.id_group + id1
		end
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
		})
	end

	if arg_89_2._card:isInfoId(21150) or arg_89_2._card:hasSkillFast(14823) then
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end
		local skillIdx = arg_89_2._card:getSkillIndexById(14823) or 1
		local baseChoice = (arg_89_1._choiceBase and arg_89_1._choiceBase >= BattleData.ChoiceId.stage_3) and arg_89_1._choiceBase or (skillIdx * BattleData.ChoiceId.stage_3)
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + baseChoice
		})
	end

	if arg_89_2._card:isInfoId(40747) or arg_89_2._card:hasSkillFast(14793) or (arg_89_1._choiceBase and arg_89_2._card:isSkillAtIndex(14793, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))) then
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end
		local skillIdx = arg_89_2._card:getSkillIndexById(14793) or 1
		local baseChoice = (arg_89_1._choiceBase and arg_89_1._choiceBase >= BattleData.ChoiceId.stage_3) and arg_89_1._choiceBase or (skillIdx * BattleData.ChoiceId.stage_3)
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + baseChoice
		})
	end

	if arg_89_2._card:isInfoId(40775) or arg_89_2._card:hasSkillFast(20092) or (arg_89_1._choiceBase and arg_89_2._card:isSkillAtIndex(20092, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))) then
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end
		local skillIdx = arg_89_2._card:getSkillIndexById(20092) or 1
		local baseChoice = (arg_89_1._choiceBase and arg_89_1._choiceBase >= BattleData.ChoiceId.stage_3) and arg_89_1._choiceBase or (skillIdx * BattleData.ChoiceId.stage_3)
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + baseChoice
		})
	end

	if arg_89_1._choiceBase and arg_89_2._card:isSkillAtIndex(13765, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end
		local skillIdx = arg_89_2._card:getSkillIndexById(13765) or 3
		local baseChoice = (arg_89_1._choiceBase and arg_89_1._choiceBase >= BattleData.ChoiceId.stage_3) and arg_89_1._choiceBase or (skillIdx * BattleData.ChoiceId.stage_3)
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + baseChoice
		})
	end

	if not arg_89_1._choiceParam and arg_89_2._card._status == BattleData.CardStatus.board and (arg_89_2._card:isInfoId(40750) or arg_89_2._card:hasSkillFast(14819) or (arg_89_1._choiceBase and arg_89_2._card:isSkillAtIndex(14819, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)))) then
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end
		local skillIdx = arg_89_2._card:getSkillIndexById(14819) or 2
		local baseChoice = (arg_89_1._choiceBase and arg_89_1._choiceBase >= BattleData.ChoiceId.stage_3) and arg_89_1._choiceBase or (skillIdx * BattleData.ChoiceId.stage_3)
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + baseChoice
		})
	end

	if not arg_89_1._choiceParam and arg_89_2._card._status == BattleData.CardStatus.board and (arg_89_2._card:isInfoId(40751) or arg_89_2._card:hasSkillFast(14824) or (arg_89_1._choiceBase and arg_89_2._card:isSkillAtIndex(14824, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)))) then
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end
		local skillIdx = arg_89_2._card:getSkillIndexById(14824) or 1
		local baseChoice = (arg_89_1._choiceBase and arg_89_1._choiceBase >= BattleData.ChoiceId.stage_3) and arg_89_1._choiceBase or (skillIdx * BattleData.ChoiceId.stage_3)
		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + baseChoice
		})
	end

	if arg_89_2._card:hasSkillFast(14716) or arg_89_2._card:isInfoId(21140) or arg_89_2._card:hasSkillFast(14723) or arg_89_2._card:hasSkillFast(14724) or arg_89_2._card:isInfoId(12328) or arg_89_2._card:isInfoId(12329) or arg_89_2._card:hasSkillFast(14731) or arg_89_2._card:hasSkillFast(14732) or arg_89_2._card:hasSkillFast(14738) or arg_89_2._card:isInfoId(21141) or arg_89_2._card:hasSkillFast(14742) or arg_89_2._card:hasSkillFast(14748) or arg_89_2._card:isInfoId(12334) or arg_89_2._card:isInfoId(21145) or arg_89_2._card:hasSkillFast(14752) or arg_89_2._card:isInfoId(21146) or arg_89_2._card:hasSkillFast(14757) or arg_89_2._card:hasSkillFast(14761) or arg_89_2._card:isInfoId(30595) or arg_89_2._card:hasSkillFast(14758) or arg_89_2._card:hasSkillFast(14759) or arg_89_2._card:hasSkillFast(14756) or arg_89_2._card:isInfoId(30594) or arg_89_2._card:hasSkillFast(14774) or arg_89_2._card:isInfoId(40742) or arg_89_2._card:hasSkillFast(14776) or arg_89_2._card:isInfoId(40743) or arg_89_2._card:hasSkillFast(14779) or arg_89_2._card:isInfoId(11961) or arg_89_2._card:hasSkillFast(14781) or arg_89_2._card:isInfoId(11959) or arg_89_2._card:hasSkillFast(14783) or arg_89_2._card:isInfoId(11960) or arg_89_2._card:hasSkillFast(14784) or arg_89_2._card:hasSkillFast(14786) or arg_89_2._card:isInfoId(40744) then
		if var_89_0 and #var_89_0 > 0 then
			var_89_1 = var_89_0[1]._id
		end

		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + (arg_89_1._choiceBase or 0)
		})
	end

	if arg_89_2._card:hasSkills({
		4048,
		4171,
		4186,
		4207,
		4290,
		4454,
		4497,
		4521,
		4735,
		4736,
		4740,
		4748,
		4836,
		7144,
		7373,
		7693
	}) or arg_89_2._card._status == BattleData.CardStatus.rare and not arg_89_2._card:isXYZ() and (arg_89_2._card:hasSkills({
		3874,
		3885,
		2375,
		14677,
		13850
	}) or arg_89_2._card._infoId == 40777 or arg_89_2._card._infoId == 40778) or arg_89_2._card._status == BattleData.CardStatus.board and arg_89_2._card:hasSkills({
		2243,
		2318
	}) or arg_89_2._card._status == BattleData.CardStatus.grave and arg_89_2._card:hasSkills({
		2985
	}) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkills({
		2982,
		4305,
		4511,
		4514,
		4526,
		4530,
		4861,
		4957,
		4979,
		5244,
		5280,
		5298,
		7544,
		7579,
		7622,
		7631,
		20102,
		20104,
		7731,
		14733,
		14743,
		7753
	}) and (not arg_89_2._card:isSkillAtIndex(7733, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and not arg_89_2._card:isSkillAtIndex(14735, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))) or arg_89_2._card:isSkillAtIndex(3705, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(3850, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(2324, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(4978, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(4980, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(5430, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(5431, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(5452, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(5470, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(5485, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(5544, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(5549, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7673, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7674, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7732, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14734, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7785, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7831, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(9796, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(9868, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13119, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13259, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13264, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13292, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13348, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13718, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13736, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13850, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13920, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13989, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14390, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14487, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14519, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14541, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14555, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14753, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20102, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20104, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card._infoId == 21169 or arg_89_2._card._infoId == 21170 then
		local var_89_2 = arg_89_1._choiceParam

		if var_89_2 then
			local var_89_3 = B.sortCardsByBoardPos(arg_89_0._player:getMergeCandidatesByTriggerCard(var_89_2, arg_89_2._card, (arg_89_2._card._infoId == 30429 or arg_89_2._card._infoId == 21067) and math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or (arg_89_2._card._infoId == 20991 or arg_89_2._card._infoId == 30113 or arg_89_2._card._infoId == 30442 or arg_89_2._card._infoId == 30467 or arg_89_2._card._infoId == 30469 or arg_89_2._card._infoId == 30510 or arg_89_2._card:isSkillAtIndex(13264, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7732, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14734, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7785, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7831, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14487, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14541, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14753, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))) and 2 or nil))

			var_89_1 = B.getChoiceByCandidatePos(var_89_3, var_89_0)

			if arg_89_1._choiceBase % 10 == 0 then
				var_89_1 = var_89_1 * 100
			end

			if not arg_89_2._card:hasSkills({
				3705,
				3850,
				2243,
				2318,
				2324,
				2375,
				2982,
				2985,
				3874,
				3885,
				14677,
				13850,
				7144,
				7373,
				7693
			}) and var_89_2._infoId ~= 40534 then
				local var_89_4, var_89_5 = var_89_2:hasChoiceSkill()

				if var_89_4 and B.isSkillChoiceSkill(var_89_5) then
					return arg_89_0:showChoiceSkill(arg_89_2, arg_89_3, var_89_5, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
				end
			end
		end
	elseif arg_89_2._card:isSkillAtIndex(3851, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:hasSkills({
		2437,
		2560,
		2781,
		3940,
		6349,
		9453,
		9462
	}) or arg_89_2._card:isSkillAtIndex(2611, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(9507, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(9685, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13007, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(7824, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_89_6 = arg_89_1._choiceParam

		if var_89_6 then
			local var_89_7 = arg_89_0._player:getSyncCandidatesByTriggerCard(var_89_6, arg_89_2._card)

			var_89_1 = B.getChoiceByCandidatePos(var_89_7, var_89_0)

			if arg_89_1._choiceBase % 10 == 0 then
				var_89_1 = var_89_1 * 100
			end
		end
	elseif arg_89_2._card._status == BattleData.CardStatus.rare and arg_89_2._card:isSkillAtIndex(6753, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_89_8 = arg_89_1._choiceParam

		if var_89_8 then
			local var_89_9 = arg_89_0._player:getXYZCandidatesByTriggerCard(var_89_8, arg_89_2._card)

			var_89_1 = B.getChoiceByCandidatePos(var_89_9, var_89_0)

			if arg_89_1._choiceBase % 10 == 0 then
				var_89_1 = var_89_1 * 100
			end
		end
	elseif arg_89_2._card._status == BattleData.CardStatus.rare and (arg_89_2._card:isSkillAtIndex(9298, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20096, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))) then
		local var_89_10 = arg_89_1._choiceParam

		if var_89_10 then
			local var_89_11 = arg_89_0._player:getLinkCandidatesByTriggerCard(var_89_10, arg_89_2._card)

			var_89_1 = B.getChoiceByCandidatePos(var_89_11, var_89_0)

			if arg_89_1._choiceBase % 10 == 0 then
				var_89_1 = var_89_1 * 100
			end
		end
	elseif (arg_89_2._card._status == BattleData.CardStatus.hand and (B.isSkillCeremony(arg_89_2._card._skills[1]._id) or arg_89_2._card._skills[1]._id == 14644)) or (arg_89_1._choiceBase ~= nil and (arg_89_2._card:isSkillAtIndex(7576, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14644, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)))) then
		local var_89_12 = arg_89_1._choiceParam

		if var_89_12 then
			local var_89_13 = arg_89_1._choiceBase and math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) % BattleData.ChoiceId.stage_size_3 or 0
			local var_89_14

			if arg_89_2._card:hasSkillFast(4214) then
				var_89_14 = arg_89_0._player:getCeremonyPileCandidatesByTriggerCard(var_89_12, arg_89_2._card)
			elseif arg_89_2._card:hasSkillFast(4504) then
				var_89_14 = arg_89_0._player:get4504CeremonyCandidatesByTriggerCard(var_89_12, arg_89_2._card)
			elseif var_89_13 == 2 and arg_89_2._card._infoId ~= 21024 then
				if arg_89_2._card:hasSkillFast(4199) then
					var_89_14 = arg_89_0._player:getCeremonyGraveCandidatesByTriggerCard(var_89_12, arg_89_2._card)
				elseif arg_89_2._card:hasSkillFast(4576) then
					var_89_14 = arg_89_0._player:get4576CeremonyCandidatesByTriggerCard(var_89_12, arg_89_2._card)
				else
					var_89_14 = arg_89_0._player:get4388CeremonyCandidatesByTriggerCard(var_89_12, arg_89_2._card)
				end
			elseif arg_89_2._card:hasSkillFast(4585) then
				var_89_14 = arg_89_0._player:get4585CeremonyCandidatesByTriggerCard(var_89_12, arg_89_2._card)
			elseif arg_89_2._card:hasSkillFast(4597) then
				var_89_14 = arg_89_0._player:get4597CeremonyCandidatesByTriggerCard(var_89_12, arg_89_2._card)
			elseif arg_89_2._card:hasSkillFast(4648) then
				var_89_14 = arg_89_0._player:get4648CeremonyCandidatesByTriggerCard(var_89_12, arg_89_2._card)
			else
				var_89_14 = arg_89_0._player:getCeremonyCandidatesByTriggerCard(var_89_12, arg_89_2._card)
			end

			var_89_1 = B.getChoiceByCandidatePos(var_89_14, var_89_0)

			if not var_89_12:hasSkills({
				3825
			}) then
				local var_89_15, var_89_16 = var_89_12:hasChoiceSkill()

				if var_89_13 ~= 2 and var_89_15 and B.isSkillChoiceSkill(var_89_16) then
					return arg_89_0:showChoiceSkill(arg_89_2, arg_89_3, var_89_16, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
				end
			end
		end
	elseif arg_89_2._card:isSkillAtIndex(3320, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_17 = Data._skillInfo[3320]
		local var_89_18 = arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_17._refCards[2]))

		if #var_89_18 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_18), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:hasSkills({
		3456,
		6691,
		6692,
		20336
	}) and arg_89_1._choiceBase == 3 then
		for iter_89_0 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_0]._pos - 1)
		end
	elseif arg_89_2._card:hasSkills({
		3476
	}) and arg_89_1._choiceParam == nil and arg_89_1._choiceBase == 2 * BattleData.ChoiceId.stage_3 then
		var_89_1 = var_89_0[1]._id

		local var_89_19 = Data._skillInfo[3476]
		local var_89_20 = B.mergeTable({
			arg_89_0._player:getBattleCards("BCSD", Data.CARD_MAX_LEVEL, arg_89_2._card),
			arg_89_0._player._opponent:getBattleCards("BCSD")
		})
		local var_89_21 = arg_89_0._player._opponent:getBattleCards("G")

		if #var_89_20 > 0 and #var_89_21 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_21, 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:hasSkills({
		3538
	}) and arg_89_1._choiceParam == nil and arg_89_1._choiceBase == 2 then
		var_89_1 = var_89_0[1]._id

		local var_89_22 = Data._skillInfo[3538]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_22._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		3540
	}) and arg_89_1._choiceParam == nil and arg_89_2._card._status == BattleData.CardStatus.grave then
		var_89_1 = var_89_0[1]._id

		local var_89_23 = Data._skillInfo[3540]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_23._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		3555
	}) and arg_89_1._choiceParam == nil and arg_89_2._card._status == BattleData.CardStatus.board then
		var_89_1 = var_89_0[1]._id

		local var_89_24 = Data._skillInfo[3555]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("H", Data.CardType.monster), var_89_24._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(3714, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_25 = Data._skillInfo[3714]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(3737, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_26 = Data._skillInfo[3737]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster), var_89_26._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		3835
	}) and arg_89_1._choiceParam == nil and arg_89_2._card._status == BattleData.CardStatus.board then
		var_89_1 = var_89_0[1]._id

		local var_89_27 = Data._skillInfo[3835]
		local var_89_28 = var_89_0[1]:getStar()
		local var_89_29 = B.mergeTable({
			B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("G", var_89_28), var_89_27._refCards[1]),
			B.filterInCategoryCards(arg_89_0._player._opponent:getBattleCardsByMaxStar("G", var_89_28), var_89_27._refCards[1])
		})

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_29, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(3866, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(3950, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		3809,
		4124
	}) then
		for iter_89_1 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_1]._pos + (var_89_0[iter_89_1]._owner == arg_89_2._card._owner and 0 or Data.MAX_CARD_COUNT_ON_BOARD) - 1)
		end
	elseif arg_89_2._card:hasSkills({
		3919
	}) and arg_89_2._card._status == BattleData.CardStatus.hand then
		for iter_89_2 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_2]._pos + (var_89_0[iter_89_2]._owner == arg_89_2._card._owner and 0 or Data.MAX_CARD_COUNT_ON_BOARD) - 1)
		end
	elseif arg_89_2._card:isSkillAtIndex(3957, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_30 = Data._skillInfo[3957]
		local var_89_31 = B.sortCardsByBoardPos(B.filterCanBindAlterMagicCards(B.filterInCategoryCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_30._val[1]), var_89_30._refCards[2]), var_89_30._refCards[3]), var_89_0[1]))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_31, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(3974, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_32 = Data._skillInfo[3974]

		var_89_1 = var_89_0[1]._id

		local var_89_33 = arg_89_0._player:getBattleCardsByCategoryGroup("H", var_89_32._refCards)

		var_89_33[#var_89_33 + 1] = var_89_0[1]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_33, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		3994
	}) then
		local var_89_34 = arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCards("BSD", Data.CARD_MAX_LEVLE, arg_89_2._card))

		for iter_89_3 = 1, #var_89_34 do
			var_89_34[iter_89_3]._tempPos = iter_89_3
		end

		for iter_89_4 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_4]._tempPos - 1)
		end

		for iter_89_5 = 1, #var_89_34 do
			var_89_34[iter_89_5]._tempPos = nil
		end
	elseif arg_89_2._card:hasSkills({
		4095,
		4318
	}) then
		local var_89_35 = arg_89_0._player:filterCanChangeToHandCards(B.filterNoSkillCards(arg_89_0._player:getBattleCards("H"), arg_89_2._card._skills[1]._id))

		for iter_89_6 = 1, #var_89_35 do
			var_89_35[iter_89_6]._tempPos = iter_89_6
		end

		for iter_89_7 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_7]._tempPos - 1)
		end

		for iter_89_8 = 1, #var_89_35 do
			var_89_35[iter_89_8]._tempPos = nil
		end
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkills({
		4100
	}) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_36 = Data._skillInfo[4100]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_36._refCards[1]), true, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		4140
	}) then
		for iter_89_9 = 1, #arg_89_1._cardInfos do
			arg_89_1._cardInfos[iter_89_9]._tempIndex = iter_89_9
		end

		for iter_89_10 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_10]._tempIndex - 1)
		end

		for iter_89_11 = 1, #arg_89_1._cardInfos do
			arg_89_1._cardInfos[iter_89_11]._tempIndex = nil
		end
	elseif arg_89_2._card._status == BattleData.CardStatus.grave and arg_89_2._card:hasSkills({
		4157
	}) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_37 = Data._skillInfo[4157]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			arg_89_0._player:getBattleCards("C"),
			arg_89_0._player._opponent:getBattleCards("C")
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.field and arg_89_2._card:hasSkills({
		4411
	}) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_38 = Data._skillInfo[4411]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkills({
		4431
	}) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_39 = Data._skillInfo[4431]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filter4431Cards(arg_89_0._player:getBattleCardsByMinStar("H", var_89_39._val[1]), arg_89_0._player), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		4445
	}) and arg_89_1._choiceParam ~= nil then
		var_89_1 = arg_89_1._choiceParam * 4000

		for iter_89_12 = 1, #var_89_0 do
			if var_89_0[iter_89_12] == arg_89_2._card._owner._fieldCard then
				var_89_1 = var_89_1 + 2^(Data.MAX_CARD_COUNT_ON_COVER * 2)
			elseif var_89_0[iter_89_12] == arg_89_2._card._owner._opponent._fieldCard then
				var_89_1 = var_89_1 + 2^(Data.MAX_CARD_COUNT_ON_COVER * 2 + 1)
			else
				var_89_1 = var_89_1 + 2^(var_89_0[iter_89_12]._pos + (var_89_0[iter_89_12]._owner == arg_89_2._card._owner and 0 or Data.MAX_CARD_COUNT_ON_COVER) - 1)
			end
		end
	elseif arg_89_2._card:isSkillAtIndex(4465, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil or arg_89_2._card:isSkillAtIndex(4798, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_40 = Data._skillInfo[4465]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterEquipMagicCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_40._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4486, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_41 = Data._skillInfo[4486]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_41._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4529, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_42 = Data._skillInfo[4529]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInTypeCards(arg_89_0._player:getBattleCardsByKeywordGroup("P", var_89_42._refCards), Data.CardType.magic))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4572, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_43 = Data._skillInfo[4572]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.magic), var_89_43._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(4589) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_44 = B.mergeTable({
			arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster, Data.CARD_MAX_LEVEL, var_89_0[1]),
			arg_89_0._player._opponent:getBattleCardsByType("G", Data.CardType.monster)
		})

		if #var_89_44 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_44, 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:hasSkillFast(4594) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_45 = Data._skillInfo[4594]
		local var_89_46 = B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("GP", var_89_45._refCards[2])))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_46, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4596, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_47 = Data._skillInfo[4596]
		local var_89_48 = B.sortCardsByBoardPos(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByHp("P", 0), var_89_47._refCards[1]))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_48, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(4628) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_49 = Data._skillInfo[4628]
		local var_89_50 = arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryGroupCards(arg_89_0._player:getBattleCardsByMaxStar("L", var_89_49._val[1]), var_89_49._refCards))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_50, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4631, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_51 = Data._skillInfo[4631]
		local var_89_52 = arg_89_0._player:filterCanChangeToHandCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_51._refCards[2]), arg_89_2._card))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_52, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4633, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_53 = Data._skillInfo[4633]
		local var_89_54 = arg_89_0._player:filterCanChangeToBoardCards(B.filterXYZCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_53._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]), true))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_54, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(4666) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(4678, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_55 = Data._skillInfo[4678]
		local var_89_56 = arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("L", var_89_55._refCards[2]), nil, nil, nil, true)

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_56, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(4689) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:hasSkillFast(4701) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(4728, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_57 = Data._skillInfo[4728]
		local var_89_58 = B.filterFirstCards(arg_89_0._player:getBattleCards("P", Data.CARD_MAX_LEVEL, var_89_0[1]), 2)

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_58, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4804, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4821, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = (arg_89_1._choiceParam or 0) * 10 + var_89_0[1]._pos

		if #arg_89_1._cardInfos > 1 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterExcludeCards(arg_89_1._cardInfos, var_89_0)), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(4827, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_59 = Data._skillInfo[4827]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_59._refCards[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4840, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_60 = Data._skillInfo[4840]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(4872) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_61 = Data._skillInfo[4872]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByMinStar("G", 0)), 2, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(4872) and arg_89_1._choiceParam ~= nil then
		arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_0._player:getCardById(arg_89_1._choiceParam),
			_choice = (var_89_0[1]._id * BattleData.UseCardId.id_group + var_89_0[2]._id) * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase
		})

		return
	elseif arg_89_2._card:isSkillAtIndex(4941, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_62 = Data._skillInfo[4941]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterNotSameNameCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("P", {
			Data.CardType.magic,
			Data.CardType.trap
		}), var_89_62._refCards[1]), arg_89_2._card))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4942, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_63 = arg_89_0._player._opponent:getBattleCards("BCSD")

		if #var_89_63 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_63), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(4944, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_64 = Data._skillInfo[4944]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterNotInStarCards(arg_89_0._player:getBattleCardsByKeywordGroup("P", var_89_64._refCards), var_89_0[1]:getStar()), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4983, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_65 = Data._skillInfo[4983]
		local var_89_66 = arg_89_0._player._opponent:getBattleCards("BCSD")

		if #var_89_66 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_66), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:hasSkillFast(4984) and arg_89_3 == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_67 = Data._skillInfo[4984]
		local var_89_68 = arg_89_0._player:filterCanChangeToHandCards(B.mergeTable({
			arg_89_0._player:getBattleCardsByInfoId("P", var_89_67._refCards[1]),
			arg_89_0._player:getBattleCardsByKeywordGroup("P", {
				var_89_67._refCards[2],
				var_89_67._refCards[3]
			})
		}))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_0:getCardSprite(var_89_0[1]), B.sortCardsByBoardPos(var_89_68), 2, arg_89_1._choiceBase)
	elseif arg_89_2._card:isSkillAtIndex(4991, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("CSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(4993, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_69 = Data._skillInfo[4993]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster), var_89_69._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkills({
		5104
	}) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_70 = Data._skillInfo[5104]
		local var_89_71 = B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterInNatureCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_70._val[1]), var_89_70._refCards[2]), var_89_70._refCards[3])))

		if #var_89_71 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_71, 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:hasSkills({
		5118
	}) and arg_89_1._choiceBase % BattleData.ChoiceId.stage_size_1 == 1 and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_72 = Data._skillInfo[5118]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterNotBindedCards(arg_89_0._player:getBattleCardsByKeyword("B", var_89_72._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]), var_89_0[1]:getAlterMagicInfoId()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5232) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_73 = Data._skillInfo[5232]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_73._refCards[1]), var_89_0[1]), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5283, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(5285, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 2, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5285, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam ~= nil then
		local var_89_74 = {
			arg_89_0._player:getCardById(arg_89_1._choiceParam)
		}

		for iter_89_13 = 1, #var_89_0 do
			var_89_74[#var_89_74 + 1] = var_89_0[iter_89_13]
		end

		var_89_1 = arg_89_0._player:getBCSDCardChoice(var_89_74)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5332) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_75 = Data._skillInfo[5332]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5343) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_76 = Data._skillInfo[5343]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5440, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_77 = Data._skillInfo[5440]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterXYZStarCards(B.filterXYZCards(arg_89_0._player:getBattleCardsByNature("R", var_89_77._refCards[1]), true), var_89_0[1]._info._star + 1), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5445) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_78 = Data._skillInfo[5445]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_78._refCards[1]), var_89_0[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5450, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		if arg_89_3 == nil then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_0:getCardSprite(var_89_0[1]), arg_89_0._player:getBattleCards2By5450(var_89_0[1]), 1, arg_89_1._choiceBase)
		else
			var_89_1 = var_89_0[1]._id

			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterSyncCards(arg_89_0._player:getBattleCardsByStar("R", arg_89_3._card:getStar() + var_89_0[1]:getStar()), true), true, true, nil, true), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5461) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_79 = Data._skillInfo[5461]

		if #arg_89_0._player:getBattleCardsByInfoId("B", var_89_79._refCards[3]) > 0 and #arg_89_0._player._opponent:getBattleCards("BCSD") > 1 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD", Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(5463, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_80 = Data._skillInfo[5463]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_80._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5472) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_81 = Data._skillInfo[5472]
		local var_89_82 = arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster, Data.CARD_MAX_LEVEL, var_89_0[1])

		if #var_89_82 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_82, 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5476) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_83 = Data._skillInfo[5476]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("BG", Data.CardType.monster), var_89_83._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5502, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_84 = Data._skillInfo[5502]
		local var_89_85 = B.filterXYZCards(arg_89_0._player:getBattleCardsByCategory("B", var_89_84._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]), true)

		if #var_89_85 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_85), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5503) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(5505, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = (arg_89_1._choiceParam or 0) * 10 + var_89_0[1]._pos

		if #arg_89_1._cardInfos > 1 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterExcludeCards(arg_89_1._cardInfos, var_89_0)), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5508) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBoardCards(), BattleData.PositiveType.shieldTrap)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5517) then
		if arg_89_1._choiceParam == nil then
			var_89_1 = var_89_0[1]._id

			local var_89_86 = Data._skillInfo[5517]
			local var_89_87 = B.filterInCategoryCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster, Data.CARD_MAX_LEVEL, var_89_0[1]), var_89_86._refCards[3])

			return arg_89_0:showChoiceGrave(arg_89_2, nil, B.sortCardsByBoardPos(var_89_87), 2, arg_89_1._choiceBase, var_89_1)
		else
			for iter_89_14 = #var_89_0, 1, -1 do
				var_89_1 = var_89_1 * BattleData.UseCardId.id_group + var_89_0[iter_89_14]._id
			end

			return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_89_2._card,
				_target = arg_89_0._player:getCardById(arg_89_1._choiceParam),
				_choice = var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase
			})
		end
	elseif arg_89_2._card:isSkillAtIndex(5539, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("G"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5543) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_88 = Data._skillInfo[5543]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_88._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5561, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_89 = Data._skillInfo[5561]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("B", var_89_89._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5566, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_90 = Data._skillInfo[5566]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster), var_89_90._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5571, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_91 = Data._skillInfo[5571]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoIdGroup("G", var_89_91._refCards)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5572, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_92 = Data._skillInfo[5572]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByInfoIdGroup("G", var_89_92._refCards), true, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5595) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(5597, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_93 = Data._skillInfo[5597]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterHasOppoShieldCards(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5603, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_94 = Data._skillInfo[5603]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByNature("B", var_89_94._refCards[2], Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5605, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_95 = Data._skillInfo[5605]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBoardCards(), BattleData.PositiveType.shieldTrap, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5608) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(5614, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_96 = Data._skillInfo[5614]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(5617, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_97 = Data._skillInfo[5617]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:filterCanChangeToHandCards(arg_89_0._player._opponent:getBoardCards())), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5622) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_98 = Data._skillInfo[5622]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("B", Data.CARD_MAX_LEVEL, var_89_0[1]))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5624) and arg_89_3 == nil then
		local var_89_99 = Data._skillInfo[5624]
		local var_89_100 = B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD", Data.CARD_MAX_LEVEL, var_89_0[1]))
		})

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_0:getCardSprite(var_89_0[1]), var_89_100, math.min(2, #var_89_100), arg_89_1._choiceBase)
	elseif arg_89_2._card:isSkillAtIndex(5646, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_101 = Data._skillInfo[5646]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_101._refCards[2]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		6265
	}) and arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_102 = Data._skillInfo[6265]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:getBattleCardsByKeyword("G", var_89_102._refCards[1]), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		6286
	}) and arg_89_2._card._status == BattleData.CardStatus.board and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_103 = Data._skillInfo[6286]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByNature("P", var_89_103._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6365, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_104 = Data._skillInfo[6365]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterCanBindAlterMagicCards(B.filterAdjustCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_104._refCards[1]), true), arg_89_2._card), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6396, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_105 = Data._skillInfo[6396]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6507, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_106 = Data._skillInfo[6507]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		6616
	}) and arg_89_2._card._status == BattleData.CardStatus.grave and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_107 = Data._skillInfo[6616]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.mergeTable({
			arg_89_0._player:getBattleCardsByAtkDef("G", 2400, 1000),
			arg_89_0._player:getBattleCardsByAtkDef("G", 2800, 1000)
		})), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6618, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_108 = Data._skillInfo[6618]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_108._refCards[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6619, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_109 = Data._skillInfo[6619]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInStarCards(B.filterAdjustCards(arg_89_0._player:getBattleCards("P"), true), var_89_0[1]:getStar())), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6679, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_110 = Data._skillInfo[6679]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6732, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_111 = Data._skillInfo[6732]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBattleCards("BCSD"), BattleData.PositiveType.shieldMonster)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6733, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:filterCanChangeToHandCards(B.filterNoShieldCards(arg_89_0._player._opponent:getBattleCards("BCSD"), BattleData.PositiveType.shieldMonster))), 2, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6733, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam ~= nil then
		local var_89_112 = {
			arg_89_0._player:getCardById(arg_89_1._choiceParam)
		}

		for iter_89_15 = 1, #var_89_0 do
			var_89_112[#var_89_112 + 1] = var_89_0[iter_89_15]
		end

		var_89_1 = arg_89_0._player:getBCSDCardChoice(var_89_112)
	elseif arg_89_2._card:isSkillAtIndex(6735, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_113 = Data._skillInfo[6735]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("G")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6746, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_114 = Data._skillInfo[6746]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByStarGroup("G", {
			var_89_114._refCards[2],
			var_89_114._refCards[3]
		}), var_89_114._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6772, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_115 = Data._skillInfo[6772]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.magic), var_89_115._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6792, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		for iter_89_16 = 1, #var_89_0 do
			if var_89_0[iter_89_16] == arg_89_2._card._owner._opponent._fieldCard then
				var_89_1 = var_89_1 + 2^(Data.MAX_CARD_COUNT_ON_BOARD + Data.MAX_CARD_COUNT_ON_COVER)
			elseif var_89_0[iter_89_16]._status ~= BattleData.CardStatus.board then
				var_89_1 = var_89_1 + 2^(Data.MAX_CARD_COUNT_ON_BOARD + var_89_0[iter_89_16]._pos - 1)
			else
				var_89_1 = var_89_1 + 2^(var_89_0[iter_89_16]._pos - 1)
			end
		end
	elseif arg_89_2._card:isSkillAtIndex(6795, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_116 = Data._skillInfo[6795]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterXYZCards(arg_89_0._player:getBattleCardsByKeyword("B", var_89_116._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]), true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6861, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		for iter_89_17 = 1, #var_89_0 do
			if var_89_0[iter_89_17] == arg_89_2._card._owner._fieldCard then
				var_89_1 = var_89_1 + 2^(Data.MAX_CARD_COUNT_ON_COVER * 2)
			elseif var_89_0[iter_89_17] == arg_89_2._card._owner._opponent._fieldCard then
				var_89_1 = var_89_1 + 2^(Data.MAX_CARD_COUNT_ON_COVER * 2 + 1)
			else
				var_89_1 = var_89_1 + 2^(var_89_0[iter_89_17]._pos + (var_89_0[iter_89_17]._owner == arg_89_2._card._owner and 0 or Data.MAX_CARD_COUNT_ON_COVER) - 1)
			end
		end
	elseif arg_89_2._card:isSkillAtIndex(6841, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_117 = Data._skillInfo[6841]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_2._card:getBindedEquipsByKeyword(var_89_117._refCards[1]), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6848, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_118 = Data._skillInfo[6848]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterEquipMagicCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_118._refCards[2])))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6921, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_119 = Data._skillInfo[6921]
		local var_89_120 = B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_119._refCards[1])))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_120, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6964, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6978, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSDG")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(6982, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_121 = Data._skillInfo[6982]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByInfoIdGroup("B", {
			var_89_121._refCards[2],
			var_89_121._refCards[3]
		})), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2111, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2112, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_122 = Data._skillInfo[2112]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoIdGroup("P", var_89_122._refCards))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2116, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(2117, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_123 = arg_89_0._player._opponent:getBoardCards()

		if #var_89_123 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_123), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(2135, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_124 = Data._skillInfo[2135]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByStarGroup("G", {
			7,
			8
		}), var_89_124._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2142, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(2155, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		if var_89_0[1]:isMerge() then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterMergeCards(arg_89_0._player._opponent:getBoardCards())), 1, arg_89_1._choiceBase, var_89_1)
		elseif var_89_0[1]:isSync() then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterSyncCards(arg_89_0._player._opponent:getBoardCards(), true)), 1, arg_89_1._choiceBase, var_89_1)
		elseif var_89_0[1]:isXYZ() then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterXYZCards(arg_89_0._player._opponent:getBoardCards(), true)), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(2160, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(2196, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2203, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD"))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2209, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterNormalCards(arg_89_0._player:getBattleCards("G")))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2212, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2279, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_125 = Data._skillInfo[2279]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster, Data.CARD_MAX_LEVEL, var_89_0[1]), var_89_125._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2320, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_126 = Data._skillInfo[2320]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterMoreThanStarCards(arg_89_0._player:getBattleCardsByMaxQuality("G", 4), var_89_126._val[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2341, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_127 = Data._skillInfo[2341]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD", Data.CARD_MAX_LEVEL, arg_89_2._card))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2359, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2384, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(2389, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2392, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_128 = Data._skillInfo[2392]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_128._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2400, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2409, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_129 = Data._skillInfo[2409]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByCategory("H", var_89_129._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2429, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_130 = Data._skillInfo[2429]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterSyncCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByStar("R", var_89_0[1]:getStar() + arg_89_2._card:getStar()), var_89_130._refCards[1]), true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2430, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_131 = Data._skillInfo[2430]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterAdjustCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByHp("P", 0), var_89_131._refCards[1]), true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2434, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_132 = Data._skillInfo[2434]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCards("B", Data.CARD_MAX_LEVEL, var_89_0[1]))),
			B.sortCardsByBoardPos(arg_89_0._player._opponent:filterCanChangeToHandCards(arg_89_0._player._opponent:getBoardCards()))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2441, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_133 = Data._skillInfo[2441]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2449, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_134 = Data._skillInfo[2449]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByMinStar("B", 0)),
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCardsByMinStar("B", 0))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2450, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_135 = Data._skillInfo[2450]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByMinStar("B", 0)),
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCardsByMinStar("B", 0))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2486, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("CSD"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2487, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_136 = Data._skillInfo[2487]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMaxStar("G", 7), var_89_136._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2534, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_137 = Data._skillInfo[2534]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_137._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2562, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_138 = Data._skillInfo[2562]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoId("P", var_89_138._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2578, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_139 = Data._skillInfo[2578]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterNotEqualInfoIdExCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_139._refCards[1]), var_89_139._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2585, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_140 = Data._skillInfo[2585]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByNature("B", var_89_140._refCards[1], Data.CARD_MAX_LEVEL, arg_89_2._card)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2586, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2587, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_141 = Data._skillInfo[2587]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByNature("B", var_89_141._refCards[1], Data.CARD_MAX_LEVEL, arg_89_2._card)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2588, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()),
			B.sortCardsByBoardPos(arg_89_0._player:getBoardCards())
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2598, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD"))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2599, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:filterCanChangeToHandCards(arg_89_0._player._opponent:getBoardCards())),
			B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBoardCards()))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2602, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("B", Data.CARD_MAX_LEVEL, var_89_0[1]))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2615, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_142 = Data._skillInfo[2615]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMinStar("B", var_89_0[1]:getStar() + 1), var_89_142._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2739, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2745, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(2750, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_143 = Data._skillInfo[2750]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMinStar("G", var_89_143._val[1], Data.CARD_MAX_LEVEL, var_89_0[1]), var_89_143._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2772, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_144 = Data._skillInfo[2772]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_144._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2774, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_145 = Data._skillInfo[2774]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_145._refCards[1]), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2776, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = arg_89_0._player:getBCSDCardChoice(var_89_0)

		local var_89_146 = Data._skillInfo[2776]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2785, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_147 = Data._skillInfo[2785]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterXYZCards(arg_89_0._player:getBattleCards("B", Data.CARD_MAX_LEVEL, var_89_0[1]), false)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2787, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_148 = Data._skillInfo[2787]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("B", var_89_148._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2789, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_149 = Data._skillInfo[2789]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_149._refCards[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2806, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_150 = Data._skillInfo[2806]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMaxStar("G", var_89_150._val[1]), var_89_150._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2811, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2813, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_151 = Data._skillInfo[2813]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByKeywordGroup("P", var_89_151._refCards))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2838, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_152 = Data._skillInfo[2838]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("B", var_89_152._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]._binds[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2867, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_153 = Data._skillInfo[2867]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMaxStar("G", var_89_153._val[1]), var_89_153._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2879, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(2886, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_154 = Data._skillInfo[2886]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByStar("P", var_89_154._val[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2915, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_155 = Data._skillInfo[2915]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterNotSameNameCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster, Data.CARD_MAX_LEVEL, var_89_0[1]), var_89_155._refCards[1]), arg_89_2._card))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2928, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_156 = Data._skillInfo[2928]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByInfoIdGroup("G", {
			var_89_156._refCards[2],
			var_89_156._refCards[3]
		})), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2930, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = arg_89_0._player:getBCSDCardChoice(var_89_0)

		local var_89_157 = Data._skillInfo[2930]
		local var_89_158 = arg_89_0._player._opponent:getBattleCards("BCSD")

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_158), math.min(#var_89_158, 2), arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2930, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam ~= nil then
		var_89_1 = arg_89_1._choiceParam + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(2942, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_159 = Data._skillInfo[2942]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2951, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_160 = Data._skillInfo[2951]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2959, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_161 = Data._skillInfo[2959]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:getBattleCardsByMaxStar("G", var_89_161._val[1]), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2963, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_162 = Data._skillInfo[2963]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterSyncCards(arg_89_0._player:getBattleCardsByCategoryAndNature("G", var_89_162._refCards[2], var_89_162._refCards[3]), true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2969, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_163 = Data._skillInfo[2969]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterXYZCards(arg_89_0._player:getBoardCards(), true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(2964, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceNumber(arg_89_2, arg_89_3, 1, 8, var_89_1 * BattleData.UseCardId.id_group * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
	elseif arg_89_2._card:isSkillAtIndex(2976, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceNumber(arg_89_2, arg_89_3, 1, 8, var_89_1 * BattleData.UseCardId.id_group * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
	elseif arg_89_2._card:isSkillAtIndex(2986, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBoardCards(), BattleData.PositiveType.shieldMonster)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9009, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterCanBeSacrificedCards(arg_89_0._player._opponent:getBoardCards())), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9034, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCardsByBuff("B", true, BattleData.PositiveType.defendPosture)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9051, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_164 = Data._skillInfo[9051]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByCategory("BHG", var_89_164._refCards[2], Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9052, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_165 = Data._skillInfo[9051]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByCategory("BHG", var_89_165._refCards[2], Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9071, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9072, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_166 = Data._skillInfo[9072]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD", Data.CARD_MAX_LEVEL, var_89_0[1])),
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD"))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9092, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9124, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_167 = Data._skillInfo[9124]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterNotEqualInfoIdCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_167._refCards[1]), var_89_167._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9142, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9165, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9168, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9189, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9198, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_168 = Data._skillInfo[9198]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_168._refCards[1]), arg_89_2._card)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9204, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("CSD"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9213, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_169 = Data._skillInfo[9213]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_169._refCards[1]), arg_89_2._card)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9214, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_170 = Data._skillInfo[9214]

		var_89_1 = var_89_0[1]._id

		local var_89_171 = arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMinStar("P", var_89_170._val[1]), var_89_170._refCards[1]))

		if #var_89_171 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_171), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(9218, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_172 = Data._skillInfo[9218]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("P", {
			Data.CardType.magic,
			Data.CardType.trap
		}), var_89_172._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9220, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSDG")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9227, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9230, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9258, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterDualCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster, Data.CARD_MAX_LEVEL, var_89_0[1])))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9260, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9269, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9282, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("B", Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9289, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9305, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_173 = Data._skillInfo[9305]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInNatureCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_173._val[1]), var_89_173._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9306, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_174 = Data._skillInfo[9306]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterInNatureCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_174._val[1]), var_89_174._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9314, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_175 = Data._skillInfo[9314]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByStar("P", var_89_175._val[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9320, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("CSD"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9323, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9330, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_89_176 = Data._skillInfo[9330]
		local var_89_177 = B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("H", Data.CardType.monster), var_89_176._refCards[1])

		for iter_89_18 = 1, #var_89_177 do
			var_89_177[iter_89_18]._tempPos = iter_89_18
		end

		for iter_89_19 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_19]._tempPos - 1)
		end

		for iter_89_20 = 1, #var_89_177 do
			var_89_177[iter_89_20]._tempPos = nil
		end
	elseif arg_89_2._card:hasSkillFast(9343) then
		for iter_89_21 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_21]._pos - 1)
		end
	elseif arg_89_2._card:isSkillAtIndex(9373, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterSustainableMagicCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.magic)))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9375, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.mergeTable({
			arg_89_0._player:getBattleCardsByType("G", Data.CardType.rare, Data.CARD_MAX_LEVEL, var_89_0[1]),
			arg_89_0._player._opponent:getBattleCardsByType("G", Data.CardType.rare, Data.CARD_MAX_LEVEL, var_89_0[1])
		}), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9378, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_178 = Data._skillInfo[9378]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMaxStar("HG", var_89_0[1]:getStar()), var_89_178._refCards[2]), var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9392, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_179 = Data._skillInfo[9378]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_0[1]:getStar()), var_89_179._refCards[2]), var_89_0[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9382, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:filterCanChangeToHandCards(arg_89_0._player._opponent:getBattleCards("CSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9396, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_180 = Data._skillInfo[9396]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNotBindedAllInfoIdGroupCards(arg_89_0._player:getBattleCardsByInfoId("B", var_89_180._refCards[2]), {
			var_89_180._refCards[3],
			var_89_180._refCards[4],
			var_89_180._refCards[5],
			var_89_180._refCards[6],
			var_89_180._refCards[7]
		})), 1, arg_89_1._choiceBase, var_89_1)
	elseif (arg_89_2._card:isSkillAtIndex(9480, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(9481, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))) and arg_89_1._choiceParam == nil then
		local var_89_181 = Data._skillInfo[9480]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_181._refCards[2]), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9485, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_182 = Data._skillInfo[9485]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.mergeTable({
			arg_89_0._player:getBattleCardsByType("G", Data.CardType.trap),
			arg_89_0._player._opponent:getBattleCardsByType("G", Data.CardType.trap)
		})), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9497, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_183 = Data._skillInfo[9497]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoIdGroup("P", var_89_183._refCards))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9513, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9515, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9518, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterXYZCards(arg_89_0._player:getBoardCards(), true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9523, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9556, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("C"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9563, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_184 = Data._skillInfo[9563]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_184._refCards[1]), arg_89_2._card)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9593, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_185 = Data._skillInfo[9593]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByCategory("P", var_89_185._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9600, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_186 = Data._skillInfo[9600]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterNotSameNameCards(B.filterNotInStarCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_186._refCards[1]), var_89_0[1]:getStar()), arg_89_2._card))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9614, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_187 = Data._skillInfo[9614]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_187._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9615, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_188 = Data._skillInfo[9615]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_188._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9638, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_189 = Data._skillInfo[9638]

		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByCategory("P", var_89_189._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9694, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		if #var_89_0 > 0 then
			var_89_1 = (arg_89_1._choiceParam or 0) * 10 + var_89_0[1]._pos

			if #arg_89_1._cardInfos > 1 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterExcludeCards(arg_89_1._cardInfos, var_89_0)), 1, arg_89_1._choiceBase, var_89_1)
			end
		else
			var_89_1 = arg_89_1._choiceParam or 0
		end
	elseif arg_89_2._card:isSkillAtIndex(9712, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("R"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9721, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9733, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_190 = Data._skillInfo[9733]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterUniqueInfoIdCards(arg_89_0._player:getBattleCardsByCategory("G", var_89_190._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9739, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD"))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9763, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		if arg_89_3 == nil then
			var_89_1 = var_89_0[1]._id

			local var_89_191 = Data._skillInfo[9763]
			local var_89_192 = B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMinStar("BH", 0), var_89_191._refCards[1])

			return arg_89_0:showChoiceGrave(arg_89_2, {
				_card = var_89_0[1]
			}, B.sortCardsByBoardPos(var_89_192), #var_89_192, arg_89_1._choiceBase)
		else
			var_89_1 = 0

			for iter_89_22 = 1, #var_89_0 do
				local var_89_193 = var_89_0[iter_89_22]._pos

				if var_89_0[iter_89_22]._status == BattleData.CardStatus.hand then
					var_89_193 = var_89_193 + Data.MAX_CARD_COUNT_ON_BOARD + 1
				end

				var_89_1 = var_89_1 + 2^var_89_193
			end
		end
	elseif arg_89_2._card:isSkillAtIndex(9766, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9768, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(9785, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_194 = Data._skillInfo[9785]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_194._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9786, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_195 = Data._skillInfo[9786]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9815, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD"))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9841, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_196 = arg_89_0._player:getBattleCardsByType("G", Data.CardType.magic)
		local var_89_197 = B.filterSustainableMagicCards(var_89_196)

		B.appendTable(var_89_197, B.filterFieldMagicCards(var_89_196))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(var_89_197), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9851, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_198 = Data._skillInfo[9851]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_198._refCards[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9867, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_199 = Data._skillInfo[9867]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByMaxStar("H", var_89_0[1]:getStar())), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9916, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_200 = Data._skillInfo[9916]
		local var_89_201 = #arg_89_0._player:getBattleCardsByInfoId("SD", var_89_200._refCards[2]) > 0
		local var_89_202 = arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_200._refCards[1]))

		if var_89_201 then
			B.appendTable(var_89_202, arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByCategory("P", var_89_200._refCards[3])))

			var_89_202 = B.filterUniqueInfoIdCards(var_89_202)
		end

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_202), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9917, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_203 = Data._skillInfo[9917]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMinStar("H", var_89_0[1]:getStar()), var_89_203._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9918, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_204 = Data._skillInfo[9918]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByCategory("B", var_89_204._refCards[1], Data.CARD_MAX_LEVEL, arg_89_2._card), var_89_204._refCards[1]), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9934, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterFieldMagicCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.magic)))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9944, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._alreadySatisfied then
		arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = arg_89_1._choiceBase
		})
	elseif arg_89_2._card:isSkillAtIndex(9956, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterXYZCards(arg_89_0._player:getBattleCardsByNoBuff("B", true, BattleData.PositiveType.xyzMark), true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9960, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_205 = Data._skillInfo[9960]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("B", var_89_205._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9965, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_206 = Data._skillInfo[9965]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoId("PG", var_89_206._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9983, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_207 = Data._skillInfo[9983]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_207._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(9984, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_208 = Data._skillInfo[9984]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("HP", Data.CardType.monster, Data.CARD_MAX_LEVEL, var_89_0[1]), var_89_208._refCards[2]), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13002, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_209 = Data._skillInfo[13002]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoIdGroup("P", {
			var_89_209._refCards[2],
			var_89_209._refCards[3]
		}))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13009, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(13039, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("G"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13044, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = (arg_89_1._choiceParam or 0) * 10 + var_89_0[1]._pos

		if #arg_89_1._cardInfos > 1 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterExcludeCards(arg_89_1._cardInfos, var_89_0)), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(13045, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = (arg_89_1._choiceParam or 0) * 10 + var_89_0[1]._pos

		if #arg_89_1._cardInfos > 1 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterExcludeCards(arg_89_1._cardInfos, var_89_0)), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif (arg_89_2._card:hasSkillFast(14654) or (arg_89_1._choiceBase ~= nil and arg_89_2._card:isSkillAtIndex(14654, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)))) and #var_89_0 >= 2 then
		var_89_1 = var_89_0[1]._id * BattleData.UseCardId.id_group + var_89_0[2]._id
	elseif (arg_89_2._card:hasSkillFast(14656) or (arg_89_1._choiceBase ~= nil and arg_89_2._card:isSkillAtIndex(14656, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)))) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id
		local oppTargets = {}
		if arg_89_0._player._opponent then
			for _, c in ipairs(arg_89_0._player._opponent:getBattleCards("B")) do
				table.insert(oppTargets, c)
			end
			for _, c in ipairs(arg_89_0._player._opponent:getBattleCards("T")) do
				table.insert(oppTargets, c)
			end
		end
		if #oppTargets > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(oppTargets), 1, arg_89_1._choiceBase, var_89_1)
		else
			var_89_1 = var_89_0[1]._id * BattleData.UseCardId.id_group
		end
	elseif (arg_89_2._card:hasSkillFast(14656) or (arg_89_1._choiceBase ~= nil and arg_89_2._card:isSkillAtIndex(14656, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)))) and arg_89_1._choiceParam ~= nil then
		var_89_1 = arg_89_1._choiceParam * BattleData.UseCardId.id_group + var_89_0[1]._id
	elseif arg_89_2._card:hasSkills({ 14619, 14620, 14622, 14623, 14662, 14638, 14672 }) or arg_89_2._card:hasSkillFast(14662) or arg_89_2._card:hasSkillFast(14638) or arg_89_2._card:hasSkillFast(14672) or arg_89_2._card._infoId == 10084 then
		var_89_1 = var_89_0[1]._id
	elseif arg_89_2._card:isSkillAtIndex(13054, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_210 = Data._skillInfo[13054]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("P", var_89_210._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13068, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_211 = Data._skillInfo[13068]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterNormalTrapCards(arg_89_0._player:getBattleCardsByType("GL", Data.CardType.trap))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13072, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_212 = Data._skillInfo[13072]
		local var_89_213 = B.filterNotBindedCards(arg_89_0._player:getBattleCardsByKeyword("B", var_89_212._refCards[2]), var_89_0[1]:getAlterMagicInfoId())

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_213), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13106, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(13138, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(13141, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceNumber(arg_89_2, arg_89_3, 1, 8, var_89_1 * BattleData.UseCardId.id_group * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
	elseif arg_89_2._card:isSkillAtIndex(13147, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = 0

		for iter_89_23 = 1, #var_89_0 do
			local var_89_214 = var_89_0[iter_89_23]._pos

			if var_89_0[iter_89_23]._status == BattleData.CardStatus.hand then
				var_89_214 = var_89_214 + Data.MAX_CARD_COUNT_ON_BOARD + 1
			end

			var_89_1 = var_89_1 + 2^var_89_214
		end
	elseif arg_89_2._card:isSkillAtIndex(13149, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(13155, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = 0

		for iter_89_24 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_24]._pos - 1)
		end

		local var_89_215 = Data._skillInfo[13155]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13156, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = 0

		for iter_89_25 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_25]._pos - 1)
		end

		local var_89_216 = Data._skillInfo[13156]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_216._refCards[1]), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13157, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = 0

		for iter_89_26 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_26]._pos - 1)
		end

		local var_89_217 = Data._skillInfo[13157]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterHasOppoShieldCards(arg_89_0._player._opponent:getBoardCards())), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13165, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_218 = Data._skillInfo[13165]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByStar("P", var_89_218._val[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13168, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_219 = Data._skillInfo[13168]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterNotSameNameCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_219._refCards[1]), var_89_0[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13185, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_220 = Data._skillInfo[13185]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByCategory("H", var_89_220._refCards[1], Data.CARD_MAX_LEVEL, arg_89_2._card)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13218, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13220, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13221, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13223, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(13231, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(13275, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(13276, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_89_221 = arg_89_0._player:filterCanChangeToHandCards(B.filterNoSkillCards(arg_89_0._player:getBattleCards("H"), arg_89_2._card._skills[1]._id))

		for iter_89_27 = 1, #var_89_221 do
			var_89_221[iter_89_27]._tempPos = iter_89_27
		end

		for iter_89_28 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_28]._tempPos - 1)
		end

		for iter_89_29 = 1, #var_89_221 do
			var_89_221[iter_89_29]._tempPos = nil
		end
	elseif arg_89_2._card:isSkillAtIndex(13296, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_222 = Data._skillInfo[13296]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterLinkCards(arg_89_0._player:getBattleCardsByCategory("G", var_89_222._refCards[1]), false)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13318, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_223 = Data._skillInfo[13318]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster), var_89_223._refCards[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13321, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_224 = Data._skillInfo[13321]
		local var_89_225 = arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_224._refCards[1]))

		if #var_89_225 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_225, 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(13330, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_226 = Data._skillInfo[13330]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterDieByAttackOrEffectCards(B.mergeTable({
			B.filterOnGraveRoundCards(arg_89_0._player._graveCards, arg_89_0._player._round),
			B.filterOnGraveEndRoundCards(arg_89_0._player._opponent._graveCards, arg_89_0._player._opponent._endRound)
		}))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13332, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_227 = Data._skillInfo[13332]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNotActionedCards(arg_89_0._player:getBattleCardsByMaxQuality("B", var_89_227._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13365, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_228 = Data._skillInfo[13365]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("PG", {
			Data.CardType.magic,
			Data.CardType.trap
		}), var_89_228._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13367, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_229 = Data._skillInfo[13367]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13370, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		for iter_89_30 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_30]._pos - 1)
		end
	elseif arg_89_2._card:isSkillAtIndex(13371, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(13373, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_230 = Data._skillInfo[13373]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13380, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_231 = Data._skillInfo[13380]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player._opponent:getBattleCardsByMaxQuality("G", var_89_231._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13398, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_232 = Data._skillInfo[13398]
		local var_89_233 = arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_232._refCards[1]))

		if #var_89_233 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_233), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(13401, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_234 = Data._skillInfo[13401]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:filterCanChangeToHandCards(arg_89_0._player._opponent:getBoardCards())), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13405, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_235 = Data._skillInfo[13405]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_235._refCards[2]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13408, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_236 = Data._skillInfo[13408]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:getBattleCardsByInfoIdGroup("BSD", var_89_236._refCards), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13411, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_237 = Data._skillInfo[13411]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_237._refCards[1]), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13430, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_238 = Data._skillInfo[13430]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13432, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_239 = Data._skillInfo[13432]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13452, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_240 = Data._skillInfo[13452]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13468, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_241 = Data._skillInfo[13468]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:filterCanChangeToHandCards(arg_89_0._player._opponent:getBattleCards("BCSD"))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13538, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_242 = Data._skillInfo[13538]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_242._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13552, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_243 = Data._skillInfo[13552]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterNotSameNameCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster), var_89_243._refCards[1]), var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13553, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_244 = Data._skillInfo[13553]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNotSameNameCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_244._refCards[1]), var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13572, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_245 = Data._skillInfo[13572]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterNotSameNameCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("P", {
			Data.CardType.magic,
			Data.CardType.trap
		}), var_89_245._refCards[1]), var_89_0[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13602, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_246 = Data._skillInfo[13602]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInTypeCards(arg_89_0._player:getBattleCardsByKeyword("GL", var_89_246._refCards[2]), Data.CardType.monster)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13607, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_247 = Data._skillInfo[13607]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_247._refCards[1]), arg_89_2._card), nil, nil, nil, var_89_0[1]._status == BattleData.CardStatus.board), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13576, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_248 = Data._skillInfo[13576]
		local var_89_249 = B.filterFirstCards(arg_89_0._player:getBattleCards("P", Data.CARD_MAX_LEVEL, var_89_0[1]), 2)

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_249, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13618, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_250 = Data._skillInfo[13618]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_250._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13626, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_251 = Data._skillInfo[13626]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("CSD"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13697, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = (arg_89_1._choiceParam or 0) * 10 + var_89_0[1]._pos

		if #arg_89_1._cardInfos > 1 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterExcludeCards(arg_89_1._cardInfos, var_89_0)), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(13703, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_252 = Data._skillInfo[13703]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNotSameNamesCards(B.mergeTable({
			B.filterSustainableMagicCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.magic), var_89_252._refCards[1])),
			B.filterSustainableTrapCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.trap), var_89_252._refCards[1]))
		}), arg_89_0._player:getBattleCards("CSD"))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13710, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_253 = Data._skillInfo[13710]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.mergeTable({
			B.filterNormalCards(arg_89_0._player:getBattleCardsByType("HP", Data.CardType.monster)),
			B.filterDualCards(arg_89_0._player:getBattleCardsByType("HP", Data.CardType.monster))
		}), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13719, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_254 = arg_89_0._player:filterCanChangeToHandCards(B.filterNoSkillCards(arg_89_0._player:getBattleCards("H"), arg_89_2._card._skills[1]._id))

		for iter_89_31 = 1, #var_89_254 do
			var_89_254[iter_89_31]._tempPos = iter_89_31
		end

		for iter_89_32 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_32]._tempPos - 1)
		end

		for iter_89_33 = 1, #var_89_254 do
			var_89_254[iter_89_33]._tempPos = nil
		end
	elseif arg_89_2._card:isSkillAtIndex(13733, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		local var_89_255 = Data._skillInfo[13733]
		local var_89_256 = arg_89_0._player:getBattleCardsByKeyword("H", var_89_255._refCards[1])

		for iter_89_34 = 1, #var_89_256 do
			var_89_256[iter_89_34]._tempPos = iter_89_34
		end

		for iter_89_35 = 1, #var_89_0 do
			var_89_1 = var_89_1 + 2^(var_89_0[iter_89_35]._tempPos - 1)
		end

		for iter_89_36 = 1, #var_89_256 do
			var_89_256[iter_89_36]._tempPos = nil
		end
	elseif arg_89_2._card:isSkillAtIndex(13747, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceNumber(arg_89_2, arg_89_3, 1, 8, var_89_1 * BattleData.UseCardId.id_group * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
	elseif arg_89_2._card:isSkillAtIndex(13764, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_257 = Data._skillInfo[13764]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_257._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13766, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_258 = Data._skillInfo[13766]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("P", {
			Data.CardType.magic,
			Data.CardType.trap
		}), var_89_258._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13767, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_259 = Data._skillInfo[13767]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_259._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13792, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_260 = Data._skillInfo[13792]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13793, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("CSD"), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13847, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13851, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceNumber(arg_89_2, arg_89_3, 1, 5, var_89_1 * BattleData.UseCardId.id_group * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
	elseif arg_89_2._card:isSkillAtIndex(13959, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(13995, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCardsByNature("B", var_89_0[1]._info._nature)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14010, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(14020, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_261 = Data._skillInfo[14020]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_261._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14047, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_262 = Data._skillInfo[14047]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:getBattleCardsByKeyword("G", var_89_262._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14154, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player:getBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(14163, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14176, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_263 = Data._skillInfo[14176]
		local var_89_264 = arg_89_0._player:filterCanChangeToHandCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_263._val[1]), var_89_263._refCards[1]))

		if var_89_0[1]:getStar() == var_89_263._val[1] then
			B.appendTable(var_89_264, {
				var_89_0[1]
			})
		end

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_264), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14185, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14201, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player._opponent:getSingleBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(14308, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player._opponent:getSingleBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(14325, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceNumber(arg_89_2, arg_89_3, 4, 5, var_89_1 * BattleData.UseCardId.id_group * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
	elseif arg_89_2._card:isSkillAtIndex(14337, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_265 = Data._skillInfo[14337]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_265._refCards[1]), arg_89_2._card), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14411, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_266 = Data._skillInfo[14411]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByNature("G", var_89_266._refCards[1]), arg_89_2._card)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14441, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_267 = Data._skillInfo[14441]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14474, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14534, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14528, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		var_89_1 = var_89_1 + arg_89_0._player._opponent:getSingleBCSDCardChoice(var_89_0)
	elseif arg_89_2._card:isSkillAtIndex(14561, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_268 = Data._skillInfo[14561]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterNotInKeywordCards(arg_89_0._player:getBattleCardsByNature("P", var_89_268._refCards[1]), var_89_268._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14570, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_269 = Data._skillInfo[14570]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("P", {
			Data.CardType.magic,
			Data.CardType.trap
		}), var_89_269._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14579, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_270 = Data._skillInfo[14579]
		local var_89_271 = arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoId("P", var_89_270._refCards[4]))

		if #var_89_271 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_271), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(14701, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		if #var_89_0 >= 2 then
			var_89_1 = var_89_0[1]._id * BattleData.UseCardId.id_group + var_89_0[2]._id
		else
			var_89_1 = var_89_0[1]._id
		end

		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase
		})
	elseif arg_89_2._card:isSkillAtIndex(14709, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id
		arg_89_2._card._vl14709Stage1Id = var_89_1
		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.getVuongLam14709OppoCands(arg_89_0._player), 1, arg_89_1._choiceBase, "vl_14709_oppo")
	elseif (arg_89_2._card:isSkillAtIndex(14703, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14704, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14698, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14634, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14678, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14684, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14685, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14687, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14689, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = arg_89_2._card,
			_target = arg_89_3 ~= nil and arg_89_3._card or nil,
			_choice = var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase
		})
	elseif arg_89_2._card:isSkillAtIndex(14588, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14598, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_272 = Data._skillInfo[14598]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBattleCardsByMaxQuality("BCSD", var_89_272._refCards[2]), BattleData.PositiveType.shieldMonster, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(14604, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_273 = Data._skillInfo[14604]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterInTypeCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_273._refCards[1], Data.CARD_MAX_LEVEL, arg_89_2._card), Data.CardType.monster), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		7113
	}) then
		return arg_89_0:showChoiceSacrifice(arg_89_0:getCardSprite(var_89_0[1]), arg_89_2, arg_89_1._choiceBase + var_89_0[1]._id * BattleData.UseCardId.id_group * BattleData.ChoiceId.stage_2 + 7, nil)
	elseif arg_89_2._card:isSkillAtIndex(7234, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_274 = Data._skillInfo[7234]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.mergeTable({
			B.filterCeremonyMonsterCards(arg_89_0._player:getBattleCardsByNature("P", var_89_274._refCards[1])),
			B.filterCeremonyMagicCards(arg_89_0._player:getBattleCards("P"))
		})), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7244, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_275 = Data._skillInfo[7244]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_275._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7309, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_276 = Data._skillInfo[7309]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByHp("G", 0), var_89_276._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7310, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_277 = Data._skillInfo[7310]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterInCategoryCards(arg_89_0._player:getBattleCardsByHp("L", 0), var_89_277._refCards[1]), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7328, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_278 = Data._skillInfo[7328]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInNatureCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByMinStar("R", var_89_0[1]:getStar()), var_89_278._refCards[1]), var_89_0[1]._info._nature), true, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7336, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7337, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_279 = Data._skillInfo[7337]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_279._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7338, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_280 = Data._skillInfo[7338]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_280._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7365, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_281 = Data._skillInfo[7365]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByCategory("B", var_89_281._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7374, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7380, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_282 = Data._skillInfo[7380]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("B", var_89_282._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7404, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_283 = Data._skillInfo[7404]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInCategoryGroupCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_283._val[1]), {
			var_89_283._refCards[2],
			var_89_283._refCards[3],
			var_89_283._refCards[4]
		}))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7408, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_284 = Data._skillInfo[7408]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterCeremonyMonsterCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_284._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1])), false, true, nil, var_89_0[1]._status == BattleData.CardStatus.board), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7429, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_285 = Data._skillInfo[7429]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_285._val[1]), var_89_285._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7433, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_286 = Data._skillInfo[7433]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByAtkDef("G", 0, 0), var_89_286._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7454, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_287 = Data._skillInfo[7454]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_287._refCards[1]), nil, nil, nil, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7534, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_288 = Data._skillInfo[7534]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_288._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7551, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_289 = Data._skillInfo[7551]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordGroupCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster), var_89_289._refCards)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7566, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_290 = Data._skillInfo[7566]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBattleCards("BSD"), BattleData.PositiveType.shieldMagic)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(7574) and arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_291 = Data._skillInfo[7574]
		local var_89_292 = arg_89_0._player:getBattleCardsByCategory("PH", var_89_291._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1])

		if #var_89_292 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_292), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:hasSkillFast(7578) and arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_293 = Data._skillInfo[7578]
		local var_89_294 = B.filterXYZCards(arg_89_0._player:getBattleCardsByKeyword("B", var_89_293._refCards[1]), true)

		if #var_89_294 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_294), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(7582, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_295 = Data._skillInfo[7582]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterMergeCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_295._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]))), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(7628) and arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_3 == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_296 = Data._skillInfo[7628]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_0:getCardSprite(var_89_0[1]), B.sortCardsByBoardPos(B.filterUniqueInfoIdCards(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_296._refCards[2])))), 2, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7635, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_297 = Data._skillInfo[7635]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("P", {
			Data.CardType.magic,
			Data.CardType.trap
		}), var_89_297._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7640, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_298 = arg_89_0._player._opponent:getBattleCards("BCSD")

		if #var_89_298 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_298), 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:hasSkillFast(7646) and arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_3 == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_299 = Data._skillInfo[7646]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_0:getCardSprite(var_89_0[1]), arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster, Data.MAX_CARD_LEVEL, var_89_0[1]), 2, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7669, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("B", Data.CAR_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7686, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_300 = Data._skillInfo[7686]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByType("H", Data.CardType.monster, Data.CARD_MAX_LEVEL, var_89_0[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7687, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_301 = Data._skillInfo[7687]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("HG", var_89_301._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7705, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_302 = Data._skillInfo[7705]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByStar("HG", var_89_0[1]:getStar())), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7706, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_303 = Data._skillInfo[7706]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterInStarCards(arg_89_0._player:getBattleCardsByMaxQuality("G", var_89_303._refCards[1]), var_89_0[1]._info._star)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7722, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_304 = Data._skillInfo[7722]
		local var_89_305 = arg_89_0._player:filterCanChangeToBoardCards(B.mergeTable({
			arg_89_0._player:getBattleCardsByInfoId("H", var_89_304._refCards[1]),
			B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("H", Data.CardType.monster), var_89_304._refCards[2])
		}))

		if #var_89_305 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_305, 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(7733, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_306 = Data._skillInfo[7733]
		local var_89_307 = arg_89_0._player:filterCanChangeToHandCards(B.filterMoreThanStarCards(arg_89_0._player:getBattleCardsByCategoryAndNature("P", var_89_306._refCards[1], var_89_0[1]._info._nature), var_89_306._val[1]))

		if #var_89_307 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_307, 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(14735, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local tn_deck_monsters = {}
		for _, c in ipairs(arg_89_0._player:getBattleCardsByKeyword("P", 301)) do
			if c:isMonsterRare() then
				table.insert(tn_deck_monsters, c)
			end
		end
		local var_89_307 = arg_89_0._player:filterCanChangeToHandCards(tn_deck_monsters)

		if #var_89_307 > 0 then
			return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_307, 1, arg_89_1._choiceBase, var_89_1)
		end
	elseif arg_89_2._card:isSkillAtIndex(7742, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_308 = Data._skillInfo[7742]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("HG", var_89_308._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]), nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7772, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_309 = Data._skillInfo[7772]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("L", Data.CardType.monster), var_89_309._refCards[1]), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkillFast(7774) and arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_3 == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_310 = Data._skillInfo[7774]
		local var_89_311 = arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordGroupCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), {
			var_89_310._refCards[1],
			var_89_310._refCards[2]
		}))
		local var_89_312 = arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("P", {
			Data.CardType.magic,
			Data.CardType.trap
		}), {
			var_89_310._refCards[1],
			var_89_310._refCards[3]
		}))
		local var_89_313 = arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordGroupCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.magic), {
			var_89_310._refCards[4],
			var_89_310._refCards[5]
		}))

		B.appendTable(var_89_311, var_89_312)
		B.appendTable(var_89_311, var_89_313)

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_0:getCardSprite(var_89_0[1]), B.sortCardsByBoardPos(var_89_311), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7792, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_314 = Data._skillInfo[7792]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7794, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_315 = Data._skillInfo[7794]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterXYZCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_315._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1]), true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7818, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7819, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_316 = Data._skillInfo[7819]
		local var_89_317 = arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByCategory("G", var_89_316._refCards[1]))
		local var_89_318 = {}

		for iter_89_37 = 1, #var_89_317 do
			if var_89_317[iter_89_37] ~= arg_89_2._card and var_89_317[iter_89_37] ~= var_89_0[1] then
				var_89_318[#var_89_318 + 1] = var_89_317[iter_89_37]
			end
		end

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_318, 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(7828, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_319 = Data._skillInfo[7828]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBattleCards("BCSD"), BattleData.PositiveType.shieldMagic, true)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:hasSkills({
		8056
	}) and arg_89_2._card._status == BattleData.CardStatus.show and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_320 = Data._skillInfo[8056]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBattleCards("BCSD"), BattleData.PositiveType.shieldTrap)), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8077, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD"))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8082, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_321 = Data._skillInfo[8082]
		local var_89_322 = B.filterNotBindedCards(arg_89_0._player:getBattleCardsByKeyword("B", var_89_321._refCards[1]), var_89_0[1]:getAlterMagicInfoId())

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_322), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8083, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_323 = Data._skillInfo[8083]
		local var_89_324 = arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_323._refCards[1]), var_89_0[1]))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_324), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8084, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_325 = Data._skillInfo[8084]
		local var_89_326 = arg_89_0._player:filterCanChangeToHandCards(B.filterNotEqualInfoIdCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_325._refCards[1]), var_89_325._refCards[3]))

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_326), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8094, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil or arg_89_2._card:isSkillAtIndex(8145, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
			B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
			B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD"))
		}), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8111, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8123, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_327 = Data._skillInfo[8123]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByCategory("G", var_89_327._refCards[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8124, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8126, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_328 = Data._skillInfo[8126]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByInfoId("B", var_89_328._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_2._card:isSkillAtIndex(8131, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_89_1._choiceParam == nil then
		var_89_1 = var_89_0[1]._id

		local var_89_329 = Data._skillInfo[8131]

		return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("B", var_89_329._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
	elseif arg_89_1._choiceParam == nil then
		local var_89_330, var_89_331 = arg_89_2._card:hasSkills({
			3034,
			3035,
			3073,
			3127,
			3247,
			3248,
			3331,
			3344,
			3365,
			3406,
			3428,
			3473,
			3474,
			3480,
			3484,
			3573,
			3594,
			3707,
			3726,
			3735,
			3741,
			3768,
			3774,
			3775,
			3901,
			3912,
			3935,
			3937,
			3943,
			4117,
			4169,
			4170,
			4174,
			4205,
			4213,
			4238,
			4262,
			4263,
			4288,
			4302,
			4367,
			4413,
			4416,
			4430,
			4436,
			4443,
			4445,
			4463,
			4464,
			4490,
			4495,
			4507,
			4519,
			4532,
			4534,
			4559,
			4644,
			4645,
			4653,
			4655,
			4665,
			4674,
			4684,
			4723,
			4747,
			4750,
			4753,
			4771,
			4783,
			4816,
			5049,
			5067,
			5107,
			5127,
			5156,
			5191,
			5193,
			5237,
			5363,
			5382,
			5403,
			5410,
			5443,
			6274,
			6338,
			6436,
			6437,
			6440,
			6451,
			6452,
			6454,
			6465,
			6476,
			6509,
			6510,
			6511,
			6549,
			6579,
			6598,
			6631,
			6673,
			6675,
			6707,
			6810,
			6894,
			6923,
			6934,
			6946,
			7192,
			7235,
			8018,
			8019,
			8046
		})

		if var_89_330 then
			var_89_1 = var_89_0[1]._id

			local var_89_332 = Data._skillInfo[var_89_331[1]._id]

			if var_89_332._id == 3034 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("SD"), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3035 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()),
					arg_89_0._player._opponent:getBattleCards("CSD")
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3073 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("B", Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3127 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					arg_89_0._player._opponent:getBattleCards("CSD"),
					arg_89_0._player:getBattleCards("CSD")
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3247 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCardsByMaxOriginAtk("B", arg_89_2._card._atk)),
					B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByMaxOriginAtk("B", arg_89_2._card._atk))
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3248 then
				local var_89_333 = arg_89_0._player._opponent:filterCanChangeToBoardCards(arg_89_0._player._opponent:getBattleCardsByType("G", Data.CardType.monster))

				if #var_89_333 > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_333, 1, arg_89_1._choiceBase, var_89_1)
				end
			elseif var_89_332._id == 3331 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3344 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("BSD"), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3365 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("G", var_89_332._val[1]), var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3406 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMinStar("H", var_89_0[1]:getStar()), var_89_332._refCards[1]), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3428 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByNature("G", var_89_332._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3473 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("C"), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3474 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterDefPostureCards(arg_89_0._player._opponent:getBoardCards(), true)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3480 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterSpiritCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3484 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterDefPostureCards(arg_89_0._player._opponent:getBoardCards(), false)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3538 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_332._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3573 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()),
					arg_89_0._player._opponent:getBattleCards("CSD"),
					B.sortCardsByBoardPos(arg_89_0._player:getBoardCards()),
					arg_89_0._player:getBattleCards("CSD")
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3594 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByCategory("P", var_89_332._refCards[2]))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3707 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3726 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3735 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByStar("P", var_89_0[1]:getStar()), var_89_332._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3741 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()),
					arg_89_0._player._opponent:getBattleCards("CSD")
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3768 or var_89_332._id == 3775 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNotBindedCards(arg_89_0._player:getBattleCardsByKeyword("B", var_89_332._refCards[2]), arg_89_2._card:getAlterMagicInfoId())), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3774 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInKeywordCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_0[1]:getStar()), var_89_332._refCards[2]), var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3901 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3912 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3935 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("CSD"), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3937 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterEquipMagicCards(arg_89_0._player:getBattleCardsByType("GP", Data.CardType.magic)))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 3943 then
				local var_89_334 = arg_89_0._player._opponent:getBattleCardsByMaxAtk("B", var_89_0[1]._atk)

				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_334, 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4117 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterAtkEqualCards(arg_89_0._player:getBattleCards("B", Data.CARD_MAX_LEVEL, var_89_0[1]), var_89_0[1]._atk), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4169 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
					B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD", Data.CARD_MAX_LEVEL, var_89_0[1]))
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4170 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(B.mergeTable({
					B.filterNotSameNameCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.magic), arg_89_2._card),
					arg_89_0._player:getBattleCardsByType("P", Data.CardType.trap)
				}), var_89_332._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4174 then
				local var_89_335 = arg_89_0._player._opponent:getBoardCards()

				if #var_89_335 > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_335), 1, arg_89_1._choiceBase, var_89_1)
				end
			elseif var_89_332._id == 4205 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4213 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_332._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4238 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByStar("GPH", var_89_0[1]:getStar()), var_89_332._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4262 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4263 then
				local var_89_336 = arg_89_0._player:filterCanChangeToHandCards(B.filterCeremonyMagicCards(arg_89_0._player:getBattleCards("G")))

				if #var_89_336 > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_336), 1, arg_89_1._choiceBase, var_89_1)
				end
			elseif var_89_332._id == 4288 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4302 then
				local var_89_337 = B.filterCanBindAlterMagicCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_332._refCards[1]), var_89_332._refCards[2]), var_89_0[1])

				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_337, 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4367 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterSyncCards(arg_89_0._player:getBoardCards(), false)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4413 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByNature("G", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4416 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("B", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4430 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterFirstCards(arg_89_0._player._opponent:getBattleCards("P", Data.CARD_MAX_LEVEL, var_89_0[1]), var_89_332._val[1] - 1), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4436 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("B", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4443 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()),
					B.sortCardsByBoardPos(arg_89_0._player:getBoardCards())
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4445 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					arg_89_0._player._opponent:getBattleCards("CSD"),
					arg_89_0._player:getBattleCards("CSD")
				}), 2, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4463 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterNotSameNameCards(B.filterXYZCards(arg_89_0._player:getBattleCardsByKeyword("R", var_89_332._refCards[1]), true), var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4464 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterCanBindMagicCards(B.filterEquipMagicCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_332._refCards[2])), var_89_0[1]), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4490 then
				local var_89_338 = arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoIdGroup("P", {
					var_89_332._refCards[3],
					var_89_332._refCards[4],
					var_89_332._refCards[5],
					var_89_332._refCards[6]
				}))

				if #var_89_338 > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_338, 1, arg_89_1._choiceBase, var_89_1)
				end
			elseif var_89_332._id == 4495 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4507 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("H", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4519 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:getBattleCardsByCategoryAndNature("G", var_89_332._refCards[3], var_89_332._refCards[2]), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4532 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4534 then
				local var_89_339

				if math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) == 1 then
					var_89_339 = B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_332._refCards[1])
				else
					var_89_339 = arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_332._refCards[1]))
				end

				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_339, 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4559 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsBy4559Cards(var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4644 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByStar("PH", var_89_332._val[1], Data.CARD_MAX_LEVEL, var_89_0[1]))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4645 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterXYZStarCards(B.filterXYZCards(arg_89_0._player:getBattleCards("R"), true), var_89_0[1]._info._star + 2)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4653 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(B.filterInTypeCards(arg_89_0._player:getBattleCardsByMaxQuality("G", Data.CardQuality.UR), Data.CardType.monster)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4655 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByCategoryAndNature("B", var_89_332._refCards[3], var_89_332._refCards[2], Data.CARD_MAX_LEVEL, var_89_0[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4665 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_332._refCards[2])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4674 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToBoardCards(B.filterInStarCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_332._refCards[2]), var_89_0[1]:getStar()))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4684 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInNatureCards(arg_89_0._player:getBattleCardsByStarGroup("P", {
					7,
					8
				}), var_89_332._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4723 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterXYZCards(arg_89_0._player:getBoardCards(), false)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4747 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCardsByStar("B", var_89_0[1]:getStar())), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4750 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBattleCardsByMinAtk("B", 2000), BattleData.PositiveType.shieldMagic)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4753 then
				if var_89_0[1]._info._category == var_89_332._refCards[1] then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.mergeTable({
						arg_89_0._player:getBattleCards("H", Data.CARD_MAX_LEVEL, arg_89_2._card),
						B.filterFirstCards(arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player._pileCards), 2)
					})), 1, arg_89_1._choiceBase, var_89_1)
				else
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_332._val[1]), var_89_332._refCards[1]))), 1, arg_89_1._choiceBase, var_89_1)
				end
			elseif var_89_332._id == 4771 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByKeyword("G", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4783 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterUniqueInfoIdCards(arg_89_0._player:getBattleCardsByKeyword("P", var_89_332._refCards[1], Data.CARD_MAX_LEVEL, var_89_0[1])))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 4816 then
				local var_89_340 = arg_89_0._player._opponent:getBattleCardsByType("G", Data.CardType.monster)

				if #var_89_340 > 0 then
					return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_340), 1, arg_89_1._choiceBase, var_89_1)
				end
			elseif var_89_332._id == 5049 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldExCards(arg_89_0._player._opponent:getBoardCards(), BattleData.PositiveType.shieldTrap)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5067 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5107 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5127 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.filterNoShieldCards(B.filterEffectCards(B.mergeTable({
					arg_89_0._player:getBattleCards("B", Data.CARD_MAX_LEVEL, var_89_0[1]),
					arg_89_0._player._opponent:getBoardCards()
				})), BattleData.PositiveType.shieldTrap), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5191 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCardsByKeyword("P", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5156 or var_89_332._id == 5193 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBattleCards("BCSD"), BattleData.PositiveType.shieldTrap)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5237 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5363 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterInNatureCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByStar("P", var_89_0[1]:getStar()), var_89_332._refCards[3]), var_89_332._refCards[var_89_0[1]._info._nature == var_89_332._refCards[1] and 2 or 1]))), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5382 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBoardCards(), BattleData.PositiveType.shieldTrap)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5403 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterXYZCards(arg_89_0._player:getBattleCardsByType("G", Data.CardType.monster), true), true, true), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5410 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 5443 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCardsByType("SD", Data.CardType.magic), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6274 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.mergeTable({
					B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("G", var_89_332._val[1]), var_89_332._refCards[1]),
					B.filterInCategoryCards(arg_89_0._player._opponent:getBattleCardsByMaxStar("G", var_89_332._val[1]), var_89_332._refCards[1])
				})), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6338 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("G", var_89_332._val[1]), var_89_332._refCards[3])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6436 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6437 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterNoShieldCards(arg_89_0._player._opponent:getBoardCards(), BattleData.PositiveType.shieldMonster)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6440 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("CSD"), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6451 or var_89_332._id == 6452 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByNature("H", var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6454 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMaxStar("P", var_89_332._val[1]), var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6465 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterNotEqualInfoIdCards(B.filterNotEqualInfoIdCards(arg_89_0._player:getBattleCardsByCategory("G", var_89_332._refCards[1]), var_89_332._refCards[2]), var_89_332._refCards[3])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6476 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterSyncCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByStar("R", arg_89_2._card:getStar() + var_89_0[1]:getStar()), var_89_332._refCards[1]), true)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6509 or var_89_332._id == 6510 or var_89_332._id == 6511 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(arg_89_0._player:getBattleCardsByNature("H", var_89_332._refCards[1]), nil, nil, nil, true), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6549 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterDefPostureCards(arg_89_0._player._opponent:getBoardCards(), false)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6579 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					B.sortCardsByBoardPos(arg_89_0._player._opponent:getBattleCards("BCSD")),
					B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD", Data.CARD_MAX_LEVEL, var_89_0[1]))
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6598 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:getBattleCardsByCategory("H", var_89_332._refCards[1], Data.CARD_MAX_LEVEL, arg_89_2._card), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6631 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(B.filterInNatureCards(arg_89_0._player._opponent:getBattleCardsByMaxStar("B", var_89_332._val[1]), var_89_332._refCards[3])), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6673 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToHandCards(arg_89_0._player:getBattleCardsByInfoIdGroup("P", var_89_332._refCards)), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6675 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCardsByType("SD", Data.CardType.magic), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6707 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6810 then
				local var_89_341

				if arg_89_1._choiceBase % BattleData.ChoiceId.stage_size_1 == 1 then
					var_89_341 = arg_89_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_332._refCards[1]), true, true)
				else
					var_89_341 = arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByTypeGroup("P", {
						Data.CardType.magic,
						Data.CardType.trap
					}), var_89_332._refCards[1]))
				end

				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(var_89_341), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6894 then
				local var_89_342 = arg_89_0._player:getBattleCards("H")

				var_89_342[#var_89_342 + 1] = var_89_0[1]

				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_342, 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6923 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.mergeTable({
					B.sortCardsByBoardPos(arg_89_0._player._opponent:getBoardCards()),
					B.sortCardsByBoardPos(arg_89_0._player:getBoardCards())
				}), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6934 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBattleCards("CSD"), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 6946 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, B.sortCardsByBoardPos(arg_89_0._player:getBattleCards("BCSD")), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 7192 then
				local var_89_343 = arg_89_1._choiceBase and math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) % BattleData.ChoiceId.stage_size_3 or 0
				local var_89_344 = arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster)
				local var_89_345

				if var_89_343 == 1 then
					var_89_345 = B.sortCardsByBoardPos(B.filterInCategoryCards(var_89_344, var_89_332._refCards[1]))
				else
					var_89_345 = B.sortCardsByBoardPos(arg_89_0._player:filterCanChangeToHandCards(B.filterLessThanStarCards(B.filterInKeywordCards(var_89_344, Data._skillInfo[7198]._refCards[1]), Data._skillInfo[7198]._val[1])))
				end

				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_345, 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 7235 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player._opponent:getBoardCards(), 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 8018 then
				local var_89_346 = arg_89_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_89_0._player:getBattleCardsByType("P", Data.CardType.monster), var_89_332._refCards[1]))

				var_89_346[#var_89_346 + 1] = var_89_0[1]

				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_346, 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 8019 then
				local var_89_347 = arg_89_0._player._opponent:getBattleCardsByType("G", Data.CardType.monster)

				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, var_89_347, 1, arg_89_1._choiceBase, var_89_1)
			elseif var_89_332._id == 8046 then
				return arg_89_0:showChoiceGrave(arg_89_2, arg_89_3, arg_89_0._player:filterCanChangeToBoardCards(B.filterInCategoryCards(arg_89_0._player:getBattleCardsByMinStar("G", var_89_332._val[1]), var_89_332._refCards[1])), 1, arg_89_1._choiceBase, var_89_1)
			end
		else
			for iter_89_38 = #var_89_0, 1, -1 do
				var_89_1 = var_89_1 * BattleData.UseCardId.id_group + var_89_0[iter_89_38]._id
			end
		end
	else
		if arg_89_2._card:hasSkills({
			3034,
			3035,
			3073,
			3127,
			3247,
			3248,
			3331,
			3344,
			3365,
			3406,
			3428,
			3473,
			3474,
			3476,
			3480,
			3484,
			3540,
			3573,
			3594,
			3707,
			3726,
			3735,
			3741,
			3768,
			3774,
			3775,
			3901,
			3912,
			3935,
			3937,
			3943,
			4117,
			4169,
			4170,
			4174,
			4205,
			4213,
			4238,
			4262,
			4263,
			4288,
			4302,
			4367,
			4413,
			4416,
			4430,
			4436,
			4443,
			4463,
			4464,
			4490,
			4495,
			4507,
			4519,
			4532,
			4534,
			4559,
			4644,
			4645,
			4653,
			4655,
			4665,
			4674,
			4684,
			4723,
			4747,
			4750,
			4753,
			4771,
			4783,
			4816,
			5049,
			5067,
			5104,
			5107,
			5127,
			5156,
			5191,
			5193,
			5237,
			5363,
			5382,
			5403,
			5410,
			5443,
			6274,
			6338,
			6436,
			6437,
			6440,
			6451,
			6452,
			6454,
			6465,
			6476,
			6509,
			6510,
			6511,
			6549,
			6579,
			6598,
			6631,
			6673,
			6675,
			6707,
			6810,
			6894,
			6923,
			6934,
			6946,
			7192,
			7235,
			8018,
			8019,
			8046
		}) or arg_89_2._card:isSkillAtIndex(3320, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_1._choiceBase == 2 and arg_89_2._card:hasSkills({
			3538
		}) or arg_89_2._card._status == BattleData.CardStatus.board and arg_89_2._card:hasSkills({
			3555
		}) or arg_89_2._card._status == BattleData.CardStatus.board and arg_89_2._card:hasSkills({
			3835
		}) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkills({
			4100
		}) or arg_89_2._card._status == BattleData.CardStatus.grave and arg_89_2._card:hasSkills({
			4157
		}) or arg_89_2._card._status == BattleData.CardStatus.field and arg_89_2._card:hasSkills({
			4411
		}) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkills({
			4431
		}) or arg_89_2._card:isSkillAtIndex(4465, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4798, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4486, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4529, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4572, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:hasSkills({
			4589,
			4594,
			4628
		}) or arg_89_2._card:isSkillAtIndex(4596, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4631, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4633, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4678, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4728, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13576, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4804, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4827, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4840, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4941, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4942, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4944, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4983, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:hasSkillFast(4984) or arg_89_2._card:isSkillAtIndex(4991, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(4993, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5566, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5571, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5572, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5597, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5603, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5605, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5614, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5617, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_1._choiceBase % BattleData.ChoiceId.stage_size_1 == 1 and arg_89_2._card:hasSkills({
			5118
		}) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5232) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5332) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5343) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5445) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5461) or arg_89_2._card:isSkillAtIndex(5440, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5450, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(5463, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5472) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5476) or arg_89_2._card:isSkillAtIndex(5502, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5508) or arg_89_2._card:isSkillAtIndex(5539, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5543) or arg_89_2._card:isSkillAtIndex(5561, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5622) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(5624) or arg_89_2._card:isSkillAtIndex(5646, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(3714, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(3737, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(3950, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(3957, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(3974, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkills({
			6265
		}) or arg_89_2._card._status == BattleData.CardStatus.board and arg_89_2._card:hasSkills({
			6286
		}) or arg_89_2._card:isSkillAtIndex(6365, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6396, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6507, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.grave and arg_89_2._card:hasSkills({
			6616
		}) or arg_89_2._card:isSkillAtIndex(6618, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6619, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6679, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6732, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6735, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6746, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6772, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6795, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6843, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6841, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6848, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6921, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6964, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6978, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(6982, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2111, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2112, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2117, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2135, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2155, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2196, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2203, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2209, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2212, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2279, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2320, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2341, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2359, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2389, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2392, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2400, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2409, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2429, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2430, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2434, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2441, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2449, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2450, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2486, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2487, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2534, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2562, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2578, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2585, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2586, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2587, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2588, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2598, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2599, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2602, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2615, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2739, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2750, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2772, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2774, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2776, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2785, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2787, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2789, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2806, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2811, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2813, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2838, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2867, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2886, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2915, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2928, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2942, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2951, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2959, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2963, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2969, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(2986, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9009, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9034, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9051, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9052, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9072, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9092, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9124, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9168, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9189, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9198, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9204, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9213, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9214, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9218, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9220, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9230, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9258, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9260, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9269, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9282, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9305, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9306, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9314, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9320, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9373, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9375, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9378, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9392, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9382, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9396, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9480, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9481, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9485, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9497, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9518, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9523, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9556, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9563, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9593, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9600, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9614, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9615, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9638, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9712, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9721, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9733, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9739, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9785, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9786, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9815, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9841, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9851, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9867, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9916, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9917, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9918, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9934, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9956, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9965, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9983, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9984, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(9960, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7234, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7244, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7309, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7310, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7328, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7336, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7337, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7338, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7365, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7374, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7380, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7404, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7408, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7429, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7433, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7454, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7534, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7551, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7566, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(7574) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(7578) or arg_89_2._card:isSkillAtIndex(7582, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7635, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7640, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7669, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7686, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7687, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7705, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7706, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7722, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7733, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14735, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7742, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7772, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.hand and arg_89_2._card:hasSkillFast(7774) or arg_89_2._card:isSkillAtIndex(7792, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7794, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7818, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7819, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(7828, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card._status == BattleData.CardStatus.show and arg_89_2._card:hasSkillFast(8056) or arg_89_2._card:isSkillAtIndex(8077, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8082, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8083, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8084, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8094, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8145, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8111, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8123, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8124, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8126, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(8131, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13002, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13039, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13054, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13068, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13072, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13155, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13156, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13157, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13165, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13168, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13185, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13218, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13220, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13221, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13296, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13318, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13321, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13330, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13332, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13365, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13367, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13373, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13380, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13398, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13401, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13405, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13408, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13411, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13430, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13432, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13452, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13468, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13538, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13552, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13553, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13572, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13602, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13607, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13618, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13626, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13703, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13710, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13764, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13766, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13767, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13792, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13793, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13847, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13959, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(13995, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14020, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14047, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14163, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14176, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14185, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14337, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14411, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14441, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14474, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14534, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14561, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14570, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14579, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14588, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(14598, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:isSkillAtIndex(14604, arg_89_1._choiceBase / BattleData.ChoiceId.stage_3) or arg_89_2._card:hasSkillFast(14618) then
			var_89_1 = arg_89_1._choiceParam
		end

		for iter_89_39 = #var_89_0, 1, -1 do
			var_89_1 = var_89_1 * BattleData.UseCardId.id_group + var_89_0[iter_89_39]._id
		end
	end

	if arg_89_2._card._status == BattleData.CardStatus.rare and arg_89_2._card:isSkillAtIndex(3851, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_89_0:showChoicePos(arg_89_2, arg_89_3, nil, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase, {
			arg_89_2._card
		}, B.filterBoardCards(arg_89_0._player._boardCards, var_89_0), BattlePosDialog.Mode.sync)
	elseif arg_89_2._card._status == BattleData.CardStatus.rare and arg_89_2._card:isSkillAtIndex(6753, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_89_0:showChoicePos(arg_89_2, arg_89_3, nil, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase, {
			arg_89_2._card
		}, B.filterBoardCards(arg_89_0._player._boardCards, var_89_0), BattlePosDialog.Mode.xyz)
	elseif arg_89_2._card._status == BattleData.CardStatus.rare and (arg_89_2._card:isSkillAtIndex(9298, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_89_2._card:isSkillAtIndex(20096, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3))) then
		return arg_89_0:showChoicePos(arg_89_2, arg_89_3, nil, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase, {
			arg_89_2._card
		}, B.filterBoardCards(arg_89_0._player._boardCards, var_89_0), BattlePosDialog.Mode.link)
	elseif arg_89_2._card:isSkillAtIndex(9280, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_89_0:showChoicePos(arg_89_2, arg_89_3, nil, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase, {
			arg_89_0._player:getCardById(var_89_1)
		}, B.filterBoardCards(arg_89_0._player._boardCards, var_89_0), 9280)
	end

	if #var_89_0 == 1 and arg_89_2._card:hasSkills({
		3084,
		4022,
		4053,
		4088,
		4094,
		4111,
		5037
	}) then
		local var_89_348 = var_89_0[1]
		local var_89_349, var_89_350 = var_89_348:hasChoiceSkill()

		if var_89_349 and B.isSkillChoiceSkill(var_89_350) and not B.skillHasMode(var_89_350, Data.SkillMode.initiative_bcs) and not B.skillHasMode(var_89_350, Data.SkillMode.initiative_grave) and not B.skillHasMode(var_89_350, Data.SkillMode.initiative_hand) and not B.skillHasMode(var_89_350, Data.SkillMode.initiative_rare) and not B.skillHasMode(var_89_350, Data.SkillMode.initiative_leave) then
			if var_89_348:hasSkills({
				3098,
				3119,
				3491,
				3592,
				3651,
				3825,
				3865,
				2383
			}) then
				return arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
					_card = arg_89_2._card,
					_target = arg_89_3 ~= nil and arg_89_3._card or nil,
					_choice = var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase
				})
			else
				return arg_89_0:showChoiceSkill(arg_89_2, arg_89_3, var_89_350, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
			end
		end
	end

	if arg_89_2._card:isSkillAtIndex(7655, math.floor(arg_89_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_89_0:showChoiceSkill(arg_89_2, arg_89_3, skill, var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase)
	end

	arg_89_0:sendEvent(var_0_0.EventType.send_use_card, {
		_card = arg_89_2._card,
		_target = arg_89_3 ~= nil and arg_89_3._card or nil,
		_choice = var_89_1 * BattleData.ChoiceId.stage_2 + arg_89_1._choiceBase
	})
end

function var_0_0.cancelChoiceGrave(arg_90_0, arg_90_1, arg_90_2, arg_90_3)
	arg_90_0._battleUi._choiceGraveDialog = nil
	if arg_90_2 and arg_90_2._card then
		arg_90_2._card._telStage1Id = nil
		arg_90_2._card._sangen20468Stage1Id = nil
		arg_90_2._card._mc20551Stage1Id = nil
		arg_90_2._card._vl14709Stage1Id = nil
		arg_90_2._card._vlpt14723TargetId = nil
		arg_90_2._card._ftMiraj20635Stage1Id = nil
		arg_90_2._card._maliss20725Stage1Id = nil
		arg_90_2._card._maliss20735Stage1Id = nil
		arg_90_2._card._maliss20736Stage1Id = nil
		arg_90_2._card._paleo20794Stage1Id = nil
		arg_90_2._card._paleo20818Stage1Id = nil
		arg_90_2._card._paleo20833Stage1Id = nil
		arg_90_2._card._paleo20835Stage1Id = nil
		arg_90_2._card._es20913PickedIds = nil
		arg_90_2._card._es20914Stage1Id = nil
	end

	if arg_90_2._card._status == BattleData.CardStatus.hand then
		arg_90_0:playAction(arg_90_2, var_0_0.Action.replace_hand_card, 0, 1)
	end

	if arg_90_0._battleUi then
		arg_90_0._battleUi._isAddingBoardCard = false
		arg_90_0:updateCardsActive()
		arg_90_0:updateBoardCardsInitialSkills(true)
		arg_90_0._battleUi:updateRoundButton()
	end
end

function var_0_0.checkChoiceGrave(arg_91_0, arg_91_1, arg_91_2, arg_91_3, arg_91_4)
	local var_91_0 = arg_91_1:getSelectedCount()

	if arg_91_1._mode == BattleListDialog.Mode.merge then
		local selCards = arg_91_1:getSelectedCards()
		local rareCard = arg_91_1._choiceParam or (arg_91_2 and arg_91_2._card)
		local rareInfo = (rareCard and rareCard._info) or (rareCard and rareCard._infoId and (Data._rareInfo[rareCard._infoId] or Data.getInfo(rareCard._infoId)))
		local reqCount = (rareInfo and rareInfo._joinComponent and #rareInfo._joinComponent) or arg_91_4 or 2
		if #selCards ~= reqCount then
			return false
		end
		if arg_91_2 and arg_91_2._card and arg_91_2._card._owner then
			return arg_91_2._card._owner:isValidMergeComponents(rareCard, selCards, nil, false)
		end
		return true
	end

	if arg_91_1._mode == BattleListDialog.Mode.ceremony then
		local selCards = arg_91_1:getSelectedCards()
		local ceremonyCard = arg_91_1._choiceParam or (arg_91_2 and arg_91_2._card)
		if arg_91_2 and arg_91_2._card and (arg_91_2._card:isInfoId(21138) or arg_91_2._card:hasSkillFast(14644)) then
			local player = arg_91_2._card._owner
			if player and #player:getBattleCardsByInfoId("B", 12320) > 0 then
				return true
			end
			local totalStars = 0
			for _, sc in ipairs(selCards) do totalStars = totalStars + sc:getStar() end
			return totalStars >= 10
		end
		if ceremonyCard and arg_91_2 and arg_91_2._card and arg_91_2._card._owner then
			return arg_91_2._card._owner:isValidCeremonyComponents(ceremonyCard, selCards)
		end
		return #selCards > 0
	end

	if arg_91_1 and arg_91_1._mode ~= nil and BattleListDialog and BattleListDialog.Mode and BattleListDialog.Mode.sync ~= nil and arg_91_1._mode == BattleListDialog.Mode.sync then
		local selCards = arg_91_1:getSelectedCards()
		local syncCard = arg_91_1._choiceParam
		local triggerCard = arg_91_2 and arg_91_2._card
		local owner = (triggerCard and triggerCard._owner) or (syncCard and syncCard._owner) or arg_91_0._player
		if not syncCard or not owner then
			return false
		end
		if arg_91_1._choiceBase ~= nil and triggerCard then
			local sIdx = math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)
			if triggerCard:isSkillAtIndex(2611, sIdx) then
				if #selCards ~= 2 or (selCards[1] ~= triggerCard and selCards[2] ~= triggerCard) then
					return false
				end
				return owner:isValidSyncComponents(syncCard, selCards, true, false, triggerCard)
			elseif triggerCard:hasSkills({
				2437,
				2560,
				2781,
				3940,
				6349,
				9453,
				9462
			}) then
				return owner:isValidSyncComponents(syncCard, selCards, true, false, triggerCard)
			end
		end
		return owner:isValidSyncComponents(syncCard, selCards, true, false, nil)
	end

	-- Labrynth and Custom card skills target validation
	local dbCard = (arg_91_2 and (arg_91_2._card or arg_91_2)) or (arg_91_1 and (arg_91_1._card or (arg_91_1._choiceCard and (arg_91_1._choiceCard._card or arg_91_1._choiceCard)) or (arg_91_1._choiceParam and (arg_91_1._choiceParam._card or arg_91_1._choiceParam))))
	local cInfoId = dbCard and (dbCard._infoId or (dbCard._info and dbCard._info._id))
	local sBasePre = arg_91_1 and arg_91_1._choiceBase and math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3) or nil
	local isRareLinkChoice = arg_91_2 and arg_91_2._card and arg_91_2._card._status == BattleData.CardStatus.rare and sBasePre and (arg_91_2._card:isSkillAtIndex(9298, sBasePre) or arg_91_2._card:isSkillAtIndex(20096, sBasePre))
	local hasCustomSkill = false
	if not isRareLinkChoice and dbCard and dbCard._skills then
		for _, sk in ipairs(dbCard._skills) do
			if sk and sk._id and sk._id >= 20000 then hasCustomSkill = true; break end
		end
	end
	if (dbCard and sBasePre and dbCard:isSkillAtIndex(20270, sBasePre)) or (arg_91_1 and arg_91_1._choiceParam == "dsl_qua_gy") then
		return var_91_0 == 2
	end
	if arg_91_1 and arg_91_1._choiceParam == "dsl_uzui_discard" then
		return var_91_0 >= 1 and var_91_0 <= (arg_91_4 or 2)
	elseif arg_91_1 and arg_91_1._choiceParam == "dsl_uzui_spells" then
		return var_91_0 == (arg_91_4 or 1)
	elseif arg_91_1 and arg_91_1._choiceParam == "mai_harpie_banish5" then
		return var_91_0 == 5
	elseif arg_91_1 and arg_91_1._choiceParam == "mai_harpie_spell" then
		return var_91_0 == 1
	elseif arg_91_1 and (arg_91_1._choiceParam == "mai_harpie_sp2" or arg_91_1._choiceParam == "op_20373_gy" or arg_91_1._choiceParam == "sangen_20475_gy" or arg_91_1._choiceParam == "tenpai_20495_oppogy" or arg_91_1._choiceParam == "tenpai_20499_oppo" or arg_91_1._choiceParam == "tn_20509_st" or arg_91_1._choiceParam == "mc_20544_oppo" or arg_91_1._choiceParam == "ft_miraj_20637_gy" or arg_91_1._choiceParam == "flo_40731_oppo" or arg_91_1._choiceParam == "ft_selene_20767_gl" or arg_91_1._choiceParam == "maliss_promax_20771_gy" or arg_91_1._choiceParam == "mtk_20854_oppo_st" or arg_91_1._choiceParam == "es_40854_20939_oppo" or arg_91_1._choiceParam == "es_40854_20940_deck") then
		return var_91_0 >= 1 and var_91_0 <= (arg_91_4 or 2)
	elseif arg_91_1 and arg_91_1._choiceParam == "flo_40731_self" then
		return var_91_0 == 2
	elseif arg_91_1 and arg_91_1._choiceParam == "liqi_20675_deck" then
		return B and B.isValidLauriel20675Selection and B.isValidLauriel20675Selection(arg_91_1:getSelectedCards(), arg_91_4 or 2)
	elseif arg_91_1 and (arg_91_1._choiceParam == "mc_20553_deck" or arg_91_1._choiceParam == "pvz_20588_oppo" or arg_91_1._choiceParam == "sao_20676_deck" or arg_91_1._choiceParam == "sao_20678_hand" or arg_91_1._choiceParam == "paleo_20832_deck" or arg_91_1._choiceParam == "ts_40845_20891_hand" or arg_91_1._choiceParam == "es_21216_20913_deck") then
		return var_91_0 == (arg_91_4 or 2)
	elseif arg_91_1 and arg_91_1._choiceParam == "ts_40845_20891_deck" then
		return var_91_0 == (arg_91_4 or 3)
	elseif arg_91_1 and (arg_91_1._choiceParam == "op_20629_ss" or arg_91_1._choiceParam == "maliss_whitebinder_20722_gy" or arg_91_1._choiceParam == "paleo_20821_deck" or arg_91_1._choiceParam == "ts_40848_20906_gy") then
		return var_91_0 >= 1 and var_91_0 <= (arg_91_4 or 3)
	elseif arg_91_1 and (arg_91_1._choiceParam == "paleo_20837_leave" or arg_91_1._choiceParam == "paleo_20841_leave" or arg_91_1._choiceParam == "es_40854_20946_gy") then
		return var_91_0 >= 1 and var_91_0 <= (arg_91_4 or 5)
	elseif arg_91_1 and arg_91_1._choiceParam == "ft_zeref_20455_sac" then
		return var_91_0 == 3
	elseif arg_91_1 and arg_91_1._choiceParam == "ft_mje_20686_gy" then
		return var_91_0 == 2
	elseif arg_91_1 and arg_91_1._choiceParam == "ft_mje_20761_tribute" then
		return B and B.isValidMje20761Selection and B.isValidMje20761Selection(arg_91_0._player, arg_91_2 and arg_91_2._card, arg_91_1:getSelectedCards()) or false
	elseif arg_91_1 and arg_91_1._choiceParam == "tn_20530_traps" then
		return var_91_0 == 2 and B and B.isValidLyNguyen20530Selection and B.isValidLyNguyen20530Selection(arg_91_1:getSelectedCards())
	elseif arg_91_1 and (arg_91_1._choiceParam == "tel_hand_summon" or arg_91_1._choiceParam == "es_21216_20913_discard" or arg_91_1._choiceParam == "es_21216_20914_board" or arg_91_1._choiceParam == "es_21216_20914_hand" or arg_91_1._choiceParam == "es_12476_20917_deck" or arg_91_1._choiceParam == "es_12476_20918_board" or arg_91_1._choiceParam == "tel_discard_hand" or arg_91_1._choiceParam == "tel_stage2" or arg_91_1._choiceParam == "ft_minerva_hand" or arg_91_1._choiceParam == "ft_minerva_yakuma" or arg_91_1._choiceParam == "shin_20317_discard" or arg_91_1._choiceParam == "shin_20319_banish_extra" or arg_91_1._choiceParam == "op_20321_gy" or arg_91_1._choiceParam == "op_20328_extra" or arg_91_1._choiceParam == "op_20329_banish" or arg_91_1._choiceParam == "op_20332_destroy" or arg_91_1._choiceParam == "op_20333_sabo" or arg_91_1._choiceParam == "op_20335_luffy" or arg_91_1._choiceParam == "op_20338_destroy" or arg_91_1._choiceParam == "op_20339_sac" or arg_91_1._choiceParam == "op_20341_destroy" or arg_91_1._choiceParam == "op_20342_sac" or arg_91_1._choiceParam == "op_20344_destroy" or arg_91_1._choiceParam == "op_20349_negate" or arg_91_1._choiceParam == "op_20371_discard" or arg_91_1._choiceParam == "db_20364_sac" or arg_91_1._choiceParam == "db_20365_sac" or arg_91_1._choiceParam == "db_20366_sac" or arg_91_1._choiceParam == "db_20367_sac" or arg_91_1._choiceParam == "ft_20421_board" or arg_91_1._choiceParam == "ft_20421_hand_gy" or arg_91_1._choiceParam == "ft_20422_spell" or arg_91_1._choiceParam == "ft_20423_ss" or arg_91_1._choiceParam == "ft_20424_sac" or arg_91_1._choiceParam == "ft_20424_deck" or arg_91_1._choiceParam == "ft_20425_gy" or arg_91_1._choiceParam == "ft_20426_t1" or arg_91_1._choiceParam == "ft_20426_t2" or arg_91_1._choiceParam == "ft_happy_20435" or arg_91_1._choiceParam == "ft_sorano_20436_oppo" or arg_91_1._choiceParam == "ft_sorano_20436_hand" or arg_91_1._choiceParam == "ft_sorano_20438" or arg_91_1._choiceParam == "ft_sorano_20439" or arg_91_1._choiceParam == "ft_virgo_20442" or arg_91_1._choiceParam == "ft_20445_sac" or arg_91_1._choiceParam == "ft_20445_destroy" or arg_91_1._choiceParam == "ft_irene_20458_sac" or arg_91_1._choiceParam == "sangen_20461_deck" or arg_91_1._choiceParam == "sangen_20463_gy" or arg_91_1._choiceParam == "sangen_20464_deck" or arg_91_1._choiceParam == "sangen_20465_hand" or arg_91_1._choiceParam == "sangen_20466_gy" or arg_91_1._choiceParam == "sangen_20468_search" or arg_91_1._choiceParam == "sangen_20468_discard" or arg_91_1._choiceParam == "sangen_20469_hand" or arg_91_1._choiceParam == "sangen_20470_oppo" or arg_91_1._choiceParam == "sangen_20473_gl" or arg_91_1._choiceParam == "sangen_20474_hand" or arg_91_1._choiceParam == "tenpai_20477_deck" or arg_91_1._choiceParam == "tenpai_20480_gl" or arg_91_1._choiceParam == "tenpai_20482_deck" or arg_91_1._choiceParam == "tenpai_20486_deck" or arg_91_1._choiceParam == "tenpai_20487_oppo" or arg_91_1._choiceParam == "tenpai_20489_gl" or arg_91_1._choiceParam == "tenpai_20490_oppogy" or arg_91_1._choiceParam == "tenpai_20491_oppo" or arg_91_1._choiceParam == "tenpai_20494_oppo" or arg_91_1._choiceParam == "tenpai_20498_deck" or arg_91_1._choiceParam == "tenpai_20498_oppo" or arg_91_1._choiceParam == "tn_20500_sac" or arg_91_1._choiceParam == "tn_20501_oppo" or arg_91_1._choiceParam == "tn_20502_gy" or arg_91_1._choiceParam == "tn_20508_hand" or arg_91_1._choiceParam == "tn_20512_hand" or arg_91_1._choiceParam == "tn_20513_board" or arg_91_1._choiceParam == "tn_20514_deck" or arg_91_1._choiceParam == "tn_20515_board" or arg_91_1._choiceParam == "tn_20524_trap" or arg_91_1._choiceParam == "tn_20529_banish" or arg_91_1._choiceParam == "ft_zeref_20541_oppo" or arg_91_1._choiceParam == "mc_20543_deck" or arg_91_1._choiceParam == "mc_20549_sac" or arg_91_1._choiceParam == "mc_20551_discard" or arg_91_1._choiceParam == "mc_20551_spell" or arg_91_1._choiceParam == "mc_20552_sac" or arg_91_1._choiceParam == "mc_20556_sac" or arg_91_1._choiceParam == "mc_20559_spell" or arg_91_1._choiceParam == "mc_20560_deck" or arg_91_1._choiceParam == "mc_20562_deck" or arg_91_1._choiceParam == "mc_20563_deck" or arg_91_1._choiceParam == "mc_20565_deck" or arg_91_1._choiceParam == "mc_20566_oppo" or arg_91_1._choiceParam == "lab_20216_self" or arg_91_1._choiceParam == "lab_20216_oppo" or arg_91_1._choiceParam == "pvz_20241_deck" or arg_91_1._choiceParam == "pvz_20571_oppo" or arg_91_1._choiceParam == "pvz_20578_oppo" or arg_91_1._choiceParam == "pvz_20579_sun" or arg_91_1._choiceParam == "pvz_20589_gy" or arg_91_1._choiceParam == "pvz_20598_deck" or arg_91_1._choiceParam == "pvz_20599_deck" or arg_91_1._choiceParam == "pvz_20603_board" or arg_91_1._choiceParam == "pvz_20611_oppo" or arg_91_1._choiceParam == "pvz_20614_oppo" or arg_91_1._choiceParam == "pvz_20619_deck" or arg_91_1._choiceParam == "ptbd_20620_deck" or arg_91_1._choiceParam == "pvz_20625_deck" or arg_91_1._choiceParam == "pvz_20626_oppo" or arg_91_1._choiceParam == "pvz_20627_hand" or arg_91_1._choiceParam == "pvz_20628_board" or arg_91_1._choiceParam == "ft_miras_20630_gy" or arg_91_1._choiceParam == "ft_miraj_20635_deck" or arg_91_1._choiceParam == "ft_miraj_20635_st" or arg_91_1._choiceParam == "ft_miraj_20636_oppo" or arg_91_1._choiceParam == "ft_acno_20639_oppo" or arg_91_1._choiceParam == "liqi_20642_deck" or arg_91_1._choiceParam == "ba_hikari_20640_deck" or arg_91_1._choiceParam == "ba_momoi_20646_deck" or arg_91_1._choiceParam == "ba_arona_20649_gy" or arg_91_1._choiceParam == "ba_arona_20650_deck" or arg_91_1._choiceParam == "ba_kanna_20654_deck" or arg_91_1._choiceParam == "tt8_20661_deck" or arg_91_1._choiceParam == "sao_20679_oppo" or arg_91_1._choiceParam == "sao_20680_gy" or arg_91_1._choiceParam == "sao_20681_hand" or arg_91_1._choiceParam == "maliss_dormouse_20708_deck" or arg_91_1._choiceParam == "maliss_whiterabbit_20711_deck" or arg_91_1._choiceParam == "maliss_chessycat_20714_hand" or arg_91_1._choiceParam == "maliss_marchhare_20717_hg" or arg_91_1._choiceParam == "maliss_marchhare_20718_leave" or arg_91_1._choiceParam == "maliss_redransom_20720_deck" or arg_91_1._choiceParam == "maliss_redransom_20721_deck" or arg_91_1._choiceParam == "maliss_whitebinder_20723_pg" or arg_91_1._choiceParam == "maliss_heartscrypter_20725_leave" or arg_91_1._choiceParam == "maliss_heartscrypter_20725_oppo" or arg_91_1._choiceParam == "maliss_promax_20730_deck" or arg_91_1._choiceParam == "maliss_underground_20732_hpg" or arg_91_1._choiceParam == "maliss_mirror_20735_oppo" or arg_91_1._choiceParam == "maliss_mirror_20735_hb" or arg_91_1._choiceParam == "maliss_mirror_20736_gy" or arg_91_1._choiceParam == "maliss_mirror_20736_deck" or arg_91_1._choiceParam == "maliss_mtp07_20737_deck" or arg_91_1._choiceParam == "maliss_gwc06_20739_gl" or arg_91_1._choiceParam == "maliss_tb11_20741_pr" or arg_91_1._choiceParam == "maliss_tb11promax_20743_r" or arg_91_1._choiceParam == "maliss_trap_gy_banish" or arg_91_1._choiceParam == "maliss_underground_20746_deck" or arg_91_1._choiceParam == "maliss_dormouse_20749_hand" or arg_91_1._choiceParam == "maliss_chessycat_20752_gy" or arg_91_1._choiceParam == "maliss_chessycat_20753_gy" or arg_91_1._choiceParam == "maliss_chessycat_20753_deck" or arg_91_1._choiceParam == "maliss_marchhare_20755_deck" or arg_91_1._choiceParam == "maliss_gwc06_20757_leave" or arg_91_1._choiceParam == "ft_mje_20682_oppo" or arg_91_1._choiceParam == "ft_mje_20683_oppo" or arg_91_1._choiceParam == "ft_natsu_20778_deck" or arg_91_1._choiceParam == "tn_40810_20779_oppo" or arg_91_1._choiceParam == "tn_40833_20780_deck" or arg_91_1._choiceParam == "tn_12460_20783_deck" or arg_91_1._choiceParam == "tn_12460_20784_hand" or arg_91_1._choiceParam == "tn_12461_20788_deck" or arg_91_1._choiceParam == "sao_yui_20695_deck" or arg_91_1._choiceParam == "sao_radiant_20706_oppo" or arg_91_1._choiceParam == "paleo_20790_oppo" or arg_91_1._choiceParam == "paleo_20794_field" or arg_91_1._choiceParam == "paleo_20794_hand" or arg_91_1._choiceParam == "paleo_20798_st" or arg_91_1._choiceParam == "paleo_20802_deck" or arg_91_1._choiceParam == "paleo_20806_leave" or arg_91_1._choiceParam == "paleo_20810_oppo" or arg_91_1._choiceParam == "paleo_20813_deck" or arg_91_1._choiceParam == "paleo_20816_oppo" or arg_91_1._choiceParam == "paleo_20818_st" or arg_91_1._choiceParam == "paleo_20818_deck" or arg_91_1._choiceParam == "paleo_20822_hand" or arg_91_1._choiceParam == "paleo_20833_oppo" or arg_91_1._choiceParam == "paleo_20833_deck" or arg_91_1._choiceParam == "paleo_20835_gy" or arg_91_1._choiceParam == "paleo_20835_hand" or arg_91_1._choiceParam == "paleo_20836_board" or arg_91_1._choiceParam == "mtk_20849_deck" or arg_91_1._choiceParam == "mtk_20850_oppo" or arg_91_1._choiceParam == "mtk_20851_mon" or arg_91_1._choiceParam == "ts_40845_20892_deck" or arg_91_1._choiceParam == "ts_40846_20898_deck" or arg_91_1._choiceParam == "ts_40847_20904_oppo" or arg_91_1._choiceParam == "ts_40848_20907_gy" or arg_91_1._choiceParam == "ts_40850_20919_board" or arg_91_1._choiceParam == "ts_40850_20920_board" or arg_91_1._choiceParam == "ts_40850_20922_oppo" or arg_91_1._choiceParam == "ts_40851_20924_gy" or arg_91_1._choiceParam == "ts_40851_20924_deck" or arg_91_1._choiceParam == "ts_40852_20927_gy" or arg_91_1._choiceParam == "ts_40852_20928_deck" or arg_91_1._choiceParam == "es_40853_20934_oppo" or arg_91_1._choiceParam == "es_40853_20935_deck") then
		return var_91_0 == 1
	elseif dbCard and dbCard:hasSkillFast(20336) and arg_91_1._choiceBase == 3 then
		return var_91_0 == 3
	end
	if (cInfoId and ((cInfoId >= 30598 and cInfoId <= 30605) or (cInfoId >= 21172 and cInfoId <= 21175) or (cInfoId >= 12371 and cInfoId <= 12383))) or hasCustomSkill then
		local reqCount = arg_91_4 or 1
		if reqCount > 1 then
			return var_91_0 > 0 and var_91_0 <= reqCount
		else
			return var_91_0 == 1
		end
	end
	if dbCard then
		local sBase = arg_91_1._choiceBase and math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)
		-- 1 card target skills
		if (sBase and (dbCard:isSkillAtIndex(20120, sBase) or dbCard:isSkillAtIndex(20195, sBase) or dbCard:isSkillAtIndex(20198, sBase) or dbCard:isSkillAtIndex(20200, sBase) or dbCard:isSkillAtIndex(20202, sBase) or dbCard:isSkillAtIndex(20206, sBase) or dbCard:isSkillAtIndex(20207, sBase) or dbCard:isSkillAtIndex(20208, sBase) or dbCard:isSkillAtIndex(20211, sBase) or dbCard:isSkillAtIndex(20215, sBase) or dbCard:isSkillAtIndex(20216, sBase) or dbCard:isSkillAtIndex(20217, sBase) or dbCard:isSkillAtIndex(20218, sBase) or dbCard:isSkillAtIndex(20223, sBase) or dbCard:isSkillAtIndex(20225, sBase) or dbCard:isSkillAtIndex(20255, sBase) or dbCard:isSkillAtIndex(20257, sBase) or dbCard:isSkillAtIndex(20258, sBase) or dbCard:isSkillAtIndex(20259, sBase) or dbCard:isSkillAtIndex(20260, sBase) or dbCard:isSkillAtIndex(20108, sBase)))
			or dbCard:hasSkillFast(20120) or dbCard:hasSkillFast(20195) or dbCard:hasSkillFast(20198) or dbCard:hasSkillFast(20200) or dbCard:hasSkillFast(20202) or dbCard:hasSkillFast(20206) or dbCard:hasSkillFast(20207) or dbCard:hasSkillFast(20208) or dbCard:hasSkillFast(20211) or dbCard:hasSkillFast(20215) or dbCard:hasSkillFast(20216) or dbCard:hasSkillFast(20217) or dbCard:hasSkillFast(20218) or dbCard:hasSkillFast(20223) or dbCard:hasSkillFast(20225) or dbCard:hasSkillFast(20255) or dbCard:hasSkillFast(20257) or dbCard:hasSkillFast(20258) or dbCard:hasSkillFast(20259) or dbCard:hasSkillFast(20260) or dbCard:hasSkillFast(20108) then
			return var_91_0 == 1
		end
		-- Up to 2 cards target skills
		if (sBase and (dbCard:isSkillAtIndex(20210, sBase) or dbCard:isSkillAtIndex(20212, sBase)))
			or dbCard:hasSkillFast(20210) or dbCard:hasSkillFast(20212) then
			return var_91_0 > 0 and var_91_0 <= (arg_91_4 or 2)
		end
		-- General fallback for custom cards 30598..30605, 21172..21173, 12371..12381
		if (cInfoId and ((cInfoId >= 30598 and cInfoId <= 30605) or (cInfoId >= 21172 and cInfoId <= 21175) or (cInfoId >= 12371 and cInfoId <= 12383))) then
			local reqCount = arg_91_4 or 1
			if reqCount > 1 then
				return var_91_0 > 0 and var_91_0 <= reqCount
			else
				return var_91_0 == 1
			end
		end
	end

	-- Dragon Ball checks
	if dbCard and arg_91_1._choiceBase then
		local sBase = math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)
		if sBase and sBase > 0 then
			if dbCard:isSkillAtIndex(20080, sBase) then
				return var_91_0 == 1
			end
			if dbCard:isSkillAtIndex(20081, sBase) then
				return var_91_0 > 0 and var_91_0 <= (arg_91_4 or 2)
			end
			if dbCard:isSkillAtIndex(20089, sBase) or (sBase == 1 and dbCard._infoId == 12360) then
				return var_91_0 == 1
			end
			if arg_91_2._card._status ~= BattleData.CardStatus.rare and dbCard:isSkillAtIndex(20091, sBase) then
				return var_91_0 == 1
			end
			if dbCard:isSkillAtIndex(20093, sBase) then
				return var_91_0 == 1
			end
			if dbCard:isSkillAtIndex(20109, sBase) then
				return var_91_0 > 0 and var_91_0 <= (arg_91_4 or 3)
			end
			if dbCard:isSkillAtIndex(20111, sBase) then
				return var_91_0 == 1
			end
			if dbCard:isSkillAtIndex(20113, sBase) or dbCard:isSkillAtIndex(20173, sBase) or dbCard:isSkillAtIndex(20182, sBase) or dbCard:isSkillAtIndex(20189, sBase) then
				return var_91_0 > 0 and var_91_0 <= (arg_91_4 or 2)
			end
			if dbCard:isSkillAtIndex(20212, sBase) then
				return var_91_0 == 2
			end
			if dbCard:isSkillAtIndex(20137, sBase) or dbCard:isSkillAtIndex(20140, sBase) or dbCard:isSkillAtIndex(20143, sBase) or dbCard:isSkillAtIndex(20144, sBase) or dbCard:isSkillAtIndex(20145, sBase) or dbCard:isSkillAtIndex(20146, sBase) or dbCard:isSkillAtIndex(20147, sBase) or dbCard:isSkillAtIndex(20148, sBase) or dbCard:isSkillAtIndex(20154, sBase) or dbCard:isSkillAtIndex(20155, sBase) or dbCard:isSkillAtIndex(20156, sBase) or dbCard:isSkillAtIndex(20158, sBase) or dbCard:isSkillAtIndex(20164, sBase) or dbCard:isSkillAtIndex(20170, sBase) or dbCard:isSkillAtIndex(20171, sBase) or dbCard:isSkillAtIndex(20175, sBase) or dbCard:isSkillAtIndex(20176, sBase) or dbCard:isSkillAtIndex(20183, sBase) or dbCard:isSkillAtIndex(20184, sBase) or dbCard:isSkillAtIndex(20190, sBase) or dbCard:isSkillAtIndex(20223, sBase) then
				return var_91_0 == 1
			end
		end
	end

	if arg_91_2._card:isSkillAtIndex(9489, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return false
	end

	if arg_91_2._card:isSkillAtIndex(9552, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return true
	end

	if arg_91_2._card:isSkillAtIndex(9944, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_91_1._alreadySatisfied then
		return true
	end

	local curSkillBase = arg_91_1._choiceBase and math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)
	if (arg_91_2._card._status ~= BattleData.CardStatus.rare) and (curSkillBase and (arg_91_2._card:isSkillAtIndex(14825, curSkillBase) or arg_91_2._card:isSkillAtIndex(14805, curSkillBase)) or (not curSkillBase and (arg_91_2._card:hasSkillFast(14805) or arg_91_2._card:isInfoId(12341)))) then
		return var_91_0 == 1
	end

	if (curSkillBase and arg_91_2._card:isSkillAtIndex(14716, curSkillBase)) or (not curSkillBase and (arg_91_2._card:hasSkillFast(14716) or arg_91_2._card:isInfoId(21140))) then
		return var_91_0 == 1
	end

	if (curSkillBase and arg_91_2._card:isSkillAtIndex(14823, curSkillBase)) or (not curSkillBase and (arg_91_2._card:hasSkillFast(14823) or arg_91_2._card:isInfoId(21150))) then
		return var_91_0 == 1
	end

	if (curSkillBase and arg_91_2._card:isSkillAtIndex(14793, curSkillBase)) or (not curSkillBase and (arg_91_2._card:hasSkillFast(14793) or arg_91_2._card:isInfoId(40747))) then
		return var_91_0 == 1
	end

	if arg_91_2._card._status == BattleData.CardStatus.board and ((curSkillBase and arg_91_2._card:isSkillAtIndex(14819, curSkillBase)) or (not curSkillBase and arg_91_2._card:hasSkillFast(14819))) then
		return var_91_0 == 1
	end

	if arg_91_2._card._status == BattleData.CardStatus.board and ((curSkillBase and arg_91_2._card:isSkillAtIndex(14824, curSkillBase)) or (not curSkillBase and arg_91_2._card:hasSkillFast(14824))) then
		return var_91_0 == 1
	end

	if arg_91_2._card:isSkillAtIndex(14701, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	end

	if arg_91_2._card:isSkillAtIndex(14764, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= (arg_91_4 or 3) and var_91_0 > 0
	end

	if arg_91_2._card:isSkillAtIndex(3994, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 > 0
	elseif arg_91_2._card:isSkillAtIndex(13275, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 > 0
	elseif arg_91_2._card:isSkillAtIndex(13276, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 > 0
	elseif arg_91_2._card:isSkillAtIndex(13719, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 > 0
	elseif arg_91_2._card:hasSkills({
		4095,
		4318,
		14625
	}) then
		return var_91_0 > 0
	elseif arg_91_2._card:hasSkills({
		3866,
		4350,
		4384,
		4390,
		4408,
		4424,
		4510,
		4558,
		4689,
		4701,
		4730,
		4853,
		4870,
		4939,
		4943,
		5204,
		5309,
		5400,
		6528,
		6684,
		2352,
		2354,
		2384,
		2404,
		2431,
		2878,
		9067,
		9142,
		7199,
		7305,
		8071
	}) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card:hasSkillFast(4425) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0 and #B.filterNormalCards(arg_91_1:getSelectedCards(), true) > 0
	elseif arg_91_2._card:isSkillAtIndex(4458, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		if var_91_0 == 1 then
			return true
		elseif var_91_0 == 2 then
			local var_91_1 = arg_91_1:getSelectedCards()

			return var_91_1[1]:isNotSameKeywordWith(var_91_1[2], Data._skillInfo[4458]._refCards)
		end

		return false
	elseif arg_91_2._card:hasSkillFast(4483) then
		if var_91_0 == 2 then
			local var_91_2 = arg_91_1:getSelectedCards()

			return var_91_2[1]._status ~= var_91_2[2]._status
		end

		return false
	elseif arg_91_2._card:hasSkillFast(5267) then
		if var_91_0 == 1 then
			return true
		elseif var_91_0 == 2 then
			local var_91_3 = arg_91_1:getSelectedCards()

			if var_91_3[1]:isSync() and var_91_3[2]:isAdjust() then
				return true
			elseif var_91_3[2]:isSync() and var_91_3[1]:isAdjust() then
				return true
			end
		end

		return false
	elseif arg_91_2._card:isSkillAtIndex(4797, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card:isSkillAtIndex(5283, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card:isSkillAtIndex(5285, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_91_4 == 2 then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkills({
		5324
	}) then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(5517) and arg_91_3 ~= nil then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_2._card:isSkillAtIndex(6468, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.board and arg_91_2._card:hasSkills({
		6497,
		6605
	}) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkills({
		5284,
		6833
	}) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(5393, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(5447, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(5517) and arg_91_4 == 2 then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(5570, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(5595) then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(5624) and arg_91_3 ~= nil then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(5641, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(5642) then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(5650, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(5651, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(5652) then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(5653, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(5656) then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(6860, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(6984, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7555, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_4 = arg_91_1:getSelectedCards()

		return #var_91_4 == 1 or #var_91_4 == 2 and not var_91_4[1]:isSameNameWith(var_91_4[2])
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7556, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_5 = arg_91_1:getSelectedCards()

		return #var_91_5 == 1 or #var_91_5 == 2 and not var_91_5[1]:isSameNameWith(var_91_5[2])
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(7644) then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7681, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7682, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7735, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7736, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkillFast(7737) then
		return var_91_0 <= arg_91_4 and var_91_0 >= 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7767, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7776, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(7822, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(2113, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(2142, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(2310, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(2807, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(2879, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(2929, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(2966, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9287, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9288, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9289, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9330, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9343, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9419, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9578, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9580, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9581, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9701, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9757, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9758, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9865, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(9886, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13009, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13094, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13103, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13106, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13138, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13149, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13178, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13182, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13301, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13311, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13370, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13371, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13444, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13596, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13599, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13614, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13619, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13635, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13661, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_6 = arg_91_1:getSelectedCards()

		return var_91_0 <= arg_91_4 and var_91_0 > 0 and var_91_6[1]:getStar() + (var_91_6[2] and var_91_6[2]:getStar() or 0) <= arg_91_2._card:getStar()
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13662, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_7 = arg_91_1:getSelectedCards()

		return var_91_0 <= arg_91_4 and var_91_0 > 0 and var_91_7[1]:getStar() + (var_91_7[2] and var_91_7[2]:getStar() or 0) <= arg_91_2._card:getStar()
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13701, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13702, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13733, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13815, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13838, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13868, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13870, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13886, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13917, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13925, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13926, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13933, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13962, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13994, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14001, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14010, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14015, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14018, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14097, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14098, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14125, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14143, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14154, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14158, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14174, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14201, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14202, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14224, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14251, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14260, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14261, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14302, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14308, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14412, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14418, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14452, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14489, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14528, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14591, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_1._choiceBase ~= nil and arg_91_1._choiceParam ~= nil and arg_91_2._card:isSkillAtIndex(2930, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_4 == 2 and arg_91_2._card:hasSkillFast(4445) then
		return var_91_0 <= arg_91_4 and var_91_0 > 0
	elseif arg_91_2._card:hasSkillFast(4722) then
		local var_91_8 = arg_91_1:getSelectedCards()

		return var_91_0 <= arg_91_4 and var_91_0 > 0 and #B.filterEffectCards(var_91_8) == 1
	elseif arg_91_4 == 2 and arg_91_2._card:hasSkillFast(6558) then
		if var_91_0 <= arg_91_4 and var_91_0 > 0 then
			local var_91_9 = arg_91_1:getSelectedCards()
			local var_91_10 = 0

			for iter_91_0 = 1, #var_91_9 do
				var_91_10 = var_91_10 + var_91_9[iter_91_0]:getStar()
			end

			return var_91_10 >= arg_91_2._card:getStar()
		end
	elseif arg_91_4 == 2 and arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkills({
		6853
	}) then
		local var_91_11 = arg_91_1:getSelectedCards()

		return #var_91_11 == 2 and not var_91_11[1]:isNature(var_91_11[2]._info._nature)
	elseif arg_91_4 == 2 and arg_91_2._card._status == BattleData.CardStatus.grave and arg_91_2._card:hasSkills({
		6871
	}) then
		local var_91_12 = arg_91_1:getSelectedCards()

		return #var_91_12 == 2 and not var_91_12[1]:isNature(var_91_12[2]._info._nature)
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13465, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_13 = arg_91_1:getSelectedCards()

		if #var_91_13 == 2 and var_91_13[1]:isSameNameWith(var_91_13[2]) then
			return false
		end

		return var_91_0 <= arg_91_4 and var_91_0 > 0
	end

	if (arg_91_2._card._status == BattleData.CardStatus.hand and (B.isSkillCeremony(arg_91_2._card._skills[1]._id) or arg_91_2._card._skills[1]._id == 14644)) or (arg_91_1._choiceBase ~= nil and (arg_91_2._card:isSkillAtIndex(7576, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(14644, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)))) then
		if var_91_0 == 0 then
			return false
		end

		local var_91_14 = arg_91_1:getSelectedCards()

		if arg_91_2._card:hasSkillFast(4741) and #B.filterInInfoIdGroupCards(var_91_14, Data._skillInfo[4741]._refCards) == 0 then
			return false
		end

		local var_91_15 = B.filterInStatusCards(var_91_14, BattleData.CardStatus.board)
		local var_91_16 = B.filterInStatusCards(var_91_14, BattleData.CardStatus.hand)
		local var_91_17 = B.filterInStatusCards(var_91_14, BattleData.CardStatus.grave)
		local var_91_18 = B.filterInStatusCards(var_91_14, BattleData.CardStatus.pile)

		if arg_91_2._card:hasSkillFast(4648) and (#var_91_14 ~= 2 or var_91_14[1]._status == var_91_14[2]._status or var_91_14[1]:isNature(var_91_14[2]._info._nature)) then
			return false
		end

		return arg_91_2._card._owner:isValidCeremonyComponents(arg_91_1._choiceParam, B.mergeTable({
			var_91_15,
			var_91_16,
			var_91_17,
			var_91_18
		}))
	elseif arg_91_2._card:isSkillAtIndex(3851, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_91_2._card._owner:isValidSyncComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, nil)
	elseif arg_91_2._card:hasSkills({
		2437,
		2560,
		2781,
		3940,
		6349,
		9453,
		9462
	}) then
		return arg_91_2._card._owner:isValidSyncComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, arg_91_2._card)
	elseif arg_91_2._card:isSkillAtIndex(2611, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_19 = arg_91_1:getSelectedCards()

		if #var_91_19 ~= 2 or var_91_19[1] ~= arg_91_2._card and var_91_19[2] ~= arg_91_2._card then
			return false
		end

		return arg_91_2._card._owner:isValidSyncComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, arg_91_2._card)
	elseif arg_91_2._card._status == BattleData.CardStatus.rare and arg_91_2._card:isSkillAtIndex(6753, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_91_2._card._owner:isValidXYZComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, nil)
	elseif arg_91_2._card._status == BattleData.CardStatus.rare and (arg_91_2._card:isSkillAtIndex(9298, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(20096, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3))) then
		return arg_91_2._card._owner:isValidLinkComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, nil)
	elseif arg_91_2._card._status == BattleData.CardStatus.leave and arg_91_2._card:isSkillAtIndex(9507, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_91_2._card._owner:isValidSyncComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, nil)
	elseif arg_91_2._card._status == BattleData.CardStatus.board and arg_91_2._card:isSkillAtIndex(9685, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_91_2._card._owner:isValidSyncComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, nil)
	elseif arg_91_2._card._status == BattleData.CardStatus.leave and arg_91_2._card:isSkillAtIndex(13007, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_91_2._card._owner:isValidSyncComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, nil)
	elseif arg_91_2._card._status == BattleData.CardStatus.grave and arg_91_2._card:isSkillAtIndex(7824, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_91_2._card._owner:isValidSyncComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), true, false, nil)
	elseif arg_91_2._card:isSkillAtIndex(9768, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_20 = arg_91_1:getSelectedCards()
		local var_91_21 = 0

		for iter_91_1 = 1, #var_91_20 do
			var_91_21 = var_91_21 + var_91_20[iter_91_1]:getStar()
		end

		return var_91_21 >= Data._skillInfo[9768]._val[1]
	elseif arg_91_2._card:isSkillAtIndex(9763, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_91_3 ~= nil then
		local var_91_22 = arg_91_1:getSelectedCards()
		local var_91_23 = 0

		for iter_91_2 = 1, #var_91_22 do
			var_91_23 = var_91_23 + var_91_22[iter_91_2]:getStar()
		end

		return var_91_23 >= arg_91_3._card:getStar()
	elseif arg_91_2._card:isSkillAtIndex(13147, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_24 = arg_91_1:getSelectedCards()
		local var_91_25 = 0

		for iter_91_3 = 1, #var_91_24 do
			var_91_25 = var_91_25 + var_91_24[iter_91_3]:getStar()
		end

		if var_91_25 < arg_91_2._card:getStar() then
			return false
		end

		if arg_91_2._card._owner:getEmptyBoardPos() == nil and #B.filterInStatusCards(var_91_24, BattleData.CardStatus.board) == 0 then
			return false
		end

		return true
	end

	if var_91_0 ~= arg_91_4 then
		return false
	end

	if arg_91_2._card:hasSkillFast(14618) and arg_91_2._card._status == BattleData.CardStatus.grave then
		if var_91_0 == 2 then
			local var_sel = arg_91_1:getSelectedCards()
			local var_c1, var_c2 = var_sel[1], var_sel[2]
			return (var_c1._owner == arg_91_0._player and var_c1._info and var_c1._info._category == 13 and var_c2._owner ~= arg_91_0._player)
				or (var_c2._owner == arg_91_0._player and var_c2._info and var_c2._info._category == 13 and var_c1._owner ~= arg_91_0._player)
		end
		return false
	end

	if arg_91_2._card:hasSkillFast(3493) and arg_91_2._card._status == BattleData.CardStatus.grave then
		local var_91_26 = arg_91_1:getSelectedCards()
		local var_91_27 = Data._skillInfo[3493]._refCards

		return var_91_26[1]:isNature(var_91_27[1]) and var_91_26[2]:isNature(var_91_27[2]) or var_91_26[1]:isNature(var_91_27[2]) and var_91_26[2]:isNature(var_91_27[1])
	elseif arg_91_2._card:hasSkills({
		2243
	}) then
		return arg_91_2._card._owner:isValidMergeComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), arg_91_2._card, false)
	elseif arg_91_2._card:hasSkillFast(2318) and arg_91_2._card._status == BattleData.CardStatus.board then
		return arg_91_2._card._owner:isValidMergeComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), nil, false)
	elseif arg_91_2._card:hasSkillFast(2982) and arg_91_2._card._status == BattleData.CardStatus.hand then
		return arg_91_2._card._owner:isValidMergeComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), arg_91_2._card, false)
	elseif arg_91_2._card:hasSkillFast(2985) and arg_91_2._card._status == BattleData.CardStatus.grave then
		return arg_91_2._card._owner:isValidMergeComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), arg_91_2._card, false)
	elseif arg_91_2._card:isSkillAtIndex(4978, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_28 = arg_91_1:getSelectedCards()

		if var_91_28[1]._owner ~= arg_91_2._card._owner and var_91_28[2]._owner ~= arg_91_2._card._owner then
			return false
		end

		return arg_91_2._card._owner:isValidMergeComponents(arg_91_1._choiceParam, var_91_28, nil, false)
	elseif arg_91_2._card:isSkillAtIndex(4980, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_91_2._card._owner:isValidMergeComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), arg_91_2._card._binds[1], false)
	elseif arg_91_2._card:isSkillAtIndex(13736, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return arg_91_2._card._owner:isValidMergeComponents(arg_91_1._choiceParam, arg_91_1:getSelectedCards(), arg_91_2._card, false)
	elseif arg_91_2._card:hasSkills({
		4048,
		4171,
		4186,
		4207,
		4290,
		4454,
		4497,
		4521,
		4735,
		4736,
		4740,
		4748,
		4836,
		7144,
		7373,
		7693
	}) or arg_91_2._card._status == BattleData.CardStatus.rare and not arg_91_2._card:isXYZ() and (arg_91_2._card:hasSkills({
		3874,
		3885,
		2375,
		14677,
		13850
	}) or arg_91_2._card._infoId == 40777 or arg_91_2._card._infoId == 40778) or arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_2._card:hasSkills({
		4305,
		4511,
		4514,
		4526,
		4530,
		4861,
		4957,
		4979,
		5244,
		5280,
		5298,
		7544,
		7579,
		7622,
		7631,
		20102,
		20104,
		7731,
		14733,
		14743,
		7753
	}) and (not arg_91_2._card:isSkillAtIndex(7733, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) and not arg_91_2._card:isSkillAtIndex(14735, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3))) or arg_91_2._card:isSkillAtIndex(3705, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(3850, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(2324, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(5430, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(5431, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(5452, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(5470, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(5485, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(5544, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(5549, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(7673, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(7674, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(7732, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(14734, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(7785, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(7831, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(9796, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(9868, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13119, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13259, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13264, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13292, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13348, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13718, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13850, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13920, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(13989, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(14390, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(14487, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(14519, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(14541, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(14555, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(14753, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(20102, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(20104, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card._infoId == 21169 or arg_91_2._card._infoId == 21170 then
		local var_91_29 = (arg_91_2._card:isSkillAtIndex(3705, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(3850, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) or arg_91_2._card:isSkillAtIndex(2324, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3))) and arg_91_2._card or nil

		local selCards = arg_91_1:getSelectedCards()
		local rareInfo = (arg_91_1._choiceParam and arg_91_1._choiceParam._info) or (arg_91_1._choiceParam and Data._rareInfo[arg_91_1._choiceParam._infoId]) or (arg_91_1._choiceParam and Data.getInfo(arg_91_1._choiceParam._infoId))
		local reqCount = (rareInfo and rareInfo._joinComponent and #rareInfo._joinComponent) or arg_91_4 or 2
		if #selCards ~= reqCount then
			return false
		end
		return arg_91_2._card._owner:isValidMergeComponents(arg_91_1._choiceParam, selCards, var_91_29, false)
	elseif arg_91_2._card:hasSkillFast(4112) and arg_91_2._card._status == BattleData.CardStatus.hand then
		local var_91_30 = arg_91_1:getSelectedCards()

		return var_91_30[1]._owner ~= var_91_30[2]._owner
	elseif arg_91_2._card:hasSkillFast(4124) then
		local var_91_31 = arg_91_1:getSelectedCards()
		local var_91_32 = 0

		for iter_91_4 = 1, #var_91_31 do
			if var_91_31[iter_91_4]:isInfoId(Data._skillInfo[4124]._refCards[1]) then
				var_91_32 = var_91_32 + 1
			end
		end

		return var_91_32 == 2
	elseif arg_91_2._card:hasSkillFast(4666) then
		return #B.filterSameOwnerCards(arg_91_1:getSelectedCards(), arg_91_2._card) == 1
	elseif arg_91_2._card:hasSkillFast(4872) and arg_91_1._choiceParam ~= nil then
		local var_91_33 = arg_91_1:getSelectedCards()

		return var_91_33[1]:isAdjust() ~= var_91_33[2]:isAdjust() and var_91_33[1]:getStar() + var_91_33[2]:getStar() == arg_91_0._player:getCardById(arg_91_1._choiceParam):getStar()
	elseif arg_91_2._card:hasSkillFast(4912) and arg_91_2._card._status == BattleData.CardStatus.hand then
		local var_91_34 = arg_91_1:getSelectedCards()

		return var_91_34[1]:getStar() ~= var_91_34[2]:getStar()
	elseif arg_91_2._card:hasSkillFast(7615) and arg_91_2._card._status == BattleData.CardStatus.hand then
		local var_91_35 = arg_91_1:getSelectedCards()

		return var_91_35[1]._owner ~= var_91_35[2]._owner
	elseif arg_91_2._card:hasSkillFast(7628) and arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_4 == 2 then
		local var_91_36 = arg_91_1:getSelectedCards()

		return not var_91_36[1]:isSameNameWith(var_91_36[2])
	elseif arg_91_2._card:hasSkillFast(7646) and arg_91_2._card._status == BattleData.CardStatus.hand and arg_91_4 == 2 then
		local var_91_37 = arg_91_1:getSelectedCards()

		return var_91_37[1]:isAdjust() ~= var_91_37[2]:isAdjust()
	elseif arg_91_2._card:hasSkills({
		5227,
		5353
	}) then
		local var_91_38 = arg_91_1:getSelectedCards()

		return var_91_38[1]:getStar() == var_91_38[2]:getStar()
	elseif arg_91_2._card:hasSkillFast(5288) and arg_91_2._card._status == BattleData.CardStatus.hand then
		local var_91_39 = arg_91_1:getSelectedCards()

		return var_91_39[1]._status ~= var_91_39[2]._status and not var_91_39[1]:isSameNameWith(var_91_39[2])
	elseif arg_91_2._card:hasSkillFast(5545) and arg_91_2._card._status == BattleData.CardStatus.hand then
		local var_91_40 = arg_91_1:getSelectedCards()
		local var_91_41 = Data._skillInfo[5545]

		return var_91_40[1]._type == Data.CardType.monster and var_91_40[1]:isKeyword(var_91_41._refCards[2]) and var_91_40[2]:isKeyword(var_91_41._refCards[1]) and not var_91_40[2]:isSameNameWith(arg_91_2._card) or var_91_40[2]._type == Data.CardType.monster and var_91_40[2]:isKeyword(var_91_41._refCards[2]) and var_91_40[1]:isKeyword(var_91_41._refCards[1]) and not var_91_40[1]:isSameNameWith(arg_91_2._card)
	elseif arg_91_2._card:hasSkills({
		6691,
		6692
	}) and arg_91_2._card._status == BattleData.CardStatus.hand then
		local var_91_42 = arg_91_1:getSelectedCards()

		return #B.filterInKeywordCards(var_91_42, Data._skillInfo[6691]._refCards[1]) > 0
	elseif arg_91_2._card:isSkillAtIndex(2116, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_43 = arg_91_1:getSelectedCards()

		return #B.filterInStatusCards(var_91_43, BattleData.CardStatus.field) == 1
	elseif arg_91_2._card:isSkillAtIndex(2141, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_44 = arg_91_1:getSelectedCards()

		return var_91_44[1]:isInfoId(Data._skillInfo[2141]._refCards[1]) and var_91_44[1]._owner == arg_91_2._card._owner or var_91_44[2]:isInfoId(Data._skillInfo[2141]._refCards[1]) and var_91_44[2]._owner == arg_91_2._card._owner
	elseif arg_91_2._card:isSkillAtIndex(2215, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_45 = arg_91_1:getSelectedCards()

		return var_91_45[1]._info._nature == var_91_45[2]._info._nature and var_91_45[1]._info._category == var_91_45[2]._info._category and var_91_45[1]:isAdjust() and not var_91_45[2]:isAdjust() or var_91_45[2]:isAdjust() and not var_91_45[1]:isAdjust()
	elseif arg_91_2._card:isSkillAtIndex(2244, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_46 = arg_91_1:getSelectedCards()

		return var_91_46[1]._infoId ~= var_91_46[2]._infoId
	elseif arg_91_2._card:isSkillAtIndex(2711, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_47 = arg_91_1:getSelectedCards()

		return var_91_47[1]._owner ~= var_91_47[2]._owner
	elseif arg_91_2._card:isSkillAtIndex(2745, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_48 = arg_91_1:getSelectedCards()

		return #B.filterUniqueInfoIdCards(var_91_48) == #var_91_48
	elseif arg_91_2._card:isSkillAtIndex(9071, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_49 = arg_91_1:getSelectedCards()

		return #B.filterUniqueInfoIdCards(var_91_49) == #var_91_49
	elseif arg_91_2._card:isSkillAtIndex(9187, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_50 = arg_91_1:getSelectedCards()

		return var_91_50[1]._owner ~= var_91_50[2]._owner
	elseif arg_91_2._card:isSkillAtIndex(9193, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		if arg_91_2._card._owner:getEmptyBoardPos() == nil then
			local var_91_51 = arg_91_1:getSelectedCards()

			return var_91_51[1]._status == BattleData.CardStatus.board or var_91_51[2]._status == BattleData.CardStatus.board
		else
			return true
		end
	elseif arg_91_2._card:isSkillAtIndex(9219, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_52 = arg_91_1:getSelectedCards()

		return var_91_52[1]:isMonsterRare() ~= var_91_52[2]:isMonsterRare()
	elseif arg_91_2._card:isSkillAtIndex(9409, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_53 = arg_91_1:getSelectedCards()

		return arg_91_0._player:getEmptyBoardPos() ~= nil or var_91_53[1]._status == BattleData.CardStatus.board or var_91_53[2]._status == BattleData.CardStatus.board
	elseif arg_91_2._card:isSkillAtIndex(9454, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_54 = arg_91_1:getSelectedCards()

		return var_91_54[1]:isMonsterRare() ~= var_91_54[2]:isMonsterRare()
	elseif arg_91_2._card:isSkillAtIndex(9480, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_91_1._choiceParam == nil then
		local var_91_55 = arg_91_1:getSelectedCards()

		return arg_91_0._player:getEmptyBoardPos() ~= nil or var_91_55[1]._status == BattleData.CardStatus.board
	elseif arg_91_2._card:isSkillAtIndex(9481, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_91_1._choiceParam == nil then
		local var_91_56 = arg_91_1:getSelectedCards()

		return arg_91_0._player:getEmptyBoardPos() ~= nil or var_91_56[1]._status == BattleData.CardStatus.board
	elseif arg_91_2._card:isSkillAtIndex(9501, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_57 = arg_91_1:getSelectedCards()

		return arg_91_0._player:getEmptyBoardPos() ~= nil or var_91_57[1]._status == BattleData.CardStatus.board or var_91_57[2]._status == BattleData.CardStatus.board
	elseif arg_91_2._card:isSkillAtIndex(9513, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return #B.filterUniqueInfoIdCards(arg_91_1:getSelectedCards()) == 3
	elseif arg_91_2._card:isSkillAtIndex(9515, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		return #B.filterUniqueInfoIdCards(arg_91_1:getSelectedCards()) == 3
	elseif arg_91_2._card:isSkillAtIndex(9520, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_58 = arg_91_1:getSelectedCards()

		return #var_91_58 == 2 and (arg_91_0._player:getEmptyBoardPos() ~= nil or var_91_58[1]._status == BattleData.CardStatus.board or var_91_58[2]._status == BattleData.CardStatus.board)
	elseif arg_91_2._card:isSkillAtIndex(9699, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_59 = arg_91_1:getSelectedCards()

		return var_91_59[1]:isSameNameWith(var_91_59[2])
	elseif arg_91_2._card:isSkillAtIndex(9716, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_60 = arg_91_1:getSelectedCards()

		return var_91_60[1]._owner ~= var_91_60[2]._owner
	elseif arg_91_2._card:isSkillAtIndex(9851, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_91_1._choiceParam == nil then
		local var_91_61 = arg_91_1:getSelectedCards()

		return arg_91_0._player:getEmptyBoardPos() ~= nil or var_91_61[1]._status == BattleData.CardStatus.board
	elseif arg_91_2._card:isSkillAtIndex(9852, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_62 = arg_91_1:getSelectedCards()

		return arg_91_0._player:getEmptyBoardPos() ~= nil or var_91_62[1]._status == BattleData.CardStatus.board
	elseif arg_91_2._card:isSkillAtIndex(9870, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_63 = arg_91_1:getSelectedCards()

		return var_91_63[1]._infoId ~= var_91_63[2]._infoId and (var_91_63[1]:isInfoId(Data._skillInfo[9870]._refCards[1]) or var_91_63[2]:isInfoId(Data._skillInfo[9870]._refCards[1]))
	elseif arg_91_2._card:isSkillAtIndex(9896, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) and arg_91_1._choiceParam == nil then
		local var_91_64 = arg_91_1:getSelectedCards()

		return arg_91_0._player:getEmptyBoardPos() ~= nil or var_91_64[1]._status == BattleData.CardStatus.board or var_91_64[2]._status == BattleData.CardStatus.board
	elseif arg_91_2._card:isSkillAtIndex(9944, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		if not arg_91_1._alreadySatisfied then
			local var_91_65 = arg_91_1:getSelectedCards()

			return var_91_65[1]:isNature(Data._skillInfo[9944]._refCards[1]) or var_91_65[1]:isNature(Data._skillInfo[9944]._refCards[2])
		end
	elseif arg_91_2._card:isSkillAtIndex(9945, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_66 = arg_91_1:getSelectedCards()

		return not var_91_66[1]:isSameNatureWith(var_91_66[2])
	elseif arg_91_2._card:isSkillAtIndex(9948, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_67 = arg_91_1:getSelectedCards()

		return not var_91_67[1]:isSameNatureWith(var_91_67[2])
	elseif arg_91_2._card:isSkillAtIndex(13283, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_68 = arg_91_1:getSelectedCards()

		return var_91_68[1]:isSameNameWith(var_91_68[2])
	elseif arg_91_2._card:isSkillAtIndex(13293, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_69 = arg_91_1:getSelectedCards()

		return var_91_69[1]._status ~= var_91_69[2]._status
	elseif arg_91_2._card:isSkillAtIndex(13338, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_70 = arg_91_1:getSelectedCards()

		return var_91_70[1]._info._category ~= var_91_70[2]._info._category
	elseif arg_91_2._card:isSkillAtIndex(13474, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_71 = arg_91_1:getSelectedCards()

		return var_91_71[1]._status == BattleData.CardStatus.grave and var_91_71[2]._status ~= BattleData.CardStatus.grave or var_91_71[1]._status ~= BattleData.CardStatus.grave and var_91_71[2]._status == BattleData.CardStatus.grave
	elseif arg_91_2._card:isSkillAtIndex(13503, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_72 = arg_91_1:getSelectedCards()

		return not var_91_72[1]:isNature(var_91_72[2]._info._nature)
	elseif arg_91_2._card:isSkillAtIndex(13545, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_73 = arg_91_1:getSelectedCards()

		return var_91_73[1]._status ~= var_91_73[2]._status
	elseif arg_91_2._card:isSkillAtIndex(13678, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_74 = arg_91_1:getSelectedCards()

		return var_91_74[1]:isKeyword(Data._skillInfo[13678]._refCards[1]) or var_91_74[2]._type == Data.CardType.rare or var_91_74[2]:isKeyword(Data._skillInfo[13678]._refCards[1]) or var_91_74[1]._type == Data.CardType.rare
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(13817, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_75 = arg_91_1:getSelectedCards()

		return var_91_75[1]._info._category ~= var_91_75[2]._info._category
	elseif arg_91_1._choiceBase ~= nil and arg_91_2._card:isSkillAtIndex(14021, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_76 = arg_91_1:getSelectedCards()

		if (not var_91_76[1]:isAdjust() or not var_91_76[1]:isSync() or not var_91_76[2]:isKeyword(Data._skillInfo[14021]._refCards[1])) and (not var_91_76[2]:isAdjust() or not var_91_76[2]:isSync() or not var_91_76[1]:isKeyword(Data._skillInfo[14021]._refCards[1])) then
			return false
		end

		if arg_91_2._card._owner:getEmptyBoardPos() == nil and var_91_76[1]._status ~= BattleData.CardStatus.board and var_91_76[2]._status ~= BattleData.CardStatus.board then
			return false
		end

		return true
	elseif arg_91_2._card:hasSkillFast(5608) and arg_91_2._card._status == BattleData.CardStatus.hand then
		local var_91_77 = arg_91_1:getSelectedCards()

		return not var_91_77[1]:isInfoId(var_91_77[2]._infoId) and not var_91_77[1]:isInfoId(var_91_77[3]._infoId) and not var_91_77[2]:isInfoId(var_91_77[3]._infoId)
	elseif arg_91_2._card:hasSkillFast(5634) and arg_91_2._card._status == BattleData.CardStatus.hand then
		local var_91_78 = arg_91_1:getSelectedCards()

		return not var_91_78[1]:isSameNameWith(var_91_78[2])
	elseif arg_91_2._card:isSkillAtIndex(7667, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_79 = arg_91_1:getSelectedCards()

		return var_91_79[1]:isSameNameWith(var_91_79[2])
	elseif arg_91_2._card:isSkillAtIndex(7708, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_80 = arg_91_1:getSelectedCards()

		return var_91_80[1]._type ~= var_91_80[2]._type and (var_91_80[1]:isMonsterRare() or var_91_80[2]:isMonsterRare())
	elseif arg_91_2._card:isSkillAtIndex(14134, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_81 = arg_91_1:getSelectedCards()

		return var_91_81[1]._type ~= var_91_81[2]._type
	elseif arg_91_2._card:isSkillAtIndex(14400, math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)) then
		local var_91_82 = arg_91_1:getSelectedCards()

		return var_91_82[1]:getStar() + var_91_82[2]:getStar() == arg_91_2._card:getStar()
	else
		if arg_91_4 and arg_91_4 > 1 then
			local isMax = false
			local curCard = arg_91_2 and arg_91_2._card
			local sBase = arg_91_1._choiceBase and math.floor(arg_91_1._choiceBase / BattleData.ChoiceId.stage_3)
			if curCard then
				if curCard:hasSkills({ 20081, 20109, 20113, 13838, 14785, 20173, 20182, 20189, 20226 }) or (sBase and (curCard:isSkillAtIndex(20081, sBase) or curCard:isSkillAtIndex(20109, sBase) or curCard:isSkillAtIndex(20113, sBase) or curCard:isSkillAtIndex(13838, sBase) or curCard:isSkillAtIndex(20173, sBase) or curCard:isSkillAtIndex(20182, sBase) or curCard:isSkillAtIndex(20189, sBase))) then
					isMax = true
				end
			end
			if isMax then
				return var_91_0 > 0 and var_91_0 <= arg_91_4
			else
				return var_91_0 == arg_91_4
			end
		end
		return true
	end
end

function var_0_0.showChoiceSacrifice(arg_92_0, arg_92_1, arg_92_2, arg_92_3, arg_92_4)
	local var_92_0 = arg_92_1._card
	local var_92_1 = math.max(0, var_92_0:getSacrificeCount() + (arg_92_4 or 0))

	if var_92_1 == 0 then
		if arg_92_1._card:hasSkills({
			3592,
			3651,
			3865,
			6724,
			2383
		}) or not arg_92_1._card:hasChoiceSkill() then
			return arg_92_0:showChoicePos(arg_92_1, arg_92_2, nil, arg_92_3, {
				arg_92_1._card
			}, arg_92_0._player._boardCards, BattlePosDialog.Mode.summon)
		else
			return arg_92_0:showChoiceSkill(arg_92_1, arg_92_2, nil, arg_92_3)
		end
	end

	local var_92_2 = arg_92_0:createChoiceMaskLayer(arg_92_1, arg_92_2, nil, arg_92_3)
	local var_92_3 = arg_92_3 == 4 and arg_92_0._player._opponent or arg_92_0._player
	local var_92_4

	if arg_92_3 == 4 then
		var_92_4 = B.sortCardsByBoardPos(B.filterCanSacrificeCards(var_92_3:getBoardCards(), var_92_0))
	elseif arg_92_3 % BattleData.ChoiceId.stage_size_1 == 7 then
		var_92_4 = B.sortCardsByBoardPos(B.filterCanSacrificeCards(var_92_3:getBoardCards(), var_92_0, true))
	elseif var_92_0:isInfoId(12440) or var_92_0._infoId == 12440 or var_92_0:hasSkillFast(20585) then
		var_92_4 = B.filterCanSacrificeCards(B.sortCardsByBoardPos(B.filterCanActionCards(var_92_3:getBoardCards())), var_92_0)
	elseif arg_92_0._player._mark14429 and (var_92_0._maxAtk == 2800 or var_92_0._maxAtk == 2400) and var_92_0._maxHp == 1000 then
		var_92_4 = B.filterCanSacrificeCards(B.mergeTable({
			B.sortCardsByBoardPos(var_92_3._opponent:getBoardCards()),
			B.sortCardsByBoardPos(B.filterCanActionCards(var_92_3:getBoardCards()))
		}), var_92_0)
	else
		var_92_4 = B.filterCanSacrificeCards(B.mergeTable({
			B.sortCardsByBoardPos(var_92_3._opponent:getBattleCardsByBuff("B", false, BattleData.NegativeType.canBeSacriByOppo)),
			B.sortCardsByBoardPos(B.filterCanActionCards(var_92_3:getBoardCards()))
		}), var_92_0)
	end

	local var_92_5 = ClientView.createTTF(string.format(Str(STR.SACRIFICE_TITLE), var_92_1), ClientView.FontSize.M1)

	var_92_5:runAction(lc.rep(lc.sequence(lc.scaleTo(1.5, 1.05), lc.scaleTo(1.5, 1))))
	lc.addChildToPos(var_92_2, var_92_5, cc.p(lc.w(var_92_2) / 2, 660))

	local var_92_6 = ClientView.createScale9ShaderButton("img_btn_1", function(arg_93_0)
		arg_92_0:onChoiceSacrifice(var_92_2)
	end, ClientView.CRECT_BUTTON, 150)

	var_92_6:setDisabledShader(ClientView.SHADER_DISABLE)
	var_92_6:addLabel(Str(STR.OK))
	var_92_6:setEnabled(var_92_1 == var_92_3:getCanSacrificeCount(var_92_4, var_92_0, nil, arg_92_4))
	lc.addChildToPos(var_92_2, var_92_6, cc.p(lc.cw(var_92_2), 100))

	arg_92_0._choiceBtns = {}

	local var_92_7 = false

	for iter_92_0 = 1, #var_92_4 do
		if var_92_4[iter_92_0]._owner ~= arg_92_0._player then
			local var_92_8 = true
		end
	end

	local var_92_9 = 40
	local var_92_10 = #var_92_4 * (ClientView.CARD_SIZE.width + var_92_9)
	local var_92_11 = math.min(1, ClientView.SCR_W / var_92_10)

	for iter_92_1 = 1, #var_92_4 do
		local var_92_12 = ClientView.createShaderButton(nil, function(arg_94_0)
			arg_94_0._cardSprite._bones:setVisible(not arg_94_0._cardSprite._bones:isVisible())

			local var_94_0 = {}

			for iter_94_0 = 1, #arg_92_0._choiceBtns do
				if arg_92_0._choiceBtns[iter_94_0]._cardSprite._bones:isVisible() then
					var_94_0[#var_94_0 + 1] = var_92_4[iter_94_0]
				end
			end

			var_92_6:setEnabled(var_92_3:getCanSacrificeCount(var_94_0, var_92_0, nil, arg_92_4) == var_92_1 and (not var_92_0:hasSkills({
				6018,
				7156
			}) or #B.filterInInfoIdCards(var_92_4, var_92_0._infoId) == 0 or #B.filterInInfoIdCards(var_94_0, var_92_0._infoId) > 0))
		end)

		var_92_12:setContentSize(ClientView.CARD_SIZE.width * var_92_11, ClientView.CARD_SIZE.height * var_92_11)
		lc.addChildToPos(var_92_2, var_92_12, cc.p(lc.cw(var_92_2) + (lc.w(var_92_12) + var_92_9) * (iter_92_1 - (#var_92_4 + 1) / 2), lc.ch(var_92_2)))

		local var_92_13 = CardSprite.create(var_92_4[iter_92_1], arg_92_0)

		var_92_13:initNormal()
		var_92_13:setRotation3D({
			z = 0,
			x = 0,
			y = 0
		})
		var_92_13._pCardArea:setScale(var_92_11)
		var_92_13:setCameraMask(1)
		lc.addChildToCenter(var_92_12, var_92_13)

		var_92_12._cardSprite = var_92_13

		var_92_13:removeInitiativeSkills()

		local var_92_14 = arg_92_0:efcDragonBones2("xuanzhong", "effect1", 2 * var_92_11, false)

		lc.addChildToCenter(var_92_13, var_92_14, -1)
		var_92_14:setVisible(var_92_6:isEnabled())

		var_92_13._bones = var_92_14

		local var_92_15 = var_92_3:getCanSacrificeCount({
			var_92_4[iter_92_1]
		}, var_92_0, nil, arg_92_4)

		if var_92_15 > 1 then
			local var_92_16 = ClientView.createBMFont(ClientView.BMFont.huali_32, "x" .. var_92_15)

			lc.addChildToPos(var_92_13, var_92_16, cc.p(lc.cw(var_92_13), -206 * var_92_11))
		end

		local var_92_17 = Str(var_92_4[iter_92_1]._owner == arg_92_0._player and STR.SELF or STR.OPPONENT) .. Str(STR.BATTLE_BOARD)
		local var_92_18 = ClientView.createBMFont(ClientView.BMFont.huali_26, var_92_17)

		lc.addChildToPos(var_92_13, var_92_18, cc.p(lc.cw(var_92_13), 240 * var_92_11))

		if var_92_4[iter_92_1]._extraSid and var_92_4[iter_92_1]._extraSid > 0 then
			local var_92_19 = ClientView.createTTF(Str(Data._skillInfo[var_92_4[iter_92_1]._extraSid]._nameSid))

			lc.addChildToPos(var_92_13, var_92_19, cc.p(lc.cw(var_92_13), 210 * var_92_11))
		end

		arg_92_0._choiceBtns[#arg_92_0._choiceBtns + 1] = var_92_12
	end
end

function var_0_0.onChoiceSacrifice(arg_95_0, arg_95_1)
	local var_95_0 = arg_95_1._pCard
	local var_95_1 = arg_95_1._pTargetCard
	local var_95_2 = arg_95_1._choiceBase
	local var_95_3 = var_95_2 == 4 and arg_95_0._player._opponent or arg_95_0._player
	local var_95_4 = 0
	local var_95_5 = {
		1,
		2,
		4,
		8,
		16,
		1024,
		32,
		64,
		128,
		256,
		512,
		2048
	}
	local var_95_6 = 0
	local var_95_7 = {}

	for iter_95_0 = 1, #arg_95_0._choiceBtns do
		local var_95_8 = arg_95_0._choiceBtns[iter_95_0]._cardSprite
		local var_95_9 = var_95_8._card
		local var_95_10 = var_95_9._owner == var_95_3 and var_95_9._pos or var_95_9._pos + Data.MAX_CARD_COUNT_ON_BOARD + 1

		if var_95_8._bones:isVisible() then
			var_95_4 = var_95_4 + var_95_5[var_95_10]
			var_95_7[#var_95_7 + 1] = var_95_9

			if var_95_9:isKeyword(Data._skillInfo[3778]._refCards[1]) then
				var_95_6 = var_95_6 + (var_95_9:hasPowerSacrificeSkill(var_95_0._card) and 2 or 1)
			end
		end
	end

	var_95_0:setVisible(true)
	arg_95_1:endChoice()

	if var_95_2 % BattleData.ChoiceId.stage_size_1 == 7 then
		return arg_95_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_95_1._card,
			_choice = var_95_4 * BattleData.ChoiceId.stage_2 + var_95_2
		})
	elseif var_95_2 % BattleData.ChoiceId.stage_size_1 == 4 then
		return arg_95_0:showChoiceSkill(var_95_0, var_95_1, nil, var_95_4 * BattleData.ChoiceId.stage_2 + var_95_2)
	elseif var_95_0._card:hasSkills({
		3491,
		6724,
		6810,
		2191,
		2193
	}) or var_95_0._card:hasSkills({
		3778
	}) and var_95_6 < Data._skillInfo[3778]._val[1] or not var_95_0._card:hasChoiceSkill() then
		return arg_95_0:showChoicePos(var_95_0, var_95_1, nil, var_95_4 * BattleData.ChoiceId.stage_2 + var_95_2, {
			var_95_0._card
		}, B.filterBoardCards(arg_95_0._player._boardCards, var_95_7), BattlePosDialog.Mode.summon)
	else
		return arg_95_0:showChoiceSkill(var_95_0, var_95_1, nil, var_95_4 * BattleData.ChoiceId.stage_2 + var_95_2)
	end
end

function var_0_0.showChoiceSkill(arg_96_0, arg_96_1, arg_96_2, arg_96_3, arg_96_4)
	local var_96_0 = arg_96_1._card

	if var_96_0:hasSkillFast(14721) then
		local turnId = (arg_96_0._player._round or 0) * 1000 + (arg_96_0._player._round or 0)
		if var_96_0._tsDiscardTurn == turnId or (var_96_0:getBuffValue(true, BattleData.PositiveType.xyzMark) or 0) <= 0 then
			return
		end
	end

	if (var_96_0:hasSkillFast(14728) or var_96_0:isInfoId(40731)) and var_96_0._status == BattleData.CardStatus.board then
		local turnId = (arg_96_0._player._round or 0) * 1000 + (arg_96_0._player._round or 0)
		if var_96_0._floSkillTurn == turnId then
			return
		end
		if arg_96_4 == nil or arg_96_4 == 0 then
			local skIdx = var_96_0:getSkillIndexById(14728)
			if skIdx == 0 then skIdx = 2 end
			arg_96_4 = skIdx * BattleData.ChoiceId.stage_3
		end
	end

	if arg_96_3 == nil then
		local var_96_1, var_96_2 = var_96_0:hasChoiceSkill()

		if not var_96_1 or not B.isSkillChoiceSkill(var_96_2) then
			if (var_96_0:isInfoId(12328) or var_96_0:hasSkillFast(14723)) and var_96_0._status == BattleData.CardStatus.hand and arg_96_2 == nil and B and B.getVuongLamPT14723OppoCands then
				local oppCands = B.getVuongLamPT14723OppoCands(arg_96_0._player)
				if #oppCands > 0 then
					return arg_96_0:showChoiceGrave(arg_96_1, arg_96_2, oppCands, 1, arg_96_4, "tn_14723_enter")
				end
			end
			return arg_96_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = arg_96_1._card,
				_target = arg_96_2 ~= nil and arg_96_2._card or nil,
				_choice = arg_96_4
			})
		end

		arg_96_3 = var_96_2
	end

	local var_96_3 = arg_96_0:createChoiceMaskLayer(arg_96_1, arg_96_2, arg_96_3, arg_96_4)
	local var_96_4 = ClientView.createTTF(Str(STR.CHOICE_TITLE_SKILL), ClientView.FontSize.M1)

	var_96_4:runAction(lc.rep(lc.sequence(lc.scaleTo(1.5, 1.05), lc.scaleTo(1.5, 1))))
	lc.addChildToPos(var_96_3, var_96_4, cc.p(lc.w(var_96_3) / 2, 600))

	local var_96_5 = var_96_0:hasSkillFast(4399) and 3 or 2

	for iter_96_0 = 1, var_96_5 do
		local var_96_6 = ClientView.createShaderButton(nil, function(arg_97_0)
			arg_96_0:onChoiceSkill(arg_97_0, var_96_3)
		end)

		var_96_6._index = iter_96_0

		var_96_6:setContentSize(346, 178)

		arg_96_0._choiceBtns[#arg_96_0._choiceBtns + 1] = var_96_6

		local var_96_7 = Data._skillInfo[var_96_3._skill._id]
		local var_96_8 = B.createSkill(var_96_7._refSkills[iter_96_0], var_96_3._skill._level)
		local var_96_9 = ClientView.createBattleSkillItem(arg_96_0._player, var_96_8, cc.p(0, 0))

		var_96_9:setTouchEnabled(false)
		var_96_9:setCameraMask(1)
		lc.addChildToCenter(var_96_6, var_96_9)

		local var_96_10 = arg_96_0:efcDragonBones2("xuanzhong", "effect5", 2, false)

		lc.addChildToCenter(var_96_9, var_96_10, -1)
	end

	lc.addNodesToCenter(var_96_3, arg_96_0._choiceBtns, var_96_5 == 3 and 100 or 200)
end

function var_0_0.showChoiceHopDao(arg_96_0, arg_96_1, arg_96_2)
	local var_96_3 = arg_96_0:createChoiceMaskLayer(arg_96_1, arg_96_2, nil, 0)
	local var_96_4 = ClientView.createTTF(Str(STR.CHOICE_TITLE_SKILL), ClientView.FontSize.M1)

	var_96_4:runAction(lc.rep(lc.sequence(lc.scaleTo(1.5, 1.05), lc.scaleTo(1.5, 1))))
	lc.addChildToPos(var_96_3, var_96_4, cc.p(lc.w(var_96_3) / 2, 600))

	local var_skills = { 14733, 14735 }
	for iter_96_0 = 1, #var_skills do
		local skillId = var_skills[iter_96_0]
		local var_96_6 = ClientView.createShaderButton(nil, function(arg_97_0)
			arg_96_0:onChoiceHopDao(arg_97_0, var_96_3)
		end)

		var_96_6._index = iter_96_0
		var_96_6._skillId = skillId
		var_96_6:setContentSize(346, 178)

		arg_96_0._choiceBtns[#arg_96_0._choiceBtns + 1] = var_96_6

		local var_96_8 = B.createSkill(skillId, 1)
		local var_96_9 = ClientView.createBattleSkillItem(arg_96_0._player, var_96_8, cc.p(0, 0))

		var_96_9:setTouchEnabled(false)
		var_96_9:setCameraMask(1)
		lc.addChildToCenter(var_96_6, var_96_9)

		local var_96_10 = arg_96_0:efcDragonBones2("xuanzhong", "effect5", 2, false)

		lc.addChildToCenter(var_96_9, var_96_10, -1)
	end

	lc.addNodesToCenter(var_96_3, arg_96_0._choiceBtns, 200)
end

function var_0_0.showChoiceWish(arg_96_0, arg_96_1, arg_96_2)
	local maskLayer = arg_96_0:createChoiceMaskLayer(arg_96_1, arg_96_2, nil, 0)
	local title = ClientView.createTTF("ĐIỀU ƯỚC RỒNG THẦN", ClientView.FontSize.M1)
	title:runAction(lc.rep(lc.sequence(lc.scaleTo(1.5, 1.05), lc.scaleTo(1.5, 1))))
	lc.addChildToPos(maskLayer, title, cc.p(lc.w(maskLayer) / 2, 600))

	arg_96_0._choiceBtns = {}
	local btnW, btnH = 350, 150
	local options = {
		{ name = "HỒI SINH TỪ MỘ", mode = 1, desc = "Triệu hồi quái 7 viên ngọc rồng từ mộ" },
		{ name = "TÌM PHÉP / BẪY", mode = 2, desc = "Lấy bài Phép/Bẫy 7 viên ngọc rồng từ bộ bài" }
	}

	for i, opt in ipairs(options) do
		local btn = ClientView.createShaderButton(nil, function(sender)
			arg_96_0:onChoiceWish(sender, maskLayer)
		end)
		btn._mode = opt.mode
		if btn.ignoreContentAdaptWithSize then
			btn:ignoreContentAdaptWithSize(false)
		end
		btn:setContentSize(btnW, btnH)
		btn:setTouchEnabled(true)
		btn:setSwallowTouches(true)
		btn:setCameraMask(1)

		local bg = lc.createSprite("res/new/buttons/cancel_300x78.png")
		if bg then
			bg:setScaleX(btnW / 300)
			bg:setScaleY(btnH / 78)
			bg:setCameraMask(1)
			lc.addChildToCenter(btn, bg, -1)
		end

		local nameLbl = ClientView.createTTF(opt.name, ClientView.FontSize.M1)
		nameLbl:setColor(lc.Color3B.yellow)
		nameLbl:setCameraMask(1)
		ClientView.fitLabel(nameLbl, btnW - 36)
		lc.addChildToPos(btn, nameLbl, cc.p(btnW / 2, 98), 1)

		local descLbl = ClientView.createTTF(opt.desc, ClientView.FontSize.S)
		descLbl:setColor(lc.Color3B.white)
		descLbl:setCameraMask(1)
		ClientView.fitLabel(descLbl, btnW - 36)
		lc.addChildToPos(btn, descLbl, cc.p(btnW / 2, 48), 1)

		arg_96_0._choiceBtns[#arg_96_0._choiceBtns + 1] = btn
	end

	lc.addNodesToCenter(maskLayer, arg_96_0._choiceBtns, 200, nil, 1)
end

function var_0_0.onChoiceWish(arg_98_0, btn, maskLayer)
	local mode = btn._mode
	local pCard = maskLayer._pCard
	local pTargetCard = maskLayer._pTargetCard
	local cObj = pCard._card
	local pOwner = cObj._owner or arg_98_0._player

	pCard:setVisible(true)
	maskLayer:endChoice()

	if mode == 1 then
		local gyMonsters = {}
		for _, c in ipairs(pOwner:getBattleCardsByType("G", Data.CardType.monster)) do
			if c:isKeyword(306) then
				table.insert(gyMonsters, c)
			end
		end
		if #gyMonsters > 0 and #pOwner:getBoardCards() < 5 then
			local maxPick = (cObj._infoId == 21166) and 3 or 1
			return arg_98_0:showChoiceGrave(pCard, pTargetCard, gyMonsters, maxPick, 1 * BattleData.ChoiceId.stage_3)
		else
			return arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = cObj,
				_target = pTargetCard and pTargetCard._card or nil,
				_choice = 1 * BattleData.ChoiceId.stage_3
			})
		end
	else
		return arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = cObj,
			_target = pTargetCard and pTargetCard._card or nil,
			_choice = 2 * BattleData.ChoiceId.stage_3
		})
	end
end

function var_0_0.onChoiceHopDao(arg_98_0, arg_98_1, arg_98_2)
	local var_98_0 = arg_98_1._index
	local var_98_1 = arg_98_2._pCard
	local var_98_2 = arg_98_2._pTargetCard
	local var_98_5 = var_98_1._card

	var_98_1:setVisible(true)
	arg_98_2:endChoice()

	if var_98_0 == 1 or arg_98_1._skillId == 14733 then
		return arg_98_0:showChoiceMerge(var_98_1, var_98_2)
	else
		local tnHand = B.sortCardsByBoardPos(var_98_5._owner:getBattleCardsBy14735())
		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, tnHand, 1, 3 * BattleData.ChoiceId.stage_3)
	end
end

function var_0_0.onChoiceSkill(arg_98_0, arg_98_1, arg_98_2)
	local var_98_0 = arg_98_1._index
	local var_98_1 = arg_98_2._pCard
	local var_98_2 = arg_98_2._pTargetCard
	local var_98_3 = arg_98_2._choiceBase
	local var_98_4 = arg_98_2._skill

	var_98_1:setVisible(true)
	arg_98_2:endChoice()

	local var_98_5 = var_98_1._card

	if var_98_5._infoId == 21142 or var_98_5:hasSkillFast(14733) then
		if var_98_0 == 1 or arg_98_1._skillId == 14733 then
			return arg_98_0:showChoiceMerge(var_98_1, var_98_2)
		else
			local tnHand = B.sortCardsByBoardPos(var_98_5._owner:getBattleCardsBy14735())
			return arg_98_0:showChoiceGrave(var_98_1, var_98_2, tnHand, 1, 3 * BattleData.ChoiceId.stage_3)
		end
	elseif var_98_4 ~= nil and var_98_4._id == 14724 then
		local grave_monsters = B.filterCanSpecialSummonCards(var_98_5._owner:getBattleCards("G"))
		if #grave_monsters > 0 and #var_98_5._owner:getBoardCards() < Data.MAX_CARD_COUNT_ON_BOARD then
			return arg_98_0:showChoiceGrave(var_98_1, var_98_2, grave_monsters, 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
		else
			arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = var_98_1._card,
				_target = var_98_2 ~= nil and var_98_2._card or nil,
				_choice = var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3
			})
		end
	elseif var_98_5._skills[1] ~= nil and var_98_5._skills[1]._id == 3108 and var_98_0 == 2 then
		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_5._owner:getBoardCards(), 2, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5._skills[2] ~= nil and var_98_5._skills[2]._id == 3208 and var_98_0 == 2 then
		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, B.sortCardsByBoardPos(var_98_5._owner._opponent:getBoardCards()), 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5._skills[3] ~= nil and var_98_5._skills[3]._id == 3635 and var_98_0 == 1 then
		local var_98_6 = B.mergeTable({
			B.sortCardsByBoardPos(var_98_5._owner._opponent:getBoardCards()),
			B.sortCardsByBoardPos(var_98_5._owner:getBattleCards("B", Data.CARD_MAX_LEVEL, var_98_5))
		})

		if #var_98_6 > 0 then
			return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_6, 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
		else
			arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = var_98_1._card,
				_target = var_98_2 ~= nil and var_98_2._card or nil,
				_choice = var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3
			})
		end
	elseif var_98_5:hasSkills({
		3491,
		3592,
		3825,
		2191,
		2193
	}) then
		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 * BattleData.ChoiceId.stage_2 + var_98_3
		})
	elseif var_98_5:hasSkillFast(3651) then
		local var_98_7 = B.filterNotSameNameCards(B.filterInKeywordCards(arg_98_0._player:getBattleCardsByType("G", Data.CardType.monster), Data._skillInfo[3651]._refCards[1]), var_98_5)

		if var_98_0 == 1 then
			var_98_7 = arg_98_0._player:filterCanChangeToHandCards(var_98_7)
		end

		if #var_98_7 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_7, 1, var_98_0 * BattleData.UseCardId.id_group * BattleData.ChoiceId.stage_2 + var_98_3)
	elseif var_98_5:hasSkills({
		3865,
		2383
	}) then
		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 * BattleData.ChoiceId.stage_2 + var_98_3
		})

		return true
	elseif var_98_5:hasSkillFast(4199) then
		local var_98_8 = arg_98_0._player:getBattleCardsByInfoIdGroup("H", Data._skillInfo[4199]._refCards)[1]
		local var_98_9

		if var_98_0 == 1 then
			local var_98_10 = arg_98_0._player:getCeremonyCandidates(var_98_8)

			var_98_9 = arg_98_0._player:isValidCeremonyComponents(var_98_8, var_98_10)
		else
			local var_98_11 = arg_98_0._player:getCeremonyGraveCandidates(var_98_8)

			var_98_9 = arg_98_0._player:isValidCeremonyComponents(var_98_8, var_98_11)
		end

		if not var_98_9 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceCeremony(var_98_1, var_98_2, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(4271) then
		local var_98_12 = Data._skillInfo[4271]
		local var_98_13 = B.filterNotEqualInfoIdCards(arg_98_0._player:getBattleCardsByKeyword("P", var_98_12._refCards[2]), var_98_12._refCards[1])

		if var_98_0 == 1 then
			var_98_13 = arg_98_0._player:filterCanChangeToHandCards(var_98_13)
		end

		if #var_98_13 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_13, 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(4388) then
		local var_98_14 = arg_98_0._player:getValidCeremonyResultCardsByTriggerCard(var_98_5)
		local var_98_15 = false

		for iter_98_0 = 1, #var_98_14 do
			if var_98_0 == 1 then
				local var_98_16 = arg_98_0._player:getCeremonyCandidates(var_98_14[iter_98_0])

				if arg_98_0._player:isValidCeremonyComponents(var_98_14[iter_98_0], var_98_16) then
					var_98_15 = true

					break
				end
			else
				local var_98_17 = arg_98_0._player:get4388CeremonyCandidates(var_98_14[iter_98_0])

				if arg_98_0._player:isValidCeremonyComponents(var_98_14[iter_98_0], var_98_17) then
					var_98_15 = true

					break
				end
			end
		end

		if not var_98_15 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceCeremony(var_98_1, var_98_2, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(4534) then
		local var_98_18 = Data._skillInfo[4534]
		local var_98_19

		if var_98_0 == 1 then
			var_98_19 = B.filterInKeywordCards(arg_98_0._player:getBattleCardsByType("P", Data.CardType.monster), var_98_18._refCards[1])
		else
			var_98_19 = arg_98_0._player:filterCanChangeToBoardCards(arg_98_0._player:getBattleCardsByKeyword("G", var_98_18._refCards[1]))
		end

		if #var_98_19 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_5._owner:getBoardCards(), 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(4576) then
		local var_98_20 = arg_98_0._player:getValidCeremonyResultCardsByTriggerCard(var_98_5)
		local var_98_21 = false

		for iter_98_1 = 1, #var_98_20 do
			if var_98_0 == 1 then
				local var_98_22 = arg_98_0._player:getCeremonyCandidates(var_98_20[iter_98_1])

				if arg_98_0._player:isValidCeremonyComponents(var_98_20[iter_98_1], var_98_22) then
					var_98_21 = true

					break
				end
			else
				local var_98_23 = arg_98_0._player:get4576CeremonyCandidates(var_98_20[iter_98_1])

				if arg_98_0._player:isValidCeremonyComponents(var_98_20[iter_98_1], var_98_23) then
					var_98_21 = true

					break
				end
			end
		end

		if not var_98_21 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceCeremony(var_98_1, var_98_2, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(4602) then
		local var_98_24 = Data._skillInfo[4602]
		local var_98_25 = B.mergeTable({
			B.sortCardsByBoardPos(arg_98_0._player:getBattleCardsByCategory("B", var_98_24._refCards[1])),
			B.sortCardsByBoardPos(arg_98_0._player._opponent:getBattleCardsByCategory("B", var_98_24._refCards[1]))
		})

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_25, 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(4762) then
		local var_98_26 = false

		if var_98_0 == 1 then
			var_98_26 = #arg_98_0._player._opponent:getBoardCards() > 0
		else
			var_98_26 = #arg_98_0._player._opponent:getBattleCards("CSD") > 0
		end

		if not var_98_26 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3
		})
	elseif var_98_5:hasSkillFast(4953) then
		local var_98_27 = false

		if var_98_0 == 1 then
			var_98_27 = #B.filterDefPostureCards(arg_98_0._player._opponent:getBoardCards(), false) > 0
		else
			var_98_27 = #arg_98_0._player._opponent:getBattleCards("CSD") > 0
		end

		if not var_98_27 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3
		})
	elseif var_98_5:hasSkillFast(5069) then
		local var_98_28 = Data._skillInfo[5069]
		local var_98_29 = {}

		if var_98_0 == 1 then
			var_98_29 = B.sortCardsByBoardPos(arg_98_0._player._opponent:getBoardCards())
		else
			var_98_29 = B.sortCardsByBoardPos(arg_98_0._player._opponent:getBattleCards("BCSD"))
		end

		if #var_98_29 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_29, 1, var_98_0 + var_98_3)
	elseif var_98_5:hasSkillFast(5118) then
		local var_98_30 = Data._skillInfo[5118]
		local var_98_31 = {}

		if var_98_0 == 1 then
			if arg_98_0._player:getEmptyGroundPos() ~= nil then
				cards = B.sortCardsByBoardPos(arg_98_0._player:getBattleCardsByKeyword("B", var_98_30._refCards[1]))

				for iter_98_2 = 1, #cards do
					if #B.filterNotBindedCards(arg_98_0._player:getBattleCardsByKeyword("B", var_98_30._refCards[1], Data.CARD_MAX_LEVEL, cards[iter_98_2]), cards[iter_98_2]:getAlterMagicInfoId()) > 0 then
						var_98_31[#var_98_31 + 1] = cards[iter_98_2]
					end
				end
			end
		elseif arg_98_0._player:getEmptyBoardPos() ~= nil then
			cards = arg_98_0._player:getBattleCardsByKeyword("S", var_98_30._refCards[1])

			for iter_98_3 = 1, #cards do
				local var_98_32 = cards[iter_98_3]:getAlterMonsterInfoId()
				local var_98_33 = arg_98_0._player:getTempLeaveCardByInfoId(var_98_32, false)

				if var_98_33 ~= nil and arg_98_0._player:canSpecialSummon(var_98_33) then
					var_98_31[#var_98_31 + 1] = cards[iter_98_3]
				end
			end
		end

		if #var_98_31 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_31, 1, var_98_0 + var_98_3)
	elseif var_98_5:hasSkillFast(5302) then
		local var_98_34 = Data._skillInfo[5302]
		local var_98_35

		if var_98_0 == 1 then
			var_98_35 = arg_98_0._player:filterCanChangeToHandCards(B.filterXYZCards(B.filterInKeywordCards(arg_98_0._player:getBattleCardsByType("G", Data.CardType.monster), var_98_34._refCards[1]), false))
		else
			var_98_35 = B.sortCardsByBoardPos(arg_98_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_98_0._player:getBattleCardsByTypeGroup("P", {
				Data.CardType.magic,
				Data.CardType.trap
			}), var_98_34._refCards[2])))
		end

		if #var_98_35 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_special_summon_invalid)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_35, 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(5378) then
		local var_98_36 = Data._skillInfo[5378]
		local var_98_37

		if var_98_0 == 1 then
			var_98_37 = B.sortCardsByBoardPos(arg_98_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_98_0._player:getBattleCardsByTypeGroup("P", {
				Data.CardType.magic,
				Data.CardType.trap
			}), var_98_36._refCards[1])))
		else
			var_98_37 = arg_98_0._player:filterCanChangeToHandCards(B.filterNormalTrapCards(arg_98_0._player._opponent:getBattleCardsByType("G", Data.CardType.trap)))
		end

		if #var_98_37 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_special_summon_invalid)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_37, 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(5396) then
		local var_98_38 = Data._skillInfo[5396]
		local var_98_39 = #B.filterFieldMagicCards(arg_98_0._player:getBattleCards("DG")) + #B.filterFieldMagicCards(arg_98_0._player._opponent:getBattleCards("DG"))
		local var_98_40 = arg_98_0._player:getEmptyBoardPosCount()
		local var_98_41 = arg_98_0._player._opponent:getEmptyBoardPosCount()
		local var_98_42 = false

		if var_98_0 == 1 then
			if var_98_40 > 0 then
				var_98_42 = true
			end
		elseif var_98_41 > 0 then
			var_98_42 = true
		end

		if not var_98_42 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_special_summon_invalid)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceNumber(var_98_1, var_98_2, 1, math.min(var_98_39, var_98_0 == 1 and var_98_40 or var_98_41), var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_5:hasSkillFast(6724) then
		local var_98_43 = Data._skillInfo[6724]
		local var_98_44 = B.filterInKeywordCards(arg_98_0._player:getBattleCardsByMaxStar("G", var_98_43._val[1]), var_98_43._refCards[1])

		if var_98_0 == 1 then
			var_98_44 = B.sortCardsByBoardPos(arg_98_0._player:filterCanChangeToBoardCards(var_98_44))
		else
			var_98_44 = B.sortCardsByBoardPos(arg_98_0._player._opponent:filterCanChangeToBoardCards(var_98_44))
		end

		if #var_98_44 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_44, 1, var_98_0 + var_98_3)
	elseif var_98_5:hasSkillFast(6810) then
		local var_98_45 = Data._skillInfo[6810]
		local var_98_46

		if var_98_0 == 1 then
			var_98_46 = arg_98_0._player:filterCanChangeToBoardCards(B.filterInKeywordCards(arg_98_0._player:getBattleCardsByType("P", Data.CardType.monster), var_98_45._refCards[1]), true, true)
		else
			var_98_46 = arg_98_0._player:filterCanChangeToHandCards(B.filterInKeywordCards(arg_98_0._player:getBattleCardsByTypeGroup("P", {
				Data.CardType.magic,
				Data.CardType.trap
			}), var_98_45._refCards[1]))
		end

		if #var_98_46 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)

			return
		end

		local var_98_47 = arg_98_0._player:getBattleCardsByKeyword("H", var_98_45._refCards[1])

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_47, 1, var_98_0 + var_98_3)
	elseif var_98_5:hasSkillFast(6812) then
		local var_98_48 = Data._skillInfo[6812]
		local var_98_49

		if var_98_0 == 1 then
			var_98_49 = arg_98_0._player._opponent:getBoardCards()
		else
			var_98_49 = arg_98_0._player:filterCanChangeToBoardCards(arg_98_0._player._opponent:getBattleCardsByType("G", Data.CardType.monster))
		end

		if #var_98_49 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, B.sortCardsByBoardPos(var_98_49), 1, var_98_0 + var_98_3)
	elseif var_98_5:hasSkillFast(6911) then
		local var_98_50 = Data._skillInfo[6911]
		local var_98_51 = B.filterInKeywordCards(arg_98_0._player:getBattleCardsByType("P", Data.CardType.monster), var_98_50._refCards[1])

		if var_98_0 == 1 then
			var_98_51 = arg_98_0._player:filterCanChangeToHandCards(var_98_51)
		end

		if #var_98_51 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, B.sortCardsByBoardPos(var_98_51), 1, var_98_0 + var_98_3)
	elseif var_98_5:hasSkillFast(2499) then
		local var_98_52 = Data._skillInfo[2499]
		local var_98_53

		if var_98_0 == 1 then
			var_98_53 = arg_98_0._player._opponent:getBattleCards("BCSD")
		else
			var_98_53 = arg_98_0._player:getBattleCardsByCategory("L", var_98_52._refCards[1])
		end

		if #var_98_53 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, B.sortCardsByBoardPos(var_98_53), 1, var_98_0 + var_98_3)
	elseif var_98_5:hasSkillFast(9479) then
		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 * BattleData.ChoiceId.stage_2 + var_98_3
		})
	elseif var_98_5:hasSkillFast(9854) then
		if var_98_0 == 1 then
			arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
				_card = var_98_1._card,
				_target = var_98_2 ~= nil and var_98_2._card or nil,
				_choice = var_98_3
			})
		else
			return arg_98_0:showChoiceGrave(var_98_1, var_98_2, B.mergeTable({
				B.sortCardsByBoardPos(arg_98_0._player._opponent:getBattleCards("BCSD")),
				B.sortCardsByBoardPos(arg_98_0._player:getBattleCards("BCSD"))
			}), 1, var_98_3)
		end
	elseif var_98_4 ~= nil and var_98_4._id == 13043 then
		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 * BattleData.ChoiceId.stage_2 + var_98_3
		})
	elseif var_98_4 ~= nil and var_98_4._id == 13913 then
		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 * BattleData.ChoiceId.stage_2 + var_98_3
		})
	elseif var_98_4 ~= nil and var_98_4._id == 7641 then
		local var_98_54

		if var_98_0 == 1 then
			var_98_54 = arg_98_0._player:filterCanChangeToHandCards(B.filterPendulumCards(arg_98_0._player:getBattleCards("PG"), true))
		else
			var_98_54 = arg_98_0._player:filterCanChangeToBoardCards(B.filterPendulumCards(arg_98_0._player:getBattleCards("PG"), true))
		end

		if #var_98_54 == 0 then
			arg_98_0:sendEvent(var_0_0.EventType.dialog_cannot_effect, var_98_5._type)
			arg_98_0:playAction(var_98_1, var_0_0.Action.replace_hand_card, 0, 1)

			return
		end

		return arg_98_0:showChoiceGrave(var_98_1, var_98_2, var_98_54, 1, var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3)
	elseif var_98_4 ~= nil and var_98_4._id == 7655 then
		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 + var_98_3
		})
	else
		arg_98_0:sendEvent(var_0_0.EventType.send_use_card, {
			_card = var_98_1._card,
			_target = var_98_2 ~= nil and var_98_2._card or nil,
			_choice = var_98_0 * BattleData.ChoiceId.stage_3 + var_98_3
		})
	end
end

function var_0_0.showChoiceNumber(arg_99_0, arg_99_1, arg_99_2, arg_99_3, arg_99_4, arg_99_5)
	local var_99_0 = arg_99_1._card
	local var_99_1 = arg_99_0:createChoiceMaskLayer(arg_99_1, arg_99_2, nil, arg_99_5)
	local var_99_2 = ""

	if arg_99_1._card:isSkillAtIndex(20117, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) or arg_99_1._card:hasSkillFast(20117) then
		var_99_2 = "Chọn loại quái: 1: Nghi Thức, 2: Dung Hợp, 3: Đồng Bộ, 4: XYZ"
	elseif arg_99_1._card:isSkillAtIndex(2964, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(2976, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(8116, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:hasSkillFast(5396) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_COUNT)
	elseif arg_99_1._card:hasSkillFast(5456) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_COUNT)
	elseif arg_99_1._card:hasSkillFast(9431) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_COUNT)
	elseif arg_99_1._card:hasSkillFast(9537) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_COUNT)
	elseif arg_99_1._card:hasSkillFast(9714) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(7480, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_NATURE)
	elseif arg_99_1._card:isSkillAtIndex(13141, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(13153, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(13240, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(13831, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(13851, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(13899, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(13980, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(14095, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(14325, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	elseif arg_99_1._card:isSkillAtIndex(14386, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)) then
		var_99_2 = Str(STR.CHOICE_TITLE_NUMBER_STAR)
	end

	local var_99_3 = ClientView.createTTF(var_99_2, ClientView.FontSize.M1)

	var_99_3:setColor(ClientView.COLOR_TEXT_TITLE)
	lc.addChildToPos(var_99_1, var_99_3, cc.p(lc.w(var_99_1) / 2, 640))

	local var_99_4 = arg_99_4 - arg_99_3 >= 5 and 2 or 1
	local var_99_5 = math.ceil((arg_99_4 - arg_99_3 + 1) / var_99_4)
	local var_99_6 = 0

	for iter_99_0 = arg_99_3, arg_99_4 do
		local var_99_7 = arg_99_0:createNumberButton(iter_99_0, arg_99_1._card:isSkillAtIndex(7480, math.floor(arg_99_5 / BattleData.ChoiceId.stage_3)))
		local var_99_8 = math.floor(var_99_6 / var_99_5)
		local var_99_9 = var_99_6 % var_99_5
		local var_99_10 = lc.w(var_99_7)
		local var_99_11 = lc.h(var_99_7)

		lc.addChildToPos(var_99_1, var_99_7, cc.p(lc.w(var_99_1) / 2 - (var_99_5 * var_99_10 + (var_99_5 - 1) * 40) / 2 + var_99_9 * (var_99_10 + 40) + var_99_10 / 2, 500 - var_99_8 * (var_99_11 + 40)))

		var_99_6 = var_99_6 + 1
	end

	local var_99_12 = ClientView.createScale9ShaderButton("img_btn_1", function(arg_100_0)
		arg_99_0:onChoiceNumber(arg_100_0:getParent())
	end, ClientView.CRECT_BUTTON, ClientView.PANEL_BTN_WIDTH)

	var_99_12:addLabel(Str(STR.OK))
	lc.addChildToPos(var_99_1, var_99_12, cc.p(lc.cw(var_99_1), 200))
	var_99_12:setDisabledShader(ClientView.SHADER_DISABLE)
	var_99_12:setEnabled(false)

	var_99_1._btnOk = var_99_12
end

function var_0_0.onChoiceNumber(arg_101_0, arg_101_1)
	local var_101_0 = arg_101_1._pCard
	local var_101_1 = arg_101_1._pTargetCard
	local var_101_2 = arg_101_1._choiceBase
	local var_101_3 = arg_101_1._selectedBtn._num

	var_101_0:setVisible(true)
	arg_101_1:endChoice()
	arg_101_0:sendEvent(var_0_0.EventType.send_use_card, {
		_card = var_101_0._card,
		_target = var_101_1 ~= nil and var_101_1._card or nil,
		_choice = var_101_3 * BattleData.ChoiceId.stage_2 + var_101_2
	})
end

function var_0_0.createNumberButton(arg_102_0, arg_102_1, arg_102_2)
	local var_102_0 = ClientView.createShaderButton("room_number_btn", function(arg_103_0)
		if arg_103_0:getParent()._selectedBtn then
			arg_103_0:getParent()._selectedBtn:removeChildByTag(999)
		end

		arg_103_0:getParent()._selectedBtn = arg_103_0

		local var_103_0 = lc.createSprite("bat_online")

		lc.addChildToPos(arg_103_0:getParent()._selectedBtn, var_103_0, cc.p(98, 10), 0, 999)
		arg_103_0:getParent()._btnOk:setEnabled(true)
	end)

	var_102_0._num = arg_102_1

	local var_102_1 = arg_102_2 and Str(STR.NATURE_NONE + arg_102_1) or arg_102_1
	local var_102_2 = ClientView.createTTF(var_102_1, ClientView.FontSize.B2)

	lc.addChildToCenter(var_102_0, var_102_2)
	var_102_2:setColor(ClientView.COLOR_TEXT_DARK)

	return var_102_0
end

function var_0_0.showChoicePos(arg_104_0, arg_104_1, arg_104_2, arg_104_3, arg_104_4, arg_104_5, arg_104_6, arg_104_7)
	if not ClientData._isPosOn then
		arg_104_0:sendEvent(PlayerUi.EventType.send_use_card, {
			_card = arg_104_1._card,
			_target = arg_104_2 ~= nil and arg_104_2._card or nil,
			_choice = arg_104_4
		})

		return
	end

	pcall(function() arg_104_0:onChoiceDialogOpened() end)
	local var_104_0 = BattlePosDialog.create(arg_104_0._battleUi, arg_104_0, arg_104_1, arg_104_2, arg_104_3, arg_104_4, arg_104_5, arg_104_6, arg_104_7)

	var_104_0:show()

	arg_104_0._battleUi._choicePosDialog = var_104_0
end

function var_0_0.reverse(arg_105_0, arg_105_1)
	local var_105_0 = arg_105_0._avatarFrame
	local isBottom = arg_105_0._isController ~= arg_105_1

	if not arg_105_1 then
		var_105_0:setPosition(arg_105_0._isController and cc.p(0, 0) or cc.p(ClientView.SCR_W, ClientView.SCR_H))
		var_105_0:setAnchorPoint(arg_105_0._isController and cc.p(0, 0) or cc.p(1, 1))
		var_105_0._frame1:setFlippedX(not arg_105_0._isController)
		var_105_0._frame1:setFlippedY(not arg_105_0._isController)

		if var_105_0._crown then
			var_105_0._crown:setPosition(arg_105_0._isController and cc.p(112, 48) or cc.p(lc.w(var_105_0) - 112, lc.h(var_105_0) - 48))
		end

		if var_105_0._legendCrown then
			var_105_0._legendCrown:setPosition(arg_105_0._isController and cc.p(150, 48) or cc.p(lc.w(var_105_0) - 150, lc.h(var_105_0) - 48))
		end

		var_105_0._name:setPosition(arg_105_0._isController and cc.p(210, 30) or cc.p(lc.w(var_105_0) - 210, lc.h(var_105_0) - 30))
		var_105_0._frame3:setSpriteFrame(arg_105_0._isController and "bat_avatar_bg_03" or "bat_avatar_bg_04")

		local var_105_1 = arg_105_0._isController and cc.p(lc.w(var_105_0._avatar) / 2, lc.h(var_105_0._avatar) / 2) or cc.p(lc.w(var_105_0) - lc.w(var_105_0._avatar) / 2, lc.h(var_105_0) - lc.h(var_105_0._avatar) / 2)

		var_105_0._avatar:setPosition(var_105_1)
		var_105_0._avatarPos = var_105_1

		local var_105_2 = arg_105_0._isController and cc.p(90, 104) or cc.p(220, 40)

		arg_105_0._pHpLabel:setPosition(var_105_2)
		arg_105_0._pile:setPosition(cc.p(arg_105_0._isController and ClientView.SCR_W - 60 or 60, arg_105_0._isController and 40 or ClientView.SCR_H - 40))

		if arg_105_0._player._playerType == BattleData.PlayerType.observe then
			var_105_0._hideBtn:setPosition(cc.p(lc.left(arg_105_0._pile) - 40, lc.y(arg_105_0._pile)))
			var_105_0._hideBtn:setVisible(true)
		elseif arg_105_0._player._opponent._playerType == BattleData.PlayerType.observe then
			var_105_0._hideBtn:setPosition(cc.p(lc.right(arg_105_0._pile) + 40, lc.y(arg_105_0._pile)))
			var_105_0._hideBtn:setVisible(false)
		end
	else
		var_105_0:setPosition(arg_105_0._isController and cc.p(ClientView.SCR_W, ClientView.SCR_H) or cc.p(0, 0))
		var_105_0:setAnchorPoint(arg_105_0._isController and cc.p(1, 1) or cc.p(0, 0))
		var_105_0._frame1:setFlippedX(arg_105_0._isController)
		var_105_0._frame1:setFlippedY(arg_105_0._isController)

		if var_105_0._crown then
			var_105_0._crown:setPosition(arg_105_0._isController and cc.p(lc.w(var_105_0) - 112, lc.h(var_105_0) - 48) or cc.p(112, 48))
		end

		if var_105_0._legendCrown then
			var_105_0._legendCrown:setPosition(arg_105_0._isController and cc.p(lc.w(var_105_0) - 150, lc.h(var_105_0) - 48) or cc.p(150, 48))
		end

		var_105_0._name:setPosition(arg_105_0._isController and cc.p(lc.w(var_105_0) - 210, lc.h(var_105_0) - 30) or cc.p(210, 30))
		var_105_0._frame3:setSpriteFrame(arg_105_0._isController and "bat_avatar_bg_04" or "bat_avatar_bg_03")

		local var_105_3 = arg_105_0._isController and cc.p(lc.w(var_105_0) - lc.w(var_105_0._avatar) / 2, lc.h(var_105_0) - lc.h(var_105_0._avatar) / 2) or cc.p(lc.w(var_105_0._avatar) / 2, lc.h(var_105_0._avatar) / 2)

		var_105_0._avatar:setPosition(var_105_3)
		var_105_0._avatarPos = var_105_3

		local var_105_4 = arg_105_0._isController and cc.p(220, 40) or cc.p(90, 104)

		arg_105_0._pHpLabel:setPosition(var_105_4)
		arg_105_0._pile:setPosition(cc.p(not arg_105_0._isController and ClientView.SCR_W - 60 or 60, not arg_105_0._isController and 40 or ClientView.SCR_H - 40))

		if arg_105_0._player._playerType == BattleData.PlayerType.observe then
			var_105_0._hideBtn:setPosition(cc.p(lc.right(arg_105_0._pile) + 40, lc.y(arg_105_0._pile)))
			var_105_0._hideBtn:setVisible(false)
		elseif arg_105_0._player._opponent._playerType == BattleData.PlayerType.observe then
			var_105_0._hideBtn:setPosition(cc.p(lc.left(arg_105_0._pile) - 40, lc.y(arg_105_0._pile)))
			var_105_0._hideBtn:setVisible(true)
		end
	end

	-- Giữ nguyên tỉ lệ dương (không lật ngược Y text/label) và hoán đổi vị trí mộ/bài hiếm
	if arg_105_0._pRareLabel then
		arg_105_0._pRareLabel:setScaleY(math.abs(arg_105_0._pRareLabel:getScaleY()))
		arg_105_0._pRareLabel:setPosition(isBottom and var_0_0.Pos.attacker_rare or var_0_0.Pos.defender_rare)
	end
	if arg_105_0._pGraveLabel then
		arg_105_0._pGraveLabel:setScaleY(math.abs(arg_105_0._pGraveLabel:getScaleY()))
		arg_105_0._pGraveLabel:setPosition(isBottom and var_0_0.Pos.attacker_grave or var_0_0.Pos.defender_grave)
	end

	-- Cập nhật tọa độ ô đặt bài úp / bẫy
	local var_2_20 = isBottom and var_0_0.Pos.attacker_cover or var_0_0.Pos.defender_cover
	local var_2_21 = var_0_0.Pos.cover_offset
	arg_105_0._coverPos = arg_105_0._coverPos or {}
	for iter_2_0 = 1, Data.MAX_CARD_COUNT_ON_COVER do
		arg_105_0._coverPos[iter_2_0] = cc.p(var_2_20.x + var_2_21.width * ((iter_2_0 - 1) % 2), var_2_20.y + var_2_21.height * math.floor((iter_2_0 - 1) / 2) * (isBottom and -1 or 1))
		local covCard = arg_105_0._pCoverCards and arg_105_0._pCoverCards[iter_2_0]
		if covCard then
			covCard._default._position = arg_105_0._coverPos[iter_2_0]
			covCard:setPosition(covCard._default._position)
		end
	end

	-- Cập nhật thẻ bài trong mộ
	if arg_105_0._pGraveCards then
		local gravePos = isBottom and var_0_0.Pos.attacker_grave or var_0_0.Pos.defender_grave
		for _, gCard in ipairs(arg_105_0._pGraveCards) do
			if gCard then
				gCard._default._position = gravePos
				gCard:setPosition(gravePos)
			end
		end
	end

	-- Cập nhật thẻ bài Extra Deck
	if arg_105_0._pRareCards then
		local rarePos = isBottom and var_0_0.Pos.attacker_rare or var_0_0.Pos.defender_rare
		for _, rCard in ipairs(arg_105_0._pRareCards) do
			if rCard and rCard.setPosition then
				rCard._default = rCard._default or {}
				rCard._default._position = rarePos
				rCard:setPosition(rarePos)
			end
		end
	end

	-- Cập nhật gem stones
	if arg_105_0._gemStones then
		local gems = isBottom and var_0_0.Pos.attacker_gems or var_0_0.Pos.defender_gems
		for iter_2_1 = 1, 3 do
			if arg_105_0._gemStones[iter_2_1] and gems[iter_2_1] then
				arg_105_0._gemStones[iter_2_1]:setPosition(gems[iter_2_1])
			end
		end
	end
end

function var_0_0.clear(arg_106_0)
	arg_106_0:resetCardSprites()
	if arg_106_0._avatarFrame and arg_106_0._avatarFrame:getParent() then
		arg_106_0._avatarFrame:removeFromParent()
	end
	if arg_106_0._pile and arg_106_0._pile:getParent() then
		arg_106_0._pile:removeFromParent()
	end
	if arg_106_0._pGraveLabel and arg_106_0._pGraveLabel:getParent() then
		arg_106_0._pGraveLabel:removeFromParent()
	end
	if arg_106_0._pRareLabel and arg_106_0._pRareLabel:getParent() then
		arg_106_0._pRareLabel:removeFromParent()
	end
	if arg_106_0._gemStones then
		for _, gem in ipairs(arg_106_0._gemStones) do
			if gem and gem:getParent() then gem:removeFromParent() end
		end
	end
	if arg_106_0._boardLockIcons then
		for _, lock in ipairs(arg_106_0._boardLockIcons) do
			if lock and lock:getParent() then lock:removeFromParent() end
		end
	end
	if arg_106_0._pAtkLabel and arg_106_0._pAtkLabel:getParent() then
		arg_106_0._pAtkLabel:removeFromParent()
	end
end

function var_0_0.uiRandomTable(arg_107_0, arg_107_1, arg_107_2)
	if arg_107_1 == nil then
		return {}
	end

	local var_107_0 = {}
	local var_107_1 = #arg_107_1

	if var_107_1 < arg_107_2 then
		for iter_107_0 = 1, var_107_1 do
			table.insert(var_107_0, arg_107_1[iter_107_0])
		end
	else
		local var_107_2 = {}

		for iter_107_1 = 1, arg_107_2 do
			local var_107_3 = math.min(math.floor(math.random() * var_107_1 + 1), var_107_1)

			while true do
				if var_107_2[var_107_3] ~= true then
					var_107_2[var_107_3] = true

					table.insert(var_107_0, arg_107_1[var_107_3])

					break
				else
					var_107_3 = var_107_3 % var_107_1 + 1
				end
			end
		end
	end

	return var_107_0
end

function var_0_0.initBoardRects(arg_108_0)
	local var_108_0 = arg_108_0._isController and {
		3,
		4,
		2,
		5,
		1
	} or {
		3,
		2,
		4,
		1,
		5
	}
	local var_108_1 = {}
	local var_108_2 = lc.ch(arg_108_0._battleUi._battleFrame) + (arg_108_0._isController and -148 or 148)

	for iter_108_0 = 1, Data.MAX_CARD_COUNT_ON_BOARD do
		local var_108_3 = lc.createSprite("battle_board_large_01")

		lc.addChildToPos(arg_108_0._battleUi._battleFrame, var_108_3, cc.p(98 + var_108_0[iter_108_0] * 176, var_108_2))

		var_108_1[iter_108_0] = var_108_3
	end

	arg_108_0._largeRects = var_108_1

	local var_108_4 = lc.createSprite(arg_108_0._isController and "battle_ex" or "battle_ex_2")

	lc.addChildToPos(arg_108_0._battleUi._battleFrame, var_108_4, cc.p(lc.x(var_108_1[2]), lc.ch(arg_108_0._battleUi._battleFrame)))

	arg_108_0._exRect = var_108_4

	local var_108_5 = {}
	local var_108_6 = arg_108_0._isController and 94 or -94
	local var_108_7 = arg_108_0._isController and -64 or 64

	for iter_108_1 = 1, 2 do
		local var_108_8 = lc.createSprite("battle_board_small_01")

		lc.addChildToPos(arg_108_0._battleUi._battleFrame, var_108_8, cc.p(lc.x(var_108_1[2]), lc.y(var_108_1[2]) + (iter_108_1 == 1 and var_108_6 or var_108_7)))

		var_108_5[iter_108_1 == 1 and 6 or 2] = var_108_8
	end

	arg_108_0._smallRects = var_108_5
end

function var_0_0.switchBoard(arg_109_0, arg_109_1)
	if arg_109_0._isExBoard == arg_109_1 then
		return
	end
	arg_109_0._isExBoard = arg_109_1

	arg_109_0._exRect:setVisible(arg_109_1)
	arg_109_0._largeRects[2]:setVisible(arg_109_1)
	arg_109_0._smallRects[2]:setVisible(not arg_109_1)
	arg_109_0._smallRects[6]:setVisible(not arg_109_1)

	for iter_109_0 = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
		if arg_109_0._pBoardCards[iter_109_0] ~= nil then
			arg_109_0._pBoardCards[iter_109_0]._pCardArea:setScale((iter_109_0 == 2 or iter_109_0 == 6) and not arg_109_1 and CardSprite.Scale.normal_small or CardSprite.Scale.normal)
			arg_109_0._pBoardCards[iter_109_0]:setPosition(arg_109_0:calBoardCardPos(arg_109_0._pBoardCards[iter_109_0]))
		end
	end

	arg_109_0:refreshBoardRectsColor()
	arg_109_0._opponentUi:refreshBoardRectsColor()
end

function var_0_0.refreshBoardRectsColor(arg_110_0)
	for iter_110_0 = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
		if arg_110_0._largeRects[iter_110_0] then
			arg_110_0._largeRects[iter_110_0]:setSpriteFrame(arg_110_0._player._linkPos[iter_110_0] and "battle_board_large_02" or "battle_board_large_01")
		end

		if arg_110_0._smallRects[iter_110_0] then
			arg_110_0._smallRects[iter_110_0]:setSpriteFrame(arg_110_0._player._linkPos[iter_110_0] and "battle_board_small_02" or "battle_board_small_01")
		end
	end
end

return var_0_0
