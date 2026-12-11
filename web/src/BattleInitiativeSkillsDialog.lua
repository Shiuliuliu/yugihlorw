local var_0_0 = class("BattleInitiativeSkillsDialog", BasePanel)

var_0_0.LEFT_MARGIN = 36
var_0_0.RIGHT_MARGIN = 36
var_0_0.ACTION_DURATION = 0.3
var_0_0.ITEM_SIZE = cc.size(100, 120)

function var_0_0.create(...)
	local var_1_0 = var_0_0.new(lc.EXTEND_WIDGET)

	var_1_0:setContentSize(ClientView.SCR_W, ClientView.SCR_H)
	var_1_0:setTouchEnabled(true)
	var_1_0:init(...)

	return var_1_0
end

function var_0_0.init(arg_2_0, arg_2_1, arg_2_2, arg_2_3)
	var_0_0.super.init(arg_2_0, false)

	arg_2_0._itemTouchHandles = {}
	arg_2_0._skillInfos = arg_2_1
	arg_2_0._row = math.ceil(#arg_2_1 / arg_2_3)
	arg_2_0._col = arg_2_3

	local var_2_0 = ClientView.createFrameBox(cc.size(900, 350))

	lc.addChildToPos(arg_2_0, var_2_0, cc.p(lc.cw(arg_2_0), 140))

	arg_2_0._form = var_2_0
	local titleBg = lc.createSprite({
		_name = "img_form_title_bg_1",
		_crect = ClientView.CRECT_FORM_TITLE_BG1_CRECT,
		_size = cc.size(560, ClientView.CRECT_FORM_TITLE_BG1_CRECT.height)
	})

	lc.addChildToPos(arg_2_0._form, titleBg, cc.p(lc.w(arg_2_0._form) / 2, lc.h(arg_2_0._form) - lc.h(titleBg) / 2 + 10), 10)

	arg_2_0._titleArea = titleBg

	local var_2_1 = lc.createSprite({
		_name = "img_form_title_light_1",
		_crect = ClientView.CRECT_FORM_TITLE_LIGHT1_CRECT,
		_size = cc.size(200, ClientView.CRECT_FORM_TITLE_LIGHT1_CRECT.height)
	})

	lc.addChildToPos(titleBg, var_2_1, cc.p(lc.w(titleBg) / 2, lc.h(titleBg) / 2 + 4))

	local var_2_2
	local var_2_3 = cc.Label:createWithTTF(arg_2_2, ClientView.TTF_FONT, ClientView.FontSize.M1)

	var_2_3:setColor(ClientView.COLOR_TEXT_TITLE)
	var_2_3:setPosition(lc.w(titleBg) / 2, lc.h(titleBg) / 2 + 4)
	titleBg:addChild(var_2_3)

	arg_2_0._titleLabel = var_2_3

	arg_2_0:initCardList()
	arg_2_0:updateView()
end

function var_0_0.registerItemTouchHandles(arg_3_0, arg_3_1, arg_3_2, arg_3_3, arg_3_4)
	arg_3_0._itemTouchHandles._beginHandle = arg_3_1
	arg_3_0._itemTouchHandles._moveHandle = arg_3_2
	arg_3_0._itemTouchHandles._endHandle = arg_3_3
	arg_3_0._itemTouchHandles._longHandle = arg_3_4
end

-- the dialog on screen, if any
local var_0_1

function var_0_0.show(arg_4_0)
	if var_0_1 and var_0_1 ~= arg_4_0 and not tolua.isnull(var_0_1) and var_0_1:getParent() then
		var_0_1:removeFromParent()
	end

	var_0_1 = arg_4_0

	lc.addChildToCenter(lc._runningScene, arg_4_0, BattleScene.ZOrder.form)
	lc.offset(arg_4_0._form, 0, -350)
	arg_4_0._form:runAction(lc.sequence(lc.ease(lc.moveBy(lc.absTime(var_0_0.ACTION_DURATION), cc.p(0, 350)), "BackO")))
end

function var_0_0.hide(arg_5_0)
	arg_5_0._isHiding = true

	arg_5_0._form:runAction(lc.sequence(lc.moveBy(lc.absTime(var_0_0.ACTION_DURATION), cc.p(0, -350)), function()
		arg_5_0:removeFromParent()
	end))
end

function var_0_0.confirm(arg_7_0)
	if arg_7_0._confirmFunction then
		arg_7_0._confirmFunction(arg_7_0)
	end

	arg_7_0:hide()
end

function var_0_0.initCardList(arg_8_0)
	arg_8_0._allCards = {}

	local var_8_0 = lc.List.createV(cc.size(lc.w(arg_8_0._form) - ClientView.FRAME_INNER_LEFT - ClientView.FRAME_INNER_RIGHT, 300))

	var_8_0:setAnchorPoint(cc.p(0.5, 0.5))
	lc.addChildToPos(arg_8_0._form, var_8_0, cc.p(lc.cw(arg_8_0._form), lc.bottom(arg_8_0._titleArea) - lc.ch(var_8_0) + 20))

	arg_8_0._list = var_8_0

	local var_8_1 = lc.arrayToTable(arg_8_0._skillInfos, arg_8_0._col)

	for iter_8_0 = 1, #var_8_1 do
		local var_8_2 = var_8_1[iter_8_0]
		local var_8_3 = arg_8_0:createItem(var_8_2)

		var_8_0:pushBackCustomItem(var_8_3)
	end
end

function var_0_0.createItem(arg_9_0, arg_9_1, arg_9_2)
	local var_9_0 = ccui.Widget:create()

	var_9_0:setContentSize(cc.size(lc.w(arg_9_0._list), var_0_0.ITEM_SIZE.height))

	local var_9_1 = lc.w(var_9_0) / arg_9_0._col

	for iter_9_0, iter_9_1 in ipairs(arg_9_1) do
		local var_9_2 = iter_9_1._owner
		local var_9_3 = IconWidget.create(var_9_2, IconWidget.DisplayFlag.NAME)

		var_9_3._skill = iter_9_1

		var_9_3._name:setColor(ClientView.COLOR_TEXT_WHITE)

		var_9_3._nameColor = ClientView.COLOR_TEXT_WHITE

		var_9_3:registerTouchHandles(arg_9_0._itemTouchHandles)
		lc.addChildToPos(var_9_0, var_9_3, cc.p(var_9_1 * (iter_9_0 - 0.5), lc.ch(var_9_0)))

		local badgeY = math.max(lc.h(var_9_3._frame), 104) - 2
		if var_9_2._status == BattleData.CardStatus.grave then
			local var_9_4 = lc.createSprite("initiative_grave")

			lc.addChildToPos(var_9_3, var_9_4, cc.p(14, badgeY))
		elseif var_9_2._status == BattleData.CardStatus.rare then
			local var_9_5 = lc.createSprite("initiative_rare")

			lc.addChildToPos(var_9_3, var_9_5, cc.p(14, badgeY))
		elseif var_9_2._status == BattleData.CardStatus.hand then
			local var_9_6 = lc.createSprite("initiative_rare")

			lc.addChildToPos(var_9_3, var_9_6, cc.p(14, badgeY))
		elseif var_9_2._status == BattleData.CardStatus.leave then
			local var_9_7 = lc.createSprite("initiative_grave")

			lc.addChildToPos(var_9_3, var_9_7, cc.p(14, badgeY))
		end

		local dbSkillNames = {
		[20117] = "Rào Chắn Không Gian",
		[20118] = "Xung Lực Thống Trị",
		[20119] = "Tia Lửa Thống Trị",
		[20120] = "Nghiện Bẫy",
			[20075] = "Triệu Hồi Bản Thể",
			[20076] = "Ý Chí Saiyan - SSJ 3",
			[20077] = "Thần Tốc Liên Trảm",
			[20078] = "Áp Lực Hoang Dã",
			[20079] = "Thần Cảnh Tuyệt Đối",
			[20080] = "Tìm Kiếm Thần Khí",
			[20081] = "Hồi Sinh Chiến Binh",
			[20082] = "Xóa Sổ Bộ Bài Phụ",
			[20083] = "Sóng Thần Lam Sắc",
			[20084] = "Hủy Diệt Toàn Diện",
			[20085] = "Phong Khóa Vực",
			[20086] = "Điều Ước Trái Đất",
			[20087] = "Điều Ước Porunga",
			[20088] = "Dende Xuất Hiện",
			[20089] = "Trị Liệu Thần Kỳ",
			[20090] = "Dò Tìm Ngọc Rồng",
			[20091] = "Bói Toán Dẫn Lối",
			[20092] = "Âm Hồn Triệu Tập",
			[20093] = "Biến Hóa Viện Trợ",
			[20094] = "Bảo Hộ Tiên Đậu",
			[20095] = "Hồi Phục Sinh Lực",
			[20096] = "Hoàng Tử Thần Binh",
			[20097] = "Kiêu Hãnh Saiyan",
			[20098] = "Final Explosion",
			[20099] = "Bản Lĩnh Bất Khuất",
			[20100] = "Bụi Phấn Phân Giải - Stardust Breaker",
			[20101] = "Kiếm Khí Hợp Thể - Final Kamehameha",
			[20102] = "Vũ Điệu Hợp Thể",
			[20104] = "Hợp Thể Potara",
			[20105] = "Công Lý Đen Tối",
			[20106] = "Cuồng Nộ Saiyan",
			[20107] = "Hủy Diệt Bộc Phát",
			[20108] = "Đại Đình Chiến Thần Cấp",
			[20109] = "Nguyện Ước Tối Cao",
			[20110] = "Chiến Binh Công Lý Xuất Trận",
			[20111] = "Triệu Tập Đồng Đội",
			[20112] = "Dò Tìm Ngọc Rồng",
			[20113] = "Nghiên Cứu Di Vật",
			[20114] = "Vận Khí Tụ Lực",
			[20115] = "Tái Sinh Tái Chiến",
			[20116] = "Định Hình Phương Hướng",
			[20121] = "Shin đi bơi",
			[20122] = "Nạp đạn",
			[20131] = "Ăn vạ - Kéo viện binh",
			[20135] = "Báo Thức Mê Cung",
			[20136] = "Đồng Hồ Hồi Quy",
			[20137] = "Lò Sưởi Mê Cung",
			[20138] = "Thiêu Rụi Chiến Lợi",
			[20139] = "Tro Tàn Trỗi Dậy",
			[20140] = "Đèn Chùm Mê Cung",
			[20141] = "Ánh Nến Phản Phép",
			[20142] = "Thắp Lại Ánh Đèn",
			[20143] = "Hầu Gái Dẫn Lối",
			[20144] = "Tiếp Đón Mê Cung",
			[20145] = "Triệu Tập Hầu Gái",
			[20146] = "Bẫy Ngầm Hiện Thân",
			[20147] = "Triệu Tập Arianna",
			[20241] = "Triệu Tập Cây Cối",
			[20242] = "Hồi Sinh Cây Cối",
			[20247] = "Liên Xạ Hai Phát",

			[20148] = "Thu Hồi Mê Cung",
			[20149] = "Kỵ Sĩ Hộ Vệ",
			[20150] = "Khiên Chắn Mê Cung",
			[20151] = "Chiến Ý Mê Cung",
			[20152] = "Song Kiếm Liên Trảm",
			[20153] = "Uy Áp Kỵ Sĩ",
			[20154] = "Thệ Ước Trung Thành",
			[20155] = "Quản Gia Tiếp Đón",
			[20156] = "Chuẩn Bị Cạm Bẫy",
			[20157] = "Quản Gia Tái Xuất",
			[20158] = "Thu Thập Mộ Phần",
			[20159] = "Giáp Quỷ Bất Hoại",
			[20160] = "Tượng Đá Canh Gác",
			[20161] = "Tấm Khiên Mê Cung",
			[20162] = "Uy Lực Bẫy Ngầm",
			[20163] = "Ác Quỷ Phục Kích",
			[20164] = "Truy Tìm Bẫy Mê Cung",
			[20165] = "Hộ Mệnh Vực Thẳm",
			[20166] = "Quý Cô Giá Lâm",
			[20167] = "Quyền Uy Lâu Đài Bạc",
			[20168] = "Hộ Giáp Bạch Ngân",
			[20169] = "Bảo Hộ Cạm Bẫy",
			[20170] = "Phán Quyết Bạch Ngân",
			[20171] = "Thiết Lập Mê Cung",
			[20172] = "Hoàng Tộc Tăng Trí",
			[20173] = "Phong Ấn Ngoại Điện",
			[20174] = "Trừng Phạt Kẻ Xâm Nhập",
			[20175] = "Di Sản Bạch Ngân",
			[20176] = "Nữ Hoàng Lâm Triều",
			[20177] = "Sức Mạnh Lâu Đài Bạc",
			[20178] = "Hộ Vệ Bạch Ngân",
			[20179] = "Kết Giới Bẫy Bạc",
			[20180] = "Bắt Giữ Kẻ Xâm Nhập",
			[20181] = "Bẻ Gãy Kế Hoạch",
			[20182] = "Khôi Phục Cạm Bẫy",
			[20183] = "Tái Sinh Không Gian",
			[20184] = "Triệu Gọi Binh Đoàn",
			[20185] = "Công Chúa Xuất Chinh",
			[20186] = "Hoàng Quyền Tuyệt Đối",
			[20187] = "Bất Khả Xâm Phạm",
			[20188] = "Tam Trọng Kết Giới",
			[20189] = "Kho Báu Hoàng Gia",
			[20190] = "Điều Động Hoàng Gia",
			[20191] = "Tiêu Diệt Dị Giới",
			[20193] = "Hồi Sinh Công Chúa",
			[20219] = "Thứ Nguyên Chúc Phúc",
			[20220] = "Thần Điện Không Gian",
			[20221] = "Kết Giới Thứ Nguyên",
			[20222] = "Chiến Tuyến Thứ Nguyên",
			[20223] = "Tiếp Tế Thứ Nguyên",
			[20224] = "Chiến Lực Liqi",
			[20225] = "Triệu Tập Liqi",
			[20230] = "Thứ Nguyên Giáng Lâm",
			[20231] = "Long Kiếm Liên Trảm",
			[20232] = "Thần Tiễn Triệu Tập",
			[20233] = "Tiếp Tế Tinh Linh",
			[20234] = "Bản Năng Sinh Tồn",
			[20235] = "Khúc Ca Cứu Rỗi",
			[20236] = "Khúc Ca Định Mệnh",
			[20237] = "Luân Hồi Chuyển Thế",
			[20238] = "Hồi Sinh Định Mệnh",
			[20239] = "Phong Tỏa Không Gian",
			[20240] = "Ký Ức Thời Gian",
			[20241] = "Triệu Tập Cây Cối",
			[20242] = "Hồi Sinh Cây Cối",
			[20243] = "Hạt Đậu Năng Lượng",
			[20244] = "Nắng Ấm Tiếp Tế",
			[20245] = "Củ Cải Bảo Vệ",
			[20247] = "Liên Xạ Hai Phát",
			[20250] = "Thứ Nguyên Triệu Hồi",
			[20251] = "Bảo Hộ Thứ Nguyên",
			[20252] = "Thanh Tẩy Ma Pháp",
			[20253] = "Vệ Thần Giáng Thế",
			[20254] = "Chiết Rót Cổ Vật",
			[20255] = "Hoàn Nguyên Cổ Vật",
			[20256] = "Bướm Độc Giáng Lâm",
			[20257] = "Hồ Điệp Độc Kích",
			[20258] = "Trùng Hô Hấp Tiếp Tế",
			[20259] = "Thú Hô Hấp Truy Tìm",
			[20260] = "Hiệu Triệu Sát Quỷ Đội",
			[20262] = "Hơi Thở Của Lửa",
			[20263] = "Diệt Quỷ Trảm",
			[20264] = "Ngủ Say Vào Thế Thủ",
			[20265] = "Hộ Thân Lôi Tĩnh",
			[20266] = "Phích Lịch Nhất Thiểm",
			[20267] = "Đồng Đội Yểm Trợ",
			[20268] = "Hơi Thở Tập Trung Toàn Phần",
			[20269] = "Quạ Truyền Tin",
			[20270] = "Hồi Tưởng Chiến Tuyến",
			[20271] = "Huyết Quỷ Thuật Hiện Hình",
			[20272] = "Hồi Sinh Quá Tải",
			[20274] = "Thủy Trụ Chi Viện",
			[20278] = "Âm Hô Hấp: Minh Huyền Tấu",
			[20281] = "Ngọn Lửa Bất Diệt",
			[20282] = "Hà Trụ Hiện Thân",
			[20284] = "Luyến Trụ Chi Viện",
			[20286] = "Luyến Hô Hấp: Miêu Luyến Shigure",
			[20288] = "Xà Hô Hấp: Uỷ Khúc Thanh Xà",
			[20289] = "Xà Độc Kết Liễu",
			[20290] = "Phong Trụ Cuồng Bạo",
			[20291] = "Nham Hô Hấp: Nham Trụ Phán Quyết",
			[20294] = "Hành Quân Bình Minh",
			[20295] = "Vũ Điệu Phong Điểu",
			[20296] = "Nữ Hoàng Harpie Giáng Lâm",
			[20297] = "Cơn Lốc Triệu Tập",
			[20298] = "Bầy Chim Săn Mồi",
			[20299] = "Cuồng Phong Quét Sạch",
			[20300] = "Đôi Cánh Thế Thân",
			[20301] = "Phượng Hoàng Tái Tập Hợp",
			[20302] = "La Sát Chiến Ý",
			[20303] = "Bất Tử Tái Sinh",
			[20304] = "Hàn Băng Bạch Liên",
			[20305] = "Vụ Băng Khép Kín",
			[20306] = "Hàn Liên Phân Thân",
			[20307] = "Nguyệt Hô - Bộc Phát",
			[20310] = "Huyết Quỷ Truyền Đạo",
			[20311] = "Hấp Thụ Huyết Nhục",
			[20313] = "Bất Tử Huyết Nguyên",
			[20317] = "Tiếp Tế Quân Lương",
			[20319] = "Thực Thể Hấp Thụ",
			[20321] = "Chi Viện Băng Mũ Rơm",
			[20322] = "Rumble Ball Cuồng Nộ",
			[20325] = "Nắm Đấm Khổng Lồ",
			[20328] = "Thăng Cấp Chiến Đấu",
			[20331] = "Hỏa Quyền Đột Kích",
			[20332] = "Hỏa Đế Phá Hủy",
			[20333] = "Kế Thừa Hỏa Chí",
			[20335] = "Ý Chí Không Tắt",
			[20338] = "Lôi Minh Bát Quái",
			[20339] = "Thức Tỉnh Bán Long",
			[20341] = "Hàng Ma Tam Thế",
			[20342] = "Hóa Thân Thanh Long",
			[20344] = "Hỏa Long Đại Cự",
			[20347] = "Chén Rượu Kết Giao",
			[20349] = "Bá Vương Khí Thức Tỉnh",
			[20352] = "Quán Rượu Đông Khách",
			[20353] = "Chén Rượu Dẫn Đường",
			[20355] = "Kế Tiếp Chương Mới",
			[20356] = "Sợi Giấy Sinh Mệnh",
			[20357] = "Vivre Dẫn Lối",
			[20359] = "Hắc Cước Xuất Kích",
			[20360] = "Thực Đơn Hậu Phương",
			[20361] = "Tam Kiếm Xuất Trận",
			[20362] = "Nhất Kiếm Dẫn Đường",
			[20363] = "A Tu La - Cửu Kiếm",
			[20364] = "Biến Hình SSJ 1",
			[20365] = "Biến Hình SSJ 2",
			[20366] = "Biến Hình SSJ 3",
			[20367] = "Biến Hình SSJ Blue",
			[20368] = "Bùng Nổ Lam Khí",
			[20370] = "Điều Hướng Hải Trình",
			[20371] = "Bản Đồ Kho Báu",
			[20372] = "Phẫu Thuật Không Gian",
			[20373] = "Triệu Hồi Phòng Tuyến",
			[20377] = "Địa Chấn Toàn Cầu",
			[20629] = "Hiệu Triệu Băng Râu Trắng",
			[20379] = "Hỏa Long Xuất Kích",
			[20383] = "Lôi Viêm Áp Chế",
			[20384] = "Băng Quỷ Xuất Kích",
			[20392] = "Kỵ Sĩ Tiến Công",
			[20393] = "Hoán Trang Chiến Giáp",
			[20394] = "Tuyển Chọn Ma Đạo Sĩ",
			[20395] = "Tinh Linh Triệu Hoán",
			[20396] = "Khế Ước Ma Đạo",
			[20397] = "Ánh Sáng Tinh Linh",
			[20398] = "Thiên Long Xuất Kích",
			[20399] = "Thiên Long Chữa Trị",
			[20402] = "Lòng Son Ma Đạo",
			[20403] = "Bái Kiến Đế Quốc",
			[20407] = "Long Lực Thức Tỉnh",
			[20409] = "Thủy Lưu Xuất Kích",
			[20412] = "Gia Đình Yêu Tinh",
			[20421] = "Hoán Đổi Tinh Linh",
			[20422] = "Triệu Hồi Tinh Giới",
			[20424] = "Khế Ước Hoàng Đạo",
			[20425] = "Chiêu Mộ Đồng Đội",
			[20426] = "Hội Tụ Sức Mạnh",
			[20429] = "Ma Đạo Hiện Thân",
			[20430] = "Chuyển Hoán Yakuma",
			[20434] = "Bạn Đồng Hành Lửa Đỏ",
			[20435] = "Cặp Cánh Tìm Bẫy",
			[20436] = "Kinh Đô Tinh Linh",
			[20438] = "Bắn Tỉa Thiên Sứ",
			[20439] = "Sợi Dây Hoàng Đạo",
			[20442] = "Thu Hồi Tinh Giới",
			[20453] = "Gầm Thét Hủy Diệt",
			[20455] = "Nghi Thức Bất Tử",
			[20458] = "Hiến Tế Long Lực",
			[20461] = "Sangen Trục Hồn",
			[20463] = "Lưu Chuyển Sangen",
			[20464] = "Khởi Động Hỏa Long",
			[20465] = "Hỏa Long Xuất Kích",
			[20466] = "Hỏa Long Tái Lâm",
			[20468] = "Chiêu Mộ Tenpai",
			[20469] = "Triệu Tập Tenpai",
			[20470] = "Uy Lực Chấn Thiên",
			[20472] = "Khai Mở Sangen",
			[20473] = "Thu Hồi Long Hồn",
			[20474] = "Liên Kích Tenpai",
			[20475] = "Luân Hồi Sangen",
			[20476] = "Hỏa Long Tập Hợp",
			[20477] = "Hiệu Triệu Hỏa Long",
			[20480] = "Tái Triệu Hỏa Long",
			[20482] = "Dẫn Lối Sangen",
			[20484] = "Hỏa Điệp Giáng Thế",
			[20485] = "Nhịp Điệu Hỏa Điệp",
			[20486] = "Hỏa Điệp Hóa Thân",
			[20487] = "Tro Tàn Áp Chế",
			[20489] = "Song Đao Hồi Sinh",
			[20490] = "Chiếm Đoạt Chiến Hồn",
			[20491] = "Song Giác Phản Kích",
			[20493] = "Chấn Động Cưỡng Bức",
			[20494] = "Thiên Hỏa Phán Quyết",
			[20495] = "Thu Hồn Tam Đao",
			[20498] = "Tam Đầu Khai Phá",
			[20499] = "Tam Liên Trảm Phá",
			[20500] = "Đoạt Xá",
			[20501] = "Tịch Diệt Chỉ",
			[20502] = "Hóa Ma Chỉ",
			[20508] = "Tát Đậu Thành Binh",
			[20509] = "Tiên Thuật - Sơn Băng",
			[20513] = "Súc Địa Hồi Thu",
			[20515] = "Hư Không Hồi Thu",
			[20518] = "Cấm Chế Nhất Trọng",
			[20524] = "Tiên Thuật - Bẫy Khởi",
			[20529] = "Tiên Thuật - Trừ Bẫy Thủ Bài",
			[20530] = "Tiên Thuật - Hoàn Nguyên Cấm Chú",
			[20531] = "Vương Lâm - Giáng Thế",
			[20532] = "Đỗ Kiến - Hy Sinh Công Kích",
			[20533] = "Độn Thiên - Triệu Hồi Tiên Nghịch",
			[20535] = "Phân Thân Giáng Thế",
			[20541] = "Hắc Ám Trục Xuất",
			[20543] = "Trứng Rồng - Khởi Sinh",
			[20544] = "Ender Dragon - Hơi Thở Hư Không",
			[20545] = "Creeper - Ẩn Mình",
			[20549] = "Sói - Săn Bắt Khô Cốt",
			[20550] = "Fox - Đánh Cắp Nhanh Nhạy",
			[20551] = "Fox - Trao Đổi Phép Thuật",
			[20552] = "Drowned - Thủy Quái Gọi Hồn",
			[20553] = "Steve miner - Đào Sâu Tìm Kho Báu",
			[20556] = "Sói Giáp - Hiến Tế Gọi Hồn",
			[20559] = "Wither - Ma Lực Vong Linh",
			[20560] = "Husk - Hiến Tế Gọi Bầy",
			[20562] = "Triệu Tập Cư Dân End",
			[20563] = "Khai Thác Hầm Mỏ",
			[20565] = "Tiếng Vang Hầm Mỏ",
			[20566] = "Song Bạo Hủy Diệt",
			[20569] = "Triệu Hồi Phòng Ngự",
			[20570] = "Nảy Mầm Đấu Trường",
			[20571] = "Bắn Đậu Phá Hủy",
			[20576] = "Mặt Trời Song Sinh",
			[20577] = "Vươn Mình Đón Nắng",
			[20578] = "Pháo Dưa Hấu",
			[20579] = "Nạp Năng Lượng Mặt Trời",
			[20587] = "Tự Bạo Nấm Đen",
			[20589] = "Tái Sinh Mầm Non",
			[20590] = "Nhảy Ra Bùng Cháy",
			[20598] = "Chiêu Mộ Thực Vật",
			[20599] = "Kho Trang Bị Khu Vườn",
			[20606] = "Thu Hoạch Dưa Hấu",
			[20611] = "Đóng Băng Hiệu Quả",
			[20612] = "Sân Trượt Băng Giá",
			[20614] = "Nuốt Chửng Toàn Phần",
			[20615] = "Phục Kích Từ Lòng Đất",
			[20619] = "Thu Hoạch Phép Thuật",
			[20620] = "Tìm Kiếm Phép Hắc Ám",
			[20622] = "Xuất Kích Độc Lập",
			[20625] = "Biến Hóa Thực Vật",
			[20626] = "Bùa Mê Điều Khiển",
			[20627] = "Triệu Hồi Phép Thuật",
			[20628] = "Điều Chỉnh Cấp Sao",
			[20630] = "Hồn Quỷ Thức Tỉnh - Chiêu Hồn",
			[20631] = "Ma Lực Cộng Hưởng",
			[20632] = "Tro Tàn Hồi Sinh",
			[20635] = "Chuyển Hóa Ma Lực",
			[20636] = "Thao Túng Ý Chí - Macro",
			[20637] = "Thu Hồi Quỷ Thư",
			[20639] = "Long Thôn Diệt Thế",
			[20640] = "Đón Tàu Xuất Phát",
			[20658] = "Kĩ Năng Mộ - Shin Chọn Sai",
			[20660] = "Nghiền Bộ Bài (8 Ball)",
			[20661] = "Tìm Kiếm Đồng Danh (8 Ball)",
			[20668] = "Đồng Đội Gọi Tên",
			[20669] = "Thứ Nguyên Giáng Lâm",
			[20670] = "Giai Điệu Giao Hưởng",
			[20671] = "Ánh Sáng Tinh Linh",
			[20672] = "Phát Bắn Phục Kích",
			[20673] = "Hoa Rơi Mộ Phần",
			[20674] = "Dư Âm Tàn Hoa",
			[20675] = "Ánh Sáng Thánh Điện",
			[20092] = "Âm Hồn Triệu Tập",
			[20195] = "Truy Tìm Phép Bẫy",
			[20198] = "Triệu Tập Thủ Hộ",
			[20199] = "Bố Trí Mê Cung",
			[20204] = "Hồi Quy Cạm Bẫy",
			[20207] = "Đẩy Lùi Xâm Phạm",
			[20208] = "Thu Hồi Tàn Tích",
			[20211] = "Tìm Kiếm Thuộc Hạ",
			[20212] = "Xáo Trộn Mộ Phần",
			[20215] = "Hiệu Triệu Cạm Bẫy",
			[20216] = "Tiêu Diệt Xâm Lược",
			[20217] = "Thu Hồi Phép Bẫy",
			[20218] = "Thao Túng Linh Hồn",
			[20778] = "Hỏa Long Tầm Phép",
			[20779] = "Cực Cảnh",
			[20780] = "Tiên Nghịch Tầm Phép",
			[20783] = "Tiên Nghịch Tầm Tông",
			[20784] = "Sinh Tử Chi Khí",
			[20785] = "Mộng Ảo Gia Trì",
			[20788] = "Tiên Kiếm Dẫn Lộ",
			[20791] = "Đại Cổ sinh Canadia - Tìm Bẫy",
			[20792] = "Đại Cổ sinh Canadia - Hồi Sinh Hóa Thạch",
			[20795] = "Đại Cổ sinh Dinomischus - Tìm Bẫy",
			[20796] = "Đại Cổ sinh Dinomischus - Hồi Sinh Hóa Thạch",
			[20799] = "Đại Cổ sinh Olenoides - Tìm Bẫy",
			[20800] = "Đại Cổ sinh Olenoides - Hồi Sinh Hóa Thạch",
			[20803] = "Đại Cổ sinh Marrella - Tìm Bẫy",
			[20804] = "Đại Cổ sinh Marrella - Hồi Sinh Hóa Thạch",
			[20807] = "Đại Cổ sinh Leanchoilia - Tìm Bẫy",
			[20808] = "Đại Cổ sinh Leanchoilia - Hồi Sinh Hóa Thạch",
			[20811] = "Đại Cổ sinh Hallucigenia - Tìm Bẫy",
			[20812] = "Đại Cổ sinh Hallucigenia - Hồi Sinh Hóa Thạch",
			[20813] = "Đại Cổ sinh Opabinia - Tìm Bẫy",
			[20815] = "Đại Cổ sinh Anomalocaris - Xem Đỉnh Bộ Bài",
			[20816] = "Đại Cổ sinh Anomalocaris - Phá Hủy Xyz",
			[20818] = "Đại Cổ sinh Cambroraster - Phá Hủy & Tìm Bẫy",
			[20821] = "Đại Cổ sinh Cambroraster - Cổ Sinh Thuần Túy",
			[20822] = "Đại Cổ sinh Pikaia - Trao Đổi Hóa Thạch",
			[20823] = "Đại Cổ sinh Pikaia - Tìm Bẫy",
			[20824] = "Đại Cổ sinh Pikaia - Hồi Sinh Hóa Thạch",
			[20826] = "Đại Cổ sinh Eldonia - Gia Cường Hóa Thạch",
			[20827] = "Đại Cổ sinh Eldonia - Tìm Bẫy",
			[20828] = "Đại Cổ sinh Eldonia - Hồi Sinh Hóa Thạch",
			[20831] = "Đại Cổ sinh Ichthyostega - Áp Chế Cổ Sinh",
			[20832] = "Đại Cổ sinh Ichthyostega - Chôn Vùi Hóa Thạch",
			[20833] = "Đại Cổ sinh Ichthyostega - Phán Quyết Hóa Thạch",
			[20835] = "Hệ sinh thái Đại Cổ sinh - Tuần Hoàn Hóa Thạch",
			[20836] = "Hệ sinh thái Đại Cổ sinh - Tiến Hóa Nguyên Thủy",
			[20837] = "Hệ sinh thái Đại Cổ sinh - Tái Tạo Kỉ Nguyên",
			[20838] = "Đại Cổ sinh Dunkleosteus - Hiến Tế Hóa Thạch",
			[20840] = "Đại Cổ sinh Dunkleosteus - Cắn Xé Tuyệt Diệt",
			[20841] = "Đại Cổ sinh Dunkleosteus - Tái Sinh Tầng Địa Chất",
			[20848] = "Lão điếc - Hiện Thân",
			[20849] = "Lão điếc - Tàng Bảo Thuật",
			[20850] = "Lão điếc - Thiên Thủ Sao Ảnh",
			[20851] = "Lão điếc - Huyễn Ảnh Hóa Thân",
			[20854] = "Tô Mặc Già - Nhất Kiếm Phá Trận",
			[20858] = "Tân Nương - Đồng Tâm Kết Bái",
			[20859] = "Tân Nương - Tiên Pháp Dẫn Linh",
			[20860] = "Tân Nương - Đạo Lữ Triệu Lâm",
			[20862] = "Thanh Sương - Hộ Đạo Tiên Thuật",
			[20865] = "Chuyển Thế - Hồng Điệp Tăng Uy",
			[20866] = "Chuyển Thế - Điệp Mộng Tầm Tung",
			[20867] = "Chuyển Thế - Luân Hồi Tái Hiện",
			[20868] = "Diêu Tích - Tái Hiện Huyết Thệ",
			[20869] = "Diêu Tích - Tuyết Vực Tầm Tung",
			[20874] = "Tán Ma - Diệt Sát Thiên Tru",
			[20877] = "Tán Ma - Nghịch Thiên Tái Lâm",
			[20879] = "Tiên thuật thượng phẩm - Hô phong + hoán vũ",
			[20880] = "Tát đậu thành binh",
			[20881] = "Tiên thuật thượng phẩm - Sơn Băng + địa liệt",
			[20883] = "Thiên Vận Tử - Thánh Vận Hộ Thể",
			[20884] = "Thiên Vận Tử - Nghịch Chuyển Càn Khôn",
			[20885] = "Thiên Vận Tử - Thôn Phệ Thiên Đạo",
			[20891] = "TrickStar-Rhyder - Giáng Lâm Sân Khấu",
			[20892] = "TrickStar-Rhyder - Tiếng Hát Triệu Tập",
			[20893] = "TrickStar-Rhyder - Hợp Âm Trục Xuất",
			[20894] = "Hỗ Trợ TrickStar",
			[20898] = "TrickStar-Phuong Amecica Cheese - Đảo Lộn Vận Mệnh",
			[20904] = "TrickStar-chây chín bẩy - Hiến Tế Ngôi Sao",
			[20906] = "TrickStar-Rô Sè - Hoàn Sinh Chiếu Sáng",
			[20907] = "TrickStar-Rô Sè - Hoa Hồng Khởi Sinh",
			[20909] = "Es Karmael - Khải Huyền CS",
			[20911] = "Es Karmael - Hồi Âm Thánh Vực",
			[20912] = "Es Karmael - Tái Lâm Thiên Sứ",
			[20913] = "ES - Betrayal - Tuyển Binh CS",
			[20914] = "ES - Betrayal - Triệu Hồi Đồng Thanh",
			[20917] = "Es - Stella-Chan - Tinh Linh Triệu Hồi",
			[20918] = "Es - Stella-Chan - Xyz Tiếp Ứng",
			[20919] = "TrickStar-The Shorekeeper - Giáng Lâm Hải Vực",
			[20920] = "TrickStar-The Shorekeeper - Hồi Âm Sinh Mệnh",
			[20922] = "TrickStar-The Shorekeeper - Mộ Khúc Hải Triều",
			[20923] = "TrickStar-Thanh Tiêu - Tinh Tú Nhị Tinh",
			[20924] = "TrickStar-Thanh Tiêu - Luân Hồi Tìm Ảnh",
			[20927] = "TrickStar-cantarella - Độc Hương Mê Điệp",
			[20928] = "TrickStar-cantarella - Hy Sinh Hiến Tế",
			[20934] = "ES-Dân chủ - Phán Quyết Dân Chủ",
			[20935] = "ES-Dân chủ - Chiêu Mộ Thánh Ca",
			[20939] = "ES-Chị chị em em - Phán Quyết Song Kiếm",
			[20940] = "ES-Chị chị em em - Chiêu Mộ Tinh Linh",
		}
		local var_9_8 = Data._skillInfo[iter_9_1._id]
		local var_9_9 = dbSkillNames[iter_9_1._id] or (var_9_8 and Str(var_9_8._nameSid))
		if not var_9_9 or var_9_9 == "" or tonumber(var_9_9) then
			if var_9_8 and var_9_8._descSid then
				local desc = Str(var_9_8._descSid)
				if desc and desc ~= "" and not tonumber(desc) then
					var_9_9 = string.splitByChar(desc, "\n")[1] or desc
				end
			end
			if not var_9_9 or var_9_9 == "" or tonumber(var_9_9) then
				if iter_9_1._owner and iter_9_1._owner._info and iter_9_1._owner._info._nameSid then
					var_9_9 = Str(iter_9_1._owner._info._nameSid)
				elseif iter_9_1._owner and iter_9_1._owner.getName then
					var_9_9 = iter_9_1._owner:getName()
				end
			end
		end

		if not var_9_9 or var_9_9 == "" or tonumber(var_9_9) then
			var_9_9 = "Kỹ Năng"
		end

		if iter_9_1._id == 3851 then
			var_9_9 = Str(iter_9_1._owner._info._briefNameSid)

			local var_9_10 = ClientView.createBMFont(ClientView.BMFont.huali_20, iter_9_1._owner:getStar())

			var_9_10:setAnchorPoint(1, 0)
			lc.addChildToPos(var_9_0, var_9_10, cc.p(lc.right(var_9_3) - 10, lc.bottom(var_9_3) + 36), 2)

			local var_9_11 = lc.createSprite("card_quality")

			lc.addChildToPos(var_9_0, var_9_11, cc.p(lc.left(var_9_10) - 14, lc.y(var_9_10) + 10), 2)
		elseif iter_9_1._id == 6753 then
			var_9_9 = Str(iter_9_1._owner._info._briefNameSid)

			local var_9_12 = ClientView.createBMFont(ClientView.BMFont.huali_20, iter_9_1._owner._info._joinComponent[1])

			var_9_12:setAnchorPoint(1, 0)
			lc.addChildToPos(var_9_0, var_9_12, cc.p(lc.right(var_9_3) - 10, lc.bottom(var_9_3) + 36), 2)

			local var_9_13 = lc.createSprite("card_quality")

			lc.addChildToPos(var_9_0, var_9_13, cc.p(lc.left(var_9_12) - 14, lc.y(var_9_12) + 10), 2)
		elseif iter_9_1._id == 9298 then
			var_9_9 = Str(iter_9_1._owner._info._briefNameSid)

			local var_9_14 = ClientView.createBMFont(ClientView.BMFont.huali_20, iter_9_1._owner:getLink())

			var_9_14:setAnchorPoint(1, 0)
			lc.addChildToPos(var_9_0, var_9_14, cc.p(lc.right(var_9_3) - 10, lc.bottom(var_9_3) + 36), 2)
		end

		var_9_3._frame:stopAllActions()
		var_9_3._frame:setVisible(true)
		var_9_3._frame:setColor(lc.Color3B.white)
		var_9_3._frame:setOpacity(255)
		var_9_3._frame:setRotation(0)
		var_9_3._frame:setScale(1)

		var_9_3._name:stopAllActions()
		var_9_3._name:setVisible(true)
		var_9_3._name:setOpacity(255)
		var_9_3._name:setRotation(0)
		var_9_3._name:setColor(ClientView.COLOR_TEXT_WHITE)
		var_9_3._name:setString(var_9_9)
		var_9_3._name:setScale(0.6)

		local frameW = math.max(lc.w(var_9_3._frame), 104)
		local frameH = math.max(lc.h(var_9_3._frame), 104)
		ClientView.fitLabel(var_9_3._name, frameW + 16, 0.45)
		var_9_3._name:setPosition(lc.w(var_9_3) / 2, 12)

		if not var_9_3._skillBadge then
			local var_9_sk_ico = lc.createSprite("img_icon_skill")
			if var_9_sk_ico then
				lc.addChildToPos(var_9_3._frame, var_9_sk_ico, cc.p(18, frameH - 18), 2)
				var_9_3._skillBadge = var_9_sk_ico
			end
		end
	end

	return var_9_0
end

function var_0_0.updateView(arg_10_0)
	for iter_10_0 = 1, #arg_10_0._allCards do
		local var_10_0 = arg_10_0._allCards[iter_10_0]

		if arg_10_0:isInSelectedList(iter_10_0) then
			if not var_10_0._glow then
				local var_10_1 = DragonBones.create("xuanzhong")

				var_10_1:gotoAndPlay("effect1")
				var_10_1:setScale(1.4)
				lc.addChildToCenter(var_10_0, var_10_1, -1)

				var_10_0._glow = var_10_1
			end
		elseif var_10_0._glow then
			var_10_0._glow:removeFromParent()

			var_10_0._glow = nil
		end
	end

	if arg_10_0._confirmButton then
		local var_10_2 = arg_10_0:isChoiceSatisfied()

		arg_10_0._confirmButton:setEnabled(var_10_2)
	end
end

return var_0_0
