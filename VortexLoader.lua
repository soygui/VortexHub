local CG = game:GetService("CoreGui")
local P = game:GetService("Players")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local LP = P.LocalPlayer
local TP = (type(gethui) == "function" and gethui()) or CG

if TP:FindFirstChild("VortexHubLoaderGui") then
	TP.VortexHubLoaderGui:Destroy()
end

-- CONFIGURAÇÕES DO LOADER E DO CADEADO
local CFG = {
	HubName = "Vórtex Hub",
	Subtitle = "Loader Principal • V18",
	Creator = "Silent_Feio",
	YouTubeHandle = "Soy_Gui_Oficial",
	YouTubeUrl = "https://www.youtube.com/@soy_Gui",
	UniversalUrl = "https://raw.githubusercontent.com/soygui/VortexHub/main/VortexHubUniversal.lua",
	UniversalFallbackCode = "",
	LockedGameName = "Bendy and the Ink Machine",
	LockedPlaceId = 4850588087,
	LockedGameUrl = "https://raw.githubusercontent.com/soygui/VortexHub/main/VortexHubBendy.lua",
	LockedGameFallbackCode = "",
	Accent = Color3.fromRGB(250, 204, 21),
	Secondary = Color3.fromRGB(56, 189, 248),
}

local isLockedGame = (game.PlaceId == CFG.LockedPlaceId)
local isLoadingUniversal = false
local isLoadingLocked = false

local SG = Instance.new("ScreenGui")
SG.Name = "VortexHubLoaderGui"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = TP

local connections = {}
local function trackConn(conn)
	table.insert(connections, conn)
	return conn
end

trackConn(SG.Destroying:Connect(function()
	for _, conn in ipairs(connections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(connections)
end))

-- Toast de aviso rápido dentro do Loader
local function showToast(title, msg, isErr)
	if not SG.Parent then
		return
	end

	local Toast = Instance.new("Frame")
	Toast.Name = "LoaderToast"
	Toast.Size = UDim2.new(0, 310, 0, 58)
	Toast.Position = UDim2.new(1, 20, 1, -76)
	Toast.BackgroundColor3 = Color3.fromRGB(20, 22, 29)
	Toast.BorderSizePixel = 0
	Toast.ZIndex = 20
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
	bar.ZIndex = 21
	bar.Parent = Toast
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 10)

	local ic = Instance.new("TextLabel")
	ic.Size = UDim2.new(0, 34, 1, 0)
	ic.Position = UDim2.new(0, 8, 0, 0)
	ic.BackgroundTransparency = 1
	ic.Text = isErr and "⛔" or "✅"
	ic.TextSize = 20
	ic.ZIndex = 21
	ic.Parent = Toast

	local t1 = Instance.new("TextLabel")
	t1.Size = UDim2.new(1, -52, 0, 20)
	t1.Position = UDim2.new(0, 46, 0, 8)
	t1.BackgroundTransparency = 1
	t1.Text = title
	t1.TextColor3 = col
	t1.Font = Enum.Font.GothamBold
	t1.TextSize = 13
	t1.TextXAlignment = Enum.TextXAlignment.Left
	t1.ZIndex = 21
	t1.Parent = Toast

	local t2 = Instance.new("TextLabel")
	t2.Size = UDim2.new(1, -52, 0, 20)
	t2.Position = UDim2.new(0, 46, 0, 28)
	t2.BackgroundTransparency = 1
	t2.Text = tostring(msg)
	t2.TextColor3 = Color3.fromRGB(226, 232, 240)
	t2.Font = Enum.Font.Gotham
	t2.TextSize = 11
	t2.TextTruncate = Enum.TextTruncate.AtEnd
	t2.TextXAlignment = Enum.TextXAlignment.Left
	t2.ZIndex = 21
	t2.Parent = Toast

	TS:Create(Toast, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -326, 1, -76),
	}):Play()

	task.delay(3.2, function()
		if Toast and Toast.Parent then
			local out = TS:Create(Toast, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(1, 20, 1, -76),
			})
			out:Play()
			out.Completed:Once(function()
				if Toast and Toast.Parent then
					Toast:Destroy()
				end
			end)
		end
	end)
end

-- Cartão principal do Loader
local Card = Instance.new("Frame")
Card.Name = "LoaderCard"
Card.Size = UDim2.new(0, 440, 0, 398)
Card.Position = UDim2.new(0.5, -220, 0.5, -199)
Card.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
Card.BorderSizePixel = 0
Card.Active = true
Card.ClipsDescendants = true
Card.Parent = SG
Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 16)

local CardStroke = Instance.new("UIStroke", Card)
CardStroke.Color = CFG.Accent
CardStroke.Thickness = 1.6
CardStroke.Transparency = 0.15

local GradBg = Instance.new("UIGradient", Card)
GradBg.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 25, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 15, 21)),
})
GradBg.Rotation = 135

-- Arrastar janela (Mouse e Touch) com limpeza de conexões
do
	local dragging = false
	local dragStart = nil
	local startPos = nil

	trackConn(Card.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Card.Position
		end
	end))

	trackConn(UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	trackConn(UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and dragStart and startPos then
			local delta = input.Position - dragStart
			Card.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))
end

-- Cabeçalho
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 56)
Header.BackgroundColor3 = Color3.fromRGB(24, 27, 37)
Header.BorderSizePixel = 0
Header.Parent = Card
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 16)

local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.new(0, 38, 0, 38)
LogoBadge.Position = UDim2.new(0, 14, 0.5, -19)
LogoBadge.BackgroundColor3 = Color3.fromRGB(38, 34, 16)
LogoBadge.BorderSizePixel = 0
LogoBadge.Parent = Header
Instance.new("UICorner", LogoBadge).CornerRadius = UDim.new(0, 10)
local lbStroke = Instance.new("UIStroke", LogoBadge)
lbStroke.Color = CFG.Accent
lbStroke.Thickness = 1.3

local LogoIcon = Instance.new("TextLabel")
LogoIcon.Size = UDim2.new(1, 0, 1, 0)
LogoIcon.BackgroundTransparency = 1
LogoIcon.Text = "⚡"
LogoIcon.TextColor3 = CFG.Accent
LogoIcon.Font = Enum.Font.GothamBlack
LogoIcon.TextSize = 20
LogoIcon.Parent = LogoBadge

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -110, 0, 22)
TitleLbl.Position = UDim2.new(0, 62, 0, 9)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = CFG.HubName .. " — " .. CFG.Subtitle
TitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = Header

local SubLbl = Instance.new("TextLabel")
SubLbl.Size = UDim2.new(1, -110, 0, 16)
SubLbl.Position = UDim2.new(0, 62, 0, 30)
SubLbl.BackgroundTransparency = 1
SubLbl.Text = "PlaceId atual: " .. tostring(game.PlaceId)
SubLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
SubLbl.Font = Enum.Font.Gotham
SubLbl.TextSize = 11
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.Parent = Header

local GearBtn = Instance.new("TextButton")
GearBtn.Size = UDim2.new(0, 34, 0, 34)
GearBtn.Position = UDim2.new(1, -46, 0.5, -17)
GearBtn.BackgroundColor3 = Color3.fromRGB(35, 39, 52)
GearBtn.Text = "⚙️"
GearBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
GearBtn.Font = Enum.Font.GothamBold
GearBtn.TextSize = 16
GearBtn.Parent = Header
Instance.new("UICorner", GearBtn).CornerRadius = UDim.new(0, 8)

trackConn(GearBtn.MouseButton1Click:Connect(function()
	local playerName = LP and LP.Name or "Desconhecido"
	showToast("Status do Loader", playerName .. " • PlaceId: " .. tostring(game.PlaceId), false)
end))

-- Corpo principal
local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, -28, 1, -72)
Body.Position = UDim2.new(0, 14, 0, 64)
Body.BackgroundTransparency = 1
Body.Parent = Card

local BodyList = Instance.new("UIListLayout", Body)
BodyList.Padding = UDim.new(0, 10)
BodyList.HorizontalAlignment = Enum.HorizontalAlignment.Center
BodyList.SortOrder = Enum.SortOrder.LayoutOrder

-- 1. Cartão de Criador & Canal
local InfoCard = Instance.new("Frame")
InfoCard.Size = UDim2.new(1, 0, 0, 74)
InfoCard.BackgroundColor3 = Color3.fromRGB(25, 29, 40)
InfoCard.BorderSizePixel = 0
InfoCard.LayoutOrder = 1
InfoCard.Parent = Body
Instance.new("UICorner", InfoCard).CornerRadius = UDim.new(0, 12)
local infoStroke = Instance.new("UIStroke", InfoCard)
infoStroke.Color = Color3.fromRGB(45, 52, 70)
infoStroke.Thickness = 1

local CreatorRow = Instance.new("TextLabel")
CreatorRow.Size = UDim2.new(1, -24, 0, 22)
CreatorRow.Position = UDim2.new(0, 14, 0, 10)
CreatorRow.BackgroundTransparency = 1
CreatorRow.RichText = true
CreatorRow.Text = "👑 <b>Criador:</b> <font color='#38BDF8'>" .. CFG.Creator .. "</font>"
CreatorRow.TextColor3 = Color3.fromRGB(226, 232, 240)
CreatorRow.Font = Enum.Font.Gotham
CreatorRow.TextSize = 13
CreatorRow.TextXAlignment = Enum.TextXAlignment.Left
CreatorRow.Parent = InfoCard

local YtBtn = Instance.new("TextButton")
YtBtn.Size = UDim2.new(1, -24, 0, 26)
YtBtn.Position = UDim2.new(0, 14, 0, 36)
YtBtn.BackgroundColor3 = Color3.fromRGB(34, 39, 54)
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
YtText.Font = Enum.Font.Gotham
YtText.TextSize = 12
YtText.TextTruncate = Enum.TextTruncate.AtEnd
YtText.TextXAlignment = Enum.TextXAlignment.Left
YtText.Parent = YtBtn

trackConn(YtBtn.MouseButton1Click:Connect(function()
	local clipFn = (type(setclipboard) == "function" and setclipboard)
		or (type(toclipboard) == "function" and toclipboard)

	if clipFn then
		local ok = pcall(clipFn, CFG.YouTubeUrl)
		if ok then
			showToast("Link Copiado!", "Canal @" .. CFG.YouTubeHandle .. " copiado.", false)
		else
			showToast("Aviso", "Falha ao copiar link para a área de transferência.", true)
		end
	else
		showToast("Aviso", "Seu executor não suporta copiar para a área de transferência.", true)
	end
end))

local function runLuaSource(sourceCode)
	if type(sourceCode) ~= "string" or sourceCode == "" then
		error("Código Lua vazio.")
	end
	local fn, compileErr = loadstring(sourceCode)
	if not fn then
		error("Erro de sintaxe no script: " .. tostring(compileErr))
	end
	return fn()
end

-- Função auxiliar para baixar e executar script remoto (com fallback local opcional)
local function executeRemoteUrl(url, fallbackCode)
	local hasValidUrl = (
		type(url) == "string"
		and url ~= ""
		and not string.find(url, "SEU_USUARIO", 1, true)
		and (string.sub(url, 1, 8) == "https://" or string.sub(url, 1, 7) == "http://")
	)

	if not hasValidUrl then
		if type(fallbackCode) == "string" and fallbackCode ~= "" then
			return runLuaSource(fallbackCode)
		end
		error("URL RAW inválida ou não configurada.")
	end

	local okHttp, sourceCode = pcall(function()
		return game:HttpGet(url)
	end)

	if not okHttp then
		if type(fallbackCode) == "string" and fallbackCode ~= "" then
			return runLuaSource(fallbackCode)
		end
		error("HttpGet falhou (verifique se o link RAW existe no GitHub): " .. tostring(sourceCode))
	end

	if type(sourceCode) ~= "string" or sourceCode == "" or string.sub(sourceCode, 1, 1) == "<" then
		if type(fallbackCode) == "string" and fallbackCode ~= "" then
			return runLuaSource(fallbackCode)
		end
		error("O link não retornou um código Lua válido (verifique o link RAW).")
	end

	return runLuaSource(sourceCode)
end

-- 2. Botão Principal: Carregar VortexHub (Universal)
local UnivBtn = Instance.new("TextButton")
UnivBtn.Size = UDim2.new(1, 0, 0, 44)
UnivBtn.BackgroundColor3 = Color3.fromRGB(30, 58, 95)
UnivBtn.Text = "🌐  Carregar VortexHub (Universal)"
UnivBtn.TextColor3 = Color3.fromRGB(224, 242, 254)
UnivBtn.Font = Enum.Font.GothamBold
UnivBtn.TextSize = 13
UnivBtn.LayoutOrder = 2
UnivBtn.Parent = Body
Instance.new("UICorner", UnivBtn).CornerRadius = UDim.new(0, 10)
local univStroke = Instance.new("UIStroke", UnivBtn)
univStroke.Color = CFG.Secondary
univStroke.Thickness = 1.3

trackConn(UnivBtn.MouseButton1Click:Connect(function()
	if isLoadingUniversal then
		return
	end
	isLoadingUniversal = true
	UnivBtn.Text = "⏳  Carregando VortexHub (Universal)..."

	local ok, err = pcall(function()
		executeRemoteUrl(CFG.UniversalUrl, CFG.UniversalFallbackCode)
	end)

	if ok then
		showToast("Universal Carregado", "VortexHub Universal iniciado com sucesso!", false)
		task.delay(0.4, function()
			if SG and SG.Parent then
				SG:Destroy()
			end
		end)
	else
		isLoadingUniversal = false
		UnivBtn.Text = "🌐  Carregar VortexHub (Universal)"
		showToast("Falha ao Carregar", tostring(err), true)
	end
end))

-- 3. Sistema de Cadeado (Card Destacado + Badge + Aviso)
local LockWrapper = Instance.new("Frame")
LockWrapper.Size = UDim2.new(1, 0, 0, 96)
LockWrapper.BackgroundColor3 = isLockedGame and Color3.fromRGB(20, 46, 36) or Color3.fromRGB(46, 20, 26)
LockWrapper.BorderSizePixel = 0
LockWrapper.LayoutOrder = 3
LockWrapper.Parent = Body
Instance.new("UICorner", LockWrapper).CornerRadius = UDim.new(0, 12)

local lockAccent = isLockedGame and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
local lockStroke = Instance.new("UIStroke", LockWrapper)
lockStroke.Color = lockAccent
lockStroke.Thickness = 1.5

local LockHeader = Instance.new("Frame")
LockHeader.Size = UDim2.new(1, -16, 0, 48)
LockHeader.Position = UDim2.new(0, 8, 0, 8)
LockHeader.BackgroundColor3 = isLockedGame and Color3.fromRGB(16, 36, 29) or Color3.fromRGB(34, 15, 20)
LockHeader.BorderSizePixel = 0
LockHeader.Parent = LockWrapper
Instance.new("UICorner", LockHeader).CornerRadius = UDim.new(0, 9)

local GameTitleLbl = Instance.new("TextLabel")
GameTitleLbl.Size = UDim2.new(1, -68, 0, 20)
GameTitleLbl.Position = UDim2.new(0, 12, 0, 5)
GameTitleLbl.BackgroundTransparency = 1
GameTitleLbl.Text = (isLockedGame and "🔓 " or "🔒 ") .. CFG.LockedGameName
GameTitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
GameTitleLbl.Font = Enum.Font.GothamBold
GameTitleLbl.TextSize = 12
GameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
GameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
GameTitleLbl.Parent = LockHeader

local GameIdLbl = Instance.new("TextLabel")
GameIdLbl.Size = UDim2.new(1, -68, 0, 16)
GameIdLbl.Position = UDim2.new(0, 12, 0, 25)
GameIdLbl.BackgroundTransparency = 1
GameIdLbl.Text = isLockedGame
	and ("Liberado • ID " .. tostring(CFG.LockedPlaceId))
	or ("Bloqueado • Requer ID " .. tostring(CFG.LockedPlaceId))
GameIdLbl.TextColor3 = lockAccent
GameIdLbl.Font = Enum.Font.GothamBold
GameIdLbl.TextSize = 11
GameIdLbl.TextXAlignment = Enum.TextXAlignment.Left
GameIdLbl.Parent = LockHeader

local PadlockBadge = Instance.new("Frame")
PadlockBadge.Size = UDim2.new(0, 42, 0, 34)
PadlockBadge.Position = UDim2.new(1, -50, 0.5, -17)
PadlockBadge.BackgroundColor3 = isLockedGame and Color3.fromRGB(22, 101, 52) or Color3.fromRGB(127, 29, 29)
PadlockBadge.BorderSizePixel = 0
PadlockBadge.Parent = LockHeader
Instance.new("UICorner", PadlockBadge).CornerRadius = UDim.new(0, 8)
local pbStroke = Instance.new("UIStroke", PadlockBadge)
pbStroke.Color = lockAccent
pbStroke.Thickness = 1.3

local PadlockIcon = Instance.new("TextLabel")
PadlockIcon.Size = UDim2.new(1, 0, 1, 0)
PadlockIcon.BackgroundTransparency = 1
PadlockIcon.Text = isLockedGame and "🔓" or "🔐"
PadlockIcon.TextSize = 17
PadlockIcon.Parent = PadlockBadge

local DenyBar = Instance.new("TextLabel")
DenyBar.Size = UDim2.new(1, -16, 0, 26)
DenyBar.Position = UDim2.new(0, 8, 1, -34)
DenyBar.BackgroundColor3 = isLockedGame and Color3.fromRGB(22, 65, 48) or Color3.fromRGB(62, 18, 24)
DenyBar.BorderSizePixel = 0
DenyBar.Text = isLockedGame
	and ("✅ Acesso liberado! Toque para iniciar o modo " .. tostring(CFG.LockedPlaceId) .. ".")
	or ("⚠️ Acesso negado: este modo só funciona no jogo " .. tostring(CFG.LockedPlaceId) .. "!")
DenyBar.TextColor3 = isLockedGame and Color3.fromRGB(134, 239, 172) or Color3.fromRGB(252, 165, 165)
DenyBar.Font = Enum.Font.GothamBold
DenyBar.TextSize = 11
DenyBar.TextTruncate = Enum.TextTruncate.AtEnd
DenyBar.Parent = LockWrapper
Instance.new("UICorner", DenyBar).CornerRadius = UDim.new(0, 7)

local LockClickBtn = Instance.new("TextButton")
LockClickBtn.Size = UDim2.new(1, 0, 1, 0)
LockClickBtn.BackgroundTransparency = 1
LockClickBtn.Text = ""
LockClickBtn.ZIndex = 10
LockClickBtn.Parent = LockWrapper

trackConn(LockClickBtn.MouseButton1Click:Connect(function()
	if not isLockedGame then
		TS:Create(PadlockBadge, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(185, 28, 28) }):Play()
		task.delay(0.18, function()
			if PadlockBadge and PadlockBadge.Parent then
				TS:Create(PadlockBadge, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(127, 29, 29) }):Play()
			end
		end)
		showToast("Cadeado Ativo", "Entre no jogo " .. CFG.LockedGameName .. " (" .. tostring(CFG.LockedPlaceId) .. ") primeiro!", true)
		return
	end

	if isLoadingLocked then
		return
	end

	isLoadingLocked = true
	DenyBar.Text = "⏳ Carregando script de " .. CFG.LockedGameName .. "..."

	local ok, err = pcall(function()
		executeRemoteUrl(CFG.LockedGameUrl, CFG.LockedGameFallbackCode)
	end)

	if ok then
		showToast("Modo Carregado", CFG.LockedGameName .. " iniciado!", false)
		task.delay(0.4, function()
			if SG and SG.Parent then
				SG:Destroy()
			end
		end)
	else
		isLoadingLocked = false
		DenyBar.Text = "✅ Acesso liberado! Toque para iniciar o modo " .. tostring(CFG.LockedPlaceId) .. "."
		showToast("Falha ao Carregar", tostring(err), true)
	end
end))

-- 4. Botão Fechar Loader
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(1, 0, 0, 38)
CloseBtn.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
CloseBtn.Text = "✕  Fechar Loader da VórtexHub"
CloseBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.LayoutOrder = 4
CloseBtn.Parent = Body
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 10)
local clStroke = Instance.new("UIStroke", CloseBtn)
clStroke.Color = Color3.fromRGB(60, 65, 80)
clStroke.Thickness = 1

trackConn(CloseBtn.MouseButton1Click:Connect(function()
	if SG and SG.Parent then
		SG:Destroy()
	end
end))
