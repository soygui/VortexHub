local CG = game:GetService("CoreGui")
local P = game:GetService("Players")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HS = game:GetService("HttpService")
local LP = P.LocalPlayer
local TP = (gethui and gethui()) or CG

if TP:FindFirstChild("VortexHubLoaderGui") then
	TP.VortexHubLoaderGui:Destroy()
end

local CFG = {
	HubName = "Vórtex Hub",
	Subtitle = "Loader Principal • V18",
	Creator = "Silent_Feio",
	YouTubeHandle = "Soy_Gui_Oficial",
	YouTubeUrl = "https://www.youtube.com/@soy_Gui",
	UniversalUrl = "https://raw.githubusercontent.com/soygui/VortexHub/refs/heads/main/VortexHubUniversal.lua",
	LockedGameName = "Bendy and the Ink Machine",
	LockedPlaceId = 4850588087,
	SaveFile = "VortexHubLoader_Config.json"
}

-- 8 Temas de Cores para o Loader
local THEMES = {
	{
		Name = "Ouro Vórtex",
		Accent = Color3.fromRGB(250, 204, 21),
		Secondary = Color3.fromRGB(56, 189, 248),
		CardBg = Color3.fromRGB(16, 18, 24),
		GradA = Color3.fromRGB(24, 27, 36),
		GradB = Color3.fromRGB(13, 15, 21),
		HeaderBg = Color3.fromRGB(24, 27, 37),
		Surface = Color3.fromRGB(25, 29, 40)
	},
	{
		Name = "Ciano Neon",
		Accent = Color3.fromRGB(34, 211, 238),
		Secondary = Color3.fromRGB(129, 140, 248),
		CardBg = Color3.fromRGB(14, 20, 28),
		GradA = Color3.fromRGB(18, 28, 40),
		GradB = Color3.fromRGB(10, 14, 22),
		HeaderBg = Color3.fromRGB(20, 29, 42),
		Surface = Color3.fromRGB(22, 32, 46)
	},
	{
		Name = "Rubi Sombrio",
		Accent = Color3.fromRGB(248, 113, 113),
		Secondary = Color3.fromRGB(251, 146, 60),
		CardBg = Color3.fromRGB(24, 14, 17),
		GradA = Color3.fromRGB(34, 18, 22),
		GradB = Color3.fromRGB(15, 10, 12),
		HeaderBg = Color3.fromRGB(34, 18, 22),
		Surface = Color3.fromRGB(38, 21, 26)
	},
	{
		Name = "Esmeralda",
		Accent = Color3.fromRGB(74, 222, 128),
		Secondary = Color3.fromRGB(45, 212, 191),
		CardBg = Color3.fromRGB(14, 24, 20),
		GradA = Color3.fromRGB(18, 34, 28),
		GradB = Color3.fromRGB(10, 16, 14),
		HeaderBg = Color3.fromRGB(20, 34, 28),
		Surface = Color3.fromRGB(22, 38, 32)
	},
	{
		Name = "Ametista",
		Accent = Color3.fromRGB(192, 132, 252),
		Secondary = Color3.fromRGB(244, 114, 182),
		CardBg = Color3.fromRGB(20, 15, 28),
		GradA = Color3.fromRGB(30, 20, 42),
		GradB = Color3.fromRGB(13, 10, 19),
		HeaderBg = Color3.fromRGB(29, 21, 40),
		Surface = Color3.fromRGB(32, 24, 45)
	},
	{
		Name = "Laranja Magma",
		Accent = Color3.fromRGB(251, 146, 60),
		Secondary = Color3.fromRGB(250, 204, 21),
		CardBg = Color3.fromRGB(24, 17, 13),
		GradA = Color3.fromRGB(36, 24, 16),
		GradB = Color3.fromRGB(15, 11, 9),
		HeaderBg = Color3.fromRGB(35, 24, 17),
		Surface = Color3.fromRGB(40, 28, 20)
	},
	{
		Name = "Rosa Sakura",
		Accent = Color3.fromRGB(244, 114, 182),
		Secondary = Color3.fromRGB(167, 139, 250),
		CardBg = Color3.fromRGB(25, 15, 22),
		GradA = Color3.fromRGB(38, 20, 32),
		GradB = Color3.fromRGB(16, 10, 14),
		HeaderBg = Color3.fromRGB(36, 21, 31),
		Surface = Color3.fromRGB(41, 24, 36)
	},
	{
		Name = "Aço Prata",
		Accent = Color3.fromRGB(226, 232, 240),
		Secondary = Color3.fromRGB(148, 163, 184),
		CardBg = Color3.fromRGB(18, 20, 24),
		GradA = Color3.fromRGB(28, 31, 38),
		GradB = Color3.fromRGB(12, 14, 17),
		HeaderBg = Color3.fromRGB(27, 30, 36),
		Surface = Color3.fromRGB(30, 33, 40)
	}
}

-- 8 Tipos de Fontes para o Loader
local FONTS = {
	{ Label = "Gotham Bold", Font = Enum.Font.GothamBold },
	{ Label = "Gotham Black", Font = Enum.Font.GothamBlack },
	{ Label = "Fredoka One", Font = Enum.Font.FredokaOne },
	{ Label = "Arcade", Font = Enum.Font.Arcade },
	{ Label = "Sci-Fi", Font = Enum.Font.SciFi },
	{ Label = "Cartoon", Font = Enum.Font.Cartoon },
	{ Label = "Source Sans Bold", Font = Enum.Font.SourceSansBold },
	{ Label = "Ubuntu", Font = Enum.Font.Ubuntu }
}

-- Auto-Save Profissional
local savedData = {
	ThemeName = "Ouro Vórtex",
	FontLabel = "Gotham Bold"
}

local function loadAutoSave()
	pcall(function()
		if readfile and isfile and isfile(CFG.SaveFile) then
			local raw = readfile(CFG.SaveFile)
			if type(raw) == "string" and #raw > 0 then
				local decoded = HS:JSONDecode(raw)
				if type(decoded) == "table" then
					if type(decoded.ThemeName) == "string" then
						savedData.ThemeName = decoded.ThemeName
					end
					if type(decoded.FontLabel) == "string" then
						savedData.FontLabel = decoded.FontLabel
					end
				end
			end
		end
	end)
end

local function persistAutoSave()
	pcall(function()
		if writefile then
			writefile(CFG.SaveFile, HS:JSONEncode({
				ThemeName = savedData.ThemeName,
				FontLabel = savedData.FontLabel,
				UpdatedAt = os.time()
			}))
		end
	end)
end

loadAutoSave()

local function getThemeByName(name)
	for _, t in ipairs(THEMES) do
		if t.Name == name then
			return t
		end
	end
	return THEMES[1]
end

local function getFontByLabel(label)
	for _, f in ipairs(FONTS) do
		if f.Label == label then
			return f
		end
	end
	return FONTS[1]
end

local activeTheme = getThemeByName(savedData.ThemeName)
local activeFont = getFontByLabel(savedData.FontLabel)
local isLockedGame = (game.PlaceId == CFG.LockedPlaceId)

local SG = Instance.new("ScreenGui")
SG.Name = "VortexHubLoaderGui"
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = TP

local textRegistry = {}
local function registerText(obj, isTitle)
	if obj and (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
		table.insert(textRegistry, { Obj = obj, IsTitle = isTitle == true })
		obj.Font = activeFont.Font
	end
end

local function showToast(title, msg, isErr)
	local Toast = Instance.new("Frame")
	Toast.Size = UDim2.new(0, 320, 0, 60)
	Toast.Position = UDim2.new(1, 20, 1, -78)
	Toast.BackgroundColor3 = activeTheme.HeaderBg
	Toast.BorderSizePixel = 0
	Toast.ZIndex = 120
	Toast.Parent = SG
	Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 10)

	local col = isErr and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(74, 222, 128)
	local st = Instance.new("UIStroke", Toast)
	st.Color = col
	st.Thickness = 1.4

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 4, 1, 0)
	bar.BackgroundColor3 = col
	bar.BorderSizePixel = 0
	bar.ZIndex = 121
	bar.Parent = Toast
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 10)

	local ic = Instance.new("TextLabel")
	ic.Size = UDim2.new(0, 34, 1, 0)
	ic.Position = UDim2.new(0, 8, 0, 0)
	ic.BackgroundTransparency = 1
	ic.Text = isErr and "⛔" or "✅"
	ic.TextSize = 20
	ic.Font = activeFont.Font
	ic.ZIndex = 121
	ic.Parent = Toast

	local t1 = Instance.new("TextLabel")
	t1.Size = UDim2.new(1, -52, 0, 20)
	t1.Position = UDim2.new(0, 46, 0, 8)
	t1.BackgroundTransparency = 1
	t1.Text = title
	t1.TextColor3 = col
	t1.Font = activeFont.Font
	t1.TextSize = 13
	t1.TextXAlignment = Enum.TextXAlignment.Left
	t1.ZIndex = 121
	t1.Parent = Toast

	local t2 = Instance.new("TextLabel")
	t2.Size = UDim2.new(1, -52, 0, 22)
	t2.Position = UDim2.new(0, 46, 0, 28)
	t2.BackgroundTransparency = 1
	t2.Text = msg
	t2.TextColor3 = Color3.fromRGB(226, 232, 240)
	t2.Font = activeFont.Font
	t2.TextSize = 11
	t2.TextTruncate = Enum.TextTruncate.AtEnd
	t2.TextXAlignment = Enum.TextXAlignment.Left
	t2.ZIndex = 121
	t2.Parent = Toast

	TS:Create(Toast, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -336, 1, -78)
	}):Play()

	task.delay(3.4, function()
		if Toast.Parent then
			local out = TS:Create(Toast, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(1, 20, 1, -78)
			})
			out:Play()
			out.Completed:Connect(function()
				pcall(function() Toast:Destroy() end)
			end)
		end
	end)
end

-- Cartão Principal do Loader
local Card = Instance.new("Frame")
Card.Name = "LoaderCard"
Card.Size = UDim2.new(0, 440, 0, 390)
Card.Position = UDim2.new(0.5, -220, 0.5, -195)
Card.BackgroundColor3 = activeTheme.CardBg
Card.BorderSizePixel = 0
Card.Active = true
Card.ClipsDescendants = true
Card.Parent = SG
Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 16)

local CardStroke = Instance.new("UIStroke", Card)
CardStroke.Color = activeTheme.Accent
CardStroke.Thickness = 1.6
CardStroke.Transparency = 0.15

local GradBg = Instance.new("UIGradient", Card)
GradBg.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, activeTheme.GradA),
	ColorSequenceKeypoint.new(1, activeTheme.GradB)
})
GradBg.Rotation = 135

-- Arrastar janela
do
	local dragging, dragStart, startPos = false, nil, nil
	Card.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Card.Position
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			Card.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

-- Cabeçalho
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 56)
Header.BackgroundColor3 = activeTheme.HeaderBg
Header.BorderSizePixel = 0
Header.Parent = Card
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 16)

local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.new(0, 38, 0, 38)
LogoBadge.Position = UDim2.new(0, 14, 0.5, -19)
LogoBadge.BackgroundColor3 = activeTheme.Surface
LogoBadge.BorderSizePixel = 0
LogoBadge.Parent = Header
Instance.new("UICorner", LogoBadge).CornerRadius = UDim.new(0, 10)
local lbStroke = Instance.new("UIStroke", LogoBadge)
lbStroke.Color = activeTheme.Accent
lbStroke.Thickness = 1.3

local LogoIcon = Instance.new("TextLabel")
LogoIcon.Size = UDim2.new(1, 0, 1, 0)
LogoIcon.BackgroundTransparency = 1
LogoIcon.Text = "⚡"
LogoIcon.TextColor3 = activeTheme.Accent
LogoIcon.TextSize = 20
LogoIcon.Parent = LogoBadge
registerText(LogoIcon, true)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -110, 0, 22)
TitleLbl.Position = UDim2.new(0, 62, 0, 9)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = CFG.HubName .. " — " .. CFG.Subtitle
TitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = Header
registerText(TitleLbl, true)

local SubLbl = Instance.new("TextLabel")
SubLbl.Size = UDim2.new(1, -110, 0, 16)
SubLbl.Position = UDim2.new(0, 62, 0, 30)
SubLbl.BackgroundTransparency = 1
SubLbl.Text = "PlaceId atual: " .. tostring(game.PlaceId) .. " • " .. activeFont.Label
SubLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
SubLbl.TextSize = 11
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.Parent = Header
registerText(SubLbl, false)

local GearBtn = Instance.new("TextButton")
GearBtn.Size = UDim2.new(0, 34, 0, 34)
GearBtn.Position = UDim2.new(1, -46, 0.5, -17)
GearBtn.BackgroundColor3 = activeTheme.Surface
GearBtn.Text = "⚙️"
GearBtn.TextColor3 = activeTheme.Accent
GearBtn.TextSize = 16
GearBtn.Parent = Header
Instance.new("UICorner", GearBtn).CornerRadius = UDim.new(0, 8)
local gearStroke = Instance.new("UIStroke", GearBtn)
gearStroke.Color = activeTheme.Accent
gearStroke.Thickness = 1
registerText(GearBtn, true)

-- Corpo Principal
local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, -28, 1, -72)
Body.Position = UDim2.new(0, 14, 0, 64)
Body.BackgroundTransparency = 1
Body.Parent = Card

local BodyList = Instance.new("UIListLayout", Body)
BodyList.Padding = UDim.new(0, 10)
BodyList.HorizontalAlignment = Enum.HorizontalAlignment.Center
BodyList.SortOrder = Enum.SortOrder.LayoutOrder

-- 1. Cartão Criador & Canal
local InfoCard = Instance.new("Frame")
InfoCard.Size = UDim2.new(1, 0, 0, 74)
InfoCard.BackgroundColor3 = activeTheme.Surface
InfoCard.BorderSizePixel = 0
InfoCard.LayoutOrder = 1
InfoCard.Parent = Body
Instance.new("UICorner", InfoCard).CornerRadius = UDim.new(0, 12)
local infoStroke = Instance.new("UIStroke", InfoCard)
infoStroke.Color = Color3.fromRGB(55, 62, 82)
infoStroke.Thickness = 1

local CreatorRow = Instance.new("TextLabel")
CreatorRow.Size = UDim2.new(1, -24, 0, 22)
CreatorRow.Position = UDim2.new(0, 14, 0, 10)
CreatorRow.BackgroundTransparency = 1
CreatorRow.RichText = true
CreatorRow.Text = "👑 <b>Criador:</b> <font color='#38BDF8'>" .. CFG.Creator .. "</font>"
CreatorRow.TextColor3 = Color3.fromRGB(226, 232, 240)
CreatorRow.TextSize = 13
CreatorRow.TextXAlignment = Enum.TextXAlignment.Left
CreatorRow.Parent = InfoCard
registerText(CreatorRow, false)

local YtBtn = Instance.new("TextButton")
YtBtn.Size = UDim2.new(1, -24, 0, 26)
YtBtn.Position = UDim2.new(0, 14, 0, 36)
YtBtn.BackgroundColor3 = activeTheme.HeaderBg
YtBtn.Text = ""
YtBtn.AutoButtonColor = true
YtBtn.Parent = InfoCard
Instance.new("UICorner", YtBtn).CornerRadius = UDim.new(0, 8)

local YtText = Instance.new("TextLabel")
YtText.Size = UDim2.new(1, -16, 1, 0)
YtText.Position = UDim2.new(0, 10, 0, 0)
YtText.BackgroundTransparency = 1
YtText.RichText = true
YtText.Text = "🎬 <b>YouTube:</b> <font color='#F87171'>" .. CFG.YouTubeHandle .. "</font> <font color='#94A3B8'>(Toque para copiar link)</font>"
YtText.TextColor3 = Color3.fromRGB(226, 232, 240)
YtText.TextSize = 12
YtText.TextTruncate = Enum.TextTruncate.AtEnd
YtText.TextXAlignment = Enum.TextXAlignment.Left
YtText.Parent = YtBtn
registerText(YtText, false)

YtBtn.MouseButton1Click:Connect(function()
	if typeof(setclipboard) == "function" then
		pcall(function() setclipboard(CFG.YouTubeUrl) end)
		showToast("Link Copiado!", "Canal @" .. CFG.YouTubeHandle .. " copiado.", false)
	else
		showToast("Aviso", "Seu executor não suporta setclipboard.", true)
	end
end)

-- 2. Botão Principal: Carregar VortexHub (Universal)
local UnivBtn = Instance.new("TextButton")
UnivBtn.Size = UDim2.new(1, 0, 0, 44)
UnivBtn.BackgroundColor3 = Color3.fromRGB(30, 58, 95)
UnivBtn.Text = "🌐  Carregar VortexHub (Universal)"
UnivBtn.TextColor3 = Color3.fromRGB(224, 242, 254)
UnivBtn.TextSize = 13
UnivBtn.LayoutOrder = 2
UnivBtn.Parent = Body
Instance.new("UICorner", UnivBtn).CornerRadius = UDim.new(0, 10)
local univStroke = Instance.new("UIStroke", UnivBtn)
univStroke.Color = activeTheme.Secondary
univStroke.Thickness = 1.3
registerText(UnivBtn, true)

-- 3. Card de Cadeado / Verificação do Jogo
local LockWrapper = Instance.new("Frame")
LockWrapper.Size = UDim2.new(1, 0, 0, 96)
LockWrapper.BorderSizePixel = 0
LockWrapper.LayoutOrder = 3
LockWrapper.Parent = Body
Instance.new("UICorner", LockWrapper).CornerRadius = UDim.new(0, 12)

local lockStroke = Instance.new("UIStroke", LockWrapper)
lockStroke.Thickness = 1.5

local LockHeader = Instance.new("Frame")
LockHeader.Size = UDim2.new(1, -16, 0, 48)
LockHeader.Position = UDim2.new(0, 8, 0, 8)
LockHeader.BorderSizePixel = 0
LockHeader.Parent = LockWrapper
Instance.new("UICorner", LockHeader).CornerRadius = UDim.new(0, 9)

local GameTitleLbl = Instance.new("TextLabel")
GameTitleLbl.Size = UDim2.new(1, -68, 0, 20)
GameTitleLbl.Position = UDim2.new(0, 12, 0, 5)
GameTitleLbl.BackgroundTransparency = 1
GameTitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
GameTitleLbl.TextSize = 12
GameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
GameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
GameTitleLbl.Parent = LockHeader
registerText(GameTitleLbl, true)

local GameIdLbl = Instance.new("TextLabel")
GameIdLbl.Size = UDim2.new(1, -68, 0, 16)
GameIdLbl.Position = UDim2.new(0, 12, 0, 25)
GameIdLbl.BackgroundTransparency = 1
GameIdLbl.TextSize = 11
GameIdLbl.TextXAlignment = Enum.TextXAlignment.Left
GameIdLbl.Parent = LockHeader
registerText(GameIdLbl, true)

local PadlockBadge = Instance.new("Frame")
PadlockBadge.Size = UDim2.new(0, 42, 0, 34)
PadlockBadge.Position = UDim2.new(1, -50, 0.5, -17)
PadlockBadge.BorderSizePixel = 0
PadlockBadge.Parent = LockHeader
Instance.new("UICorner", PadlockBadge).CornerRadius = UDim.new(0, 8)
local pbStroke = Instance.new("UIStroke", PadlockBadge)
pbStroke.Thickness = 1.3

local PadlockIcon = Instance.new("TextLabel")
PadlockIcon.Size = UDim2.new(1, 0, 1, 0)
PadlockIcon.BackgroundTransparency = 1
PadlockIcon.TextSize = 17
PadlockIcon.Parent = PadlockBadge
registerText(PadlockIcon, true)

local DenyBar = Instance.new("TextLabel")
DenyBar.Size = UDim2.new(1, -16, 0, 26)
DenyBar.Position = UDim2.new(0, 8, 1, -34)
DenyBar.BorderSizePixel = 0
DenyBar.TextSize = 11
DenyBar.TextTruncate = Enum.TextTruncate.AtEnd
DenyBar.Parent = LockWrapper
Instance.new("UICorner", DenyBar).CornerRadius = UDim.new(0, 7)
registerText(DenyBar, true)

local function refreshGameLockUI()
	isLockedGame = (game.PlaceId == CFG.LockedPlaceId)
	local lockAccent = isLockedGame and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)

	LockWrapper.BackgroundColor3 = isLockedGame and Color3.fromRGB(20, 46, 36) or Color3.fromRGB(46, 20, 26)
	lockStroke.Color = lockAccent
	LockHeader.BackgroundColor3 = isLockedGame and Color3.fromRGB(16, 36, 29) or Color3.fromRGB(34, 15, 20)

	GameTitleLbl.Text = (isLockedGame and "🔓 " or "🔒 ") .. CFG.LockedGameName
	GameIdLbl.Text = isLockedGame
		and ("Liberado • ID " .. tostring(CFG.LockedPlaceId))
		or ("Bloqueado • Requer ID " .. tostring(CFG.LockedPlaceId))
	GameIdLbl.TextColor3 = lockAccent

	PadlockBadge.BackgroundColor3 = isLockedGame and Color3.fromRGB(22, 101, 52) or Color3.fromRGB(127, 29, 29)
	pbStroke.Color = lockAccent
	PadlockIcon.Text = isLockedGame and "🔓" or "🔐"

	DenyBar.BackgroundColor3 = isLockedGame and Color3.fromRGB(22, 65, 48) or Color3.fromRGB(62, 18, 24)
	DenyBar.Text = isLockedGame
		and ("✅ Acesso liberado! Jogo " .. tostring(CFG.LockedPlaceId) .. " detectado.")
		or ("⚠️ Acesso negado: este modo só funciona no jogo " .. tostring(CFG.LockedPlaceId) .. "!")
	DenyBar.TextColor3 = isLockedGame and Color3.fromRGB(134, 239, 172) or Color3.fromRGB(252, 165, 165)
	SubLbl.Text = "PlaceId atual: " .. tostring(game.PlaceId) .. " • " .. activeFont.Label
end

refreshGameLockUI()

local LockClickBtn = Instance.new("TextButton")
LockClickBtn.Size = UDim2.new(1, 0, 1, 0)
LockClickBtn.BackgroundTransparency = 1
LockClickBtn.Text = ""
LockClickBtn.Parent = LockWrapper

LockClickBtn.MouseButton1Click:Connect(function()
	refreshGameLockUI()
	if not isLockedGame then
		TS:Create(PadlockBadge, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(185, 28, 28) }):Play()
		task.delay(0.18, function()
			if PadlockBadge.Parent then
				TS:Create(PadlockBadge, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(127, 29, 29) }):Play()
			end
		end)
		showToast("Cadeado Ativo", "Entre no jogo " .. CFG.LockedGameName .. " (" .. tostring(CFG.LockedPlaceId) .. ") primeiro!", true)
	else
		showToast("Modo Liberado", "Pronto para carregar o modo do jogo!", false)
	end
end)

-- 4. Botão Fechar Loader
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(1, 0, 0, 38)
CloseBtn.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
CloseBtn.Text = "✕  Fechar Loader da VórtexHub"
CloseBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
CloseBtn.TextSize = 12
CloseBtn.LayoutOrder = 4
CloseBtn.Parent = Body
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 10)
local clStroke = Instance.new("UIStroke", CloseBtn)
clStroke.Color = Color3.fromRGB(60, 65, 80)
clStroke.Thickness = 1
registerText(CloseBtn, true)

CloseBtn.MouseButton1Click:Connect(function()
	pcall(function() SG:Destroy() end)
end)

-- =========================================================
-- MINI MENU DE CONFIGURAÇÕES (3 BOTÕES) + SUBMENUS + AUTO-SAVE
-- =========================================================
local SettingsMenu = Instance.new("Frame")
SettingsMenu.Name = "SettingsMiniMenu"
SettingsMenu.Size = UDim2.new(0, 236, 0, 166)
SettingsMenu.Position = UDim2.new(1, -248, 0, 62)
SettingsMenu.BackgroundColor3 = activeTheme.HeaderBg
SettingsMenu.BorderSizePixel = 0
SettingsMenu.Visible = false
SettingsMenu.ZIndex = 40
SettingsMenu.Parent = Card
Instance.new("UICorner", SettingsMenu).CornerRadius = UDim.new(0, 12)
local smStroke = Instance.new("UIStroke", SettingsMenu)
smStroke.Color = activeTheme.Accent
smStroke.Thickness = 1.4

local smTitle = Instance.new("TextLabel")
smTitle.Size = UDim2.new(1, -16, 0, 26)
smTitle.Position = UDim2.new(0, 10, 0, 4)
smTitle.BackgroundTransparency = 1
smTitle.Text = "⚙️ Configurações • Auto-Save"
smTitle.TextColor3 = activeTheme.Accent
smTitle.TextSize = 11
smTitle.TextXAlignment = Enum.TextXAlignment.Left
smTitle.ZIndex = 41
smTitle.Parent = SettingsMenu
registerText(smTitle, true)

local function makeSubMenuBtn(parent, yPos, text, accentCol)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 38)
	b.Position = UDim2.new(0, 8, 0, yPos)
	b.BackgroundColor3 = activeTheme.Surface
	b.Text = text
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 12
	b.ZIndex = 41
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local s = Instance.new("UIStroke", b)
	s.Color = accentCol or Color3.fromRGB(65, 72, 92)
	s.Thickness = 1
	registerText(b, true)
	return b, s
end

-- Botão 1: Verificar Novamente (Segunda verificação do Bendy)
local VerifyAgainBtn, verifyStroke = makeSubMenuBtn(SettingsMenu, 34, "🔍  Verificar Novamente", Color3.fromRGB(74, 222, 128))

-- Botão 2: Personalizador De Fontes (Abre outro mini menu com 8 fontes)
local FontCustomizerBtn, fontBtnStroke = makeSubMenuBtn(SettingsMenu, 78, "🔤  Personalizador De Fontes", activeTheme.Secondary)

-- Botão 3: Cor do Menu (Abre seletor com 8 cores personalizáveis)
local ColorCustomizerBtn, colorBtnStroke = makeSubMenuBtn(SettingsMenu, 122, "🎨  Cor do Menu", activeTheme.Accent)

-- Segundo Mini Menu: Personalizador De Fontes (8 Fontes)
local FontMenu = Instance.new("Frame")
FontMenu.Name = "FontCustomizerMiniMenu"
FontMenu.Size = UDim2.new(0, 248, 0, 290)
FontMenu.Position = UDim2.new(0.5, -124, 0.5, -145)
FontMenu.BackgroundColor3 = activeTheme.HeaderBg
FontMenu.BorderSizePixel = 0
FontMenu.Visible = false
FontMenu.ZIndex = 60
FontMenu.Parent = Card
Instance.new("UICorner", FontMenu).CornerRadius = UDim.new(0, 12)
local fmStroke = Instance.new("UIStroke", FontMenu)
fmStroke.Color = activeTheme.Secondary
fmStroke.Thickness = 1.5

local fmTop = Instance.new("TextLabel")
fmTop.Size = UDim2.new(1, -50, 0, 32)
fmTop.Position = UDim2.new(0, 12, 0, 4)
fmTop.BackgroundTransparency = 1
fmTop.Text = "🔤 Personalizador De Fontes"
fmTop.TextColor3 = Color3.fromRGB(255, 255, 255)
fmTop.TextSize = 12
fmTop.TextXAlignment = Enum.TextXAlignment.Left
fmTop.ZIndex = 61
fmTop.Parent = FontMenu
registerText(fmTop, true)

local fmClose = Instance.new("TextButton")
fmClose.Size = UDim2.new(0, 28, 0, 28)
fmClose.Position = UDim2.new(1, -34, 0, 6)
fmClose.BackgroundColor3 = Color3.fromRGB(55, 25, 30)
fmClose.Text = "✕"
fmClose.TextColor3 = Color3.fromRGB(248, 113, 113)
fmClose.TextSize = 13
fmClose.ZIndex = 61
fmClose.Parent = FontMenu
Instance.new("UICorner", fmClose).CornerRadius = UDim.new(0, 7)
registerText(fmClose, true)

local FontScroll = Instance.new("ScrollingFrame")
FontScroll.Size = UDim2.new(1, -16, 1, -44)
FontScroll.Position = UDim2.new(0, 8, 0, 38)
FontScroll.BackgroundTransparency = 1
FontScroll.ScrollBarThickness = 4
FontScroll.CanvasSize = UDim2.new(0, 0, 0, #FONTS * 34 + 8)
FontScroll.ZIndex = 61
FontScroll.Parent = FontMenu

local FontLayout = Instance.new("UIListLayout", FontScroll)
FontLayout.Padding = UDim.new(0, 5)
FontLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Mini Menu de Cores (8 Temas Personalizáveis)
local ColorMenu = Instance.new("Frame")
ColorMenu.Name = "ColorCustomizerMiniMenu"
ColorMenu.Size = UDim2.new(0, 248, 0, 290)
ColorMenu.Position = UDim2.new(0.5, -124, 0.5, -145)
ColorMenu.BackgroundColor3 = activeTheme.HeaderBg
ColorMenu.BorderSizePixel = 0
ColorMenu.Visible = false
ColorMenu.ZIndex = 60
ColorMenu.Parent = Card
Instance.new("UICorner", ColorMenu).CornerRadius = UDim.new(0, 12)
local cmStroke = Instance.new("UIStroke", ColorMenu)
cmStroke.Color = activeTheme.Accent
cmStroke.Thickness = 1.5

local cmTop = Instance.new("TextLabel")
cmTop.Size = UDim2.new(1, -50, 0, 32)
cmTop.Position = UDim2.new(0, 12, 0, 4)
cmTop.BackgroundTransparency = 1
cmTop.Text = "🎨 Cores do Menu"
cmTop.TextColor3 = Color3.fromRGB(255, 255, 255)
cmTop.TextSize = 12
cmTop.TextXAlignment = Enum.TextXAlignment.Left
cmTop.ZIndex = 61
cmTop.Parent = ColorMenu
registerText(cmTop, true)

local cmClose = Instance.new("TextButton")
cmClose.Size = UDim2.new(0, 28, 0, 28)
cmClose.Position = UDim2.new(1, -34, 0, 6)
cmClose.BackgroundColor3 = Color3.fromRGB(55, 25, 30)
cmClose.Text = "✕"
cmClose.TextColor3 = Color3.fromRGB(248, 113, 113)
cmClose.TextSize = 13
cmClose.ZIndex = 61
cmClose.Parent = ColorMenu
Instance.new("UICorner", cmClose).CornerRadius = UDim.new(0, 7)
registerText(cmClose, true)

local ColorScroll = Instance.new("ScrollingFrame")
ColorScroll.Size = UDim2.new(1, -16, 1, -44)
ColorScroll.Position = UDim2.new(0, 8, 0, 38)
ColorScroll.BackgroundTransparency = 1
ColorScroll.ScrollBarThickness = 4
ColorScroll.CanvasSize = UDim2.new(0, 0, 0, #THEMES * 34 + 8)
ColorScroll.ZIndex = 61
ColorScroll.Parent = ColorMenu

local ColorLayout = Instance.new("UIListLayout", ColorScroll)
ColorLayout.Padding = UDim.new(0, 5)
ColorLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local function applyFontChoice(fontItem, shouldSave)
	activeFont = fontItem
	savedData.FontLabel = fontItem.Label
	for _, entry in ipairs(textRegistry) do
		if entry.Obj and entry.Obj.Parent then
			entry.Obj.Font = activeFont.Font
		end
	end
	refreshGameLockUI()
	if shouldSave then
		persistAutoSave()
		showToast("Fonte Salva (Auto-Save)", "Letra alterada para: " .. fontItem.Label, false)
	end
end

local function applyThemeChoice(themeItem, shouldSave)
	activeTheme = themeItem
	savedData.ThemeName = themeItem.Name

	Card.BackgroundColor3 = activeTheme.CardBg
	CardStroke.Color = activeTheme.Accent
	GradBg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, activeTheme.GradA),
		ColorSequenceKeypoint.new(1, activeTheme.GradB)
	})
	Header.BackgroundColor3 = activeTheme.HeaderBg
	LogoBadge.BackgroundColor3 = activeTheme.Surface
	lbStroke.Color = activeTheme.Accent
	LogoIcon.TextColor3 = activeTheme.Accent
	GearBtn.BackgroundColor3 = activeTheme.Surface
	GearBtn.TextColor3 = activeTheme.Accent
	gearStroke.Color = activeTheme.Accent
	InfoCard.BackgroundColor3 = activeTheme.Surface
	YtBtn.BackgroundColor3 = activeTheme.HeaderBg
	univStroke.Color = activeTheme.Secondary

	SettingsMenu.BackgroundColor3 = activeTheme.HeaderBg
	smStroke.Color = activeTheme.Accent
	smTitle.TextColor3 = activeTheme.Accent
	verifyStroke.Color = Color3.fromRGB(74, 222, 128)
	fontBtnStroke.Color = activeTheme.Secondary
	colorBtnStroke.Color = activeTheme.Accent

	FontMenu.BackgroundColor3 = activeTheme.HeaderBg
	fmStroke.Color = activeTheme.Secondary
	ColorMenu.BackgroundColor3 = activeTheme.HeaderBg
	cmStroke.Color = activeTheme.Accent

	for _, b in ipairs({ VerifyAgainBtn, FontCustomizerBtn, ColorCustomizerBtn }) do
		b.BackgroundColor3 = activeTheme.Surface
	end

	if shouldSave then
		persistAutoSave()
		showToast("Cor Salva (Auto-Save)", "Tema aplicado: " .. themeItem.Name, false)
	end
end

-- Cria os 8 botões de fontes no segundo mini menu
for _, fItem in ipairs(FONTS) do
	local fb = Instance.new("TextButton")
	fb.Size = UDim2.new(1, -8, 0, 29)
	fb.BackgroundColor3 = activeTheme.Surface
	fb.Text = "Aa  " .. fItem.Label
	fb.TextColor3 = Color3.fromRGB(241, 245, 249)
	fb.Font = fItem.Font
	fb.TextSize = 12
	fb.ZIndex = 62
	fb.Parent = FontScroll
	Instance.new("UICorner", fb).CornerRadius = UDim.new(0, 7)
	local s = Instance.new("UIStroke", fb)
	s.Color = (fItem.Label == activeFont.Label) and activeTheme.Secondary or Color3.fromRGB(55, 62, 82)
	s.Thickness = (fItem.Label == activeFont.Label) and 1.5 or 1

	fb.MouseButton1Click:Connect(function()
		for _, child in ipairs(FontScroll:GetChildren()) do
			if child:IsA("TextButton") then
				local st = child:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = Color3.fromRGB(55, 62, 82)
					st.Thickness = 1
				end
			end
		end
		s.Color = activeTheme.Secondary
		s.Thickness = 1.5
		applyFontChoice(fItem, true)
	end)
end

-- Cria os 8 botões de cores no mini menu de temas
for _, tItem in ipairs(THEMES) do
	local tb = Instance.new("TextButton")
	tb.Size = UDim2.new(1, -8, 0, 29)
	tb.BackgroundColor3 = tItem.Surface
	tb.Text = "●  " .. tItem.Name
	tb.TextColor3 = tItem.Accent
	tb.Font = activeFont.Font
	tb.TextSize = 12
	tb.ZIndex = 62
	tb.Parent = ColorScroll
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7)
	local s = Instance.new("UIStroke", tb)
	s.Color = tItem.Accent
	s.Thickness = (tItem.Name == activeTheme.Name) and 1.8 or 1

	tb.MouseButton1Click:Connect(function()
		for _, child in ipairs(ColorScroll:GetChildren()) do
			if child:IsA("TextButton") then
				local st = child:FindFirstChildOfClass("UIStroke")
				if st then
					st.Thickness = 1
				end
			end
		end
		s.Thickness = 1.8
		applyThemeChoice(tItem, true)
	end)
end

-- Ações dos botões do menu de configurações
GearBtn.MouseButton1Click:Connect(function()
	local nextState = not SettingsMenu.Visible
	SettingsMenu.Visible = nextState
	if not nextState then
		FontMenu.Visible = false
		ColorMenu.Visible = false
	end
end)

VerifyAgainBtn.MouseButton1Click:Connect(function()
	SettingsMenu.Visible = false
	FontMenu.Visible = false
	ColorMenu.Visible = false
	refreshGameLockUI()

	local currentId = game.PlaceId
	local targetId = CFG.LockedPlaceId
	if currentId == targetId then
		showToast(
			"Segunda Verificação OK",
			"Confirmado: você está em " .. CFG.LockedGameName .. " (" .. tostring(currentId) .. ").",
			false
		)
	else
		showToast(
			"Segunda Verificação: Bloqueado",
			"PlaceId atual (" .. tostring(currentId) .. ") diferente de " .. tostring(targetId) .. ".",
			true
		)
	end
end)

FontCustomizerBtn.MouseButton1Click:Connect(function()
	ColorMenu.Visible = false
	FontMenu.Visible = not FontMenu.Visible
end)

ColorCustomizerBtn.MouseButton1Click:Connect(function()
	FontMenu.Visible = false
	ColorMenu.Visible = not ColorMenu.Visible
end)

fmClose.MouseButton1Click:Connect(function()
	FontMenu.Visible = false
end)

cmClose.MouseButton1Click:Connect(function()
	ColorMenu.Visible = false
end)

-- Aplica tema e fonte salvos na inicialização
applyFontChoice(activeFont, false)
applyThemeChoice(activeTheme, false)

-- =========================================================
-- FUNÇÃO DE CARREGAMENTO DO UNIVERSAL
-- =========================================================
local function loadUniversalScript()
	UnivBtn.Text = "⏳  Carregando VortexHub (Universal)..."
	UnivBtn.Active = false

	local candidateUrls = {
		CFG.UniversalUrl,
		"https://raw.githubusercontent.com/soygui/VortexHub/main/VortexHubUniversal.lua",
		"https://raw.githubusercontent.com/soygui/VortexHub/refs/heads/main/VortexHubUniversal.lua",
		"https://raw.githubusercontent.com/soygui/VortexHub/master/VortexHubUniversal.lua"
	}

	local lastError = "Nenhum link respondeu."

	for _, url in ipairs(candidateUrls) do
		if type(url) == "string" and url ~= "" then
			local getOk, sourceCode = pcall(function()
				return game:HttpGet(url)
			end)

			if getOk and type(sourceCode) == "string" and #sourceCode > 0 then
				local chunk, compileErr = loadstring(sourceCode)
				if chunk then
					local runOk, runErr = pcall(chunk)
					if runOk then
						showToast("Universal Carregado", "VortexHub Universal iniciado com sucesso!", false)
						task.delay(0.35, function()
							pcall(function() SG:Destroy() end)
						end)
						return
					else
						lastError = "Erro ao executar: " .. tostring(runErr)
						break
					end
				else
					lastError = "Erro de sintaxe Lua: " .. tostring(compileErr)
					break
				end
			else
				lastError = tostring(sourceCode) .. " (" .. url .. ")"
			end
		end
	end

	UnivBtn.Active = true
	UnivBtn.Text = "🌐  Carregar VortexHub (Universal)"
	showToast("Falha ao Carregar", lastError, true)
end

UnivBtn.MouseButton1Click:Connect(loadUniversalScript)
