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
	BendyUrl = "https://raw.githubusercontent.com/soygui/VortexHub/refs/heads/main/VortexHubBendy.lua",
	LockedGameName = "Bendy and the Ink Machine",
	LockedPlaceId = 4850588087,
	SaveFile = "VortexHubLoader_Config.json"
}

-- 8 Temas de Cores Bonitos e Legíveis para o Loader
local THEMES = {
	{
		Name = "Ouro Suave",
		Accent = Color3.fromRGB(232, 194, 92),
		Secondary = Color3.fromRGB(112, 180, 236),
		CardBg = Color3.fromRGB(24, 27, 34),
		GradA = Color3.fromRGB(31, 35, 44),
		GradB = Color3.fromRGB(18, 21, 27),
		HeaderBg = Color3.fromRGB(30, 34, 43),
		Surface = Color3.fromRGB(38, 43, 54)
	},
	{
		Name = "Ciano Fosco",
		Accent = Color3.fromRGB(108, 208, 224),
		Secondary = Color3.fromRGB(152, 170, 232),
		CardBg = Color3.fromRGB(22, 28, 36),
		GradA = Color3.fromRGB(28, 36, 46),
		GradB = Color3.fromRGB(17, 22, 29),
		HeaderBg = Color3.fromRGB(27, 35, 45),
		Surface = Color3.fromRGB(34, 44, 56)
	},
	{
		Name = "Rubi Fosco",
		Accent = Color3.fromRGB(226, 126, 134),
		Secondary = Color3.fromRGB(228, 164, 114),
		CardBg = Color3.fromRGB(29, 22, 26),
		GradA = Color3.fromRGB(37, 28, 33),
		GradB = Color3.fromRGB(21, 16, 19),
		HeaderBg = Color3.fromRGB(36, 27, 32),
		Surface = Color3.fromRGB(45, 34, 40)
	},
	{
		Name = "Verde Musgo",
		Accent = Color3.fromRGB(122, 210, 158),
		Secondary = Color3.fromRGB(114, 200, 190),
		CardBg = Color3.fromRGB(22, 29, 26),
		GradA = Color3.fromRGB(28, 38, 34),
		GradB = Color3.fromRGB(17, 23, 20),
		HeaderBg = Color3.fromRGB(27, 36, 32),
		Surface = Color3.fromRGB(34, 45, 40)
	},
	{
		Name = "Lilás Suave",
		Accent = Color3.fromRGB(186, 152, 230),
		Secondary = Color3.fromRGB(224, 146, 188),
		CardBg = Color3.fromRGB(26, 23, 34),
		GradA = Color3.fromRGB(34, 30, 44),
		GradB = Color3.fromRGB(19, 17, 26),
		HeaderBg = Color3.fromRGB(33, 29, 43),
		Surface = Color3.fromRGB(41, 36, 53)
	},
	{
		Name = "Âmbar Quente",
		Accent = Color3.fromRGB(230, 160, 104),
		Secondary = Color3.fromRGB(232, 194, 92),
		CardBg = Color3.fromRGB(29, 24, 20),
		GradA = Color3.fromRGB(38, 31, 26),
		GradB = Color3.fromRGB(21, 18, 15),
		HeaderBg = Color3.fromRGB(36, 30, 25),
		Surface = Color3.fromRGB(45, 38, 32)
	},
	{
		Name = "Rosé Suave",
		Accent = Color3.fromRGB(226, 142, 184),
		Secondary = Color3.fromRGB(174, 156, 224),
		CardBg = Color3.fromRGB(29, 23, 28),
		GradA = Color3.fromRGB(38, 30, 37),
		GradB = Color3.fromRGB(21, 17, 21),
		HeaderBg = Color3.fromRGB(36, 29, 35),
		Surface = Color3.fromRGB(45, 36, 44)
	},
	{
		Name = "Grafite Prata",
		Accent = Color3.fromRGB(210, 218, 230),
		Secondary = Color3.fromRGB(154, 166, 184),
		CardBg = Color3.fromRGB(24, 26, 31),
		GradA = Color3.fromRGB(31, 34, 40),
		GradB = Color3.fromRGB(18, 20, 24),
		HeaderBg = Color3.fromRGB(30, 33, 39),
		Surface = Color3.fromRGB(38, 41, 48)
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
	ThemeName = "Ouro Suave",
	FontLabel = "Gotham Bold",
	ShiftLeftOnSettings = true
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
					if type(decoded.ShiftLeftOnSettings) == "boolean" then
						savedData.ShiftLeftOnSettings = decoded.ShiftLeftOnSettings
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
				ShiftLeftOnSettings = savedData.ShiftLeftOnSettings,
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
local shiftLeftEnabled = savedData.ShiftLeftOnSettings
local isLockedGame = (game.PlaceId == CFG.LockedPlaceId)
local isLoadingScript = false

local SG = Instance.new("ScreenGui")
SG.Name = "VortexHubLoaderGui"
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = TP

local textRegistry = {}
local function registerText(obj)
	if obj and (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
		table.insert(textRegistry, obj)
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

	local col = isErr and Color3.fromRGB(226, 126, 134) or Color3.fromRGB(122, 210, 158)
	local st = Instance.new("UIStroke", Toast)
	st.Color = col
	st.Thickness = 1.3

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
	t2.TextColor3 = Color3.fromRGB(232, 236, 242)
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
Card.Size = UDim2.new(0, 510, 0, 404)
Card.Position = UDim2.new(0.5, -255, 0.5, -202)
Card.BackgroundColor3 = activeTheme.CardBg
Card.BorderSizePixel = 0
Card.Active = true
Card.ClipsDescendants = true
Card.Parent = SG
Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 16)

local CardStroke = Instance.new("UIStroke", Card)
CardStroke.Color = activeTheme.Accent
CardStroke.Thickness = 1.4
CardStroke.Transparency = 0.2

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
lbStroke.Thickness = 1.2

local LogoIcon = Instance.new("TextLabel")
LogoIcon.Size = UDim2.new(1, 0, 1, 0)
LogoIcon.BackgroundTransparency = 1
LogoIcon.Text = "⚡"
LogoIcon.TextColor3 = activeTheme.Accent
LogoIcon.TextSize = 20
LogoIcon.Parent = LogoBadge
registerText(LogoIcon)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -110, 0, 22)
TitleLbl.Position = UDim2.new(0, 62, 0, 9)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = CFG.HubName .. " — " .. CFG.Subtitle
TitleLbl.TextColor3 = Color3.fromRGB(248, 250, 252)
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = Header
registerText(TitleLbl)

local SubLbl = Instance.new("TextLabel")
SubLbl.Size = UDim2.new(1, -110, 0, 16)
SubLbl.Position = UDim2.new(0, 62, 0, 30)
SubLbl.BackgroundTransparency = 1
SubLbl.Text = "PlaceId atual: " .. tostring(game.PlaceId) .. " • " .. activeFont.Label
SubLbl.TextColor3 = Color3.fromRGB(168, 178, 194)
SubLbl.TextSize = 11
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.Parent = Header
registerText(SubLbl)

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
registerText(GearBtn)

-- Corpo Principal (Criador/YouTube, Universal e Bendy)
local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, -24, 1, -142)
Body.Position = UDim2.new(0, 12, 0, 64)
Body.BackgroundTransparency = 1
Body.Parent = Card

local BodyList = Instance.new("UIListLayout", Body)
BodyList.Padding = UDim.new(0, 8)
BodyList.HorizontalAlignment = Enum.HorizontalAlignment.Left
BodyList.SortOrder = Enum.SortOrder.LayoutOrder

-- 1. Cartão Criador & Canal
local InfoCard = Instance.new("Frame")
InfoCard.Size = UDim2.new(1, 0, 0, 66)
InfoCard.BackgroundColor3 = activeTheme.Surface
InfoCard.BorderSizePixel = 0
InfoCard.LayoutOrder = 1
InfoCard.Parent = Body
Instance.new("UICorner", InfoCard).CornerRadius = UDim.new(0, 11)
local infoStroke = Instance.new("UIStroke", InfoCard)
infoStroke.Color = Color3.fromRGB(72, 80, 98)
infoStroke.Thickness = 1

local CreatorRow = Instance.new("TextLabel")
CreatorRow.Size = UDim2.new(1, -20, 0, 20)
CreatorRow.Position = UDim2.new(0, 12, 0, 8)
CreatorRow.BackgroundTransparency = 1
CreatorRow.RichText = true
CreatorRow.Text = "👑 <b>Criador:</b> <font color='#70B4EC'>" .. CFG.Creator .. "</font>"
CreatorRow.TextColor3 = Color3.fromRGB(234, 239, 246)
CreatorRow.TextSize = 12
CreatorRow.TextTruncate = Enum.TextTruncate.AtEnd
CreatorRow.TextXAlignment = Enum.TextXAlignment.Left
CreatorRow.Parent = InfoCard
registerText(CreatorRow)

local YtBtn = Instance.new("TextButton")
YtBtn.Size = UDim2.new(1, -24, 0, 24)
YtBtn.Position = UDim2.new(0, 12, 0, 32)
YtBtn.BackgroundColor3 = activeTheme.HeaderBg
YtBtn.Text = "🎬  YouTube: " .. CFG.YouTubeHandle .. "  (Copiar)"
YtBtn.TextColor3 = Color3.fromRGB(234, 239, 246)
YtBtn.TextSize = 11
YtBtn.TextTruncate = Enum.TextTruncate.AtEnd
YtBtn.TextXAlignment = Enum.TextXAlignment.Left
YtBtn.AutoButtonColor = true
YtBtn.ZIndex = 4
YtBtn.Parent = InfoCard
Instance.new("UICorner", YtBtn).CornerRadius = UDim.new(0, 7)
local ytPad = Instance.new("UIPadding", YtBtn)
ytPad.PaddingLeft = UDim.new(0, 8)
registerText(YtBtn)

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
UnivBtn.Size = UDim2.new(1, 0, 0, 40)
UnivBtn.BackgroundColor3 = Color3.fromRGB(40, 64, 94)
UnivBtn.Text = "🌐  Carregar VortexHub (Universal)"
UnivBtn.TextColor3 = Color3.fromRGB(234, 244, 252)
UnivBtn.TextSize = 12
UnivBtn.TextTruncate = Enum.TextTruncate.AtEnd
UnivBtn.LayoutOrder = 2
UnivBtn.Parent = Body
Instance.new("UICorner", UnivBtn).CornerRadius = UDim.new(0, 10)
local univStroke = Instance.new("UIStroke", UnivBtn)
univStroke.Color = activeTheme.Secondary
univStroke.Thickness = 1.2
registerText(UnivBtn)

-- 3. Card / Botão de Carregamento do Jogo (Bendy and the Ink Machine)
local LockWrapper = Instance.new("Frame")
LockWrapper.Size = UDim2.new(1, 0, 0, 84)
LockWrapper.BorderSizePixel = 0
LockWrapper.LayoutOrder = 3
LockWrapper.Parent = Body
Instance.new("UICorner", LockWrapper).CornerRadius = UDim.new(0, 11)

local lockStroke = Instance.new("UIStroke", LockWrapper)
lockStroke.Thickness = 1.3

local LockHeader = Instance.new("Frame")
LockHeader.Size = UDim2.new(1, -14, 0, 42)
LockHeader.Position = UDim2.new(0, 7, 0, 6)
LockHeader.BorderSizePixel = 0
LockHeader.Parent = LockWrapper
Instance.new("UICorner", LockHeader).CornerRadius = UDim.new(0, 8)

local GameTitleLbl = Instance.new("TextLabel")
GameTitleLbl.Size = UDim2.new(1, -56, 0, 18)
GameTitleLbl.Position = UDim2.new(0, 10, 0, 4)
GameTitleLbl.BackgroundTransparency = 1
GameTitleLbl.TextColor3 = Color3.fromRGB(248, 250, 252)
GameTitleLbl.TextSize = 11
GameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
GameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
GameTitleLbl.Parent = LockHeader
registerText(GameTitleLbl)

local GameIdLbl = Instance.new("TextLabel")
GameIdLbl.Size = UDim2.new(1, -56, 0, 15)
GameIdLbl.Position = UDim2.new(0, 10, 0, 22)
GameIdLbl.BackgroundTransparency = 1
GameIdLbl.TextSize = 10
GameIdLbl.TextTruncate = Enum.TextTruncate.AtEnd
GameIdLbl.TextXAlignment = Enum.TextXAlignment.Left
GameIdLbl.Parent = LockHeader
registerText(GameIdLbl)

local PadlockBadge = Instance.new("Frame")
PadlockBadge.Size = UDim2.new(0, 36, 0, 30)
PadlockBadge.Position = UDim2.new(1, -43, 0.5, -15)
PadlockBadge.BorderSizePixel = 0
PadlockBadge.Parent = LockHeader
Instance.new("UICorner", PadlockBadge).CornerRadius = UDim.new(0, 7)
local pbStroke = Instance.new("UIStroke", PadlockBadge)
pbStroke.Thickness = 1.2

local PadlockIcon = Instance.new("TextLabel")
PadlockIcon.Size = UDim2.new(1, 0, 1, 0)
PadlockIcon.BackgroundTransparency = 1
PadlockIcon.TextSize = 15
PadlockIcon.Parent = PadlockBadge
registerText(PadlockIcon)

local DenyBar = Instance.new("TextLabel")
DenyBar.Size = UDim2.new(1, -14, 0, 24)
DenyBar.Position = UDim2.new(0, 7, 1, -30)
DenyBar.BorderSizePixel = 0
DenyBar.TextSize = 10
DenyBar.TextTruncate = Enum.TextTruncate.AtEnd
DenyBar.Parent = LockWrapper
Instance.new("UICorner", DenyBar).CornerRadius = UDim.new(0, 7)
registerText(DenyBar)

local function refreshGameLockUI()
	isLockedGame = (game.PlaceId == CFG.LockedPlaceId)
	local lockAccent = isLockedGame and Color3.fromRGB(122, 210, 158) or Color3.fromRGB(226, 126, 134)

	LockWrapper.BackgroundColor3 = isLockedGame and Color3.fromRGB(26, 46, 37) or Color3.fromRGB(46, 26, 30)
	lockStroke.Color = lockAccent
	LockHeader.BackgroundColor3 = isLockedGame and Color3.fromRGB(22, 39, 32) or Color3.fromRGB(38, 22, 25)

	if isLoadingScript then
		GameTitleLbl.Text = "⏳ Carregando " .. CFG.LockedGameName .. "..."
		GameIdLbl.Text = "Baixando e iniciando VortexHub Bendy..."
	else
		GameTitleLbl.Text = (isLockedGame and "▶️ " or "🔒 ") .. "VortexHub • " .. CFG.LockedGameName
		GameIdLbl.Text = isLockedGame
			and ("Liberado • Clique p/ Carregar (ID " .. tostring(CFG.LockedPlaceId) .. ")")
			or ("Bloqueado • Requer ID " .. tostring(CFG.LockedPlaceId))
	end
	GameIdLbl.TextColor3 = lockAccent

	PadlockBadge.BackgroundColor3 = isLockedGame and Color3.fromRGB(36, 82, 58) or Color3.fromRGB(92, 38, 44)
	pbStroke.Color = lockAccent
	PadlockIcon.Text = isLockedGame and "▶️" or "🔐"

	DenyBar.BackgroundColor3 = isLockedGame and Color3.fromRGB(30, 58, 45) or Color3.fromRGB(58, 28, 33)
	DenyBar.Text = isLockedGame
		and ("✅ Toque aqui para carregar o script de Bendy and the Ink Machine!")
		or ("⚠️ Acesso negado: só funciona no jogo " .. tostring(CFG.LockedPlaceId) .. "!")
	DenyBar.TextColor3 = isLockedGame and Color3.fromRGB(168, 232, 194) or Color3.fromRGB(242, 176, 180)
	SubLbl.Text = "PlaceId atual: " .. tostring(game.PlaceId) .. " • " .. activeFont.Label
end

refreshGameLockUI()

-- =========================================================
-- FUNÇÕES DE CARREGAMENTO (UNIVERSAL & BENDY)
-- =========================================================
local function executeScriptCandidates(candidateUrls, successTitle, successMsg)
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
						showToast(successTitle, successMsg, false)
						task.delay(0.35, function()
							pcall(function() SG:Destroy() end)
						end)
						return true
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

	return false, lastError
end

local function loadUniversalScript()
	if isLoadingScript then return end
	isLoadingScript = true
	UnivBtn.Text = "⏳  Carregando VortexHub (Universal)..."
	UnivBtn.Active = false
	refreshGameLockUI()

	local candidateUrls = {
		CFG.UniversalUrl,
		"https://raw.githubusercontent.com/soygui/VortexHub/main/VortexHubUniversal.lua",
		"https://raw.githubusercontent.com/soygui/VortexHub/refs/heads/main/VortexHubUniversal.lua",
		"https://raw.githubusercontent.com/soygui/VortexHub/master/VortexHubUniversal.lua"
	}

	local ok, lastError = executeScriptCandidates(
		candidateUrls,
		"Universal Carregado",
		"VortexHub Universal iniciado com sucesso!"
	)

	isLoadingScript = false
	UnivBtn.Active = true
	UnivBtn.Text = "🌐  Carregar VortexHub (Universal)"
	refreshGameLockUI()

	if not ok then
		showToast("Falha ao Carregar", lastError, true)
	end
end

local function loadBendyScript()
	if isLoadingScript then return end
	refreshGameLockUI()

	if not isLockedGame then
		showToast(
			"Cadeado Ativo",
			"Entre no jogo " .. CFG.LockedGameName .. " (" .. tostring(CFG.LockedPlaceId) .. ") primeiro!",
			true
		)
		return
	end

	isLoadingScript = true
	UnivBtn.Active = false
	refreshGameLockUI()

	local candidateUrls = {
		CFG.BendyUrl,
		"https://raw.githubusercontent.com/soygui/VortexHub/main/VortexHubBendy.lua",
		"https://raw.githubusercontent.com/soygui/VortexHub/refs/heads/main/VortexHubBendy.lua",
		"https://raw.githubusercontent.com/soygui/VortexHub/master/VortexHubBendy.lua",
		"https://raw.githubusercontent.com/soygui/VortexHub/refs/heads/main/BendyAndTheInkMachine.lua",
		"https://raw.githubusercontent.com/soygui/VortexHub/main/BendyAndTheInkMachine.lua"
	}

	local ok, lastError = executeScriptCandidates(
		candidateUrls,
		"Bendy Carregado",
		"VortexHub (" .. CFG.LockedGameName .. ") iniciado!"
	)

	isLoadingScript = false
	UnivBtn.Active = true
	refreshGameLockUI()

	if not ok then
		showToast("Falha ao Carregar Bendy", lastError, true)
	end
end

local LockClickBtn = Instance.new("TextButton")
LockClickBtn.Size = UDim2.new(1, 0, 1, 0)
LockClickBtn.BackgroundTransparency = 1
LockClickBtn.Text = ""
LockClickBtn.ZIndex = 3
LockClickBtn.Parent = LockWrapper

LockClickBtn.MouseButton1Click:Connect(loadBendyScript)
UnivBtn.MouseButton1Click:Connect(loadUniversalScript)

-- 4. Botão Fechar Loader (Fixo na parte inferior)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(1, -24, 0, 36)
CloseBtn.Position = UDim2.new(0, 12, 1, -46)
CloseBtn.BackgroundColor3 = Color3.fromRGB(38, 41, 50)
CloseBtn.Text = "✕  Fechar Loader da VórtexHub"
CloseBtn.TextColor3 = Color3.fromRGB(232, 142, 148)
CloseBtn.TextSize = 12
CloseBtn.Parent = Card
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 10)
local clStroke = Instance.new("UIStroke", CloseBtn)
clStroke.Color = Color3.fromRGB(72, 80, 98)
clStroke.Thickness = 1
registerText(CloseBtn)

CloseBtn.MouseButton1Click:Connect(function()
	pcall(function() SG:Destroy() end)
end)

-- =========================================================
-- MINI MENU DE CONFIGURAÇÕES (4 BOTÕES) + ESPAÇO LIVRE À DIREITA
-- =========================================================
local SettingsMenu = Instance.new("Frame")
SettingsMenu.Name = "SettingsMiniMenu"
SettingsMenu.Size = UDim2.new(0, 196, 0, 206)
SettingsMenu.Position = UDim2.new(1, -208, 0, 64)
SettingsMenu.BackgroundColor3 = activeTheme.HeaderBg
SettingsMenu.BorderSizePixel = 0
SettingsMenu.Visible = false
SettingsMenu.ZIndex = 40
SettingsMenu.Parent = Card
Instance.new("UICorner", SettingsMenu).CornerRadius = UDim.new(0, 12)
local smStroke = Instance.new("UIStroke", SettingsMenu)
smStroke.Color = activeTheme.Accent
smStroke.Thickness = 1.3

local smTitle = Instance.new("TextLabel")
smTitle.Size = UDim2.new(1, -14, 0, 22)
smTitle.Position = UDim2.new(0, 8, 0, 4)
smTitle.BackgroundTransparency = 1
smTitle.Text = "⚙️ Config • Auto-Save"
smTitle.TextColor3 = activeTheme.Accent
smTitle.TextSize = 11
smTitle.TextTruncate = Enum.TextTruncate.AtEnd
smTitle.TextXAlignment = Enum.TextXAlignment.Left
smTitle.ZIndex = 41
smTitle.Parent = SettingsMenu
registerText(smTitle)

local function makeSubMenuBtn(parent, yPos, text, accentCol)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -14, 0, 38)
	b.Position = UDim2.new(0, 7, 0, yPos)
	b.BackgroundColor3 = activeTheme.Surface
	b.Text = text
	b.TextColor3 = Color3.fromRGB(246, 248, 252)
	b.TextSize = 11
	b.TextTruncate = Enum.TextTruncate.AtEnd
	b.ZIndex = 41
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local s = Instance.new("UIStroke", b)
	s.Color = accentCol or Color3.fromRGB(78, 86, 106)
	s.Thickness = 1
	registerText(b)
	return b, s
end

-- Botão 1: Verificar Novamente
local VerifyAgainBtn, verifyStroke = makeSubMenuBtn(SettingsMenu, 30, "🔍  Verificar Novamente", Color3.fromRGB(122, 210, 158))

-- Botão 2: Personalizador De Fontes
local FontCustomizerBtn, fontBtnStroke = makeSubMenuBtn(SettingsMenu, 72, "🔤  Personalizador De Fontes", activeTheme.Secondary)

-- Botão 3: Cor do Menu
local ColorCustomizerBtn, colorBtnStroke = makeSubMenuBtn(SettingsMenu, 114, "🎨  Cor do Menu", activeTheme.Accent)

-- Botão 4: Animações Do Loader
local AnimMenuBtn, animBtnStroke = makeSubMenuBtn(SettingsMenu, 156, "🎬  Animações Do Loader", Color3.fromRGB(154, 208, 232))

-- Submenu: Animações Do Loader (cores claras e legíveis)
local AnimSubMenu = Instance.new("Frame")
AnimSubMenu.Name = "LoaderAnimationsSubMenu"
AnimSubMenu.Size = UDim2.new(0, 196, 0, 116)
AnimSubMenu.Position = UDim2.new(1, -208, 0, 64)
AnimSubMenu.BackgroundColor3 = activeTheme.HeaderBg
AnimSubMenu.BorderSizePixel = 0
AnimSubMenu.Visible = false
AnimSubMenu.ZIndex = 55
AnimSubMenu.Parent = Card
Instance.new("UICorner", AnimSubMenu).CornerRadius = UDim.new(0, 12)
local animMenuStroke = Instance.new("UIStroke", AnimSubMenu)
animMenuStroke.Color = activeTheme.Secondary
animMenuStroke.Thickness = 1.3

local animTitle = Instance.new("TextLabel")
animTitle.Size = UDim2.new(1, -34, 0, 24)
animTitle.Position = UDim2.new(0, 10, 0, 4)
animTitle.BackgroundTransparency = 1
animTitle.Text = "🎬 Animações Do Loader"
animTitle.TextColor3 = Color3.fromRGB(248, 250, 252)
animTitle.TextSize = 11
animTitle.TextTruncate = Enum.TextTruncate.AtEnd
animTitle.TextXAlignment = Enum.TextXAlignment.Left
animTitle.ZIndex = 56
animTitle.Parent = AnimSubMenu
registerText(animTitle)

local animCloseBtn = Instance.new("TextButton")
animCloseBtn.Size = UDim2.new(0, 22, 0, 22)
animCloseBtn.Position = UDim2.new(1, -28, 0, 5)
animCloseBtn.BackgroundColor3 = Color3.fromRGB(58, 38, 43)
animCloseBtn.Text = "✕"
animCloseBtn.TextColor3 = Color3.fromRGB(244, 178, 184)
animCloseBtn.TextSize = 11
animCloseBtn.ZIndex = 57
animCloseBtn.Parent = AnimSubMenu
Instance.new("UICorner", animCloseBtn).CornerRadius = UDim.new(0, 6)
registerText(animCloseBtn)

local ToggleShiftBtn = Instance.new("TextButton")
ToggleShiftBtn.Size = UDim2.new(1, -14, 0, 36)
ToggleShiftBtn.Position = UDim2.new(0, 7, 0, 34)
ToggleShiftBtn.Text = ""
ToggleShiftBtn.TextSize = 10
ToggleShiftBtn.TextTruncate = Enum.TextTruncate.AtEnd
ToggleShiftBtn.ZIndex = 56
ToggleShiftBtn.Parent = AnimSubMenu
Instance.new("UICorner", ToggleShiftBtn).CornerRadius = UDim.new(0, 8)
local shiftBtnStroke = Instance.new("UIStroke", ToggleShiftBtn)
shiftBtnStroke.Thickness = 1.3
registerText(ToggleShiftBtn)

local ResetShiftBtn = Instance.new("TextButton")
ResetShiftBtn.Size = UDim2.new(1, -14, 0, 30)
ResetShiftBtn.Position = UDim2.new(0, 7, 0, 76)
ResetShiftBtn.BackgroundColor3 = Color3.fromRGB(52, 60, 76)
ResetShiftBtn.Text = "↩️  Centralizar InfoCard/YouTube"
ResetShiftBtn.TextColor3 = Color3.fromRGB(238, 242, 248)
ResetShiftBtn.TextSize = 10
ResetShiftBtn.TextTruncate = Enum.TextTruncate.AtEnd
ResetShiftBtn.ZIndex = 56
ResetShiftBtn.Parent = AnimSubMenu
Instance.new("UICorner", ResetShiftBtn).CornerRadius = UDim.new(0, 7)
local resetBtnStroke = Instance.new("UIStroke", ResetShiftBtn)
resetBtnStroke.Color = Color3.fromRGB(118, 130, 152)
resetBtnStroke.Thickness = 1
registerText(ResetShiftBtn)

-- Posicionamento direto (sem animação), deixando espaço vago na direita para o menu
local function applyBodyPositionImmediate()
	if SettingsMenu.Visible and shiftLeftEnabled then
		Body.Position = UDim2.new(0, 12, 0, 64)
		Body.Size = UDim2.new(0, 276, 1, -142)
	else
		Body.Position = UDim2.new(0, 12, 0, 64)
		Body.Size = UDim2.new(1, -24, 1, -142)
	end
end

local function refreshShiftToggleUI()
	if shiftLeftEnabled then
		ToggleShiftBtn.BackgroundColor3 = Color3.fromRGB(36, 74, 54)
		ToggleShiftBtn.Text = "Mover p/ Esquerda: LIGADO"
		ToggleShiftBtn.TextColor3 = Color3.fromRGB(214, 250, 228)
		shiftBtnStroke.Color = Color3.fromRGB(122, 210, 158)
	else
		ToggleShiftBtn.BackgroundColor3 = Color3.fromRGB(58, 64, 78)
		ToggleShiftBtn.Text = "Mover p/ Esquerda: DESLIGADO"
		ToggleShiftBtn.TextColor3 = Color3.fromRGB(242, 245, 250)
		shiftBtnStroke.Color = Color3.fromRGB(168, 178, 196)
	end
	applyBodyPositionImmediate()
end

refreshShiftToggleUI()

ToggleShiftBtn.MouseButton1Click:Connect(function()
	shiftLeftEnabled = not shiftLeftEnabled
	savedData.ShiftLeftOnSettings = shiftLeftEnabled
	persistAutoSave()
	refreshShiftToggleUI()
	showToast(
		"Animações Do Loader",
		shiftLeftEnabled and "Deslocamento para a esquerda ativado (Auto-Save)." or "Deslocamento para a esquerda desativado (Auto-Save).",
		false
	)
end)

ResetShiftBtn.MouseButton1Click:Connect(function()
	shiftLeftEnabled = false
	savedData.ShiftLeftOnSettings = false
	persistAutoSave()
	refreshShiftToggleUI()
	showToast("Posição Restaurada", "InfoCard e YouTube mantidos na posição padrão.", false)
end)

-- =========================================================
-- MENUS HORIZONTAIS (↔️): FONTES E CORES (SUAVES E LEGÍVEIS)
-- =========================================================
local function createHorizontalPicker(name, titleText, borderColor)
	local Bar = Instance.new("Frame")
	Bar.Name = name
	Bar.Size = UDim2.new(1, -24, 0, 68)
	Bar.Position = UDim2.new(0, 12, 1, -120)
	Bar.BackgroundColor3 = activeTheme.Surface
	Bar.BorderSizePixel = 0
	Bar.Visible = false
	Bar.ZIndex = 65
	Bar.Parent = Card
	Instance.new("UICorner", Bar).CornerRadius = UDim.new(0, 11)

	local st = Instance.new("UIStroke", Bar)
	st.Color = borderColor
	st.Thickness = 1.2

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 124, 1, -12)
	lbl.Position = UDim2.new(0, 10, 0, 6)
	lbl.BackgroundTransparency = 1
	lbl.Text = titleText
	lbl.TextColor3 = Color3.fromRGB(244, 247, 252)
	lbl.TextSize = 11
	lbl.TextWrapped = true
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 66
	lbl.Parent = Bar
	registerText(lbl)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 24, 0, 24)
	closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
	closeBtn.BackgroundColor3 = Color3.fromRGB(58, 38, 43)
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = Color3.fromRGB(244, 178, 184)
	closeBtn.TextSize = 11
	closeBtn.ZIndex = 67
	closeBtn.Parent = Bar
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
	registerText(closeBtn)

	local Scroll = Instance.new("ScrollingFrame")
	Scroll.Size = UDim2.new(1, -168, 1, -10)
	Scroll.Position = UDim2.new(0, 134, 0, 5)
	Scroll.BackgroundTransparency = 1
	Scroll.ScrollBarThickness = 3
	Scroll.ScrollingDirection = Enum.ScrollingDirection.X
	Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	Scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	Scroll.ZIndex = 66
	Scroll.Parent = Bar

	local Layout = Instance.new("UIListLayout", Scroll)
	Layout.FillDirection = Enum.FillDirection.Horizontal
	Layout.Padding = UDim.new(0, 6)
	Layout.VerticalAlignment = Enum.VerticalAlignment.Center

	return Bar, st, lbl, closeBtn, Scroll
end

local FontBar, fmStroke, fmTop, fmClose, FontScroll = createHorizontalPicker(
	"FontHorizontalBar",
	"🔤 Fontes ↔️\n(Auto-Save)",
	activeTheme.Secondary
)

local ColorBar, cmStroke, cmTop, cmClose, ColorScroll = createHorizontalPicker(
	"ColorHorizontalBar",
	"🎨 Cores ↔️\n(Auto-Save)",
	activeTheme.Accent
)

local function applyFontChoice(fontItem, shouldSave)
	activeFont = fontItem
	savedData.FontLabel = fontItem.Label
	for _, obj in ipairs(textRegistry) do
		if obj and obj.Parent then
			obj.Font = activeFont.Font
		end
	end
	refreshGameLockUI()
	if shouldSave then
		persistAutoSave()
		showToast("Fonte Salva (Auto-Save)", "Letra: " .. fontItem.Label, false)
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
	verifyStroke.Color = Color3.fromRGB(122, 210, 158)
	fontBtnStroke.Color = activeTheme.Secondary
	colorBtnStroke.Color = activeTheme.Accent

	AnimSubMenu.BackgroundColor3 = activeTheme.HeaderBg
	animMenuStroke.Color = activeTheme.Secondary

	FontBar.BackgroundColor3 = activeTheme.Surface
	fmStroke.Color = activeTheme.Secondary
	ColorBar.BackgroundColor3 = activeTheme.Surface
	cmStroke.Color = activeTheme.Accent

	for _, b in ipairs({ VerifyAgainBtn, FontCustomizerBtn, ColorCustomizerBtn, AnimMenuBtn }) do
		b.BackgroundColor3 = activeTheme.Surface
	end

	if shouldSave then
		persistAutoSave()
		showToast("Cor Salva (Auto-Save)", "Tema: " .. themeItem.Name, false)
	end
end

-- Botões horizontais de fontes (8 opções)
for _, fItem in ipairs(FONTS) do
	local fb = Instance.new("TextButton")
	fb.Size = UDim2.new(0, 112, 0, 42)
	fb.BackgroundColor3 = activeTheme.HeaderBg
	fb.Text = fItem.Label
	fb.TextColor3 = Color3.fromRGB(242, 246, 250)
	fb.Font = fItem.Font
	fb.TextSize = 11
	fb.TextTruncate = Enum.TextTruncate.AtEnd
	fb.ZIndex = 67
	fb.Parent = FontScroll
	Instance.new("UICorner", fb).CornerRadius = UDim.new(0, 8)
	local s = Instance.new("UIStroke", fb)
	s.Color = (fItem.Label == activeFont.Label) and activeTheme.Secondary or Color3.fromRGB(82, 92, 112)
	s.Thickness = (fItem.Label == activeFont.Label) and 1.5 or 1

	fb.MouseButton1Click:Connect(function()
		for _, child in ipairs(FontScroll:GetChildren()) do
			if child:IsA("TextButton") then
				local st = child:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = Color3.fromRGB(82, 92, 112)
					st.Thickness = 1
				end
			end
		end
		s.Color = activeTheme.Secondary
		s.Thickness = 1.5
		applyFontChoice(fItem, true)
	end)
end

-- Botões horizontais de cores (8 opções suaves)
for _, tItem in ipairs(THEMES) do
	local tb = Instance.new("TextButton")
	tb.Size = UDim2.new(0, 108, 0, 42)
	tb.BackgroundColor3 = tItem.Surface
	tb.Text = "● " .. tItem.Name
	tb.TextColor3 = tItem.Accent
	tb.Font = activeFont.Font
	tb.TextSize = 11
	tb.TextTruncate = Enum.TextTruncate.AtEnd
	tb.ZIndex = 67
	tb.Parent = ColorScroll
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 8)
	local s = Instance.new("UIStroke", tb)
	s.Color = tItem.Accent
	s.Thickness = (tItem.Name == activeTheme.Name) and 1.6 or 1

	tb.MouseButton1Click:Connect(function()
		for _, child in ipairs(ColorScroll:GetChildren()) do
			if child:IsA("TextButton") then
				local st = child:FindFirstChildOfClass("UIStroke")
				if st then
					st.Thickness = 1
				end
			end
		end
		s.Thickness = 1.6
		applyThemeChoice(tItem, true)
	end)
end

-- Ações dos botões do menu de configurações
GearBtn.MouseButton1Click:Connect(function()
	local nextState = not SettingsMenu.Visible
	SettingsMenu.Visible = nextState
	if not nextState then
		AnimSubMenu.Visible = false
		FontBar.Visible = false
		ColorBar.Visible = false
	end
	applyBodyPositionImmediate()
end)

VerifyAgainBtn.MouseButton1Click:Connect(function()
	SettingsMenu.Visible = false
	AnimSubMenu.Visible = false
	FontBar.Visible = false
	ColorBar.Visible = false
	applyBodyPositionImmediate()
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
	AnimSubMenu.Visible = false
	ColorBar.Visible = false
	FontBar.Visible = not FontBar.Visible
end)

ColorCustomizerBtn.MouseButton1Click:Connect(function()
	AnimSubMenu.Visible = false
	FontBar.Visible = false
	ColorBar.Visible = not ColorBar.Visible
end)

AnimMenuBtn.MouseButton1Click:Connect(function()
	FontBar.Visible = false
	ColorBar.Visible = false
	AnimSubMenu.Visible = not AnimSubMenu.Visible
end)

animCloseBtn.MouseButton1Click:Connect(function()
	AnimSubMenu.Visible = false
end)

fmClose.MouseButton1Click:Connect(function()
	FontBar.Visible = false
end)

cmClose.MouseButton1Click:Connect(function()
	ColorBar.Visible = false
end)

-- Aplica tema e fonte salvos na inicialização
applyFontChoice(activeFont, false)
applyThemeChoice(activeTheme, false)
applyBodyPositionImmediate()
