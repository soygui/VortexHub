local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local VirtualInputManager = nil
pcall(function()
	VirtualInputManager = game:GetService("VirtualInputManager")
end)

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	repeat task.wait(0.1) until Players.LocalPlayer
	LocalPlayer = Players.LocalPlayer
end

local PET_BENCHMARK_VALUE = 22000000 -- $22M de referencia

for _, parent in ipairs({CoreGui, LocalPlayer:FindFirstChild("PlayerGui")}) do
	pcall(function()
		if parent and parent:FindFirstChild("FruitGameHelperUI") then
			parent.FruitGameHelperUI:Destroy()
		end
	end)
end

local AntiBoletoEnabled = false
local AutoCutEnabled = false
local AutoBossEnabled = false
local EggListOpen = false
local EggListMinimized = false
local MenuVisible = true
local BoletoLoopRunning = false
local AutoCutLoopRunning = false
local AutoBossLoopRunning = false
local EggScannerRunning = false
local StealInProgress = false

local Connections = {}
local BoletoAssets = {}
local FruitAssets = {}
local MotionTracker = setmetatable({}, {__mode = "k"})
local HitCooldown = setmetatable({}, {__mode = "k"})

local BOLETO_SAFE_RADIUS = 65
local FIELD_INNER_PADDING = 3
local SWIPE_DISTANCE = 16
local MAX_LEAD_PX = 18
local LEAD_SECONDS = 0.016
local HIT_COOLDOWN_SEC = 0.085
local VELOCITY_SMOOTHING = 0.35

local BOSS_STEP_DISTANCE = 15
local BOSS_ATTACK_RANGE = 12
local BOSS_STEP_DELAY = 0.12
local TARGET_CACHE_TTL = 0.85
local PORTAL_RETRY_DELAY = 0.55
local lastPortalAttempt = 0
local lastTargetScan = 0
local cachedCrystalPos = nil
local cachedBossPos = nil
local cachedPortalPos = nil
local cachedPortalPrompt = nil

local EGG_CACHE_TTL = 4.0
local lastEggMetaScan = 0
local cachedOwnedSet = {}
local cachedPetDb = {}

local autoCutInterval = 0.020
local MIN_INTERVAL = 0.015
local MAX_INTERVAL = 0.120
local STEP_INTERVAL = 0.005
local measuredSpeedPxSec = 0

local BoletoKeywords = {"boleto", "boletoleft", "boletoright"}
local FruitKeywords = {
	"abobora", "aboboraleft", "aboboraright",
	"caju", "cajuleft", "cajuright",
	"dourada", "douradaleft", "douradaright",
	"manga", "mangaleft", "mangaright",
	"melancia", "melancialeft", "melanciaright",
	"banana", "laranja", "maca", "morango", "uva", "pimenta", "abacaxi",
	"fruta", "fruit"
}
local BlockedKeywords = {
	"boleto", "boletoleft", "boletoright",
	"sensei", "splat1", "splat2", "blade", "spark", "combo",
	"sair", "jogar", "loja", "indice", "shop", "menu", "close", "open",
	"roof", "telhado", "build", "toggle", "button", "btn", "hud", "bar"
}

local CrystalKeywords = {"crystal", "cristal", "shard", "gem", "node", "pillar", "core"}
local BossKeywords = {"boss", "juiz", "veredito", "judge", "verdict"}
local BatKeywords = {"bat", "bastao", "bastão", "club", "stick", "mallet", "hammer", "martelo"}
local PortalKeywords = {"portal", "bossportal", "veredito", "gate", "enter", "entrar", "arena", "rift", "door"}

local EggDetectKeywords = {
	"egg", "ovo", "ovos", "mandibulini", "secret", "secreto",
	"mythic", "mitico", "mítico", "divine", "divino", "legend", "lendario", "lendário",
	"pet", "brainrot", "raro", "rare", "epic", "epico", "épico"
}
local GenericPromptPartNames = {
	["smartpromptpart"] = true,
	["promptpart"] = true,
	["proximityprompt"] = true,
	["hitbox"] = true,
	["touchpart"] = true,
	["part"] = true,
	["model"] = true,
	["folder"] = true,
	["attachment"] = true,
}
local OwnedFarmBlacklist = {
	"myfarm", "minhafazenda", "yourbase", "suabase", "mybase", "minhabase",
	"plot", "terreno", "fazenda", "coleta", "collect", "delivery", "entrega"
}
local SafeZoneKeywords = {"base", "safe", "home", "spawn", "collect", "coleta", "delivery", "entrega", "plot", "zona"}

local ProtectedNames = {
	["PlayerGui"] = true,
	["Workspace"] = true,
	["ReplicatedStorage"] = true,
	["TreadmillFruitGame"] = true,
	["FruitImageCache"] = true,
	["Field"] = true,
	["LoadStatus"] = true,
	["Combo"] = true,
	["Play"] = true,
	["Memes Unicos"] = true,
	["ScreenGui"] = true,
	["Folder"] = true,
}

-- Referencias de UI declaradas antes das funcoes
local StatusLabel
local StatusDot
local SpeedLabel
local BoletoToggleBtn
local BoletoBadge
local BoletoStroke
local AutoCutToggleBtn
local AutoCutBadge
local AutoCutStroke
local AutoBossToggleBtn
local AutoBossBadge
local AutoBossStroke
local EggListBtn
local MainFrame
local OpenCircleBtn
local CircleStroke

local EggPanel
local EggTitle
local EggScroll
local EggListLayout
local EggMinBtn
local EggRefreshBtn
local EggCloseBtn

local function tweenProp(obj, props, time)
	if not obj then return end
	pcall(function()
		TweenService:Create(obj, TweenInfo.new(time or 0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
	end)
end

local function setStatusText(text, activeColor)
	pcall(function()
		if StatusLabel then
			StatusLabel.Text = tostring(text or "")
		end
		if StatusDot and activeColor then
			tweenProp(StatusDot, {BackgroundColor3 = activeColor}, 0.12)
		end
	end)
end

local function updateSpeedDisplay()
	pcall(function()
		if SpeedLabel then
			SpeedLabel.Text = string.format("%.3fs  •  %.0f px/s", autoCutInterval, measuredSpeedPxSec)
		end
	end)
end

local function setBackgroundAudioMute(muted)
	pcall(function()
		for _, s in ipairs(SoundService:GetDescendants()) do
			if s:IsA("Sound") and s.IsPlaying then
				if muted then
					if s:GetAttribute("OrigVol") == nil then
						s:SetAttribute("OrigVol", s.Volume)
					end
					s.Volume = 0
				else
					local orig = s:GetAttribute("OrigVol")
					if type(orig) == "number" then
						s.Volume = orig
					end
				end
			end
		end
	end)
end

pcall(function()
	UserInputService.WindowFocusReleased:Connect(function()
		setBackgroundAudioMute(true)
	end)
	UserInputService.WindowFocused:Connect(function()
		setBackgroundAudioMute(false)
	end)
end)

local function cleanStr(v)
	if type(v) ~= "string" then return "" end
	return string.lower((string.gsub(v, "%s+", "")))
end

local function containsAny(str, list)
	local s = cleanStr(str)
	if s == "" then return false end
	for _, kw in ipairs(list) do
		if string.find(s, kw, 1, true) then
			return true
		end
	end
	return false
end

local function registerAsset(tbl, imgVal)
	local img = cleanStr(imgVal)
	if img == "" then return end
	tbl[img] = true
	local id = string.match(img, "(%d+)$")
	if id then
		tbl[id] = true
	end
end

local function refreshCaches()
	table.clear(BoletoAssets)
	table.clear(FruitAssets)

	local sources = {ReplicatedStorage}
	if LocalPlayer:FindFirstChild("PlayerGui") then
		table.insert(sources, LocalPlayer.PlayerGui)
	end
	local tfg = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("TreadmillFruitGame")
	if tfg then
		table.insert(sources, tfg)
	end

	for _, root in ipairs(sources) do
		pcall(function()
			for _, obj in ipairs(root:GetDescendants()) do
				local n = cleanStr(obj.Name)
				local img = ""
				if obj:IsA("ImageLabel") or obj:IsA("ImageButton") or obj:IsA("Decal") or obj:IsA("Texture") then
					img = cleanStr(obj.Image)
				elseif obj:IsA("ValueBase") and typeof(obj.Value) == "string" then
					img = cleanStr(obj.Value)
				end

				if containsAny(n, BoletoKeywords) or containsAny(img, BoletoKeywords) then
					registerAsset(BoletoAssets, img)
				elseif not containsAny(n, BlockedKeywords) and (containsAny(n, FruitKeywords) or (obj.Parent and cleanStr(obj.Parent.Name) == "fruitimagecache")) then
					registerAsset(FruitAssets, img)
				end
			end
		end)
	end
end

local function hasBoletoAttribute(obj)
	local ok, attrs = pcall(function() return obj:GetAttributes() end)
	if not ok or type(attrs) ~= "table" then return false end
	for k, v in pairs(attrs) do
		if containsAny(tostring(k), BoletoKeywords) or (type(v) == "string" and containsAny(v, BoletoKeywords)) then
			return true
		end
	end
	return false
end

local function isBoletoInstance(obj)
	if not obj or not obj.Parent then return false end
	if obj.Name == "FruitGameHelperUI" or obj:FindFirstAncestor("FruitGameHelperUI") then
		return false
	end

	if containsAny(obj.Name, BoletoKeywords) or hasBoletoAttribute(obj) then
		return true
	end

	if obj:IsA("ImageLabel") or obj:IsA("ImageButton") or obj:IsA("Decal") or obj:IsA("Texture") then
		local img = cleanStr(obj.Image)
		if img == "" then return false end
		if containsAny(img, BoletoKeywords) or BoletoAssets[img] then
			return true
		end
		local id = string.match(img, "(%d+)$")
		if id and BoletoAssets[id] then
			return true
		end
	elseif obj:IsA("ValueBase") and typeof(obj.Value) == "string" then
		if containsAny(obj.Value, BoletoKeywords) then
			return true
		end
	end

	return false
end

local function hasBlockedAncestor(obj, stopAt)
	local curr = obj
	while curr and curr ~= stopAt do
		if containsAny(curr.Name, BlockedKeywords) then
			return true
		end
		curr = curr.Parent
	end
	return false
end

local function isFruitVisual(obj, fieldRoot)
	if not obj or not obj.Parent or isBoletoInstance(obj) then return false end
	if obj.Name == "FruitGameHelperUI" or obj:FindFirstAncestor("FruitGameHelperUI") then
		return false
	end
	if hasBlockedAncestor(obj, fieldRoot) then
		return false
	end
	if not (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) then
		return false
	end

	local img = cleanStr(obj.Image)
	if img == "" or (obj.ImageTransparency or 0) > 0.85 then
		return false
	end

	local n = cleanStr(obj.Name)
	if containsAny(n, FruitKeywords) or containsAny(img, FruitKeywords) or FruitAssets[img] then
		return true
	end

	local id = string.match(img, "(%d+)$")
	if id and FruitAssets[id] then
		return true
	end

	return false
end

local function isGuiActuallyVisible(gui)
	local curr = gui
	while curr and curr:IsA("GuiObject") do
		if not curr.Visible then
			return false
		end
		curr = curr.Parent
	end
	return true
end

local function getTreadmillGameGui()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then return nil end
	return pg:FindFirstChild("TreadmillFruitGame")
end

local function isMiniGameRunning(tfg)
	if not tfg then return false end
	local field = tfg:FindFirstChild("Field")
	if field and field:IsA("GuiObject") and isGuiActuallyVisible(field) then
		return true
	end
	for _, d in ipairs(tfg:GetDescendants()) do
		if d:IsA("GuiObject") and d.Visible then
			if string.lower(d.Name) == "sair" or (d:IsA("TextLabel") and string.lower(d.Text) == "sair") then
				return true
			end
		end
	end
	return false
end

local function hideAndBlockGui(gui)
	pcall(function()
		gui.Visible = false
		gui.Size = UDim2.new(0, 0, 0, 0)
		gui.Position = UDim2.new(-5, 0, -5, 0)
		if gui:IsA("GuiButton") then
			gui.Active = false
			gui.AutoButtonColor = false
		end
		if gui:IsA("ImageLabel") or gui:IsA("ImageButton") then
			gui.Image = ""
			gui.ImageTransparency = 1
		end
		pcall(function()
			gui.Interactable = false
		end)
	end)
end

local function hideAndBlockPart(part)
	pcall(function()
		part.Transparency = 1
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Size = Vector3.new(0.001, 0.001, 0.001)
		part.CFrame = CFrame.new(0, -5000, 0)
	end)
end

local function blockBoleto(obj)
	if not AntiBoletoEnabled or not obj or not obj.Parent then return end

	if obj:IsA("GuiObject") then
		hideAndBlockGui(obj)
	elseif obj:IsA("BasePart") then
		hideAndBlockPart(obj)
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		pcall(function()
			obj.Texture = ""
			obj.Transparency = 1
		end)
	end

	local current = obj
	local target = obj
	while current and current.Parent do
		local parent = current.Parent
		if parent == Workspace or parent == LocalPlayer:FindFirstChild("PlayerGui") then
			break
		end
		if ProtectedNames[parent.Name] or parent:IsA("ScreenGui") or parent:IsA("Folder") then
			break
		end
		target = parent
		current = parent
	end

	if target:IsA("GuiObject") then
		hideAndBlockGui(target)
	elseif target:IsA("BasePart") then
		hideAndBlockPart(target)
	end
end

local function getTargets()
	local list = {}
	local tfg = getTreadmillGameGui()
	if tfg then
		table.insert(list, tfg)
		local field = tfg:FindFirstChild("Field")
		if field then table.insert(list, field) end
	end
	return list
end

local function cleanBoletosOnce()
	if not AntiBoletoEnabled then return end
	for _, root in ipairs(getTargets()) do
		if not AntiBoletoEnabled then break end
		pcall(function()
			for _, desc in ipairs(root:GetDescendants()) do
				if not AntiBoletoEnabled then break end
				if isBoletoInstance(desc) then
					blockBoleto(desc)
				end
			end
		end)
	end
end

local function disconnectListeners()
	for _, c in ipairs(Connections) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(Connections)
end

local function startBoletoLoop()
	disconnectListeners()
	refreshCaches()
	cleanBoletosOnce()

	for _, root in ipairs(getTargets()) do
		local conn = root.DescendantAdded:Connect(function(desc)
			if AntiBoletoEnabled and isBoletoInstance(desc) then
				blockBoleto(desc)
			end
		end)
		table.insert(Connections, conn)
	end

	if BoletoLoopRunning then return end
	BoletoLoopRunning = true

	task.spawn(function()
		local tickCount = 0
		while AntiBoletoEnabled do
			cleanBoletosOnce()
			tickCount += 1
			if tickCount % 10 == 0 then
				refreshCaches()
			end
			task.wait(0.35)
		end
		BoletoLoopRunning = false
	end)
end

local function stopBoletoLoop()
	AntiBoletoEnabled = false
	disconnectListeners()
end

local function getBoletoDangerZones(searchRoot)
	local zones = {}
	if not searchRoot then return zones end

	for _, d in ipairs(searchRoot:GetDescendants()) do
		if d:IsA("GuiObject") and isGuiActuallyVisible(d) and isBoletoInstance(d) then
			local pos = d.AbsolutePosition
			local size = d.AbsoluteSize
			if size.X > 2 and size.Y > 2 then
				table.insert(zones, {
					cx = pos.X + (size.X * 0.5),
					cy = pos.Y + (size.Y * 0.5),
					r = math.max(size.X, size.Y) * 0.5 + BOLETO_SAFE_RADIUS,
				})
			end
		end
	end
	return zones
end

local function isPointSafeFromBoleto(x, y, zones)
	for _, z in ipairs(zones) do
		local dx = x - z.cx
		local dy = y - z.cy
		if math.sqrt((dx * dx) + (dy * dy)) <= z.r then
			return false
		end
	end
	return true
end

local function measureSmoothedMotion(obj, cx, cy, now)
	local prev = MotionTracker[obj]
	if not prev then
		MotionTracker[obj] = {x = cx, y = cy, t = now, vx = 0, vy = 0, speed = 0}
		return 0, 0, 0, false
	end

	local dt = now - prev.t
	if dt < 0.008 or dt > 0.25 then
		MotionTracker[obj] = {x = cx, y = cy, t = now, vx = prev.vx or 0, vy = prev.vy or 0, speed = prev.speed or 0}
		return prev.speed or 0, prev.vx or 0, prev.vy or 0, false
	end

	local rawVx = math.clamp((cx - prev.x) / dt, -2500, 2500)
	local rawVy = math.clamp((cy - prev.y) / dt, -2500, 2500)
	local rawSpeed = math.sqrt((rawVx * rawVx) + (rawVy * rawVy))

	local smoothVx = ((prev.vx or 0) * (1 - VELOCITY_SMOOTHING)) + (rawVx * VELOCITY_SMOOTHING)
	local smoothVy = ((prev.vy or 0) * (1 - VELOCITY_SMOOTHING)) + (rawVy * VELOCITY_SMOOTHING)
	local smoothSpeed = ((prev.speed or 0) * (1 - VELOCITY_SMOOTHING)) + (rawSpeed * VELOCITY_SMOOTHING)

	MotionTracker[obj] = {
		x = cx,
		y = cy,
		t = now,
		vx = smoothVx,
		vy = smoothVy,
		speed = smoothSpeed
	}

	return smoothSpeed, smoothVx, smoothVy, true
end

local function clampToField(x, y, safeMinX, safeMaxX, safeMinY, safeMaxY)
	return math.clamp(x, safeMinX, safeMaxX), math.clamp(y, safeMinY, safeMaxY)
end

local function cutFruitAt(x, y, vx, vy, minX, maxX, minY, maxY, dangerZones)
	if not VirtualInputManager then return false end
	local safeMinX = minX + FIELD_INNER_PADDING
	local safeMaxX = maxX - FIELD_INNER_PADDING
	local safeMinY = minY + FIELD_INNER_PADDING
	local safeMaxY = maxY - FIELD_INNER_PADDING

	local startX, startY = clampToField(x, y, safeMinX, safeMaxX, safeMinY, safeMaxY)
	if not isPointSafeFromBoleto(startX, startY, dangerZones) then
		return false
	end

	local dirX, dirY = 1, 0
	local mag = math.sqrt((vx * vx) + (vy * vy))
	if mag > 15 then
		dirX = vx / mag
		dirY = vy / mag
	end

	local endX, endY = clampToField(
		startX + (dirX * SWIPE_DISTANCE),
		startY + (dirY * SWIPE_DISTANCE),
		safeMinX, safeMaxX, safeMinY, safeMaxY
	)
	if not isPointSafeFromBoleto(endX, endY, dangerZones) then
		endX, endY = startX, startY
	end

	local ok = pcall(function()
		VirtualInputManager:SendMouseMoveEvent(startX, startY, game)
		VirtualInputManager:SendMouseButtonEvent(startX, startY, 0, true, game, 1)
		if math.abs(endX - startX) > 1 or math.abs(endY - startY) > 1 then
			VirtualInputManager:SendMouseMoveEvent(endX, endY, game)
		end
		VirtualInputManager:SendMouseButtonEvent(endX, endY, 0, false, game, 1)
	end)

	return ok
end

----------------------------------------------------------------
-- AUTO-BOSS & PERSONAGEM
----------------------------------------------------------------
local function getCharacterParts()
	local char = LocalPlayer.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then return nil, nil, nil end
	return char, hum, hrp
end

local function equipBatFromBackpack(char, hum)
	if not char or not hum then return nil end

	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") and containsAny(child.Name, BatKeywords) then
			return child
		end
	end

	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if not backpack then
		for _, child in ipairs(char:GetChildren()) do
			if child:IsA("Tool") then return child end
		end
		return nil
	end

	local batTool = nil
	for _, tool in ipairs(backpack:GetChildren()) do
		if tool:IsA("Tool") and containsAny(tool.Name, BatKeywords) then
			batTool = tool
			break
		end
	end

	if not batTool then
		for _, tool in ipairs(backpack:GetChildren()) do
			if tool:IsA("Tool") then
				batTool = tool
				break
			end
		end
	end

	if batTool then
		pcall(function()
			hum:EquipTool(batTool)
		end)
		task.wait(0.05)
		for _, child in ipairs(char:GetChildren()) do
			if child:IsA("Tool") then
				return child
			end
		end
	end

	return batTool
end

local function getTargetPosition(obj)
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart") then
		return obj.Position
	elseif obj:IsA("Attachment") then
		return obj.WorldPosition
	elseif obj:IsA("Model") then
		local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
		if primary then return primary.Position end
		local ok, cf = pcall(function() return obj:GetPivot() end)
		if ok and cf then return cf.Position end
	elseif obj:IsA("ProximityPrompt") then
		local p = obj.Parent
		if p and p:IsA("BasePart") then return p.Position end
		if p and p:IsA("Attachment") then return p.WorldPosition end
		if p and p:IsA("Model") then return getTargetPosition(p) end
	elseif obj:IsA("BillboardGui") and obj.Adornee and obj.Adornee:IsA("BasePart") then
		return obj.Adornee.Position
	end
	return nil
end

local function scanArenaAndPortal(hrpPos, now)
	if (now - lastTargetScan) < TARGET_CACHE_TTL then
		return cachedCrystalPos, cachedBossPos, cachedPortalPos, cachedPortalPrompt
	end
	lastTargetScan = now

	local nearestCrystal, nearestCrystalDist = nil, math.huge
	local nearestBoss, nearestBossDist = nil, math.huge
	local nearestPortal, nearestPortalDist, nearestPrompt = nil, math.huge, nil

	for _, desc in ipairs(Workspace:GetChildren()) do
		if LocalPlayer.Character and desc == LocalPlayer.Character then
			continue
		end

		local n = cleanStr(desc.Name)
		local pos = getTargetPosition(desc)
		if pos then
			local dist = (pos - hrpPos).Magnitude
			if dist > 1 and dist < 500 then
				if containsAny(n, CrystalKeywords) and dist < nearestCrystalDist then
					nearestCrystalDist = dist
					nearestCrystal = pos
				elseif containsAny(n, BossKeywords) and dist < nearestBossDist then
					nearestBossDist = dist
					nearestBoss = pos
				elseif containsAny(n, PortalKeywords) and dist < nearestPortalDist then
					nearestPortalDist = dist
					nearestPortal = pos
					nearestPrompt = desc:IsA("ProximityPrompt") and desc or desc:FindFirstChildWhichIsA("ProximityPrompt", true)
				end
			end
		end

		if desc:IsA("Folder") or desc:IsA("Model") then
			for _, child in ipairs(desc:GetChildren()) do
				if LocalPlayer.Character and child:IsDescendantOf(LocalPlayer.Character) then
					continue
				end
				local cn = cleanStr(child.Name)
				local cpos = getTargetPosition(child)
				if cpos then
					local cdist = (cpos - hrpPos).Magnitude
					if cdist > 1 and cdist < 500 then
						if containsAny(cn, CrystalKeywords) and cdist < nearestCrystalDist then
							nearestCrystalDist = cdist
							nearestCrystal = cpos
						elseif containsAny(cn, BossKeywords) and cdist < nearestBossDist then
							nearestBossDist = cdist
							nearestBoss = cpos
						elseif containsAny(cn, PortalKeywords) and cdist < nearestPortalDist then
							nearestPortalDist = cdist
							nearestPortal = cpos
							nearestPrompt = child:IsA("ProximityPrompt") and child or child:FindFirstChildWhichIsA("ProximityPrompt", true)
						end
					end
				end
			end
		end
	end

	cachedCrystalPos = nearestCrystal
	cachedBossPos = nearestBoss
	cachedPortalPos = nearestPortal
	cachedPortalPrompt = nearestPrompt

	return cachedCrystalPos, cachedBossPos, cachedPortalPos, cachedPortalPrompt
end

local function moveStepAntiRubberband(char, hum, hrp, targetPos, stepOverride)
	local currentPos = hrp.Position
	local flatDiff = Vector3.new(targetPos.X - currentPos.X, 0, targetPos.Z - currentPos.Z)
	local dist = flatDiff.Magnitude
	if dist <= 0.5 then return end

	local stepDist = math.min(dist, stepOverride or BOSS_STEP_DISTANCE)
	local dir = flatDiff.Unit
	local nextPos = Vector3.new(
		currentPos.X + (dir.X * stepDist),
		targetPos.Y,
		currentPos.Z + (dir.Z * stepDist)
	)
	local lookAt = Vector3.new(targetPos.X, nextPos.Y, targetPos.Z)

	pcall(function()
		if hum and hum.Sit then hum.Sit = false end
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		if char.PrimaryPart then
			char:PivotTo(CFrame.lookAt(nextPos, lookAt))
		else
			hrp.CFrame = CFrame.lookAt(nextPos, lookAt)
		end
	end)
end

local function instantWarpToPosition(char, hum, hrp, destPos)
	if not char or not hrp or not destPos then return end
	local pos = destPos + Vector3.new(0, 2.2, 0)
	pcall(function()
		if hum and hum.Sit then hum.Sit = false end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
			end
		end
		if char.PrimaryPart then
			char:PivotTo(CFrame.new(pos))
		else
			hrp.CFrame = CFrame.new(pos)
		end
	end)
end

local function attackTarget(char, hrp, tool, targetPos)
	pcall(function()
		local lookPos = Vector3.new(targetPos.X, hrp.Position.Y, targetPos.Z)
		hrp.CFrame = CFrame.lookAt(hrp.Position, lookPos)
		hrp.AssemblyLinearVelocity = Vector3.zero
	end)

	if tool and tool.Parent == char then
		pcall(function()
			tool:Activate()
		end)
	end

	if VirtualInputManager then
		local cam = Workspace.CurrentCamera
		if cam then
			local screenPt, onScreen = cam:WorldToViewportPoint(targetPos)
			local clickX = onScreen and screenPt.X or (cam.ViewportSize.X * 0.5)
			local clickY = onScreen and screenPt.Y or (cam.ViewportSize.Y * 0.5)
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, true, game, 1)
				VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, false, game, 1)
			end)
		end
	end
end

----------------------------------------------------------------
-- SISTEMA PRO DE ANÁLISE DE OVOS ROUBÁVEIS & PETS (OTIMIZADO)
----------------------------------------------------------------
local function parseMoneyText(txt)
	if type(txt) ~= "string" or txt == "" then return nil end
	local numStr, suffix = string.match(txt, "%$%s*([%d%,%.]+)%s*([KMBTkmbt]?)")
	if not numStr then
		numStr, suffix = string.match(txt, "([%d%.]+)%s*([KMBTkmbt])")
	end
	if not numStr then return nil end
	numStr = string.gsub(numStr, ",", "")
	local base = tonumber(numStr)
	if not base or base <= 0 then return nil end
	local mult = 1
	local s = string.upper(suffix or "")
	if s == "K" then mult = 1e3
	elseif s == "M" then mult = 1e6
	elseif s == "B" then mult = 1e9
	elseif s == "T" then mult = 1e12 end
	local total = base * mult
	if total > 0 and total < 1e15 then
		return total
	end
	return nil
end

local function formatCompactValue(num)
	if type(num) ~= "number" or num <= 0 then
		return "$0"
	end
	if num >= 1e12 then
		return string.format("$%.2fT", num / 1e12)
	elseif num >= 1e9 then
		return string.format("$%.2fB", num / 1e9)
	elseif num >= 1e6 then
		return string.format("$%.1fM", num / 1e6)
	elseif num >= 1e3 then
		return string.format("$%.1fK", num / 1e3)
	end
	return string.format("$%.0f", num)
end

local function isOwnedOrFarmObject(obj)
	if not obj then return false end
	local pName = cleanStr(LocalPlayer.Name)
	local dName = cleanStr(LocalPlayer.DisplayName)
	local uidStr = tostring(LocalPlayer.UserId)

	local curr = obj
	local hops = 0
	while curr and curr ~= Workspace and hops < 10 do
		hops += 1
		local n = cleanStr(curr.Name)
		if containsAny(n, OwnedFarmBlacklist) then
			return true
		end
		if (pName ~= "" and string.find(n, pName, 1, true))
			or (dName ~= "" and string.find(n, dName, 1, true)) then
			return true
		end
		local okOwner, ownerVal = pcall(function()
			return curr:GetAttribute("Owner") or curr:GetAttribute("OwnerUserId") or curr:GetAttribute("Player") or curr:GetAttribute("UserId")
		end)
		if okOwner and ownerVal ~= nil then
			local oStr = cleanStr(tostring(ownerVal))
			if (pName ~= "" and oStr == pName) or tostring(ownerVal) == uidStr then
				return true
			end
		end
		curr = curr.Parent
	end

	return false
end

local function resolveRealEggEntity(obj)
	if not obj or not obj.Parent then return nil, nil end
	local curr = obj
	local foundPrompt = nil

	if curr:IsA("ProximityPrompt") then
		foundPrompt = curr
		curr = curr.Parent
	else
		foundPrompt = curr:FindFirstChildWhichIsA("ProximityPrompt", true)
	end

	local bestEntity = curr
	local hops = 0
	while curr and curr.Parent and curr ~= Workspace and hops < 8 do
		hops += 1
		local cName = cleanStr(curr.Name)
		if curr:IsA("Model") or curr:IsA("BasePart") then
			if not GenericPromptPartNames[cName] then
				bestEntity = curr
				if containsAny(cName, EggDetectKeywords) then
					break
				end
			end
		end
		curr = curr.Parent
	end

	if not foundPrompt and bestEntity then
		foundPrompt = bestEntity:FindFirstChildWhichIsA("ProximityPrompt", true)
	end

	return bestEntity, foundPrompt
end

local function isStealableEggCandidate(obj)
	if not obj or not obj.Parent then return nil, nil end
	if LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character) then
		return nil, nil
	end
	if isOwnedOrFarmObject(obj) then
		return nil, nil
	end

	local entity, prompt = resolveRealEggEntity(obj)
	if not entity or not entity:IsDescendantOf(Workspace) then
		return nil, nil
	end
	if isOwnedOrFarmObject(entity) then
		return nil, nil
	end

	local pos = getTargetPosition(entity) or (prompt and getTargetPosition(prompt))
	if not pos then
		return nil, nil
	end

	local eName = cleanStr(entity.Name)
	local oName = cleanStr(obj.Name)
	local pText = prompt and cleanStr(tostring(prompt.ActionText or "") .. " " .. tostring(prompt.ObjectText or "")) or ""
	local hasEggSignal = containsAny(eName, EggDetectKeywords)
		or containsAny(oName, EggDetectKeywords)
		or containsAny(pText, EggDetectKeywords)

	if not hasEggSignal and prompt then
		local pParentName = prompt.Parent and cleanStr(prompt.Parent.Name) or ""
		if pParentName ~= "" and not GenericPromptPartNames[pParentName] then
			hasEggSignal = true
		else
			for _, d in ipairs(entity:GetDescendants()) do
				if containsAny(d.Name, EggDetectKeywords) then
					hasEggSignal = true
					break
				end
			end
		end
	end

	if hasEggSignal then
		return entity, prompt, pos
	end

	return nil, nil, nil
end

local function refreshEggMetadataCache(now)
	if (now - lastEggMetaScan) < EGG_CACHE_TTL and next(cachedOwnedSet) ~= nil then
		return cachedOwnedSet, cachedPetDb
	end
	lastEggMetaScan = now

	local owned = {}
	local function markName(str)
		local s = cleanStr(str)
		if s ~= "" then
			owned[s] = true
		end
	end

	for _, root in ipairs({
		LocalPlayer:FindFirstChild("Backpack"),
		LocalPlayer.Character,
		LocalPlayer:FindFirstChild("PlayerGui"),
	}) do
		if root then
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("Tool") or d:IsA("Model") or d:IsA("TextLabel") then
					local n = cleanStr(d.Name)
					if string.find(n, "pet", 1, true) or d:IsA("Tool") then
						markName(d.Name)
					end
					if d:IsA("TextLabel") and string.find(cleanStr(d.Parent and d.Parent.Name or ""), "index", 1, true) then
						markName(d.Text)
					end
				end
			end
		end
	end

	for _, desc in ipairs(Workspace:GetChildren()) do
		if isOwnedOrFarmObject(desc) then
			markName(desc.Name)
		end
	end

	local petDb = {}
	pcall(function()
		for _, repDesc in ipairs(ReplicatedStorage:GetDescendants()) do
			if repDesc:IsA("Model") or repDesc:IsA("Folder") or repDesc:IsA("Configuration") then
				local rn = cleanStr(repDesc.Name)
				if rn ~= "" and #rn >= 2 then
					local entry = {name = repDesc.Name, imageId = "", incomeNum = nil, rarity = nil}
					for _, sub in ipairs(repDesc:GetDescendants()) do
						if entry.imageId == "" and (sub:IsA("ImageLabel") or sub:IsA("ImageButton") or sub:IsA("Decal")) then
							local rImg = sub:IsA("Decal") and tostring(sub.Texture or "") or tostring(sub.Image or "")
							if rImg ~= "" then entry.imageId = rImg end
						elseif (sub:IsA("NumberValue") or sub:IsA("IntValue")) and type(sub.Value) == "number" and sub.Value > 0 and sub.Value < 1e15 then
							local sn = cleanStr(sub.Name)
							if string.find(sn, "income", 1, true) or string.find(sn, "money", 1, true) or string.find(sn, "cash", 1, true) or string.find(sn, "rate", 1, true) or string.find(sn, "value", 1, true) then
								if not entry.incomeNum or sub.Value > entry.incomeNum then
									entry.incomeNum = sub.Value
								end
							end
						elseif sub:IsA("StringValue") and string.find(cleanStr(sub.Name), "rar", 1, true) and sub.Value ~= "" then
							entry.rarity = sub.Value
						end
					end
					if entry.imageId ~= "" or entry.incomeNum or entry.rarity then
						petDb[rn] = entry
					end
				end
			end
		end
	end)

	cachedOwnedSet = owned
	cachedPetDb = petDb
	return cachedOwnedSet, cachedPetDb
end

local function inspectEggAndPet(entity, prompt, resolvedPos, ownedSet, petDb)
	local rawName = entity.Name
	local petName = nil
	local rarity = "Comum"
	local rarityColor = Color3.fromRGB(148, 163, 184)
	local imageId = ""
	local incomeNum = nil
	local incomeSource = "Est."

	local okAttrs, attrs = pcall(function() return entity:GetAttributes() end)
	if okAttrs and type(attrs) == "table" then
		for k, v in pairs(attrs) do
			local kl = cleanStr(tostring(k))
			if type(v) == "string" and v ~= "" then
				if string.find(kl, "pet", 1, true) or string.find(kl, "reward", 1, true) or string.find(kl, "hatches", 1, true) then
					petName = v
				elseif string.find(kl, "rar", 1, true) then
					rarity = v
				elseif string.find(kl, "img", 1, true) or string.find(kl, "icon", 1, true) then
					imageId = v
				else
					local parsed = parseMoneyText(v)
					if parsed and (not incomeNum or parsed > incomeNum) then
						incomeNum = parsed
						incomeSource = "Atributo"
					end
				end
			elseif type(v) == "number" and v > 0 then
				if string.find(kl, "money", 1, true) or string.find(kl, "cash", 1, true) or string.find(kl, "income", 1, true) or string.find(kl, "rate", 1, true) or string.find(kl, "value", 1, true) then
					if v < 1e15 and (not incomeNum or v > incomeNum) then
						incomeNum = v
						incomeSource = "Atributo"
					end
				end
			end
		end
	end

	for _, d in ipairs(entity:GetDescendants()) do
		if imageId == "" and (d:IsA("ImageLabel") or d:IsA("ImageButton") or d:IsA("Decal")) then
			local img = d:IsA("Decal") and tostring(d.Texture or "") or tostring(d.Image or "")
			if img ~= "" and not string.find(cleanStr(img), "prompt", 1, true) then
				imageId = img
			end
		elseif d:IsA("TextLabel") then
			local txt = tostring(d.Text or "")
			local parsed = parseMoneyText(txt)
			if parsed and (not incomeNum or parsed > incomeNum) then
				incomeNum = parsed
				incomeSource = "HUD/UI"
			end
			local tl = cleanStr(txt)
			if tl ~= "" and not string.find(tl, "roubar", 1, true) and not string.find(tl, "steal", 1, true) and not string.match(tl, "^%$?[%d%.]+[kmbt]?$") then
				if not petName and #txt >= 3 and #txt <= 34 then
					petName = txt
				end
			end
		elseif d:IsA("NumberValue") or d:IsA("IntValue") then
			local nl = cleanStr(d.Name)
			if (string.find(nl, "money", 1, true) or string.find(nl, "cash", 1, true) or string.find(nl, "income", 1, true) or string.find(nl, "payout", 1, true) or string.find(nl, "price", 1, true) or string.find(nl, "value", 1, true))
				and type(d.Value) == "number" and d.Value > 0 and d.Value < 1e15 then
				if not incomeNum or d.Value > incomeNum then
					incomeNum = d.Value
					incomeSource = "Valor"
				end
			end
		elseif d:IsA("StringValue") then
			local nl = cleanStr(d.Name)
			if string.find(nl, "pet", 1, true) or string.find(nl, "reward", 1, true) then
				if d.Value ~= "" then petName = d.Value end
			elseif string.find(nl, "rar", 1, true) and d.Value ~= "" then
				rarity = d.Value
			end
		end
	end

	local searchKey = cleanStr(petName or rawName)
	for rn, dbEntry in pairs(petDb) do
		if string.find(searchKey, rn, 1, true) or string.find(rn, searchKey, 1, true) then
			if not petName then
				petName = dbEntry.name
			end
			if imageId == "" and dbEntry.imageId ~= "" then
				imageId = dbEntry.imageId
			end
			if dbEntry.incomeNum and (not incomeNum or dbEntry.incomeNum > incomeNum) then
				incomeNum = dbEntry.incomeNum
				incomeSource = "DB/Pet"
			end
			if dbEntry.rarity and rarity == "Comum" then
				rarity = dbEntry.rarity
			end
			break
		end
	end

	local finalPetName = petName or (GenericPromptPartNames[cleanStr(rawName)] and "Ovo Misterioso" or string.gsub(rawName, "[Ee]gg", "Pet"))
	local combinedText = cleanStr(rawName .. " " .. finalPetName .. " " .. rarity)

	if string.find(combinedText, "secret", 1, true) or string.find(combinedText, "secreto", 1, true) or string.find(combinedText, "mandibulini", 1, true) then
		rarity = "Secreto"
		rarityColor = Color3.fromRGB(236, 72, 153)
		if not incomeNum then incomeNum = 45000000 end
	elseif string.find(combinedText, "mythic", 1, true) or string.find(combinedText, "mitico", 1, true) or string.find(combinedText, "mítico", 1, true) then
		rarity = "Mítico"
		rarityColor = Color3.fromRGB(168, 85, 247)
		if not incomeNum then incomeNum = 34000000 end
	elseif string.find(combinedText, "legend", 1, true) or string.find(combinedText, "lendario", 1, true) or string.find(combinedText, "lendário", 1, true) then
		rarity = "Lendário"
		rarityColor = Color3.fromRGB(250, 204, 21)
		if not incomeNum then incomeNum = 26500000 end
	elseif string.find(combinedText, "epic", 1, true) or string.find(combinedText, "epico", 1, true) or string.find(combinedText, "épico", 1, true) then
		rarity = "Épico"
		rarityColor = Color3.fromRGB(59, 130, 246)
		if not incomeNum then incomeNum = 16000000 end
	elseif string.find(combinedText, "rare", 1, true) or string.find(combinedText, "raro", 1, true) then
		rarity = "Raro"
		rarityColor = Color3.fromRGB(34, 197, 94)
		if not incomeNum then incomeNum = 9500000 end
	else
		if not incomeNum then incomeNum = 5000000 end
	end

	local isDuplicate = ownedSet[cleanStr(finalPetName)] or ownedSet[cleanStr(rawName)] or false
	local diffFromRef = incomeNum - PET_BENCHMARK_VALUE
	local beatsBenchmark = incomeNum > PET_BENCHMARK_VALUE

	return {
		obj = entity,
		prompt = prompt,
		pos = resolvedPos or getTargetPosition(entity),
		eggName = rawName,
		petName = finalPetName,
		rarity = rarity,
		rarityColor = rarityColor,
		imageId = imageId,
		incomeNum = incomeNum,
		incomeText = formatCompactValue(incomeNum),
		incomeSource = incomeSource,
		isDuplicate = isDuplicate,
		beatsBenchmark = beatsBenchmark,
		diffText = (beatsBenchmark and "+" or "") .. formatCompactValue(math.abs(diffFromRef)) .. (beatsBenchmark and " > $22M" or " < $22M"),
	}
end

local function scanStealableEggsPro()
	local entries = {}
	local seen = {}
	local ownedSet, petDb = refreshEggMetadataCache(os.clock())

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") or containsAny(desc.Name, EggDetectKeywords) then
			local entity, prompt, pos = isStealableEggCandidate(desc)
			if entity and pos then
				local okId, dbgId = pcall(function() return entity:GetDebugId() end)
				local key = (okId and tostring(dbgId)) or tostring(entity)
				if not seen[key] then
					seen[key] = true
					local info = inspectEggAndPet(entity, prompt, pos, ownedSet, petDb)
					if info.pos then
						table.insert(entries, info)
					end
				end
			end
		end
	end

	table.sort(entries, function(a, b)
		if (a.incomeNum or 0) ~= (b.incomeNum or 0) then
			return (a.incomeNum or 0) > (b.incomeNum or 0)
		end
		return a.petName < b.petName
	end)

	return entries
end

local function findSafeZonePosition(hrpPos)
	local playerNameClean = cleanStr(LocalPlayer.Name)
	local fallbackSafe = nil
	local fallbackDist = math.huge

	for _, desc in ipairs(Workspace:GetChildren()) do
		if LocalPlayer.Character and desc == LocalPlayer.Character then
			continue
		end
		local n = cleanStr(desc.Name)
		local pos = getTargetPosition(desc)
		if pos then
			if playerNameClean ~= "" and string.find(n, playerNameClean, 1, true) then
				return pos
			end
			if containsAny(n, SafeZoneKeywords) then
				local d = (pos - hrpPos).Magnitude
				if d < fallbackDist then
					fallbackDist = d
					fallbackSafe = pos
				end
			end
		end
	end

	if fallbackSafe then
		return fallbackSafe
	end

	local nearestSpawn = nil
	local nearestSpawnDist = math.huge
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("SpawnLocation") then
			local dist = (d.Position - hrpPos).Magnitude
			if dist < nearestSpawnDist then
				nearestSpawnDist = dist
				nearestSpawn = d.Position
			end
		end
	end

	return nearestSpawn
end

local function firePromptReliably(prompt, targetPos)
	if not prompt or not prompt.Parent then return false end
	local fired = false

	pcall(function()
		prompt.Enabled = true
		prompt.HoldDuration = 0
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = math.max(prompt.MaxActivationDistance or 15, 50)
	end)

	if fireproximityprompt then
		local ok = pcall(function()
			fireproximityprompt(prompt)
		end)
		if ok then fired = true end
	end

	if VirtualInputManager then
		local keyCode = Enum.KeyCode.E
		pcall(function()
			if prompt.KeyboardKeyCode then
				keyCode = prompt.KeyboardKeyCode
			end
		end)
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
			task.wait(0.02)
			VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
		end)

		local cam = Workspace.CurrentCamera
		if cam and targetPos then
			local sp, onScreen = cam:WorldToViewportPoint(targetPos)
			local cx = onScreen and sp.X or (cam.ViewportSize.X * 0.5)
			local cy = onScreen and sp.Y or (cam.ViewportSize.Y * 0.5)
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
				task.wait(0.02)
				VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
			end)
		end
		fired = true
	end

	return fired
end

local function stealAndDeliverToSafeZone(eggItem)
	if StealInProgress then return end
	StealInProgress = true

	task.spawn(function()
		local ok = pcall(function()
			local char, hum, hrp = getCharacterParts()
			if not char or not hum or not hrp then
				setStatusText("Pegar Ovo: personagem indisponivel", Color3.fromRGB(245, 158, 11))
				return
			end

			local targetPos = getTargetPosition(eggItem.obj) or eggItem.pos
			if not targetPos then
				setStatusText("Pegar Ovo: ovo nao encontrado no mapa", Color3.fromRGB(245, 158, 11))
				return
			end

			setStatusText("Pegar Ovo: teleportando ao ovo...", Color3.fromRGB(59, 130, 246))
			instantWarpToPosition(char, hum, hrp, targetPos)
			task.wait(0.05)

			setStatusText("Pegar Ovo: roubando ovo...", Color3.fromRGB(239, 68, 68))
			local prompt = eggItem.prompt
			if not prompt or not prompt.Parent then
				_, prompt = resolveRealEggEntity(eggItem.obj)
			end

			for _ = 1, 5 do
				char, hum, hrp = getCharacterParts()
				if not char or not hum or not hrp then break end
				local curPos = getTargetPosition(eggItem.obj) or targetPos
				instantWarpToPosition(char, hum, hrp, curPos)
				firePromptReliably(prompt, curPos)
				task.wait(0.04)
			end

			local safePos = findSafeZonePosition(hrp.Position)
			if safePos then
				setStatusText("Pegar Ovo: levando para zona segura...", Color3.fromRGB(34, 197, 94))
				for _ = 1, 20 do
					char, hum, hrp = getCharacterParts()
					if not char or not hum or not hrp then break end
					local flatSafe = Vector3.new(safePos.X, hrp.Position.Y, safePos.Z)
					local dist = (flatSafe - hrp.Position).Magnitude
					if dist <= 6 then
						break
					end
					if dist > 40 then
						instantWarpToPosition(char, hum, hrp, safePos)
					else
						moveStepAntiRubberband(char, hum, hrp, safePos, 24)
					end
					task.wait(0.04)
				end
				setStatusText("Pegar Ovo: entregue na zona segura!", Color3.fromRGB(34, 197, 94))
			else
				setStatusText("Pegar Ovo: roubado! (zona segura nao achada)", Color3.fromRGB(59, 130, 246))
			end
		end)

		if not ok then
			setStatusText("Pegar Ovo: erro ao tentar roubar", Color3.fromRGB(239, 68, 68))
		end
		StealInProgress = false
	end)
end

local function updateBoletoButtonUI()
	if not BoletoBadge or not BoletoStroke or not BoletoToggleBtn then return end
	if AntiBoletoEnabled then
		BoletoBadge.Text = "ON"
		tweenProp(BoletoBadge, {BackgroundColor3 = Color3.fromRGB(34, 197, 94), TextColor3 = Color3.fromRGB(12, 24, 16)})
		tweenProp(BoletoStroke, {Color = Color3.fromRGB(34, 197, 94)})
		tweenProp(BoletoToggleBtn, {BackgroundColor3 = Color3.fromRGB(24, 42, 32)})
	else
		BoletoBadge.Text = "OFF"
		tweenProp(BoletoBadge, {BackgroundColor3 = Color3.fromRGB(58, 60, 74), TextColor3 = Color3.fromRGB(205, 210, 224)})
		tweenProp(BoletoStroke, {Color = Color3.fromRGB(56, 58, 72)})
		tweenProp(BoletoToggleBtn, {BackgroundColor3 = Color3.fromRGB(27, 28, 36)})
	end
end

local function updateAutoCutButtonUI()
	if not AutoCutBadge or not AutoCutStroke or not AutoCutToggleBtn then return end
	if AutoCutEnabled then
		AutoCutBadge.Text = "ON"
		tweenProp(AutoCutBadge, {BackgroundColor3 = Color3.fromRGB(59, 130, 246), TextColor3 = Color3.fromRGB(255, 255, 255)})
		tweenProp(AutoCutStroke, {Color = Color3.fromRGB(59, 130, 246)})
		tweenProp(AutoCutToggleBtn, {BackgroundColor3 = Color3.fromRGB(24, 35, 54)})
	else
		AutoCutBadge.Text = "OFF"
		tweenProp(AutoCutBadge, {BackgroundColor3 = Color3.fromRGB(58, 60, 74), TextColor3 = Color3.fromRGB(205, 210, 224)})
		tweenProp(AutoCutStroke, {Color = Color3.fromRGB(56, 58, 72)})
		tweenProp(AutoCutToggleBtn, {BackgroundColor3 = Color3.fromRGB(27, 28, 36)})
	end
end

local function updateAutoBossButtonUI()
	if not AutoBossBadge or not AutoBossStroke or not AutoBossToggleBtn then return end
	if AutoBossEnabled then
		AutoBossBadge.Text = "ON"
		tweenProp(AutoBossBadge, {BackgroundColor3 = Color3.fromRGB(239, 68, 68), TextColor3 = Color3.fromRGB(255, 255, 255)})
		tweenProp(AutoBossStroke, {Color = Color3.fromRGB(239, 68, 68)})
		tweenProp(AutoBossToggleBtn, {BackgroundColor3 = Color3.fromRGB(48, 22, 26)})
	else
		AutoBossBadge.Text = "OFF"
		tweenProp(AutoBossBadge, {BackgroundColor3 = Color3.fromRGB(58, 60, 74), TextColor3 = Color3.fromRGB(205, 210, 224)})
		tweenProp(AutoBossStroke, {Color = Color3.fromRGB(56, 58, 72)})
		tweenProp(AutoBossToggleBtn, {BackgroundColor3 = Color3.fromRGB(27, 28, 36)})
	end
end

local function rebuildEggCards(entries)
	if not EggScroll then return end
	for _, child in ipairs(EggScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	if EggTitle then
		EggTitle.Text = string.format("Inspector Ovos (%d) • $22M", #entries)
	end

	if #entries == 0 then
		local emptyRow = Instance.new("Frame")
		emptyRow.Size = UDim2.new(1, -6, 0, 62)
		emptyRow.BackgroundColor3 = Color3.fromRGB(26, 28, 38)
		emptyRow.BorderSizePixel = 0
		emptyRow.Parent = EggScroll
		Instance.new("UICorner", emptyRow).CornerRadius = UDim.new(0, 7)

		local eLbl = Instance.new("TextLabel")
		eLbl.Size = UDim2.new(1, -14, 1, 0)
		eLbl.Position = UDim2.new(0, 7, 0, 0)
		eLbl.BackgroundTransparency = 1
		eLbl.Text = "Nenhum ovo/pet detectado no mapa.\nChegue perto de uma base/ovo ou clique em ↻"
		eLbl.TextWrapped = true
		eLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
		eLbl.TextSize = 10
		eLbl.Font = Enum.Font.GothamMedium
		eLbl.Parent = emptyRow
	else
		for _, item in ipairs(entries) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -6, 0, 68)
			row.BackgroundColor3 = item.beatsBenchmark and Color3.fromRGB(26, 36, 34) or Color3.fromRGB(26, 28, 38)
			row.BorderSizePixel = 0
			row.Parent = EggScroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

			local rStroke = Instance.new("UIStroke")
			rStroke.Color = item.rarityColor
			rStroke.Thickness = 1.1
			rStroke.Parent = row

			local imgBox = Instance.new("ImageLabel")
			imgBox.Size = UDim2.new(0, 44, 0, 44)
			imgBox.Position = UDim2.new(0, 7, 0.5, -22)
			imgBox.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
			imgBox.Image = item.imageId or ""
			imgBox.ScaleType = Enum.ScaleType.Fit
			imgBox.Parent = row
			Instance.new("UICorner", imgBox).CornerRadius = UDim.new(0, 7)

			local imgFallback = Instance.new("TextLabel")
			imgFallback.Size = UDim2.new(1, 0, 1, 0)
			imgFallback.BackgroundTransparency = 1
			imgFallback.Visible = (item.imageId == nil or item.imageId == "")
			imgFallback.Text = string.sub(item.rarity, 1, 3)
			imgFallback.TextColor3 = item.rarityColor
			imgFallback.TextSize = 10
			imgFallback.Font = Enum.Font.GothamBold
			imgFallback.Parent = imgBox

			local petLbl = Instance.new("TextLabel")
			petLbl.Size = UDim2.new(1, -132, 0, 16)
			petLbl.Position = UDim2.new(0, 56, 0, 5)
			petLbl.BackgroundTransparency = 1
			petLbl.Text = string.format("%s [%s]", item.petName, item.rarity)
			petLbl.TextTruncate = Enum.TextTruncate.AtEnd
			petLbl.TextXAlignment = Enum.TextXAlignment.Left
			petLbl.TextColor3 = Color3.fromRGB(248, 250, 252)
			petLbl.TextSize = 10
			petLbl.Font = Enum.Font.GothamBold
			petLbl.Parent = row

			local moneyLbl = Instance.new("TextLabel")
			moneyLbl.Size = UDim2.new(1, -132, 0, 15)
			moneyLbl.Position = UDim2.new(0, 56, 0, 22)
			moneyLbl.BackgroundTransparency = 1
			moneyLbl.Text = string.format("Pet: %s (%s)", item.incomeText, item.diffText)
			moneyLbl.TextTruncate = Enum.TextTruncate.AtEnd
			moneyLbl.TextXAlignment = Enum.TextXAlignment.Left
			moneyLbl.TextColor3 = item.beatsBenchmark and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(251, 191, 36)
			moneyLbl.TextSize = 9
			moneyLbl.Font = Enum.Font.GothamBold
			moneyLbl.Parent = row

			local dupLbl = Instance.new("TextLabel")
			dupLbl.Size = UDim2.new(1, -132, 0, 14)
			dupLbl.Position = UDim2.new(0, 56, 0, 38)
			dupLbl.BackgroundTransparency = 1
			dupLbl.Text = item.isDuplicate and "Status: REPETIDO • " .. item.eggName or "Status: NOVO • " .. item.eggName
			dupLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dupLbl.TextXAlignment = Enum.TextXAlignment.Left
			dupLbl.TextColor3 = item.isDuplicate and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(56, 189, 248)
			dupLbl.TextSize = 9
			dupLbl.Font = Enum.Font.GothamMedium
			dupLbl.Parent = row

			local stealBtn = Instance.new("TextButton")
			stealBtn.Size = UDim2.new(0, 68, 0, 26)
			stealBtn.Position = UDim2.new(1, -74, 0.5, -13)
			stealBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
			stealBtn.Text = "Pegar Ovo"
			stealBtn.TextColor3 = Color3.fromRGB(12, 24, 16)
			stealBtn.TextSize = 9
			stealBtn.Font = Enum.Font.GothamBold
			stealBtn.Parent = row
			Instance.new("UICorner", stealBtn).CornerRadius = UDim.new(0, 6)

			stealBtn.MouseButton1Click:Connect(function()
				stealAndDeliverToSafeZone(item)
			end)
		end
	end

	if EggListLayout then
		EggScroll.CanvasSize = UDim2.new(0, 0, 0, EggListLayout.AbsoluteContentSize.Y + 8)
	end
end

local function refreshEggListNow(forceMeta)
	if forceMeta then
		lastEggMetaScan = 0
	end
	pcall(function()
		local found = scanStealableEggsPro()
		rebuildEggCards(found)
		if not AutoCutEnabled and not AutoBossEnabled and not StealInProgress then
			setStatusText(string.format("Inspector Ovos: %d encontrados", #found), Color3.fromRGB(34, 197, 94))
		end
	end)
end

local function startEggListLoop()
	if EggScannerRunning then return end
	EggScannerRunning = true

	task.spawn(function()
		while EggListOpen do
			if not EggListMinimized then
				refreshEggListNow(false)
			end
			task.wait(1.0)
		end
		EggScannerRunning = false
	end)
end

local function setEggListState(open)
	EggListOpen = open
	if EggPanel then
		EggPanel.Visible = EggListOpen
	end
	if EggListOpen then
		EggListMinimized = false
		if EggPanel then
			EggPanel.Size = UDim2.new(0, 276, 0, 286)
		end
		if EggScroll then
			EggScroll.Visible = true
		end
		if EggMinBtn then
			EggMinBtn.Text = "-"
		end
		refreshEggListNow(true)
		startEggListLoop()
	end
end

local function setMenuState(visible)
	MenuVisible = visible
	if MainFrame then
		MainFrame.Visible = MenuVisible
	end
	if OpenCircleBtn then
		OpenCircleBtn.Text = MenuVisible and "×" or "✦"
		tweenProp(OpenCircleBtn, {
			BackgroundColor3 = MenuVisible and Color3.fromRGB(28, 29, 38) or Color3.fromRGB(59, 130, 246),
			Size = MenuVisible and UDim2.new(0, 44, 0, 44) or UDim2.new(0, 48, 0, 48)
		}, 0.14)
	end
	if CircleStroke then
		tweenProp(CircleStroke, {
			Color = MenuVisible and Color3.fromRGB(115, 125, 155) or Color3.fromRGB(147, 197, 253)
		}, 0.14)
	end
end

local function autoCutStep()
	if not AutoCutEnabled then return end

	local tfg = getTreadmillGameGui()
	if not tfg or not isMiniGameRunning(tfg) then
		if not AutoBossEnabled then
			setStatusText(string.format("Aguardando esteira  •  %.3fs", autoCutInterval), Color3.fromRGB(245, 158, 11))
		end
		return
	end

	local field = tfg:FindFirstChild("Field")
	if not field or not field:IsA("GuiObject") then
		return
	end

	local fPos = field.AbsolutePosition
	local fSize = field.AbsoluteSize
	if fSize.X < 30 or fSize.Y < 30 then return end

	local minX, maxX = fPos.X, fPos.X + fSize.X
	local minY, maxY = fPos.Y, fPos.Y + fSize.Y
	local fieldCenterX = minX + (fSize.X * 0.5)
	local fieldCenterY = minY + (fSize.Y * 0.5)

	local dangerZones = getBoletoDangerZones(tfg)
	local fruits = {}
	local now = os.clock()
	local speedSum, speedSamples = 0, 0

	for _, d in ipairs(field:GetDescendants()) do
		if d:IsA("GuiObject") and isGuiActuallyVisible(d) and isFruitVisual(d, field) then
			local pos = d.AbsolutePosition
			local size = d.AbsoluteSize
			if size.X >= 10 and size.Y >= 10 and size.X <= 260 and size.Y <= 260 then
				local cx = pos.X + (size.X * 0.5)
				local cy = pos.Y + (size.Y * 0.5)

				local spd, vx, vy, valid = measureSmoothedMotion(d, cx, cy, now)
				if valid and spd > 0 then
					speedSum += spd
					speedSamples += 1
				end

				local leadX = math.clamp(vx * LEAD_SECONDS, -MAX_LEAD_PX, MAX_LEAD_PX)
				local leadY = math.clamp(vy * LEAD_SECONDS, -MAX_LEAD_PX, MAX_LEAD_PX)
				local targetX = cx + leadX
				local targetY = cy + leadY

				local lastHit = HitCooldown[d]
				local onCooldown = lastHit and ((now - lastHit) < HIT_COOLDOWN_SEC)

				if not onCooldown
					and targetX >= (minX + FIELD_INNER_PADDING) and targetX <= (maxX - FIELD_INNER_PADDING)
					and targetY >= (minY + FIELD_INNER_PADDING) and targetY <= (maxY - FIELD_INNER_PADDING) then
					if isPointSafeFromBoleto(targetX, targetY, dangerZones) then
						local distCenter = math.sqrt((cx - fieldCenterX)^2 + (cy - fieldCenterY)^2)
						table.insert(fruits, {
							obj = d,
							x = targetX,
							y = targetY,
							vx = vx,
							vy = vy,
							distCenter = distCenter,
							area = size.X * size.Y
						})
					end
				end
			end
		end
	end

	if speedSamples > 0 then
		local avgFrameSpeed = speedSum / speedSamples
		measuredSpeedPxSec = (measuredSpeedPxSec > 0)
			and ((measuredSpeedPxSec * 0.7) + (avgFrameSpeed * 0.3))
			or avgFrameSpeed
	end

	table.sort(fruits, function(a, b)
		if math.abs(a.area - b.area) > 250 then
			return a.area > b.area
		end
		return a.distCenter < b.distCenter
	end)

	local clicked = 0
	for _, f in ipairs(fruits) do
		if not AutoCutEnabled then break end
		if isPointSafeFromBoleto(f.x, f.y, dangerZones) then
			if cutFruitAt(f.x, f.y, f.vx, f.vy, minX, maxX, minY, maxY, dangerZones) then
				HitCooldown[f.obj] = now
				clicked += 1
			end
		end
	end

	updateSpeedDisplay()
	if not AutoBossEnabled then
		setStatusText(
			string.format("Frutas: %d  •  Cortes: %d  •  %.3fs", #fruits, clicked, autoCutInterval),
			Color3.fromRGB(59, 130, 246)
		)
	end
end

local function startAutoCutLoop()
	if AutoCutLoopRunning then return end
	AutoCutLoopRunning = true
	refreshCaches()
	updateAutoCutButtonUI()

	task.spawn(function()
		while AutoCutEnabled do
			pcall(autoCutStep)
			task.wait(autoCutInterval)
		end
		AutoCutLoopRunning = false
		updateAutoCutButtonUI()
	end)
end

local function stopAutoCutLoop()
	AutoCutEnabled = false
	table.clear(MotionTracker)
	table.clear(HitCooldown)
	updateAutoCutButtonUI()
	if not AutoBossEnabled then
		setStatusText(string.format("Auto-Cortar OFF  •  %.3fs", autoCutInterval), Color3.fromRGB(113, 113, 122))
	end
end

local function autoBossStep()
	local char, hum, hrp = getCharacterParts()
	if not char or not hum or not hrp then
		setStatusText("Auto-Boss: aguardando personagem...", Color3.fromRGB(245, 158, 11))
		return
	end

	local now = os.clock()
	local crystalPos, bossPos, portalPos, portalPrompt = scanArenaAndPortal(hrp.Position, now)
	local goalPos = crystalPos or bossPos
	local modeLabel = crystalPos and "Cristal" or (bossPos and "Boss" or nil)

	if not goalPos then
		if portalPos then
			local portalDist = (Vector3.new(portalPos.X, hrp.Position.Y, portalPos.Z) - hrp.Position).Magnitude
			if portalDist > 6 then
				setStatusText(string.format("Auto-Boss: indo ao portal (%.0fm)", portalDist), Color3.fromRGB(168, 85, 247))
				moveStepAntiRubberband(char, hum, hrp, portalPos)
			else
				setStatusText("Auto-Boss: entrando no portal...", Color3.fromRGB(168, 85, 247))
				if (now - lastPortalAttempt) >= PORTAL_RETRY_DELAY then
					lastPortalAttempt = now
					if portalPrompt and portalPrompt.Enabled then
						pcall(function() fireproximityprompt(portalPrompt) end)
					end
					pcall(function()
						hrp.CFrame = CFrame.new(portalPos + Vector3.new(0, 1, 0))
					end)
				end
			end
		else
			setStatusText("Auto-Boss: aguardando portal...", Color3.fromRGB(245, 158, 11))
		end
		return
	end

	local tool = equipBatFromBackpack(char, hum)
	if not tool then
		setStatusText("Auto-Boss: bastao nao encontrado", Color3.fromRGB(245, 158, 11))
		return
	end

	local flatDist = (Vector3.new(goalPos.X, hrp.Position.Y, goalPos.Z) - hrp.Position).Magnitude
	if flatDist > BOSS_ATTACK_RANGE then
		setStatusText(string.format("Auto-Boss: indo ao %s (%.0fm)", modeLabel, flatDist), Color3.fromRGB(239, 68, 68))
		moveStepAntiRubberband(char, hum, hrp, goalPos)
	else
		setStatusText(string.format("Auto-Boss: batendo no %s!", modeLabel), Color3.fromRGB(34, 197, 94))
		attackTarget(char, hrp, tool, goalPos)
	end
end

local function startAutoBossLoop()
	if AutoBossLoopRunning then return end
	AutoBossLoopRunning = true
	lastTargetScan = 0
	updateAutoBossButtonUI()

	task.spawn(function()
		while AutoBossEnabled do
			pcall(autoBossStep)
			task.wait(BOSS_STEP_DELAY)
		end
		AutoBossLoopRunning = false
		updateAutoBossButtonUI()
	end)
end

local function stopAutoBossLoop()
	AutoBossEnabled = false
	updateAutoBossButtonUI()
	if not AutoCutEnabled then
		setStatusText(string.format("Auto-Boss OFF  •  %.3fs", autoCutInterval), Color3.fromRGB(113, 113, 122))
	end
end

----------------------------------------------------------------
-- INTERFACE (GUI - ORION V34)
----------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FruitGameHelperUI"
ScreenGui.ResetOnSpawn = false

local parented = false
if gethui then
	pcall(function()
		ScreenGui.Parent = gethui()
		parented = true
	end)
end
if not parented and syn and syn.protect_gui then
	pcall(function()
		syn.protect_gui(ScreenGui)
		ScreenGui.Parent = CoreGui
		parented = true
	end)
end
if not parented then
	pcall(function()
		ScreenGui.Parent = CoreGui
		parented = true
	end)
end
if not parented then
	ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

OpenCircleBtn = Instance.new("TextButton")
OpenCircleBtn.Name = "OpenCircleButton"
OpenCircleBtn.Size = UDim2.new(0, 44, 0, 44)
OpenCircleBtn.Position = UDim2.new(0.025, 0, 0.16, 0)
OpenCircleBtn.BackgroundColor3 = Color3.fromRGB(28, 29, 38)
OpenCircleBtn.Text = "×"
OpenCircleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenCircleBtn.TextSize = 18
OpenCircleBtn.Font = Enum.Font.GothamBold
OpenCircleBtn.AutoButtonColor = true
OpenCircleBtn.Active = true
OpenCircleBtn.Draggable = true
OpenCircleBtn.Parent = ScreenGui
Instance.new("UICorner", OpenCircleBtn).CornerRadius = UDim.new(1, 0)

CircleStroke = Instance.new("UIStroke")
CircleStroke.Color = Color3.fromRGB(115, 125, 155)
CircleStroke.Thickness = 1.6
CircleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
CircleStroke.Parent = OpenCircleBtn

MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320, 0, 376)
MainFrame.Position = UDim2.new(0.24, 0, 0.52, -188)
MainFrame.BackgroundColor3 = Color3.fromRGB(17, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(48, 50, 66)
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Color3.fromRGB(23, 24, 33)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local AccentBar = Instance.new("Frame")
AccentBar.Size = UDim2.new(0, 4, 0, 20)
AccentBar.Position = UDim2.new(0, 12, 0.5, -10)
AccentBar.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
AccentBar.BorderSizePixel = 0
AccentBar.Parent = TopBar
Instance.new("UICorner", AccentBar).CornerRadius = UDim.new(1, 0)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -110, 0, 18)
Title.Position = UDim2.new(0, 24, 0, 6)
Title.BackgroundTransparency = 1
Title.Text = "ORION  •  FRUTAS & BOSS"
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(248, 250, 252)
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.Parent = TopBar

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(1, -110, 0, 14)
SubTitle.Position = UDim2.new(0, 24, 0, 23)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "Inspector Pro de Pets & Ovos  •  V34"
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.TextColor3 = Color3.fromRGB(148, 163, 184)
SubTitle.TextSize = 10
SubTitle.Font = Enum.Font.GothamMedium
SubTitle.Parent = TopBar

local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.new(0, 28, 0, 28)
HideBtn.Position = UDim2.new(1, -38, 0.5, -14)
HideBtn.Text = "—"
HideBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
HideBtn.BackgroundColor3 = Color3.fromRGB(36, 38, 52)
HideBtn.Font = Enum.Font.GothamBold
HideBtn.TextSize = 13
HideBtn.Parent = TopBar
Instance.new("UICorner", HideBtn).CornerRadius = UDim.new(0, 7)

BoletoToggleBtn = Instance.new("TextButton")
BoletoToggleBtn.Size = UDim2.new(1, -24, 0, 46)
BoletoToggleBtn.Position = UDim2.new(0, 12, 0, 52)
BoletoToggleBtn.BackgroundColor3 = Color3.fromRGB(27, 28, 36)
BoletoToggleBtn.Text = ""
BoletoToggleBtn.AutoButtonColor = false
BoletoToggleBtn.Active = true
BoletoToggleBtn.Parent = MainFrame
Instance.new("UICorner", BoletoToggleBtn).CornerRadius = UDim.new(0, 8)

BoletoStroke = Instance.new("UIStroke")
BoletoStroke.Color = Color3.fromRGB(56, 58, 72)
BoletoStroke.Thickness = 1
BoletoStroke.Parent = BoletoToggleBtn

local BoletoTitle = Instance.new("TextLabel")
BoletoTitle.Size = UDim2.new(1, -78, 0, 18)
BoletoTitle.Position = UDim2.new(0, 12, 0, 6)
BoletoTitle.BackgroundTransparency = 1
BoletoTitle.Text = "Desativar Boletos"
BoletoTitle.TextXAlignment = Enum.TextXAlignment.Left
BoletoTitle.TextColor3 = Color3.fromRGB(241, 245, 249)
BoletoTitle.TextSize = 12
BoletoTitle.Font = Enum.Font.GothamBold
BoletoTitle.Parent = BoletoToggleBtn

local BoletoDesc = Instance.new("TextLabel")
BoletoDesc.Size = UDim2.new(1, -78, 0, 15)
BoletoDesc.Position = UDim2.new(0, 12, 0, 24)
BoletoDesc.BackgroundTransparency = 1
BoletoDesc.Text = "Bloqueia e desvia de boletos na esteira"
BoletoDesc.TextXAlignment = Enum.TextXAlignment.Left
BoletoDesc.TextColor3 = Color3.fromRGB(148, 163, 184)
BoletoDesc.TextSize = 10
BoletoDesc.Font = Enum.Font.Gotham
BoletoDesc.Parent = BoletoToggleBtn

BoletoBadge = Instance.new("TextLabel")
BoletoBadge.Size = UDim2.new(0, 48, 0, 24)
BoletoBadge.Position = UDim2.new(1, -60, 0.5, -12)
BoletoBadge.BackgroundColor3 = Color3.fromRGB(58, 60, 74)
BoletoBadge.Text = "OFF"
BoletoBadge.TextColor3 = Color3.fromRGB(205, 210, 224)
BoletoBadge.TextSize = 10
BoletoBadge.Font = Enum.Font.GothamBold
BoletoBadge.Parent = BoletoToggleBtn
Instance.new("UICorner", BoletoBadge).CornerRadius = UDim.new(0, 6)

AutoCutToggleBtn = Instance.new("TextButton")
AutoCutToggleBtn.Size = UDim2.new(1, -24, 0, 46)
AutoCutToggleBtn.Position = UDim2.new(0, 12, 0, 103)
AutoCutToggleBtn.BackgroundColor3 = Color3.fromRGB(27, 28, 36)
AutoCutToggleBtn.Text = ""
AutoCutToggleBtn.AutoButtonColor = false
AutoCutToggleBtn.Active = true
AutoCutToggleBtn.Parent = MainFrame
Instance.new("UICorner", AutoCutToggleBtn).CornerRadius = UDim.new(0, 8)

AutoCutStroke = Instance.new("UIStroke")
AutoCutStroke.Color = Color3.fromRGB(56, 58, 72)
AutoCutStroke.Thickness = 1
AutoCutStroke.Parent = AutoCutToggleBtn

local AutoCutTitle = Instance.new("TextLabel")
AutoCutTitle.Size = UDim2.new(1, -78, 0, 18)
AutoCutTitle.Position = UDim2.new(0, 12, 0, 6)
AutoCutTitle.BackgroundTransparency = 1
AutoCutTitle.Text = "Auto-Cortar Frutas"
AutoCutTitle.TextXAlignment = Enum.TextXAlignment.Left
AutoCutTitle.TextColor3 = Color3.fromRGB(241, 245, 249)
AutoCutTitle.TextSize = 12
AutoCutTitle.Font = Enum.Font.GothamBold
AutoCutTitle.Parent = AutoCutToggleBtn

local AutoCutDesc = Instance.new("TextLabel")
AutoCutDesc.Size = UDim2.new(1, -78, 0, 15)
AutoCutDesc.Position = UDim2.new(0, 12, 0, 24)
AutoCutDesc.BackgroundTransparency = 1
AutoCutDesc.Text = "Mira suavizada com arrasto automático"
AutoCutDesc.TextXAlignment = Enum.TextXAlignment.Left
AutoCutDesc.TextColor3 = Color3.fromRGB(148, 163, 184)
AutoCutDesc.TextSize = 10
AutoCutDesc.Font = Enum.Font.Gotham
AutoCutDesc.Parent = AutoCutToggleBtn

AutoCutBadge = Instance.new("TextLabel")
AutoCutBadge.Size = UDim2.new(0, 48, 0, 24)
AutoCutBadge.Position = UDim2.new(1, -60, 0.5, -12)
AutoCutBadge.BackgroundColor3 = Color3.fromRGB(58, 60, 74)
AutoCutBadge.Text = "OFF"
AutoCutBadge.TextColor3 = Color3.fromRGB(205, 210, 224)
AutoCutBadge.TextSize = 10
AutoCutBadge.Font = Enum.Font.GothamBold
AutoCutBadge.Parent = AutoCutToggleBtn
Instance.new("UICorner", AutoCutBadge).CornerRadius = UDim.new(0, 6)

AutoBossToggleBtn = Instance.new("TextButton")
AutoBossToggleBtn.Size = UDim2.new(1, -24, 0, 46)
AutoBossToggleBtn.Position = UDim2.new(0, 12, 0, 154)
AutoBossToggleBtn.BackgroundColor3 = Color3.fromRGB(27, 28, 36)
AutoBossToggleBtn.Text = ""
AutoBossToggleBtn.AutoButtonColor = false
AutoBossToggleBtn.Active = true
AutoBossToggleBtn.Parent = MainFrame
Instance.new("UICorner", AutoBossToggleBtn).CornerRadius = UDim.new(0, 8)

AutoBossStroke = Instance.new("UIStroke")
AutoBossStroke.Color = Color3.fromRGB(56, 58, 72)
AutoBossStroke.Thickness = 1
AutoBossStroke.Parent = AutoBossToggleBtn

local AutoBossTitle = Instance.new("TextLabel")
AutoBossTitle.Size = UDim2.new(1, -78, 0, 18)
AutoBossTitle.Position = UDim2.new(0, 12, 0, 6)
AutoBossTitle.BackgroundTransparency = 1
AutoBossTitle.Text = "Auto-Boss (Portal + Bastão)"
AutoBossTitle.TextXAlignment = Enum.TextXAlignment.Left
AutoBossTitle.TextColor3 = Color3.fromRGB(241, 245, 249)
AutoBossTitle.TextSize = 12
AutoBossTitle.Font = Enum.Font.GothamBold
AutoBossTitle.Parent = AutoBossToggleBtn

local AutoBossDesc = Instance.new("TextLabel")
AutoBossDesc.Size = UDim2.new(1, -78, 0, 15)
AutoBossDesc.Position = UDim2.new(0, 12, 0, 24)
AutoBossDesc.BackgroundTransparency = 1
AutoBossDesc.Text = "Modo leve: entra no portal, equipa e bate"
AutoBossDesc.TextXAlignment = Enum.TextXAlignment.Left
AutoBossDesc.TextColor3 = Color3.fromRGB(148, 163, 184)
AutoBossDesc.TextSize = 10
AutoBossDesc.Font = Enum.Font.Gotham
AutoBossDesc.Parent = AutoBossToggleBtn

AutoBossBadge = Instance.new("TextLabel")
AutoBossBadge.Size = UDim2.new(0, 48, 0, 24)
AutoBossBadge.Position = UDim2.new(1, -60, 0.5, -12)
AutoBossBadge.BackgroundColor3 = Color3.fromRGB(58, 60, 74)
AutoBossBadge.Text = "OFF"
AutoBossBadge.TextColor3 = Color3.fromRGB(205, 210, 224)
AutoBossBadge.TextSize = 10
AutoBossBadge.Font = Enum.Font.GothamBold
AutoBossBadge.Parent = AutoBossToggleBtn
Instance.new("UICorner", AutoBossBadge).CornerRadius = UDim.new(0, 6)

EggListBtn = Instance.new("TextButton")
EggListBtn.Size = UDim2.new(1, -24, 0, 42)
EggListBtn.Position = UDim2.new(0, 12, 0, 205)
EggListBtn.BackgroundColor3 = Color3.fromRGB(30, 44, 38)
EggListBtn.Text = "Abrir Lista De Ovos Brasileiros"
EggListBtn.TextColor3 = Color3.fromRGB(134, 239, 172)
EggListBtn.Font = Enum.Font.GothamBold
EggListBtn.TextSize = 11
EggListBtn.AutoButtonColor = true
EggListBtn.Parent = MainFrame
Instance.new("UICorner", EggListBtn).CornerRadius = UDim.new(0, 8)

local EggBtnStroke = Instance.new("UIStroke")
EggBtnStroke.Color = Color3.fromRGB(34, 197, 94)
EggBtnStroke.Thickness = 1
EggBtnStroke.Parent = EggListBtn

local SpeedFrame = Instance.new("Frame")
SpeedFrame.Size = UDim2.new(1, -24, 0, 42)
SpeedFrame.Position = UDim2.new(0, 12, 0, 252)
SpeedFrame.BackgroundColor3 = Color3.fromRGB(24, 25, 33)
SpeedFrame.BorderSizePixel = 0
SpeedFrame.Parent = MainFrame
Instance.new("UICorner", SpeedFrame).CornerRadius = UDim.new(0, 8)

local SpeedStroke = Instance.new("UIStroke")
SpeedStroke.Color = Color3.fromRGB(46, 48, 62)
SpeedStroke.Thickness = 1
SpeedStroke.Parent = SpeedFrame

local FasterBtn = Instance.new("TextButton")
FasterBtn.Size = UDim2.new(0, 58, 0, 28)
FasterBtn.Position = UDim2.new(0, 8, 0.5, -14)
FasterBtn.Text = "- Rap."
FasterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FasterBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
FasterBtn.Font = Enum.Font.GothamBold
FasterBtn.TextSize = 11
FasterBtn.Parent = SpeedFrame
Instance.new("UICorner", FasterBtn).CornerRadius = UDim.new(0, 6)

SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, -140, 1, 0)
SpeedLabel.Position = UDim2.new(0, 70, 0, 0)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = string.format("%.3fs  •  0 px/s", autoCutInterval)
SpeedLabel.TextColor3 = Color3.fromRGB(226, 232, 240)
SpeedLabel.TextSize = 11
SpeedLabel.Font = Enum.Font.GothamSemibold
SpeedLabel.Parent = SpeedFrame

local SlowerBtn = Instance.new("TextButton")
SlowerBtn.Size = UDim2.new(0, 58, 0, 28)
SlowerBtn.Position = UDim2.new(1, -66, 0.5, -14)
SlowerBtn.Text = "+ Lent."
SlowerBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
SlowerBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
SlowerBtn.Font = Enum.Font.GothamBold
SlowerBtn.TextSize = 11
SlowerBtn.Parent = SpeedFrame
Instance.new("UICorner", SlowerBtn).CornerRadius = UDim.new(0, 6)

local StatusCard = Instance.new("Frame")
StatusCard.Size = UDim2.new(1, -24, 0, 34)
StatusCard.Position = UDim2.new(0, 12, 0, 300)
StatusCard.BackgroundColor3 = Color3.fromRGB(21, 22, 29)
StatusCard.BorderSizePixel = 0
StatusCard.Parent = MainFrame
Instance.new("UICorner", StatusCard).CornerRadius = UDim.new(0, 8)

local StatusStroke = Instance.new("UIStroke")
StatusStroke.Color = Color3.fromRGB(42, 44, 56)
StatusStroke.Thickness = 1
StatusStroke.Parent = StatusCard

StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(0, 12, 0.5, -4)
StatusDot.BackgroundColor3 = Color3.fromRGB(113, 113, 122)
StatusDot.BorderSizePixel = 0
StatusDot.Parent = StatusCard
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -28, 1, 0)
StatusLabel.Position = UDim2.new(0, 26, 0, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = string.format("Aguardando ativacao  •  %.3fs", autoCutInterval)
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextColor3 = Color3.fromRGB(186, 196, 212)
StatusLabel.TextSize = 11
StatusLabel.Font = Enum.Font.GothamMedium
StatusLabel.Parent = StatusCard

EggPanel = Instance.new("Frame")
EggPanel.Name = "BrazilianEggsPanel"
EggPanel.Size = UDim2.new(0, 276, 0, 286)
EggPanel.Position = UDim2.new(0.62, 0, 0.22, 0)
EggPanel.BackgroundColor3 = Color3.fromRGB(18, 19, 26)
EggPanel.BorderSizePixel = 0
EggPanel.Visible = false
EggPanel.Active = true
EggPanel.Draggable = true
EggPanel.Parent = ScreenGui
Instance.new("UICorner", EggPanel).CornerRadius = UDim.new(0, 10)

local EggPanelStroke = Instance.new("UIStroke")
EggPanelStroke.Color = Color3.fromRGB(52, 56, 74)
EggPanelStroke.Thickness = 1.2
EggPanelStroke.Parent = EggPanel

local EggHeader = Instance.new("Frame")
EggHeader.Size = UDim2.new(1, 0, 0, 38)
EggHeader.BackgroundColor3 = Color3.fromRGB(24, 26, 36)
EggHeader.BorderSizePixel = 0
EggHeader.Parent = EggPanel
Instance.new("UICorner", EggHeader).CornerRadius = UDim.new(0, 10)

EggTitle = Instance.new("TextLabel")
EggTitle.Size = UDim2.new(1, -94, 1, 0)
EggTitle.Position = UDim2.new(0, 10, 0, 0)
EggTitle.BackgroundTransparency = 1
EggTitle.Text = "Inspector Ovos (0) • $22M"
EggTitle.TextXAlignment = Enum.TextXAlignment.Left
EggTitle.TextColor3 = Color3.fromRGB(248, 250, 252)
EggTitle.TextSize = 11
EggTitle.Font = Enum.Font.GothamBold
EggTitle.Parent = EggHeader

EggRefreshBtn = Instance.new("TextButton")
EggRefreshBtn.Size = UDim2.new(0, 24, 0, 24)
EggRefreshBtn.Position = UDim2.new(1, -84, 0.5, -12)
EggRefreshBtn.Text = "↻"
EggRefreshBtn.TextColor3 = Color3.fromRGB(147, 197, 253)
EggRefreshBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
EggRefreshBtn.Font = Enum.Font.GothamBold
EggRefreshBtn.TextSize = 13
EggRefreshBtn.Parent = EggHeader
Instance.new("UICorner", EggRefreshBtn).CornerRadius = UDim.new(0, 6)

EggMinBtn = Instance.new("TextButton")
EggMinBtn.Size = UDim2.new(0, 24, 0, 24)
EggMinBtn.Position = UDim2.new(1, -56, 0.5, -12)
EggMinBtn.Text = "-"
EggMinBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
EggMinBtn.BackgroundColor3 = Color3.fromRGB(40, 43, 58)
EggMinBtn.Font = Enum.Font.GothamBold
EggMinBtn.TextSize = 14
EggMinBtn.Parent = EggHeader
Instance.new("UICorner", EggMinBtn).CornerRadius = UDim.new(0, 6)

EggCloseBtn = Instance.new("TextButton")
EggCloseBtn.Size = UDim2.new(0, 24, 0, 24)
EggCloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
EggCloseBtn.Text = "×"
EggCloseBtn.TextColor3 = Color3.fromRGB(254, 202, 202)
EggCloseBtn.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
EggCloseBtn.Font = Enum.Font.GothamBold
EggCloseBtn.TextSize = 14
EggCloseBtn.Parent = EggHeader
Instance.new("UICorner", EggCloseBtn).CornerRadius = UDim.new(0, 6)

EggScroll = Instance.new("ScrollingFrame")
EggScroll.Size = UDim2.new(1, -12, 1, -46)
EggScroll.Position = UDim2.new(0, 6, 0, 42)
EggScroll.BackgroundTransparency = 1
EggScroll.ScrollBarThickness = 3
EggScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
EggScroll.Parent = EggPanel

EggListLayout = Instance.new("UIListLayout")
EggListLayout.Padding = UDim.new(0, 6)
EggListLayout.SortOrder = Enum.SortOrder.LayoutOrder
EggListLayout.Parent = EggScroll

BoletoToggleBtn.MouseButton1Click:Connect(function()
	AntiBoletoEnabled = not AntiBoletoEnabled
	updateBoletoButtonUI()
	if AntiBoletoEnabled then
		startBoletoLoop()
	else
		stopBoletoLoop()
	end
end)

AutoCutToggleBtn.MouseButton1Click:Connect(function()
	AutoCutEnabled = not AutoCutEnabled
	if AutoCutEnabled then
		startAutoCutLoop()
	else
		stopAutoCutLoop()
	end
end)

AutoBossToggleBtn.MouseButton1Click:Connect(function()
	AutoBossEnabled = not AutoBossEnabled
	if AutoBossEnabled then
		startAutoBossLoop()
	else
		stopAutoBossLoop()
	end
end)

EggListBtn.MouseButton1Click:Connect(function()
	setEggListState(not EggListOpen)
end)

EggRefreshBtn.MouseButton1Click:Connect(function()
	refreshEggListNow(true)
end)

EggMinBtn.MouseButton1Click:Connect(function()
	EggListMinimized = not EggListMinimized
	EggMinBtn.Text = EggListMinimized and "+" or "-"
	if EggScroll then
		EggScroll.Visible = not EggListMinimized
	end
	if EggPanel then
		EggPanel.Size = EggListMinimized and UDim2.new(0, 276, 0, 38) or UDim2.new(0, 276, 0, 286)
	end
end)

EggCloseBtn.MouseButton1Click:Connect(function()
	setEggListState(false)
end)

FasterBtn.MouseButton1Click:Connect(function()
	autoCutInterval = math.max(MIN_INTERVAL, autoCutInterval - STEP_INTERVAL)
	updateSpeedDisplay()
end)

SlowerBtn.MouseButton1Click:Connect(function()
	autoCutInterval = math.min(MAX_INTERVAL, autoCutInterval + STEP_INTERVAL)
	updateSpeedDisplay()
end)

OpenCircleBtn.MouseButton1Click:Connect(function()
	setMenuState(not MenuVisible)
end)

HideBtn.MouseButton1Click:Connect(function()
	setMenuState(false)
end)
