local var_0_0 = PlayerBattle

function var_0_0.changeCardStatus(arg_1_0, arg_1_1, arg_1_2, arg_1_3, arg_1_4, arg_1_5)
	local origDestStatus = arg_1_3
	if arg_1_1 ~= nil then
		arg_1_1._origDestStatus = origDestStatus
	end
	if (arg_1_1._type == Data.CardType.magic or arg_1_1._type == Data.CardType.trap) and arg_1_3 == BattleData.CardStatus.board then
		arg_1_3 = BattleData.CardStatus.grave
	end

	if arg_1_1._type == Data.CardType.rare and arg_1_3 ~= BattleData.CardStatus.board and arg_1_3 ~= BattleData.CardStatus.grave and arg_1_3 ~= BattleData.CardStatus.leave then
		arg_1_3 = BattleData.CardStatus.rare
	end

	if (arg_1_1._infoId == 12324 or arg_1_1:hasSkillFast(14700)) and arg_1_3 ~= BattleData.CardStatus.board then
		arg_1_1._htAtk = nil
		arg_1_1._maxAtk = 0
		arg_1_1._atk = 0
	end

	if arg_1_3 == BattleData.CardStatus.grave and (not arg_1_1._isTroopCard or arg_1_1._owner:hasBattleCardsBySkillFast("B", 6046) or not arg_1_1._owner._opponent._isSkillDisabled and arg_1_1._owner._opponent:hasBattleCardsBySkillFast("B", 6046) or not arg_1_1._owner._opponent._isSkillDisabled and arg_1_1._owner._opponent:hasBattleCardsByCanCastMonsterSkillFast("B", 2707) or arg_1_1:isMonsterRare() and arg_1_1._owner._opponent:hasBattleCardsByCanCastMonsterSkillFast("S", 8129) and #B.filterUniqueInfoIdCards(arg_1_1._owner._opponent:getBattleCardsByInfoIdGroup("B", Data._skillInfo[8129]._refCards)) >= 3) then
		arg_1_3 = BattleData.CardStatus.leave
	elseif arg_1_3 == BattleData.CardStatus.grave and arg_1_2 == BattleData.CardStatus.board and B and B.isAnyMonster and B.isAnyMonster(arg_1_1) then
		local tdnCardOwner = arg_1_1._owner or arg_1_0
		if tdnCardOwner and tdnCardOwner._opponent and B.hasActiveTuDoNamHoangTuyenChi and B.hasActiveTuDoNamHoangTuyenChi(tdnCardOwner._opponent) then
			arg_1_3 = BattleData.CardStatus.leave
		end
	elseif arg_1_2 == BattleData.CardStatus.board and (arg_1_3 == BattleData.CardStatus.hand or arg_1_3 == BattleData.CardStatus.pile) and not arg_1_1._isTroopCard then
		arg_1_3 = arg_1_1._type == Data.CardType.rare and BattleData.CardStatus.rare or BattleData.CardStatus.leave
	end

	if (arg_1_4 == BattleData.CardStatusVal.x2gl_cost or arg_1_4 == BattleData.CardStatusVal.x2gl_oppo_cost) and arg_1_2 == BattleData.CardStatus.board and (arg_1_1:hasSkillFast(3210) or arg_1_1:hasSkillFast(13975) or arg_1_1._infoId == 40730 or arg_1_1:hasSkillFast(14719) or arg_1_1._infoId == 12327) then
		arg_1_3 = BattleData.CardStatus.leave
	end

	if arg_1_2 ~= BattleData.CardStatus.leave and arg_1_3 == BattleData.CardStatus.grave and (arg_1_1:hasSkillFast(3210) or arg_1_1:hasSkillFast(13975) or arg_1_1._infoId == 40730 or arg_1_1:hasSkillFast(14719) or arg_1_1._infoId == 12327) then
		arg_1_3 = BattleData.CardStatus.leave
	end

	-- Bức tranh kiếm thần (30632 / 20847): Khi từ trên sân vào Mộ, bị loại bỏ (và đánh dấu nếu bị đối phương phá hủy để kích hoạt 20846)
	if B and B.isMucThanKy30632Card and B.isMucThanKy30632Card(arg_1_1) then
		if B.markMucThanKy30632DestroyByOppoIfApplicable then
			B.markMucThanKy30632DestroyByOppoIfApplicable(arg_1_0, arg_1_1, arg_1_2, origDestStatus, arg_1_4, arg_1_5)
		end
		if B.shouldRedirectMucThanKy30632ToLeave and B.shouldRedirectMucThanKy30632ToLeave(arg_1_1, arg_1_2, arg_1_3) then
			arg_1_3 = BattleData.CardStatus.leave
		end
		if arg_1_3 == BattleData.CardStatus.hand or arg_1_3 == BattleData.CardStatus.pile or arg_1_3 == BattleData.CardStatus.cover or arg_1_3 == BattleData.CardStatus.rare then
			arg_1_1._kiemKhaiHoangSelfBanishing = nil
			arg_1_1._kiemKhaiHoangResolved30632 = nil
			arg_1_1._pendingDestroyByOppo30632 = nil
			arg_1_1._pendingDestroyByOppoOwner30632 = nil
			arg_1_1._pendingKiemKhaiHoang30632 = nil
		end
	end
	if B and B.isQuyTac30633Card and B.isQuyTac30633Card(arg_1_1) and B.markQuyTac30633LeaveByOppoIfApplicable then
		B.markQuyTac30633LeaveByOppoIfApplicable(arg_1_0, arg_1_1, arg_1_2, origDestStatus, arg_1_4, arg_1_5)
	end

	local has40733 = #arg_1_0:getBattleCardsByInfoId("B", 40733) > 0 or (arg_1_0._opponent and #arg_1_0._opponent:getBattleCardsByInfoId("B", 40733) > 0)
	if has40733 and arg_1_2 == BattleData.CardStatus.grave and arg_1_3 == BattleData.CardStatus.board then
		return
	end

	if not arg_1_1._isTieuBach14689Returning and not (arg_1_5 and B and B.isDauDaoNiem30634Card and B.isDauDaoNiem30634Card(arg_1_5)) then
		if B and B.trySubstituteTokenDestroy20508 and B.trySubstituteTokenDestroy20508(arg_1_0, arg_1_1, arg_1_3, arg_1_5 and arg_1_5._id, nil, arg_1_4) then
			return
		end
		if B and B.trySubstituteRadiant20704Destroy and B.trySubstituteRadiant20704Destroy(arg_1_0, arg_1_1, arg_1_3, arg_1_5 and arg_1_5._id, nil, arg_1_4) then
			return
		end
		if B and B.trySubstituteVuongLam14710Destroy and B.trySubstituteVuongLam14710Destroy(arg_1_0, arg_1_1, origDestStatus, arg_1_5 and arg_1_5._id, nil, arg_1_4) then
			return
		end
		if B and B.trySubstituteMirajane20665Destroy and B.trySubstituteMirajane20665Destroy(arg_1_0, arg_1_1, origDestStatus, arg_1_5 and arg_1_5._id, nil, arg_1_4) then
			return
		end
		if B and B.trySubstituteSelene20769Destroy and B.trySubstituteSelene20769Destroy(arg_1_0, arg_1_1, origDestStatus, arg_1_5 and arg_1_5._id, nil, arg_1_4) then
			return
		end

		local isThacSamAwakened = (arg_1_1._infoId == 40730 or arg_1_1:hasSkillFast(14719)) and (arg_1_1._tsAwakened or arg_1_1:hasSkillFast(12002) or (arg_1_1:getBuffValue(true, BattleData.PositiveType.xyzMark) or 0) == 0)
		if isThacSamAwakened and arg_1_2 == BattleData.CardStatus.board and arg_1_3 ~= BattleData.CardStatus.board then
			local isBattleKill = (arg_1_4 == BattleData.CardStatusVal.b2g_kill_by_attack)
			if not isBattleKill then
				local owner = arg_1_1._owner
				local oppo = owner and owner._opponent
				local isOppoAction = (arg_1_0 == oppo) or (arg_1_5 and arg_1_5._owner ~= owner) or (arg_1_4 == BattleData.CardStatusVal.b2g_oppo_sacrifice or arg_1_4 == BattleData.CardStatusVal.b2b_oppo_forever or arg_1_4 == BattleData.CardStatusVal.b2h_oppo or arg_1_4 == BattleData.CardStatusVal.x2gl_oppo_cost or arg_1_4 == BattleData.CardStatusVal.x2l_temp_oppo)
				if isOppoAction then
					return
				end
			end
		end
	end

	-- Hand traps for Kiếm Phá Hủy (11960, 11961, 11959)
	local function isDragonMonsterCard(c)
		if not c then return false end
		if c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare then
			local cat = c._category or (c._info and c._info._category)
			if cat == 2 or cat == Data.CardCategory.dragon then
				return true
			end
			local kw = c._keyword or (c._info and c._info._keyword)
			if kw == 39 then
				return true
			end
		end
		return false
	end

	local function getActiveHandTrap(player, infoId)
		if not player then return nil end
		local hands = player:getBattleCards("H")
		for _, c in ipairs(hands) do
			if c._infoId == infoId and not c:hasChangeStatusUnderSkill({ BattleData.CardStatus.grave, BattleData.CardStatus.leave }) then
				return c
			end
		end
		return nil
	end

	local c_owner = arg_1_1._owner or arg_1_0
	local oppo = c_owner and c_owner._opponent

	if oppo and not oppo._isSkillDisabled then
		-- 1. Card 11960: Opponent summons Dragon from Extra Deck -> discard 11960, banish summoned dragon
		if arg_1_3 == BattleData.CardStatus.board and arg_1_2 ~= BattleData.CardStatus.board and isDragonMonsterCard(arg_1_1) then
			local isExtraDeck = (arg_1_2 == BattleData.CardStatus.rare or arg_1_1:isMonsterRare() or arg_1_1._type == Data.CardType.rare)
			if isExtraDeck then
				local ht11960 = getActiveHandTrap(oppo, 11960)
				if ht11960 then
					oppo:changeCardStatus(ht11960, BattleData.CardStatus.hand, BattleData.CardStatus.grave, BattleData.CardStatusVal.h2g_drop)
					arg_1_3 = BattleData.CardStatus.leave
					arg_1_0:battleLog("[BATTLE] Hand Trap 11960: discarded to grave, banished Extra Deck dragon %d", arg_1_1._infoId)
				end
			end
		end

		-- 2. Card 11961: Opponent summons Dragon -> discard 11961, banish summoned dragon
		if arg_1_3 == BattleData.CardStatus.board and arg_1_2 ~= BattleData.CardStatus.board and isDragonMonsterCard(arg_1_1) then
			local ht11961 = getActiveHandTrap(oppo, 11961)
			if ht11961 then
				oppo:changeCardStatus(ht11961, BattleData.CardStatus.hand, BattleData.CardStatus.grave, BattleData.CardStatusVal.h2g_drop)
				arg_1_3 = BattleData.CardStatus.leave
				if arg_1_2 == BattleData.CardStatus.hand then
					arg_1_4 = BattleData.CardStatusVal.h2l_show
				end
				arg_1_0:battleLog("[BATTLE] Hand Trap 11961: discarded to grave, banished summoned dragon %d", arg_1_1._infoId)
			end
		end

		-- LABRYNTH STOVIE TORBIE (12372 / 20138): Mỗi lượt chỉ 1 lần. Khi bài này nằm trong mộ, khi đối thủ lấy bài vào tay, sẽ loại bỏ bản thân bài này và bài đối thủ vừa lấy được.
		if arg_1_3 == BattleData.CardStatus.hand and arg_1_2 ~= BattleData.CardStatus.hand then
			local isDuelRound = (arg_1_0._round and arg_1_0._round > 0) and (arg_1_0._macroStatus ~= BattleData.Status.initial_deal) and (not arg_1_1.isStatusValDeal or not arg_1_1:isStatusValDeal())
			if isDuelRound and oppo and not oppo._isSkillDisabled then
				local turnId = (arg_1_0._round or 0) * 1000 + (oppo._round or 0)
				if oppo._stovieBanishTurn ~= turnId and (oppo._castedSkillCounts[20138] or 0) == 0 then
					local stovieCard = nil
					for _, gc in ipairs(oppo:getBattleCards("G")) do
						if (gc:isInfoId(12372) or gc._infoId == 12372 or gc:hasSkillFast(20138)) and gc._status == BattleData.CardStatus.grave and gc:canChangeToLeave() then
							stovieCard = gc
							break
						end
					end
					if stovieCard then
						oppo._stovieBanishTurn = turnId
						oppo._castedSkillCounts[20138] = (oppo._castedSkillCounts[20138] or 0) + 1
						oppo:changeCardStatus(stovieCard, BattleData.CardStatus.grave, BattleData.CardStatus.leave, BattleData.CardStatusVal.g2l_self, stovieCard, 20138, 91)
						arg_1_3 = BattleData.CardStatus.leave
						if arg_1_2 == BattleData.CardStatus.pile then
							arg_1_4 = BattleData.CardStatusVal.p2l_show
						end
						if oppo.checkLabrynthGraveTriggers then
							oppo:checkLabrynthGraveTriggers(stovieCard, 20138)
						end
						arg_1_0:battleLog("[BATTLE] Labrynth Stovie Torbie (12372) banished self from grave and banished opponent added card %d!", arg_1_1._infoId)
					end
				end
			end
		end

		-- 3. Card 11959: Opponent draws Dragon -> discard 11959, banish drawn dragon
		if arg_1_2 == BattleData.CardStatus.pile and arg_1_3 == BattleData.CardStatus.hand and isDragonMonsterCard(arg_1_1) then
			local isDuelRound = (arg_1_0._round and arg_1_0._round > 0) and (arg_1_0._macroStatus ~= BattleData.Status.initial_deal) and (not arg_1_1.isStatusValDeal or not arg_1_1:isStatusValDeal())
			if isDuelRound then
				local ht11959 = getActiveHandTrap(oppo, 11959)
				if ht11959 then
					oppo:changeCardStatus(ht11959, BattleData.CardStatus.hand, BattleData.CardStatus.grave, BattleData.CardStatusVal.h2g_drop)
					arg_1_3 = BattleData.CardStatus.leave
					arg_1_4 = BattleData.CardStatusVal.p2l_show
					arg_1_0:battleLog("[BATTLE] Hand Trap 11959: discarded to grave, banished drawn dragon %d", arg_1_1._infoId)
				end
			end
		end

		-- Paleozoic Leanchoilia (30628 / 20805): Khi nam tren tay, doi phuong rut bai bang hieu qua -> hy sinh ban than, dua la bai doi phuong vua rut vao mo
		if arg_1_2 == BattleData.CardStatus.pile and arg_1_3 == BattleData.CardStatus.hand and B and B.tryTriggerPaleoLeanchoilia20805OnOppoEffectDraw then
			local ok20805, ht20805 = B.tryTriggerPaleoLeanchoilia20805OnOppoEffectDraw(arg_1_0, arg_1_1, arg_1_2, arg_1_3, arg_1_4, arg_1_5)
			if ok20805 then
				arg_1_3 = BattleData.CardStatus.grave
				arg_1_4 = BattleData.CardStatusVal.p2g_fast
				if ht20805 then
					arg_1_5 = ht20805
				end
			end
		end

		-- Fox (12348 / skill 14821): Khi lá bài này trên tay phe ta, đối phương rút được quái "thường" lên tay sẽ kích hoạt: triệu hồi đặc biệt lá bài này lên sân trong thế phòng thủ, đưa lá bài đối phương vừa rút được lên tay phe ta.
		if arg_1_2 == BattleData.CardStatus.pile and arg_1_3 == BattleData.CardStatus.hand and (arg_1_1:isNormalMonster() or (arg_1_1:isMonster() and not arg_1_1:isMonsterRare() and (arg_1_1:isNormal() or (arg_1_1._info and arg_1_1._info._type == Data.MonsterType.normal)))) then
			local isDuelRound = (arg_1_0._round and arg_1_0._round > 0) and (arg_1_0._macroStatus ~= BattleData.Status.initial_deal)
			if isDuelRound and not oppo._isSummonDisabled and not oppo._isSpecialSummonDisabled then
				local fox = getActiveHandTrap(oppo, 12348)
				if fox and oppo:canSpecialSummon(fox) and oppo:getEmptyBoardPos(fox) ~= nil then
					local ePos = oppo:getEmptyBoardPos(fox)
					if ePos then
						fox._saved._pos = ePos
						fox._positiveStatus[BattleData.PositiveType.defendPosture] = true
						fox._actionIndex = 1
						oppo:changeCardStatus(fox, BattleData.CardStatus.hand, BattleData.CardStatus.board, BattleData.CardStatusVal.h2b_def)
						arg_1_1._owner = oppo
						arg_1_0:battleLog("[BATTLE] Fox (12348) intercepted normal monster %d to allied hand!", arg_1_1._infoId)
					end
				end
			end
		end
	end

	if arg_1_1 and (arg_1_3 == BattleData.CardStatus.hand or arg_1_3 == BattleData.CardStatus.cover or arg_1_3 == BattleData.CardStatus.pile) then
		arg_1_1._negatedByNamCham20616 = nil
	end
	local oppo = arg_1_0._opponent
	if oppo and not oppo._isSkillDisabled and not oppo._isMonsterSkillDisabled and arg_1_1 and (arg_1_1._type == Data.CardType.magic or arg_1_1._type == Data.CardType.trap) then
		if B and B.shouldNamCham20616InterceptOnStatusChange then
			local ncCard = B.shouldNamCham20616InterceptOnStatusChange(arg_1_0, oppo, arg_1_1, arg_1_2, arg_1_3, arg_1_4)
			if ncCard then
				arg_1_1._negatedByNamCham20616 = true
				arg_1_3 = BattleData.CardStatus.grave
				arg_1_4 = (arg_1_2 == BattleData.CardStatus.grave) and BattleData.CardStatusVal.g2g_oppo or BattleData.CardStatusVal.x2g_oppo
				arg_1_5 = ncCard
			end
		end
	end

	local skipDauDaoNiemDraw = arg_1_1 and arg_1_1._isDauDaoNiemDraw
	if arg_1_1 then
		arg_1_1._isDauDaoNiemDraw = nil
	end
	if not skipDauDaoNiemDraw and arg_1_2 == BattleData.CardStatus.pile and arg_1_3 == BattleData.CardStatus.hand and arg_1_0._macroStatus ~= BattleData.Status.initial_deal and not arg_1_0._isTurnStartDealTransition then
		if (arg_1_0._round or 0) > 0 and B and B.recordAndCheckDuaHauBang20608ExtraDraw and B.recordAndCheckDuaHauBang20608ExtraDraw(arg_1_0) == false then
			return
		end
		if B and B.tryTriggerEsChiChiEmEm20941OnOppoEffectDraw then
			local ok20941, esSrc20941 = B.tryTriggerEsChiChiEmEm20941OnOppoEffectDraw(arg_1_0, arg_1_1, arg_1_2, arg_1_3, arg_1_4, arg_1_5)
			if ok20941 then
				arg_1_3 = BattleData.CardStatus.grave
				arg_1_4 = BattleData.CardStatusVal.p2g_fast
				if esSrc20941 then
					arg_1_5 = esSrc20941
				end
			end
		end
		if (arg_1_0._round or 0) > 0 and arg_1_3 == BattleData.CardStatus.hand and B and B.tryNamCham20618InterceptDraw then
			local ncDrawCard = B.tryNamCham20618InterceptDraw(arg_1_0, arg_1_1, arg_1_4, arg_1_5)
			if ncDrawCard then
				arg_1_4 = BattleData.CardStatusVal.p2h_oppo
				arg_1_5 = ncDrawCard
			end
		end
	end

	local var_1_0 = {
		_card = arg_1_1,
		_sourceStatus = arg_1_2,
		_destStatus = arg_1_3,
		_statusVal = arg_1_4,
		_triggerCard = arg_1_5
	}
	local var_1_1 = arg_1_0:getActionPlayer()

	table.insert(var_1_1._cardStatusToChange, var_1_0)

	-- Shin - buồn ngủ (12368 / 20123): 1 lượt 1 lần, khi đối phương rút bài lên tay, triệu hồi đặc biệt lá bài này lên sân đối phương, đối phương rút 1 lá.
	if arg_1_2 == BattleData.CardStatus.pile and arg_1_3 == BattleData.CardStatus.hand and not arg_1_0._recursingShinNgu and oppo and not oppo._isSkillDisabled then
		local isDuelRound = (arg_1_0._round and arg_1_0._round > 0) and (arg_1_0._macroStatus ~= BattleData.Status.initial_deal)
		if isDuelRound and not oppo._isSummonDisabled and not oppo._isSpecialSummonDisabled then
			local turnId = (arg_1_0._round or 0) * 1000 + (oppo._round or 0)
			if oppo._castedShinNguTurn ~= turnId and #arg_1_0:getBoardCards() < Data.MAX_CARD_COUNT_ON_BOARD then
				local nguCard = getActiveHandTrap(oppo, 12368)
				if nguCard and arg_1_0:getEmptyBoardPos(nguCard) ~= nil then
					oppo._castedShinNguTurn = turnId
					oppo._castedSkillCounts[20123] = 1
					arg_1_0._recursingShinNgu = true
					oppo:changeCardStatus(nguCard, BattleData.CardStatus.hand, BattleData.CardStatus.board, BattleData.CardStatusVal.h2b_oppo_special, nguCard)
					for _, pCard in ipairs(arg_1_0._pileCards or {}) do
						if pCard ~= arg_1_1 and pCard._status == BattleData.CardStatus.pile then
							local alreadyQueued = false
							local actP = arg_1_0:getActionPlayer()
							for _, item in ipairs((actP and actP._cardStatusToChange) or {}) do
								if item._card == pCard then
									alreadyQueued = true
									break
								end
							end
							if not alreadyQueued then
								arg_1_0:changeCardStatus(pCard, BattleData.CardStatus.pile, BattleData.CardStatus.hand, BattleData.CardStatusVal.p2h_draw, nguCard)
								break
							end
						end
					end
					arg_1_0._recursingShinNgu = false
					arg_1_0:battleLog("[BATTLE] Shin - buon ngu (12368) triggered on opponent draw!")
				end
			end
		end
	end

	if arg_1_1:isMonsterRare() and arg_1_2 == BattleData.CardStatus.board and arg_1_3 ~= BattleData.CardStatus.board then
		local var_1_2 = {}

		for iter_1_0 = 1, #arg_1_1._binds do
			var_1_2[#var_1_2 + 1] = arg_1_1._binds[iter_1_0]

			arg_1_1._binds[iter_1_0]:removeBind(arg_1_1)

			if arg_1_1._binds[iter_1_0]:hasSkillFast(7097) then
				arg_1_1._binds[iter_1_0]._mark7097 = arg_1_1
			end

			if arg_1_1._binds[iter_1_0]:hasSkillFast(4690) then
				arg_1_1._binds[iter_1_0]._mark4690 = true
			end

			if arg_1_1._binds[iter_1_0]:hasSkillFast(4842) then
				arg_1_1._binds[iter_1_0]._mark4842 = true
			end

			if arg_1_1._binds[iter_1_0]:hasSkillFast(4847) then
				arg_1_1._binds[iter_1_0]._mark4847 = true
			end
		end

		arg_1_1:removeBinds()

		arg_1_1._prevBindCards = var_1_2

		for iter_1_1 = 1, #var_1_2 do
			local var_1_3 = var_1_2[iter_1_1]

			if B.isAlive(var_1_3) and not var_1_3:hasChangeStatusUnderSkill({
				BattleData.CardStatus.grave,
				BattleData.CardStatus.leave
			}) then
				if ((arg_1_4 == BattleData.CardStatusVal.b2g_sacrifice or arg_1_4 == BattleData.CardStatusVal.b2g_oppo_sacrifice or arg_1_4 == BattleData.CardStatusVal.b2g_sync_sacrifice or arg_1_4 == BattleData.CardStatusVal.b2g_link_sacrifice or arg_1_4 == BattleData.CardStatusVal.b2g_summon_sacrifice) and var_1_3:hasSkillFast(7066) or arg_1_3 == BattleData.CardStatus.hand and var_1_3:hasSkills({
					7108,
					7111
				}) or arg_1_4 == BattleData.CardStatusVal.b2g_sync_sacrifice and var_1_3:hasSkillFast(4477)) and #var_1_3._owner:filterCanChangeToHandCards({
					var_1_3
				}) > 0 then
					arg_1_0:changeCardStatus(var_1_3, var_1_3._status, BattleData.CardStatus.hand)
				else
					arg_1_0:changeCardStatus(var_1_3, var_1_3._status, BattleData.CardStatus.grave)
				end
			end
		end
	elseif (arg_1_1._type == Data.CardType.magic or arg_1_1._type == Data.CardType.trap) and arg_1_2 == BattleData.CardStatus.show and arg_1_3 ~= BattleData.CardStatus.show then
		local var_1_4 = arg_1_1._binds[1]

		if B.isAlive(var_1_4) then
			arg_1_1._prevBindCard = var_1_4

			arg_1_1:removeBind(var_1_4)
			var_1_4:removeBind(arg_1_1)
		else
			arg_1_1._prevBindCard = nil
		end
	elseif arg_1_1._type == Data.CardType.magic and arg_1_3 == BattleData.CardStatus.field then
		if arg_1_1._infoId == 21134 or arg_1_1:hasSkillFast(7836) then
			arg_1_1._mark7836_triggered = nil
		end
		local var_1_5 = arg_1_1._owner._fieldCard

		if var_1_5 ~= nil and var_1_5 ~= arg_1_1 then
			arg_1_0:changeCardStatus(var_1_5, var_1_5._status, BattleData.CardStatus.grave, BattleData.CardStatusVal.d2g_replace)
		end
	end
end

function var_0_0.changeEvent(arg_2_0, arg_2_1, arg_2_2)
	local var_2_0 = {
		_event = arg_2_1,
		_type = arg_2_2
	}
	local var_2_1 = arg_2_0:getActionPlayer()

	table.insert(var_2_1._eventToChange, var_2_0)
end

function var_0_0.removeCardFromRare(arg_3_0, arg_3_1)
	if arg_3_1._statusVal == BattleData.CardStatusVal.r2b_oppo then
		arg_3_1._owner:removeCardToOppo(arg_3_1)
	end

	table.remove(arg_3_0._rareCards, arg_3_1._pos)

	for iter_3_0 = 1, #arg_3_0._rareCards do
		arg_3_0._rareCards[iter_3_0]._pos = iter_3_0
	end

	arg_3_1:saveAndReset()
end

function var_0_0.removeCardFromPile(arg_4_0, arg_4_1)
	if arg_4_1._statusVal == BattleData.CardStatusVal.x2g_oppo or arg_4_1._statusVal == BattleData.CardStatusVal.x2l_temp_oppo or arg_4_1._statusVal == BattleData.CardStatusVal.x2gl_oppo_cost or arg_4_1._statusVal == BattleData.CardStatusVal.p2h_oppo or (arg_4_1._saved and (arg_4_1._saved._toOppoPile20898 or arg_4_1._saved._toOppoBoard20904)) then
		if arg_4_1._saved then
			arg_4_1._saved._toOppoPile20898 = nil
			arg_4_1._saved._toOppoBoard20904 = nil
		end
		arg_4_1._owner:removeCardToOppo(arg_4_1)
	end

	arg_4_1._fromPilePos = arg_4_1._pos

	if arg_4_0._pileReorder ~= nil then
		for iter_4_0 = 1, #arg_4_0._pileReorder do
			local var_4_0 = arg_4_0._pileReorder[iter_4_0]

			arg_4_0._pileCards[iter_4_0] = var_4_0
			arg_4_0._pileCards[iter_4_0]._pos = iter_4_0
		end

		arg_4_0._pileReorder = nil
	end

	for iter_4_1 = 1, #arg_4_0._pileCards do
		if arg_4_0._pileCards[iter_4_1]._id == arg_4_1._id then
			table.remove(arg_4_0._pileCards, iter_4_1)

			break
		end
	end

	for iter_4_2 = 1, #arg_4_0._pileCards do
		arg_4_0._pileCards[iter_4_2]._pos = iter_4_2
	end

	arg_4_1:saveAndReset()
end

function var_0_0.removeCardFromHand(arg_5_0, arg_5_1)
	if arg_5_1._statusVal == BattleData.CardStatusVal.h2b_oppo_normal or arg_5_1._statusVal == BattleData.CardStatusVal.h2b_oppo_special or arg_5_1._statusVal == BattleData.CardStatusVal.h2b_oppo_special_def or arg_5_1._statusVal == BattleData.CardStatusVal.h2h_oppo or arg_5_1._statusVal == BattleData.CardStatusVal.h2p_oppo or arg_5_1._statusVal == BattleData.CardStatusVal.x2g_oppo or arg_5_1._statusVal == BattleData.CardStatusVal.x2l_temp_oppo or arg_5_1._statusVal == BattleData.CardStatusVal.x2gl_oppo_cost then
		arg_5_1._owner:removeCardToOppo(arg_5_1)
	end

	local remPos = arg_5_1._pos

	if arg_5_0._handCards[remPos] ~= arg_5_1 then
		remPos = nil

		for i, hc in ipairs(arg_5_0._handCards) do
			if hc == arg_5_1 then
				remPos = i

				break
			end
		end
	end

	if remPos then
		table.remove(arg_5_0._handCards, remPos)
	end

	for iter_5_0 = 1, #arg_5_0._handCards do
		arg_5_0._handCards[iter_5_0]._pos = iter_5_0
	end

	arg_5_1._mark13537 = nil
	arg_5_1._mark13680 = nil

	arg_5_1:saveAndReset()

	if B and B.refreshPtbd20621Auras then
		B.refreshPtbd20621Auras(arg_5_0)
	end

	arg_5_1._mark7750 = nil
	arg_5_1._mark14203 = nil
	arg_5_1._mark14278 = nil
end

function var_0_0.removeCardFromBoard(arg_6_0, arg_6_1)
	if arg_6_1 then
		arg_6_1._lastBoardAtk20844 = (arg_6_1.getAtk and arg_6_1:getAtk()) or arg_6_1._atk or arg_6_1._maxAtk or 0
	end
	if B and B.tryTriggerZeref20456OnLeaveBoard then
		B.tryTriggerZeref20456OnLeaveBoard(arg_6_0, arg_6_1)
	end
	if B and B.tryTriggerTranscendent20496OnLeaveBoard then
		B.tryTriggerTranscendent20496OnLeaveBoard(arg_6_0, arg_6_1)
	end
	if B and B.tryTriggerFlo40731OnLeaveBoard then
		B.tryTriggerFlo40731OnLeaveBoard(arg_6_0, arg_6_1)
	end
	if B and B.tryTriggerMje20687OnLeaveBoard then
		B.tryTriggerMje20687OnLeaveBoard(arg_6_0, arg_6_1)
	end
	arg_6_1._mje20687LeaveHandled = nil
	arg_6_1._mje20682AtkBonus = nil
	arg_6_1._mje20682Turn = nil
	arg_6_1._mje20688AtkBonus = nil
	arg_6_1._admin20691AtkBonus = nil
	arg_6_1._admin20691Turn = nil
	arg_6_1._maliss20711SummonTurn = nil
	arg_6_1._maliss20720SummonTurn = nil
	arg_6_1._maliss20722SummonTurn = nil
	arg_6_1._maliss20726DoubleAtk = nil
	arg_6_1._maliss20726DoubleBonus = nil
	if B and B.isMalissCard and B.isMalissCard(arg_6_1) and B.refreshRedRansom20719BoardStats then
		B.refreshRedRansom20719BoardStats(arg_6_0)
	end
	arg_6_1._thanhthuyEnterDone = nil
	arg_6_1._diaLiet20510Done = nil
	arg_6_1._thuthanEnterDone = nil
	arg_6_1._hongDiep20781EnterDone = nil
	arg_6_1._hongDiep20782AtkZeroExpireSum = nil
	arg_6_1._thanhSuong20863EnterDone = nil
	arg_6_1._bachPhamUsedThanhThuy40810 = nil
	arg_6_1._bachPham20878Applied = nil
	arg_6_1._bachPham20878AtkBonus = nil
	arg_6_1._es40853MatAtkSum = nil
	arg_6_1._es40853EsLinkCount = nil
	arg_6_1._es40853_20931AtkBonus = nil
	arg_6_1._es40853_20932Applied = nil
	arg_6_1._es40853_20933Applied = nil
	arg_6_1._es40854LinkAtkBonusSum = nil
	arg_6_1._es40854_20936AtkBonus = nil
	arg_6_1._es40854_20936Applied = nil
	if B and arg_6_1._destStatus ~= BattleData.CardStatus.board then
		if B.onTrickStar40846LeaveBoard then
			B.onTrickStar40846LeaveBoard(arg_6_0, arg_6_1)
		end
		if B.onTrickStar40847LeaveBoard then
			B.onTrickStar40847LeaveBoard(arg_6_0, arg_6_1)
		end
		if B.onEsDanChu40853LeaveBoard then
			B.onEsDanChu40853LeaveBoard(arg_6_0, arg_6_1)
		end
		if B.onEsChiChiEmEm40854LeaveBoard then
			B.onEsChiChiEmEm40854LeaveBoard(arg_6_0, arg_6_1)
		end
		if arg_6_1._es40854_20937ExpireSum ~= nil and B.expireEsChiChiEmEm20937ShieldsOnCard then
			B.expireEsChiChiEmEm20937ShieldsOnCard(arg_6_1, arg_6_0, true)
		end
		if arg_6_1._maliss40830GrantedShields then
			for _, gsid in ipairs(arg_6_1._maliss40830GrantedShields) do
				if arg_6_1.removeSkill then
					arg_6_1:removeSkill(gsid, BattleData.SkillProvider.given)
				end
				local st = B.getShieldTypeBySkillId and B.getShieldTypeBySkillId(gsid, false) or nil
				if st and arg_6_1._positiveStatus then
					arg_6_1._positiveStatus[st] = false
				end
			end
			arg_6_1._maliss40830GrantedShields = nil
		end
	end
	if arg_6_1._saved then
		arg_6_1._saved._bachPhamUsedThanhThuy40810 = nil
		arg_6_1._saved._es40853MatAtkSum = nil
		arg_6_1._saved._es40853EsLinkCount = nil
		arg_6_1._saved._es40854LinkAtkBonusSum = nil
	end
	if arg_6_1._thanhSuong20862ExpireSum ~= nil and arg_6_1._destStatus ~= BattleData.CardStatus.board then
		if B and B.expireThanhSuong20862ShieldsOnCard then
			B.expireThanhSuong20862ShieldsOnCard(arg_6_1, arg_6_0, true)
		end
	end
	arg_6_1._thienVanTu20886LockTurn = nil
	if arg_6_1._thienVanTu20883ExpireSum ~= nil and arg_6_1._destStatus ~= BattleData.CardStatus.board then
		if B and B.expireThienVanTu20883ShieldsOnCard then
			B.expireThienVanTu20883ShieldsOnCard(arg_6_1, arg_6_0, true)
		end
	end
	if (arg_6_1._infoId == 12459 or (arg_6_1.isInfoId and arg_6_1:isInfoId(12459))) and arg_6_1._destStatus ~= BattleData.CardStatus.board then
		if B and B.expireD4C20777TurnShields then
			B.expireD4C20777TurnShields(arg_6_1, arg_6_0, true)
		else
			for _, gsid in ipairs({ 9348, 13033, 2794, 12001, 12002, 12003, 12004, 12006 }) do
				arg_6_1:removeSkill(gsid, BattleData.SkillProvider.given)
			end
		end
		arg_6_1._d4cEnterShieldsDone = nil
		arg_6_1._d4cEnter12445Done = nil
	end
	if B and B.markThanhThuy20511OnRemoveFromBoard then
		B.markThanhThuy20511OnRemoveFromBoard(arg_6_0, arg_6_1)
	end
	if B and B.markDaoHuyenTamMa14660OnRemoveFromBoard then
		B.markDaoHuyenTamMa14660OnRemoveFromBoard(arg_6_0, arg_6_1)
	end
	local tbController = arg_6_1._controlledByTieuBachCard
	if tbController and (arg_6_0 == tbController._owner or arg_6_1._destStatus ~= BattleData.CardStatus.board) then
		if tbController._tieuBachStolenTarget == arg_6_1 then
			tbController._tieuBachStolenTarget = nil
		end
		arg_6_1._controlledByTieuBachCard = nil
	end
	if B and B.returnTieuBach14689ControlledOnLeaveBoard then
		B.returnTieuBach14689ControlledOnLeaveBoard(arg_6_0, arg_6_1)
	end
	local var_6_0 = arg_6_1._statusVal == BattleData.CardStatusVal.b2b_oppo_once or arg_6_1._statusVal == BattleData.CardStatusVal.b2b_oppo_once_attack_frozen or arg_6_1._statusVal == BattleData.CardStatusVal.b2h_oppo_once
	local var_6_1 = arg_6_1._statusVal == BattleData.CardStatusVal.b2b_oppo_once or arg_6_1._statusVal == BattleData.CardStatusVal.b2b_oppo_once_attack_frozen or arg_6_1._statusVal == BattleData.CardStatusVal.b2b_oppo_forever or arg_6_1._statusVal == BattleData.CardStatusVal.b2b_oppo_forever_attack_frozen or arg_6_1._statusVal == BattleData.CardStatusVal.b2b_oppo_forever_using

	if var_6_1 or arg_6_1._statusVal == BattleData.CardStatusVal.b2h_oppo or arg_6_1._statusVal == BattleData.CardStatusVal.b2p_oppo or arg_6_1._statusVal == BattleData.CardStatusVal.b2h_oppo_once or arg_6_1._statusVal == BattleData.CardStatusVal.b2g_oppo_sacrifice or arg_6_1._statusVal == BattleData.CardStatusVal.x2g_oppo or arg_6_1._statusVal == BattleData.CardStatusVal.x2l_temp_oppo or arg_6_1._statusVal == BattleData.CardStatusVal.x2gl_oppo_cost or (arg_6_1._originOwner ~= nil and arg_6_1._owner ~= arg_6_1._originOwner and (arg_6_1._destStatus == BattleData.CardStatus.grave or arg_6_1._destStatus == BattleData.CardStatus.leave or arg_6_1._destStatus == BattleData.CardStatus.hand or arg_6_1._destStatus == BattleData.CardStatus.pile or arg_6_1._destStatus == BattleData.CardStatus.rare)) then
		arg_6_1._owner:removeCardToOppo(arg_6_1)
	end

	if var_6_0 then
		if not arg_6_1._isBorrowed then
			if arg_6_0._macroStatus ~= BattleData.Status.use and arg_6_0._opponent._macroStatus ~= BattleData.Status.use then
				arg_6_1._saved._pos = arg_6_1._pos
			end

			arg_6_1._isBorrowed = true
		else
			arg_6_1._isBorrowed = false
		end
	end

	if arg_6_1._statusVal ~= BattleData.CardStatusVal.b2b_oppo_forever then
		arg_6_1._mark13329 = nil
	end

	-- Hayate - Thứ nguyên vệ thần (40781 / 20221): Khi lá bài này vào mộ từ trên sân, phe ta nhận LP bằng số LP hiện tại của đối phương x2.
	if (arg_6_1:isInfoId(40781) or arg_6_1._infoId == 40781 or arg_6_1:hasSkillFast(20221)) and arg_6_1._destStatus == BattleData.CardStatus.grave then
		local owner = arg_6_1._originOwner or arg_6_1._owner or arg_6_0
		local oppo = owner and owner._opponent
		local oppoHp = (oppo and oppo._fortress and oppo._fortress._hp) or 0
		local healVal = oppoHp * 2
		if owner and owner._fortress and healVal > 0 then
			owner:incHp(owner._fortress, healVal, false, arg_6_1._id, 20221, Data.SkillMode.bcs2gl)
		end
	end

	if arg_6_1:isStatusValSacrifice() and arg_6_1:hasSkillFast(3206) then
		arg_6_1._dinosaurMarkValue = arg_6_1:getBuffValue(true, BattleData.PositiveType.dinosaurMark)
	end

	if arg_6_1:hasSkillFast(3426) then
		arg_6_1._oceanMarkValue = arg_6_1:getBuffValue(true, BattleData.PositiveType.oceanMark)
	end

	if arg_6_1:hasSkillFast(6915) or arg_6_1:hasSkillFast(2218) or arg_6_1:hasSkillFast(9368) then
		arg_6_1._xyzMarkValue = arg_6_1:getBuffValue(true, BattleData.PositiveType.xyzMark)
	end

	if B._mark9972 and arg_6_1:hasSkillFast(9972) then
		B._mark9972[arg_6_1._id] = nil
	end

	if arg_6_1._infoId == 40729 or arg_6_1:hasSkillFast(14714) then
		arg_6_1._trigger14714 = nil
	end
	arg_6_1._gokuUi20084Done = nil
	arg_6_1._gokuUi20085Done = nil
	arg_6_1._gokuBlue20082Done = nil
	arg_6_1._newgate20376Done = nil
	if B.isGokuUi20085Card(arg_6_1) then
		B.clearGokuUi40773BoardLock(arg_6_0, arg_6_1, arg_6_1)
	end
	if arg_6_1._infoId == 40797 or arg_6_1:hasSkillFast(20378) then
		arg_6_1._canTrigger20378OnDie = arg_6_1:canCastMonsterSkill()
	end
	if arg_6_1._infoId == 12421 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20387)) then
		arg_6_1._canTrigger20387OnDie = arg_6_1:canCastMonsterSkill()
	end
	if arg_6_1._infoId == 40825 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20688)) then
		arg_6_1._canTrigger20688OnDie = arg_6_1:canCastMonsterSkill()
	end
	if arg_6_1._infoId == 40805 or (arg_6_1.hasSkillFast and (arg_6_1:hasSkillFast(20759) or arg_6_1:hasSkillFast(20760))) then
		arg_6_1._canTrigger20759OnDie = arg_6_1:canCastMonsterSkill(nil, 20759)
		arg_6_1._canTrigger20760OnDie = arg_6_1:canCastMonsterSkill(nil, 20760)
	end
	if arg_6_1._infoId == 40830 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20855)) then
		arg_6_1._promax20855Triggered = nil
		arg_6_1._canTrigger20855OnDie = arg_6_1:canCastMonsterSkill(nil, 20855)
	end
	if arg_6_1._infoId == 12473 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20861)) then
		arg_6_1._lmu20861DestroyHandled = nil
		arg_6_1._canTrigger20861OnDie = arg_6_1:canCastMonsterSkill(nil, 20861)
	end
	if arg_6_1._infoId == 40840 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20864)) then
		arg_6_1._thanhSuong20864DestroyHandled = nil
		arg_6_1._canTrigger20864OnDie = arg_6_1:canCastMonsterSkill(nil, 20864)
	end
	if arg_6_1._infoId == 40854 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20938)) then
		arg_6_1._es40854_20938DestroyHandled = nil
		arg_6_1._canTrigger20938OnDie = arg_6_1:canCastMonsterSkill(nil, 20938)
	end
	if arg_6_1._infoId == 40842 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20945)) then
		arg_6_1._tanMa20945DestroyHandled = nil
		arg_6_1._canTrigger20945OnDie = arg_6_1:canCastMonsterSkill(nil, 20945)
	end
	arg_6_1._gray20385LockExpireSum = nil
	arg_6_1._gray20386BuffTurn = nil
	arg_6_1._gray203861003Turn = nil
	arg_6_1._gray20386BattleKey = nil

	arg_6_1._prevAtk = arg_6_1._atk
	arg_6_1._prevMagicMarkCount = arg_6_1:getBuffValue(true, BattleData.PositiveType.magicMark)
	arg_6_1._prevMark5437 = arg_6_1:isEffectMonster()

	arg_6_1._leavingBoardWith4339 = (arg_6_1:hasSkillFast(4339) == true) or nil

	arg_6_1._phadiet20516Debuff = nil
	if arg_6_1._phadiet20516GrantedSids and arg_6_1.removeSkillById then
		for _, sid in ipairs(arg_6_1._phadiet20516GrantedSids) do arg_6_1:removeSkillById(sid) end
	end
	arg_6_1._phadiet20516GrantedSids = nil
	if arg_6_1._maihoa20519GrantedSids and arg_6_1.removeSkillById then
		for _, sid in ipairs(arg_6_1._maihoa20519GrantedSids) do arg_6_1:removeSkillById(sid) end
	end
	arg_6_1._maihoa20519GrantedSids = nil
	if arg_6_1._thuthan14674GrantedSids and arg_6_1.removeSkillById then
		for _, sid in ipairs(arg_6_1._thuthan14674GrantedSids) do arg_6_1:removeSkillById(sid) end
	end
	arg_6_1._thuthan14674GrantedSids = nil
	if arg_6_1._lynguyen20528OppoSids and arg_6_1.removeSkillById then
		for _, sid in ipairs(arg_6_1._lynguyen20528OppoSids) do arg_6_1:removeSkillById(sid) end
	end
	arg_6_1._lynguyen20528OppoSids = nil
	if arg_6_1._lynguyen20528MaiHoaSids and arg_6_1.removeSkillById then
		for _, sid in ipairs(arg_6_1._lynguyen20528MaiHoaSids) do arg_6_1:removeSkillById(sid) end
	end
	arg_6_1._lynguyen20528MaiHoaSids = nil
	arg_6_1._lynguyen20527BuffTurn = nil
	arg_6_1._lynguyen20527BuffCount = nil
	arg_6_1._lynguyen20527Bonus = nil
	arg_6_1._lynguyen20527DefBonus = nil
	arg_6_1._maihoa20518Bonus = nil
	arg_6_1._maihoa20518DefBonus = nil
	arg_6_1._sucthon20514Shield = nil
	if arg_6_1._sucthon20514Granted12007 and arg_6_1.removeSkillById then
		arg_6_1:removeSkillById(12007)
	end
	arg_6_1._sucthon20514Granted12007 = nil
	if arg_6_1._mcWolf40750GrantedSids and arg_6_1.removeSkillById then
		for _, sid in ipairs(arg_6_1._mcWolf40750GrantedSids) do arg_6_1:removeSkillById(sid) end
	end
	arg_6_1._mcWolf40750GrantedSids = nil
	if arg_6_1._mcWither40748GrantedSids and arg_6_1.removeSkillById then
		for _, sid in ipairs(arg_6_1._mcWither40748GrantedSids) do arg_6_1:removeSkillById(sid) end
	end
	arg_6_1._mcWither40748GrantedSids = nil
	arg_6_1._vl12326AtkBonus = nil
	arg_6_1._vl12326Grave9ShieldApplied = nil
	arg_6_1._donthien20534Bonus = nil
	arg_6_1._vlpt14723EnterDone = nil
	arg_6_1._vlpt14723TargetId = nil
	arg_6_1._vl20537NegateTurn = nil
	arg_6_1._vlpt14723Frozen = nil
	arg_6_1._vl20537Countered = nil
	arg_6_1._vl20537CounterTarget = nil
	if arg_6_1._infoId == 12441 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20591)) then
		arg_6_1._canTriggerOtCay20591OnDie = (not arg_6_1._pvzNegatedBy20580)
			and (not arg_6_1._negatedByDuaHauBang20611)
			and (not arg_6_1._isCardSkillDisabledInRound)
			and (not arg_6_1.hasBuff or (not arg_6_1:hasBuff(false, BattleData.NegativeType.boardMonsterSkillFrozen) and not arg_6_1:hasBuff(false, BattleData.NegativeType.skillFrozenHalo)))
	end
	arg_6_1._pvzNegatedBy20580 = nil
	arg_6_1._pvzLockedDefBy20580 = nil
	arg_6_1._rauDiep20581Triggered = nil
	if B and B.onDuaHauBang40817LeaveBoard then
		B.onDuaHauBang40817LeaveBoard(arg_6_0, arg_6_1)
	end
	if arg_6_1:isMonsterRare() and arg_6_1._pos ~= nil then
		arg_6_0._boardCards[arg_6_1._pos] = nil
		arg_6_0._isBoardDirty = true
	end
	if B and B.isTienNghichMonster and B.isTienNghichMonster(arg_6_1) and B.refreshMaiHoaBoardAuras then
		B.refreshMaiHoaBoardAuras(arg_6_0)
	end
	if B and (B.isMinecraftCard and B.isMinecraftCard(arg_6_1) or (B.isZombieCategoryCard and B.isZombieCategoryCard(arg_6_1))) and B.refreshMinecraftBoardAuras then
		B.refreshMinecraftBoardAuras(arg_6_0)
	end
	if B and B.refreshThuThan14674Auras and (B.isThuThan12320Card(arg_6_1) or B.isTruTienMonster(arg_6_1) or arg_6_1:hasSkillFast(14674)) then
		B.refreshThuThan14674Auras(arg_6_0)
	end
	if B and B.refreshLyNguyen20528Auras and B.isLyNguyen12438Card(arg_6_1) then
		B.refreshLyNguyen20528Auras(arg_6_0)
	end
	if arg_6_1 then
		arg_6_1._arisu20623Done = nil
	end

	if B and B.refreshCaiThia20573Auras then
		B.refreshCaiThia20573Auras(arg_6_0)
	end
	if B and B.refreshPtbd20621Auras then
		B.refreshPtbd20621Auras(arg_6_0)
	end
	if B and B.refreshEsDanChu20943BoardDebuffs and ((arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20943)) or (B.isEsDanChu40853Card and B.isEsDanChu40853Card(arg_6_1))) then
		B.refreshEsDanChu20943BoardDebuffs(arg_6_0)
	end

	arg_6_1._wendy20399ExpireSum = nil
	arg_6_1._wendy20400Sync3043 = nil
	arg_6_1._wendy20400Checked = nil
	arg_6_1._wendy40804BounceDone = nil
	arg_6_1._shield12007Turn = nil
	arg_6_1._lockedAttack20426Turn = nil
	arg_6_1._emblem20426ExpireTurn = nil
	arg_6_1._bangTuyet20444LockTurn = nil
	arg_6_1._daiHoi20447Granted = nil
	arg_6_1._sageIrene20458Turn = nil
	arg_6_1._sageIrene20458Atk = nil
	arg_6_1._acno20451CopiedDone = nil
	arg_6_1._zeref20456Triggered = nil
	arg_6_1._ft12007Applied = nil
	arg_6_1._sangen20467GrantedSids = nil
	arg_6_1._genroku20485Eligible = nil
	arg_6_1._trident20499ExtraAtks = nil
	arg_6_1._trident20499ExtraAtksTurn = nil
	arg_6_1._erza20844TriggeredTurn = nil
	arg_6_1._erza20844DoubleTurn = nil
	arg_6_1._erza20844AtkGain = nil
	arg_6_1._erza20844DoubleBonus = nil
	arg_6_1._erza20844ExtraAtks = nil
	arg_6_1._erza20844ExtraAtksTurn = nil
	arg_6_1._erza40839AtkBonus = nil
	arg_6_1._transcendent20496Triggered = nil
	arg_6_1._tudonam20502ExpireSum = nil

	if (B.isFairyTailMonster and B.isFairyTailMonster(arg_6_1)) or (B.isDragonMonster and B.isDragonMonster(arg_6_1)) then
		B.refreshFairyTailBoardAuras(arg_6_0)
	end
	if B.isTenpaiDragonMonster and B.isTenpaiDragonMonster(arg_6_1) and B.refreshSangenBoardAuras then
		B.refreshSangenBoardAuras(arg_6_0)
	end
	if B.isFireDragonMonster and B.isFireDragonMonster(arg_6_1) and B.refreshTenpai20488AtkAuras then
		B.refreshTenpai20488AtkAuras(arg_6_0)
	end
	if B and B.isPvzMonster and B.isPvzMonster(arg_6_1) and B.refreshPvzBoardAuras then
		B.refreshPvzBoardAuras(arg_6_0)
	end
	if B and B.isLiqiCard and B.isLiqiCard(arg_6_1) and B.refreshLiqiBoardAuras then
		B.refreshLiqiBoardAuras(arg_6_0)
	end
	if B and B.isBlueArchiveCard and B.isBlueArchiveCard(arg_6_1) and B.refreshBlueArchiveBoardAuras then
		B.refreshBlueArchiveBoardAuras(arg_6_0)
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_6_0, arg_6_1)
	end

	if B.isShinMonster(arg_6_1) then
		for _, p in ipairs({ arg_6_0, arg_6_0._opponent }) do
			if p then
				for _, bc in ipairs(p:getBoardCards()) do
					if bc and (bc:isInfoId(12409) or bc._infoId == 12409 or bc:hasSkillFast(20315)) then
						bc._needAccount = true
					end
				end
			end
		end
		arg_6_0:account()
		if arg_6_0._opponent then arg_6_0._opponent:account() end
	end

	-- Sync Luffy gear 4 (40792 / 20326) when any monster leaves either board
	if B.isAnyMonster(arg_6_1) then
		local needOpAccount = false
		for _, p in ipairs({ arg_6_0, arg_6_0._opponent }) do
			if p then
				for _, bc in ipairs(p:getBoardCards()) do
					if bc and (bc:isInfoId(40792) or bc._infoId == 40792 or bc:hasSkillFast(20326)) then
						bc._needAccount = true
						needOpAccount = true
					end
				end
			end
		end
		if needOpAccount then
			arg_6_0:account()
			if arg_6_0._opponent then arg_6_0._opponent:account() end
		end
	end

	-- Luffy gear 4 (40792 / 20327): Khi bi pha huy boi hieu ung cua doi thu, day quai thu co tan cong cao nhat tren san doi phuong ve lai bo bai (xuyen qua 12008)
	if (arg_6_1:isInfoId(40792) or arg_6_1._infoId == 40792 or arg_6_1:hasSkillFast(20327))
		and (arg_6_1._destStatus == BattleData.CardStatus.grave or arg_6_1._destStatus == BattleData.CardStatus.leave) then
		local sv = arg_6_1._statusVal
		local isBattleKill = (sv == BattleData.CardStatusVal.b2g_kill_by_attack)
		local isCostOrSac = arg_6_1:isStatusValSacrifice() or arg_6_1:isStatusValCost() or (sv ~= nil and (
			sv == BattleData.CardStatusVal.sacrifice
			or sv == BattleData.CardStatusVal.b2g_sacrifice
			or sv == BattleData.CardStatusVal.b2g_oppo_sacrifice
			or sv == BattleData.CardStatusVal.b2g_sync_sacrifice
			or sv == BattleData.CardStatusVal.b2g_link_sacrifice
			or sv == BattleData.CardStatusVal.b2g_summon_sacrifice
			or sv == BattleData.CardStatusVal.b2g_cost
			or sv == BattleData.CardStatusVal.x2gl_cost
			or sv == BattleData.CardStatusVal.x2gl_oppo_cost
			or sv == BattleData.CardStatusVal.h2l_temp
			or sv == BattleData.CardStatusVal.x2l_temp_oppo))
		if not isBattleKill and not isCostOrSac and not arg_6_1:hasBuff(true, BattleData.PositiveType.disableDyingSkill) then
			local owner = arg_6_1._originOwner or arg_6_1._owner or arg_6_0
			local oppo = owner and owner._opponent
			local actP = arg_6_0 and arg_6_0.getActionPlayer and arg_6_0:getActionPlayer() or nil
			local isByOppoEffect = false
			if oppo and not (owner and owner._isSkillDisabled) then
				if arg_6_1._triggerCard ~= nil then
					isByOppoEffect = (arg_6_1._triggerCard._owner ~= owner)
				elseif sv == BattleData.CardStatusVal.x2g_oppo or sv == BattleData.CardStatusVal.g2l_oppo then
					isByOppoEffect = true
				elseif arg_6_0 == oppo or actP == oppo then
					isByOppoEffect = true
				end
			end
			if isByOppoEffect and oppo then
				local bestTarget = nil
				local bestAtk = -1
				for _, bc in ipairs(oppo:getBoardCards()) do
					if B.isAnyMonster(bc) and B.canBounceToDeckBypass12008(bc) then
						local bAtk = bc._atk or (bc._info and type(bc._info._atk) == "table" and (bc._info._atk[bc._level] or bc._info._atk[1]) or (bc._info and bc._info._atk)) or 0
						if bAtk > bestAtk then
							bestAtk = bAtk
							bestTarget = bc
						end
					end
				end
				if bestTarget then
					local dst = (bestTarget._type == Data.CardType.rare) and BattleData.CardStatus.rare or BattleData.CardStatus.pile
					local bounceVal = (bestTarget._owner ~= bestTarget._originOwner) and BattleData.CardStatusVal.b2p_oppo or nil
					oppo:changeCardStatus(bestTarget, BattleData.CardStatus.board, dst, bounceVal, arg_6_1)
				end
			end
		end
	end

	arg_6_1._maiHarpie20299Done = nil
	arg_6_1._byMaiHarpieSummon = nil

	-- Mai harpie lady (12407 / 20301): Khi la bai nay bi pha huy, trieu hoi toi da 5 quai co tu khoa "harpie" len san phe ta trong the phong thu
	if (arg_6_1:isInfoId(12407) or arg_6_1._infoId == 12407 or arg_6_1:hasSkillFast(20301)) and (arg_6_1._destStatus == BattleData.CardStatus.grave or arg_6_1._destStatus == BattleData.CardStatus.leave) then
		local sv = arg_6_1._statusVal
		local isCostOrSac = arg_6_1:isStatusValSacrifice() or (sv ~= nil and (
			sv == BattleData.CardStatusVal.sacrifice
			or sv == BattleData.CardStatusVal.b2g_sacrifice
			or sv == BattleData.CardStatusVal.b2g_oppo_sacrifice
			or sv == BattleData.CardStatusVal.b2g_sync_sacrifice
			or sv == BattleData.CardStatusVal.b2g_link_sacrifice
			or sv == BattleData.CardStatusVal.b2g_summon_sacrifice
			or sv == BattleData.CardStatusVal.x2gl_cost
			or sv == BattleData.CardStatusVal.x2gl_oppo_cost
			or sv == BattleData.CardStatusVal.h2l_temp
			or sv == BattleData.CardStatusVal.x2l_temp_oppo))
		if not isCostOrSac then
			local owner = arg_6_1._originOwner or arg_6_1._owner or arg_6_0
			if owner then
				B.summonMaiHarpieOnDestroy(owner, arg_6_1)
			end
		end
	end

	-- Shank (40796 / 20351): Khi la bai nay bi tieu diet: tieu diet quai co atk cao nhat tren san doi phuong (xuyen qua 12006, 12007, 12002, 12008)
	if (arg_6_1:isInfoId(40796) or arg_6_1._infoId == 40796 or arg_6_1:hasSkillFast(20351)) and (arg_6_1._destStatus == BattleData.CardStatus.grave or arg_6_1._destStatus == BattleData.CardStatus.leave) then
		local sv = arg_6_1._statusVal
		local isCostOrSac = arg_6_1:isStatusValSacrifice() or arg_6_1:isStatusValCost() or (sv ~= nil and (
			sv == BattleData.CardStatusVal.sacrifice
			or sv == BattleData.CardStatusVal.b2g_sacrifice
			or sv == BattleData.CardStatusVal.b2g_oppo_sacrifice
			or sv == BattleData.CardStatusVal.b2g_sync_sacrifice
			or sv == BattleData.CardStatusVal.b2g_link_sacrifice
			or sv == BattleData.CardStatusVal.b2g_summon_sacrifice
			or sv == BattleData.CardStatusVal.b2g_cost
			or sv == BattleData.CardStatusVal.x2gl_cost
			or sv == BattleData.CardStatusVal.x2gl_oppo_cost
			or sv == BattleData.CardStatusVal.h2l_temp
			or sv == BattleData.CardStatusVal.x2l_temp_oppo))
		if not isCostOrSac and not arg_6_1._negatedByShank20349 and not arg_6_1._negatedByDuaHauBang20611 and not arg_6_1:hasBuff(true, BattleData.PositiveType.disableDyingSkill) then
			local owner = arg_6_1._originOwner or arg_6_1._owner or arg_6_0
			local oppo = owner and owner._opponent
			if oppo and not (owner and owner._isSkillDisabled) then
				local bestTarget = nil
				local bestAtk = -1
				for _, bc in ipairs(oppo:getBoardCards()) do
					if B.isAnyMonster(bc) and B.isAlive(bc) and bc:canChangeToGrave() then
						local bAtk = bc._atk or 0
						if bAtk > bestAtk then
							bestAtk = bAtk
							bestTarget = bc
						end
					end
				end
				if bestTarget then
					oppo:changeCardStatus(bestTarget, BattleData.CardStatus.board, BattleData.CardStatus.grave, BattleData.CardStatusVal.b2g_normal, arg_6_1)
				end
			end
		end
	end

	-- Douma (40786 / 20305): Khi la bai nay bi pha huy, doi phuong khong the dung bai tren tay cho den het luot nay
	if (arg_6_1:isInfoId(40786) or arg_6_1._infoId == 40786 or arg_6_1:hasSkillFast(20305)) and (arg_6_1._destStatus == BattleData.CardStatus.grave or arg_6_1._destStatus == BattleData.CardStatus.leave) then
		local sv = arg_6_1._statusVal
		local isCostOrSac = arg_6_1:isStatusValSacrifice() or (sv ~= nil and (
			sv == BattleData.CardStatusVal.sacrifice
			or sv == BattleData.CardStatusVal.b2g_sacrifice
			or sv == BattleData.CardStatusVal.b2g_oppo_sacrifice
			or sv == BattleData.CardStatusVal.b2g_sync_sacrifice
			or sv == BattleData.CardStatusVal.b2g_link_sacrifice
			or sv == BattleData.CardStatusVal.b2g_summon_sacrifice
			or sv == BattleData.CardStatusVal.b2g_cost
			or sv == BattleData.CardStatusVal.x2gl_cost
			or sv == BattleData.CardStatusVal.x2gl_oppo_cost
			or sv == BattleData.CardStatusVal.h2l_temp
			or sv == BattleData.CardStatusVal.x2l_temp_oppo))
		if not isCostOrSac then
			local owner = arg_6_1._originOwner or arg_6_1._owner or arg_6_0
			local oppo = owner and owner._opponent
			if oppo then
				oppo._doumaHandLockedBattleTurn = (owner._round or 0) + (oppo._round or 0)
			end
		end
	end

	arg_6_1._choice = nil
	arg_6_1._mark2202 = nil
	arg_6_1._mark2294 = nil
	arg_6_1._mark2467 = nil
	arg_6_1._mark2495_2 = nil
	arg_6_1._mark2505 = nil
	arg_6_1._mark2514 = nil
	arg_6_1._mark2517_2 = nil
	arg_6_1._mark2623 = nil
	arg_6_1._mark2630 = nil
	arg_6_1._mark2676 = nil
	arg_6_1._mark2902 = nil
	arg_6_1._mark2956 = nil
	arg_6_1._mark2998 = nil
	arg_6_1._mark4735 = nil
	arg_6_1._mark4795 = nil
	arg_6_1._mark4816 = nil
	arg_6_1._mark4826 = nil
	arg_6_1._mark4977 = nil
	arg_6_1._mark4977_2 = nil
	arg_6_1._mark4990 = nil
	arg_6_1._mark5244 = nil
	arg_6_1._mark5391 = nil
	arg_6_1._mark5391_2 = nil
	arg_6_1._mark5455 = nil
	arg_6_1._mark5504 = nil
	arg_6_1._mark5510 = nil
	arg_6_1._mark5531 = nil
	arg_6_1._mark5536 = nil
	arg_6_1._mark5576 = nil
	arg_6_1._mark5616 = nil
	arg_6_1._mark6387 = nil
	arg_6_1._mark6749 = nil
	arg_6_1._mark6822 = nil
	arg_6_1._mark7462 = nil
	arg_6_1._mark7465_2 = nil
	arg_6_1._mark7535 = nil
	arg_6_1._mark7648 = nil
	arg_6_1._mark7716 = nil
	arg_6_1._mark7775 = nil
	arg_6_1._mark7787 = nil
	arg_6_1._mark7787_2 = nil
	arg_6_1._mark7793 = nil
	arg_6_1._mark7793_2 = nil
	arg_6_1._mark7794 = nil
	arg_6_1._mark7801 = nil
	arg_6_1._mark7805 = nil
	arg_6_1._mark8043 = nil
	arg_6_1._mark8119_2 = nil
	arg_6_1._mark8151 = nil
	arg_6_1._mark9069 = nil
	arg_6_1._mark9106 = nil
	arg_6_1._mark9110 = nil
	arg_6_1._mark9117 = nil
	arg_6_1._mark9118 = nil
	arg_6_1._mark9124 = nil
	arg_6_1._mark9222 = nil
	arg_6_1._mark9407_2 = nil
	arg_6_1._mark9424 = nil
	arg_6_1._mark9549 = nil
	arg_6_1._mark9561 = nil
	arg_6_1._mark9647 = nil
	arg_6_1._mark9690 = nil
	arg_6_1._mark9759 = nil
	arg_6_1._mark9854 = nil
	arg_6_1._mark9873 = nil
	arg_6_1._mark9967 = nil
	arg_6_1._mark9979_1 = nil
	arg_6_1._mark9979_2 = nil
	arg_6_1._mark13088 = nil
	arg_6_1._mark13154 = nil
	arg_6_1._mark13159 = nil
	arg_6_1._mark13199_1 = nil
	arg_6_1._mark13199_2 = nil
	arg_6_1._mark13246 = nil
	arg_6_1._mark13249 = nil
	arg_6_1._mark13363 = nil
	arg_6_1._mark13369 = nil
	arg_6_1._mark13399 = nil
	arg_6_1._mark13438 = nil
	arg_6_1._mark13442 = nil
	arg_6_1._mark13545 = nil
	arg_6_1._mark13562 = nil
	arg_6_1._mark13617 = nil
	arg_6_1._mark13686 = nil
	arg_6_1._mark13689 = nil
	arg_6_1._mark13695 = nil
	arg_6_1._mark13709 = nil
	arg_6_1._mark13755 = nil
	arg_6_1._mark13776 = nil
	arg_6_1._mark13794 = nil
	arg_6_1._mark13939 = nil
	arg_6_1._mark14048 = nil
	arg_6_1._mark14070 = nil
	arg_6_1._mark14091 = nil
	arg_6_1._mark14122 = nil
	arg_6_1._mark14145 = nil
	arg_6_1._mark14147 = nil
	arg_6_1._mark14177 = nil
	arg_6_1._mark14199 = nil
	arg_6_1._mark14204 = nil
	arg_6_1._mark14219 = nil
	arg_6_1._mark14220 = nil
	arg_6_1._mark14221 = nil
	arg_6_1._mark14327 = nil
	arg_6_1._mark14430 = nil
	arg_6_1._mark14434 = nil
	arg_6_1._mark14438 = nil
	arg_6_1._markIgnoreOppoShield = nil
	arg_6_1._isNewLive1 = nil
	arg_6_1._isNewLive2 = nil

	if arg_6_1:isSync() then
		arg_6_1._owner._mark9172 = (arg_6_1._owner._mark9172 or 0) + 1
	end

	if arg_6_1:isLink() then
		arg_6_0:refreshLinkPos()
	end

	if not var_6_1 then
		if arg_6_1._isRemoveSkill then
			arg_6_1._isRemoveSkill = nil

			arg_6_1:baseResetSkills(true)
			arg_6_1:resetSkills()
			arg_6_1:resetByType()

			return
		end

		if (arg_6_1._type ~= Data.CardType.boss or arg_6_1._info._isDeamon ~= 1) and not arg_6_1:hasSkillFast(3338) then
			arg_6_1:saveAndReset()
		end
	end

	if arg_6_1:isInfoId(40748) or arg_6_1._infoId == 40748 or B.isWitherOnField(arg_6_0) then
		if arg_6_0.updateWitherDebuff then
			arg_6_0:updateWitherDebuff()
		end
	end

	if arg_6_1:isInfoId(40737) or arg_6_1._infoId == 40737 or arg_6_1:hasSkillFast(14754) then
		if arg_6_0._opponent then
			arg_6_0._opponent:account()
		end
	end
	if arg_6_1:isInfoId(40784) or arg_6_1._infoId == 40784 or arg_6_1:hasSkillFast(20292) then
		arg_6_0:account()
	end
	if arg_6_1:isInfoId(21173) or arg_6_1._infoId == 21173 or (arg_6_1.hasSkillFast and arg_6_1:hasSkillFast(20214)) then
		if B then B._lastAccount = nil end
		for _, bc in ipairs(arg_6_0:getBoardCards()) do bc._needAccount = true end
		arg_6_0:account()
	end
end

function var_0_0.removeCardFromGrave(arg_7_0, arg_7_1)
	if arg_7_1._statusVal == BattleData.CardStatusVal.g2h_oppo or arg_7_1._statusVal == BattleData.CardStatusVal.g2l_oppo or arg_7_1._statusVal == BattleData.CardStatusVal.g2b_oppo or arg_7_1._statusVal == BattleData.CardStatusVal.g2b_oppo_def or arg_7_1._statusVal == BattleData.CardStatusVal.g2b_oppo_def_disable_posture or arg_7_1._statusVal == BattleData.CardStatusVal.g2p_oppo or arg_7_1._statusVal == BattleData.CardStatusVal.g2g_oppo or arg_7_1._statusVal == BattleData.CardStatusVal.x2g_oppo or arg_7_1._statusVal == BattleData.CardStatusVal.x2l_temp_oppo or arg_7_1._statusVal == BattleData.CardStatusVal.x2gl_oppo_cost then
		arg_7_1._owner:removeCardToOppo(arg_7_1)
	end

	table.remove(arg_7_0._graveCards, arg_7_1._pos)

	for iter_7_0 = 1, #arg_7_0._graveCards do
		arg_7_0._graveCards[iter_7_0]._pos = iter_7_0
	end

	if arg_7_1._destStatus ~= BattleData.CardStatus.grave then
		arg_7_1._mark6327 = nil
		arg_7_1._markTrapDisabledToGrave = nil
		arg_7_1._markMergeComponentToGrave = nil
		arg_7_1._markCeremonyComponentToGrave = nil
		arg_7_1._markSyncComponentToGrave = nil
		arg_7_1._markXYZComponentToGrave = nil
		arg_7_1._markLinkComponentToGrave = nil
	end

	arg_7_1._dieFromAlterMagic = nil
	arg_7_1._mark9244_1 = nil
	arg_7_1._mark9244_2 = nil
	arg_7_1._mark9369 = nil
	arg_7_1._mark9840 = nil
	arg_7_1._mark13310 = nil
	arg_7_1._mark13773 = nil
	arg_7_1._mark14525 = nil
	arg_7_1._mark14527 = nil
	arg_7_1._mark14531 = nil
	arg_7_1._owner._opponent._mark14256 = nil

	arg_7_1:saveAndReset()
	if B.isFairyTailMonster and B.isFairyTailMonster(arg_7_1) and B.hasActiveEmblem30611 and B.hasActiveEmblem30611(arg_7_0) then
		B.refreshFairyTailBoardAuras(arg_7_0)
	end
	if B and B.refreshAcnologia20758OpponentAuras then
		B.refreshAcnologia20758OpponentAuras(arg_7_0, arg_7_1)
	end
	if B.refreshSangenBoardAuras then
		B.refreshSangenBoardAuras(arg_7_0)
	end
	if B.isFireDragonMonster and B.isFireDragonMonster(arg_7_1) and B.refreshTenpai20488AtkAuras then
		B.refreshTenpai20488AtkAuras(arg_7_0)
	end
	if B.refreshVuongLam12326Auras then
		B.refreshVuongLam12326Auras(arg_7_0)
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_7_0, arg_7_1)
	end
end

function var_0_0.removeCardFromLeave(arg_8_0, arg_8_1)
	if arg_8_1._statusVal == BattleData.CardStatusVal.l2b_oppo or arg_8_1._statusVal == BattleData.CardStatusVal.g2p_oppo or arg_8_1._statusVal == BattleData.CardStatusVal.x2g_oppo or arg_8_1._statusVal == BattleData.CardStatusVal.l2l_oppo or arg_8_1._statusVal == BattleData.CardStatusVal.x2l_temp_oppo or arg_8_1._statusVal == BattleData.CardStatusVal.x2gl_oppo_cost then
		arg_8_1._owner:removeCardToOppo(arg_8_1)
	end

	for iter_8_0 = 1, #arg_8_0._leaveCards do
		if arg_8_0._leaveCards[iter_8_0] == arg_8_1 then
			table.remove(arg_8_0._leaveCards, iter_8_0)
		end
	end

	arg_8_1._invisibleInLeave = nil
	arg_8_1._mark13698_1 = nil
	arg_8_1._mark13698_2 = nil

	arg_8_1:saveAndReset()
	if B and B.refreshDonThien20534Auras then
		B.refreshDonThien20534Auras(arg_8_0)
	end
	if B and B.isMalissCard and B.isMalissCard(arg_8_1) and B.refreshUnderground21212BoardStats then
		if B.hasActiveUnderground21212 and B.hasActiveUnderground21212(arg_8_0) then
			B.refreshUnderground21212BoardStats(arg_8_0)
		end
		if arg_8_0._opponent and B.hasActiveUnderground21212 and B.hasActiveUnderground21212(arg_8_0._opponent) then
			B.refreshUnderground21212BoardStats(arg_8_0._opponent)
		end
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_8_0, arg_8_1)
	end
end

function var_0_0.removeCardFromCover(arg_9_0, arg_9_1)
	if arg_9_1._statusVal == BattleData.CardStatusVal.x2g_oppo or arg_9_1._statusVal == BattleData.CardStatusVal.x2l_temp_oppo or arg_9_1._statusVal == BattleData.CardStatusVal.x2gl_oppo_cost or arg_9_1._statusVal == BattleData.CardStatusVal.b2p_oppo or arg_9_1._statusVal == BattleData.CardStatusVal.b2h_oppo then
		arg_9_1._owner:removeCardToOppo(arg_9_1)
	end

	arg_9_0._coverCards[arg_9_1._pos] = nil
	arg_9_1._trapViewed = nil

	if arg_9_0._mark8087 == arg_9_1 then
		arg_9_0._mark8087 = nil
	end

	if arg_9_0._opponent._mark8087_oppo == arg_9_1 then
		arg_9_0._opponent._mark8087_oppo = nil
	end

	if not arg_9_1._lynguyen20527Countered and B and B.markPhaDiet20517OnRemoveFromCover then
		B.markPhaDiet20517OnRemoveFromCover(arg_9_0, arg_9_1)
	end
	if B and B.isQuyTac30633Card and B.isQuyTac30633Card(arg_9_1) and B.markQuyTac30633LeaveByOppoIfApplicable then
		B.markQuyTac30633LeaveByOppoIfApplicable(arg_9_0, arg_9_1, arg_9_1._sourceStatus or BattleData.CardStatus.cover, arg_9_1._destStatus, arg_9_1._statusVal, arg_9_1._triggerCard)
	end
	if arg_9_1._destStatus ~= BattleData.CardStatus.show then
		arg_9_1._lynguyenCountedThisActivation = nil
		arg_9_1:saveAndReset()
		if B and B.refreshLyNguyen20528Auras then
			B.refreshLyNguyen20528Auras(arg_9_0)
		end
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_9_0, arg_9_1)
	end
end

function var_0_0.removeCardFromShow(arg_10_0, arg_10_1)
	if arg_10_1._statusVal == BattleData.CardStatusVal.x2g_oppo or arg_10_1._statusVal == BattleData.CardStatusVal.x2l_temp_oppo or arg_10_1._statusVal == BattleData.CardStatusVal.x2gl_oppo_cost or arg_10_1._statusVal == BattleData.CardStatusVal.b2p_oppo or arg_10_1._statusVal == BattleData.CardStatusVal.b2h_oppo then
		arg_10_1._owner:removeCardToOppo(arg_10_1)
	end

	arg_10_0._showCards[arg_10_1._pos] = nil

	if arg_10_1:hasSkillFast(4139) then
		arg_10_1._4139Count = arg_10_1:getBuffValue(true, BattleData.PositiveType.sugarMark2)
	end

	if arg_10_1._infoId == 30597 or arg_10_1:hasSkillFast(14813) then
		arg_10_0:account()
		if arg_10_0._opponent then arg_10_0._opponent:account() end
	end

	if arg_10_1._infoId == 21173 or (arg_10_1.isInfoId and arg_10_1:isInfoId(21173)) or (arg_10_1.hasSkillFast and arg_10_1:hasSkillFast(20214)) then
		if B then B._lastAccount = nil end
		for _, bc in ipairs(arg_10_0:getBoardCards()) do bc._needAccount = true end
		arg_10_0:account()
	elseif arg_10_1._infoId == 30611 or (arg_10_1.isInfoId and arg_10_1:isInfoId(30611)) or (arg_10_1.hasSkillFast and arg_10_1:hasSkillFast(20428))
		or arg_10_1._infoId == 21193 or (arg_10_1.isInfoId and arg_10_1:isInfoId(21193)) or (arg_10_1.hasSkillFast and arg_10_1:hasSkillFast(20446)) then
		if B and B.refreshFairyTailBoardAuras then
			B.refreshFairyTailBoardAuras(arg_10_0)
		end
	end

	arg_10_1._mark5574 = nil
	arg_10_1._mark7612 = nil
	arg_10_1._mark7613 = nil
	arg_10_1._mark7660 = nil
	arg_10_1._mark7661 = nil
	arg_10_1._mark7670 = nil
	arg_10_1._mark7738 = nil
	arg_10_1._mark7740 = nil
	arg_10_1._mark8011 = nil
	arg_10_1._mark8132 = nil
	arg_10_1._prevMagicMarkCount = arg_10_1:getBuffValue(true, BattleData.PositiveType.magicMark)
	arg_10_1._prevSamuraiMarkCount = arg_10_1:getBuffValue(true, BattleData.PositiveType.samuraiMark)

	local wasMaiHoa = B and B.isMaiHoa30615Card and B.isMaiHoa30615Card(arg_10_1)
	if B and B.isQuyTac30633Card and B.isQuyTac30633Card(arg_10_1) then
		arg_10_1._quyTac30633ExpireSum = nil
		if B.markQuyTac30633LeaveByOppoIfApplicable then
			B.markQuyTac30633LeaveByOppoIfApplicable(arg_10_0, arg_10_1, arg_10_1._sourceStatus or BattleData.CardStatus.show, arg_10_1._destStatus, arg_10_1._statusVal, arg_10_1._triggerCard)
		end
	end
	arg_10_1._lynguyenCountedThisActivation = nil
	arg_10_1:saveAndReset()
	if wasMaiHoa and B.refreshMaiHoaBoardAuras then
		B.refreshMaiHoaBoardAuras(arg_10_0)
	end
	if B and B.refreshLyNguyen20528Auras then
		B.refreshLyNguyen20528Auras(arg_10_0)
	end
	if B and B.isMineshaft21200Card and B.isMineshaft21200Card(arg_10_1) and B.refreshMinecraftBoardAuras then
		B.refreshMinecraftBoardAuras(arg_10_0)
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_10_0, arg_10_1)
	end
end

function var_0_0.removeCardFromField(arg_11_0, arg_11_1)
	if arg_11_1._statusVal == BattleData.CardStatusVal.x2g_oppo or arg_11_1._statusVal == BattleData.CardStatusVal.x2l_temp_oppo or arg_11_1._statusVal == BattleData.CardStatusVal.x2gl_oppo_cost or arg_11_1._statusVal == BattleData.CardStatusVal.b2p_oppo or arg_11_1._statusVal == BattleData.CardStatusVal.b2h_oppo then
		arg_11_1._owner:removeCardToOppo(arg_11_1)
	end

	if arg_11_1 == arg_11_0._fieldCard then
		arg_11_0._fieldCard = nil
	end

	arg_11_1._mark4999 = nil
	arg_11_1._mark7465 = nil
	arg_11_1._mark7507 = nil
	arg_11_1._mark7512 = nil
	arg_11_1._mark7778 = nil

	arg_11_1:saveAndReset()
	if arg_11_1._infoId == 21180 or (arg_11_1.hasSkillFast and arg_11_1:hasSkillFast(20261))
		or arg_11_1._infoId == 21173 or (arg_11_1.isInfoId and arg_11_1:isInfoId(21173)) or (arg_11_1.hasSkillFast and arg_11_1:hasSkillFast(20214)) then
		if B then B._lastAccount = nil end
		for _, bc in ipairs(arg_11_0:getBoardCards()) do bc._needAccount = true end
		arg_11_0:account()
	elseif arg_11_1._infoId == 21188 or (arg_11_1.isInfoId and arg_11_1:isInfoId(21188)) or (arg_11_1.hasSkillFast and arg_11_1:hasSkillFast(20413)) then
		if B and B.refreshFairyTailBoardAuras then
			B.refreshFairyTailBoardAuras(arg_11_0)
		end
	elseif B and B.isSangenSummoningCard and B.isSangenSummoningCard(arg_11_1) then
		if B.refreshSangenBoardAuras then
			B.refreshSangenBoardAuras(arg_11_0)
		end
	elseif B and B.isTheEnd21199Card and B.isTheEnd21199Card(arg_11_1) then
		if B.refreshMinecraftBoardAuras then
			B.refreshMinecraftBoardAuras(arg_11_0)
		end
	elseif B and B.isSanVuon21202Card and B.isSanVuon21202Card(arg_11_1) then
		arg_11_1._sanVuon20596Entered = nil
		if B.refreshPvzBoardAuras then
			B.refreshPvzBoardAuras(arg_11_0)
		end
	elseif B and B.isBinNguyen21204Card and B.isBinNguyen21204Card(arg_11_1) then
		arg_11_1._liqi20644ReplacedThisStep = nil
		if B.refreshLiqiBoardAuras then
			B.refreshLiqiBoardAuras(arg_11_0)
		end
	elseif arg_11_1._infoId == 21212 or (arg_11_1.isInfoId and arg_11_1:isInfoId(21212)) or (arg_11_1.hasSkillFast and arg_11_1:hasSkillFast(20745)) then
		if B and B.refreshUnderground21212BoardStats then
			B.refreshUnderground21212BoardStats(arg_11_0)
		end
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_11_0, arg_11_1)
	end
end

function var_0_0.addCardToRare(arg_12_0, arg_12_1)
	table.insert(arg_12_0._rareCards, arg_12_1)

	arg_12_1._pos = #arg_12_0._rareCards
	arg_12_1._status = BattleData.CardStatus.rare

	lc.clearTable(arg_12_1._saved)
	arg_12_1:setDieStat()
	if arg_12_1._sourceStatus == BattleData.CardStatus.grave and B and B.isBlueArchiveCard and B.isBlueArchiveCard(arg_12_1) and B.refreshBlueArchiveBoardAuras then
		B.refreshBlueArchiveBoardAuras(arg_12_0)
	end
	if arg_12_0 and arg_12_0._opponent and B and B.tryTriggerErzaAtaraxia20845OnOppoHand and (not B.canTriggerErza20845OutsideAccountStatus or B.canTriggerErza20845OutsideAccountStatus(arg_12_0._opponent)) then
		B.tryTriggerErzaAtaraxia20845OnOppoHand(arg_12_0._opponent)
	end
end

function var_0_0.addCardToPile(arg_13_0, arg_13_1)
	if arg_13_1._triggerCard and (arg_13_1._triggerCard:hasSkillFast(9310) or arg_13_1._triggerCard:hasSkillFast(9694) or arg_13_1._triggerCard:hasSkillFast(7405) or arg_13_1._triggerCard:hasSkillFast(20898)) then
		arg_13_1._saved._pos = 1
	elseif arg_13_1._triggerCard and (arg_13_1._triggerCard:hasSkillFast(9343) or arg_13_1._triggerCard:hasSkillFast(4853) or arg_13_1._triggerCard:hasSkillFast(8139) or arg_13_1._triggerCard:hasSkillFast(14740) or arg_13_1._triggerCard:isInfoId(12330)) then
		arg_13_1._saved._pos = #arg_13_0._pileCards + 1
	end

	if arg_13_1._saved._pos and type(arg_13_1._saved._pos) == "table" then
		local var_13_0 = arg_13_1._saved._pos

		for iter_13_0 = #var_13_0, 1, -1 do
			local var_13_1 = arg_13_0:getCardById(var_13_0[iter_13_0])

			for iter_13_1 = 1, #arg_13_0._pileCards do
				if arg_13_0._pileCards[iter_13_1] == var_13_1 then
					table.remove(arg_13_0._pileCards, iter_13_1)

					break
				end
			end

			table.insert(arg_13_0._pileCards, 1, var_13_1)
		end
	else
		local var_13_2 = arg_13_1._saved._pos and arg_13_1._saved._pos > 0 and arg_13_1._saved._pos <= #arg_13_0._pileCards + 1 and arg_13_1._saved._pos or math.floor(arg_13_0:getRandom() * (#arg_13_0._pileCards + 1)) + 1

		table.insert(arg_13_0._pileCards, var_13_2, arg_13_1)
	end

	if arg_13_1._statusVal == BattleData.CardStatusVal.b2g_kill_by_attack then
		if arg_13_1._triggerCard and arg_13_1._triggerCard:hasSkillFast(6058) then
			arg_13_0:randomPile()
		end
	elseif arg_13_1._triggerCard and (arg_13_1._triggerCard:hasSkillFast(3262) or arg_13_1._triggerCard:hasSkillFast(20270)) then
		arg_13_0:randomPile()
	else
		for iter_13_2 = 1, #arg_13_0._pileCards do
			arg_13_0._pileCards[iter_13_2]._pos = iter_13_2
		end
	end

	arg_13_1._status = BattleData.CardStatus.pile
	arg_13_1._hikari20641Triggered = nil

	lc.clearTable(arg_13_1._saved)

	if arg_13_1._statusVal == BattleData.CardStatusVal.b2g_kill_by_attack then
		arg_13_1:setDieStat()
		if B and B.tryTriggerMayCatCo20600OnAllyBattleDestroy then
			B.tryTriggerMayCatCo20600OnAllyBattleDestroy(arg_13_1)
		end
	end
	if arg_13_1._sourceStatus == BattleData.CardStatus.grave and B and B.isBlueArchiveCard and B.isBlueArchiveCard(arg_13_1) and B.refreshBlueArchiveBoardAuras then
		B.refreshBlueArchiveBoardAuras(arg_13_0)
	end
end

function var_0_0.addCardToHand(arg_14_0, arg_14_1)
	if #arg_14_0._handCards == Data.MAX_CARD_COUNT_IN_HAND then
		if arg_14_1._type == Data.CardType.rare then
			arg_14_1._destStatus = BattleData.CardStatus.rare

			arg_14_0:addCardToRare(arg_14_1)
		else
			arg_14_1._destStatus = BattleData.CardStatus.grave

			arg_14_0:addCardToGrave(arg_14_1)
		end

		return
	end

	if arg_14_0._mark2512 ~= nil and arg_14_0._round >= arg_14_0._mark2512 and arg_14_0._round <= arg_14_0._mark2512 + 3 and arg_14_1._sourceStatus == BattleData.CardStatus.pile and arg_14_1._atk ~= nil and arg_14_1._atk >= 1500 then
		arg_14_1._destStatus = BattleData.CardStatus.grave

		arg_14_0:addCardToGrave(arg_14_1)

		return
	end

	table.insert(arg_14_0._handCards, arg_14_1)

	arg_14_1._pos = #arg_14_0._handCards

	if arg_14_1._saved._addSkills ~= nil then
		for iter_14_0 = 1, #arg_14_1._saved._addSkills do
			arg_14_1:addSkill(arg_14_1._saved._addSkills[iter_14_0], 1, BattleData.SkillProvider.given)
		end

		arg_14_1._saved._addSkills = nil
	end

	arg_14_1._mark5249 = nil
	arg_14_1._creeper20546Triggered = nil
	arg_14_1._hikari20641Triggered = nil
	arg_14_1._20764Triggered = nil
	arg_14_1._20769Banished = nil
	arg_14_1._handledBy20764 = nil
	arg_14_1._handledBy20768 = nil
	arg_14_1._drawnByDrawEffect = nil
	arg_14_1._status = BattleData.CardStatus.hand
	arg_14_1._onHandRound = arg_14_0._round
	arg_14_1._onHandCard = arg_14_1._triggerCard

	lc.clearTable(arg_14_1._saved)

	if B and B.refreshPtbd20621Auras then
		B.refreshPtbd20621Auras(arg_14_0)
	end
	if arg_14_1._sourceStatus == BattleData.CardStatus.grave and B and B.isBlueArchiveCard and B.isBlueArchiveCard(arg_14_1) and B.refreshBlueArchiveBoardAuras then
		B.refreshBlueArchiveBoardAuras(arg_14_0)
	end
	if B and B.tryTriggerErzaAtaraxia20845OnOppoHand and (not B.canTriggerErza20845OutsideAccountStatus or B.canTriggerErza20845OutsideAccountStatus(arg_14_0)) then
		B.tryTriggerErzaAtaraxia20845OnOppoHand(arg_14_0)
	end
end

function var_0_0.addCardToBoard(arg_15_0, arg_15_1)
	if arg_15_1._type == Data.CardType.magic or arg_15_1._type == Data.CardType.trap then
		arg_15_0:addCardToGrave(arg_15_1)
		return
	end

	if arg_15_1:isMonsterRare() then
		local var_15_0
		local isUniqueBlocked = false
		if arg_15_1._infoId == 12381 or (arg_15_1.isInfoId and arg_15_1:isInfoId(12381)) or (arg_15_1.hasSkillFast and arg_15_1:hasSkillFast(6018)) then
			for _, bc in ipairs(arg_15_0:getBoardCards()) do
				if bc and bc ~= arg_15_1 and bc:isAlive() and bc._destStatus ~= BattleData.CardStatus.grave and bc._destStatus ~= BattleData.CardStatus.leave and (bc._infoId == arg_15_1._infoId or (bc.isInfoId and bc:isInfoId(arg_15_1._infoId))) then
					isUniqueBlocked = true
					break
				end
			end
		end

		if isUniqueBlocked then
			var_15_0 = nil
		elseif arg_15_1._infoId == 40729 or arg_15_1._infoId == 40731 or arg_15_1._infoId == 40776 or arg_15_1._infoId == 40796 or arg_15_1._infoId == 40805 or arg_15_1._infoId == 40810 or arg_15_1._infoId == 40831 or arg_15_1._infoId == 40832 or arg_15_1._infoId == 40833 or arg_15_1._infoId == 40836 or arg_15_1._infoId == 40838 or arg_15_1._infoId == 40839 or arg_15_1._infoId == 40840 or arg_15_1._infoId == 40843 or arg_15_1._infoId == 40846 or arg_15_1._infoId == 40847 or arg_15_1._infoId == 40848 or arg_15_1._infoId == 40852 or arg_15_1._infoId == 40853 or arg_15_1._infoId == 40854 or (B and B.isTrickStarCustomLinkCard and B.isTrickStarCustomLinkCard(arg_15_1)) or (B and B.isEsDanChu40853Card and B.isEsDanChu40853Card(arg_15_1)) or (B and B.isEsChiChiEmEm40854Card and B.isEsChiChiEmEm40854Card(arg_15_1)) or (arg_15_1._saved and arg_15_1._saved._bypassLink) then
			var_15_0 = arg_15_1._saved._pos and (arg_15_0:isLinkPosEmpty(arg_15_1._saved._pos) or arg_15_0:isBoardPosEmpty(arg_15_1._saved._pos)) and arg_15_1._saved._pos or (arg_15_0:getEmptyLinkPos(arg_15_1) or arg_15_0:getEmptyBoardPos(arg_15_1))
		elseif arg_15_1:isStatusValLinkSummon() then
			var_15_0 = arg_15_1._saved._pos and arg_15_0:isLinkPosEmpty(arg_15_1._saved._pos) and arg_15_1._saved._pos or arg_15_0:getEmptyLinkPos(arg_15_1)
		else
			local desiredPos = arg_15_1._saved._pos
			local isDesiredEmpty = desiredPos and desiredPos >= 1 and desiredPos <= Data.MAX_CARD_COUNT_ON_BOARD and not arg_15_0:isBoardPosLocked(desiredPos) and (arg_15_0._boardCards[desiredPos] == nil or arg_15_0._boardCards[desiredPos] == arg_15_1 or arg_15_0._boardCards[desiredPos]._destStatus == BattleData.CardStatus.grave or arg_15_0._boardCards[desiredPos]._destStatus == BattleData.CardStatus.leave)
			var_15_0 = isDesiredEmpty and desiredPos or arg_15_0:getEmptyBoardPos(arg_15_1)
		end

		if var_15_0 == nil and not isUniqueBlocked then
			for iter_pos = 1, Data.MAX_CARD_COUNT_ON_BOARD do
				if not arg_15_0:isBoardPosLocked(iter_pos) then
					local c = arg_15_0._boardCards[iter_pos]
					if c == nil or c == arg_15_1 or c._destStatus == BattleData.CardStatus.grave or c._destStatus == BattleData.CardStatus.leave then
						var_15_0 = iter_pos
						break
					end
				end
			end
		end

		arg_15_1._saved._pos = nil

		if var_15_0 ~= nil then
			if arg_15_0._boardCards[var_15_0] ~= nil and arg_15_0._boardCards[var_15_0] ~= arg_15_1 then
				local oldC = arg_15_0._boardCards[var_15_0]
				arg_15_0:changeCardStatus(oldC, BattleData.CardStatus.board, BattleData.CardStatus.grave, BattleData.CardStatusVal.b2g_sacrifice, arg_15_1)
				arg_15_0._boardCards[var_15_0] = nil
			end
			arg_15_0._boardCards[var_15_0] = arg_15_1
			arg_15_0._isBoardDirty = true
			arg_15_1._pos = var_15_0

			if arg_15_1._saved._bind ~= nil then
				arg_15_1:addBind(arg_15_1._saved._bind)

				arg_15_1._saved._bind = nil
			end

			if arg_15_1._type == Data.CardType.monster then
				arg_15_1._monsterTarget = arg_15_1._saved._monsterTarget
			end

			-- PRINCESS LABRYNTH (12381): Khi len san, trong luot la bai nay duoc trieu hoi, phe ta chi co the trieu hoi dac biet quai "Labrynth"
			if arg_15_1._infoId == 12381 or (arg_15_1.isInfoId and arg_15_1:isInfoId(12381)) then
				local turnId = (arg_15_0._round or 0) * 1000 + (arg_15_0._opponent and arg_15_0._opponent._round or 0)
				arg_15_0._onlyLabrynthSpecialTurn = turnId
			end
			if not (arg_15_1.isStatusValNotSummon and arg_15_1:isStatusValNotSummon()) then
				if arg_15_1._infoId == 12455 or (arg_15_1.isInfoId and arg_15_1:isInfoId(12455)) then
					arg_15_1._maliss20711SummonTurn = B.getBattleTurnId(arg_15_0)
				elseif not (arg_15_1.isStatusValNormalSummon and arg_15_1:isStatusValNormalSummon()) then
					if arg_15_1._infoId == 40827 or (arg_15_1.isInfoId and arg_15_1:isInfoId(40827)) or (arg_15_1.hasSkillFast and arg_15_1:hasSkillFast(20720)) then
						arg_15_1._maliss20720SummonTurn = B.getBattleTurnId(arg_15_0)
					elseif arg_15_1._infoId == 40828 or (arg_15_1.isInfoId and arg_15_1:isInfoId(40828)) or (arg_15_1.hasSkillFast and arg_15_1:hasSkillFast(20722)) then
						arg_15_1._maliss20722SummonTurn = B.getBattleTurnId(arg_15_0)
					end
				end
			end
			if arg_15_1._pendingProMax20730Shields then
				arg_15_1._pendingProMax20730Shields = nil
				arg_15_0:incShield(arg_15_1, { 11002, 11003, 11004 }, false, false, arg_15_1._id, 20730, Data.SkillMode.initiative_leave)
				arg_15_1._needAccount = true
			end

			-- Labrynth Special Summon ATK Boost (20167, 20177, 20186): ATK += ("Labrynth" Traps in GL) * 300
			local isSpSummon1 = (B and B.isSpecialSummon and B.isSpecialSummon(arg_15_1)) or (arg_15_1.isStatusValSpecialSummon and arg_15_1:isStatusValSpecialSummon()) or ((arg_15_1:isMonster() or arg_15_1:isMonsterRare()) and not (arg_15_1.isStatusValNormalSummon and arg_15_1:isStatusValNormalSummon()) and not (arg_15_1.isStatusValNotSummon and arg_15_1:isStatusValNotSummon()))
			if (arg_15_1._infoId == 12379 or arg_15_1._infoId == 12380 or arg_15_1._infoId == 12381) and (isSpSummon1 or arg_15_1._statusVal == BattleData.CardStatusVal.h2b_normal or arg_15_1._statusVal == BattleData.CardStatusVal.p2b_normal or arg_15_1._statusVal == BattleData.CardStatusVal.g2b_normal or arg_15_1._statusVal == BattleData.CardStatusVal.l2b_normal) then
				local trapCount = 0
				for _, c in ipairs(arg_15_0:getBattleCards("G")) do
					if (c:isTrap() or c._type == Data.CardType.trap) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) then
						trapCount = trapCount + 1
					end
				end
				for _, c in ipairs(arg_15_0:getBattleCards("L")) do
					if (c:isTrap() or c._type == Data.CardType.trap) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) then
						trapCount = trapCount + 1
					end
				end
				local atkBonus = trapCount * 300
				if atkBonus > 0 then
					arg_15_1._atk = arg_15_1._atk + atkBonus
					if arg_15_1._maxAtk then
						arg_15_1._maxAtk = arg_15_1._maxAtk + atkBonus
					end
				end
			end

			-- LADY LABRYNTH (12379 / 20172): Draw 1 when 8★ Labrynth monster (except Lady) summoned
			if (arg_15_1:isKeyword(308) or (arg_15_1._info and arg_15_1._info._keyword == 308)) and arg_15_1:getStar() == 8 and arg_15_1._infoId ~= 12379 then
				if (arg_15_0._castedSkillCounts[20172] or 0) == 0 and #arg_15_0:getBattleCardsByInfoId("B", 12379) > 0 then
					arg_15_0._castedSkillCounts[20172] = 1
					arg_15_0:drawCards(1)
				end
			end

			-- Hướng dương (12389 / 20244): Khi lên sân: lấy 1 lá <Sun> (21176) từ bộ bài / mộ bài / mộ loại bỏ lên tay
			if arg_15_1._infoId == 12389 or arg_15_1:isInfoId(12389) or arg_15_1:hasSkillFast(20244) then
				if B and B.collectSun21176FromPGLToHand then
					B.collectSun21176FromPGLToHand(arg_15_0, arg_15_1, 20244, 1, Data.SkillMode.b2b_summon)
				end
			end
			-- Hướng dương 2 (40812 / 20576): 1 lượt 1 lần, khi lên sân: lấy 2 lá <Sun> (21176) từ P/G/L lên tay
			if (arg_15_1._infoId == 40812 or arg_15_1:isInfoId(40812) or arg_15_1:hasSkillFast(20576)) and B and B.tryTriggerHuongDuong40812OnEnter then
				B.tryTriggerHuongDuong40812OnEnter(arg_15_0, arg_15_1)
			end

			if (arg_15_0._battleType == Data.BattleType.PVP_room and arg_15_0._round == 1) or (arg_15_0._isAttacker and arg_15_0._round == (arg_15_0._battleType == Data.BattleType.PVP_room and 2 or 1) and arg_15_0._battleType ~= Data.BattleType.unittest and arg_15_0._battleType ~= Data.BattleType.teach) or arg_15_1._statusVal == BattleData.CardStatusVal.r2b_compose_ex or arg_15_1._statusVal == BattleData.CardStatusVal.g2b_decompose or arg_15_1._statusVal == BattleData.CardStatusVal.r2b_sync_attack_frozen or arg_15_1._statusVal == BattleData.CardStatusVal.r2b_xyz_attack_frozen then
				arg_15_1._canAttack = false
			else
				arg_15_1._canAttack = true
			end

			local var_15_1 = false
			local var_15_2 = false
			local var_15_3 = false
			local var_15_4 = false
			local var_15_5 = false

			if arg_15_1._statusVal == BattleData.CardStatusVal.g2b_attack_frozen_def then
				var_15_4 = true
				var_15_1 = true
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.h2b_attack_frozen or arg_15_1._statusVal == BattleData.CardStatusVal.g2b_attack_frozen or arg_15_1._statusVal == BattleData.CardStatusVal.p2b_attack_frozen or arg_15_1._statusVal == BattleData.CardStatusVal.b2b_oppo_once_attack_frozen and arg_15_1._isBorrowed or arg_15_1._statusVal == BattleData.CardStatusVal.b2b_oppo_forever_attack_frozen then
				var_15_4 = true
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.g2b_def or arg_15_1._statusVal == BattleData.CardStatusVal.g2b_oppo_def or arg_15_1._statusVal == BattleData.CardStatusVal.p2b_def or arg_15_1._statusVal == BattleData.CardStatusVal.h2b_def or arg_15_1._statusVal == BattleData.CardStatusVal.e2b_def or arg_15_1._statusVal == BattleData.CardStatusVal.e2b_5039 or arg_15_1._statusVal == BattleData.CardStatusVal.e2x_fast_def or arg_15_1._statusVal == BattleData.CardStatusVal.e2b_5224 or arg_15_1._statusVal == BattleData.CardStatusVal.e2b_from_temp_leave_def or arg_15_1._statusVal == BattleData.CardStatusVal.h2b_oppo_special_def then
				var_15_1 = true
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.g2b_disable_posture_ex then
				var_15_3 = true
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.g2b_def_disable_posture or arg_15_1._statusVal == BattleData.CardStatusVal.g2b_oppo_def_disable_posture then
				var_15_1 = true
				var_15_2 = true
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.h2b_ceremony_frozen then
				var_15_5 = true
			end

			if arg_15_0._lockSpecialSummonDefPosture and not arg_15_1:isStatusValNotSummon() then
				var_15_1 = true
			end

			-- Zenitsu (12398 / 20264): Khi duoc trieu hoi len san, chuyen sang the phong thu (Khong the thay doi tu the trong luot nay)
			if (arg_15_1:isInfoId(12398) or arg_15_1._infoId == 12398 or arg_15_1:hasSkillFast(20264)) and not arg_15_1:isStatusValNotSummon() then
				var_15_1 = true
				var_15_2 = true
				arg_15_0:incNegativeStatus(arg_15_1, {
					BattleData.NegativeType.disablePosture
				}, false, arg_15_1._id, 20264, Data.SkillMode.once)
			end

			if B and B.isActiveSynchro6421Card and B.isActiveSynchro6421Card(arg_15_1, arg_15_0, true) then
				B.applySynchro6421TurnLock(arg_15_0, arg_15_1)
				arg_15_1._mjeSummonUnnegatable = true
				arg_15_1._mark6485 = true
			end
			if arg_15_0._opponent and not arg_15_0._opponent._isSkillDisabledBy6421 and not arg_15_1:isStatusValNotSummon() and arg_15_1:isMonsterRare() then
				local var_opp_kybaby = #arg_15_0._opponent:getBattleCardsByInfoId("B", 12315) > 0 or arg_15_0._opponent:hasBattleCardsBySkillFast("B", 14639) or (B and B.hasMaiHoa30615Tier and B.hasMaiHoa30615Tier(arg_15_0._opponent, 6) ~= nil)
				if var_opp_kybaby then
					var_15_1 = true
					var_15_2 = true
					var_15_kybaby = true
					arg_15_0:incNegativeStatus(arg_15_1, {
						BattleData.NegativeType.disablePosture,
						BattleData.NegativeType.cold
					}, false, arg_15_1._id, 14639, Data.SkillMode.once)
					arg_15_0:incNegativeValue(arg_15_1, BattleData.NegativeType.disablePosture, 2, Data.AggregateType.max, arg_15_1._id, 14639, Data.SkillMode.once)
				end

				local var_opp_dragons = arg_15_0._opponent:getBattleCardsByInfoId("B", 12316)
				if #var_opp_dragons > 0 or arg_15_0._opponent:hasBattleCardsBySkillFast("B", 14648) then
					local dmg = (arg_15_0._fortress._hp > 8000) and 400 or 200
					local dragon_id = #var_opp_dragons > 0 and var_opp_dragons[1]._id or 12316
					arg_15_0._opponent:addDamage(arg_15_0._fortress, dmg, dragon_id, 14648, Data.SkillMode.magic)
				end

				local var_opp_kypham = arg_15_0._opponent:getBattleCardsByInfoId("B", 40727)
				if #var_opp_kypham == 0 then
					var_opp_kypham = arg_15_0._opponent:getBattleCardsBySkillFast("B", 14681)
				end
				if #var_opp_kypham > 0 then
					local opp_star = arg_15_1:getStar() or 0
					if opp_star > 0 then
						local heal_amt = opp_star * 100
						local kp_id = var_opp_kypham[1]._id
						arg_15_0._opponent:incHp(arg_15_0._opponent._fortress, heal_amt, false, kp_id, 14681, Data.SkillMode.once, true)
					end
				end

				local var_opp_loioa = arg_15_0._opponent:getBattleCardsByInfoId("B", 12322)
				if #var_opp_loioa == 0 then
					var_opp_loioa = arg_15_0._opponent:getBattleCardsBySkillFast("B", 14695)
				end
				if #var_opp_loioa > 0 and (arg_15_1:isEffectMonster() or (not arg_15_1:isNormalMonster() and arg_15_1:isMonsterRare())) then
					local loioa = var_opp_loioa[1]
					local owner = loioa._owner
					local oppo = owner and owner._opponent
					local turnId = (owner and owner._round or 0) * 1000 + (oppo and oppo._round or 0)
					if loioa._loioaNegateTurn ~= turnId then
						loioa._loioaNegateTurn = turnId
						arg_15_1._mark9617 = true
						arg_15_1._isCardSkillDisabledInRound = true
						if arg_15_1.disableUnderSkills then
							arg_15_1:disableUnderSkills()
						end
						arg_15_0:incNegativeStatus(arg_15_1, {
							BattleData.NegativeType.disableSkill
						}, false, loioa._id, 14695, Data.SkillMode.once)
						arg_15_0:incNegativeValue(arg_15_1, BattleData.NegativeType.disableSkill, 2, Data.AggregateType.max, loioa._id, 14695, Data.SkillMode.once)
					end
				end
			end

				-- Opponent Special Summon triggers (20174, 20180, 20191)
				local isSpSummon2 = (B and B.isSpecialSummon and B.isSpecialSummon(arg_15_1)) or (arg_15_1.isStatusValSpecialSummon and arg_15_1:isStatusValSpecialSummon()) or ((arg_15_1:isMonster() or arg_15_1:isMonsterRare()) and not (arg_15_1.isStatusValNormalSummon and arg_15_1:isStatusValNormalSummon()) and not (arg_15_1.isStatusValNotSummon and arg_15_1:isStatusValNotSummon()))
				if (isSpSummon2 or arg_15_1._destStatusVal == BattleData.CardStatusVal.h2b_normal or arg_15_1._destStatusVal == BattleData.CardStatusVal.p2b_normal or arg_15_1._destStatusVal == BattleData.CardStatusVal.g2b_normal or arg_15_1._destStatusVal == BattleData.CardStatusVal.l2b_normal) and not arg_15_1._mjeSummonUnnegatable then
					local labOppo = arg_15_0._opponent
					if labOppo and (labOppo._castedSkillCounts[20174] or 0) == 0 and #labOppo:getBattleCardsByInfoId("B", 12379) > 0 then
						labOppo._castedSkillCounts[20174] = 1
						arg_15_0:setCardStatus(arg_15_1, BattleData.CardStatus.grave, 12379, 20174, Data.SkillMode.once, BattleData.CardStatusVal.b2g_destroy)
					elseif labOppo and (labOppo._castedSkillCounts[20180] or 0) == 0 then
						local lovely12380 = nil
						for _, lc in ipairs(labOppo:getBattleCardsByInfoId("B", 12380)) do
							if lc and lc:isAlive() and (not lc.canCastMonsterSkill or lc:canCastMonsterSkill()) then
								lovely12380 = lc
								break
							end
						end
						if lovely12380 then
							local sacCands = {}
							for _, bc in ipairs(labOppo:getBoardCards()) do
								if bc and bc:isAlive() and bc._destStatus ~= BattleData.CardStatus.grave and bc._destStatus ~= BattleData.CardStatus.leave
									and (bc:isMonster() or bc:isMonsterRare() or bc._type == Data.CardType.monster or bc._type == Data.CardType.rare)
									and (bc:isKeyword(308) or (bc._info and bc._info._keyword == 308))
									and not (bc.isXYZ and bc:isXYZ()) and not (bc.isLink and bc:isLink())
									and (bc:getStar() or 99) <= 4
									and (not bc.hasSkillFast or (not bc:hasSkillFast(9348) and not bc:hasSkillFast(13033)))
									and (not bc.canChangeToGrave or bc:canChangeToGrave()) then
									table.insert(sacCands, bc)
								end
							end
							if #sacCands > 0 then
								local rRand = (labOppo and labOppo.getRandom and labOppo:getRandom()) or (arg_15_0 and arg_15_0.getRandom and arg_15_0:getRandom()) or math.random()
								local rIdx = (#sacCands == 1) and 1 or math.min(#sacCands, math.floor(rRand * #sacCands) + 1)
								local sacCard = sacCands[rIdx]
								labOppo._castedSkillCounts[20180] = 1
								labOppo:changeCardStatus(sacCard, sacCard._status, BattleData.CardStatus.grave, BattleData.CardStatusVal.b2g_sacrifice, lovely12380)
								arg_15_0:changeCardStatus(arg_15_1, BattleData.CardStatus.board, BattleData.CardStatus.grave, BattleData.CardStatusVal.x2g_oppo, lovely12380)
							end
						end
					end

					if labOppo and (labOppo._castedSkillCounts[20191] or 0) == 0 and #labOppo:getBattleCardsByInfoId("B", 12381) > 0 and #labOppo:getBattleCards("R") <= 3 then
						local hasAlivePrincess = false
						for _, pc in ipairs(labOppo:getBattleCardsByInfoId("B", 12381)) do
							if pc and pc:isAlive() and (not pc.canCastMonsterSkill or pc:canCastMonsterSkill()) then
								hasAlivePrincess = true
								break
							end
						end
						local sv20191 = arg_15_1._statusVal
						local isExtraDeckSS = (
							arg_15_1._sourceStatus == BattleData.CardStatus.rare
							or (BattleData.CardStatusVal.z2b_normal ~= nil and (arg_15_1._destStatusVal == BattleData.CardStatusVal.z2b_normal or sv20191 == BattleData.CardStatusVal.z2b_normal))
							or (arg_15_1.isStatusValComposeSummon and arg_15_1:isStatusValComposeSummon())
							or (arg_15_1.isStatusValSyncSummon and arg_15_1:isStatusValSyncSummon())
							or (arg_15_1.isStatusValXYZSummon and arg_15_1:isStatusValXYZSummon())
							or (arg_15_1.isStatusValLinkSummon and arg_15_1:isStatusValLinkSummon())
							or (sv20191 ~= nil and (sv20191 == BattleData.CardStatusVal.r2b_oppo or sv20191 == BattleData.CardStatusVal.r2b_2244))
						)
						if hasAlivePrincess and isExtraDeckSS then
							labOppo._castedSkillCounts[20191] = 1
							arg_15_0:setCardStatus(arg_15_1, BattleData.CardStatus.grave, 12381, 20191, Data.SkillMode.once, BattleData.CardStatusVal.b2g_destroy)
						end
					end
				end

			if arg_15_1._infoId == 12324 or arg_15_1:hasSkillFast(14700) then
				local cur_lp = math.min(10000, math.max(0, (arg_15_0._fortress and arg_15_0._fortress._hp) or arg_15_0._hp or 8000))
				arg_15_1._htAtk = cur_lp
				arg_15_1._maxAtk = 0
				arg_15_1._atk = cur_lp
			end

			if arg_15_1._infoId == 12325 or arg_15_1:hasSkillFast(14705) then
				local has_lht = #arg_15_0:getBattleCardsByInfoId("BCSD", 21134) > 0
				if has_lht then
					arg_15_0:incShield(arg_15_1, { 12008, 12009, 12010 }, false, false, arg_15_1._id, 14705, Data.SkillMode.using)
				end
			end
			if arg_15_1._infoId == 12326 or arg_15_1:hasSkillFast(14706) then
				arg_15_0:incShield(arg_15_1, { 12008, 12009, 12010 }, false, false, arg_15_1._id, 14706, Data.SkillMode.using)
				arg_15_1._atk = 2000
				arg_15_1._hp = 2800
				arg_15_1._maxAtk = 2000
				arg_15_1._maxHp = 2800
				if B and B.refreshVuongLam12326Auras then
					B.refreshVuongLam12326Auras(arg_15_0)
				end
			end
			if arg_15_1._infoId == 12327 or arg_15_1:hasSkillFast(14717) or arg_15_1:hasSkillFast(20532) then
				arg_15_0:incShield(arg_15_1, { 12008, 12009, 12010 }, false, false, arg_15_1._id, 14717, Data.SkillMode.using)
			end
			if (arg_15_1._infoId == 12325 or arg_15_1:hasSkillFast(20534)) and B and B.refreshDonThien20534Auras then
				B.refreshDonThien20534Auras(arg_15_0)
			end
			if (arg_15_1._infoId == 12328 or arg_15_1:hasSkillFast(14723)) and B and B.onVuongLamPT14723EnterBoard then
				B.onVuongLamPT14723EnterBoard(arg_15_0, arg_15_1)
			end
			if arg_15_1._infoId == 40731 or arg_15_1:hasSkillFast(14727) then
				arg_15_0:incShield(arg_15_1, { 12008, 12009, 12010 }, false, false, arg_15_1._id, 14727, Data.SkillMode.using)
			end
			if arg_15_1._infoId == 40734 or arg_15_1:hasSkillFast(14394) then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMagic] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoTrap] = true
				arg_15_0:incShield(arg_15_1, { 12008, 12009, 12010 }, false, false, arg_15_1._id, 12008, Data.SkillMode.using)
			end
			if arg_15_1._infoId == 40736 or arg_15_1:hasSkillFast(14750) then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMagic] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoTrap] = true
				arg_15_0:incShield(arg_15_1, { 12008, 12009, 12010 }, false, false, arg_15_1._id, 14750, Data.SkillMode.using)
			end
			if arg_15_1._infoId == 40737 or arg_15_1:hasSkillFast(14754) then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMonster] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMagic] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExTrap] = true
				arg_15_0:incShield(arg_15_1, { 12002, 12003, 12004 }, false, false, arg_15_1._id, 14754, Data.SkillMode.using)
			end
			if arg_15_1._infoId == 40739 or arg_15_1:hasSkillFast(14764) then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMonster] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMagic] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExTrap] = true
				arg_15_0:incShield(arg_15_1, { 12002, 12003, 12004 }, false, false, arg_15_1._id, 14764, Data.SkillMode.using)
			end
			if (arg_15_1:hasSkillFast(12008) or (arg_15_1._info and B.tableContain(arg_15_1._info._skillId, 12008))) and not arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] = true
				if B and B.isPaleozoicTokenMonster and B.isPaleozoicTokenMonster(arg_15_1) then
					arg_15_0:incShield(arg_15_1, { 12008 }, false, false, arg_15_1._id, 12008, Data.SkillMode.using)
				else
					arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMagic] = true
					arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoTrap] = true
					arg_15_0:incShield(arg_15_1, { 12008, 12009, 12010 }, false, false, arg_15_1._id, 12008, Data.SkillMode.using)
				end
			end
			if not (arg_15_1:hasSkillFast(12008) or (arg_15_1._info and B.tableContain(arg_15_1._info._skillId, 12008))) and arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] and (arg_15_1:isKeyword(21) or arg_15_1:isKeyword(204) or (arg_15_1._info and (arg_15_1._info._keyword == 21 or arg_15_1._info._keyword == 204))) then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] = false
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMagic] = false
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoTrap] = false
				arg_15_0:decShield(arg_15_1, { 12008, 12009, 12010 }, false, arg_15_1._id, 12008)
			end
			if (arg_15_1._infoId == 12402 or arg_15_1:isInfoId(12402) or arg_15_1._infoId == 40853 or (B and B.isEsDanChu40853Card and B.isEsDanChu40853Card(arg_15_1))) and not arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMonster] then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMonster] = true
				arg_15_0:incShield(arg_15_1, { 12002 }, false, false, arg_15_1._id, 12002, Data.SkillMode.using)
			elseif arg_15_1._infoId ~= 12402 and arg_15_1._infoId ~= 40853 and not (B and B.isEsDanChu40853Card and B.isEsDanChu40853Card(arg_15_1)) and (arg_15_1:hasSkillFast(12002) or (arg_15_1._info and B.tableContain(arg_15_1._info._skillId, 12002)) or arg_15_1._infoId == 40745) and not arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMonster] then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMonster] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMagic] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExTrap] = true
				arg_15_0:incShield(arg_15_1, { 12002, 12003, 12004 }, false, false, arg_15_1._id, 12002, Data.SkillMode.using)
			end
			if (arg_15_1._infoId == 40784 or arg_15_1:isInfoId(40784)) and not arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMagic] then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExMagic] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExTrap] = true
				arg_15_0:incShield(arg_15_1, { 12003, 12004 }, false, false, arg_15_1._id, 12003, Data.SkillMode.using)
			end
			if arg_15_1._infoId == 40730 or arg_15_1:hasSkillFast(14719) then
				if not arg_15_1._tsAwakened then
					arg_15_1._negativeStatus[BattleData.NegativeType.manacle] = true
					arg_15_1._negativeStatus[BattleData.NegativeType.atkFrozen] = true
					arg_15_1._atk = 8000
					arg_15_1._hp = 8000
					arg_15_1._maxAtk = 8000
					arg_15_1._maxHp = 8000
				else
					arg_15_1._negativeStatus[BattleData.NegativeType.manacle] = false
					arg_15_1._negativeStatus[BattleData.NegativeType.atkFrozen] = false
					arg_15_1._atk = 16000
					arg_15_1._hp = 16000
					arg_15_1._maxAtk = 16000
					arg_15_1._maxHp = 16000
				end
			end

			if arg_15_1._infoId == 21134 then
				local donthiens = arg_15_0:getBattleCardsByInfoId("B", 12325)
				for _, dt in ipairs(donthiens) do
					arg_15_0:incShield(dt, { 12008, 12009, 12010 }, false, false, dt._id, 14705, Data.SkillMode.using)
				end
			end

			if arg_15_1._infoId == 40748 or arg_15_1:isInfoId(40748) then
				arg_15_0:incShield(arg_15_1, { 12007 }, false, false, arg_15_1._id, 12007, Data.SkillMode.using)
			end
			if arg_15_1._infoId == 12338 or arg_15_1:isInfoId(12338) then
				arg_15_0:incShield(arg_15_1, { 12007 }, false, false, arg_15_1._id, 12007, Data.SkillMode.using)
			end
			if arg_15_1._infoId == 12445 or arg_15_1:isInfoId(12445) then
				arg_15_0:incShield(arg_15_1, { 12007 }, false, false, arg_15_1._id, 12007, Data.SkillMode.using)
			end
			if arg_15_1._infoId == 40535 or arg_15_1:isInfoId(40535) or arg_15_1:hasSkillFast(14771) then
				arg_15_0._has40535OnBoard = true
				local allies = arg_15_0:getBoardCards()
				for _, c in ipairs(allies) do
					if (c:isMonsterRare() or c._type == Data.CardType.monster) and (c:isKeyword(21) or c:isKeyword(204) or (c._info and (c._info._keyword == 21 or c._info._keyword == 204))) then
						if not c._positiveStatus[BattleData.PositiveType.shieldOppoMonster] then
							c._positiveStatus[BattleData.PositiveType.shieldOppoMonster] = true
							c._positiveStatus[BattleData.PositiveType.shieldOppoMagic] = true
							c._positiveStatus[BattleData.PositiveType.shieldOppoTrap] = true
							arg_15_0:incShield(c, { 12008, 12009, 12010 }, false, false, c._id, 12008, Data.SkillMode.using)
						end
					end
				end
			end

			if var_15_4 then
				arg_15_1._negativeStatus[BattleData.NegativeType.atkFrozen] = true
			end

			if var_15_5 then
				arg_15_1._negativeStatus[BattleData.NegativeType.atkFrozenForever] = true
			end

			if var_15_1 and not arg_15_1:isLink() then
				arg_15_1._positiveStatus[BattleData.PositiveType.defendPosture] = true
			end

			if var_15_2 then
				arg_15_1._negativeStatus[BattleData.NegativeType.disablePosture] = true
				if var_15_kybaby then
					arg_15_1._negativeStatus[BattleData.NegativeType.cold] = true
				end
			end

			if var_15_3 then
				arg_15_1._negativeStatus[BattleData.NegativeType.disablePostureEx] = true
			end

		if arg_15_1._statusVal == BattleData.CardStatusVal.g2b_3347 then
				arg_15_0:incAtk(arg_15_1, 500, false, arg_15_1._id, 3347, Data.SkillMode.once)
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.g2b_5170 then
				arg_15_0:incAtk(arg_15_1, Data._skillInfo[5170]._val[1], false, arg_15_1._id, 5170, Data.SkillMode.once)

				arg_15_1._atk = arg_15_1._atk + arg_15_1._atkInc + Data._skillInfo[5170]._val[1]
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.p2b_4139 then
				if arg_15_1._4139Count ~= nil then
					arg_15_0:incAtk(arg_15_1, arg_15_1._4139Count * Data._skillInfo[4139]._val[1], false, arg_15_1._id, 4139, Data.SkillMode.once)
				end
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.g2b_6323 then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldExTrap] = true
				arg_15_1._underSkills[#arg_15_1._underSkills + 1] = {
					_sid = 6323,
					_value = 65537,
					_removable = true,
					_cid = arg_15_1._triggerCard._id,
					_mode = Data.SkillMode.once,
					_positiveType = BattleData.PositiveType.shieldExTrap,
					_aggregateType = Data.AggregateType.table
				}

				arg_15_1:accountBuffValue(true, BattleData.PositiveType.shieldExTrap)
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.e2b_5224 then
				arg_15_0:incAtk(arg_15_1, arg_15_0._fortress._lastDamage, false, arg_15_1._id, 5224, Data.SkillMode.once)
				arg_15_0:incHp(arg_15_1, arg_15_0._fortress._lastDamage, false, arg_15_1._id, 5224, Data.SkillMode.once)

				arg_15_1._atk = arg_15_1._atk + arg_15_0._fortress._lastDamage
				arg_15_1._hp = arg_15_1._hp + arg_15_0._fortress._lastDamage
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.p2b_5320 then
				arg_15_0:incAtk(arg_15_1, Data._skillInfo[5320]._val[1], false, arg_15_1._id, 5320, Data.SkillMode.once)

				arg_15_1._atk = arg_15_1._atk + Data._skillInfo[5320]._val[1]
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.l2b_2281 then
				arg_15_0:incAtk(arg_15_1, Data._skillInfo[2281]._val[1], false, arg_15_1._id, 2281, Data.SkillMode.once)

				arg_15_1._atk = arg_15_1._atk + arg_15_1._atkInc + Data._skillInfo[2281]._val[1]
			elseif arg_15_1._triggerCard ~= nil and arg_15_1._triggerCard:hasSkillFast(4597) then
				arg_15_0:incAtk(arg_15_1, -math.floor(arg_15_1._maxAtk / 2), false, arg_15_1._id, 4597, Data.SkillMode.once)

				arg_15_1._atk = arg_15_1._atk + arg_15_1._atkInc - math.floor(arg_15_1._maxAtk / 2)
			elseif arg_15_1._statusVal == BattleData.CardStatusVal.g2b_2491 then
				arg_15_0:incAtk(arg_15_1, arg_15_1._maxAtk, false, arg_15_1._id, 2491, Data.SkillMode.once)

				arg_15_1._atk = arg_15_1._atk + arg_15_1._atkInc + arg_15_1._maxAtk
			elseif arg_15_1._mark2532 then
				arg_15_0:incAtk(arg_15_1, arg_15_1._mark2532 * Data._skillInfo[2532]._val[1], false, arg_15_1._id, 2532, Data.SkillMode.once)

				arg_15_1._atk = arg_15_1._atk + arg_15_1._atkInc + arg_15_1._mark2532 * Data._skillInfo[2532]._val[1]
				arg_15_1._mark2532 = nil
			end

			if arg_15_1._mark13991 then
				local var_15_6 = arg_15_1._atk * (1 - 0.5^arg_15_1._mark13991)

				arg_15_0:decAtk(arg_15_1, var_15_6, false, arg_15_1._id, 13991, Data.SkillMode.once)

				arg_15_1._atk = arg_15_1._atk + arg_15_1._atkInc - var_15_6
				arg_15_1._mark13991 = nil
			end

			arg_15_1._mark2207 = nil
			arg_15_1._mark3940_2 = nil
			arg_15_1._mark5249 = nil
			arg_15_1._mark6344 = nil
			arg_15_1._mark6368 = nil
			arg_15_1._mark6578 = nil
			arg_15_1._mark6896 = nil
			arg_15_1._boardCount = arg_15_1._boardCount + 1

			if arg_15_1:isV12() or arg_15_1:hasSkillFast(3232) then
				arg_15_1._round3232 = arg_15_1._owner._round + Data._skillInfo[3232]._val[1] - 1
			end

			if arg_15_1:isV13() and arg_15_1._sourceStatus ~= BattleData.CardStatus.board and not arg_15_1:isStatusValNotSummon() then
				arg_15_1._round3273 = arg_15_1._owner._round + 2
			end

			arg_15_1._onBoardRound = arg_15_0._round
			arg_15_1._onBoardEndRound = arg_15_0._endRound
			arg_15_1._onBoardFrom = arg_15_1._sourceStatus
			arg_15_1._dieByAttack = false
			arg_15_1._dieByEffect = false
			arg_15_1._summonByNormal = false
			arg_15_1._summonByMerge = false
			arg_15_1._summonByCeremony = false
			arg_15_1._summonBySync = false
			arg_15_1._summonByXYZ = false
			arg_15_1._summonByLink = false
			arg_15_1._summonByCard = arg_15_1._triggerCard
			arg_15_1._xyzMarkProviders = {}
			arg_15_1._dealtBattleDmgTurn = nil
			if arg_15_1._tempAddedSkill1005Turn then
				arg_15_1._tempAddedSkill1005Turn = nil
				arg_15_1:removeSkill(1005, BattleData.SkillProvider.given)
			end

			if arg_15_1:isStatusValNormalSummon() and arg_15_1._atk >= 2400 and arg_15_1._hp == 1000 and arg_15_0._mark8119 then
				arg_15_1._isRemoveSkill = true
				arg_15_1._mark8119_2 = true
				arg_15_0._mark8119 = nil
			end

			if arg_15_1._isRemoveSkill then
				arg_15_1._skills = {}
			end

			if arg_15_1._saved._addSkills ~= nil then
				for iter_15_0 = 1, #arg_15_1._saved._addSkills do
					local addedSid = arg_15_1._saved._addSkills[iter_15_0]
					arg_15_1:addSkill(addedSid, 1, BattleData.SkillProvider.given)
					if addedSid == 4339 then
						arg_15_0:incPositiveStatus(arg_15_1, { BattleData.PositiveType.extraSkill }, true, arg_15_1._id, 20877, Data.SkillMode.once)
						arg_15_0:incPositiveValue(arg_15_1, BattleData.PositiveType.extraSkill, 65536 + 4339, Data.AggregateType.table, arg_15_1._id, 20877, Data.SkillMode.once)
					end
				end

				arg_15_1._saved._addSkills = nil
			end

			if (arg_15_1:hasSkillFast(12008) or (arg_15_1._info and B.tableContain(arg_15_1._info._skillId, 12008)))
				and not arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] = true
				if B and B.isPaleozoicTokenMonster and B.isPaleozoicTokenMonster(arg_15_1) then
					arg_15_0:incShield(arg_15_1, { 12008 }, false, false, arg_15_1._id, 12008, Data.SkillMode.using)
				else
					arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMagic] = true
					arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoTrap] = true
					arg_15_0:incShield(arg_15_1, { 12008, 12009, 12010 }, false, false, arg_15_1._id, 12008, Data.SkillMode.using)
				end
			end

			if arg_15_1._mark9600_2 then
				arg_15_1:addSkill(Data._skillInfo[9600]._refSkills[1], 1, BattleData.SkillProvider.given)

				arg_15_1._mark9600_2 = nil
			end

			if arg_15_1._saved._addShields ~= nil then
				for iter_15_1 = 1, #arg_15_1._saved._addShields do
					local var_15_7 = arg_15_1._saved._addShields[iter_15_1]

					arg_15_1._positiveStatus[var_15_7] = true
					arg_15_1._underSkills[#arg_15_1._underSkills + 1] = {
						_sid = 0,
						_value = 0,
						_removable = false,
						_cid = 0,
						_mode = Data.SkillMode.once,
						_positiveType = var_15_7,
						_aggregateType = Data.AggregateType.table
					}

					arg_15_1:accountBuffValue(true, var_15_7)
				end
			end

			if arg_15_1._saved._addSingleRoundShields ~= nil then
				for iter_15_2 = 1, #arg_15_1._saved._addSingleRoundShields do
					local var_15_8 = arg_15_1._saved._addSingleRoundShields[iter_15_2]

					arg_15_1._positiveStatus[var_15_8] = true
					arg_15_1._underSkills[#arg_15_1._underSkills + 1] = {
						_sid = 0,
						_value = 65537,
						_removable = true,
						_cid = 0,
						_mode = Data.SkillMode.once,
						_positiveType = var_15_8,
						_aggregateType = Data.AggregateType.table
					}

					arg_15_1:accountBuffValue(true, var_15_8)
				end
			end

			if arg_15_1._saved._addAtk ~= nil then
				arg_15_0:incAtk(arg_15_1, arg_15_1._saved._addAtk, false, arg_15_1._id, 0, Data.SkillMode.once)

				arg_15_1._atk = math.max(0, arg_15_1._atk + arg_15_1._atkInc + arg_15_1._saved._addAtk)
				arg_15_1._saved._addAtk = nil
			end

			if arg_15_1._saved._addHp ~= nil then
				arg_15_0:incHp(arg_15_1, arg_15_1._saved._addHp, false, arg_15_1._id, 0, Data.SkillMode.once)

				arg_15_1._hp = arg_15_1._hp + arg_15_1._hpInc + arg_15_1._saved._addHp
				arg_15_1._saved._addHp = nil
			end

			if arg_15_1._saved._addXyzMarks ~= nil then
				local xCount = arg_15_1._saved._addXyzMarks
				local xSid = arg_15_1._saved._addXyzMarksSid or 0
				local xMode = arg_15_1._saved._addXyzMarksMode or Data.SkillMode.once
				arg_15_1._saved._addXyzMarks = nil
				arg_15_1._saved._addXyzMarksSid = nil
				arg_15_1._saved._addXyzMarksMode = nil
				if arg_15_1.addXYZMark then
					arg_15_1:addXYZMark(xCount, arg_15_1, arg_15_1._id, xSid, xMode)
				end
			end

			if arg_15_1._saved._isDisabelBoardSkill then
				arg_15_0:incNegativeStatus(arg_15_1, {
					BattleData.NegativeType.boardMonsterSkillFrozen
				}, false, arg_15_1._id, 0, Data.SkillMode.once)

				arg_15_1._pendingDisabelBoardSkill = true
				arg_15_1._saved._isDisabelBoardSkill = nil
			end

			if arg_15_1._statusVal == BattleData.CardStatusVal.g2b_3337 then
				arg_15_1._skills[1] = B.createSkill(Data._skillInfo[3337]._refSkills[1], 1, arg_15_1)
			end

			if arg_15_1._saved._addNewLive1 then
				arg_15_1._isNewLive1 = true
			end

			if arg_15_1._saved._addNewLive2 then
				arg_15_1._isNewLive2 = true
			end

			if not arg_15_1:isStatusValNotSummon() then
				local var_15_9 = (arg_15_1._statusVal == BattleData.CardStatusVal.h2b_oppo_normal or arg_15_1._statusVal == BattleData.CardStatusVal.h2b_oppo_special) and arg_15_0._opponent or arg_15_0

				var_15_9._isSummoned = true
				var_15_9._summonedMonsterStar[#var_15_9._summonedMonsterStar + 1] = arg_15_1:getStar()
				var_15_9._summonedMonsterAtk[#var_15_9._summonedMonsterAtk + 1] = arg_15_1._atk
				var_15_9._summonedMonsterDef[#var_15_9._summonedMonsterDef + 1] = arg_15_1._hp

				if arg_15_1._type == Data.CardType.rare and arg_15_1._sourceStatus == BattleData.CardStatus.rare then
					var_15_9._isSummonedFromRare = true
					var_15_9._totalRareSummonCount = var_15_9._totalRareSummonCount + 1
					var_15_9._rareSummonCountInRound = var_15_9._rareSummonCountInRound + 1

					if arg_15_1:isStatusValComposeSummon() then
						var_15_9._isSummonedByMerge = true
						var_15_9._totalComposeSummonCount = var_15_9._totalComposeSummonCount + 1
					elseif arg_15_1:isStatusValSyncSummon() then
						var_15_9._isSummonedBySync = true
					elseif arg_15_1:isStatusValXYZSummon() then
						var_15_9._isSummonedByXYZ = true
					elseif arg_15_1:isStatusValLinkSummon() then
						var_15_9._isSummonedByLink = true
					end
				end

				if arg_15_1:isStatusValCeremonySummon() then
					var_15_9._isSummonedByCeremony = true
				end

				var_15_9._summonedMonsterCounts[arg_15_1._infoId] = (var_15_9._summonedMonsterCounts[arg_15_1._infoId] or 0) + 1

				if not arg_15_1:isStatusValNormalSummon() then
					arg_15_1._summonByMerge = arg_15_1:isStatusValComposeSummon()
					arg_15_1._summonByCeremony = arg_15_1:isStatusValCeremonySummon()
					arg_15_1._summonBySync = arg_15_1:isStatusValSyncSummon()
					arg_15_1._summonByXYZ = arg_15_1:isStatusValXYZSummon()
					arg_15_1._summonByLink = arg_15_1:isStatusValLinkSummon()

					if not arg_15_1._summonBySync then
						var_15_9._isSummonedNotFromSync = true
					end

					if var_15_9._mark13790 then
						local var_15_10 = arg_15_1:getRareOption()

						if var_15_10 ~= nil then
							var_15_9._mark13790[var_15_10] = (var_15_9._mark13790[var_15_10] or 0) + 1
						end
					end

					var_15_9._isSpecialSummoned = true
					var_15_9._isSpecialSummonedInRound[var_15_9._round] = true
					var_15_9._specialSummonedCards[#var_15_9._specialSummonedCards + 1] = arg_15_1
					var_15_9._specialSummonedMonsterIdCountsInRound[arg_15_1._id] = (var_15_9._specialSummonedMonsterIdCountsInRound[arg_15_1._id] or 0) + 1
					var_15_9._specialSummonedMonsterInfoIdCountsInRound[Data.getOriginId(arg_15_1._infoId)] = (var_15_9._specialSummonedMonsterInfoIdCountsInRound[Data.getOriginId(arg_15_1._infoId)] or 0) + 1
					var_15_9._totalSpecialSummonedMonsterCount = var_15_9._totalSpecialSummonedMonsterCount + 1
				else
					arg_15_1._summonByNormal = true

					if (arg_15_1._triggerCard == nil or not arg_15_1._triggerCard:hasSkillFast(3687) and not arg_15_1._triggerCard:hasSkillFast(5527) and not arg_15_1._triggerCard:hasSkillFast(13463) and not arg_15_1._triggerCard:hasSkillFast(13464) and not arg_15_1._triggerCard:hasSkillFast(20914)) and not arg_15_1._es20914ExtraNormal then
						var_15_9._normalSummonedCards[#var_15_9._normalSummonedCards + 1] = arg_15_1
					end
					arg_15_1._es20914ExtraNormal = nil

					var_15_9._isNormalSummoned = true
					var_15_9._isNormalSummonedInRound[var_15_9._round] = true

					if arg_15_1:getStar() <= 4 then
						var_15_9._totalNormalSummonedMonsterCount4 = var_15_9._totalNormalSummonedMonsterCount4 + 1
					else
						var_15_9._totalNormalSummonedMonsterCount5 = var_15_9._totalNormalSummonedMonsterCount5 + 1
					end
				end

				if arg_15_1._statusVal ~= BattleData.CardStatusVal.r2b_compose and arg_15_1._statusVal ~= BattleData.CardStatusVal.r2b_compose_ex and arg_15_1._statusVal ~= BattleData.CardStatusVal.r2b_2244 then
					arg_15_1._mergeComponents = nil
				elseif arg_15_1._statusVal ~= BattleData.CardStatusVal.r2b_2244 then
					arg_15_1._summonedByMerge = true
				end

				if not arg_15_1:isStatusValSyncSummon() then
					arg_15_1._syncComponents = nil
				else
					arg_15_1._summonedBySync = true

					if arg_15_1._mark3940 then
						arg_15_1._mark3940 = nil
						arg_15_1._mark3940_2 = true
					end
				end

				if not arg_15_1:isStatusValXYZSummon() then
					arg_15_1._xyzComponents = nil
					arg_15_1._xyzSkillId = nil
				else
					arg_15_1._summonedByXYZ = true
				end

				if not arg_15_1:isStatusValLinkSummon() then
					arg_15_1._linkComponents = nil
					arg_15_1._linkSkillId = nil
				else
					arg_15_1._summonedByLink = true
				end

				B._mark5532 = nil
			end

			if arg_15_1:isLink() then
				arg_15_0:refreshLinkPos()
			end
		else
			arg_15_1._pendingDisabelBoardSkill = nil
			arg_15_1._destStatus = BattleData.CardStatus.grave

			arg_15_0:addCardToGrave(arg_15_1)

			return
		end
	end

	arg_15_1._status = BattleData.CardStatus.board
	arg_15_0._isBoardDirty = true

	if not arg_15_1._isBorrowed then
		lc.clearTable(arg_15_1._saved)
	end
	arg_15_1._isTieuBach14689Returning = nil
	arg_15_1._tieuBachLeftBoardFor14689 = nil
	arg_15_1._creeper20546Triggered = nil
	arg_15_1._destroyedByCreeper20547 = nil

	arg_15_1._labLabyrinthBonus = nil
	arg_15_1._labLabyrinthShieldApplied = nil

	-- Labrynth Labyrinth (21173 / 20214): Chi kich hoat khi 21173 con tren san (se tu mat khi roi san)
	if (arg_15_1:isKeyword(308) or (arg_15_1._info and arg_15_1._info._keyword == 308)) and B.isAnyMonster(arg_15_1) then
		if arg_15_1.hasActiveLabrynthLabyrinth and arg_15_1:hasActiveLabrynthLabyrinth() then
			arg_15_1._atk = (arg_15_1._atk or arg_15_1._maxAtk or 0) + 300
			arg_15_1._labLabyrinthBonus = 300
			if arg_15_1._positiveStatus then
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMonster] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoMagic] = true
				arg_15_1._positiveStatus[BattleData.PositiveType.shieldOppoTrap] = true
				arg_15_1._labLabyrinthShieldApplied = true
			end
		end
	end

	-- Tong Bo Sat Quy Doi (21180 / 20261) & Gyomei (40784 / 20292) & Tuong Chan (40737) cap nhat ATK/Khien khi len san
	if ((arg_15_1._info and arg_15_1._info._keyword == 310) or arg_15_1:isKeyword(310)) and (arg_15_1:hasActiveDemonSlayerField(var_owner) or arg_15_1:hasDslGyomeiShield(var_owner)) then
		if var_owner and var_owner.account then
			var_owner:account()
		end
	elseif arg_15_1:isInfoId(40737) or arg_15_1._infoId == 40737 or arg_15_1:hasSkillFast(14754) then
		if arg_15_0._opponent and arg_15_0._opponent.account then
			arg_15_0._opponent:account()
		end
	end

	if arg_15_1:isInfoId(40748) or arg_15_1._infoId == 40748 or B.isWitherOnField(arg_15_0) then
		if arg_15_0.updateWitherDebuff then
			arg_15_0:updateWitherDebuff()
		end
	end

	if arg_15_1._infoId == 40733 or arg_15_1:hasSkillFast(14737) then
		arg_15_1._mark14737Triggered = nil
	end
	if arg_15_1._infoId == 40797 or arg_15_1:hasSkillFast(20378) then
		arg_15_1._mark20378Triggered = nil
		arg_15_1._canTrigger20378OnDie = nil
		arg_15_1._newgate20376Done = nil
	end

	local var_owner = arg_15_1._owner or arg_15_0
	if arg_15_1._infoId == 10120 then
		local var_amazon_monsters = B.filterInTypeCards(var_owner:getBattleCardsByKeyword("B", 6), Data.CardType.monster)
		local var_destroy_count = #var_amazon_monsters
		if var_destroy_count > 0 then
			local var_oppo_st = var_owner._opponent:getBattleCards("CSD")
			if #var_oppo_st > 0 then
				local var_pool = {}
				for iter_p = 1, #var_oppo_st do
					var_pool[iter_p] = var_oppo_st[iter_p]
				end
				local var_n = math.min(#var_pool, var_destroy_count)
				for iter_d = 1, var_n do
					local var_chosen_card, var_chosen_idx = var_owner:randomOne(var_pool)
					if var_chosen_card ~= nil then
						table.remove(var_pool, var_chosen_idx)
						var_owner:changeCardStatus(var_chosen_card, var_chosen_card._status, BattleData.CardStatus.grave, nil, arg_15_1)
					end
				end
				var_owner:account()
			end
		end
	end

	if arg_15_1._type == Data.CardType.monster and arg_15_1:isKeyword(8) then
		local var_mdkh_cards = var_owner:getBattleCardsByInfoId("S", 30124)
		if #var_mdkh_cards > 0 then
			local var_burn_amount = 200 * #var_mdkh_cards
			var_owner._opponent:addDamage(var_owner._opponent._fortress, var_owner._opponent:calcFortressDamage(var_burn_amount), var_mdkh_cards[1], 8038, Data.SkillMode.using)
			var_owner:account()
		end
	end

	-- Đỗ Kiến - Tiên Vệ (12327 / 14717): 1 lượt 1 lần, khi phe ta triệu hồi quái "Tiên nghịch" nếu trên sân chưa có 12327, SS từ tay
	if not arg_15_1:isStatusValNotSummon() and B and B.tryTriggerDoKien14717OnSummon then
		B.tryTriggerDoKien14717OnSummon(arg_15_0, arg_15_1)
	end

	-- Piglin Rider (40754 / 13779) / Hat oc cho (12392): Nhan hieu ung Khieu khich (irony) khi len san
	if arg_15_1._infoId == 40754 or arg_15_1._infoId == 12392 or arg_15_1:hasSkillFast(13779) then
		arg_15_0:incPositiveStatus(arg_15_1, { BattleData.PositiveType.irony }, true, arg_15_1._id, 13779, Data.SkillMode.using)
		arg_15_0:incPositiveValue(arg_15_1, BattleData.PositiveType.irony, 0, Data.AggregateType.max, arg_15_1._id, 13779, Data.SkillMode.using)
	end

	local not6421Locked = not (B and B.isOppoLockedBySynchro6421 and B.isOppoLockedBySynchro6421(arg_15_0))
	-- Warden (12345 / 14814): 1 luot 1 lan, khi la bai nay nam tren tay hoac trong mo, doi phuong trieu hoi quai lan 3 trong luot, dac biet len san, day quai vua trieu hoi ve tay
	if not6421Locked and B and B.tryTriggerWarden14814OnOppoSummon then
		B.tryTriggerWarden14814OnOppoSummon(arg_15_0, arg_15_1)
	end
	if not6421Locked and B and B.tryTriggerMinKhoaiTay20575OnOppoSpecialSummon then
		B.tryTriggerMinKhoaiTay20575OnOppoSpecialSummon(arg_15_0, arg_15_1)
	end
	local triggered20768 = false
	if not6421Locked and B and B.tryTriggerSelene20768OnOppoExtraSS then
		triggered20768 = B.tryTriggerSelene20768OnOppoExtraSS(arg_15_1._owner or arg_15_0, arg_15_1)
	end
	if B and B.grantD4C12459EnterBoardShields then
		B.grantD4C12459EnterBoardShields(arg_15_0, arg_15_1)
	end
	if triggered20768 then
		if not6421Locked and B and B.queuePendingNguyetTinhLong20764OnOppoSS then
			B.queuePendingNguyetTinhLong20764OnOppoSS(arg_15_1._owner or arg_15_0, arg_15_1)
		end
	elseif not6421Locked and B and B.tryTriggerNguyetTinhLong20764OnOppoSS then
		B.tryTriggerNguyetTinhLong20764OnOppoSS(arg_15_1._owner or arg_15_0, arg_15_1)
	end
	if not6421Locked and B and B.triggerD4C12459HiddenOppoOsiris then
		B.triggerD4C12459HiddenOppoOsiris(arg_15_1._owner or arg_15_0, arg_15_1)
	end
	arg_15_1._handledBy20764 = nil
	arg_15_1._handledBy20768 = nil
	arg_15_1._20768Banished = nil
	arg_15_1._20769Banished = nil
	arg_15_1._summonedByWarden14814 = nil

	-- Shin - Ăn vạ (12370 / 20132): khi lá bài này trên sân, phe ta nhận 2000 LP
	if arg_15_1:isInfoId(12370) or arg_15_1._infoId == 12370 then
		local boardOwner = arg_15_1._owner or arg_15_0
		if boardOwner and boardOwner._fortress then
			boardOwner:incHp(boardOwner._fortress, 2000, false, arg_15_1._id, 20132, Data.SkillMode.using)
		end
	end

	-- Maliss <Q> White Binder (40828 / 20773): Khi la bai nay tren san, moi khi phe ta trieu hoi quai "Maliss", phe ta nhan 200 LP
	if not arg_15_1:isStatusValNotSummon() and arg_15_1:isAlive() and B.isAnyMonster(arg_15_1) and B.isMalissCard and B.isMalissCard(arg_15_1)
		and not arg_15_0._isSkillDisabled and not arg_15_0._isMonsterSkillDisabled and arg_15_0._fortress then
		for _, bc in ipairs(arg_15_0:getBoardCards()) do
			if bc and bc ~= arg_15_1 and B.isAlive(bc)
				and (bc:isInfoId(40828) or bc._infoId == 40828 or (bc.hasSkillFast and bc:hasSkillFast(20773)))
				and (not bc.canCastMonsterSkill or bc:canCastMonsterSkill()) then
				arg_15_0:incHp(arg_15_0._fortress, 200, false, bc._id, 20773, Data.SkillMode.entering)
				arg_15_0._fortress._needAccount = true
			end
		end
	end

	-- Shin - khủng long (12410 / 20320): Khi lên sân, đưa 2 quái thú có tấn công cao nhất trong mộ phe ta về lại bộ bài, phe ta nhận LP bằng 1 nửa tổng ATK các quái thú vừa được trả về
	if not arg_15_1:isStatusValNotSummon() and (arg_15_1:isInfoId(12410) or arg_15_1._infoId == 12410 or arg_15_1:hasSkillFast(20320)) then
		local boardOwner = arg_15_1._owner or arg_15_0
		if boardOwner and not boardOwner._isSkillDisabled and arg_15_1:canCastMonsterSkill() then
			local picks = B.getShin20320Top2GraveMonsters(boardOwner)
			if #picks > 0 then
				local sumAtk = 0
				for _, gc in ipairs(picks) do
					local atkVal = math.max(0, gc._atk or (gc._info and gc._info._atk and gc._info._atk[1]) or 0)
					sumAtk = sumAtk + atkVal
					local dst = (gc._type == Data.CardType.rare) and BattleData.CardStatus.rare or BattleData.CardStatus.pile
					boardOwner:changeCardStatus(gc, BattleData.CardStatus.grave, dst, BattleData.CardStatusVal.g2p_normal, arg_15_1)
				end
				local healVal = math.floor(sumAtk / 2)
				if healVal > 0 and boardOwner._fortress then
					boardOwner:incHp(boardOwner._fortress, healVal, false, arg_15_1._id, 20320, Data.SkillMode.entering)
					boardOwner._fortress._needAccount = true
				end
			end
		end
	end

	if B.isShinMonster(arg_15_1) then
		for _, p in ipairs({ arg_15_0, arg_15_0._opponent }) do
			if p then
				for _, bc in ipairs(p:getBoardCards()) do
					if bc and (bc:isInfoId(12409) or bc._infoId == 12409 or bc:hasSkillFast(20315)) then
						bc._needAccount = true
					end
				end
			end
		end
		arg_15_0:account()
		if arg_15_0._opponent then arg_15_0._opponent:account() end
	end

	-- Chopper (12411 / 20323): Khi len san, phe ta tang LP bang so quai "one piece" trong mo x 300
	if not arg_15_1:isStatusValNotSummon() and (arg_15_1:isInfoId(12411) or arg_15_1._infoId == 12411 or arg_15_1:hasSkillFast(20323)) then
		local boardOwner = arg_15_1._owner or arg_15_0
		if boardOwner and not boardOwner._isSkillDisabled and arg_15_1:canCastMonsterSkill() then
			local cnt = 0
			for _, gc in ipairs(boardOwner:getBattleCards("G")) do
				if B.isOnePieceMonster(gc) then
					cnt = cnt + 1
				end
			end
			if cnt > 0 and boardOwner._fortress then
				boardOwner:incHp(boardOwner._fortress, cnt * 300, false, arg_15_1._id, 20323, Data.SkillMode.entering)
				boardOwner._fortress._needAccount = true
			end
		end
	end

	-- Luffy gear 2 (40790 / 20324): Khi len san, phe ta rut 1 la
	if not arg_15_1:isStatusValNotSummon() and (arg_15_1:isInfoId(40790) or arg_15_1._infoId == 40790 or arg_15_1:hasSkillFast(20324)) then
		local boardOwner = arg_15_1._owner or arg_15_0
		if boardOwner and not boardOwner._isSkillDisabled and arg_15_1:canCastMonsterSkill() then
			if not boardOwner.canDrawCards or boardOwner:canDrawCards() then
				local drawCands = boardOwner:filterCanChangeToHandCards(boardOwner._pileCards)
				if #drawCands > 0 then
					boardOwner:changeCardStatus(drawCands[1], BattleData.CardStatus.pile, BattleData.CardStatus.hand, BattleData.CardStatusVal.p2h_draw, arg_15_1)
				end
			end
		end
	end

	-- Kaido hoa long (40795 / 20345): Khi len san, dua tat ca bai phep/bay tren san doi phuong vao mo
	if not arg_15_1:isStatusValNotSummon() and (arg_15_1:isInfoId(40795) or arg_15_1._infoId == 40795 or arg_15_1:hasSkillFast(20345)) then
		local boardOwner = arg_15_1._owner or arg_15_0
		local oppo = boardOwner and boardOwner._opponent
		if boardOwner and oppo and not boardOwner._isSkillDisabled and arg_15_1:canCastMonsterSkill() then
			local oppoST = {}
			for i = 1, Data.MAX_CARD_COUNT_ON_COVER do
				if oppo._coverCards and oppo._coverCards[i] then
					table.insert(oppoST, oppo._coverCards[i])
				end
				if oppo._showCards and oppo._showCards[i] then
					table.insert(oppoST, oppo._showCards[i])
				end
			end
			if oppo._fieldCard then
				table.insert(oppoST, oppo._fieldCard)
			end
			for _, st in ipairs(oppoST) do
				if st and st:canChangeToGrave() then
					oppo:changeCardStatus(st, st._status, BattleData.CardStatus.grave, nil, arg_15_1)
				end
			end
		end
	end

	-- Sync Luffy gear 4 (40792 / 20326) when any monster enters either board
	if B.isAnyMonster(arg_15_1) then
		local needOpAccount = false
		for _, p in ipairs({ arg_15_0, arg_15_0._opponent }) do
			if p then
				for _, bc in ipairs(p:getBoardCards()) do
					if bc and (bc:isInfoId(40792) or bc._infoId == 40792 or bc:hasSkillFast(20326)) then
						bc._needAccount = true
						needOpAccount = true
					end
				end
			end
		end
		if needOpAccount then
			arg_15_0:account()
			if arg_15_0._opponent then arg_15_0._opponent:account() end
		end
	end

	-- LABRYNTH KNIGHT (12376 / 20151): Khi lên sân, tăng ATK bằng tổng số quái "Labrynth" trong mộ và mộ bài loại bỏ phe ta x300
	if arg_15_1:isInfoId(12376) or arg_15_1._infoId == 12376 or arg_15_1:hasSkillFast(20151) then
		local boardOwner = arg_15_1._owner or arg_15_0
		if boardOwner then
			local labCount = 0
			for _, c in ipairs(boardOwner:getBattleCards("GL")) do
				if (c:isMonster() or c:isMonsterRare() or c._type == Data.CardType.monster or c._type == Data.CardType.rare) and (c:isKeyword(308) or (c._info and c._info._keyword == 308)) then
					labCount = labCount + 1
				end
			end
			if labCount > 0 then
				boardOwner:incAtk(arg_15_1, labCount * 300, false, arg_15_1._id, 20151, Data.SkillMode.entering)
			end
		end
	end

	-- LABRYNTH KNIGHT (12376 / 20150): Khi có mặt, quái 8 sao có từ khóa "Labrynth" phe ta khi lên sân không bị ảnh hưởng bởi Phép/Bẫy đối thủ
	if (arg_15_1:isMonster() or arg_15_1:isMonsterRare() or arg_15_1._type == Data.CardType.monster or arg_15_1._type == Data.CardType.rare) and (arg_15_1:isKeyword(308) or (arg_15_1._info and arg_15_1._info._keyword == 308)) and arg_15_1:getStar() == 8 then
		local boardOwner = arg_15_1._owner or arg_15_0
		if boardOwner and #boardOwner:getBattleCardsByInfoId("B", 12376) > 0 then
			arg_15_1._labKnightShieldProtected = true
			boardOwner:incPositiveStatus(arg_15_1, { BattleData.PositiveType.extraSkill }, false, arg_15_1._id, 20150, Data.SkillMode.entering)
			boardOwner:incPositiveValue(arg_15_1, BattleData.PositiveType.extraSkill, 65536 + 12009, Data.AggregateType.table, arg_15_1._id, 20150, Data.SkillMode.entering)
			boardOwner:incPositiveValue(arg_15_1, BattleData.PositiveType.extraSkill, 65536 + 12010, Data.AggregateType.table, arg_15_1._id, 20150, Data.SkillMode.entering)
		end
	end

	-- Nami (12418 / 20369): 1 lượt tối đa 2 lần, khi lá bài này trên tay, phe ta triệu hồi quái "one piece", sẽ triệu hồi đặc biệt lá bài này
	if not arg_15_1:isStatusValNotSummon()
		and B.isAnyMonster(arg_15_1)
		and B.isOnePieceCard(arg_15_1)
		and arg_15_1._statusVal ~= BattleData.CardStatusVal.h2b_oppo_special then
		local boardOwner = arg_15_1._owner or arg_15_0
		if boardOwner == arg_15_0 and (boardOwner._castedSkillCounts[20369] or 0) < 2
			and not boardOwner._isSkillDisabled and not boardOwner._isSummonDisabled and not boardOwner._isSpecialSummonDisabled then
			local namiCard = nil
			for _, c in ipairs(boardOwner._handCards or {}) do
				if c ~= arg_15_1
					and (c:isInfoId(12418) or c._infoId == 12418 or c:hasSkillFast(20369))
					and c._status == BattleData.CardStatus.hand
					and not B.isDoumaHandLocked(boardOwner, c)
					and boardOwner:canSpecialSummon(c)
					and boardOwner:getEmptyBoardPos(c) ~= nil
					and not c:hasChangeStatusUnderSkill({ BattleData.CardStatus.grave, BattleData.CardStatus.leave, BattleData.CardStatus.board }) then
					namiCard = c
					break
				end
			end
			if namiCard and (arg_15_1._status == BattleData.CardStatus.board or arg_15_1._pos ~= nil) then
				boardOwner._castedSkillCounts[20369] = (boardOwner._castedSkillCounts[20369] or 0) + 1
				boardOwner:changeCardStatus(namiCard, BattleData.CardStatus.hand, BattleData.CardStatus.board, BattleData.CardStatusVal.h2b_special, namiCard)
				arg_15_0:battleLog("[BATTLE] Nami (12418) triggered from hand on One Piece summon %d (count=%d)", arg_15_1._infoId, boardOwner._castedSkillCounts[20369])
			end
		end
	end

	-- Shin - Ngại ngùng (12369 / 20127): 1 lượt 1 lần, khi đối phương triệu hồi quái lên sân, đẩy lá bài đối phương vừa triệu hồi lên sân về tay, triệu hồi đặc biệt lá bài này lên sân đối phương.
	if not arg_15_1:isStatusValNotSummon() and (arg_15_1:isMonster() or arg_15_1:isMonsterRare() or arg_15_1._type == Data.CardType.monster or arg_15_1._type == Data.CardType.rare) and arg_15_1._statusVal ~= BattleData.CardStatusVal.h2b_oppo_special and not (arg_15_1:isKeyword(307) or (arg_15_1._info and arg_15_1._info._keyword == 307)) then
		local turnId = (arg_15_0._round or 0) * 1000 + (arg_15_0._opponent and arg_15_0._opponent._round or 0)
		local oppo = arg_15_0._opponent
		if oppo and oppo._castedShinNgaiNgungTurn ~= turnId and not oppo._isSkillDisabled and not oppo._isMonsterSkillDisabled and not oppo._isSkillDisabledBy6421 and not oppo._isSummonDisabled and not oppo._isSpecialSummonDisabled then
			local ngaiCard = nil
			for _, c in ipairs(oppo._handCards or {}) do
				if (c:isInfoId(12369) or c._infoId == 12369) and c._status == BattleData.CardStatus.hand then
					ngaiCard = c
					break
				end
			end
			if ngaiCard and (arg_15_1._status == BattleData.CardStatus.board or arg_15_1._pos ~= nil) then
				oppo._castedShinNgaiNgungTurn = turnId
				oppo._castedSkillCounts[20127] = 1
				local destStatus = (arg_15_1._type == Data.CardType.rare or (arg_15_1:isMonsterRare() and arg_15_1._sourceStatus == BattleData.CardStatus.rare)) and BattleData.CardStatus.rare or BattleData.CardStatus.hand
				local sVal = (arg_15_1._owner ~= arg_15_1._originOwner) and BattleData.CardStatusVal.b2h_oppo or nil
				arg_15_0:changeCardStatus(arg_15_1, BattleData.CardStatus.board, destStatus, sVal, ngaiCard)
				oppo:changeCardStatus(ngaiCard, BattleData.CardStatus.hand, BattleData.CardStatus.board, BattleData.CardStatusVal.h2b_oppo_special, ngaiCard)
				arg_15_0:battleLog("[BATTLE] Shin - Ngai ngung (12369) bounced summoned monster %d and summoned to opponent board!", arg_15_1._infoId)
			end
		end
	end

	-- Shin - khủng long (12410 / 20318): 1 lượt 1 lần, khi lá bài này nằm trên tay và đối phương triệu hồi quái từ extradeck sẽ kích hoạt: phá hủy quái đó (xuyên qua 12008), triệu hồi đặc biệt lá bài này lên sân đối phương
	local sv20318 = arg_15_1._statusVal
	local isExtraDeckSummon = (
		arg_15_1._sourceStatus == BattleData.CardStatus.rare
		or arg_15_1:isStatusValComposeSummon()
		or arg_15_1:isStatusValSyncSummon()
		or arg_15_1:isStatusValXYZSummon()
		or arg_15_1:isStatusValLinkSummon()
		or (sv20318 ~= nil and (
			sv20318 == BattleData.CardStatusVal.r2b_oppo
			or sv20318 == BattleData.CardStatusVal.r2b_2244
			or sv20318 == BattleData.CardStatusVal.e2b_3883
			or sv20318 == BattleData.CardStatusVal.e2b_5224
			or sv20318 == BattleData.CardStatusVal.e2b_3136
		))
	)
	if not (B and B.isOppoLockedBySynchro6421 and B.isOppoLockedBySynchro6421(arg_15_0)) and B and B.tryTriggerThanhThuyHoPhongHoanVu then
		B.tryTriggerThanhThuyHoPhongHoanVu(arg_15_0, arg_15_1, isExtraDeckSummon)
	end
	if isExtraDeckSummon and not arg_15_1:isStatusValNotSummon() and B.isAnyMonster(arg_15_1) and arg_15_1._statusVal ~= BattleData.CardStatusVal.h2b_oppo_special then
		local oppo = arg_15_0._opponent
		if oppo and (oppo._castedSkillCounts[20318] or 0) == 0 and not oppo._isSkillDisabled and not oppo._isSummonDisabled and not oppo._isSpecialSummonDisabled then
			local klCard = nil
			for _, c in ipairs(oppo._handCards or {}) do
				if (c:isInfoId(12410) or c._infoId == 12410 or c:hasSkillFast(20318)) and c._status == BattleData.CardStatus.hand and not c:hasChangeStatusUnderSkill({ BattleData.CardStatus.grave, BattleData.CardStatus.leave, BattleData.CardStatus.board }) then
					klCard = c
					break
				end
			end
			if klCard and (arg_15_1._status == BattleData.CardStatus.board or arg_15_1._pos ~= nil) then
				local canDestroy = B.canDestroyMonsterBypass12008(arg_15_1)
				local canFit = (arg_15_0:getEmptyBoardPos(klCard) ~= nil) or (canDestroy and arg_15_1._pos ~= nil)
				if canFit then
					oppo._castedSkillCounts[20318] = 1
					if canDestroy then
						arg_15_0:changeCardStatus(arg_15_1, BattleData.CardStatus.board, BattleData.CardStatus.grave, nil, klCard)
						if arg_15_0:getEmptyBoardPos(klCard) == nil and arg_15_1._pos then
							klCard._saved = klCard._saved or {}
							klCard._saved._pos = arg_15_1._pos
						end
					end
					oppo:changeCardStatus(klCard, BattleData.CardStatus.hand, BattleData.CardStatus.board, BattleData.CardStatusVal.h2b_oppo_special, klCard)
					arg_15_0:battleLog("[BATTLE] Shin - khung long (12410) triggered on Extra Deck summon %d!", arg_15_1._infoId)
				end
			end
		end
	end

	-- Sanji (12416 / 20358): Khi lá bài này nằm trên tay, đối phương triệu hồi quái từ 4 sao trở xuống sẽ kích hoạt: phá hủy quái đối phương (xuyên qua 12008), triệu hồi đặc biệt lá bài này lên sân đấu phe ta
	if not arg_15_1:isStatusValNotSummon()
		and B.isAnyMonster(arg_15_1)
		and arg_15_1._statusVal ~= BattleData.CardStatusVal.h2b_oppo_special
		and (arg_15_1:getStar() or 99) <= 4
		and not arg_15_1:isChangingToStatus({ BattleData.CardStatus.grave, BattleData.CardStatus.leave }) then
		local oppo = arg_15_0._opponent
		if oppo and not oppo._isSkillDisabled and not oppo._isSummonDisabled and not oppo._isSpecialSummonDisabled then
			local sanjiCard = nil
			for _, c in ipairs(oppo._handCards or {}) do
				if (c:isInfoId(12416) or c._infoId == 12416 or c:hasSkillFast(20358))
					and c._status == BattleData.CardStatus.hand
					and not B.isDoumaHandLocked(oppo, c)
					and oppo:canSpecialSummon(c)
					and oppo:getEmptyBoardPos(c) ~= nil
					and not c:hasChangeStatusUnderSkill({ BattleData.CardStatus.grave, BattleData.CardStatus.leave, BattleData.CardStatus.board }) then
					sanjiCard = c
					break
				end
			end
			if sanjiCard and (arg_15_1._status == BattleData.CardStatus.board or arg_15_1._pos ~= nil) then
				if B.canDestroyMonsterBypass12008(arg_15_1) then
					arg_15_0:changeCardStatus(arg_15_1, BattleData.CardStatus.board, BattleData.CardStatus.grave, nil, sanjiCard)
				end
				oppo:changeCardStatus(sanjiCard, BattleData.CardStatus.hand, BattleData.CardStatus.board, BattleData.CardStatusVal.h2b_special, sanjiCard)
				arg_15_0:battleLog("[BATTLE] Sanji (12416) triggered on <=4 star summon %d!", arg_15_1._infoId)
			end
		end
	end

	-- Piglin Rider (40754 / 14830): 1 luot 1 lan, doi phuong trieu hoi dac biet quai se kich hoat, bo 1 chi thi xyz, day quai doi phuong ve lai bo bai.
	if not arg_15_1:isStatusValNotSummon() and not arg_15_1:isStatusValNormalSummon() and (arg_15_1:isMonster() or arg_15_1:isMonsterRare() or arg_15_1._type == Data.CardType.monster or arg_15_1._type == Data.CardType.rare) then
		local actP = arg_15_0:getActionPlayer() or arg_15_0
		local turnId = (actP._round or 0) * 1000 + (actP._opponent and actP._opponent._round or 0)
		local oppo = arg_15_0._opponent
		if oppo then
			for _, piglin in ipairs(oppo:getBoardCards()) do
				if (piglin:isInfoId(40754) or piglin:hasSkillFast(14830)) and piglin:canCastMonsterSkill() and piglin._piglinRiderTriggerTurn ~= turnId then
					local marks = (piglin:getBuffValue(true, BattleData.PositiveType.xyzMark) or 0) + (piglin:getBuffValue(true, BattleData.PositiveType.godMark) or 0)
					if marks >= 1 and (arg_15_1._status == BattleData.CardStatus.board or arg_15_1._pos ~= nil) then
						piglin._piglinRiderTriggerTurn = turnId
						oppo._castedSkillCounts[14830] = 1
						if (piglin:getBuffValue(true, BattleData.PositiveType.xyzMark) or 0) >= 1 then
							piglin:removeMark(BattleData.PositiveType.xyzMark, 1)
							piglin:accountBuffValue(true, BattleData.PositiveType.xyzMark)
						else
							piglin:removeMark(BattleData.PositiveType.godMark, 1)
							piglin:accountBuffValue(true, BattleData.PositiveType.godMark)
						end
						
						local targetDest = (arg_15_1._type == Data.CardType.rare or arg_15_1._sourceStatus == BattleData.CardStatus.rare) and BattleData.CardStatus.rare or BattleData.CardStatus.pile
						local sVal = (arg_15_1._owner ~= arg_15_1._originOwner) and BattleData.CardStatusVal.b2p_oppo or nil
						arg_15_0:changeCardStatus(arg_15_1, BattleData.CardStatus.board, targetDest, sVal, piglin)
						break
					end
				end
			end
		end
	end

	-- Nezuko Kamado (12399 / 20273) & Kyojuro Rengoku (12402 / 20280): Kich hoat moi khi doi phuong trieu hoi quai thu
	if arg_15_0._opponent and not arg_15_0._opponent._isSkillDisabled and not arg_15_0._opponent._isMonsterSkillDisabled and not arg_15_0._opponent._isSkillDisabledBy6421 and not arg_15_1:isStatusValNotSummon() and arg_15_1:isAlive() and B.isAnyMonster(arg_15_1) then
		local oppo = arg_15_0._opponent
		local kyoDmg = B.isDarkOrDevilMonster(arg_15_1) and 600 or 300
		local triggeredNK = false
		for _, bc in ipairs(oppo:getBoardCards()) do
			if B.isAlive(bc) and bc:canCastMonsterSkill() then
				if bc:isInfoId(12399) or bc._infoId == 12399 or bc:hasSkillFast(20273) then
					oppo:incHp(oppo._fortress, 800, false, bc._id, 20273, Data.SkillMode.using)
					if oppo._fortress then oppo._fortress._needAccount = true end
					triggeredNK = true
				end
				if bc:isInfoId(12402) or bc._infoId == 12402 or bc:hasSkillFast(20280) then
					oppo:addDamage(arg_15_0._fortress, kyoDmg, bc._id, 20280, Data.SkillMode.using)
					if arg_15_0._fortress then arg_15_0._fortress._needAccount = true end
					triggeredNK = true
				end
			end
		end
		if triggeredNK then
			arg_15_1._needAccount = true
			local actCard = arg_15_0._actionCard or (arg_15_0.getActionCard and arg_15_0:getActionCard())
			if actCard then
				actCard._needAccount = true
			end
		end
	end

	-- Tanjiro (12397 / 20263): 1 luot 1 lan, doi phuong trieu hoi quai he bong toi hoac toc Quy se kich hoat, pha huy quai thu do (xuyen qua 12008), phe ta rut 1 la.
	if arg_15_0._opponent and not arg_15_1:isStatusValNotSummon() and arg_15_1:isAlive() and B.isDarkOrDevilMonster(arg_15_1) then
		local oppo = arg_15_0._opponent
		local actP = (arg_15_0.getActionPlayer and arg_15_0:getActionPlayer()) or arg_15_0
		local alreadyMoving = false
		if actP and actP._cardStatusToChange then
			for _, it in ipairs(actP._cardStatusToChange) do
				if it._card == arg_15_1 then
					alreadyMoving = true
					break
				end
			end
		end
		if not alreadyMoving and (oppo._castedSkillCounts[20263] or 0) == 0 then
			local tanjiroCard = nil
			for _, tc in ipairs(oppo:getBoardCards()) do
				if B.isAlive(tc) and (tc:isInfoId(12397) or tc._infoId == 12397 or tc:hasSkillFast(20263)) and tc:canCastMonsterSkill() then
					tanjiroCard = tc
					break
				end
			end
			if tanjiroCard and B.canDestroyMonsterBypass12008(arg_15_1) then
				oppo._castedSkillCounts[20263] = 1
				arg_15_0:changeCardStatus(arg_15_1, BattleData.CardStatus.board, BattleData.CardStatus.grave, BattleData.CardStatusVal.b2g_destroy, tanjiroCard)
				local drawCards = oppo:filterCanChangeToHandCards(oppo._pileCards)
				if #drawCards > 0 then
					oppo:changeCardStatus(drawCards[1], BattleData.CardStatus.pile, BattleData.CardStatus.hand, BattleData.CardStatusVal.p2h_deal, tanjiroCard)
				end
			end
		end
	end

	-- Muzan (40788 / 20312): 1 lan 1 luot, doi phuong trieu hoi quai se kich hoat, pha huy va dua quai do vao mo phe ta,
	-- sau do la bai nay nhan 11001, 11002, 11003, 11004 trong luot nay
	if arg_15_0._opponent and not arg_15_1:isStatusValNotSummon() and arg_15_1:isAlive() and B.isAnyMonster(arg_15_1) then
		local oppo = arg_15_0._opponent
		local alreadyMovingMuzan = false
		if arg_15_0._saved and arg_15_0._saved._cardStatusToChange then
			for _, item in ipairs(arg_15_0._saved._cardStatusToChange) do
				if item._card == arg_15_1 and (item._destStatus == BattleData.CardStatus.grave or item._destStatus == BattleData.CardStatus.leave) then
					alreadyMovingMuzan = true
					break
				end
			end
		end
		if not alreadyMovingMuzan and not arg_15_1:hasShieldInType(BattleData.PositiveType.shieldMonster) and arg_15_1:canChangeToGrave() then
			local turnKey = tostring(arg_15_0._round or 0) .. "_" .. tostring(oppo._round or 0)
			for _, mc in ipairs(oppo:getBoardCards()) do
				if B.isAlive(mc) and mc:canCastMonsterSkill() and (mc:isInfoId(40788) or mc._infoId == 40788 or mc:hasSkillFast(20312))
					and not mc._muzan20312UsedThisTurn and mc._muzan20312RoundKey ~= turnKey then
					mc._muzan20312UsedThisTurn = true
					mc._muzan20312RoundKey = turnKey
					oppo._castedSkillCounts[20312] = (oppo._castedSkillCounts[20312] or 0) + 1
					arg_15_0:changeCardStatus(arg_15_1, arg_15_1._status, BattleData.CardStatus.grave, BattleData.CardStatusVal.x2g_oppo, mc, 20312, Data.SkillMode.using)
					oppo:incShield(mc, { 11001, 11002, 11003, 11004 }, true, false, mc._id, 20312, Data.SkillMode.using)
					mc._muzan20312ShieldTurn = true
					mc._needAccount = true
					local actCard = arg_15_0._actionCard or (arg_15_0.getActionCard and arg_15_0:getActionCard())
					if actCard then
						actCard._needAccount = true
					end
					break
				end
			end
		end
	end

	-- Dimensional Barrier (30598 / 20117): Khi quái đối thủ triệu hồi 1 trong 4 loại này: Nghi thức, Dung hợp, Đồng bộ hoặc XYZ sẽ kích hoạt.
	-- Trong phần còn lại của lượt này, cả hai người chơi không thể Triệu Hồi Đặc Biệt quái thú thuộc loại đã được kích hoạt, đồng thời vô hiệu hóa hiệu ứng của tất cả quái vật thuộc loại đó khi chúng đang ở trên sân.
	if not arg_15_1:isStatusValNotSummon() and (arg_15_1:isMonster() or arg_15_1:isMonsterRare() or arg_15_1._type == Data.CardType.monster or arg_15_1._type == Data.CardType.rare) then
		local isCeremony = arg_15_1:isCeremonyMonster() or (arg_15_1._info and (arg_15_1._info._option == 7 or arg_15_1._info._category == 7)) or (arg_15_1.hasMonsterOption and arg_15_1:hasMonsterOption(Data.MonsterOption.is_ceremony))
		local isMerge = arg_15_1:isMerge() or (arg_15_1._info and (arg_15_1._info._option == 6 or arg_15_1._info._category == 6)) or (arg_15_1.hasMonsterOption and arg_15_1:hasMonsterOption(Data.MonsterOption.is_merge))
		local isSync = arg_15_1:isSync() or (arg_15_1._info and (arg_15_1._info._option == 5 or arg_15_1._info._category == 5)) or (arg_15_1.hasMonsterOption and arg_15_1:hasMonsterOption(Data.MonsterOption.is_sync))
		local isXYZ = arg_15_1:isXYZ() or (arg_15_1._info and (arg_15_1._info._option == 8 or arg_15_1._info._category == 8)) or (arg_15_1.hasMonsterOption and arg_15_1:hasMonsterOption(Data.MonsterOption.is_xyz))

		local monType = nil
		local monTypeName = ""
		if isCeremony then
			monType = 1
			monTypeName = "Nghi Thức"
		elseif isMerge then
			monType = 2
			monTypeName = "Dung Hợp"
		elseif isSync then
			monType = 3
			monTypeName = "Đồng Bộ"
		elseif isXYZ then
			monType = 4
			monTypeName = "XYZ"
		end

		local monOwner = arg_15_1._owner or arg_15_0
		local oppo = monOwner and monOwner._opponent

		-- Neu Dimensional Barrier da duoc kich hoat truoc do trong luot nay, lap tuc dong bang quai moi vao san neu cung loai
		if monType and monOwner and monOwner._roundDimBarrierType == monType then
			monOwner:incNegativeStatus(arg_15_1, { BattleData.NegativeType.boardMonsterSkillFrozen }, false, 30598, 20117, Data.SkillMode.using)
		end

		if monType and oppo and not oppo._isSkillDisabled and not oppo._isSkillDisabledBy6421 and not oppo._isTrapSkillDisabled and not oppo._isMagicTrapDisabled then
			local actP = arg_15_0:getActionPlayer() or arg_15_0
			local turnId = (actP._round or 0) * 1000 + (actP._opponent and actP._opponent._round or 0)
			if oppo._dbarrierTriggerTurn ~= turnId and (oppo._castedSkillCounts[20117] or 0) == 0 then
				local dBarrierCard = nil
				for _, c in ipairs(oppo:getBattleCards("CS")) do
					if (c:isInfoId(30598) or c._infoId == 30598 or c:hasSkillFast(20117)) and (c._status == BattleData.CardStatus.cover or c._status == BattleData.CardStatus.magic or c._status == BattleData.CardStatus.trap) then
						dBarrierCard = c
						break
					end
				end
				-- Dimensional Barrier (30598): Chi kich hoat tu the bai UP tren san (cover), khong kich hoat tu tay!

				if dBarrierCard then
					oppo._dbarrierTriggerTurn = turnId
					oppo._castedSkillCounts[20117] = 1
					oppo._roundDimBarrierType = monType
					monOwner._roundDimBarrierType = monType

					local prevStatus = dBarrierCard._status
					local sVal = (prevStatus == BattleData.CardStatus.hand) and BattleData.CardStatusVal.h2gl_normal or BattleData.CardStatusVal.x2gl_cost
					oppo:changeCardStatus(dBarrierCard, prevStatus, BattleData.CardStatus.grave, sVal, dBarrierCard)
					oppo:account()

					monOwner:incNegativeStatus(arg_15_1, { BattleData.NegativeType.boardMonsterSkillFrozen }, false, 30598, 20117, Data.SkillMode.using)

					for _, p in ipairs({ monOwner, oppo }) do
						if p then
							for _, m in ipairs(p:getBoardCards()) do
								local match = (monType == 1 and (m:isCeremonyMonster() or (m.isCeremony and m:isCeremony()) or (m._info and (m._info._option == 7 or m._info._category == 7)) or (m.hasMonsterOption and m:hasMonsterOption(Data.MonsterOption.is_ceremony))))
									or (monType == 2 and (m:isMerge() or (m._info and (m._info._option == 6 or m._info._category == 6)) or (m.hasMonsterOption and m:hasMonsterOption(Data.MonsterOption.is_merge))))
									or (monType == 3 and (m:isSync() or (m._info and (m._info._option == 5 or m._info._category == 5)) or (m.hasMonsterOption and m:hasMonsterOption(Data.MonsterOption.is_sync))))
									or (monType == 4 and (m:isXYZ() or (m._info and (m._info._option == 8 or m._info._category == 8)) or (m.hasMonsterOption and m:hasMonsterOption(Data.MonsterOption.is_xyz))))
								if match then
									p:incNegativeStatus(m, { BattleData.NegativeType.boardMonsterSkillFrozen }, false, 30598, 20117, Data.SkillMode.using)
								end
							end
							p:account()
						end
					end
					arg_15_0:battleLog("[BATTLE] Dimensional Barrier (30598) kich hoat khi doi phuong trieu hoi quai %s! Vo hieu hoa toan bo quai %s va cam Trieu Hoi Dac Biet trong luot nay.", monTypeName, monTypeName)
				end
			end
		end
	end

	-- Goku Ultra Instinct (40773 / 20084, 20085): Khi len san
	arg_15_1._zeref20456Triggered = nil
	arg_15_1._daiHoi20447Granted = nil
	arg_15_1._transcendent20496Triggered = nil
	arg_15_1._trident20499ExtraAtks = nil
	arg_15_1._trident20499ExtraAtksTurn = nil
	arg_15_1._erza20844TriggeredTurn = nil
	arg_15_1._erza20844DoubleTurn = nil
	arg_15_1._erza20844AtkGain = nil
	arg_15_1._erza20844DoubleBonus = nil
	arg_15_1._erza20844ExtraAtks = nil
	arg_15_1._erza20844ExtraAtksTurn = nil
	arg_15_1._erza40839AtkBonus = nil
	if (arg_15_1:isInfoId(12435) or arg_15_1._infoId == 12435 or (arg_15_1.hasSkillFast and arg_15_1:hasSkillFast(20485)))
		and not (arg_15_1.isStatusValNotSummon and arg_15_1:isStatusValNotSummon())
		and (not (arg_15_1.isStatusValNormalSummon and arg_15_1:isStatusValNormalSummon()) or (arg_15_1._triggerSid ~= nil and arg_15_1._triggerSid ~= 0)) then
		arg_15_1._genroku20485Eligible = true
	else
		arg_15_1._genroku20485Eligible = nil
	end
	if (B.isFairyTailMonster and B.isFairyTailMonster(arg_15_1)) or (B.isDragonMonster and B.isDragonMonster(arg_15_1)) then
		B.refreshFairyTailBoardAuras(arg_15_0)
	end
	if B.isTenpaiDragonMonster and B.isTenpaiDragonMonster(arg_15_1) and B.refreshSangenBoardAuras then
		B.refreshSangenBoardAuras(arg_15_0)
	end
	if B.isTienNghichMonster and B.isTienNghichMonster(arg_15_1) and B.refreshMaiHoaBoardAuras then
		B.refreshMaiHoaBoardAuras(arg_15_0)
	end
	arg_15_1._hikari20641Triggered = nil
	if B and B.isLiqiCard and B.isLiqiCard(arg_15_1) and B.refreshLiqiBoardAuras then
		B.refreshLiqiBoardAuras(arg_15_0)
	end
	if B and B.isBlueArchiveCard and B.isBlueArchiveCard(arg_15_1) then
		if (arg_15_1._infoId == 40822 or (arg_15_1.isInfoId and arg_15_1:isInfoId(40822)) or arg_15_1:hasSkillFast(20656)) and arg_15_1:canCastMonsterSkill(Data.SkillMode.bcs2_, 20656) then
			arg_15_0:incShield(arg_15_1, { 11002 }, false, false, arg_15_1._id, 20656, Data.SkillMode.using)
		end
		if B.refreshBlueArchiveBoardAuras then
			B.refreshBlueArchiveBoardAuras(arg_15_0)
		end
	end
	if B and B.isThuThan12320Card and B.isThuThan12320Card(arg_15_1) then
		arg_15_0:incShield(arg_15_1, { 12007 }, false, false, arg_15_1._id, 12007, Data.SkillMode.using)
		if B.tryThuThan12320Fetch30592 then
			B.tryThuThan12320Fetch30592(arg_15_0, arg_15_1, Data.SkillMode.using)
		end
	end
	if B and B.refreshThuThan14674Auras and ((B.isTruTienMonster and B.isTruTienMonster(arg_15_1)) or (B.isThuThan12320Card and B.isThuThan12320Card(arg_15_1)) or arg_15_1:hasSkillFast(14674)) then
		B.refreshThuThan14674Auras(arg_15_0)
	end
	if B and B.isLyNguyen12438Card and B.isLyNguyen12438Card(arg_15_1) and B.refreshLyNguyen20528Auras then
		B.refreshLyNguyen20528Auras(arg_15_0)
	end
	if B and B.refreshCaiThia20573Auras then
		B.refreshCaiThia20573Auras(arg_15_0)
	end
	if B and B.refreshPtbd20621Auras then
		B.refreshPtbd20621Auras(arg_15_0)
	end
	if ((B.isFireDragonMonster and B.isFireDragonMonster(arg_15_1)) or (arg_15_1.hasSkillFast and arg_15_1:hasSkillFast(20488))) and B.refreshTenpai20488AtkAuras then
		B.refreshTenpai20488AtkAuras(arg_15_0)
	end
	if B.onAcnologia40805EnterBoard then
		B.onAcnologia40805EnterBoard(arg_15_0, arg_15_1)
	end
	arg_15_1._negatedByDuaHauBang20611 = nil
	if B.onZeref40806EnterBoard then
		B.onZeref40806EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onDuaHauBang40817EnterBoard then
		B.onDuaHauBang40817EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onThanhThuy40810EnterBoard then
		B.onThanhThuy40810EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onHongDiep40833EnterBoard then
		B.onHongDiep40833EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onThanhSuong40840EnterBoard then
		B.onThanhSuong40840EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onBachPham40843EnterBoard then
		B.onBachPham40843EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onToMacGia12470EnterBoard then
		B.onToMacGia12470EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onLaoDiec12471EnterBoard then
		B.onLaoDiec12471EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onDieuTichTuyet20870CardSummoned then
		B.onDieuTichTuyet20870CardSummoned(arg_15_0, arg_15_1)
	end
	if B.onThienVanTu20886CardSummoned then
		B.onThienVanTu20886CardSummoned(arg_15_0, arg_15_1)
	end
	if B.onHoTroTrickStar20894CardSummoned then
		B.onHoTroTrickStar20894CardSummoned(arg_15_0, arg_15_1)
	end
	if B.onTrickStar40846EnterBoard then
		B.onTrickStar40846EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onTrickStar40847EnterBoard then
		B.onTrickStar40847EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onTrickStar20921CardSummoned then
		B.onTrickStar20921CardSummoned(arg_15_0, arg_15_1)
	end
	if B.onEsDanChu40853EnterBoard then
		B.onEsDanChu40853EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onEsChiChiEmEm40854EnterBoard then
		B.onEsChiChiEmEm40854EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onEsChiChiEmEm20942OppoLightSummon then
		B.onEsChiChiEmEm20942OppoLightSummon(arg_15_0, arg_15_1)
	end
	if B.refreshEsDanChu20943BoardDebuffs and arg_15_1.hasSkillFast and arg_15_1:hasSkillFast(20943) then
		B.refreshEsDanChu20943BoardDebuffs(arg_15_0)
	end
	if B.onDiaLiet20510EnterBoard then
		B.onDiaLiet20510EnterBoard(arg_15_0, arg_15_1)
	end
	if B.onDaiHoi21193ApplyBoardEffects then
		B.onDaiHoi21193ApplyBoardEffects(arg_15_0, arg_15_1, not (arg_15_1.isStatusValNotSummon and arg_15_1:isStatusValNotSummon()))
	end
	local not6421LockedEnd = not (B and B.isOppoLockedBySynchro6421 and B.isOppoLockedBySynchro6421(arg_15_0))
	if not6421LockedEnd and B.tryTriggerGray20385OnSpecialSummon then
		B.tryTriggerGray20385OnSpecialSummon(arg_15_1)
	end
	if not6421LockedEnd and B.tryTriggerSageIrene20460OnDragonSummon then
		B.tryTriggerSageIrene20460OnDragonSummon(arg_15_1)
	end
	if not6421LockedEnd and B and B.tryTriggerRauDiep20580OnOppoSummon then
		B.tryTriggerRauDiep20580OnOppoSummon(arg_15_0, arg_15_1)
	end
	if not6421LockedEnd and B and B.tryTriggerLieuMi20786OnOppoSummon then
		B.tryTriggerLieuMi20786OnOppoSummon(arg_15_0, arg_15_1)
	end
	arg_15_1._paleo20789DefExpireSum = nil
	arg_15_1._paleo20793AtkZeroExpireSum = nil
	arg_15_1._paleo20793TriggeredAttackIndex = nil
	arg_15_1._paleo20825TriggeredAttackIndex = nil
	arg_15_1._attackNegatedBy20789 = nil
	arg_15_1._checkPaleo20809AfterHalo = nil
	arg_15_1._paleo20809Handled = nil
	arg_15_1._paleo20842Handled = nil
	if not6421LockedEnd and B and B.tryTriggerPaleoMarrella20801OnOppoSummon then
		B.tryTriggerPaleoMarrella20801OnOppoSummon(arg_15_0, arg_15_1)
	end
	if not6421LockedEnd and B and B.tryTriggerPaleoDunkleosteus20842OnOppoSummon then
		B.tryTriggerPaleoDunkleosteus20842OnOppoSummon(arg_15_0, arg_15_1)
	end
	if not6421LockedEnd and B and B.tryTriggerPaleoHallucigenia20809OnOppoSummon then
		B.tryTriggerPaleoHallucigenia20809OnOppoSummon(arg_15_0, arg_15_1)
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_15_0, arg_15_1)
	end
	arg_15_1._flo40731LeaveHandled = nil
	if not6421LockedEnd and B.tryTriggerZeref20538OnOppoSummon then
		B.tryTriggerZeref20538OnOppoSummon(arg_15_0, arg_15_1)
	end
	if not6421LockedEnd and B.tryTriggerElsu12383OnOppoSummon then
		B.tryTriggerElsu12383OnOppoSummon(arg_15_0, arg_15_1)
	end
	if not6421LockedEnd and B.tryTriggerDuaHauBang8035OnOppoSummon then
		B.tryTriggerDuaHauBang8035OnOppoSummon(arg_15_0, arg_15_1)
	end
	if (B.isMinecraftCard and B.isMinecraftCard(arg_15_1) or (B.isZombieCategoryCard and B.isZombieCategoryCard(arg_15_1))) and B.refreshMinecraftBoardAuras then
		B.refreshMinecraftBoardAuras(arg_15_0)
	end
	if B.onWither40748EnterBoard then
		B.onWither40748EnterBoard(arg_15_0, arg_15_1)
	end
	if B.tryTriggerWolf20548OnSummon then
		B.tryTriggerWolf20548OnSummon(arg_15_0, arg_15_1)
	end
	if not6421LockedEnd and B.tryTriggerCreeper20547OnOppoSpecialSummon then
		B.tryTriggerCreeper20547OnOppoSpecialSummon(arg_15_0, arg_15_1)
	end
	if not6421LockedEnd and B.tryTriggerCreeperXyz20567OnExtraSummon then
		B.tryTriggerCreeperXyz20567OnExtraSummon(arg_15_0, arg_15_1)
	end
	arg_15_1._namDen20586Triggered = nil
	arg_15_1._otCay20591Triggered = nil
	arg_15_1._canTriggerOtCay20591OnDie = nil
	arg_15_1._rauDiep20581Triggered = nil
	if not6421LockedEnd and B and B.tryTriggerDauLuaOnOppoSummon then
		B.tryTriggerDauLuaOnOppoSummon(arg_15_0, arg_15_1)
	end
	if not6421LockedEnd and B and B.tryTriggerDauBangOnOppoSummon then
		B.tryTriggerDauBangOnOppoSummon(arg_15_0, arg_15_1)
	end
	if arg_15_0._opponent and B.tryAutoSummonFTExtraBossesForPlayer then
		B.tryAutoSummonFTExtraBossesForPlayer(arg_15_0._opponent)
	end

	local has20084 = B.isGokuUi20084Card(arg_15_1)
	local has20085 = B.isGokuUi20085Card(arg_15_1)
	if (has20084 or has20085) and arg_15_1._status == BattleData.CardStatus.board then
		local pOwner = arg_15_1._owner or arg_15_0
		local oppo = pOwner and pOwner._opponent
		if oppo then
			-- 20084: Dua tat ca bai tren tay va trong bo bai them cua doi thu vao mo
			if has20084 and not arg_15_1._gokuUi20084Done then
				arg_15_1._gokuUi20084Done = true
				local movedRare = {}
				if oppo._rareCards then
					while #oppo._rareCards > 0 do
						local c = table.remove(oppo._rareCards, 1)
						if c.saveAndReset then pcall(function() c:saveAndReset() end) end
						c._status = BattleData.CardStatus.grave
						c._statusVal = BattleData.CardStatusVal.p2g_drop
						oppo:addCardToGrave(c)
						table.insert(movedRare, c)
					end
				end

				-- Sync client UI sprites for directly moved rare cards so grave triggers never nil-crash
				if oppo._isClient and #movedRare > 0 then
					pcall(function()
						local bUi = B._currentBattleUi or (lc and lc._runningScene and lc._runningScene._battleUi)
						local oppoUi = bUi and (bUi._player == oppo and bUi._playerUi or (bUi._opponent == oppo and bUi._opponentUi or nil))
						if oppoUi then
							for _, c in ipairs(movedRare) do
								local spr = oppoUi:getCardSprite(c) or oppoUi:createCardSprite(c, false)
								if spr then
									if oppoUi._pRareCards then
										for ri = #oppoUi._pRareCards, 1, -1 do
											if oppoUi._pRareCards[ri] == spr then
												table.remove(oppoUi._pRareCards, ri)
											end
										end
									end
									if c._status == BattleData.CardStatus.grave and oppoUi.addGraveCard then
										oppoUi:addGraveCard(spr)
									else
										spr:setVisible(false)
									end
								end
							end
							if oppoUi.updateRareArea then oppoUi:updateRareArea() end
							if oppoUi.updateGraveArea then oppoUi:updateGraveArea() end
							if oppoUi.sendEvent and PlayerUi and PlayerUi.EventType then
								oppoUi:sendEvent(PlayerUi.EventType.update_card_pile_count)
							end
						end
					end)
				end

				local handTargets = {}
				if oppo._handCards then
					for i = 1, #oppo._handCards do
						local c = oppo._handCards[i]
						if c then table.insert(handTargets, c) end
					end
				end
				for _, c in ipairs(handTargets) do
					if c._status == BattleData.CardStatus.hand then
						oppo:changeCardStatus(c, c._status, BattleData.CardStatus.grave, BattleData.CardStatusVal.h2g_drop, arg_15_1)
					end
				end
			end

			-- 20085: Ngoai tru 1 quai thu co ATK cao nhat tren san doi phuong, pha huy tat ca quai thu tren san 2 ben (xuyen qua 12002, 12008),
			-- sau do khoa 4 o quai thu cua moi ben (de lai 1v1)
			if has20085 and not arg_15_1._gokuUi20085Done then
				arg_15_1._gokuUi20085Done = true
				local oppKeep = nil
				local oppBestAtk = -1
				if oppo._boardCards then
					for i = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
						local c = oppo._boardCards[i]
						if c and c ~= arg_15_1 and B.isAlive(c) and (c:isMonster() or c:isMonsterRare()) then
							local cAtk = c._atk or 0
							if oppKeep == nil or cAtk > oppBestAtk then
								oppKeep = c
								oppBestAtk = cAtk
							end
						end
					end
				end

				local destroyOwn = {}
				if pOwner._boardCards then
					for i = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
						local c = pOwner._boardCards[i]
						if c and c ~= arg_15_1 and c._status == BattleData.CardStatus.board and (c:isMonster() or c:isMonsterRare()) and B.canDestroyMonsterBypass12002And12008(c, arg_15_1) then
							table.insert(destroyOwn, c)
						end
					end
				end

				local destroyOppo = {}
				if oppo._boardCards then
					for i = 1, Data.MAX_CARD_COUNT_ON_BOARD + 1 do
						local c = oppo._boardCards[i]
						if c and c ~= arg_15_1 and c ~= oppKeep and c._status == BattleData.CardStatus.board and (c:isMonster() or c:isMonsterRare()) and B.canDestroyMonsterBypass12002And12008(c, arg_15_1) then
							table.insert(destroyOppo, c)
						end
					end
				end

				for _, c in ipairs(destroyOwn) do
					if c._status == BattleData.CardStatus.board and B.canDestroyMonsterBypass12002And12008(c, arg_15_1) then
						pOwner:changeCardStatus(c, BattleData.CardStatus.board, BattleData.CardStatus.grave, BattleData.CardStatusVal.b2g_skill, arg_15_1)
					end
				end
				for _, c in ipairs(destroyOppo) do
					if c._status == BattleData.CardStatus.board and B.canDestroyMonsterBypass12002And12008(c, arg_15_1) then
						oppo:changeCardStatus(c, BattleData.CardStatus.board, BattleData.CardStatus.grave, BattleData.CardStatusVal.b2g_skill, arg_15_1)
					end
				end

				if B.isAlive(arg_15_1) and arg_15_1._status == BattleData.CardStatus.board then
					B.syncGokuUi40773BoardLock(pOwner, oppo, arg_15_1, oppKeep, true)
				end
			end

			oppo:account()
			pOwner:account()

			B.updateGokuUiBoardLockUi(oppo)
			B.updateGokuUiBoardLockUi(pOwner)
		end
	end

	-- Shank (40796 / 20348): Cham Dut Chien Tranh - 1 lan duy nhat trong tran, khi duoc trieu hoi len san: 2 ben nhan 12005 den het luot ke cua moi ben
	local isShank20348 = (arg_15_1:isInfoId(40796) or arg_15_1._infoId == 40796 or arg_15_1:hasSkillFast(20348))
	if isShank20348 and arg_15_1._status == BattleData.CardStatus.board
		and not arg_15_1:isStatusValNotSummon()
		and arg_15_1:canCastMonsterSkill() then
		local pOwner = arg_15_1._owner or arg_15_0
		local oppo = pOwner and pOwner._opponent
		if pOwner and oppo and not pOwner._shank20348Triggered and not oppo._shank20348Triggered and not pOwner._isSkillDisabled then
			pOwner._shank20348Triggered = true
			oppo._shank20348Triggered = true
			local turnOwner
			if pOwner._stepStatus ~= BattleData.Status.wait_opponent and oppo._stepStatus == BattleData.Status.wait_opponent then
				turnOwner = pOwner
			elseif oppo._stepStatus ~= BattleData.Status.wait_opponent and pOwner._stepStatus == BattleData.Status.wait_opponent then
				turnOwner = oppo
			elseif (pOwner._round or 0) > (oppo._round or 0) then
				turnOwner = pOwner
			elseif (oppo._round or 0) > (pOwner._round or 0) then
				turnOwner = oppo
			else
				turnOwner = arg_15_0
			end
			local nonTurnOwner = (turnOwner == pOwner) and oppo or pOwner
			local expireMap = {
				[turnOwner] = (turnOwner._round or 0) + 1,
				[nonTurnOwner] = (nonTurnOwner._round or 0) + 2,
			}
			for _, pl in ipairs({ pOwner, oppo }) do
				if pl and pl._fortress then
					if not pl._fortress:hasBuff(true, BattleData.PositiveType.shieldExHp) then
						pl:incShield(pl._fortress, { 12005 }, true, false, arg_15_1._id, 20348, Data.SkillMode.magic)
					else
						pl:incPositiveStatus(pl._fortress, { BattleData.PositiveType.shieldExHp }, false, arg_15_1._id, 20348, Data.SkillMode.magic)
						pl:incPositiveValue(pl._fortress, BattleData.PositiveType.shieldExHp, 65537, Data.AggregateType.table, arg_15_1._id, 20348, Data.SkillMode.magic)
					end
					pl._fortress._shank20348Protected = true
					pl._fortress._shank20348ExpireRound = expireMap[pl]
					pl._fortress._needAccount = true
				end
			end
			pOwner:account()
			oppo:account()
		end
	end

	-- Edward Newgate (40797 / 20376): 1 luot 1 lan, khi len san, pha huy 2 quai co ATK thap nhat tren san doi phuong (xuyen 12002, 12008), khoa 2 o trong 2 luot doi phuong
	local isNewgate = (arg_15_1._infoId == 40797 or (arg_15_1._info and arg_15_1._info._id == 40797) or arg_15_1:hasSkillFast(20376))
	if isNewgate and arg_15_1._status == BattleData.CardStatus.board and not arg_15_1._newgate20376Done and not arg_15_1:isStatusValNotSummon() and arg_15_1:canCastMonsterSkill() then
		arg_15_1._newgate20376Done = true
		local pOwner = arg_15_1._owner or arg_15_0
		local oppo = pOwner and pOwner._opponent
		if pOwner and ((pOwner._castedSkillCounts and pOwner._castedSkillCounts[20376]) or 0) == 0 and oppo then
			pOwner._castedSkillCounts = pOwner._castedSkillCounts or {}
			pOwner._castedSkillCounts[20376] = 1
			local cands = {}
			for _, m in ipairs(oppo:getBoardCards()) do
				if m and B.isAlive(m) and B.isAnyMonster(m) and B.canDestroyMonsterBypass12002And12008(m, arg_15_1) then
					table.insert(cands, m)
				end
			end
			table.sort(cands, function(a, b)
				local aa = a._atk or 0
				local ba = b._atk or 0
				if aa ~= ba then return aa < ba end
				return (a._pos or 99) < (b._pos or 99)
			end)
			local vacatedList = {}
			local destroyCount = math.min(2, #cands)
			for i = 1, destroyCount do
				local m = cands[i]
				if m and B.isAlive(m) then
					local prePos = m._pos
					pOwner:setCardStatus(m, BattleData.CardStatus.grave, arg_15_1._id, 20376, Data.SkillMode.magic, BattleData.CardStatusVal.b2g_skill)
					local lastU = m._underSkills and m._underSkills[#m._underSkills]
					if prePos and ((oppo._boardCards and oppo._boardCards[prePos] == nil) or (lastU and lastU._sid == 20376 and lastU._status == BattleData.CardStatus.grave)) then
						table.insert(vacatedList, prePos)
					end
				end
			end
			B.applyNewgate20376BoardLock(pOwner, oppo, arg_15_1._id, vacatedList, 2)
		end
	end

	if B and B.onCardEnterBoardForNatsu then
		B.onCardEnterBoardForNatsu(arg_15_0, arg_15_1)
	end

	-- Goku SSJ Blue (40772 / 20082, 20083): Khi len san
	local isGokuBlue = (arg_15_1._infoId == 40772 or (arg_15_1._info and arg_15_1._info._id == 40772) or arg_15_1:hasSkillFast(20082))
	if isGokuBlue and arg_15_1._status == BattleData.CardStatus.board and not arg_15_1._gokuBlue20082Done then
		arg_15_1._gokuBlue20082Done = true
		local pOwner = arg_15_1._owner or arg_15_0
		local oppo = pOwner and pOwner._opponent
		if oppo then
			local function getCardAtkVal(c)
				if not c then return 0 end
				if c.getAtk then
					local v = c:getAtk()
					if type(v) == "number" then return v end
				end
				if type(c._atk) == "number" then return c._atk end
				if type(c._atk) == "table" and type(c._atk[1]) == "number" then return c._atk[1] end
				if c._info and c._info._atk then
					if type(c._info._atk) == "number" then return c._info._atk end
					if type(c._info._atk) == "table" and type(c._info._atk[1]) == "number" then return c._info._atk[1] end
				end
				return 0
			end

			-- 20082: Loai bo ngau nhien toi da 2 quai ATK <= 3000 trong bo bai phu doi phuong
			local removedRare = {}
			if oppo._rareCards then
				local eligible = {}
				for i, c in ipairs(oppo._rareCards) do
					if getCardAtkVal(c) <= 3000 then
						table.insert(eligible, i)
					end
				end
				local pickedSet = {}
				local pickCount = math.min(2, #eligible)
				for _ = 1, pickCount do
					local rIdx
					if pOwner and pOwner.getRandom then
						rIdx = math.min(#eligible, math.max(1, math.floor(pOwner:getRandom() * #eligible) + 1))
					elseif oppo and oppo.getRandom then
						rIdx = math.min(#eligible, math.max(1, math.floor(oppo:getRandom() * #eligible) + 1))
					else
						rIdx = math.random(#eligible)
					end
					pickedSet[eligible[rIdx]] = true
					table.remove(eligible, rIdx)
				end
				local newRare = {}
				for i, c in ipairs(oppo._rareCards) do
					if pickedSet[i] then
						if c.saveAndReset then pcall(function() c:saveAndReset() end) end
						c._status = BattleData.CardStatus.leave
						oppo:addCardToLeave(c)
						table.insert(removedRare, c)
					else
						table.insert(newRare, c)
					end
				end
				oppo._rareCards = newRare
			end
			if oppo._isClient and #removedRare > 0 then
				pcall(function()
					local bUi = B._currentBattleUi or (lc and lc._runningScene and lc._runningScene._battleUi)
					local oppoUi = bUi and (bUi._player == oppo and bUi._playerUi or (bUi._opponent == oppo and bUi._opponentUi or nil))
					if oppoUi then
						for _, c in ipairs(removedRare) do
							local spr = oppoUi:getCardSprite(c) or oppoUi:createCardSprite(c, false)
							if spr then
								if oppoUi._pRareCards then
									for ri = #oppoUi._pRareCards, 1, -1 do
										if oppoUi._pRareCards[ri] == spr then
											table.remove(oppoUi._pRareCards, ri)
										end
									end
								end
								spr:setVisible(false)
							end
						end
						if oppoUi.updateRareArea then oppoUi:updateRareArea() end
					end
				end)
			end

			-- 20083: Chi loai bo quai ATK <= 2000 tren san doi thu
			if oppo._boardCards then
				for i = 1, Data.MAX_CARD_COUNT_ON_BOARD do
					local c = oppo._boardCards[i]
					if c and c ~= arg_15_1 and (c:isMonster() or c:isMonsterRare()) then
						if getCardAtkVal(c) <= 2000 and not (B and B.hasMonster12002Shield and B.hasMonster12002Shield(c)) then
							oppo:changeCardStatus(c, BattleData.CardStatus.board, BattleData.CardStatus.leave, nil, nil)
						end
					end
				end
			end
			oppo:account()
			pOwner:account()
		end
	end

	-- Iguro Obanai (12405 / 20287): Khi phe ta trieu hoi dac biet quai "Demon slayer", trieu hoi dac biet la bai nay tu tay
	if not arg_15_1:isStatusValNotSummon() and arg_15_1:isAlive() and B.isDemonSlayerMonster(arg_15_1) then
		local isSpSummon = not arg_15_1:isStatusValNormalSummon() or (arg_15_1._triggerCard ~= nil and not (arg_15_1._sacrificedCards and #arg_15_1._sacrificedCards > 0))
		if isSpSummon then
			local actP = (arg_15_0.getActionPlayer and arg_15_0:getActionPlayer()) or arg_15_0
			for _, hc in ipairs(arg_15_0:getBattleCards("H")) do
				if hc ~= arg_15_1 and (hc:isInfoId(12405) or hc._infoId == 12405 or hc:hasSkillFast(20287)) and arg_15_0:canSpecialSummon(hc) then
					local alreadyQueued = false
					if actP and actP._cardStatusToChange then
						for _, it in ipairs(actP._cardStatusToChange) do
							if it._card == hc then
								alreadyQueued = true
								break
							end
						end
					end
					local spawnPos = not alreadyQueued and arg_15_0:getEmptyBoardPos(hc) or nil
					if spawnPos then
						hc._saved = hc._saved or {}
						hc._saved._pos = spawnPos
						arg_15_0:changeCardStatus(hc, BattleData.CardStatus.hand, BattleData.CardStatus.board, BattleData.CardStatusVal.h2b_special, arg_15_1)
						break
					end
				end
			end
		end
	end

	-- Akaza (40785 / 20303): Nhan 12001 Tuong Chan Chien Dau sau khi trieu hoi tu mo
	if arg_15_1._grantAkaza20303Shield and arg_15_1._status == BattleData.CardStatus.board then
		arg_15_1._grantAkaza20303Shield = nil
		arg_15_0:incShield(arg_15_1, { 12001 }, false, false, arg_15_1._id, 20303, Data.SkillMode.once)
		arg_15_0:accountTarget(arg_15_1)
	end

	-- Súc Thốn Thành Không (21198 / 20514): Quái được triệu hồi nhận 12007 (Khiên Chắn Hiệu Quả)
	if arg_15_1._grantSucThon20514Shield and arg_15_1._status == BattleData.CardStatus.board then
		local srcCid = arg_15_1._grantSucThon20514Cid
		local sMode = arg_15_1._grantSucThon20514Mode
		arg_15_1._grantSucThon20514Shield = nil
		arg_15_1._grantSucThon20514Cid = nil
		arg_15_1._grantSucThon20514Mode = nil
		if B and B.applySucThon20514Shield then
			B.applySucThon20514Shield(arg_15_0, arg_15_1, srcCid, sMode)
		end
	end

	-- Mai harpie lady (12407 / 20295, 20299): Khi len san, cap nhat ATK va dua tat ca bai phep/bay tren san doi thu vao mo
	if (arg_15_1:isInfoId(12407) or arg_15_1._infoId == 12407 or arg_15_1:hasSkillFast(20299)) and arg_15_1._status == BattleData.CardStatus.board and not arg_15_1:isStatusValNotSummon() and not arg_15_1._maiHarpie20299Done then
		arg_15_1._maiHarpie20299Done = true
		arg_15_1._byMaiHarpieSummon = nil
		local pOwner = arg_15_1._owner or arg_15_0
		local bonus = B.countHarpieMonstersBoardAndGrave(pOwner) * 500
		arg_15_1._maxAtk = bonus
		arg_15_1._atk = bonus
		local oppo = pOwner and pOwner._opponent
		if oppo then
			local stTargets = {}
			if oppo._coverCards then
				for i = 1, Data.MAX_CARD_COUNT_ON_BOARD do
					local c = oppo._coverCards[i]
					if c then table.insert(stTargets, c) end
				end
			end
			if oppo._showCards then
				for i = 1, Data.MAX_CARD_COUNT_ON_BOARD do
					local c = oppo._showCards[i]
					if c then table.insert(stTargets, c) end
				end
			end
			if oppo._fieldCard then
				table.insert(stTargets, oppo._fieldCard)
			end
			for _, st in ipairs(stTargets) do
				oppo:changeCardStatus(st, st._status, BattleData.CardStatus.grave, BattleData.CardStatusVal.b2g_oppo_sacrifice, arg_15_1)
			end
		end
	end

	arg_15_1._pendingDisabelBoardSkill = nil
	if B and B.handleTieuBach14689ReturnIfMasterGoneOnEnterBoard then
		B.handleTieuBach14689ReturnIfMasterGoneOnEnterBoard(arg_15_0, arg_15_1)
	end
	if B and B.refreshRedRansom20719BoardStats and ((B.isMalissCard and B.isMalissCard(arg_15_1)) or (arg_15_0._opponent and B.isRedRansom20719Active and B.isRedRansom20719Active(arg_15_0._opponent))) then
		B.refreshRedRansom20719BoardStats(arg_15_0)
	end
	if arg_15_1._mjeSummonUnnegatable then
		arg_15_1._mjeSummonUnnegatable = nil
		arg_15_1._mark6485 = nil
	end
end

function var_0_0.addCardToGrave(arg_16_0, arg_16_1)
	if #arg_16_0._graveCards == Data.MAX_CARD_COUNT_IN_GRAVE or not arg_16_1._isTroopCard and (not arg_16_0._isClient or arg_16_0._round ~= 0 or arg_16_0._battleType ~= Data.BattleType.layout and arg_16_0._battleType ~= Data.BattleType.unittest) then
		arg_16_1._destStatus = BattleData.CardStatus.leave

		arg_16_0:addCardToLeave(arg_16_1)

		return
	end

	if ((arg_16_1._leavingBoardWith4339 or arg_16_1:hasSkillFast(4339)) and arg_16_1._sourceStatus == BattleData.CardStatus.board)
		or ((arg_16_0._mark14255 or arg_16_0._mark14788) and (arg_16_1._sourceStatus == BattleData.CardStatus.board or arg_16_1._sourceStatus == BattleData.CardStatus.show or arg_16_1._sourceStatus == BattleData.CardStatus.cover or arg_16_1._sourceStatus == BattleData.CardStatus.field)) then
		arg_16_1._leavingBoardWith4339 = nil
	arg_16_1._drawnByDrawEffect = nil
		arg_16_1._destStatus = BattleData.CardStatus.leave

		arg_16_0:addCardToLeave(arg_16_1)

		return
	end
	if B and B.isMucThanKy30632Card and B.isMucThanKy30632Card(arg_16_1) then
		if B.markMucThanKy30632DestroyByOppoIfApplicable then
			B.markMucThanKy30632DestroyByOppoIfApplicable(arg_16_0, arg_16_1, arg_16_1._sourceStatus or arg_16_1._dieFromStatus, arg_16_1._origDestStatus or BattleData.CardStatus.grave, arg_16_1._statusVal, arg_16_1._triggerCard or arg_16_1._dieByCard)
		end
		if B.shouldRedirectMucThanKy30632ToLeave and B.shouldRedirectMucThanKy30632ToLeave(arg_16_1, arg_16_1._sourceStatus or arg_16_1._dieFromStatus, BattleData.CardStatus.grave) then
			arg_16_1._leavingBoardWith4339 = nil
	arg_16_1._drawnByDrawEffect = nil
			arg_16_1._destStatus = BattleData.CardStatus.leave
			arg_16_0:addCardToLeave(arg_16_1)
			return
		end
	end
	if B and B.isQuyTac30633Card and B.isQuyTac30633Card(arg_16_1) then
		if B.markQuyTac30633LeaveByOppoIfApplicable then
			B.markQuyTac30633LeaveByOppoIfApplicable(arg_16_0, arg_16_1, arg_16_1._sourceStatus or arg_16_1._dieFromStatus, arg_16_1._origDestStatus or BattleData.CardStatus.grave, arg_16_1._statusVal, arg_16_1._triggerCard or arg_16_1._dieByCard)
		end
		arg_16_1._quyTac30633SelfBanishing = nil
	end
	arg_16_1._leavingBoardWith4339 = nil
	arg_16_1._drawnByDrawEffect = nil

		if (arg_16_1._infoId == 12348 or arg_16_1:hasSkillFast(14822)) and arg_16_1._sourceStatus == BattleData.CardStatus.board then
		local oppo = arg_16_0._opponent
		if oppo and #oppo._pileCards > 0 and #oppo._handCards < Data.MAX_CARD_COUNT_IN_HAND then
			local drawCard = oppo._pileCards[1]
			if drawCard then
				oppo:changeCardStatus(drawCard, BattleData.CardStatus.pile, BattleData.CardStatus.hand, BattleData.CardStatusVal.p2h_deal)
			end
		end
	end

	table.insert(arg_16_0._graveCards, arg_16_1)

	if arg_16_1._type == Data.CardType.magic then
		arg_16_1._magicTarget = arg_16_1._saved._magicTarget
	elseif arg_16_1._type == Data.CardType.trap then
		arg_16_1._trapTarget = arg_16_1._saved._trapTarget
	end

	arg_16_1._status = BattleData.CardStatus.grave
	arg_16_1._onGraveRound = arg_16_0._round
	arg_16_1._onGraveEndRound = arg_16_0._endRound
	arg_16_1._20764Triggered = nil
	arg_16_1._20768Banished = nil
	arg_16_1._20769Banished = nil
	arg_16_1._handledBy20764 = nil
	arg_16_1._handledBy20768 = nil

	if arg_16_1._sourceStatus == BattleData.CardStatus.board then
		arg_16_0._opponent._mark2413[#arg_16_0._opponent._mark2413 + 1] = arg_16_1
	end

	if arg_16_1._saved._addSkills ~= nil then
		for iter_16_0 = 1, #arg_16_1._saved._addSkills do
			arg_16_1:addSkill(arg_16_1._saved._addSkills[iter_16_0], 1, BattleData.SkillProvider.given)
		end

		arg_16_1._saved._addSkills = nil
	end

	arg_16_1._isComposeMaterial = nil

	if arg_16_1._triggerCard ~= nil and arg_16_1._triggerCard:hasSkills({
		4048,
		4113,
		4171,
		4186,
		4207,
		4290,
		4305,
		4454,
		4497,
		4511,
		4514,
		4521,
		4526,
		4530,
		4735,
		4736,
		4740,
		4748,
		4836,
		4861,
		4957,
		4978,
		4979,
		4980,
		5244,
		5280,
		5298,
		5430,
		5431,
		5452,
		5470,
		5485,
		5544,
		5549,
		7144,
		7373,
		7544,
		7579,
		7622,
		7631,
		7673,
		7674,
		7693,
		7731,
		14733,
		14734,
		14743,
		7753,
		7831,
		2318,
		2982,
		2985,
		13119,
		13259,
		13264,
		13292,
		13348,
		13718,
		13850,
		13920,
		13989,
		14390,
		14519,
		14555
	}) then
		arg_16_1._isComposeMaterial = true
	end

	arg_16_1._pos = #arg_16_0._graveCards

	lc.clearTable(arg_16_1._saved)
	arg_16_1._isTieuBach14689Returning = nil
	arg_16_1._ltkkDiscardQueued = nil
	if arg_16_0._maiHarpieSentInStep then
		arg_16_0._maiHarpieSentInStep[arg_16_1._id] = nil
	end

	arg_16_0._toGraveCardsInRound[#arg_16_0._toGraveCardsInRound + 1] = arg_16_1

	if arg_16_1._statusVal ~= BattleData.CardStatusVal.g2g_oppo then
		arg_16_1:setDieStat()
	end
	if B and B.isFairyTailMonster and B.isFairyTailMonster(arg_16_1) and B.hasActiveEmblem30611 and B.hasActiveEmblem30611(arg_16_0) then
		B.refreshFairyTailBoardAuras(arg_16_0)
	end
	if B and B.refreshAcnologia20758OpponentAuras then
		B.refreshAcnologia20758OpponentAuras(arg_16_0, arg_16_1)
	end
	if B and B.tryTriggerEmblem20427OnDestroy then
		B.tryTriggerEmblem20427OnDestroy(arg_16_1)
	end
	if B and B.tryTriggerNamDen20586OnOppoDestroy then
		B.tryTriggerNamDen20586OnOppoDestroy(arg_16_1)
	end
	if B and B.tryTriggerHikari20641OnOppoEffectDestroy then
		B.tryTriggerHikari20641OnOppoEffectDestroy(arg_16_1)
	end
	if B and B.tryTriggerProMax20855OnDestroyed then
		B.tryTriggerProMax20855OnDestroyed(arg_16_1)
	end
	if B and B.tryTriggerLmuTanNuong20861OnDestroyed then
		B.tryTriggerLmuTanNuong20861OnDestroyed(arg_16_1)
	end
	if B and B.tryTriggerThanhSuong20864OnDestroyed then
		B.tryTriggerThanhSuong20864OnDestroyed(arg_16_1)
	end
	if B and B.tryTriggerEsChiChiEmEm20938OnDestroyed then
		B.tryTriggerEsChiChiEmEm20938OnDestroyed(arg_16_1)
	end
	if B and B.tryTriggerTanMa20945OnDestroyed then
		B.tryTriggerTanMa20945OnDestroyed(arg_16_1)
	end
	if B and B.tryTriggerElsu20672OnDestroyed then
		B.tryTriggerElsu20672OnDestroyed(arg_16_1)
	end
	if B and B.tryTriggerOtCay20591OnDestroy then
		B.tryTriggerOtCay20591OnDestroy(arg_16_1)
	end
	if B and B.tryTriggerMayCatCo20600OnAllyBattleDestroy then
		B.tryTriggerMayCatCo20600OnAllyBattleDestroy(arg_16_1)
	end
	if B and B.tryReturnXeng20604ToHand then
		B.tryReturnXeng20604ToHand(arg_16_0, arg_16_1)
	end
	if B and B.tryTriggerSangenFuro20462 then
		B.tryTriggerSangenFuro20462(arg_16_1)
	end
	if B and B.isFireDragonMonster and B.isFireDragonMonster(arg_16_1) and B.refreshTenpai20488AtkAuras then
		B.refreshTenpai20488AtkAuras(arg_16_0)
	end
	if B and B.refreshVuongLam12326Auras then
		B.refreshVuongLam12326Auras(arg_16_0)
	end
	if B and B.isBlueArchiveCard and B.isBlueArchiveCard(arg_16_1) and B.refreshBlueArchiveBoardAuras then
		B.refreshBlueArchiveBoardAuras(arg_16_0)
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_16_0, arg_16_1)
	end
	if B and B.tryTriggerEsBetrayal20915Banish then
		B.tryTriggerEsBetrayal20915Banish(arg_16_0, arg_16_1)
	end
end

function var_0_0.addCardToLeave(arg_17_0, arg_17_1)
	arg_17_1._status = BattleData.CardStatus.leave

	if arg_17_1._type == Data.CardType.magic then
		arg_17_1._magicTarget = arg_17_1._saved._magicTarget
	elseif arg_17_1._type == Data.CardType.trap then
		arg_17_1._trapTarget = arg_17_1._saved._trapTarget
		arg_17_1._labGraveTrapSkill = arg_17_1._saved._labGraveTrapSkill
	end

	if arg_17_1._saved._addSkills ~= nil then
		for iter_17_0 = 1, #arg_17_1._saved._addSkills do
			arg_17_1:addSkill(arg_17_1._saved._addSkills[iter_17_0], 1, BattleData.SkillProvider.given)
		end

		arg_17_1._saved._addSkills = nil
	end

	arg_17_1._onLeaveRound = arg_17_0._round
	arg_17_1._onLeaveEndRound = arg_17_0._endRound
	arg_17_0._leaveCards[#arg_17_0._leaveCards + 1] = arg_17_1

	if arg_17_1:isStatusValLeaveTemp() then
		arg_17_0._tempLeaveCards[#arg_17_0._tempLeaveCards + 1] = arg_17_1
	end

	lc.clearTable(arg_17_1._saved)
	arg_17_1._isTieuBach14689Returning = nil
	arg_17_1._xeng20604UsedPending = nil

	if arg_17_1._statusVal ~= BattleData.CardStatusVal.l2l_oppo then
		arg_17_1:setDieStat()
	end
	if B and B.isMucThanKy30632Card and B.isMucThanKy30632Card(arg_17_1) and B.markMucThanKy30632DestroyByOppoIfApplicable then
		B.markMucThanKy30632DestroyByOppoIfApplicable(arg_17_0, arg_17_1, arg_17_1._sourceStatus or arg_17_1._dieFromStatus, arg_17_1._origDestStatus or BattleData.CardStatus.grave, arg_17_1._statusVal, arg_17_1._triggerCard or arg_17_1._dieByCard)
	end
	if B and B.isQuyTac30633Card and B.isQuyTac30633Card(arg_17_1) then
		if B.markQuyTac30633LeaveByOppoIfApplicable then
			B.markQuyTac30633LeaveByOppoIfApplicable(arg_17_0, arg_17_1, arg_17_1._sourceStatus or arg_17_1._dieFromStatus, arg_17_1._origDestStatus or BattleData.CardStatus.leave, arg_17_1._statusVal, arg_17_1._triggerCard or arg_17_1._dieByCard)
		end
		arg_17_1._quyTac30633SelfBanishing = nil
	end
	if B and B.tryTriggerEmblem20427OnDestroy then
		B.tryTriggerEmblem20427OnDestroy(arg_17_1)
	end
	if B and B.tryTriggerNamDen20586OnOppoDestroy then
		B.tryTriggerNamDen20586OnOppoDestroy(arg_17_1)
	end
	if B and B.tryTriggerHikari20641OnOppoEffectDestroy then
		B.tryTriggerHikari20641OnOppoEffectDestroy(arg_17_1)
	end
	if B and B.tryTriggerProMax20855OnDestroyed then
		B.tryTriggerProMax20855OnDestroyed(arg_17_1)
	end
	if B and B.tryTriggerLmuTanNuong20861OnDestroyed then
		B.tryTriggerLmuTanNuong20861OnDestroyed(arg_17_1)
	end
	if B and B.tryTriggerThanhSuong20864OnDestroyed then
		B.tryTriggerThanhSuong20864OnDestroyed(arg_17_1)
	end
	if B and B.tryTriggerEsChiChiEmEm20938OnDestroyed then
		B.tryTriggerEsChiChiEmEm20938OnDestroyed(arg_17_1)
	end
	if B and B.tryTriggerTanMa20945OnDestroyed then
		B.tryTriggerTanMa20945OnDestroyed(arg_17_1)
	end
	if B and B.tryTriggerElsu20672OnDestroyed then
		B.tryTriggerElsu20672OnDestroyed(arg_17_1)
	end
	if B and B.tryTriggerOtCay20591OnDestroy then
		B.tryTriggerOtCay20591OnDestroy(arg_17_1)
	end
	if B and B.tryTriggerMayCatCo20600OnAllyBattleDestroy then
		B.tryTriggerMayCatCo20600OnAllyBattleDestroy(arg_17_1)
	end
	if B and B.tryTriggerSangenFuro20462 then
		B.tryTriggerSangenFuro20462(arg_17_1)
	end
	if B and B.refreshDonThien20534Auras then
		B.refreshDonThien20534Auras(arg_17_0)
	end
	if arg_17_1._sourceStatus == BattleData.CardStatus.grave and B and B.isBlueArchiveCard and B.isBlueArchiveCard(arg_17_1) and B.refreshBlueArchiveBoardAuras then
		B.refreshBlueArchiveBoardAuras(arg_17_0)
	end
	if B and B.isMalissCard and B.isMalissCard(arg_17_1) and B.refreshUnderground21212BoardStats then
		if B.hasActiveUnderground21212 and B.hasActiveUnderground21212(arg_17_0) then
			B.refreshUnderground21212BoardStats(arg_17_0)
		end
		if arg_17_0._opponent and B.hasActiveUnderground21212 and B.hasActiveUnderground21212(arg_17_0._opponent) then
			B.refreshUnderground21212BoardStats(arg_17_0._opponent)
		end
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_17_0, arg_17_1)
	end
end

function var_0_0.addCardToCover(arg_18_0, arg_18_1)
	arg_18_1._status = BattleData.CardStatus.cover

	if arg_18_1:hasSkills({
		8047,
		8052
	}) then
		arg_18_1._trapTarget = arg_18_1._saved._trapTarget
	end

	local var_18_0 = arg_18_1._saved._pos and arg_18_1._saved._pos > 0 and arg_18_1._saved._pos or arg_18_0:getEmptyGroundPos()

	arg_18_1._pos = var_18_0
	arg_18_1._saved._pos = nil

	if arg_18_1._saved._addSkills ~= nil then
		for iter_18_0 = 1, #arg_18_1._saved._addSkills do
			arg_18_1:addSkill(arg_18_1._saved._addSkills[iter_18_0], 1, BattleData.SkillProvider.given)
		end

		arg_18_1._saved._addSkills = nil
	end

	arg_18_1._emblem20427Triggered = nil
	arg_18_1._rauDiep20581Countered = nil
	arg_18_1._bangTuyet30612Resolved = nil
	arg_18_1._quyTac30633ExpireSum = nil
	arg_18_1._quyTac30633SelfBanishing = nil
	arg_18_1._pendingLeaveByOppo30633 = nil
	arg_18_1._pendingLeaveByOppoOwner30633 = nil
	arg_18_1._quyTac30633Resolved20889 = nil
	arg_18_1._pendingQuyTacSweep30633 = nil
	arg_18_1._lynguyen20527Countered = nil
	arg_18_1._vl20537Countered = nil
	arg_18_1._vl20537CounterTarget = nil
	arg_18_1._lynguyenCountedThisActivation = nil
	arg_18_0._coverCards[var_18_0] = arg_18_1
	if B and B.refreshLyNguyen20528Auras then
		B.refreshLyNguyen20528Auras(arg_18_0)
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_18_0, arg_18_1)
	end
end

function var_0_0.addCardToShow(arg_19_0, arg_19_1)
	local var_19_0

	if arg_19_1._saved._pos and arg_19_1._saved._pos > 0 then
		var_19_0 = arg_19_1._saved._pos
	elseif arg_19_1._sourceStatus == BattleData.CardStatus.cover then
		var_19_0 = arg_19_1._pos
	else
		var_19_0 = arg_19_0:getEmptyGroundPos()
	end

	if var_19_0 ~= nil then
		arg_19_1._status = BattleData.CardStatus.show
		arg_19_1._pos = var_19_0
		arg_19_1._saved._pos = nil
		arg_19_0._showCards[var_19_0] = arg_19_1
		arg_19_1._onBoardRound = arg_19_0._round

		if arg_19_1:hasSkillFast(4151) then
			arg_19_1._round4151 = arg_19_1._owner._round + Data._skillInfo[4151]._val[1] - 1
		end
		if B and B.isQuyTac30633Card and B.isQuyTac30633Card(arg_19_1) then
			arg_19_1._quyTac30633SelfBanishing = nil
			arg_19_1._pendingLeaveByOppo30633 = nil
			arg_19_1._pendingLeaveByOppoOwner30633 = nil
			arg_19_1._quyTac30633Resolved20889 = nil
			arg_19_1._pendingQuyTacSweep30633 = nil
			if B.onQuyTac30633EnterShow then
				B.onQuyTac30633EnterShow(arg_19_0, arg_19_1)
			end
		end

		if arg_19_1._saved._addSkills ~= nil then
			for iter_19_0 = 1, #arg_19_1._saved._addSkills do
				arg_19_1:addSkill(arg_19_1._saved._addSkills[iter_19_0], 1, BattleData.SkillProvider.given)
			end

			arg_19_1._saved._addSkills = nil
		end

		if arg_19_1._saved._bind ~= nil then
			arg_19_1:addBind(arg_19_1._saved._bind)

			arg_19_1._saved._bind = nil
		end

		if arg_19_1._type == Data.CardType.magic then
			arg_19_1._magicTarget = arg_19_1._saved._magicTarget
		end

		if arg_19_1._infoId == 30597 or arg_19_1:hasSkillFast(14813) then
			arg_19_0:account()
			if arg_19_0._opponent then arg_19_0._opponent:account() end
		end
		arg_19_1._emblem20427Triggered = nil
		arg_19_1._lynguyen20527Countered = nil
		arg_19_1._vl20537Countered = nil
		arg_19_1._vl20537CounterTarget = nil
		if B and B.isMaiHoa30615Card and B.isMaiHoa30615Card(arg_19_1) and B.refreshMaiHoaBoardAuras then
			B.refreshMaiHoaBoardAuras(arg_19_0)
		end
		if B and B.refreshLyNguyen20528Auras then
			B.refreshLyNguyen20528Auras(arg_19_0)
		end
		if arg_19_1._infoId == 21173 or (arg_19_1.isInfoId and arg_19_1:isInfoId(21173)) or (arg_19_1.hasSkillFast and arg_19_1:hasSkillFast(20214)) then
			if B then B._lastAccount = nil end
			for _, bc in ipairs(arg_19_0:getBoardCards()) do bc._needAccount = true end
			arg_19_0:account()
		elseif arg_19_1._infoId == 30611 or (arg_19_1.isInfoId and arg_19_1:isInfoId(30611)) or (arg_19_1.hasSkillFast and arg_19_1:hasSkillFast(20428)) then
			if B and B.refreshFairyTailBoardAuras then
				B.refreshFairyTailBoardAuras(arg_19_0)
			end
		elseif arg_19_1._infoId == 21193 or (arg_19_1.isInfoId and arg_19_1:isInfoId(21193)) or (arg_19_1.hasSkillFast and arg_19_1:hasSkillFast(20446)) then
			if B and B.onDaiHoi21193ApplyBoardEffects then
				B.onDaiHoi21193ApplyBoardEffects(arg_19_0, nil, false)
			elseif B and B.refreshFairyTailBoardAuras then
				B.refreshFairyTailBoardAuras(arg_19_0)
			end
		end
		if B and B.isMineshaft21200Card and B.isMineshaft21200Card(arg_19_1) and B.refreshMinecraftBoardAuras then
			B.refreshMinecraftBoardAuras(arg_19_0)
		end
		if B and B.onPaleoCardZoneChanged then
			B.onPaleoCardZoneChanged(arg_19_0, arg_19_1)
		end
	else
		arg_19_1._destStatus = BattleData.CardStatus.grave

		arg_19_0:addCardToGrave(arg_19_1)
	end
end

function var_0_0.addCardToField(arg_20_0, arg_20_1)
	arg_20_1._status = BattleData.CardStatus.field
	arg_20_1._onBoardRound = arg_20_0._round
	arg_20_0._fieldCard = arg_20_1
	if arg_20_1._infoId == 21180 or (arg_20_1.hasSkillFast and arg_20_1:hasSkillFast(20261))
		or arg_20_1._infoId == 21173 or (arg_20_1.isInfoId and arg_20_1:isInfoId(21173)) or (arg_20_1.hasSkillFast and arg_20_1:hasSkillFast(20214)) then
		if B then B._lastAccount = nil end
		for _, bc in ipairs(arg_20_0:getBoardCards()) do bc._needAccount = true end
		arg_20_0:account()
	elseif arg_20_1._infoId == 21188 or (arg_20_1.isInfoId and arg_20_1:isInfoId(21188)) or (arg_20_1.hasSkillFast and arg_20_1:hasSkillFast(20413)) then
		if B and B.refreshFairyTailBoardAuras then
			B.refreshFairyTailBoardAuras(arg_20_0)
		end
	elseif B and B.isSangenSummoningCard and B.isSangenSummoningCard(arg_20_1) then
		if B.refreshSangenBoardAuras then
			B.refreshSangenBoardAuras(arg_20_0)
		end
	elseif B and B.isTheEnd21199Card and B.isTheEnd21199Card(arg_20_1) then
		if B.refreshMinecraftBoardAuras then
			B.refreshMinecraftBoardAuras(arg_20_0)
		end
	elseif B and B.isSanVuon21202Card and B.isSanVuon21202Card(arg_20_1) then
		if not arg_20_1._negatedByNamCham20616 and B.onSanVuon21202EnterField then
			B.onSanVuon21202EnterField(arg_20_0, arg_20_1)
		end
		if B.refreshPvzBoardAuras then
			B.refreshPvzBoardAuras(arg_20_0)
		end
	elseif B and B.isBinNguyen21204Card and B.isBinNguyen21204Card(arg_20_1) then
		if B.refreshLiqiBoardAuras then
			B.refreshLiqiBoardAuras(arg_20_0)
		end
	elseif arg_20_1._infoId == 21212 or (arg_20_1.isInfoId and arg_20_1:isInfoId(21212)) or (arg_20_1.hasSkillFast and arg_20_1:hasSkillFast(20745)) then
		if B and B.refreshUnderground21212BoardStats then
			B.refreshUnderground21212BoardStats(arg_20_0)
		end
	end
	if B and B.onPaleoCardZoneChanged then
		B.onPaleoCardZoneChanged(arg_20_0, arg_20_1)
	end
end
