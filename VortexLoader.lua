local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer
local ProtectGui = (gethui and gethui()) or CoreGui

if ProtectGui:FindFirstChild("VortexLoaderGui") then
	ProtectGui.VortexLoaderGui:Destroy()
end

-- PlaceIds do jogo Bendy e a Máquina de Tinta (PvP)
local BENDY_PLACE_IDS = {
	[4850588087] = true,
}

local UNIVERSAL_URL = "https://raw.githubusercontent.com/soygui/VortexHub/main/VortexHubUniversal.lua"
local BENDY_URL = "https://raw.githubusercontent.com/soygui/VortexHub/main/VortexHubBendy.lua"

local function isInBendyGame()
	return tonumber(game.PlaceId) == 4850588087 or BENDY_PLACE_IDS[game.PlaceId] == true
end

local function loadRemoteScript(url, label)
	-- Trava de segurança direta para a versão do Bendy
	if url == BENDY_URL and not isInBendyGame() then
		warn("[VortexLoader] Bloqueado: você não está no jogo BENDY AND THE INK MACHINE (ID: 4850588087). PlaceId atual: " .. tostring(game.PlaceId))
		return
	end

	if ProtectGui:FindFirstChild("VortexLoaderGui") then
		ProtectGui.VortexLoaderGui:Destroy()
	end

	local ok, sourceOrErr = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or type(sourceOrErr) ~= "string" or #sourceOrErr == 0 then
		warn("[VortexLoader] Falha ao baixar (" .. tostring(label) .. "): " .. tostring(sourceOrErr))
		return
	end

	local fn, compileErr = loadstring(sourceOrErr)
	if not fn then
		warn("[VortexLoader] Erro de sintaxe em (" .. tostring(label) .. "): " .. tostring(compileErr))
		return
	end

	task.spawn(function()
		local runOk, runErr = pcall(fn)
		if not runOk then
			warn("[VortexLoader] Erro ao executar (" .. tostring(label) .. "): " .. tostring(runErr))
		end
	end)
end

-- Arquivo de Configuração do Loader (Auto-Save)
local LoaderFileName = "VortexLoader_Config.json"
local LoaderConfig = {
	Theme = "Orion",
	FontName = "Gotham",
	AutoDetectGame = false
}

local function saveLoaderConfig()
	pcall(function()
		if writefile then
			writefile(LoaderFileName, HttpService:JSONEncode(LoaderConfig))
		end
	end)
end

local function loadLoaderConfig()
	pcall(function()
		if readfile and isfile and isfile(LoaderFileName) then
			local success, data = pcall(function()
				return HttpService:JSONDecode(readfile(LoaderFileName))
			end)
			if success and type(data) == "table" then
				if data.Theme then LoaderConfig.Theme = data.Theme end
				if data.FontName then LoaderConfig.FontName = data.FontName end
				if type(data.AutoDetectGame) == "boolean" then
					LoaderConfig.AutoDetectGame = data.AutoDetectGame
				end
			end
		end
	end)
end
loadLoaderConfig()

local Themes = {
	Orion = {Main = Color3.fromRGB(20, 20, 26), Bar = Color3.fromRGB(28, 28, 36), Accent = Color3.fromRGB(52, 152, 219)},
	Vampiro = {Main = Color3.fromRGB(20, 10, 10), Bar = Color3.fromRGB(28, 15, 15), Accent = Color3.fromRGB(220, 50, 50)},
	Toxico = {Main = Color3.fromRGB(15, 25, 15), Bar = Color3.fromRGB(20, 35, 20), Accent = Color3.fromRGB(50, 220, 100)},
	Ametista = {Main = Color3.fromRGB(25, 18, 35), Bar = Color3.fromRGB(35, 25, 48), Accent = Color3.fromRGB(155, 89, 182)},
	Ouro = {Main = Color3.fromRGB(30, 28, 18), Bar = Color3.fromRGB(42, 38, 24), Accent = Color3.fromRGB(241, 196, 15)},
	Cyberpunk = {Main = Color3.fromRGB(18, 18, 25), Bar = Color3.fromRGB(25, 25, 35), Accent = Color3.fromRGB(255, 255, 0)}
}

local Fonts = {
	["Gotham"] = Enum.Font.GothamBold,
	["Code"] = Enum.Font.Code,
	["Cartoon"] = Enum.Font.FredokaOne,
	["SciFi"] = Enum.Font.SciFi
}

local currentThemeData = Themes[LoaderConfig.Theme] or Themes.Orion
local currentFontEnum = Fonts[LoaderConfig.FontName] or Enum.Font.GothamBold

local SG = Instance.new("ScreenGui", ProtectGui)
SG.Name = "VortexLoaderGui"
SG.ResetOnSpawn = false

-- Janela Principal
local MF = Instance.new("Frame", SG)
MF.Size = UDim2.new(0, 420, 0, 345)
MF.Position = UDim2.new(0.5, -210, 0.5, -172)
MF.BackgroundColor3 = currentThemeData.Main
MF.Active = true
MF.Draggable = true
Instance.new("UICorner", MF).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", MF)
stroke.Color = currentThemeData.Accent
stroke.Thickness = 1.5

-- Barra Superior / Título
local TB = Instance.new("Frame", MF)
TB.Size = UDim2.new(1, 0, 0, 42)
TB.BackgroundColor3 = currentThemeData.Bar
Instance.new("UICorner", TB).CornerRadius = UDim.new(0, 12)

-- Botão de Configurações
local ConfigBtn = Instance.new("TextButton", TB)
ConfigBtn.Size = UDim2.new(0, 32, 0, 32)
ConfigBtn.Position = UDim2.new(1, -40, 0.5, -16)
ConfigBtn.BackgroundTransparency = 1
ConfigBtn.Text = "⚙️"
ConfigBtn.TextSize = 15

local Ttl = Instance.new("TextLabel", TB)
Ttl.Size = UDim2.new(1, -55, 1, 0)
Ttl.Position = UDim2.new(0, 15, 0, 0)
Ttl.BackgroundTransparency = 1
Ttl.Text = string.format("⚡ <font color='#%s'>Vórtex Hub</font> — Loader Principal", currentThemeData.Accent:ToHex())
Ttl.TextColor3 = Color3.fromRGB(255, 255, 255)
Ttl.Font = currentFontEnum
Ttl.TextSize = 14
Ttl.RichText = true
Ttl.TextXAlignment = Enum.TextXAlignment.Left

-- Painel de Configurações
local SettingsPanel = Instance.new("ScrollingFrame", MF)
SettingsPanel.Size = UDim2.new(1, -30, 0, 240)
SettingsPanel.Position = UDim2.new(0, 15, 0, 52)
SettingsPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
SettingsPanel.Visible = false
SettingsPanel.CanvasSize = UDim2.new(0, 0, 0, 340)
SettingsPanel.ScrollBarThickness = 4
Instance.new("UICorner", SettingsPanel).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", SettingsPanel).Color = Color3.fromRGB(60, 60, 75)

local spLayout = Instance.new("UIListLayout", SettingsPanel)
spLayout.Padding = UDim.new(0, 10)
spLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
spLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function addSectionHeader(text, parent)
	local lbl = Instance.new("TextLabel", parent)
	lbl.Size = UDim2.new(1, -20, 0, 25)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(200, 200, 220)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
end

addSectionHeader("🎯 Detecção Automática de Jogo:", SettingsPanel)

local autoDetectBtn = Instance.new("TextButton", SettingsPanel)
autoDetectBtn.Size = UDim2.new(1, -20, 0, 34)
autoDetectBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
autoDetectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoDetectBtn.Font = Enum.Font.GothamBold
autoDetectBtn.TextSize = 11
Instance.new("UICorner", autoDetectBtn).CornerRadius = UDim.new(0, 6)

local function refreshAutoDetectText()
	if LoaderConfig.AutoDetectGame then
		autoDetectBtn.Text = "✅ Auto-Detectar Bendy PvP (4850588087): ATIVADO"
	else
		autoDetectBtn.Text = "⏸️ Auto-Detectar Bendy PvP (4850588087): DESATIVADO"
	end
end
refreshAutoDetectText()

autoDetectBtn.MouseButton1Click:Connect(function()
	LoaderConfig.AutoDetectGame = not LoaderConfig.AutoDetectGame
	saveLoaderConfig()
	refreshAutoDetectText()
end)

addSectionHeader("🎨 Escolher Tema:", SettingsPanel)

local themeContainer = Instance.new("Frame", SettingsPanel)
themeContainer.Size = UDim2.new(1, -20, 0, 70)
themeContainer.BackgroundTransparency = 1
local tcLayout = Instance.new("UIGridLayout", themeContainer)
tcLayout.CellSize = UDim2.new(0, 115, 0, 30)
tcLayout.CellPadding = UDim2.new(0, 6, 0, 6)

local function applyTheme(themeName)
	local t = Themes[themeName]
	if not t then return end
	currentThemeData = t
	LoaderConfig.Theme = themeName
	saveLoaderConfig()
	MF.BackgroundColor3 = t.Main
	TB.BackgroundColor3 = t.Bar
	stroke.Color = t.Accent
	Ttl.Text = string.format("⚡ <font color='#%s'>Vórtex Hub</font> — Loader Principal", t.Accent:ToHex())
end

for tName, _ in pairs(Themes) do
	local btn = Instance.new("TextButton", themeContainer)
	btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	btn.Text = tName
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	btn.MouseButton1Click:Connect(function()
		applyTheme(tName)
	end)
end

addSectionHeader("🔤 Escolher Estilo de Letra:", SettingsPanel)

local fontContainer = Instance.new("Frame", SettingsPanel)
fontContainer.Size = UDim2.new(1, -20, 0, 70)
fontContainer.BackgroundTransparency = 1
local fcLayout = Instance.new("UIGridLayout", fontContainer)
fcLayout.CellSize = UDim2.new(0, 115, 0, 30)
fcLayout.CellPadding = UDim2.new(0, 6, 0, 6)

local function applyFont(fontName, fontEnum)
	currentFontEnum = fontEnum or Fonts[fontName] or Enum.Font.GothamBold
	LoaderConfig.FontName = fontName
	saveLoaderConfig()
	Ttl.Font = currentFontEnum
end

for fName, fEnum in pairs(Fonts) do
	local btn = Instance.new("TextButton", fontContainer)
	btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	btn.Text = fName
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = fEnum
	btn.TextSize = 11
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	btn.MouseButton1Click:Connect(function()
		applyFont(fName, fEnum)
	end)
end

-- Conteúdo Principal do Loader
local MainContent = Instance.new("Frame", MF)
MainContent.Size = UDim2.new(1, 0, 1, -42)
MainContent.Position = UDim2.new(0, 0, 0, 42)
MainContent.BackgroundTransparency = 1

local InfoFrame = Instance.new("Frame", MainContent)
InfoFrame.Size = UDim2.new(1, -30, 0, 56)
InfoFrame.Position = UDim2.new(0, 15, 0, 10)
InfoFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
Instance.new("UICorner", InfoFrame).CornerRadius = UDim.new(0, 8)
local infStk = Instance.new("UIStroke", InfoFrame)
infStk.Color = Color3.fromRGB(45, 45, 55)

local CreatorLbl = Instance.new("TextLabel", InfoFrame)
CreatorLbl.Size = UDim2.new(1, -20, 0, 20)
CreatorLbl.Position = UDim2.new(0, 12, 0, 7)
CreatorLbl.BackgroundTransparency = 1
CreatorLbl.Text = "👤 Criador: <font color='#00ff96'><b>Silent_Feio</b></font>"
CreatorLbl.TextColor3 = Color3.fromRGB(220, 220, 225)
CreatorLbl.Font = Enum.Font.Gotham
CreatorLbl.TextSize = 12
CreatorLbl.RichText = true
CreatorLbl.TextXAlignment = Enum.TextXAlignment.Left

local YtBtn = Instance.new("TextButton", InfoFrame)
YtBtn.Size = UDim2.new(1, -24, 0, 20)
YtBtn.Position = UDim2.new(0, 12, 0, 29)
YtBtn.BackgroundTransparency = 1
YtBtn.Text = "📺 YouTube: <font color='#ff4444'><b>Soy_Gui_Oficial</b></font> <i>(Clique para copiar link)</i>"
YtBtn.TextColor3 = Color3.fromRGB(220, 220, 225)
YtBtn.Font = Enum.Font.Gotham
YtBtn.TextSize = 11
YtBtn.RichText = true
YtBtn.TextXAlignment = Enum.TextXAlignment.Left

YtBtn.MouseButton1Click:Connect(function()
	if typeof(setclipboard) == "function" then
		setclipboard("https://www.youtube.com/@Soy_Gui_Oficial")
		YtBtn.Text = "✅ <font color='#00ff96'><b>Link copiado para a área de transferência!</b></font>"
		task.wait(2)
		YtBtn.Text = "📺 YouTube: <font color='#ff4444'><b>Soy_Gui_Oficial</b></font> <i>(Clique para copiar link)</i>"
	end
end)

-- Botão 1: Vortex Hub Universal
local UnivBtn = Instance.new("TextButton", MainContent)
UnivBtn.Size = UDim2.new(1, -30, 0, 42)
UnivBtn.Position = UDim2.new(0, 15, 0, 74)
UnivBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 45)
UnivBtn.Text = "🌐 Carregar VortexHub (Universal)"
UnivBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
UnivBtn.Font = Enum.Font.GothamBold
UnivBtn.TextSize = 12
Instance.new("UICorner", UnivBtn).CornerRadius = UDim.new(0, 8)
local uStk = Instance.new("UIStroke", UnivBtn)
uStk.Color = Color3.fromRGB(52, 152, 219)

UnivBtn.MouseButton1Click:Connect(function()
	loadRemoteScript(UNIVERSAL_URL, "VortexHubUniversal")
end)

-- Botão 2: Vortex Hub Bendy (bloqueado fora do PlaceId 4850588087 com cadeado e mensagem)
local BendyBtn = Instance.new("TextButton", MainContent)
BendyBtn.Size = UDim2.new(1, -30, 0, 42)
BendyBtn.Position = UDim2.new(0, 15, 0, 124)
BendyBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 45)
BendyBtn.Text = ""
BendyBtn.AutoButtonColor = false
Instance.new("UICorner", BendyBtn).CornerRadius = UDim.new(0, 8)
local bStk = Instance.new("UIStroke", BendyBtn)
bStk.Color = Color3.fromRGB(230, 126, 34)

local BendyLabel = Instance.new("TextLabel", BendyBtn)
BendyLabel.Size = UDim2.new(1, -54, 1, 0)
BendyLabel.Position = UDim2.new(0, 12, 0, 0)
BendyLabel.BackgroundTransparency = 1
BendyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
BendyLabel.Font = Enum.Font.GothamBold
BendyLabel.TextSize = 11
BendyLabel.TextWrapped = true
BendyLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Quadrado com cadeado sobreposto à direita
local LockSquare = Instance.new("Frame", BendyBtn)
LockSquare.Size = UDim2.new(0, 32, 0, 32)
LockSquare.Position = UDim2.new(1, -38, 0.5, -16)
LockSquare.BackgroundColor3 = Color3.fromRGB(65, 22, 26)
LockSquare.ZIndex = 4
Instance.new("UICorner", LockSquare).CornerRadius = UDim.new(0, 6)
local lockStk = Instance.new("UIStroke", LockSquare)
lockStk.Color = Color3.fromRGB(255, 70, 85)
lockStk.Thickness = 1.5

local LockIcon = Instance.new("TextLabel", LockSquare)
LockIcon.Size = UDim2.new(1, 0, 1, 0)
LockIcon.BackgroundTransparency = 1
LockIcon.Text = "🔒"
LockIcon.TextColor3 = Color3.fromRGB(255, 225, 225)
LockIcon.Font = Enum.Font.GothamBold
LockIcon.TextSize = 15
LockIcon.ZIndex = 5

-- Camada de bloqueio que intercepta clique quando não está no jogo 4850588087
local BlockedHitbox = Instance.new("TextButton", BendyBtn)
BlockedHitbox.Size = UDim2.new(1, 0, 1, 0)
BlockedHitbox.BackgroundTransparency = 1
BlockedHitbox.Text = ""
BlockedHitbox.ZIndex = 6

-- Banner de aviso na tela quando o carregamento for negado
local StatusBanner = Instance.new("TextLabel", MainContent)
StatusBanner.Size = UDim2.new(1, -30, 0, 24)
StatusBanner.Position = UDim2.new(0, 15, 0, 172)
StatusBanner.BackgroundColor3 = Color3.fromRGB(55, 20, 24)
StatusBanner.BackgroundTransparency = 1
StatusBanner.Text = ""
StatusBanner.TextColor3 = Color3.fromRGB(255, 110, 110)
StatusBanner.Font = Enum.Font.GothamBold
StatusBanner.TextSize = 11
StatusBanner.Visible = false
Instance.new("UICorner", StatusBanner).CornerRadius = UDim.new(0, 6)

local denyDebounce = false

local function refreshBendyButtonState()
	if denyDebounce then return end
	if isInBendyGame() then
		BlockedHitbox.Visible = false
		LockSquare.Visible = false
		BendyBtn.Active = true
		BendyBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 45)
		bStk.Color = Color3.fromRGB(230, 126, 34)
		BendyLabel.Text = "🖋️ Carregar VortexHub (Bendy and the Ink Machine)"
		BendyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		StatusBanner.Visible = false
	else
		BlockedHitbox.Visible = true
		LockSquare.Visible = true
		BendyBtn.Active = false
		BendyBtn.BackgroundColor3 = Color3.fromRGB(32, 24, 26)
		bStk.Color = Color3.fromRGB(175, 55, 65)
		BendyLabel.Text = "🔒 Bendy and the Ink Machine (Bloqueado — ID 4850588087)"
		BendyLabel.TextColor3 = Color3.fromRGB(185, 165, 170)
	end
end

local function triggerBendyDenied()
	if denyDebounce then return end
	denyDebounce = true

	BlockedHitbox.Visible = true
	LockSquare.Visible = true
	BendyBtn.Active = false
	BendyBtn.BackgroundColor3 = Color3.fromRGB(64, 20, 24)
	bStk.Color = Color3.fromRGB(255, 60, 75)
	BendyLabel.Text = "⚠️ Entre No Jogo BENDY AND THE INK MACHINE Primeiro"
	BendyLabel.TextColor3 = Color3.fromRGB(255, 125, 125)

	StatusBanner.BackgroundTransparency = 0.15
	StatusBanner.Text = "⚠️ Acesso negado: este modo só funciona no jogo 4850588087!"
	StatusBanner.Visible = true

	warn("[VortexLoader] Entre No Jogo BENDY AND THE INK MACHINE Primeiro (PlaceId: " .. tostring(game.PlaceId) .. ")")

	task.delay(2.5, function()
		denyDebounce = false
		refreshBendyButtonState()
	end)
end

refreshBendyButtonState()

BlockedHitbox.MouseButton1Click:Connect(function()
	triggerBendyDenied()
end)

BendyBtn.MouseButton1Click:Connect(function()
	if not isInBendyGame() then
		triggerBendyDenied()
		return
	end
	loadRemoteScript(BENDY_URL, "VortexHubBendy")
end)

-- Botão de Fechar Centralizado Abaixo
local CloseBtn = Instance.new("TextButton", MainContent)
CloseBtn.Size = UDim2.new(0, 240, 0, 34)
CloseBtn.Position = UDim2.new(0.5, -120, 0, 204)
CloseBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
CloseBtn.Text = "❌ Fechar Loader da VórtexHub"
CloseBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 11
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
local cStk = Instance.new("UIStroke", CloseBtn)
cStk.Color = Color3.fromRGB(70, 70, 80)

CloseBtn.MouseButton1Click:Connect(function()
	SG:Destroy()
end)

-- Ação do Botão de Configurações para alternar visibilidade
ConfigBtn.MouseButton1Click:Connect(function()
	SettingsPanel.Visible = not SettingsPanel.Visible
	MainContent.Visible = not SettingsPanel.Visible
end)

applyTheme(LoaderConfig.Theme)
applyFont(LoaderConfig.FontName, currentFontEnum)
refreshBendyButtonState()
