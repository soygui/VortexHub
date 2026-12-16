local okRoot, errRoot = pcall(function()
	repeat task.wait() until game:IsLoaded()

	local CG = game:GetService("CoreGui")
	local P = game:GetService("Players")
	local L = game:GetService("Lighting")
	local W = game:GetService("Workspace")
	local TS = game:GetService("TweenService")
	local UIS = game:GetService("UserInputService")
	local RS = game:GetService("RunService")
	local VU = game:GetService("VirtualUser")
	local PPS = game:GetService("ProximityPromptService")
	local HS = game:GetService("HttpService")

	local LP = P.LocalPlayer
	if not LP then
		repeat task.wait() LP = P.LocalPlayer until LP
	end

	local function getTargetParent()
		if type(gethui) == "function" then
			local ok, res = pcall(gethui)
			if ok and typeof(res) == "Instance" then
				return res
			end
		end
		local okGui, plrGui = pcall(function() return LP:FindFirstChildOfClass("PlayerGui") end)
		if okGui and plrGui then
			return plrGui
		end
		return CG
	end

	local TP = getTargetParent()
	if TP then
		local old = TP:FindFirstChild("VortexGraphicsHub")
		if old then
			pcall(function() old:Destroy() end)
		end
	end

	local SFName = "VortexHub_Config.json"
	local HC = {
		Shaders=false, FpsBoost=false, WallBlur=true, Fog=false, MotionBlur=false,
		Fullbright=false, PlayerLight=false, AutoTime=false, RandomRain=false,
		ESPPlayer=false, ESPNPC=false, DangerESP=false, TeleportTool=false,
		InstantInteract=false, PlayerMods=false, NoCooldown=false, InfJump=false,
		Noclip=false, WalkSpeed=16, JumpPower=50, FOV=70, AntiFling=false,
		AntiVoid=false, AntiAfk=false, AutoRejoin=false, Notifications=true,
		SelectedTheme="Orion", Whitelist=true, AntiLag=false, ESPMaxDistance=1000,
		Freecam=false, Aimbot=false, SilentAim=false, AimPart="Cabeça",
		SafeSpeedMode=true, AntiResetStats=true, AntiRubberband=true,
		AntiCheatAlert=true, MenuProtection=false
	}

	local function cloneConfig(src)
		local out = {}
		for k, v in pairs(src) do out[k] = v end
		return out
	end

	local function saveC()
		_G.VortexHub_Backup = cloneConfig(HC)
		pcall(function()
			if type(writefile) == "function" then
				local encoded = HS:JSONEncode(HC)
				writefile(SFName, encoded)
			end
		end)
	end

	local function loadC()
		local loadedAny = false
		pcall(function()
			if type(readfile) == "function" and type(isfile) == "function" and isfile(SFName) then
				local raw = readfile(SFName)
				if type(raw) == "string" and #raw > 1 then
					local s, d = pcall(function() return HS:JSONDecode(raw) end)
					if s and type(d) == "table" then
						for k, v in pairs(d) do
							if HC[k] ~= nil then HC[k] = v loadedAny = true end
						end
					end
				end
			end
		end)
		if not loadedAny and type(_G.VortexHub_Backup) == "table" then
			for k, v in pairs(_G.VortexHub_Backup) do
				if HC[k] ~= nil then HC[k] = v end
			end
		end
		_G.VortexHub_Backup = cloneConfig(HC)
	end
	loadC()

	local st = {
		shOn=HC.Shaders, fpsOn=HC.FpsBoost, wbOn=HC.WallBlur, fgOn=HC.Fog, mbOn=HC.MotionBlur,
		fbOn=HC.Fullbright, plOn=HC.PlayerLight, atOn=HC.AutoTime, rrOn=HC.RandomRain,
		epOn=HC.ESPPlayer, enOn=HC.ESPNPC, dEspOn=HC.DangerESP, ttOn=HC.TeleportTool,
		iiOn=HC.InstantInteract, pmOn=HC.PlayerMods, ncOn=HC.NoCooldown, ijOn=HC.InfJump,
		nclOn=HC.Noclip, pSpd=HC.WalkSpeed, pJmp=HC.JumpPower, pFov=HC.FOV, afOn=HC.AntiFling,
		avOn=HC.AntiVoid, aaOn=HC.AntiAfk, arOn=HC.AutoRejoin, jelOn=HC.Notifications,
		wlOn=HC.Whitelist, antiLagOn=HC.AntiLag, espMaxDistance=HC.ESPMaxDistance,
		freecamOn=HC.Freecam, aimbotOn=HC.Aimbot, silentAimOn=HC.SilentAim,
		selectedAimPart=HC.AimPart, safeSpdOn=HC.SafeSpeedMode, antiResetOn=HC.AntiResetStats,
		antiRbOn=HC.AntiRubberband, acAlertOn=HC.AntiCheatAlert, menuProtOn=HC.MenuProtection, pDead=false
	}

	local cn = {}
	local ECol = {PName="#00FFFF", PHP="#32FF32", PDist="#FFAA00", NName="#FF4444", NHP="#32FF32", NDist="#FFAA00"}
	local tNPC, tPly, tDNPC = {}, {}, {}
	local OL = {
		GS=L.GlobalShadows, B=L.Brightness, EDS=L.EnvironmentDiffuseScale, ESS=L.EnvironmentSpecularScale,
		FS=L.FogStart, FE=L.FogEnd, FC=L.FogColor, CT=L.ClockTime, A=L.Ambient, OA=L.OutdoorAmbient,
		T=L.Technology, SS=L.ShadowSoftness
	}

	local tiFast = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tiNotifIn = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local tiNotifOut = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

	local function clrCE()
		for _, v in pairs(L:GetChildren()) do
			if v.Name:match("Vortex") and v.Name ~= "VortexMotionBlur" and v.Name ~= "VortexWallBlur" and v.Name ~= "VortexDeathFade" then
				pcall(function() v:Destroy() end)
			end
		end
	end

	local dF = L:FindFirstChild("VortexDeathFade")
	if not dF then
		dF = Instance.new("ColorCorrectionEffect", L)
		dF.Name = "VortexDeathFade"
		dF.Brightness = 0
		dF.Contrast = 0
	end

	local fCache = {}
	local function isFriend(plr)
		if not st.wlOn then return false end
		if not plr or plr == LP then return false end
		if fCache[plr.UserId] ~= nil then return fCache[plr.UserId] end
		local suc, res = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
		if suc then fCache[plr.UserId] = res return res end
		return false
	end

	local function stDE(c)
		if not c then return end
		local h = c:WaitForChild("Humanoid", 5)
		if not h then return end
		h.Died:Connect(function()
			st.pDead = true
			local wb = L:FindFirstChild("VortexWallBlur")
			if not wb then wb = Instance.new("BlurEffect", L) wb.Name = "VortexWallBlur" end
			local ti = TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			TS:Create(wb, ti, {Size=45}):Play()
			TS:Create(dF, ti, {Brightness=-1, Contrast=-0.5}):Play()
		end)
	end

	local tT = nil
	local function rTT()
		if tT then pcall(function() tT:Destroy() end) tT = nil end
		if LP:FindFirstChild("Backpack") then
			local b = LP.Backpack:FindFirstChild("TeleportTool")
			if b then pcall(function() b:Destroy() end) end
		end
		if LP.Character then
			local c = LP.Character:FindFirstChild("TeleportTool")
			if c then pcall(function() c:Destroy() end) end
		end
	end

	local sNotif

	local function gTT()
		rTT()
		if not st.ttOn then return end
		local T = Instance.new("Tool")
		T.Name, T.RequiresHandle, T.CanBeDropped = "TeleportTool", false, false
		T.Activated:Connect(function()
			local m = LP:GetMouse()
			if m and m.Hit and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
				LP.Character.HumanoidRootPart.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0, 3, 0))
				if sNotif then sNotif("✨", "Teleporte realizado!", "Success") end
			end
		end)
		local bp = LP:WaitForChild("Backpack", 3)
		if bp then T.Parent = bp tT = T end
	end

	LP.CharacterAdded:Connect(function(c)
		st.pDead = false
		if dF then TS:Create(dF, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {Brightness=0, Contrast=0}):Play() end
		local wb = L:FindFirstChild("VortexWallBlur")
		if wb then TS:Create(wb, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {Size=0}):Play() end
		stDE(c)
		if st.ttOn then task.spawn(function() task.wait(0.5) gTT() end) end
	end)
	if LP.Character then stDE(LP.Character) end

	local function gPB(cam, c)
		if not st.wbOn or not cam then return 0 end
		local mB, mD, cD = 12, 45, 45
		local rP = RaycastParams.new()
		rP.FilterType = Enum.RaycastFilterType.Exclude
		rP.FilterDescendantsInstances = {c, cam}
		local ang = {CFrame.Angles(0,0,0), CFrame.Angles(0,math.rad(25),0), CFrame.Angles(0,math.rad(-25),0), CFrame.Angles(math.rad(15),0,0), CFrame.Angles(math.rad(-15),0,0)}
		for _, a in ipairs(ang) do
			local dir = (cam.CFrame * a).LookVector
			local h = W:Raycast(cam.CFrame.Position, dir * mD, rP)
			if h and h.Instance and h.Instance.Transparency < 0.8 and h.Instance.CanCollide and h.Distance < cD then
				cD = h.Distance
			end
		end
		local vS = cam.ViewportSize
		local function ckD(hrp, obj)
			local d = (hrp.Position - cam.CFrame.Position).Magnitude
			if d < mD then
				local sP, oS = cam:WorldToViewportPoint(hrp.Position)
				if oS and sP.X >= 0 and sP.X <= vS.X and sP.Y >= 0 and sP.Y <= vS.Y then
					local ry = W:Raycast(cam.CFrame.Position, (hrp.Position - cam.CFrame.Position), rP)
					if not ry or ry.Instance:IsDescendantOf(obj) then
						if d < cD then cD = d end
					end
				end
			end
		end
		for _, p in ipairs(P:GetPlayers()) do
			if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
				ckD(p.Character.HumanoidRootPart, p.Character)
			end
		end
		for _, o in ipairs(W:GetChildren()) do
			if o:IsA("Model") and o ~= c and o:FindFirstChildOfClass("Humanoid") then
				local tH = o:FindFirstChild("HumanoidRootPart") or o.PrimaryPart
				if tH then ckD(tH, o) end
			end
		end
		if cD < mD then return (1 - (cD / mD)) * mB end
		return 0
	end

	local function cInd(hrp, rP)
		if not hrp then return false end
		local hs = 0
		local off = {Vector3.new(0,0,0), Vector3.new(8,0,0), Vector3.new(-8,0,0), Vector3.new(0,0,8), Vector3.new(0,0,-8)}
		for _, o in ipairs(off) do
			local h = W:Raycast(hrp.Position + o, Vector3.new(0, 120, 0), rP)
			if h and h.Instance and h.Instance.CanCollide and h.Instance.Transparency < 0.5 then
				hs = hs + 1
			end
		end
		return hs >= 3
	end

	local CNPCs = {}
	local function cNPC(o)
		if o:IsA("Model") and o:FindFirstChild("Humanoid") and o:FindFirstChild("HumanoidRootPart") and not P:GetPlayerFromCharacter(o) then
			CNPCs[o] = true
		end
	end
	for _, o in ipairs(W:GetDescendants()) do cNPC(o) end
	W.DescendantAdded:Connect(function(o)
		task.delay(0.25, function()
			if o and o.Parent then
				if o:IsA("Model") then cNPC(o) end
				if o.Parent:IsA("Model") then cNPC(o.Parent) end
			end
		end)
	end)
	W.DescendantRemoving:Connect(function(o)
		if CNPCs[o] then CNPCs[o] = nil end
	end)

	local CTh = {MBG=Color3.fromRGB(36,36,37), TB=Color3.fromRGB(30,30,30), A=Color3.fromRGB(52,152,219)}
	local TE = {Bgs={}, TBs={}, Accs={}, Tgls={}, Txs={}, IC={}, ThemeHooks={}}

	local function appT(m, t, a, tn)
		CTh.MBG, CTh.TB, CTh.A = m, t, a
		if tn then
			HC.SelectedTheme = tn
			saveC()
		end
		for _, f in pairs(TE.Bgs) do if f and f.Parent then f.BackgroundColor3 = m end end
		for _, f in pairs(TE.TBs) do if f and f.Parent then f.BackgroundColor3 = t end end
		for _, o in pairs(TE.Accs) do
			if o and o.Parent then
				if o:IsA("UIStroke") then o.Color = a
				elseif o:IsA("ImageLabel") then o.ImageColor3 = a
				else o.BackgroundColor3 = a end
			end
		end
		for _, tx in pairs(TE.Txs) do if tx and tx.Parent then tx.TextColor3 = a end end
		for bg, sF in pairs(TE.Tgls) do
			if bg and bg.Parent and type(sF) == "function" then
				local isOn = sF()
				TS:Create(bg, tiFast, {BackgroundColor3 = isOn and a or Color3.fromRGB(68,68,76)}):Play()
			end
		end
		for _, hk in pairs(TE.ThemeHooks) do
			pcall(hk, m, t, a, HC.SelectedTheme)
		end
	end

	local SG = Instance.new("ScreenGui", TP)
	SG.Name = "VortexGraphicsHub"
	SG.ResetOnSpawn = false
	SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local ANotif = {}

	sNotif = function(tl, tx, nt)
		if not st.jelOn and (nt == "Info" or tl == "🟢" or tl == "🔴") then return end
		if tl == "Alvo" then
			for i = #ANotif, 1, -1 do
				local v = ANotif[i]
				if v:FindFirstChild("NTitle") and v.NTitle.Text == "Alvo" then
					pcall(function() v:Destroy() end)
					table.remove(ANotif, i)
				end
			end
			for i, v in ipairs(ANotif) do
				TS:Create(v, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(1, -326, 1, -92 - ((i - 1) * 78))}):Play()
			end
		end
		local cls = {Error=Color3.fromRGB(255,75,95), Info=CTh.A, Success=Color3.fromRGB(50,245,140)}
		local cc = cls[nt] or cls.Info
		local icn = nt == "Error" and "⚠️" or (nt == "Success" and "⚡" or "✨")
		local tagTxt = nt == "Error" and "ALERTA" or (nt == "Success" and "ATIVO" or "INFO")

		local NF = Instance.new("Frame", SG)
		NF.Size, NF.Position, NF.BackgroundColor3, NF.BorderSizePixel, NF.ClipsDescendants = UDim2.new(0,308,0,68), UDim2.new(1,24,1,-92-(#ANotif*78)), Color3.fromRGB(22,22,28), 0, true
		Instance.new("UICorner", NF).CornerRadius = UDim.new(0,10)

		local grad = Instance.new("UIGradient", NF)
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(34,34,44)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(20,20,26))
		})
		grad.Rotation = 135

		local sk = Instance.new("UIStroke", NF)
		sk.Color, sk.Thickness, sk.Transparency = cc, 1.4, 0.18

		local Sd = Instance.new("Frame", NF)
		Sd.Size, Sd.BackgroundColor3, Sd.BorderSizePixel = UDim2.new(0,5,1,0), cc, 0
		Instance.new("UICorner", Sd).CornerRadius = UDim.new(0,10)

		local Badge = Instance.new("Frame", NF)
		Badge.Size, Badge.Position, Badge.BackgroundColor3, Badge.BorderSizePixel = UDim2.new(0,42,0,42), UDim2.new(0,13,0.5,-21), Color3.fromRGB(32,32,42), 0
		Instance.new("UICorner", Badge).CornerRadius = UDim.new(0,10)
		local bSk = Instance.new("UIStroke", Badge) bSk.Color, bSk.Thickness, bSk.Transparency = cc, 1, 0.35

		local Ic = Instance.new("TextLabel", Badge)
		Ic.Size, Ic.BackgroundTransparency, Ic.Text, Ic.TextColor3, Ic.Font, Ic.TextSize = UDim2.new(1,0,1,0), 1, icn, cc, Enum.Font.GothamBlack, 20

		local Txt = Instance.new("TextLabel", NF)
		Txt.Name = "NTitle"
		Txt.Size, Txt.Position, Txt.BackgroundTransparency, Txt.Text, Txt.TextColor3, Txt.Font, Txt.TextSize, Txt.TextXAlignment = UDim2.new(1,-125,0,18), UDim2.new(0,63,0,8), 1, tl, Color3.fromRGB(255,255,255), Enum.Font.GothamBlack, 13, Enum.TextXAlignment.Left
		Txt.TextTruncate = Enum.TextTruncate.AtEnd

		local Pill = Instance.new("Frame", NF)
		Pill.Size, Pill.Position, Pill.BackgroundColor3, Pill.BorderSizePixel = UDim2.new(0,54,0,16), UDim2.new(1,-64,0,10), Color3.fromRGB(35,35,46), 0
		Instance.new("UICorner", Pill).CornerRadius = UDim.new(1,0)
		local pSk = Instance.new("UIStroke", Pill) pSk.Color, pSk.Thickness, pSk.Transparency = cc, 1, 0.4
		local PillLbl = Instance.new("TextLabel", Pill)
		PillLbl.Size, PillLbl.BackgroundTransparency, PillLbl.Text, PillLbl.TextColor3, PillLbl.Font, PillLbl.TextSize = UDim2.new(1,0,1,0), 1, tagTxt, cc, Enum.Font.GothamBlack, 9

		local Dsc = Instance.new("TextLabel", NF)
		Dsc.Size, Dsc.Position, Dsc.BackgroundTransparency, Dsc.Text, Dsc.TextColor3, Dsc.Font, Dsc.TextSize, Dsc.TextWrapped, Dsc.TextXAlignment = UDim2.new(1,-74,0,28), UDim2.new(0,63,0,28), 1, tx, Color3.fromRGB(215,218,230), Enum.Font.GothamMedium, 11, true, Enum.TextXAlignment.Left
		Dsc.RichText = true

		local PBg = Instance.new("Frame", NF)
		PBg.Size, PBg.Position, PBg.BackgroundColor3, PBg.BorderSizePixel = UDim2.new(1,0,0,3), UDim2.new(0,0,1,-3), Color3.fromRGB(32,32,40), 0
		Instance.new("UICorner", PBg).CornerRadius = UDim.new(0,6)

		local PBar = Instance.new("Frame", PBg)
		PBar.Size, PBar.BackgroundColor3, PBar.BorderSizePixel = UDim2.new(1,0,1,0), cc, 0
		Instance.new("UICorner", PBar).CornerRadius = UDim.new(0,6)

		table.insert(ANotif, NF)
		TS:Create(NF, tiNotifIn, {Position = UDim2.new(1,-326,1,-92-(#ANotif-1)*78)}):Play()
		TS:Create(PBar, TweenInfo.new(4, Enum.EasingStyle.Linear), {Size = UDim2.new(0,0,1,0)}):Play()

		task.delay(4, function()
			if NF.Parent then
				local oT = TS:Create(NF, tiNotifOut, {Position = UDim2.new(1,24,1,NF.Position.Y.Offset)})
				oT:Play()
				oT.Completed:Connect(function()
					pcall(function() NF:Destroy() end)
					for i, v in ipairs(ANotif) do if v == NF then table.remove(ANotif, i) break end end
					for i, v in ipairs(ANotif) do
						TS:Create(v, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(1,-326,1,-92-((i-1)*78))}):Play()
					end
				end)
			end
		end)
	end

	local OBtn = Instance.new("TextButton", SG)
	OBtn.Size, OBtn.Position, OBtn.BackgroundColor3, OBtn.Text, OBtn.TextColor3, OBtn.Font, OBtn.TextSize, OBtn.Visible = UDim2.new(0,52,0,52), UDim2.new(0,20,0,20), Color3.fromRGB(36,36,37), "⚡\nOPEN", Color3.fromRGB(255,255,255), Enum.Font.GothamBlack, 12, false
	Instance.new("UICorner", OBtn).CornerRadius = UDim.new(0,12)
	local oBtnSk = Instance.new("UIStroke", OBtn) oBtnSk.Color, oBtnSk.Thickness, oBtnSk.Transparency = CTh.A, 1.5, 0.25 table.insert(TE.Accs, oBtnSk)
	table.insert(TE.Bgs, OBtn)

	local MF = Instance.new("Frame", SG)
	MF.Size, MF.Position, MF.BackgroundColor3, MF.Active, MF.Draggable = UDim2.new(0,480,0,530), UDim2.new(0.5,-240,0.5,-265), CTh.MBG, true, true
	Instance.new("UICorner", MF).CornerRadius = UDim.new(0,10)
	local mfSk = Instance.new("UIStroke", MF) mfSk.Color, mfSk.Thickness, mfSk.Transparency = CTh.A, 1.35, 0.25 table.insert(TE.Accs, mfSk)
	table.insert(TE.Bgs, MF)

	local TB = Instance.new("Frame", MF)
	TB.Size, TB.BackgroundColor3 = UDim2.new(1,0,0,40), CTh.TB
	Instance.new("UICorner", TB).CornerRadius = UDim.new(0,10) table.insert(TE.TBs, TB)

	local PIco = Instance.new("ImageLabel", TB)
	PIco.Size, PIco.Position, PIco.BackgroundColor3, PIco.BorderSizePixel, PIco.ClipsDescendants = UDim2.new(0,26,0,26), UDim2.new(0,10,0.5,-13), Color3.fromRGB(50,50,50), 0, true
	Instance.new("UICorner", PIco).CornerRadius = UDim.new(1,0)
	local pIcoSk = Instance.new("UIStroke", PIco) pIcoSk.Color, pIcoSk.Thickness = CTh.A, 1.2 table.insert(TE.Accs, pIcoSk)
	task.spawn(function()
		pcall(function()
			PIco.Image = P:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
	end)

	local Ttl = Instance.new("TextLabel", TB)
	Ttl.Size, Ttl.Position, Ttl.Text, Ttl.TextColor3, Ttl.Font, Ttl.TextSize, Ttl.BackgroundTransparency, Ttl.TextXAlignment = UDim2.new(1,-80,1,0), UDim2.new(0,45,0,0), "⚡ Vortex Hub V18 - Supreme", Color3.fromRGB(255,255,255), Enum.Font.GothamBlack, 14, 1, Enum.TextXAlignment.Left

	local CBn = Instance.new("TextButton", TB)
	CBn.Size, CBn.Position, CBn.BackgroundTransparency, CBn.Text, CBn.TextColor3, CBn.Font, CBn.TextSize = UDim2.new(0,40,0,40), UDim2.new(1,-40,0,0), 1, "X", Color3.fromRGB(220,220,225), Enum.Font.GothamBlack, 16
	CBn.MouseButton1Click:Connect(function() MF.Visible = false OBtn.Visible = true end)
	OBtn.MouseButton1Click:Connect(function() MF.Visible = true OBtn.Visible = false end)

	local TC = Instance.new("Frame", MF)
	TC.Size, TC.Position, TC.BackgroundTransparency = UDim2.new(1,0,0,30), UDim2.new(0,0,0,40), 1

	local tabButtonsList = {}
	local activeTabBtn = nil

	local function cTB(n, px, w)
		local B = Instance.new("TextButton", TC)
		B.Size, B.Position, B.BackgroundColor3, B.Text, B.TextColor3, B.Font, B.TextSize = UDim2.new(w or 0.125,0,1,0), UDim2.new(px,0,0,0), Color3.fromRGB(30,30,30), n, Color3.fromRGB(160,160,170), Enum.Font.GothamBold, 10
		Instance.new("UICorner", B).CornerRadius = UDim.new(0,5)
		local bSk = Instance.new("UIStroke", B) bSk.Color, bSk.Thickness, bSk.Transparency = CTh.A, 1, 0.75
		table.insert(tabButtonsList, {Btn=B, Stroke=bSk})
		return B
	end

	local tMB, tEB, tPB, tPrB, tHB, tThB, tVB, tDCB =
		cTB("🔧 Princ.",0,0.125), cTB("👁️ ESPS",0.125,0.125), cTB("👤 Player",0.250,0.125), cTB("🛡️ Prot.",0.375,0.125),
		cTB("📜 Hist.",0.500,0.125), cTB("🎨 Temas",0.625,0.125), cTB("👀 Viewer & Loop",0.750,0.125), cTB("⚔️ Comb.",0.875,0.125)
	activeTabBtn = tMB

	local function refreshTabsVisual()
		for _, item in ipairs(tabButtonsList) do
			local isAct = (item.Btn == activeTabBtn)
			item.Btn.BackgroundColor3 = isAct and Color3.fromRGB(48,48,58) or Color3.fromRGB(30,30,34)
			item.Btn.TextColor3 = isAct and CTh.A or Color3.fromRGB(170,170,180)
			item.Stroke.Color = CTh.A
			item.Stroke.Transparency = isAct and 0.25 or 0.78
		end
	end
	refreshTabsVisual()
	table.insert(TE.ThemeHooks, refreshTabsVisual)

	local function cScr()
		local S = Instance.new("ScrollingFrame", MF)
		S.Size, S.Position, S.BackgroundTransparency, S.ScrollBarThickness, S.Visible = UDim2.new(1,-20,1,-80), UDim2.new(0,10,0,75), 1, 4, false
		S.AutomaticCanvasSize = Enum.AutomaticSize.Y
		S.CanvasSize = UDim2.new(0,0,0,0)
		S.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
		S.ScrollingDirection = Enum.ScrollingDirection.Y
		local lay = Instance.new("UIListLayout", S)
		lay.Padding, lay.HorizontalAlignment, lay.SortOrder = UDim.new(0,10), Enum.HorizontalAlignment.Center, Enum.SortOrder.LayoutOrder
		local pad = Instance.new("UIPadding", S)
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0,4), UDim.new(0,36)
		lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			S.CanvasSize = UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+48)
		end)
		return S
	end

	local sM, sE, sP, sPr, sH, sTh, sV, sDC = cScr(), cScr(), cScr(), cScr(), cScr(), cScr(), cScr(), cScr()
	sM.Visible = true

	local function sTab(aB)
		activeTabBtn = aB
		local t = {{tMB,sM},{tEB,sE},{tPB,sP},{tPrB,sPr},{tHB,sH},{tThB,sTh},{tVB,sV},{tDCB,sDC}}
		for _, d in pairs(t) do
			d[2].Visible = (d[1] == aB)
		end
		refreshTabsVisual()
	end

	tMB.MouseButton1Click:Connect(function() sTab(tMB) end)
	tEB.MouseButton1Click:Connect(function() sTab(tEB) end)
	tPB.MouseButton1Click:Connect(function() sTab(tPB) end)
	tPrB.MouseButton1Click:Connect(function() sTab(tPrB) end)
	tHB.MouseButton1Click:Connect(function() sTab(tHB) end)
	tThB.MouseButton1Click:Connect(function() sTab(tThB) end)
	tVB.MouseButton1Click:Connect(function() sTab(tVB) end)
	tDCB.MouseButton1Click:Connect(function() sTab(tDCB) end)

	local function cST(n, p)
		local T = Instance.new("TextLabel", p)
		T.Size, T.BackgroundTransparency, T.Text, T.TextColor3, T.Font, T.TextSize, T.TextXAlignment = UDim2.new(1,0,0,25), 1, n, CTh.A, Enum.Font.GothamBlack, 13, Enum.TextXAlignment.Left
		table.insert(TE.Txs, T)
	end

	local function parseIconAndTitle(raw)
		local clean = raw:gsub("<[^>]+>", "")
		local firstWord = clean:match("^%S+")
		if firstWord and #firstWord <= 6 and not firstWord:match("[%w]") then
			local rest = clean:sub(#firstWord + 1):match("^%s*(.+)$") or clean
			return firstWord, rest
		end
		return "⚡", clean
	end

	local function cTog(n, p, iS, cb, ck)
		local F = Instance.new("Frame", p)
		F.Size, F.BackgroundColor3 = UDim2.new(1,0,0,42), Color3.fromRGB(40,40,46)
		Instance.new("UICorner", F).CornerRadius = UDim.new(0,8)
		local fSk = Instance.new("UIStroke", F) fSk.Color, fSk.Thickness, fSk.Transparency = iS and CTh.A or Color3.fromRGB(70,70,80), 1.1, iS and 0.25 or 0.55

		local icChar, titleClean = parseIconAndTitle(n)
		local icBadge = Instance.new("Frame", F)
		icBadge.Size, icBadge.Position, icBadge.BackgroundColor3, icBadge.BorderSizePixel = UDim2.new(0,26,0,26), UDim2.new(0,9,0.5,-13), Color3.fromRGB(28,28,34), 0
		Instance.new("UICorner", icBadge).CornerRadius = UDim.new(0,6)
		local icSk = Instance.new("UIStroke", icBadge) icSk.Color, icSk.Thickness, icSk.Transparency = CTh.A, 1, 0.45

		local icLbl = Instance.new("TextLabel", icBadge)
		icLbl.Size, icLbl.BackgroundTransparency, icLbl.Text, icLbl.TextColor3, icLbl.Font, icLbl.TextSize = UDim2.new(1,0,1,0), 1, icChar, CTh.A, Enum.Font.GothamBlack, 13

		local lbl = Instance.new("TextLabel", F)
		lbl.Size, lbl.Position, lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.BackgroundTransparency, lbl.TextXAlignment = UDim2.new(0.68,0,1,0), UDim2.new(0,42,0,0), titleClean, Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 13, 1, Enum.TextXAlignment.Left
		lbl.RichText = true

		local SB = Instance.new("Frame", F)
		SB.Size, SB.Position, SB.BackgroundColor3 = UDim2.new(0,42,0,22), UDim2.new(1,-56,0.5,-11), iS and CTh.A or Color3.fromRGB(68,68,76)
		Instance.new("UICorner", SB).CornerRadius = UDim.new(1,0)
		local SK = Instance.new("Frame", SB)
		SK.Size, SK.Position, SK.BackgroundColor3 = UDim2.new(0,18,0,18), iS and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9), Color3.fromRGB(255,255,255)
		Instance.new("UICorner", SK).CornerRadius = UDim.new(1,0)

		local flag = iS and true or false
		TE.Tgls[SB] = function() return flag end

		local function syncThemeVisual()
			icLbl.TextColor3 = CTh.A
			icSk.Color = CTh.A
			fSk.Color = flag and CTh.A or Color3.fromRGB(70,70,80)
			fSk.Transparency = flag and 0.22 or 0.55
			SB.BackgroundColor3 = flag and CTh.A or Color3.fromRGB(68,68,76)
		end
		table.insert(TE.ThemeHooks, syncThemeVisual)

		local function sVS(ns)
			flag = ns and true or false
			TS:Create(SB, tiFast, {BackgroundColor3 = flag and CTh.A or Color3.fromRGB(68,68,76)}):Play()
			TS:Create(SK, tiFast, {Position = flag and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9)}):Play()
			TS:Create(fSk, tiFast, {Color = flag and CTh.A or Color3.fromRGB(70,70,80), Transparency = flag and 0.22 or 0.55}):Play()
			if ck then
				HC[ck] = flag
				saveC()
			end
		end

		local B = Instance.new("TextButton", F)
		B.Size, B.BackgroundTransparency, B.Text = UDim2.new(1,0,1,0), 1, ""
		B.MouseButton1Click:Connect(function()
			sVS(not flag)
			if cb then cb(flag) end
		end)

		if ck then
			TE.IC[ck] = function()
				sVS(flag)
				if flag and cb then cb(true) end
			end
		end
		return sVS
	end

	-- Histórico e perfil
	do
		local AJT = {}
		local function sJET(p, et)
			if not st.jelOn or not p then return end
			local isJ = (et == "JOIN")
			local aC = isJ and Color3.fromRGB(0,255,150) or Color3.fromRGB(255,70,90)
			local Tst = Instance.new("Frame", SG)
			Tst.Size, Tst.BackgroundColor3, Tst.BorderSizePixel, Tst.BackgroundTransparency, Tst.ClipsDescendants = UDim2.new(0,284,0,62), Color3.fromRGB(20,20,26), 0, 0.04, true
			Instance.new("UICorner", Tst).CornerRadius = UDim.new(0,10)
			local Sk = Instance.new("UIStroke", Tst) Sk.Color, Sk.Thickness, Sk.Transparency = aC, 1.4, 0.2
			local AB = Instance.new("Frame", Tst) AB.Size, AB.BackgroundColor3, AB.BorderSizePixel = UDim2.new(0,4,1,0), aC, 0
			Instance.new("UICorner", AB).CornerRadius = UDim.new(0,10)
			local Im = Instance.new("ImageLabel", Tst) Im.Size, Im.Position, Im.BackgroundColor3, Im.BackgroundTransparency, Im.BorderSizePixel = UDim2.new(0,42,0,42), UDim2.new(0,12,0.5,-21), Color3.fromRGB(30,30,38), 0.2, 0
			Instance.new("UICorner", Im).CornerRadius = UDim.new(1,0)
			Instance.new("UIStroke", Im).Color = aC
			task.spawn(function()
				pcall(function()
					local c = P:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
					if c and Im.Parent then Im.Image = c end
				end)
			end)
			local TL = Instance.new("TextLabel", Tst) TL.Size, TL.Position, TL.BackgroundTransparency, TL.Text, TL.TextColor3, TL.Font, TL.TextSize, TL.TextXAlignment = UDim2.new(1,-65,0,20), UDim2.new(0,62,0,10), 1, isJ and "🟢 ENTRADA" or "🔴 SAÍDA", aC, Enum.Font.GothamBlack, 11, Enum.TextXAlignment.Left
			local ML = Instance.new("TextLabel", Tst) ML.Size, ML.Position, ML.BackgroundTransparency, ML.Text, ML.TextColor3, ML.Font, ML.TextSize, ML.TextTruncate, ML.TextXAlignment = UDim2.new(1,-68,0,20), UDim2.new(0,62,0,28), 1, (p.DisplayName or "Jogador") .. " (@" .. (p.Name or "unknown") .. ")", Color3.fromRGB(245,245,255), Enum.Font.GothamBold, 12, Enum.TextTruncate.AtEnd, Enum.TextXAlignment.Left
			table.insert(AJT, Tst)
			local tY = -92 - (#AJT - 1) * 70
			Tst.Position = UDim2.new(1,24,1,tY)
			TS:Create(Tst, tiNotifIn, {Position = UDim2.new(1,-298,1,tY)}):Play()
			task.delay(4, function()
				if Tst.Parent then
					local oT = TS:Create(Tst, tiNotifOut, {Position = UDim2.new(1,24,1,Tst.Position.Y.Offset), BackgroundTransparency = 1})
					oT:Play()
					oT.Completed:Connect(function()
						pcall(function() Tst:Destroy() end)
						for i, v in ipairs(AJT) do if v == Tst then table.remove(AJT, i) break end end
						for i, v in ipairs(AJT) do
							TS:Create(v, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(1,-298,1,-92-((i-1)*70))}):Play()
						end
					end)
				end
			end)
		end

		local function openPlayerProfileModal(p)
			if not p then return end
			local ModalBg = Instance.new("Frame", SG) ModalBg.Size, ModalBg.Position, ModalBg.BackgroundColor3, ModalBg.BackgroundTransparency, ModalBg.ZIndex = UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), Color3.fromRGB(0,0,0), 1, 200
			local BlurEffect = Instance.new("BlurEffect", L) BlurEffect.Size, BlurEffect.Name = 15, "VortexProfileBlur"
			local Card = Instance.new("Frame", ModalBg) Card.Size, Card.Position, Card.BackgroundColor3, Card.Active = UDim2.new(0,380,0,240), UDim2.new(0.5,-190,0.5,-120), Color3.fromRGB(22,22,28), true
			Instance.new("UICorner", Card).CornerRadius = UDim.new(0,14)
			local CardStroke = Instance.new("UIStroke", Card) CardStroke.Color, CardStroke.Thickness = CTh.A, 1.5
			local TopHeader = Instance.new("Frame", Card) TopHeader.Size, TopHeader.BackgroundColor3, TopHeader.BorderSizePixel = UDim2.new(1,0,0,45), Color3.fromRGB(28,28,36), 0
			Instance.new("UICorner", TopHeader).CornerRadius = UDim.new(0,14)
			local TitleModal = Instance.new("TextLabel", TopHeader) TitleModal.Size, TitleModal.Position, TitleModal.BackgroundTransparency, TitleModal.Text, TitleModal.TextColor3, TitleModal.Font, TitleModal.TextSize, TitleModal.TextXAlignment = UDim2.new(1,-50,1,0), UDim2.new(0,16,0,0), 1, "⚡ Perfil do Jogador", Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 15, Enum.TextXAlignment.Left
			local CloseBtn = Instance.new("TextButton", TopHeader) CloseBtn.Size, CloseBtn.Position, CloseBtn.BackgroundTransparency, CloseBtn.Text, CloseBtn.TextColor3, CloseBtn.Font, CloseBtn.TextSize = UDim2.new(0,35,0,35), UDim2.new(1,-40,0.5,-17.5), 1, "✕", Color3.fromRGB(200,200,210), Enum.Font.GothamBold, 16
			CloseBtn.MouseButton1Click:Connect(function()
				if BlurEffect then pcall(function() BlurEffect:Destroy() end) end
				pcall(function() ModalBg:Destroy() end)
			end)
			local AvatarBg = Instance.new("Frame", Card) AvatarBg.Size, AvatarBg.Position, AvatarBg.BackgroundColor3, AvatarBg.BorderSizePixel = UDim2.new(0,85,0,85), UDim2.new(0,18,0,60), Color3.fromRGB(30,30,38), 0
			Instance.new("UICorner", AvatarBg).CornerRadius = UDim.new(1,0)
			local AvStk = Instance.new("UIStroke", AvatarBg) AvStk.Color, AvStk.Thickness = CTh.A, 2
			local AvatarImg = Instance.new("ImageLabel", AvatarBg) AvatarImg.Size, AvatarImg.Position, AvatarImg.BackgroundTransparency = UDim2.new(1,-6,1,-6), UDim2.new(0,3,0,3), 1
			Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1,0)
			task.spawn(function()
				pcall(function()
					local thumb = P:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
					if thumb and AvatarImg.Parent then AvatarImg.Image = thumb end
				end)
			end)
			local CreationLbl = Instance.new("TextLabel", Card) CreationLbl.Size, CreationLbl.Position, CreationLbl.BackgroundTransparency, CreationLbl.Text, CreationLbl.TextColor3, CreationLbl.Font, CreationLbl.TextSize = UDim2.new(0,105,0,50), UDim2.new(0,8,0,152), 1, "📅 Criado em:\nCalculando...", Color3.fromRGB(150,150,165), Enum.Font.Gotham, 10
			CreationLbl.TextWrapped, CreationLbl.TextXAlignment = true, Enum.TextXAlignment.Center
			task.spawn(function()
				pcall(function()
					local daysAgo = p.AccountAge or 0
					local approxUnix = math.max(0, os.time() - (daysAgo * 86400))
					if CreationLbl.Parent then
						CreationLbl.Text = "📅 Criado em:\n" .. os.date("%d/%m/%Y", approxUnix) .. " (" .. daysAgo .. " dias)"
					end
				end)
			end)
			local NameLbl = Instance.new("TextLabel", Card) NameLbl.Size, NameLbl.Position, NameLbl.BackgroundTransparency, NameLbl.Text, NameLbl.TextColor3, NameLbl.Font, NameLbl.TextSize = UDim2.new(1,-130,0,24), UDim2.new(0,120,0,58), 1, p.DisplayName or "Jogador", Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 15
			NameLbl.TextXAlignment, NameLbl.TextTruncate = Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
			local UserLbl = Instance.new("TextLabel", Card) UserLbl.Size, UserLbl.Position, UserLbl.BackgroundTransparency, UserLbl.Text, UserLbl.TextColor3, UserLbl.Font, UserLbl.TextSize = UDim2.new(1,-130,0,20), UDim2.new(0,120,0,82), 1, "@" .. (p.Name or "unknown"), Color3.fromRGB(170,170,185), Enum.Font.Gotham, 12
			UserLbl.TextXAlignment, UserLbl.TextTruncate = Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
			local IdLbl = Instance.new("TextLabel", Card) IdLbl.Size, IdLbl.Position, IdLbl.BackgroundTransparency, IdLbl.Text, IdLbl.TextColor3, IdLbl.Font, IdLbl.TextSize = UDim2.new(1,-130,0,20), UDim2.new(0,120,0,105), 1, "ID: " .. tostring(p.UserId), Color3.fromRGB(90,210,255), Enum.Font.GothamBold, 12
			IdLbl.TextXAlignment = Enum.TextXAlignment.Left
			local CopyBtn = Instance.new("TextButton", Card) CopyBtn.Size, CopyBtn.Position, CopyBtn.BackgroundColor3, CopyBtn.Text, CopyBtn.TextColor3, CopyBtn.Font, CopyBtn.TextSize = UDim2.new(1,-36,0,38), UDim2.new(0,18,1,-48), CTh.A, "📋 Copiar ID do Jogador", Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 13
			Instance.new("UICorner", CopyBtn).CornerRadius = UDim.new(0,8)
			CopyBtn.MouseButton1Click:Connect(function()
				if type(setclipboard) == "function" then
					pcall(function() setclipboard(tostring(p.UserId)) end)
					if sNotif then sNotif("Copiado", "ID copiado para a área de transferência!", "Success") end
				else
					if sNotif then sNotif("Erro", "Seu executor não suporta setclipboard.", "Error") end
				end
			end)
		end

		cST("📜 HISTÓRICO DE ENTRADAS E SAÍDAS", sH)
		cTog("🔔 Notificações", sH, st.jelOn, function(v) st.jelOn = v end, "Notifications")
		local HistoryListFrame = Instance.new("ScrollingFrame", sH)
		HistoryListFrame.Size, HistoryListFrame.Position, HistoryListFrame.BackgroundTransparency, HistoryListFrame.ScrollBarThickness, HistoryListFrame.CanvasSize = UDim2.new(1,0,0,2500), UDim2.new(0,0,0,70), 1, 4, UDim2.new(0,0,0,0)
		local HistoryLayout = Instance.new("UIListLayout", HistoryListFrame)
		HistoryLayout.Padding, HistoryLayout.HorizontalAlignment, HistoryLayout.SortOrder = UDim.new(0,8), Enum.HorizontalAlignment.Center, Enum.SortOrder.LayoutOrder
		HistoryLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			HistoryListFrame.CanvasSize = UDim2.new(0,0,0,HistoryLayout.AbsoluteContentSize.Y+15)
		end)

		local trackedHistoryUsers = {}
		local function aLH(p, et)
			if not p then return end
			if et == "JOIN" and trackedHistoryUsers[p.UserId] then return end
			if et == "JOIN" then trackedHistoryUsers[p.UserId] = true end
			if et == "EXIT" then trackedHistoryUsers[p.UserId] = nil end
			local ts, isJ = os.date("%H:%M:%S"), et == "JOIN"
			local aC = isJ and Color3.fromRGB(0,230,120) or Color3.fromRGB(255,65,85)
			local bC = isJ and Color3.fromRGB(25,42,32) or Color3.fromRGB(42,22,26)
			sJET(p, et)
			local IF = Instance.new("TextButton", HistoryListFrame) IF.Size, IF.BackgroundColor3, IF.AutoButtonColor, IF.Text = UDim2.new(1,-10,0,52), Color3.fromRGB(30,30,35), true, ""
			Instance.new("UICorner", IF).CornerRadius = UDim.new(0,8)
			Instance.new("UIStroke", IF).Color = aC
			IF.MouseButton1Click:Connect(function() openPlayerProfileModal(p) end)
			local SB = Instance.new("Frame", IF) SB.Size, SB.BackgroundColor3, SB.BorderSizePixel = UDim2.new(0,5,1,0), aC, 0
			Instance.new("UICorner", SB).CornerRadius = UDim.new(0,8)
			local AB = Instance.new("ImageLabel", IF) AB.Size, AB.Position, AB.BackgroundColor3, AB.BorderSizePixel = UDim2.new(0,36,0,36), UDim2.new(0,12,0.5,-18), bC, 0
			Instance.new("UICorner", AB).CornerRadius = UDim.new(1,0)
			Instance.new("UIStroke", AB).Color = aC
			task.spawn(function()
				pcall(function()
					local c = P:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
					if c and AB.Parent then AB.Image = c end
				end)
			end)
			local NL = Instance.new("TextLabel", IF) NL.Size, NL.Position, NL.BackgroundTransparency, NL.Text, NL.TextColor3, NL.Font, NL.TextSize, NL.TextXAlignment, NL.TextTruncate = UDim2.new(1,-185,0,20), UDim2.new(0,56,0,8), 1, (p.DisplayName or "Jogador") .. " (@" .. (p.Name or "unknown") .. ")", Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
			local TiL = Instance.new("TextLabel", IF) TiL.Size, TiL.Position, TiL.BackgroundTransparency, TiL.Text, TiL.TextColor3, TiL.Font, TiL.TextSize, TiL.TextXAlignment = UDim2.new(1,-185,0,16), UDim2.new(0,56,0,28), 1, "🕒 Horário: " .. ts .. " | ID: " .. tostring(p.UserId), Color3.fromRGB(160,160,170), Enum.Font.Gotham, 10, Enum.TextXAlignment.Left
			local TBx = Instance.new("Frame", IF) TBx.Size, TBx.Position, TBx.BackgroundColor3, TBx.BorderSizePixel = UDim2.new(0,110,0,26), UDim2.new(1,-118,0.5,-13), bC, 0
			Instance.new("UICorner", TBx).CornerRadius = UDim.new(0,6)
			Instance.new("UIStroke", TBx).Color = aC
			local TLL = Instance.new("TextLabel", TBx) TLL.Size, TLL.BackgroundTransparency, TLL.Text, TLL.TextColor3, TLL.Font, TLL.TextSize = UDim2.new(1,0,1,0), 1, isJ and "🟢 CONECTOU" or "🔴 DESCONECTOU", aC, Enum.Font.GothamBlack, 9
		end

		for _, p in ipairs(P:GetPlayers()) do if p ~= LP then aLH(p, "JOIN") end end
		st.aLH = aLH
	end

	local function cSli(n, rT, mV, mxV, cV, p, cb, ck)
		local SF = Instance.new("Frame", p) SF.Size, SF.BackgroundColor3 = UDim2.new(1,0,0,65), Color3.fromRGB(40,40,46)
		Instance.new("UICorner", SF).CornerRadius = UDim.new(0,8)
		local sfSk = Instance.new("UIStroke", SF) sfSk.Color, sfSk.Thickness, sfSk.Transparency = CTh.A, 1, 0.55 table.insert(TE.Accs, sfSk)
		local TL = Instance.new("TextLabel", SF) TL.Size, TL.Position, TL.Text, TL.TextColor3, TL.Font, TL.TextSize, TL.BackgroundTransparency, TL.TextXAlignment = UDim2.new(1,-20,0,20), UDim2.new(0,12,0,6), n .. " [ " .. tostring(cV) .. " ]", Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 13, 1, Enum.TextXAlignment.Left
		local RL = Instance.new("TextLabel", SF) RL.Size, RL.Position, RL.Text, RL.TextColor3, RL.Font, RL.TextSize, RL.BackgroundTransparency, RL.TextXAlignment = UDim2.new(1,-20,0,14), UDim2.new(0,12,0,24), "Recomendado: " .. rT, Color3.fromRGB(165,165,175), Enum.Font.Gotham, 11, 1, Enum.TextXAlignment.Left
		local Tk = Instance.new("Frame", SF) Tk.Size, Tk.Position, Tk.BackgroundColor3 = UDim2.new(1,-24,0,8), UDim2.new(0,12,0,46), Color3.fromRGB(24,24,28)
		Instance.new("UICorner", Tk).CornerRadius = UDim.new(1,0)
		local pI = math.clamp((cV - mV) / (mxV - mV), 0, 1)
		local F = Instance.new("Frame", Tk) F.Size, F.BackgroundColor3 = UDim2.new(pI,0,1,0), CTh.A Instance.new("UICorner", F).CornerRadius = UDim.new(1,0) table.insert(TE.Accs, F)
		local K = Instance.new("Frame", Tk) K.Size, K.AnchorPoint, K.Position, K.BackgroundColor3 = UDim2.new(0,18,0,18), Vector2.new(0.5,0.5), UDim2.new(pI,0,0.5,0), Color3.fromRGB(255,255,255) Instance.new("UICorner", K).CornerRadius = UDim.new(1,0)
		local KS = Instance.new("UIStroke", K) KS.Color, KS.Thickness = CTh.A, 2 table.insert(TE.Accs, KS)
		local HB = Instance.new("TextButton", SF) HB.Size, HB.BackgroundTransparency, HB.Text = UDim2.new(1,0,1,0), 1, ""
		local drag = false
		local function upd(ip)
			local pX = math.clamp(ip.Position.X - Tk.AbsolutePosition.X, 0, Tk.AbsoluteSize.X)
			local pc = Tk.AbsoluteSize.X > 0 and (pX / Tk.AbsoluteSize.X) or 0
			local vl = math.floor(mV + (mxV - mV) * pc)
			TS:Create(F, TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(pc,0,1,0)}):Play()
			TS:Create(K, TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(pc,0,0.5,0)}):Play()
			TL.Text = n .. " [ " .. tostring(vl) .. " ]"
			if ck then HC[ck] = vl saveC() end
			if cb then cb(vl) end
		end
		HB.InputBegan:Connect(function(ip)
			if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then
				drag = true upd(ip)
			end
		end)
		UIS.InputEnded:Connect(function(ip)
			if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then
				drag = false
			end
		end)
		UIS.InputChanged:Connect(function(ip)
			if drag and (ip.UserInputType == Enum.UserInputType.MouseMovement or ip.UserInputType == Enum.UserInputType.Touch) then
				upd(ip)
			end
		end)
		if ck then TE.IC[ck] = function() if cb then cb(cV) end end end
	end

	local function cTSli(mV, mxV, cV, p, cb)
		local SF = Instance.new("Frame", p) SF.Size, SF.BackgroundColor3 = UDim2.new(1,0,0,65), Color3.fromRGB(40,40,46)
		Instance.new("UICorner", SF).CornerRadius = UDim.new(0,8)
		local sfSk = Instance.new("UIStroke", SF) sfSk.Color, sfSk.Thickness, sfSk.Transparency = CTh.A, 1, 0.55 table.insert(TE.Accs, sfSk)
		local TL = Instance.new("TextLabel", SF) TL.Size, TL.Position, TL.TextColor3, TL.Font, TL.TextSize, TL.BackgroundTransparency, TL.TextXAlignment = UDim2.new(0.5,-12,0,20), UDim2.new(0,12,0,6), Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 13, 1, Enum.TextXAlignment.Left
		local TiL = Instance.new("TextLabel", SF) TiL.Size, TiL.Position, TiL.TextColor3, TiL.Font, TiL.TextSize, TiL.BackgroundTransparency, TiL.TextXAlignment = UDim2.new(0.5,-12,0,20), UDim2.new(0.5,0,0,6), CTh.A, Enum.Font.GothamBold, 13, 1, Enum.TextXAlignment.Right table.insert(TE.Txs, TiL)
		local RL = Instance.new("TextLabel", SF) RL.Size, RL.Position, RL.Text, RL.TextColor3, RL.Font, RL.TextSize, RL.BackgroundTransparency, RL.TextXAlignment = UDim2.new(1,-20,0,14), UDim2.new(0,12,0,24), "Arraste para ajustar", Color3.fromRGB(165,165,175), Enum.Font.Gotham, 11, 1, Enum.TextXAlignment.Left
		local Tk = Instance.new("Frame", SF) Tk.Size, Tk.Position, Tk.BackgroundColor3 = UDim2.new(1,-24,0,8), UDim2.new(0,12,0,46), Color3.fromRGB(24,24,28) Instance.new("UICorner", Tk).CornerRadius = UDim.new(1,0)
		local pI = math.clamp((cV - mV) / (mxV - mV), 0, 1)
		local F = Instance.new("Frame", Tk) F.Size, F.BackgroundColor3 = UDim2.new(pI,0,1,0), CTh.A Instance.new("UICorner", F).CornerRadius = UDim.new(1,0) table.insert(TE.Accs, F)
		local K = Instance.new("Frame", Tk) K.Size, K.AnchorPoint, K.Position, K.BackgroundColor3 = UDim2.new(0,18,0,18), Vector2.new(0.5,0.5), UDim2.new(pI,0,0.5,0), Color3.fromRGB(255,255,255) Instance.new("UICorner", K).CornerRadius = UDim.new(1,0)
		local KS = Instance.new("UIStroke", K) KS.Color, KS.Thickness = CTh.A, 2 table.insert(TE.Accs, KS)
		local function fUI(v)
			local h, m = math.floor(v), math.floor((v - math.floor(v)) * 60)
			local pt = "Noite 🌙"
			if h >= 6 and h < 13 then pt = "Dia ☀️" elseif h >= 13 and h < 18 then pt = "Tarde 🌤️" end
			TL.Text = "Período: " .. pt
			TiL.Text = string.format("%02d:%02d", h, m)
		end
		fUI(cV)
		local HB = Instance.new("TextButton", SF) HB.Size, HB.BackgroundTransparency, HB.Text = UDim2.new(1,0,1,0), 1, ""
		local drag = false
		local function upd(ip)
			local pX = math.clamp(ip.Position.X - Tk.AbsolutePosition.X, 0, Tk.AbsoluteSize.X)
			local pc = Tk.AbsoluteSize.X > 0 and (pX / Tk.AbsoluteSize.X) or 0
			local vl = mV + (mxV - mV) * pc
			TS:Create(F, TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(pc,0,1,0)}):Play()
			TS:Create(K, TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(pc,0,0.5,0)}):Play()
			fUI(vl)
			if cb then cb(vl) end
		end
		HB.InputBegan:Connect(function(ip)
			if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then
				drag = true upd(ip)
			end
		end)
		UIS.InputEnded:Connect(function(ip)
			if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then
				drag = false
			end
		end)
		UIS.InputChanged:Connect(function(ip)
			if drag and (ip.UserInputType == Enum.UserInputType.MouseMovement or ip.UserInputType == Enum.UserInputType.Touch) then
				upd(ip)
			end
		end)
		return function(nV, ig)
			if drag and ig then return end
			local pc = math.clamp((nV - mV) / (mxV - mV), 0, 1)
			F.Size = UDim2.new(pc,0,1,0)
			K.Position = UDim2.new(pc,0,0.5,0)
			fUI(nV)
		end
	end

	local function cEGui(tM)
		local r, h = tM:FindFirstChild("HumanoidRootPart"), tM:FindFirstChildOfClass("Humanoid")
		if not r or not h then return nil end
		local bg = Instance.new("BillboardGui")
		bg.Name, bg.Adornee, bg.Size, bg.StudsOffset, bg.AlwaysOnTop, bg.Parent = "ESPGui", r, UDim2.new(0,400,0,45), Vector3.new(0,3.5,0), true, SG
		local el = Instance.new("TextLabel", bg)
		el.Size, el.BackgroundTransparency, el.RichText, el.TextStrokeTransparency, el.Font, el.TextSize, el.TextYAlignment = UDim2.new(1,0,1,0), 1, true, 0.5, Enum.Font.GothamBold, 13, Enum.TextYAlignment.Center
		return {Gui=bg, Humanoid=h, Root=r, Label=el, Model=tM}
	end

	local function cETb(tb)
		for _, d in pairs(tb) do
			if d and d.Gui then pcall(function() d.Gui:Destroy() end) end
		end
		table.clear(tb)
	end

	local espUpdateClock = 0
	local function uESP()
		if cn.esp then cn.esp:Disconnect() cn.esp = nil end
		if not st.enOn and not st.epOn then return end
		cn.esp = RS.Heartbeat:Connect(function(dt)
			local lC = LP.Character
			local lR = lC and lC:FindFirstChild("HumanoidRootPart")
			if not lR then return end
			espUpdateClock = espUpdateClock + dt
			local shouldUpdateText = espUpdateClock >= 0.18
			if shouldUpdateText then espUpdateClock = 0 end
			if st.epOn then
				for _, p in pairs(P:GetPlayers()) do
					if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
						if isFriend(p) then
							if tPly[p] then if tPly[p].Gui then pcall(function() tPly[p].Gui:Destroy() end) end tPly[p] = nil end
							continue
						end
						if not tPly[p] or tPly[p].Model ~= p.Character then
							if tPly[p] and tPly[p].Gui then pcall(function() tPly[p].Gui:Destroy() end) end
							tPly[p] = cEGui(p.Character)
						end
					end
				end
				for p, d in pairs(tPly) do
					if not p or not p.Parent or not p.Character or not d.Humanoid or d.Humanoid.Health <= 0 or d.Model ~= p.Character or isFriend(p) then
						if d.Gui then pcall(function() d.Gui:Destroy() end) end
						tPly[p] = nil
					else
						local dist = (lR.Position - d.Root.Position).Magnitude
						if dist > st.espMaxDistance then
							if d.Gui.Enabled then d.Gui.Enabled = false end
						else
							if not d.Gui.Enabled then d.Gui.Enabled = true end
							if shouldUpdateText then
								d.Label.Text = string.format('<b><font color="%s">%s</font> | <font color="%s">HP: %s</font> | <font color="%s">%d studs</font></b>', ECol.PName, p.Name, ECol.PHP, math.floor(d.Humanoid.Health), ECol.PDist, math.floor(dist))
							end
						end
					end
				end
			elseif next(tPly) then
				cETb(tPly)
			end

			if st.enOn then
				for m in pairs(CNPCs) do if m.Parent and not tNPC[m] then tNPC[m] = cEGui(m) end end
				for m, d in pairs(tNPC) do
					if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health <= 0 or not CNPCs[m] then
						if d.Gui then pcall(function() d.Gui:Destroy() end) end
						tNPC[m] = nil
					else
						local dist = (lR.Position - d.Root.Position).Magnitude
						if dist > st.espMaxDistance then
							if d.Gui.Enabled then d.Gui.Enabled = false end
						else
							if not d.Gui.Enabled then d.Gui.Enabled = true end
							if shouldUpdateText then
								d.Label.Text = string.format('<b><font color="%s">NAME: %s</font><br /><font color="%s">HP: %s</font><br /><font color="%s">Dist: %s</font></b>', ECol.NName, m.Name, ECol.NHP, math.floor(d.Humanoid.Health), ECol.NDist, math.floor(dist))
							end
						end
					end
				end
			elseif next(tNPC) then
				cETb(tNPC)
			end
		end)
	end

	local function iHN(n)
		if not n:FindFirstChild("Humanoid") or P:GetPlayerFromCharacter(n) or n.Humanoid.Health <= 0 then return false end
		for _, c in ipairs(n:GetChildren()) do if c:IsA("Tool") then return true end end
		local nm, h = string.lower(n.Name), {"zombie","enemy","boss","killer","monster","soldier","mutant","dummy","bot","hostile","demon","beast","guard","slayer","vampire","werewolf","criminal","thief","attacker","infect","scp","entity","nextbot"}
		for _, v in ipairs(h) do if string.find(nm, v) then return true end end
		if n.Humanoid.MaxHealth > 105 and n.Humanoid.MaxHealth < math.huge then return true end
		for _, d in ipairs(n:GetDescendants()) do
			if d:IsA("Script") or d:IsA("LocalScript") then
				local s = string.lower(d.Name)
				if string.find(s, "damage") or string.find(s, "kill") or string.find(s, "attack") then return true end
			end
		end
		return false
	end

	local function cDEsp(m)
		local r = m:FindFirstChild("HumanoidRootPart") if not r then return end
		local bg = Instance.new("BillboardGui") bg.Name, bg.Adornee, bg.Size, bg.StudsOffset, bg.AlwaysOnTop, bg.Parent = "DangerESP", r, UDim2.new(0,40,0,40), Vector3.new(0,6,0), true, SG
		local ic = Instance.new("TextLabel", bg) ic.Size, ic.BackgroundTransparency, ic.Text, ic.TextSize = UDim2.new(1,0,1,0), 1, "⚠️", 16
		return {Gui=bg, Model=m, Humanoid=m:FindFirstChild("Humanoid")}
	end

	local function uDEsp()
		if cn.dEsp then cn.dEsp:Disconnect() cn.dEsp = nil end
		if not st.dEspOn then return end
		cn.dEsp = RS.Heartbeat:Connect(function()
			for m in pairs(CNPCs) do if m.Parent and not tDNPC[m] and iHN(m) then tDNPC[m] = cDEsp(m) end end
			for m, d in pairs(tDNPC) do
				if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health <= 0 or not CNPCs[m] then
					if d.Gui then pcall(function() d.Gui:Destroy() end) end
					tDNPC[m] = nil
				end
			end
		end)
	end

	local function rLig()
		L.FogStart, L.FogEnd, L.FogColor, L.Ambient, L.OutdoorAmbient, L.Brightness, L.GlobalShadows, L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale = OL.FS, OL.FE, OL.FC, OL.A, OL.OA, OL.B, OL.GS, OL.EDS, OL.ESS
		pcall(function() L.ShadowSoftness, L.Technology = OL.SS, OL.T end)
		if L:FindFirstChild("VortexAtmosphere") then pcall(function() L.VortexAtmosphere:Destroy() end) end
	end

	local function uLig()
		if st.fpsOn then
			if cn.sLp then cn.sLp:Disconnect() cn.sLp = nil end
			L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale, L.GlobalShadows = 0, 0, false
			clrCE() rLig()
		elseif st.shOn then
			L.GlobalShadows = true
			pcall(function() L.Technology, L.ShadowSoftness = Enum.Technology.Future, 0.1 end)
			L.EnvironmentSpecularScale, L.EnvironmentDiffuseScale = 1.2, 1.2
			if not L:FindFirstChild("VortexCC") then
				local CC = Instance.new("ColorCorrectionEffect", L) CC.Name, CC.Contrast, CC.Saturation, CC.Brightness = "VortexCC", 0.15, 0.2, 0.02
				local B = Instance.new("BloomEffect", L) B.Name, B.Intensity, B.Size, B.Threshold = "VortexBloom", 0.15, 25, 2
				local S = Instance.new("SunRaysEffect", L) S.Name, S.Intensity, S.Spread = "VortexSunRays", 0.05, 0.8
				local A = Instance.new("Atmosphere", L) A.Name, A.Density, A.Offset, A.Glare, A.Haze = "VortexAtmosphere", 0, 0.25, 1, 1
			end
			if not L:FindFirstChild("VortexWallBlur") then local wB = Instance.new("BlurEffect", L) wB.Name, wB.Size = "VortexWallBlur", 0 end
			if not cn.sLp then
				local rP = RaycastParams.new() rP.FilterType = Enum.RaycastFilterType.Exclude
				cn.sLp = RS.RenderStepped:Connect(function()
					if st.pDead or st.fbOn then return end
					local t, n, c, cam = L.ClockTime, false, LP.Character, W.CurrentCamera
					if t >= 18.2 or t <= 6.2 then n = true end
					local tB, i = 0, false
					if c and cam then
						rP.FilterDescendantsInstances = {c, cam}
						local hrp = c:FindFirstChild("HumanoidRootPart")
						if hrp then i = cInd(hrp, rP) end
						local dB = gPB(cam, c)
						if dB > tB then tB = dB end
					end
					local a, oa, fs, fe, fc, ad, ac
					if i and n then a, oa = Color3.fromRGB(5,5,8), Color3.fromRGB(2,2,5) local cr = Color3.fromRGB(8,12,18) if st.fgOn then fs, fe, fc, ad, ac = 0, 90, cr, 0.95, cr else fs, fe, fc, ad, ac = 2000, 100000, cr, 0, cr end
					elseif i then a, oa = Color3.fromRGB(15,15,20), Color3.fromRGB(10,10,15) local cr = Color3.fromRGB(18,22,30) if st.fgOn then fs, fe, fc, ad, ac = 10, 220, cr, 0.80, cr else fs, fe, fc, ad, ac = 2000, 100000, cr, 0, cr end
					elseif n then a, oa = Color3.fromRGB(25,30,45), Color3.fromRGB(20,25,35) local cr = Color3.fromRGB(35,45,65) if st.fgOn then fs, fe, fc, ad, ac = 80, 800, cr, 0.45, cr else fs, fe, fc, ad, ac = 2000, 100000, cr, 0, cr end
					else a, oa = Color3.fromRGB(105,105,110), Color3.fromRGB(135,135,145) local cr = Color3.fromRGB(200,220,240) if st.fgOn then fs, fe, fc, ad, ac = 200, 4000, cr, 0.15, cr else fs, fe, fc, ad, ac = 2000, 100000, cr, 0, cr end end
					L.Ambient, L.OutdoorAmbient, L.FogStart, L.FogEnd, L.FogColor = L.Ambient:Lerp(a, 0.08), L.OutdoorAmbient:Lerp(oa, 0.08), L.FogStart + (fs - L.FogStart) * 0.08, L.FogEnd + (fe - L.FogEnd) * 0.08, L.FogColor:Lerp(fc, 0.08)
					local atm = L:FindFirstChild("VortexAtmosphere") if atm then atm.Density, atm.Color = atm.Density + (ad - atm.Density) * 0.08, atm.Color:Lerp(ac, 0.08) end
					local cb = L:FindFirstChild("VortexWallBlur") if cb then cb.Size = tB > cb.Size and tB or cb.Size + (tB - cb.Size) * 0.2 end
				end)
			end
		else
			if cn.sLp then cn.sLp:Disconnect() cn.sLp = nil end
			clrCE() rLig()
			if st.fgOn then L.FogStart, L.FogEnd, L.FogColor = 100, 2000, Color3.fromRGB(200,215,230) end
		end
	end

	local originalPartsData = {}
	local function applyBoostState(state)
		if st.fpsOn == state then return end
		st.fpsOn = state
		HC.FpsBoost = state
		saveC()
		if state then
			if st.shOn then st.shOn = false HC.Shaders = false saveC() end
			L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale, L.GlobalShadows = 0, 0, false
			clrCE() rLig()
			task.spawn(function()
				local allDesc = W:GetDescendants()
				for idx, obj in ipairs(allDesc) do
					if idx % 180 == 0 then RS.Heartbeat:Wait() end
					if obj:IsA("BasePart") then
						if not originalPartsData[obj] then originalPartsData[obj] = {Material=obj.Material, Reflectance=obj.Reflectance} end
						obj.Material, obj.Reflectance = Enum.Material.SmoothPlastic, 0
					elseif obj:IsA("Decal") or obj:IsA("Texture") then
						if not originalPartsData[obj] then originalPartsData[obj] = {Transparency=obj.Transparency} end
						obj.Transparency = 1
					elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
						if not originalPartsData[obj] then originalPartsData[obj] = {Enabled=obj.Enabled} end
						obj.Enabled = false
					end
				end
			end)
		else
			uLig()
			task.spawn(function()
				local count = 0
				for obj, data in pairs(originalPartsData) do
					count = count + 1
					if count % 180 == 0 then RS.Heartbeat:Wait() end
					if obj and obj.Parent then
						if obj:IsA("BasePart") then obj.Material, obj.Reflectance = data.Material or Enum.Material.Plastic, data.Reflectance or 0
						elseif obj:IsA("Decal") or obj:IsA("Texture") then obj.Transparency = data.Transparency or 0
						elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then obj.Enabled = data.Enabled ~= false end
					end
				end
				table.clear(originalPartsData)
			end)
		end
	end

	-- Gráficos, Tempo, ESP e Player
	do
		cST("✨ GRÁFICOS", sM)
		local ftU
		cTog("✨ Shaders", sM, st.shOn, function(s) st.shOn = s HC.Shaders = s saveC() uLig() if sNotif then sNotif("Shaders", s and "Shaders ativados!" or "Shaders desativados.", s and "Success" or "Info") end end, "Shaders")
		ftU = cTog("🥔 Booster FPS", sM, st.fpsOn, function(s)
			if s and st.shOn then if sNotif then sNotif("Erro", "Desative Shaders primeiro.", "Error") end st.fpsOn = false if ftU then ftU(false) end return end
			applyBoostState(s)
			if sNotif then sNotif("FPS Booster", s and "Qualidade reduzida para máxima mobilidade e desempenho!" or "Booster FPS desativado. Qualidade restaurada.", s and "Success" or "Info") end
		end, "FpsBoost")
		cTog("🌫️ Desfoque Parede", sM, st.wbOn, function(s) st.wbOn = s HC.WallBlur = s saveC() if not s then local b = L:FindFirstChild("VortexWallBlur") if b then b.Size = 0 end end if sNotif then sNotif("Desfoque Parede", s and "Desfoque de parede ativado." or "Desfoque de parede desativado.", s and "Success" or "Info") end end, "WallBlur")
		cTog("🌫️ Neblina", sM, st.fgOn, function(s) st.fgOn = s HC.Fog = s saveC() uLig() if sNotif then sNotif("Neblina", s and "Neblina ativada." or "Neblina desativada.", s and "Success" or "Info") end end, "Fog")
		local lCR = CFrame.new()
		cTog("🌀 Motion Blur", sM, st.mbOn, function(s)
			st.mbOn = s HC.MotionBlur = s saveC()
			if s then
				local b = L:FindFirstChild("VortexMotionBlur") or Instance.new("BlurEffect", L) b.Name, b.Size = "VortexMotionBlur", 0
				local c = W.CurrentCamera if c then lCR = c.CFrame - c.CFrame.Position end
				if cn.mb then cn.mb:Disconnect() end
				cn.mb = RS.RenderStepped:Connect(function()
					local cam = W.CurrentCamera if not cam or not b.Parent then return end
					local rot = cam.CFrame - cam.CFrame.Position
					local d = math.clamp(rot.LookVector:Dot(lCR.LookVector), -1, 1)
					local tB = math.clamp(math.deg(math.acos(d)) * 1.5, 0, 30)
					b.Size, lCR = b.Size + (tB - b.Size) * 0.2, rot
				end)
				if sNotif then sNotif("Motion Blur", "Motion Blur ativado!", "Success") end
			else
				if cn.mb then cn.mb:Disconnect() cn.mb = nil end
				local b = L:FindFirstChild("VortexMotionBlur") if b then pcall(function() b:Destroy() end) end
				if sNotif then sNotif("Motion Blur", "Motion Blur desativado.", "Info") end
			end
		end, "MotionBlur")
		cTog("☀️ Fullbright", sM, st.fbOn, function(s)
			st.fbOn = s HC.Fullbright = s saveC()
			if s then
				if cn.fb then cn.fb:Disconnect() end
				cn.fb = RS.RenderStepped:Connect(function()
					if not st.fbOn then return end
					L.Brightness, L.GlobalShadows, L.Ambient, L.OutdoorAmbient, L.ColorShift_Bottom, L.ColorShift_Top = 2, false, Color3.new(1,1,1), Color3.new(1,1,1), Color3.new(1,1,1), Color3.new(1,1,1)
					pcall(function() L.FogEnd = 100000 end)
				end)
				if sNotif then sNotif("Fullbright", "Iluminação máxima ativada para mapas escuros!", "Success") end
			else
				if cn.fb then cn.fb:Disconnect() cn.fb = nil end
				rLig()
				if sNotif then sNotif("Fullbright", "Fullbright desativado.", "Info") end
			end
		end, "Fullbright")
		cTog("🔦 Luz Player", sM, st.plOn, function(s)
			st.plOn = s HC.PlayerLight = s saveC()
			if s then
				if cn.pl then cn.pl:Disconnect() end
				cn.pl = RS.Heartbeat:Connect(function()
					local c = LP.Character if c and c:FindFirstChild("HumanoidRootPart") then
						local h = c.HumanoidRootPart
						if not h:FindFirstChild("VortexPlayerLight") then
							local l = Instance.new("PointLight", h) l.Name, l.Brightness, l.Range, l.Shadows, l.Color = "VortexPlayerLight", 3, 60, false, Color3.new(1,1,1)
						end
					end
				end)
				if sNotif then sNotif("Luz Player", "Luz pessoal ativada!", "Success") end
			else
				if cn.pl then cn.pl:Disconnect() cn.pl = nil end
				local c = LP.Character if c and c:FindFirstChild("HumanoidRootPart") then local l = c.HumanoidRootPart:FindFirstChild("VortexPlayerLight") if l then pcall(function() l:Destroy() end) end end
				if sNotif then sNotif("Luz Player", "Luz pessoal desativada.", "Info") end
			end
		end, "PlayerLight")

		cST("⏰ TEMPO", sM)
		local manualT = L.ClockTime
		local uTSUI = cTSli(0, 24, L.ClockTime, sM, function(v) manualT = v L.ClockTime = v end)
		cTog("🔄 Auto Tempo", sM, st.atOn, function(s)
			st.atOn = s HC.AutoTime = s saveC()
			if s then
				if cn.mt then cn.mt:Disconnect() cn.mt = nil end
				if cn.at then cn.at:Disconnect() end
				cn.at = RS.RenderStepped:Connect(function(dt) L.ClockTime = (L.ClockTime + (0.4 * dt)) % 24 manualT = L.ClockTime if uTSUI then uTSUI(L.ClockTime, true) end end)
				if sNotif then sNotif("Auto Tempo", "Ciclo automático de tempo ativado!", "Success") end
			else
				if cn.at then cn.at:Disconnect() cn.at = nil end
				if not cn.mt then cn.mt = RS.RenderStepped:Connect(function() L.ClockTime = manualT end) end
				if sNotif then sNotif("Auto Tempo", "Ciclo automático de tempo desativado.", "Info") end
			end
		end, "AutoTime")
		if not st.atOn then cn.mt = RS.RenderStepped:Connect(function() L.ClockTime = manualT end) end

		local rainLoop, rPrt, rEmt
		local function stpR() if rEmt then rEmt.Enabled = false end end
		local function stRt()
			if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then return end
			if not rPrt or not rPrt.Parent then
				rPrt = Instance.new("Part") rPrt.Name, rPrt.Anchored, rPrt.CanCollide, rPrt.Transparency, rPrt.Size, rPrt.Parent = "VtxRain", true, false, 1, Vector3.new(150,1,150), W
				rEmt = Instance.new("ParticleEmitter", rPrt) rEmt.Texture, rEmt.Rate, rEmt.Speed, rEmt.Lifetime, rEmt.EmissionDirection = "rbxassetid://2273224484", 600, NumberRange.new(60,80), NumberRange.new(1.5,2.5), Enum.NormalId.Bottom
				rEmt.Size, rEmt.Color, rEmt.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0.3), NumberSequenceKeypoint.new(1,0.3)}), ColorSequence.new(Color3.fromRGB(150,170,200)), NumberSequence.new(0.5)
			end
			task.spawn(function()
				if rEmt then rEmt.Enabled = true end
				local d = math.random(10, 20)
				local sT = tick()
				while st.rrOn and (tick() - sT < d) and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") and rPrt and rPrt.Parent do
					rPrt.CFrame = LP.Character.HumanoidRootPart.CFrame * CFrame.new(0, 50, 0)
					task.wait(0.1)
				end
				stpR()
			end)
		end
		cTog("🌧️ Chuva Aleatória (15% Chance)", sM, st.rrOn, function(s)
			st.rrOn = s HC.RandomRain = s saveC()
			if s then
				if rainLoop then task.cancel(rainLoop) rainLoop = nil end
				rainLoop = task.spawn(function() while st.rrOn do task.wait(5) if st.rrOn and math.random(1,100) <= 15 then stRt() task.wait(25) end end end)
				if sNotif then sNotif("Chuva Aleatória", "Chuva aleatória ativada!", "Success") end
			else
				if rainLoop then task.cancel(rainLoop) rainLoop = nil end
				stpR()
				if sNotif then sNotif("Chuva Aleatória", "Chuva aleatória desativada.", "Info") end
			end
		end, "RandomRain")

		cST("👁️ ESP", sE)
		cTog("👤 ESP Player", sE, st.epOn, function(s) st.epOn = s HC.ESPPlayer = s saveC() if not s then cETb(tPly) end uESP() if sNotif then sNotif("ESP Player", s and "ESP de jogadores ativado!" or "ESP de jogadores desativado.", s and "Success" or "Info") end end, "ESPPlayer")
		cTog("🤖 ESP NPC", sE, st.enOn, function(s) st.enOn = s HC.ESPNPC = s saveC() if not s then cETb(tNPC) end uESP() if sNotif then sNotif("ESP NPC", s and "ESP de NPCs ativado!" or "ESP de NPCs desativado.", s and "Success" or "Info") end end, "ESPNPC")
		cTog("⚠️ Alerta NPC Hostil", sE, st.dEspOn, function(s) st.dEspOn = s HC.DangerESP = s saveC() if not s then cETb(tDNPC) end uDEsp() if sNotif then sNotif("Alerta NPC Hostil", s and "Alerta de NPCs hostis ativado!" or "Alerta de NPCs hostis desativado.", s and "Success" or "Info") end end, "DangerESP")
		cSli("O QUÃO LONGE O ESP VAI", "0 a 1000 studs", 0, 1000, st.espMaxDistance, sE, function(v) st.espMaxDistance = v HC.ESPMaxDistance = v saveC() end, "ESPMaxDistance")

		cST("🎨 CORES", sE)
		local function cECBtn(n, c3, hc)
			local b = Instance.new("TextButton", sE) b.Size, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize = UDim2.new(1,0,0,34), Color3.fromRGB(40,40,46), "🎨 " .. n, c3, Enum.Font.GothamBold, 12
			Instance.new("UICorner", b).CornerRadius = UDim.new(0,7)
			local bSk = Instance.new("UIStroke", b) bSk.Color, bSk.Thickness, bSk.Transparency = CTh.A, 1, 0.55 table.insert(TE.Accs, bSk)
			b.MouseButton1Click:Connect(function() ECol.PName, ECol.NName = hc, hc if sNotif then sNotif("Cor ESP", "Cor alterada para " .. n .. "!", "Info") end end)
		end
		cECBtn("Branco", Color3.fromRGB(255,255,255), "#FFFFFF")
		cECBtn("Amarelo", Color3.fromRGB(255,215,0), "#FFD700")
		cECBtn("Roxo", Color3.fromRGB(176,38,255), "#B026FF")
		cECBtn("Verde", Color3.fromRGB(50,205,50), "#32CD32")
		cECBtn("Rosa", Color3.fromRGB(255,20,147), "#FF1493")

		cST("👤 MODS PLAYER", sP)
		cTog("🌀 TeleportTool", sP, st.ttOn, function(s) st.ttOn = s HC.TeleportTool = s saveC() if s then gTT() else rTT() end if sNotif then sNotif("TeleportTool", s and "Ferramenta de teleporte adicionada!" or "Ferramenta de teleporte removida.", s and "Success" or "Info") end end, "TeleportTool")
		cTog("⚡ Instant Interact", sP, st.iiOn, function(s)
			st.iiOn = s HC.InstantInteract = s saveC()
			if s then
				for _, p in pairs(W:GetDescendants()) do if p:IsA("ProximityPrompt") then p.HoldDuration = 0 end end
				if cn.ii then cn.ii:Disconnect() end
				cn.ii = PPS.PromptShown:Connect(function(p) if p then p.HoldDuration = 0 end end)
				if sNotif then sNotif("Instant Interact", "Interação instantânea ativada!", "Success") end
			else
				if cn.ii then cn.ii:Disconnect() cn.ii = nil end
				if sNotif then sNotif("Instant Interact", "Interação instantânea desativada.", "Info") end
			end
		end, "InstantInteract")

		local fcPos = Vector3.new()
		cTog("📷 Câmera Livre (Freecam)", sP, st.freecamOn, function(s)
			st.freecamOn = s HC.Freecam = s saveC()
			local cam = W.CurrentCamera
			if cn.fc then cn.fc:Disconnect() cn.fc = nil end
			if s then
				if cam then fcPos = cam.CFrame.Position end
				cn.fc = RS.RenderStepped:Connect(function(dt)
					if not st.freecamOn then return end
					cam = W.CurrentCamera if not cam then return end
					cam.CameraType = Enum.CameraType.Scriptable
					local move = Vector3.new()
					if UIS:IsKeyDown(Enum.KeyCode.W) then move = move + Vector3.new(0,0,-1) end
					if UIS:IsKeyDown(Enum.KeyCode.S) then move = move + Vector3.new(0,0,1) end
					if UIS:IsKeyDown(Enum.KeyCode.A) then move = move + Vector3.new(-1,0,0) end
					if UIS:IsKeyDown(Enum.KeyCode.D) then move = move + Vector3.new(1,0,0) end
					if UIS:IsKeyDown(Enum.KeyCode.E) then move = move + Vector3.new(0,1,0) end
					if UIS:IsKeyDown(Enum.KeyCode.Q) then move = move + Vector3.new(0,-1,0) end
					fcPos = fcPos + (cam.CFrame:VectorToWorldSpace(move) * (50 * math.clamp(dt or 0.016, 0.001, 0.1)))
					cam.CFrame = CFrame.new(fcPos, fcPos + cam.CFrame.LookVector)
				end)
				if sNotif then sNotif("Freecam", "Câmera livre ativada! (WASD / Q / E)", "Success") end
			else
				if cam then cam.CameraType = Enum.CameraType.Custom end
				if sNotif then sNotif("Freecam", "Câmera livre desativada.", "Info") end
			end
		end, "Freecam")

		cTog("🚨 Alerta de Anti-Cheat", sP, st.acAlertOn, function(s)
			st.acAlertOn = s HC.AntiCheatAlert = s saveC()
			if sNotif then sNotif("Anti-Cheat Guard", s and "Alertas de bloqueio/rubberband ativos." or "Alertas desativados.", s and "Success" or "Info") end
		end, "AntiCheatAlert")

		local lastAlertClock, lastGoodPos, lastExpectedSpd, lastKnownPos = 0, nil, 16, nil
		local rbRayParams = RaycastParams.new()
		rbRayParams.FilterType = Enum.RaycastFilterType.Exclude

		local function bindHumanoidWatch(h)
			if cn.pmPropSpd then cn.pmPropSpd:Disconnect() cn.pmPropSpd = nil end
			if cn.pmPropJmp then cn.pmPropJmp:Disconnect() cn.pmPropJmp = nil end
			if not h then return end
			cn.pmPropSpd = h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
				if st.pmOn and st.antiResetOn and h.Parent and math.abs(h.WalkSpeed - lastExpectedSpd) > 0.1 then
					h.WalkSpeed = lastExpectedSpd
				end
			end)
			cn.pmPropJmp = h:GetPropertyChangedSignal("JumpPower"):Connect(function()
				if st.pmOn and st.antiResetOn and h.Parent and math.abs(h.JumpPower - st.pJmp) > 0.1 then
					if not h.UseJumpPower then h.UseJumpPower = true end
					h.JumpPower = st.pJmp
				end
			end)
		end

		local function stepPlayerMods(dt)
			local safeDt = math.clamp(dt or 0.016, 0.001, 0.1)
			local cam = W.CurrentCamera
			if cam then
				local curFov = cam.FieldOfView
				local targetFov = st.pmOn and st.pFov or 70
				if math.abs(curFov - targetFov) > 0.05 then
					cam.FieldOfView = curFov + (targetFov - curFov) * math.clamp(safeDt * 15, 0, 1)
				end
			end

			local c = LP.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not h or not hrp or h.Health <= 0 then
				lastGoodPos, lastKnownPos = nil, nil
				return
			end

			if st.pmOn then
				if not h.UseJumpPower then h.UseJumpPower = true end
				if st.antiResetOn and st.pSpd > 16.5 and h.WalkSpeed <= 16.05 and lastExpectedSpd > 18 then
					if st.acAlertOn and (tick() - lastAlertClock) > 4 then
						lastAlertClock = tick()
						if sNotif then sNotif("Anti-Cheat Detectado", "Script local tentou resetar WalkSpeed!", "Error") end
					end
				end

				local targetSpd = st.pSpd
				if st.safeSpdOn then
					local alpha = math.clamp(safeDt * 9, 0, 1)
					targetSpd = h.WalkSpeed + (st.pSpd - h.WalkSpeed) * alpha
					if math.abs(st.pSpd - targetSpd) < 0.3 then targetSpd = st.pSpd end
				end

				if math.abs(h.WalkSpeed - targetSpd) > 0.05 then h.WalkSpeed = targetSpd end
				lastExpectedSpd = targetSpd

				if math.abs(h.JumpPower - st.pJmp) > 0.05 then h.JumpPower = st.pJmp end

				local curPos = hrp.Position
				if lastKnownPos and lastGoodPos then
					local stepDist = (curPos - lastKnownPos).Magnitude
					local distFromGood = (curPos - lastGoodPos).Magnitude
					local expectedStep = (math.max(st.pSpd, 16) * safeDt) + 3.5

					if stepDist > expectedStep and distFromGood < 2.2 and (lastKnownPos - lastGoodPos).Magnitude > 3 then
						if st.acAlertOn and (tick() - lastAlertClock) > 4 then
							lastAlertClock = tick()
							if sNotif then sNotif("Anti-Cheat / Rubberband", "Movimento travado ou puxado de volta pelo jogo.", "Error") end
						end
						if st.antiRbOn and not cn.fling and not cn.lg and not cn.hp then
							local moveDir = h.MoveDirection
							if moveDir.Magnitude > 0.05 then
								local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
								if flatDir.Magnitude > 0.01 then
									flatDir = flatDir.Unit
									local boostStep = flatDir * (math.clamp(st.pSpd, 16, 65) * safeDt * 0.65)
									rbRayParams.FilterDescendantsInstances = {c}
									local wallHit = W:Raycast(curPos, boostStep * 1.5, rbRayParams)
									if not wallHit then
										hrp.CFrame = hrp.CFrame + boostStep
										curPos = hrp.Position
									end
								end
							end
						end
					end
				end

				lastKnownPos = curPos
				if not lastGoodPos or (curPos - lastGoodPos).Magnitude >= 1.5 then
					lastGoodPos = curPos
				end
			else
				lastKnownPos, lastGoodPos = hrp.Position, hrp.Position
			end
		end

		cTog("⚡ Mods Player", sP, st.pmOn, function(s)
			st.pmOn = s HC.PlayerMods = s saveC()
			if s then
				if cn.pm then cn.pm:Disconnect() cn.pm = nil end
				if cn.pmChar then cn.pmChar:Disconnect() cn.pmChar = nil end
				lastGoodPos, lastKnownPos = nil, nil
				local c = LP.Character
				bindHumanoidWatch(c and c:FindFirstChildOfClass("Humanoid"))
				cn.pmChar = LP.CharacterAdded:Connect(function(newC)
					lastGoodPos, lastKnownPos = nil, nil
					local hum = newC:WaitForChild("Humanoid", 5)
					if st.pmOn then bindHumanoidWatch(hum) end
				end)
				cn.pm = RS.Heartbeat:Connect(stepPlayerMods)
				if sNotif then sNotif("Mods Player", "Mods ativados com Anti-Cheat Guard integrado!", "Success") end
			else
				if cn.pm then cn.pm:Disconnect() cn.pm = nil end
				if cn.pmChar then cn.pmChar:Disconnect() cn.pmChar = nil end
				if cn.pmPropSpd then cn.pmPropSpd:Disconnect() cn.pmPropSpd = nil end
				if cn.pmPropJmp then cn.pmPropJmp:Disconnect() cn.pmPropJmp = nil end
				lastGoodPos, lastKnownPos = nil, nil
				local c = LP.Character
				if c and c:FindFirstChildOfClass("Humanoid") then c.Humanoid.WalkSpeed, c.Humanoid.JumpPower = 16, 50 end
				if W.CurrentCamera then W.CurrentCamera.FieldOfView = 70 end
				if sNotif then sNotif("Mods Player", "Mods desativados e padrões restaurados.", "Info") end
			end
		end, "PlayerMods")

		cTog("⚡ No Cooldown (Instantâneo)", sP, st.ncOn, function(s)
			st.ncOn = s HC.NoCooldown = s saveC()
			if cn.nc then cn.nc:Disconnect() cn.nc = nil end
			if s then
				cn.nc = RS.Stepped:Connect(function()
					local function cleanTools(cont)
						if not cont then return end
						for _, t in ipairs(cont:GetChildren()) do
							if t:IsA("Tool") then
								t.Enabled = true
								pcall(function()
									if t.Cooldown then t.Cooldown = 0 end
									for _, v in ipairs(t:GetDescendants()) do
										if v:IsA("NumberValue") or v:IsA("IntValue") then
											local ln = string.lower(v.Name)
											if string.find(ln, "cooldown") or string.find(ln, "cd") or string.find(ln, "time") or string.find(ln, "delay") then
												v.Value = 0
											end
										end
									end
								end)
							end
						end
					end
					cleanTools(LP.Character)
					cleanTools(LP:FindFirstChild("Backpack"))
				end)
				if sNotif then sNotif("No Cooldown", "Cooldown instantâneo ativado!", "Success") end
			else
				if sNotif then sNotif("No Cooldown", "Cooldown instantâneo desativado.", "Info") end
			end
		end, "NoCooldown")

		cTog("🚀 Inf Jump", sP, st.ijOn, function(s)
			st.ijOn = s HC.InfJump = s saveC()
			if cn.ij then cn.ij:Disconnect() cn.ij = nil end
			if s then
				cn.ij = UIS.JumpRequest:Connect(function()
					local c = LP.Character if c then local h = c:FindFirstChildOfClass("Humanoid") if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
				end)
				if sNotif then sNotif("Inf Jump", "Pulo infinito ativado!", "Success") end
			else
				if sNotif then sNotif("Inf Jump", "Pulo infinito desativado.", "Info") end
			end
		end, "InfJump")

		cTog("👻 Noclip", sP, st.nclOn, function(s)
			st.nclOn = s HC.Noclip = s saveC()
			if s then
				if sNotif then sNotif("Aviso Noclip", "Ativado! Cuidado: em alguns jogos o NOCLIP pode ser detectado como Exploração Indevida.", "Error") end
				if cn.ncl then cn.ncl:Disconnect() end
				cn.ncl = RS.Stepped:Connect(function()
					local c = LP.Character if c then for _, part in ipairs(c:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end end
				end)
			else
				if cn.ncl then cn.ncl:Disconnect() cn.ncl = nil end
				local c = LP.Character if c then for _, part in ipairs(c:GetDescendants()) do if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanCollide = true end end end
				if sNotif then sNotif("Noclip", "Noclip desativado com segurança.", "Info") end
			end
		end, "Noclip")

		cSli("🏃 WalkSpeed", "24 a 55", 16, 200, st.pSpd, sP, function(v) st.pSpd = v if st.pmOn then local c = LP.Character if c and c:FindFirstChildOfClass("Humanoid") then c.Humanoid.WalkSpeed = v end end end, "WalkSpeed")
		cSli("🦘 JumpPower", "50 a 100", 50, 300, st.pJmp, sP, function(v) st.pJmp = v if st.pmOn then local c = LP.Character if c and c:FindFirstChildOfClass("Humanoid") then c.Humanoid.JumpPower = v end end end, "JumpPower")
		cSli("🔭 FOV", "70 a 90", 70, 120, st.pFov, sP, function(v) st.pFov = v end, "FOV")
	end

	-- Proteção e Temas
	do
		cST("🛡️ PROTEÇÃO", sPr)
		cTog("🛡️ Anti-Fling", sPr, st.afOn, function(s)
			st.afOn = s HC.AntiFling = s saveC()
			if s then
				if cn.af then cn.af:Disconnect() end
				cn.af = RS.Stepped:Connect(function()
					if not st.afOn then return end
					local c = LP.Character if not c then return end
					for _, p in pairs(c:GetChildren()) do
						if p:IsA("BasePart") then
							if p.Velocity.Magnitude > 1000 then p.Velocity = Vector3.new(0,0,0) end
							if p.RotVelocity.Magnitude > 1000 then p.RotVelocity = Vector3.new(0,0,0) end
						end
					end
					for _, op in pairs(P:GetPlayers()) do
						if op ~= LP and op.Character and not isFriend(op) then
							for _, oprt in pairs(op.Character:GetChildren()) do
								if oprt:IsA("BasePart") then
									oprt.CanCollide = false
									if oprt.Velocity.Magnitude > 100 then oprt.Velocity = Vector3.new(0,0,0) end
									if oprt.RotVelocity.Magnitude > 100 then oprt.RotVelocity = Vector3.new(0,0,0) end
								end
							end
						end
					end
				end)
				if sNotif then sNotif("Anti-Fling", "Proteção Anti-Fling ativada!", "Success") end
			elseif cn.af then
				cn.af:Disconnect() cn.af = nil
				if sNotif then sNotif("Anti-Fling", "Proteção Anti-Fling desativada.", "Info") end
			end
		end, "AntiFling")

		cTog("🛡️ Proteção Física Do Menu", sPr, st.menuProtOn, function(s)
			st.menuProtOn = s HC.MenuProtection = s saveC()
			if s then
				if sNotif then sNotif("Proteção", "Menu protegido contra remoção da tela.", "Success") end
				if cn.mp then cn.mp:Disconnect() end
				cn.mp = RS.RenderStepped:Connect(function()
					if not st.menuProtOn or not MF or not MF.Parent then return end
					local cam = W.CurrentCamera if not cam then return end
					local vSize, pos, size = cam.ViewportSize, MF.AbsolutePosition, MF.AbsoluteSize
					if pos.X + size.X < 50 or pos.X > vSize.X - 50 or pos.Y + size.Y < 50 or pos.Y > vSize.Y - 50 then
						MF.Position = UDim2.new(0.5, -240, 0.5, -265)
					end
				end)
			else
				if cn.mp then cn.mp:Disconnect() cn.mp = nil end
				if sNotif then sNotif("Proteção", "Proteção Física do Menu desativada.", "Info") end
			end
		end, "MenuProtection")

		local antiLagState, boostTriggerTime = "IDLE", 0
		cTog("⚡ Anti-Lag / FPS Booster", sPr, st.antiLagOn, function(s)
			st.antiLagOn = s HC.AntiLag = s saveC() antiLagState = "IDLE"
			if cn.al then cn.al:Disconnect() cn.al = nil end
			if s then
				if sNotif then sNotif("Proteção", "Auto-Anti-Lag ativado!", "Success") end
				cn.al = RS.RenderStepped:Connect(function(dt)
					if not st.antiLagOn or not dt or dt <= 0 then return end
					local fps, now = 1 / dt, tick()
					if antiLagState == "IDLE" and fps >= 7 and fps <= 10 then
						antiLagState = "BOOSTED" boostTriggerTime = now applyBoostState(true)
					elseif antiLagState == "BOOSTED" and fps > 12 and (now - boostTriggerTime >= 5) then
						antiLagState = "IDLE" applyBoostState(false)
					end
				end)
			else
				applyBoostState(false)
				if sNotif then sNotif("Proteção", "Auto-Anti-Lag desativado.", "Info") end
			end
		end, "AntiLag")

		local lSCf = nil
		cTog("🌌 Anti-Void", sPr, st.avOn, function(s)
			st.avOn = s HC.AntiVoid = s saveC()
			if s then
				local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude
				if cn.av then cn.av:Disconnect() end
				cn.av = RS.Heartbeat:Connect(function()
					if not st.avOn then return end
					local c = LP.Character if not c then return end
					local h, hu = c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
					if not h or not hu or hu.Health <= 0 then return end
					rp.FilterDescendantsInstances = {c}
					if hu.FloorMaterial ~= Enum.Material.Air and h.Position.Y > -5 then lSCf = h.CFrame end
					local groundCheck = W:Raycast(h.Position + Vector3.new(0, 5, 0), Vector3.new(0, -200, 0), rp)
					if h.Position.Y < -10 or (not groundCheck and h.Position.Y < 5) then
						h.AssemblyLinearVelocity, h.AssemblyAngularVelocity = Vector3.new(0,0,0), Vector3.new(0,0,0)
						pcall(function() h.Velocity, h.RotVelocity = Vector3.new(0,0,0), Vector3.new(0,0,0) end)
						local sCF = (lSCf and lSCf.Position.Y > 0) and (lSCf + Vector3.new(0, 3, 0)) or nil
						if not sCF then local sl = W:FindFirstChildWhichIsA("SpawnLocation", true) if sl then sCF = sl.CFrame + Vector3.new(0, 5, 0) end end
						if not sCF then local cr = W:Raycast(Vector3.new(h.Position.X, 500, h.Position.Z), Vector3.new(0, -1000, 0), rp) if cr and cr.Position then sCF = CFrame.new(cr.Position + Vector3.new(0, 5, 0)) end end
						h.CFrame = sCF or CFrame.new(0, 50, 0)
						if sNotif then sNotif("🛡️", "Salvo do Void!", "Success") end
					end
				end)
				if sNotif then sNotif("Anti-Void", "Proteção Anti-Void ativada!", "Success") end
			elseif cn.av then
				cn.av:Disconnect() cn.av = nil
				if sNotif then sNotif("Anti-Void", "Proteção Anti-Void desativada.", "Info") end
			end
		end, "AntiVoid")

		cTog("🚫 Anti-AFK", sPr, st.aaOn, function(s)
			st.aaOn = s HC.AntiAfk = s saveC()
			if cn.aa then cn.aa:Disconnect() cn.aa = nil end
			if s then
				cn.aa = LP.Idled:Connect(function() pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end) end)
				if sNotif then sNotif("Anti-AFK", "Anti-AFK ativado!", "Success") end
			else
				if sNotif then sNotif("Anti-AFK", "Anti-AFK desativado.", "Info") end
			end
		end, "AntiAfk")

		cTog("🔄 Auto-Rejoin (Anti-Disconnect)", sPr, st.arOn, function(s)
			st.arOn = s HC.AutoRejoin = s saveC()
			if cn.ar then cn.ar:Disconnect() cn.ar = nil end
			if s then
				cn.ar = game:GetService("GuiService").ErrorMessageChanged:Connect(function()
					task.wait(1.5)
					if st.arOn then pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end) end
				end)
				if sNotif then sNotif("Auto-Rejoin", "Auto-Rejoin ativado!", "Success") end
			else
				if sNotif then sNotif("Auto-Rejoin", "Auto-Rejoin desativado.", "Info") end
			end
		end, "AutoRejoin")

		local themeBtnsList = {}
		local function refreshThemeButtons()
			for _, tb in ipairs(themeBtnsList) do
				local isCur = (HC.SelectedTheme == tb.Key)
				tb.Btn.BackgroundColor3 = isCur and Color3.fromRGB(48,48,58) or Color3.fromRGB(40,40,46)
				tb.Stroke.Color = isCur and CTh.A or tb.Accent
				tb.Stroke.Thickness = isCur and 1.8 or 1
				tb.Stroke.Transparency = isCur and 0.15 or 0.55
				tb.BadgeSk.Color = CTh.A
				tb.BadgeLbl.TextColor3 = CTh.A
			end
		end
		table.insert(TE.ThemeHooks, refreshThemeButtons)

		local function cTBtn(n, mc, tc, ac, tk)
			local b = Instance.new("TextButton", sTh) b.Size, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize, b.TextXAlignment = UDim2.new(1,0,0,40), Color3.fromRGB(40,40,46), "        " .. n, ac, Enum.Font.GothamBold, 14, Enum.TextXAlignment.Left
			Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
			local badge = Instance.new("Frame", b) badge.Size, badge.Position, badge.BackgroundColor3, badge.BorderSizePixel = UDim2.new(0,26,0,26), UDim2.new(0,9,0.5,-13), Color3.fromRGB(28,28,34), 0
			Instance.new("UICorner", badge).CornerRadius = UDim.new(0,6)
			local bSk = Instance.new("UIStroke", b) bSk.Color, bSk.Thickness, bSk.Transparency = ac, 1, 0.55
			local badgeSk = Instance.new("UIStroke", badge) badgeSk.Color, badgeSk.Thickness, badgeSk.Transparency = ac, 1, 0.4
			local badgeLbl = Instance.new("TextLabel", badge) badgeLbl.Size, badgeLbl.BackgroundTransparency, badgeLbl.Text, badgeLbl.TextColor3, badgeLbl.Font, badgeLbl.TextSize = UDim2.new(1,0,1,0), 1, "🎨", ac, Enum.Font.GothamBlack, 13
			table.insert(themeBtnsList, {Key=tk, Btn=b, Stroke=bSk, Accent=ac, BadgeSk=badgeSk, BadgeLbl=badgeLbl})
			b.MouseButton1Click:Connect(function()
				appT(mc, tc, ac, tk)
				if sNotif then sNotif("Tema", "Tema " .. n .. " aplicado em todo o Hub!", "Success") end
			end)
		end
		cTBtn("Orion", Color3.fromRGB(36,36,37), Color3.fromRGB(30,30,30), Color3.fromRGB(52,152,219), "Orion")
		cTBtn("Vampiro", Color3.fromRGB(20,10,10), Color3.fromRGB(15,5,5), Color3.fromRGB(220,50,50), "Vampiro")
		cTBtn("Tóxico", Color3.fromRGB(15,25,15), Color3.fromRGB(10,15,10), Color3.fromRGB(50,220,100), "Tóxico")
		cTBtn("Ametista", Color3.fromRGB(30,20,40), Color3.fromRGB(20,10,30), Color3.fromRGB(155,89,182), "Ametista")
		cTBtn("Ouro", Color3.fromRGB(40,35,20), Color3.fromRGB(30,25,10), Color3.fromRGB(241,196,15), "Ouro")
		cTBtn("Sakura", Color3.fromRGB(40,25,30), Color3.fromRGB(30,15,20), Color3.fromRGB(255,153,204), "Sakura")
		cTBtn("Neon", Color3.fromRGB(15,30,35), Color3.fromRGB(10,20,25), Color3.fromRGB(0,255,255), "Neon")
		cTBtn("Magma", Color3.fromRGB(40,20,10), Color3.fromRGB(30,10,5), Color3.fromRGB(230,126,34), "Magma")
		cTBtn("Cyberpunk", Color3.fromRGB(20,20,25), Color3.fromRGB(15,15,20), Color3.fromRGB(255,255,0), "Cyberpunk")
		cTBtn("Oceano", Color3.fromRGB(10,25,40), Color3.fromRGB(5,15,30), Color3.fromRGB(0,190,255), "Oceano")
		cTBtn("Inferno", Color3.fromRGB(25,5,5), Color3.fromRGB(15,0,0), Color3.fromRGB(255,80,0), "Inferno")
		cTBtn("Fantasma", Color3.fromRGB(45,45,50), Color3.fromRGB(35,35,40), Color3.fromRGB(220,220,230), "Fantasma")
		cTBtn("Floresta", Color3.fromRGB(15,30,15), Color3.fromRGB(10,20,10), Color3.fromRGB(100,255,100), "Floresta")
	end

	local sPly, disconnectedTarget, refreshAllPlayerLists

	-- Defense & Combat
	do
		cST("🎯 CONFIGURAÇÃO DE AIMBOT & SILENT", sDC)

		local focusBanner = Instance.new("TextLabel", sDC)
		focusBanner.Size, focusBanner.BackgroundColor3, focusBanner.Text, focusBanner.TextColor3, focusBanner.Font, focusBanner.TextSize, focusBanner.TextXAlignment = UDim2.new(1,0,0,30), Color3.fromRGB(32,32,38), "  📌 Parte selecionada: " .. st.selectedAimPart, Color3.fromRGB(220,225,235), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left
		Instance.new("UICorner", focusBanner).CornerRadius = UDim.new(0,6)
		local bannerStroke = Instance.new("UIStroke", focusBanner) bannerStroke.Color, bannerStroke.Thickness = CTh.A, 1.1 table.insert(TE.Accs, bannerStroke)

		local partContainer = Instance.new("Frame", sDC)
		partContainer.Size, partContainer.BackgroundColor3 = UDim2.new(1,0,0,140), Color3.fromRGB(30,30,35)
		Instance.new("UICorner", partContainer).CornerRadius = UDim.new(0,8)
		local containerStroke = Instance.new("UIStroke", partContainer) containerStroke.Color, containerStroke.Thickness = CTh.A, 1 table.insert(TE.Accs, containerStroke)

		local cPad = Instance.new("UIPadding", partContainer)
		cPad.PaddingTop, cPad.PaddingBottom, cPad.PaddingLeft, cPad.PaddingRight = UDim.new(0,8), UDim.new(0,8), UDim.new(0,8), UDim.new(0,8)

		local partGrid = Instance.new("UIGridLayout", partContainer)
		partGrid.CellSize, partGrid.CellPadding, partGrid.HorizontalAlignment, partGrid.FillDirectionMaxCells = UDim2.new(0.485,0,0,36), UDim2.new(0.03,0,0,8), Enum.HorizontalAlignment.Center, 2

		local partsList = {
			{n="Cabeça", ic="🧠"},
			{n="Tronco", ic="🛡️"},
			{n="Braço Esquerdo", ic="💪"},
			{n="Braço Direito", ic="💪"},
			{n="Perna Esquerda", ic="🦵"},
			{n="Perna Direita", ic="🦵"}
		}
		local partButtons = {}
		local function refreshAimPartButtons()
			for pName, data in pairs(partButtons) do
				local isSel = (pName == st.selectedAimPart)
				data.Btn.BackgroundColor3 = isSel and CTh.A or Color3.fromRGB(46,46,53)
				data.Stroke.Color = isSel and Color3.fromRGB(255,255,255) or CTh.A
				data.Stroke.Thickness = isSel and 1.5 or 1
				data.Stroke.Transparency = isSel and 0.1 or 0.65
			end
		end
		table.insert(TE.ThemeHooks, refreshAimPartButtons)

		for _, item in ipairs(partsList) do
			local partName = item.n
			local active = (partName == st.selectedAimPart)
			local btn = Instance.new("TextButton", partContainer)
			btn.BackgroundColor3, btn.Text, btn.TextColor3, btn.Font, btn.TextSize = (active and CTh.A or Color3.fromRGB(46,46,53)), item.ic .. "  " .. partName, Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 11
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
			local stroke = Instance.new("UIStroke", btn)
			stroke.Color, stroke.Thickness = (active and Color3.fromRGB(255,255,255) or CTh.A), (active and 1.5 or 1)
			btn.MouseButton1Click:Connect(function()
				st.selectedAimPart = partName HC.AimPart = partName saveC()
				focusBanner.Text = "  📌 Parte selecionada: " .. partName
				refreshAimPartButtons()
				if sNotif then sNotif("Aimbot", "Foco alterado para: " .. partName, "Info") end
			end)
			partButtons[partName] = {Btn=btn, Stroke=stroke}
		end

		cST("👥 SELECIONAR ALVO (AIMBOT & SILENT)", sDC)
		local DcTgtF = Instance.new("Frame", sDC) DcTgtF.Size, DcTgtF.BackgroundColor3 = UDim2.new(1,0,0,50), Color3.fromRGB(35,35,40)
		Instance.new("UICorner", DcTgtF).CornerRadius = UDim.new(0,8)
		local dcTgtSk = Instance.new("UIStroke", DcTgtF) dcTgtSk.Color, dcTgtSk.Thickness, dcTgtSk.Transparency = CTh.A, 1, 0.5 table.insert(TE.Accs, dcTgtSk)
		local DcTarName = Instance.new("TextLabel", DcTgtF) DcTarName.Size, DcTarName.Position, DcTarName.BackgroundTransparency, DcTarName.Text, DcTarName.TextColor3, DcTarName.Font, DcTarName.TextSize, DcTarName.TextXAlignment = UDim2.new(0.4,0,1,0), UDim2.new(0,15,0,0), 1, "Select Player", Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 14, Enum.TextXAlignment.Left table.insert(TE.Txs, DcTarName)
		local DcSearchIcon = Instance.new("ImageLabel", DcTgtF) DcSearchIcon.Size, DcSearchIcon.Position, DcSearchIcon.BackgroundTransparency, DcSearchIcon.Image = UDim2.new(0,18,0,18), UDim2.new(1,-115,0.5,-9), 1, "rbxassetid://6031094667" DcSearchIcon.ImageColor3 = CTh.A table.insert(TE.Accs, DcSearchIcon)
		local DcSelText = Instance.new("TextLabel", DcTgtF) DcSelText.Size, DcSelText.Position, DcSelText.BackgroundTransparency, DcSelText.Text, DcSelText.TextColor3, DcSelText.Font, DcSelText.TextSize, DcSelText.TextXAlignment = UDim2.new(0,60,0,18), UDim2.new(1,-95,0.5,-9), 1, "Selected", Color3.fromRGB(180,180,180), Enum.Font.Gotham, 13, Enum.TextXAlignment.Left DcSelText.TextTruncate = Enum.TextTruncate.AtEnd table.insert(TE.Txs, DcSelText)
		local DcArrow = Instance.new("TextLabel", DcTgtF) DcArrow.Size, DcArrow.Position, DcArrow.BackgroundTransparency, DcArrow.Text, DcArrow.TextColor3, DcArrow.Font, DcArrow.TextSize = UDim2.new(0,18,0,18), UDim2.new(1,-25,0.5,-9), 1, "▼", CTh.A, Enum.Font.GothamBold, 12 table.insert(TE.Txs, DcArrow)
		local DcTgtBtn = Instance.new("TextButton", DcTgtF) DcTgtBtn.Size, DcTgtBtn.BackgroundTransparency, DcTgtBtn.Text = UDim2.new(1,0,1,0), 1, ""

		local DcPLContainer = Instance.new("Frame", sDC) DcPLContainer.Size, DcPLContainer.BackgroundTransparency, DcPLContainer.Visible = UDim2.new(1,0,0,225), 1, false
		local DcSBF = Instance.new("Frame", DcPLContainer) DcSBF.Size, DcSBF.BackgroundColor3 = UDim2.new(1,0,0,35), Color3.fromRGB(30,30,35) Instance.new("UICorner", DcSBF).CornerRadius = UDim.new(0,6)
		local DcSIc = Instance.new("ImageLabel", DcSBF) DcSIc.Size, DcSIc.Position, DcSIc.BackgroundTransparency, DcSIc.Image = UDim2.new(0,18,0,18), UDim2.new(0,10,0.5,-9), 1, "rbxassetid://6031094667" DcSIc.ImageColor3 = CTh.A table.insert(TE.Accs, DcSIc)
		local DcSInp = Instance.new("TextBox", DcSBF) DcSInp.Size, DcSInp.Position, DcSInp.BackgroundTransparency, DcSInp.Text, DcSInp.PlaceholderText, DcSInp.TextColor3, DcSInp.Font, DcSInp.TextSize, DcSInp.TextXAlignment = UDim2.new(1,-45,1,0), UDim2.new(0,35,0,0), 1, "", "Pesquisar jogador...", Color3.fromRGB(255,255,255), Enum.Font.Gotham, 13, Enum.TextXAlignment.Left

		local DcPLF = Instance.new("ScrollingFrame", DcPLContainer) DcPLF.Size, DcPLF.Position, DcPLF.BackgroundColor3, DcPLF.BorderSizePixel, DcPLF.ScrollBarThickness = UDim2.new(1,0,1,-45), UDim2.new(0,0,0,45), Color3.fromRGB(30,30,35), 0, 4 Instance.new("UICorner", DcPLF).CornerRadius = UDim.new(0,6)
		local DcUIL = Instance.new("UIListLayout", DcPLF) DcUIL.Padding, DcUIL.HorizontalAlignment, DcUIL.SortOrder = UDim.new(0,6), Enum.HorizontalAlignment.Center, Enum.SortOrder.Name
		DcUIL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() DcPLF.CanvasSize = UDim2.new(0,0,0,DcUIL.AbsoluteContentSize.Y+10) end)

		DcTgtBtn.MouseButton1Click:Connect(function() DcPLContainer.Visible = not DcPLContainer.Visible DcArrow.Text = DcPLContainer.Visible and "▲" or "▼" end)

		local function uDcPL()
			for _, child in ipairs(DcPLF:GetChildren()) do
				if child:IsA("TextButton") then pcall(function() child:Destroy() end) end
			end
			local f = string.lower(DcSInp.Text or "")
			if disconnectedTarget then
				local p = disconnectedTarget
				local b = Instance.new("TextButton", DcPLF) b.Size, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize, b.TextXAlignment = UDim2.new(1,-12,0,44), Color3.fromRGB(45,30,30), "              " .. (p.DisplayName or "Jogador"), Color3.fromRGB(240,240,240), Enum.Font.GothamBold, 13, Enum.TextXAlignment.Left
				Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
				local stroke = Instance.new("UIStroke", b) stroke.Color, stroke.Thickness = Color3.fromRGB(255,60,60), 1.5
				local subT = Instance.new("TextLabel", b) subT.Size, subT.Position, subT.BackgroundTransparency, subT.Text, subT.TextColor3, subT.Font, subT.TextSize, subT.TextXAlignment = UDim2.new(1,-45,0,15), UDim2.new(0,45,0,24), 1, "@" .. (p.Name or "unknown"), Color3.fromRGB(200,150,150), Enum.Font.Gotham, 11, Enum.TextXAlignment.Left
				local avI = Instance.new("ImageLabel", b) avI.Size, avI.Position, avI.BackgroundTransparency, avI.BackgroundColor3 = UDim2.new(0,32,0,32), UDim2.new(0,8,0.5,-16), 1, Color3.fromRGB(30,30,35) Instance.new("UICorner", avI).CornerRadius = UDim.new(1,0)
				task.spawn(function()
					pcall(function()
						local r = P:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
						if r and avI.Parent then avI.Image = r end
					end)
				end)
				b.MouseButton1Click:Connect(function() disconnectedTarget = nil if refreshAllPlayerLists then refreshAllPlayerLists() end if sNotif then sNotif("Viewer", "Jogador offline removido.", "Info") end end)
			end
			for _, p in ipairs(P:GetPlayers()) do
				if p ~= LP and not isFriend(p) then
					local b = Instance.new("TextButton", DcPLF) b.Size, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize, b.TextXAlignment = UDim2.new(1,-12,0,44), Color3.fromRGB(42,42,48), "              " .. (p.DisplayName or p.Name), Color3.fromRGB(240,240,240), Enum.Font.GothamBold, 13, Enum.TextXAlignment.Left
					Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
					local bSk = Instance.new("UIStroke", b) bSk.Color, bSk.Thickness, bSk.Transparency = CTh.A, 1, 0.6 table.insert(TE.Accs, bSk)
					local subT = Instance.new("TextLabel", b) subT.Size, subT.Position, subT.BackgroundTransparency, subT.Text, subT.TextColor3, subT.Font, subT.TextSize, subT.TextXAlignment = UDim2.new(1,-45,0,15), UDim2.new(0,45,0,24), 1, "@" .. p.Name, Color3.fromRGB(160,160,165), Enum.Font.Gotham, 11, Enum.TextXAlignment.Left
					local avI = Instance.new("ImageLabel", b) avI.Size, avI.Position, avI.BackgroundTransparency, avI.BackgroundColor3 = UDim2.new(0,32,0,32), UDim2.new(0,8,0.5,-16), 1, Color3.fromRGB(30,30,35) Instance.new("UICorner", avI).CornerRadius = UDim.new(1,0)
					task.spawn(function()
						pcall(function()
							local r = P:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
							if r and avI.Parent then avI.Image = r end
						end)
					end)
					b.MouseButton1Click:Connect(function()
						if sPly == p then sPly = nil DcSelText.Text = "Selected" if sNotif then sNotif("Viewer", "Jogador desmarcado.", "Info") end
						else sPly = p disconnectedTarget = nil DcTarName.Text = "Select Player" DcSelText.Text = (p.DisplayName or p.Name) if sNotif then sNotif("Alvo", "Selecionado: " .. p.Name, "Info") end end
						if refreshAllPlayerLists then refreshAllPlayerLists() end
						DcPLContainer.Visible = false DcArrow.Text = "▼"
					end)
					local pn, pd = string.lower(p.Name), string.lower(p.DisplayName or p.Name)
					b.Visible = (f == "" or string.find(pn, f) or string.find(pd, f))
				end
			end
		end
		DcSInp:GetPropertyChangedSignal("Text"):Connect(uDcPL)

		cST("⚔️ MODOS DE MIRA", sDC)
		cTog("🎯 Aimbot", sDC, st.aimbotOn, function(s) st.aimbotOn = s HC.Aimbot = s saveC() if sNotif then sNotif("Aimbot", s and ("Aimbot ativado focando em: " .. st.selectedAimPart) or "Aimbot desativado.", s and "Success" or "Info") end end, "Aimbot")
		cTog("👻 Silent Aim", sDC, st.silentAimOn, function(s) st.silentAimOn = s HC.SilentAim = s saveC() if sNotif then sNotif("Silent Aim", s and ("Silent Aim ativado focando em: " .. st.selectedAimPart) or "Silent Aim desativado.", s and "Success" or "Info") end end, "SilentAim")

		local function getTargetPartObject(char, partName)
			if not char then return nil end
			if partName == "Cabeça" then return char:FindFirstChild("Head")
			elseif partName == "Tronco" then return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
			elseif partName == "Braço Esquerdo" then return char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("Left Arm") or char:FindFirstChild("LeftHand")
			elseif partName == "Braço Direito" then return char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm") or char:FindFirstChild("RightHand")
			elseif partName == "Perna Direita" then return char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg") or char:FindFirstChild("RightFoot")
			elseif partName == "Perna Esquerda" then return char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("Left Leg") or char:FindFirstChild("LeftFoot") end
			return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		end

		local function getBestTarget()
			local cam = W.CurrentCamera if not cam then return nil end
			if sPly and sPly.Character and sPly.Character:FindFirstChild("Humanoid") and sPly.Character.Humanoid.Health > 0 then
				local selPart = getTargetPartObject(sPly.Character, st.selectedAimPart)
				if selPart then return selPart end
			end
			local closestPart, shortestDist = nil, math.huge
			for _, p in ipairs(P:GetPlayers()) do
				if p ~= LP and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 and not isFriend(p) then
					local part = getTargetPartObject(p.Character, st.selectedAimPart)
					if part then
						local pos, onScreen = cam:WorldToViewportPoint(part.Position)
						if onScreen then
							local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)).Magnitude
							if dist < shortestDist then shortestDist, closestPart = dist, part end
						end
					end
				end
			end
			return closestPart
		end

		if cn.aimLoop then cn.aimLoop:Disconnect() end
		cn.aimLoop = RS.RenderStepped:Connect(function()
			if st.aimbotOn then
				local target, cam = getBestTarget(), W.CurrentCamera
				if target and cam then cam.CFrame = CFrame.new(cam.CFrame.Position, target.Position) end
			end
		end)

		st.uDcPL = uDcPL
		st.syncDcTargetUI = function()
			if sPly and sPly.Parent then
				DcTarName.Text = "Select Player"
				DcSelText.Text = (sPly.DisplayName or sPly.Name)
			elseif not disconnectedTarget then
				DcSelText.Text = "Selected"
			end
		end
	end

	-- Viewer e Loop
	do
		cST("👥 VIEWER & LOOP PLAYERS", sV)
		local uPL

		cTog("🛡️ Whitelist de Amigos", sV, st.wlOn, function(s) st.wlOn = s HC.Whitelist = s saveC() if refreshAllPlayerLists then refreshAllPlayerLists() end uESP() if sNotif then sNotif("Whitelist", s and "Whitelist de amigos ativada!" or "Whitelist de amigos desativada.", s and "Success" or "Info") end end, "Whitelist")

		local TgtF = Instance.new("Frame", sV) TgtF.Size, TgtF.BackgroundColor3 = UDim2.new(1,0,0,50), Color3.fromRGB(35,35,40)
		Instance.new("UICorner", TgtF).CornerRadius = UDim.new(0,8)
		local tgtSk = Instance.new("UIStroke", TgtF) tgtSk.Color, tgtSk.Thickness, tgtSk.Transparency = CTh.A, 1, 0.5 table.insert(TE.Accs, tgtSk)
		local TarName = Instance.new("TextLabel", TgtF) TarName.Size, TarName.Position, TarName.BackgroundTransparency, TarName.Text, TarName.TextColor3, TarName.Font, TarName.TextSize, TarName.TextXAlignment = UDim2.new(0.4,0,1,0), UDim2.new(0,15,0,0), 1, "Select Player", Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 14, Enum.TextXAlignment.Left table.insert(TE.Txs, TarName)
		local SelectSearchIcon = Instance.new("ImageLabel", TgtF) SelectSearchIcon.Size, SelectSearchIcon.Position, SelectSearchIcon.BackgroundTransparency, SelectSearchIcon.Image = UDim2.new(0,18,0,18), UDim2.new(1,-115,0.5,-9), 1, "rbxassetid://6031094667" SelectSearchIcon.ImageColor3 = CTh.A table.insert(TE.Accs, SelectSearchIcon)
		local SelText = Instance.new("TextLabel", TgtF) SelText.Size, SelText.Position, SelText.BackgroundTransparency, SelText.Text, SelText.TextColor3, SelText.Font, SelText.TextSize, SelText.TextXAlignment = UDim2.new(0,60,0,18), UDim2.new(1,-95,0.5,-9), 1, "Selected", Color3.fromRGB(180,180,180), Enum.Font.Gotham, 13, Enum.TextXAlignment.Left SelText.TextTruncate = Enum.TextTruncate.AtEnd table.insert(TE.Txs, SelText)
		local Arrow = Instance.new("TextLabel", TgtF) Arrow.Size, Arrow.Position, Arrow.BackgroundTransparency, Arrow.Text, Arrow.TextColor3, Arrow.Font, Arrow.TextSize = UDim2.new(0,18,0,18), UDim2.new(1,-25,0.5,-9), 1, "▼", CTh.A, Enum.Font.GothamBold, 12 table.insert(TE.Txs, Arrow)
		local TgtBtn = Instance.new("TextButton", TgtF) TgtBtn.Size, TgtBtn.BackgroundTransparency, TgtBtn.Text = UDim2.new(1,0,1,0), 1, ""

		local PLContainer = Instance.new("Frame", sV) PLContainer.Size, PLContainer.BackgroundTransparency, PLContainer.Visible = UDim2.new(1,0,0,225), 1, false
		local SBF = Instance.new("Frame", PLContainer) SBF.Size, SBF.BackgroundColor3 = UDim2.new(1,0,0,35), Color3.fromRGB(30,30,35) Instance.new("UICorner", SBF).CornerRadius = UDim.new(0,6)
		local SIc = Instance.new("ImageLabel", SBF) SIc.Size, SIc.Position, SIc.BackgroundTransparency, SIc.Image = UDim2.new(0,18,0,18), UDim2.new(0,10,0.5,-9), 1, "rbxassetid://6031094667" SIc.ImageColor3 = CTh.A table.insert(TE.Accs, SIc)
		local SInp = Instance.new("TextBox", SBF) SInp.Size, SInp.Position, SInp.BackgroundTransparency, SInp.Text, SInp.PlaceholderText, SInp.TextColor3, SInp.Font, SInp.TextSize, SInp.TextXAlignment = UDim2.new(1,-45,1,0), UDim2.new(0,35,0,0), 1, "", "Pesquisar jogador...", Color3.fromRGB(255,255,255), Enum.Font.Gotham, 13, Enum.TextXAlignment.Left

		local PLF = Instance.new("ScrollingFrame", PLContainer) PLF.Size, PLF.Position, PLF.BackgroundColor3, PLF.BorderSizePixel, PLF.ScrollBarThickness = UDim2.new(1,0,1,-45), UDim2.new(0,0,0,45), Color3.fromRGB(30,30,35), 0, 4 Instance.new("UICorner", PLF).CornerRadius = UDim.new(0,6)
		local UIL = Instance.new("UIListLayout", PLF) UIL.Padding, UIL.HorizontalAlignment, UIL.SortOrder = UDim.new(0,6), Enum.HorizontalAlignment.Center, Enum.SortOrder.Name
		UIL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() PLF.CanvasSize = UDim2.new(0,0,0,UIL.AbsoluteContentSize.Y+10) end)

		TgtBtn.MouseButton1Click:Connect(function() PLContainer.Visible = not PLContainer.Visible Arrow.Text = PLContainer.Visible and "▲" or "▼" end)

		uPL = function()
			for _, child in ipairs(PLF:GetChildren()) do
				if child:IsA("TextButton") then pcall(function() child:Destroy() end) end
			end
			local f = string.lower(SInp.Text or "")
			if disconnectedTarget then
				local p = disconnectedTarget
				local b = Instance.new("TextButton", PLF) b.Size, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize, b.TextXAlignment = UDim2.new(1,-12,0,44), Color3.fromRGB(45,30,30), "              " .. (p.DisplayName or "Jogador"), Color3.fromRGB(240,240,240), Enum.Font.GothamBold, 13, Enum.TextXAlignment.Left
				Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
				local stroke = Instance.new("UIStroke", b) stroke.Color, stroke.Thickness = Color3.fromRGB(255,60,60), 1.5
				local subT = Instance.new("TextLabel", b) subT.Size, subT.Position, subT.BackgroundTransparency, subT.Text, subT.TextColor3, subT.Font, subT.TextSize, subT.TextXAlignment = UDim2.new(1,-45,0,15), UDim2.new(0,45,0,24), 1, "@" .. (p.Name or "unknown"), Color3.fromRGB(200,150,150), Enum.Font.Gotham, 11, Enum.TextXAlignment.Left
				local avI = Instance.new("ImageLabel", b) avI.Size, avI.Position, avI.BackgroundTransparency, avI.BackgroundColor3 = UDim2.new(0,32,0,32), UDim2.new(0,8,0.5,-16), 1, Color3.fromRGB(30,30,35) Instance.new("UICorner", avI).CornerRadius = UDim.new(1,0)
				task.spawn(function()
					pcall(function()
						local r = P:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
						if r and avI.Parent then avI.Image = r end
					end)
				end)
				b.MouseButton1Click:Connect(function() disconnectedTarget = nil if refreshAllPlayerLists then refreshAllPlayerLists() end if sNotif then sNotif("Viewer", "Jogador offline removido.", "Info") end end)
			end
			for _, p in ipairs(P:GetPlayers()) do
				if p ~= LP and not isFriend(p) then
					local b = Instance.new("TextButton", PLF) b.Size, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize, b.TextXAlignment = UDim2.new(1,-12,0,44), Color3.fromRGB(42,42,48), "              " .. (p.DisplayName or p.Name), Color3.fromRGB(240,240,240), Enum.Font.GothamBold, 13, Enum.TextXAlignment.Left
					Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
					local bSk = Instance.new("UIStroke", b) bSk.Color, bSk.Thickness, bSk.Transparency = CTh.A, 1, 0.6 table.insert(TE.Accs, bSk)
					local subT = Instance.new("TextLabel", b) subT.Size, subT.Position, subT.BackgroundTransparency, subT.Text, subT.TextColor3, subT.Font, subT.TextSize, subT.TextXAlignment = UDim2.new(1,-45,0,15), UDim2.new(0,45,0,24), 1, "@" .. p.Name, Color3.fromRGB(160,160,165), Enum.Font.Gotham, 11, Enum.TextXAlignment.Left
					local avI = Instance.new("ImageLabel", b) avI.Size, avI.Position, avI.BackgroundTransparency, avI.BackgroundColor3 = UDim2.new(0,32,0,32), UDim2.new(0,8,0.5,-16), 1, Color3.fromRGB(30,30,35) Instance.new("UICorner", avI).CornerRadius = UDim.new(1,0)
					task.spawn(function()
						pcall(function()
							local r = P:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
							if r and avI.Parent then avI.Image = r end
						end)
					end)
					b.MouseButton1Click:Connect(function()
						if sPly == p then sPly = nil SelText.Text = "Selected" if sNotif then sNotif("Viewer", "Jogador desmarcado.", "Info") end
						else sPly = p disconnectedTarget = nil TarName.Text = "Select Player" SelText.Text = (p.DisplayName or p.Name) if sNotif then sNotif("Alvo", "Selecionado: " .. p.Name, "Info") end end
						if refreshAllPlayerLists then refreshAllPlayerLists() end
						PLContainer.Visible = false Arrow.Text = "▼"
					end)
					local pn, pd = string.lower(p.Name), string.lower(p.DisplayName or p.Name)
					b.Visible = (f == "" or string.find(pn, f) or string.find(pd, f))
				end
			end
		end
		SInp:GetPropertyChangedSignal("Text"):Connect(uPL)

		refreshAllPlayerLists = function()
			uPL()
			if st.uDcPL then st.uDcPL() end
			if sPly and sPly.Parent then
				TarName.Text = "Select Player"
				SelText.Text = (sPly.DisplayName or sPly.Name)
			elseif not disconnectedTarget then
				SelText.Text = "Selected"
			end
			if st.syncDcTargetUI then st.syncDcTargetUI() end
		end

		P.PlayerRemoving:Connect(function(p)
			if sPly == p then sPly = nil disconnectedTarget = {Name=p.Name, DisplayName=p.DisplayName, UserId=p.UserId} end
			if st.aLH then st.aLH(p, "EXIT") end
			if refreshAllPlayerLists then refreshAllPlayerLists() end
		end)
		P.PlayerAdded:Connect(function(p)
			if disconnectedTarget and p.Name == disconnectedTarget.Name then disconnectedTarget = nil end
			if st.aLH then st.aLH(p, "JOIN") end
			if refreshAllPlayerLists then refreshAllPlayerLists() end
		end)

		refreshAllPlayerLists()

		cST("💀 LOOP DEATH", sV)
		local flingOrigCF
		cTog("🌪️ Loop <font color='#39FF14'><b>Fling</b></font>", sV, false, function(s)
			if s then
				if not sPly and not disconnectedTarget then if sNotif then sNotif("Aviso", "Selecione um jogador primeiro!", "Error") end return end
				local c = LP.Character if c and c:FindFirstChild("HumanoidRootPart") then flingOrigCF = c.HumanoidRootPart.CFrame end
				if cn.fling then cn.fling:Disconnect() end
				cn.fling = RS.Heartbeat:Connect(function()
					local char = LP.Character
					if char and sPly and sPly.Character and char:FindFirstChild("HumanoidRootPart") and sPly.Character:FindFirstChild("HumanoidRootPart") then
						local hrp, tHrp = char.HumanoidRootPart, sPly.Character.HumanoidRootPart
						hrp.RotVelocity = Vector3.new(30000,30000,30000)
						hrp.AssemblyLinearVelocity = tHrp.AssemblyLinearVelocity + Vector3.new(0, 50, 0)
						for _, part in ipairs(char:GetChildren()) do if part:IsA("BasePart") then part.CanCollide = false end end
						hrp.CFrame = tHrp.CFrame + (tHrp.AssemblyLinearVelocity * 0.15)
					end
				end)
				if sNotif then sNotif("Fling", "Fling ativado!", "Success") end
			else
				if cn.fling then cn.fling:Disconnect() cn.fling = nil end
				local c = LP.Character
				if c and c:FindFirstChild("HumanoidRootPart") then
					local hrp = c.HumanoidRootPart
					hrp.RotVelocity, hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.new(0,0,0), Vector3.new(0,0,0), Vector3.new(0,0,0)
					for _, part in ipairs(c:GetChildren()) do if part:IsA("BasePart") then part.CanCollide = true end end
					if flingOrigCF then hrp.CFrame = flingOrigCF + Vector3.new(0, 3, 0) end
				end
				if sNotif then sNotif("Fling", "Fling desativado. Posição restaurada com segurança.", "Info") end
			end
		end, nil)

		cST("⚙️ AÇÕES", sV)
		local function cAB(n, p, cb)
			local B = Instance.new("TextButton", p) B.Size, B.BackgroundColor3, B.Text, B.TextColor3, B.Font, B.TextSize = UDim2.new(1,0,0,38), Color3.fromRGB(40,40,46), n, Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 13
			Instance.new("UICorner", B).CornerRadius = UDim.new(0,8)
			local bSk = Instance.new("UIStroke", B) bSk.Color, bSk.Thickness, bSk.Transparency = CTh.A, 1, 0.55 table.insert(TE.Accs, bSk)
			B.MouseButton1Click:Connect(function() if sPly then cb(sPly) else if sNotif then sNotif("Aviso", "Selecione um jogador na lista acima primeiro!", "Error") end end end)
		end
		cAB("🚀 Teleport", sV, function(t) if t.Character and t.Character:FindFirstChild("HumanoidRootPart") and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 2) if sNotif then sNotif("Teleport", "Teleportado!", "Success") end end end)
		cTog("👁️ View (Spectate)", sV, false, function(s)
			if s and sPly and sPly.Character and sPly.Character:FindFirstChild("Humanoid") then W.CurrentCamera.CameraSubject = sPly.Character.Humanoid if sNotif then sNotif("View", "Assistindo", "Info") end
			elseif LP.Character and LP.Character:FindFirstChild("Humanoid") then W.CurrentCamera.CameraSubject = LP.Character.Humanoid if sNotif then sNotif("View", "Câmera restaurada.", "Info") end end
		end, nil)
		cTog("🔁 Loopgoto", sV, false, function(s)
			if s then
				if not sPly then if sNotif then sNotif("Aviso", "Selecione um jogador!", "Error") end return end
				if cn.lg then cn.lg:Disconnect() end
				cn.lg = RS.Heartbeat:Connect(function() if sPly and sPly.Character and sPly.Character:FindFirstChild("HumanoidRootPart") and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.CFrame = sPly.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3) end end)
				if sNotif then sNotif("Loopgoto", "Loopgoto ativado!", "Success") end
			elseif cn.lg then cn.lg:Disconnect() cn.lg = nil if sNotif then sNotif("Loopgoto", "Loopgoto desativado.", "Info") end end
		end, nil)
		cTog("🏃 Follow Player", sV, false, function(s)
			if s then
				if not sPly then if sNotif then sNotif("Aviso", "Selecione um jogador!", "Error") end return end
				if cn.flw then cn.flw:Disconnect() end
				cn.flw = RS.Heartbeat:Connect(function() if sPly and sPly.Character and sPly.Character:FindFirstChild("HumanoidRootPart") and LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid:MoveTo(sPly.Character.HumanoidRootPart.Position) end end)
				if sNotif then sNotif("Follow Player", "Seguindo jogador!", "Success") end
			elseif cn.flw then cn.flw:Disconnect() cn.flw = nil if sNotif then sNotif("Follow Player", "Seguir jogador desativado.", "Info") end end
		end, nil)

		local hpOrigCF
		cTog("🐶 Headpet", sV, false, function(s)
			if s then
				if not sPly then if sNotif then sNotif("Aviso", "Selecione um jogador!", "Error") end return end
				local c = LP.Character if c and c:FindFirstChild("HumanoidRootPart") then hpOrigCF = c.HumanoidRootPart.CFrame end
				if cn.hp then cn.hp:Disconnect() end
				cn.hp = RS.RenderStepped:Connect(function()
					if sPly and sPly.Character and sPly.Character:FindFirstChild("Head") and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
						local hrp, hum = LP.Character.HumanoidRootPart, LP.Character:FindFirstChildOfClass("Humanoid")
						if hum then hum.PlatformStand = true end
						hrp.CFrame = sPly.Character.Head.CFrame * CFrame.new(0, 1.15, 0)
						hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.new(0,0,0), Vector3.new(0,0,0)
					end
				end)
				if sNotif then sNotif("Headpet", "Ativado!", "Success") end
			else
				if cn.hp then cn.hp:Disconnect() cn.hp = nil end
				if LP.Character then local hum = LP.Character:FindFirstChildOfClass("Humanoid") if hum then hum.PlatformStand = false end end
				if hpOrigCF and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.CFrame = hpOrigCF end
				if sNotif then sNotif("Headpet", "Desativado.", "Info") end
			end
		end, nil)

		cAB("📋 Copiar Username", sV, function(t) if type(setclipboard) == "function" then pcall(function() setclipboard(t.Name) end) if sNotif then sNotif("Copiado", "Username copiado!", "Success") end end end)
		cAB("📋 Copiar ID", sV, function(t) if type(setclipboard) == "function" then pcall(function() setclipboard(tostring(t.UserId)) end) if sNotif then sNotif("Copiado", "ID copiado!", "Success") end end end)
		cAB("📋 Copiar Name", sV, function(t) if type(setclipboard) == "function" then pcall(function() setclipboard(t.DisplayName) end) if sNotif then sNotif("Copiado", "Display Name copiado!", "Success") end end end)
	end

	local ThemePresets = {
		Orion={Color3.fromRGB(36,36,37), Color3.fromRGB(30,30,30), Color3.fromRGB(52,152,219)},
		Vampiro={Color3.fromRGB(20,10,10), Color3.fromRGB(15,5,5), Color3.fromRGB(220,50,50)},
		Tóxico={Color3.fromRGB(15,25,15), Color3.fromRGB(10,15,10), Color3.fromRGB(50,220,100)},
		Ametista={Color3.fromRGB(30,20,40), Color3.fromRGB(20,10,30), Color3.fromRGB(155,89,182)},
		Ouro={Color3.fromRGB(40,35,20), Color3.fromRGB(30,25,10), Color3.fromRGB(241,196,15)},
		Sakura={Color3.fromRGB(40,25,30), Color3.fromRGB(30,15,20), Color3.fromRGB(255,153,204)},
		Neon={Color3.fromRGB(15,30,35), Color3.fromRGB(10,20,25), Color3.fromRGB(0,255,255)},
		Magma={Color3.fromRGB(40,20,10), Color3.fromRGB(30,10,5), Color3.fromRGB(230,126,34)},
		Cyberpunk={Color3.fromRGB(20,20,25), Color3.fromRGB(15,15,20), Color3.fromRGB(255,255,0)},
		Oceano={Color3.fromRGB(10,25,40), Color3.fromRGB(5,15,30), Color3.fromRGB(0,190,255)},
		Inferno={Color3.fromRGB(25,5,5), Color3.fromRGB(15,0,0), Color3.fromRGB(255,80,0)},
		Fantasma={Color3.fromRGB(45,45,50), Color3.fromRGB(35,35,40), Color3.fromRGB(220,220,230)},
		Floresta={Color3.fromRGB(15,30,15), Color3.fromRGB(10,20,10), Color3.fromRGB(100,255,100)}
	}

	task.spawn(function()
		if not LP.Character then LP.CharacterAdded:Wait() end
		task.wait(0.25)
		local sT = HC.SelectedTheme or "Orion"
		local pr = ThemePresets[sT] or ThemePresets.Orion
		appT(pr[1], pr[2], pr[3], sT)
		for _, iF in pairs(TE.IC) do if type(iF) == "function" then pcall(iF) end end
		appT(pr[1], pr[2], pr[3], sT)
		uLig()
	end)
end)

if not okRoot then
	warn("[VortexHub Erro]: " .. tostring(errRoot))
end
