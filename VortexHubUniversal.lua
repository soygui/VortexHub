local CG,P,L,W,TS,UIS,RS,VU,PPS,HS=game:GetService("CoreGui"),game:GetService("Players"),game:GetService("Lighting"),game:GetService("Workspace"),game:GetService("TweenService"),game:GetService("UserInputService"),game:GetService("RunService"),game:GetService("VirtualUser"),game:GetService("ProximityPromptService"),game:GetService("HttpService")
local LP=P.LocalPlayer
local TP=(gethui and gethui())or CG
if TP:FindFirstChild("VortexGraphicsHub")then pcall(function()TP.VortexGraphicsHub:Destroy()end)end

local SFName="VortexHub_Config.json"
local HC={
	Shaders=false,FpsBoost=false,WallBlur=true,Fog=false,MotionBlur=false,Fullbright=false,
	PlayerLight=false,AutoTime=false,RandomRain=false,ESPPlayer=false,ESPNPC=false,
	DangerESP=false,TeleportTool=false,InstantInteract=false,PlayerMods=false,NoCooldown=false,
	InfJump=false,Noclip=false,WalkSpeed=16,JumpPower=50,FOV=70,AntiFling=false,AntiVoid=false,
	AntiAfk=false,AutoRejoin=false,Notifications=true,SelectedTheme="Orion",Whitelist=true,
	AntiLag=false,ESPMaxDistance=1000,Aimbot=false,SilentAim=false,
	AimPart="Cabeça",SafeSpeedMode=true,AntiResetStats=true,
	AntiRubberband=true,AntiCheatAlert=true,MenuProtection=false
}

local function saveC()
	pcall(function()
		if type(writefile)=="function"and HS then
			writefile(SFName,HS:JSONEncode(HC))
		end
	end)
end

local function loadC()
	if type(readfile)=="function"and type(isfile)=="function"and pcall(function()return isfile(SFName)end)then
		local s,d=pcall(function()return HS:JSONDecode(readfile(SFName))end)
		if s and type(d)=="table"then
			for k,v in pairs(d)do
				if HC[k]~=nil and type(v)==type(HC[k])then
					HC[k]=v
				end
			end
		end
	end
end
loadC()

-- Estado centralizado numa tabela para poupar registos locais do Luau (< 200)
local st={
	shOn=HC.Shaders,fpsOn=HC.FpsBoost,wbOn=HC.WallBlur,fgOn=HC.Fog,mbOn=HC.MotionBlur,
	fbOn=HC.Fullbright,plOn=HC.PlayerLight,atOn=HC.AutoTime,rrOn=HC.RandomRain,
	epOn=HC.ESPPlayer,enOn=HC.ESPNPC,dEspOn=HC.DangerESP,ttOn=HC.TeleportTool,
	iiOn=HC.InstantInteract,pmOn=HC.PlayerMods,ncOn=HC.NoCooldown,ijOn=HC.InfJump,
	nclOn=HC.Noclip,pSpd=HC.WalkSpeed,pJmp=HC.JumpPower,pFov=HC.FOV,afOn=HC.AntiFling,
	avOn=HC.AntiVoid,aaOn=HC.AntiAfk,arOn=HC.AutoRejoin,jelOn=HC.Notifications,
	wlOn=HC.Whitelist,antiLagOn=HC.AntiLag,espMaxDistance=HC.ESPMaxDistance,
	aimbotOn=HC.Aimbot,silentAimOn=HC.SilentAim,
	selectedAimPart=HC.AimPart,safeSpdOn=HC.SafeSpeedMode,
	antiResetOn=HC.AntiResetStats,antiRbOn=HC.AntiRubberband,acAlertOn=HC.AntiCheatAlert,
	menuProtOn=HC.MenuProtection,pDead=false,isFlinging=false
}

local cn={}
local ECol={PName="#00FFFF",PHP="#32FF32",PDist="#FFAA00",NName="#FF4444",NHP="#32FF32",NDist="#FFAA00"}
local tNPC,tPly,tDNPC={},{},{}
local OL={GS=L.GlobalShadows,B=L.Brightness,EDS=L.EnvironmentDiffuseScale,ESS=L.EnvironmentSpecularScale,FS=L.FogStart,FE=L.FogEnd,FC=L.FogColor,CT=L.ClockTime,A=L.Ambient,OA=L.OutdoorAmbient,T=L.Technology,SS=L.ShadowSoftness}

local tiFast=TweenInfo.new(0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local tiNotifIn=TweenInfo.new(0.38,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
local tiNotifOut=TweenInfo.new(0.32,Enum.EasingStyle.Quint,Enum.EasingDirection.In)

local function clrCE()
	for _,v in pairs(L:GetChildren())do
		if v and v.Name and v.Name:match("Vortex")and v.Name~="VortexMotionBlur"and v.Name~="VortexWallBlur"and v.Name~="VortexDeathFade"then
			pcall(function()v:Destroy()end)
		end
	end
end

local dF=L:FindFirstChild("VortexDeathFade")
if not dF then dF=Instance.new("ColorCorrectionEffect",L)dF.Name="VortexDeathFade"dF.Brightness=0 dF.Contrast=0 end

local fCache={}
local function isFriend(plr)
	if not st.wlOn then return false end
	if not plr or not LP or plr==LP or not plr.UserId then return false end
	if fCache[plr.UserId]~=nil then return fCache[plr.UserId]end
	local suc,res=pcall(function()return LP:IsFriendsWith(plr.UserId)end)
	if suc then fCache[plr.UserId]=res return res end
	return false
end

local function stDE(c)
	if not c then return end
	local h=c:FindFirstChildOfClass("Humanoid")or c:WaitForChild("Humanoid",5)
	if not h then return end
	h.Died:Connect(function()
		st.pDead=true
		local wb=L:FindFirstChild("VortexWallBlur")
		if not wb then wb=Instance.new("BlurEffect",L)wb.Name="VortexWallBlur"end
		local ti=TweenInfo.new(2.5,Enum.EasingStyle.Sine,Enum.EasingDirection.Out)
		pcall(function()TS:Create(wb,ti,{Size=45}):Play()end)
		pcall(function()TS:Create(dF,ti,{Brightness=-1,Contrast=-0.5}):Play()end)
	end)
end

local tT=nil
local function rTT()
	if tT then pcall(function()tT:Destroy()end)tT=nil end
	if LP and LP:FindFirstChild("Backpack")then local b=LP.Backpack:FindFirstChild("TeleportTool")if b then pcall(function()b:Destroy()end)end end
	if LP and LP.Character then local c=LP.Character:FindFirstChild("TeleportTool")if c then pcall(function()c:Destroy()end)end end
end

local sNotif

local function gTT()
	rTT()
	if not st.ttOn or not LP then return end
	local T=Instance.new("Tool")
	T.Name,T.RequiresHandle,T.CanBeDropped="TeleportTool",false,false
	T.Activated:Connect(function()
		local m=pcall(function()return LP:GetMouse()end)and LP:GetMouse()or nil
		local hrp=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if m and m.Hit and hrp then
			hrp.CFrame=CFrame.new(m.Hit.Position+Vector3.new(0,3,0))
			if sNotif then sNotif("✨","Teleporte realizado!","Success")end
		end
	end)
	local bp=LP:FindFirstChild("Backpack")or LP:WaitForChild("Backpack",3)
	if bp then T.Parent=bp tT=T end
end

LP.CharacterAdded:Connect(function(c)
	st.pDead=false
	if dF then pcall(function()TS:Create(dF,TweenInfo.new(0.2,Enum.EasingStyle.Sine),{Brightness=0,Contrast=0}):Play()end)end
	local wb=L:FindFirstChild("VortexWallBlur")if wb then pcall(function()TS:Create(wb,TweenInfo.new(0.2,Enum.EasingStyle.Sine),{Size=0}):Play()end)end
	stDE(c)
	if st.ttOn then task.spawn(function()task.wait(0.5)if st.ttOn then gTT()end end)end
end)
if LP.Character then stDE(LP.Character)end

local function gPB(cam,c)
	if not st.wbOn or not cam or not c then return 0 end
	local mB,mD,cD=12,45,45
	local rP=RaycastParams.new()
	rP.FilterType=Enum.RaycastFilterType.Exclude
	rP.FilterDescendantsInstances={c,cam}
	local ang={CFrame.Angles(0,0,0),CFrame.Angles(0,math.rad(25),0),CFrame.Angles(0,math.rad(-25),0),CFrame.Angles(math.rad(15),0,0),CFrame.Angles(math.rad(-15),0,0)}
	for _,a in ipairs(ang)do
		local dir=(cam.CFrame*a).LookVector
		local h=W:Raycast(cam.CFrame.Position,dir*mD,rP)
		if h and h.Instance and h.Instance.Transparency<0.8 and h.Instance.CanCollide and h.Distance<cD then cD=h.Distance end
	end
	local vS=cam.ViewportSize
	local function ckD(hrp,obj)
		if not hrp or not obj then return end
		local d=(hrp.Position-cam.CFrame.Position).Magnitude
		if d<mD then
			local sP,oS=cam:WorldToViewportPoint(hrp.Position)
			if oS and sP.X>=0 and sP.X<=vS.X and sP.Y>=0 and sP.Y<=vS.Y then
				local ry=W:Raycast(cam.CFrame.Position,(hrp.Position-cam.CFrame.Position),rP)
				if not ry or (ry.Instance and ry.Instance:IsDescendantOf(obj))then if d<cD then cD=d end end
			end
		end
	end
	for _,p in ipairs(P:GetPlayers())do if p~=LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")then ckD(p.Character.HumanoidRootPart,p.Character)end end
	for _,o in ipairs(W:GetChildren())do if o:IsA("Model")and o~=c and o:FindFirstChildOfClass("Humanoid")then local tH=o:FindFirstChild("HumanoidRootPart")or o.PrimaryPart if tH then ckD(tH,o)end end end
	if cD<mD then return(1-(cD/mD))*mB end
	return 0
end

local function cInd(hrp,rP)
	if not hrp then return false end
	local hs=0
	local off={Vector3.new(0,0,0),Vector3.new(8,0,0),Vector3.new(-8,0,0),Vector3.new(0,0,8),Vector3.new(0,0,-8)}
	for _,o in ipairs(off)do
		local h=W:Raycast(hrp.Position+o,Vector3.new(0,120,0),rP)
		if h and h.Instance and h.Instance.CanCollide and h.Instance.Transparency<0.5 then hs=hs+1 end
	end
	return hs>=3
end

local CNPCs={}
local function cNPC(o)if o and o:IsA("Model")and o:FindFirstChild("Humanoid")and o:FindFirstChild("HumanoidRootPart")and not P:GetPlayerFromCharacter(o)then CNPCs[o]=true end end
for _,o in ipairs(W:GetDescendants())do cNPC(o)end
W.DescendantAdded:Connect(function(o)task.delay(0.25,function()if o and o.Parent then if o:IsA("Model")then cNPC(o)end if o.Parent and o.Parent:IsA("Model")then cNPC(o.Parent)end end end)end)
W.DescendantRemoving:Connect(function(o)if o and CNPCs[o]then CNPCs[o]=nil end end)

-- Sistema de temas sincronizado com todos os elementos e botões
local CTh={MBG=Color3.fromRGB(36,36,37),TB=Color3.fromRGB(30,30,30),A=Color3.fromRGB(52,152,219)}
local TE={Bgs={},TBs={},Accs={},Tgls={},Txs={},Btns={},IC={}}
local syncAimPartVisuals

local function appT(m,t,a,tn)
	CTh.MBG,CTh.TB,CTh.A=m or CTh.MBG,t or CTh.TB,a or CTh.A
	if tn then HC.SelectedTheme=tn saveC()end
	for _,f in pairs(TE.Bgs)do
		if f and f.Parent then
			pcall(function()f.BackgroundColor3=CTh.MBG end)
		end
	end
	for _,f in pairs(TE.TBs)do
		if f and f.Parent then
			pcall(function()f.BackgroundColor3=CTh.TB end)
		end
	end
	for _,o in pairs(TE.Accs)do
		if o and o.Parent then
			pcall(function()
				if o:IsA("UIStroke")then o.Color=CTh.A
				elseif o:IsA("GuiObject")then o.BackgroundColor3=CTh.A end
			end)
		end
	end
	for _,tx in pairs(TE.Txs)do
		if tx and tx.Parent then
			pcall(function()tx.TextColor3=CTh.A end)
		end
	end
	for _,btn in pairs(TE.Btns)do
		if btn and btn.Parent then
			pcall(function()
				if btn:IsA("TextButton")then btn.TextColor3=CTh.A end
			end)
		end
	end
	for _,item in pairs(TE.Tgls)do
		if item and type(item)=="table"then
			local bg,stroke,sF=item.Bg,item.Stroke,item.GetState
			local active=sF and sF()or false
			if bg and bg.Parent then
				pcall(function()TS:Create(bg,tiFast,{BackgroundColor3=active and CTh.A or Color3.fromRGB(68,68,76)}):Play()end)
			end
			if stroke and stroke.Parent then
				pcall(function()TS:Create(stroke,tiFast,{
					Color=active and CTh.A or Color3.fromRGB(64,64,74),
					Transparency=active and 0.35 or 0.55
				}):Play()end)
			end
		end
	end
	if syncAimPartVisuals then pcall(syncAimPartVisuals)end
end

local SG=Instance.new("ScreenGui",TP)
SG.Name="VortexGraphicsHub"
SG.ResetOnSpawn=false
SG.IgnoreGuiInset=true
pcall(function()SG.ScreenInsets=Enum.ScreenInsets.None end)
local ANotif={}

-- UI de notificações ultra estilizada com acento, badge de ícone, gradiente e barra de progresso
sNotif=function(tl,tx,nt)
	if not SG or not SG.Parent then return end
	if not st.jelOn and(nt=="Info"or tl=="🟢"or tl=="🔴")then return end
	tl,tx=tostring(tl or""),tostring(tx or"")
	if tl=="Alvo"then
		for i=#ANotif,1,-1 do
			local v=ANotif[i]
			if v and v:FindFirstChild("NTitle")and v.NTitle.Text=="Alvo"then pcall(function()v:Destroy()end)table.remove(ANotif,i)end
		end
		for i,v in ipairs(ANotif)do if v and v.Parent then pcall(function()TS:Create(v,TweenInfo.new(0.28,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-326,1,-92-((i-1)*78))}):Play()end)end end
	end
	local cls={Error=Color3.fromRGB(255,75,95),Info=CTh.A,Success=Color3.fromRGB(50,245,140)}
	local cc=cls[nt]or cls.Info
	local icn=nt=="Error"and"⚠️"or(nt=="Success"and"⚡"or"✨")
	local tagTxt=nt=="Error"and"ALERTA"or(nt=="Success"and"ATIVO"or"INFO")

	local NF=Instance.new("Frame",SG)
	NF.Size,NF.Position,NF.BackgroundColor3,NF.BorderSizePixel,NF.ClipsDescendants=UDim2.new(0,308,0,68),UDim2.new(1,24,1,-92-(#ANotif*78)),Color3.fromRGB(22,22,28),0,true
	Instance.new("UICorner",NF).CornerRadius=UDim.new(0,10)

	local grad=Instance.new("UIGradient",NF)
	grad.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,Color3.fromRGB(34,34,44)),
		ColorSequenceKeypoint.new(1,Color3.fromRGB(20,20,26))
	})
	grad.Rotation=135

	local sk=Instance.new("UIStroke",NF)
	sk.Color,sk.Thickness,sk.Transparency=cc,1.4,0.18

	local Sd=Instance.new("Frame",NF)
	Sd.Size,Sd.BackgroundColor3,Sd.BorderSizePixel=UDim2.new(0,5,1,0),cc,0
	Instance.new("UICorner",Sd).CornerRadius=UDim.new(0,10)

	local Badge=Instance.new("Frame",NF)
	Badge.Size,Badge.Position,Badge.BackgroundColor3,Badge.BorderSizePixel=UDim2.new(0,42,0,42),UDim2.new(0,13,0.5,-21),Color3.fromRGB(32,32,42),0
	Instance.new("UICorner",Badge).CornerRadius=UDim.new(0,10)
	local bSk=Instance.new("UIStroke",Badge)bSk.Color,bSk.Thickness,bSk.Transparency=cc,1,0.35

	local Ic=Instance.new("TextLabel",Badge)
	Ic.Size,Ic.BackgroundTransparency,Ic.Text,Ic.TextColor3,Ic.Font,Ic.TextSize=UDim2.new(1,0,1,0),1,icn,cc,Enum.Font.GothamBlack,20

	local Txt=Instance.new("TextLabel",NF)
	Txt.Name="NTitle"
	Txt.Size,Txt.Position,Txt.BackgroundTransparency,Txt.Text,Txt.TextColor3,Txt.Font,Txt.TextSize,Txt.TextXAlignment=UDim2.new(1,-125,0,18),UDim2.new(0,63,0,8),1,tl,Color3.fromRGB(255,255,255),Enum.Font.GothamBlack,13,Enum.TextXAlignment.Left
	Txt.TextTruncate=Enum.TextTruncate.AtEnd

	local Pill=Instance.new("Frame",NF)
	Pill.Size,Pill.Position,Pill.BackgroundColor3,Pill.BorderSizePixel=UDim2.new(0,54,0,16),UDim2.new(1,-64,0,10),Color3.fromRGB(35,35,46),0
	Instance.new("UICorner",Pill).CornerRadius=UDim.new(1,0)
	local pSk=Instance.new("UIStroke",Pill)pSk.Color,pSk.Thickness,pSk.Transparency=cc,1,0.4
	local PillLbl=Instance.new("TextLabel",Pill)
	PillLbl.Size,PillLbl.BackgroundTransparency,PillLbl.Text,PillLbl.TextColor3,PillLbl.Font,PillLbl.TextSize=UDim2.new(1,0,1,0),1,tagTxt,cc,Enum.Font.GothamBlack,9

	local Dsc=Instance.new("TextLabel",NF)
	Dsc.Size,Dsc.Position,Dsc.BackgroundTransparency,Dsc.Text,Dsc.TextColor3,Dsc.Font,Dsc.TextSize,Dsc.TextWrapped,Dsc.TextXAlignment=UDim2.new(1,-74,0,28),UDim2.new(0,63,0,28),1,tx,Color3.fromRGB(215,218,230),Enum.Font.GothamMedium,11,true,Enum.TextXAlignment.Left
	Dsc.RichText=true

	local PBg=Instance.new("Frame",NF)
	PBg.Size,PBg.Position,PBg.BackgroundColor3,PBg.BorderSizePixel=UDim2.new(1,0,0,3),UDim2.new(0,0,1,-3),Color3.fromRGB(32,32,40),0
	Instance.new("UICorner",PBg).CornerRadius=UDim.new(0,6)

	local PBar=Instance.new("Frame",PBg)
	PBar.Size,PBar.BackgroundColor3,PBar.BorderSizePixel=UDim2.new(1,0,1,0),cc,0
	Instance.new("UICorner",PBar).CornerRadius=UDim.new(0,6)

	table.insert(ANotif,NF)
	pcall(function()TS:Create(NF,tiNotifIn,{Position=UDim2.new(1,-326,1,-92-(#ANotif-1)*78)}):Play()end)
	pcall(function()TS:Create(PBar,TweenInfo.new(4,Enum.EasingStyle.Linear),{Size=UDim2.new(0,0,1,0)}):Play()end)

	task.delay(4,function()
		if NF and NF.Parent then
			local oT=TS:Create(NF,tiNotifOut,{Position=UDim2.new(1,24,1,NF.Position.Y.Offset)})
			oT:Play()
			oT.Completed:Connect(function()
				pcall(function()NF:Destroy()end)
				for i,v in ipairs(ANotif)do if v==NF then table.remove(ANotif,i)break end end
				for i,v in ipairs(ANotif)do if v and v.Parent then pcall(function()TS:Create(v,TweenInfo.new(0.28,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-326,1,-92-((i-1)*78))}):Play()end)end end
			end)
		end
	end)
end

-- Posição centralizada equilibrada (sem ficar jogado muito para cima)
local MF=Instance.new("Frame",SG)MF.Size,MF.Position,MF.BackgroundColor3,MF.Active,MF.Draggable=UDim2.new(0,490,0,530),UDim2.new(0.5,-245,0.5,-235),CTh.MBG,true,true
Instance.new("UICorner",MF).CornerRadius=UDim.new(0,10)
local mfSk=Instance.new("UIStroke",MF)mfSk.Color,mfSk.Thickness,mfSk.Transparency=CTh.A,1.2,0.45 table.insert(TE.Accs,mfSk)
table.insert(TE.Bgs,MF)

-- Botão OPEN na posição exata da imagem, com arraste suave que não abre o menu por acidente
local OBtn=Instance.new("TextButton",SG)
OBtn.Name="VortexOpenButton"
OBtn.Size,OBtn.Position,OBtn.BackgroundColor3,OBtn.Text,OBtn.TextColor3,OBtn.Font,OBtn.TextSize,OBtn.Visible,OBtn.Active,OBtn.Draggable=UDim2.new(0,52,0,52),UDim2.new(0,14,0,118),Color3.fromRGB(36,36,37),"⚡\nOPEN",Color3.fromRGB(255,255,255),Enum.Font.GothamBlack,12,false,true,false
Instance.new("UICorner",OBtn).CornerRadius=UDim.new(0,12)
local oBtnSk=Instance.new("UIStroke",OBtn)oBtnSk.Color,oBtnSk.Thickness,oBtnSk.Transparency=CTh.A,1.5,0.25 table.insert(TE.Accs,oBtnSk)
table.insert(TE.Bgs,OBtn)

do
	local draggingBtn=false
	local movedEnough=false
	local dragStartPos=Vector2.zero
	local btnStartPos=OBtn.Position
	local activeInput=nil

	local function clampOpenButtonPos(targetX,targetY)
		local cam=W.CurrentCamera
		local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
		local bw,bh=OBtn.AbsoluteSize.X,OBtn.AbsoluteSize.Y
		if bw<=0 then bw=52 end
		if bh<=0 then bh=52 end
		local maxX=math.max(4,vp.X-bw-4)
		local maxY=math.max(4,vp.Y-bh-4)
		return UDim2.new(0,math.clamp(math.floor(targetX),4,maxX),0,math.clamp(math.floor(targetY),4,maxY))
	end

	OBtn.InputBegan:Connect(function(ip)
		if not ip or(ip.UserInputType~=Enum.UserInputType.MouseButton1 and ip.UserInputType~=Enum.UserInputType.Touch)then return end
		if activeInput then return end
		activeInput=ip
		draggingBtn=true
		movedEnough=false
		dragStartPos=Vector2.new(ip.Position.X,ip.Position.Y)
		btnStartPos=OBtn.Position
	end)

	UIS.InputChanged:Connect(function(ip)
		if not draggingBtn or ip~=activeInput then return end
		if ip.UserInputType~=Enum.UserInputType.MouseMovement and ip.UserInputType~=Enum.UserInputType.Touch then return end
		local curPos=Vector2.new(ip.Position.X,ip.Position.Y)
		local delta=curPos-dragStartPos
		if delta.Magnitude>6 then
			movedEnough=true
		end
		if movedEnough then
			local newX=btnStartPos.X.Offset+delta.X
			local newY=btnStartPos.Y.Offset+delta.Y
			OBtn.Position=clampOpenButtonPos(newX,newY)
		end
	end)

	local function finishOpenButtonInput(ip)
		if not draggingBtn or ip~=activeInput then return end
		local wasDrag=movedEnough
		draggingBtn=false
		movedEnough=false
		activeInput=nil
		if not wasDrag then
			pcall(function()
				if MF then MF.Visible=true end
				if OBtn then OBtn.Visible=false end
			end)
		end
	end

	OBtn.InputEnded:Connect(finishOpenButtonInput)
	UIS.InputEnded:Connect(function(ip)
		if ip==activeInput then
			finishOpenButtonInput(ip)
		end
	end)
end

local TB=Instance.new("Frame",MF)TB.Size,TB.BackgroundColor3=UDim2.new(1,0,0,40),CTh.TB
Instance.new("UICorner",TB).CornerRadius=UDim.new(0,10)table.insert(TE.TBs,TB)

local PIco=Instance.new("ImageLabel",TB)PIco.Size,PIco.Position,PIco.BackgroundColor3,PIco.BorderSizePixel,PIco.ClipsDescendants=UDim2.new(0,26,0,26),UDim2.new(0,10,0.5,-13),Color3.fromRGB(50,50,50),0,true
Instance.new("UICorner",PIco).CornerRadius=UDim.new(1,0)
local pIcoSk=Instance.new("UIStroke",PIco)pIcoSk.Color,pIcoSk.Thickness=CTh.A,1.2 table.insert(TE.Accs,pIcoSk)
task.spawn(function()if LP and LP.UserId then pcall(function()PIco.Image=P:GetUserThumbnailAsync(LP.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)end)end end)

local Ttl=Instance.new("TextLabel",TB)Ttl.Size,Ttl.Position,Ttl.Text,Ttl.TextColor3,Ttl.Font,Ttl.TextSize,Ttl.BackgroundTransparency,Ttl.TextXAlignment=UDim2.new(1,-80,1,0),UDim2.new(0,45,0,0),"⚡ Vortex Hub V18 - Supreme",Color3.fromRGB(255,255,255),Enum.Font.GothamBlack,14,1,Enum.TextXAlignment.Left

local CBn=Instance.new("TextButton",TB)CBn.Size,CBn.Position,CBn.BackgroundTransparency,CBn.Text,CBn.TextColor3,CBn.Font,CBn.TextSize=UDim2.new(0,40,0,40),UDim2.new(1,-40,0,0),1,"X",Color3.fromRGB(220,220,225),Enum.Font.GothamBlack,16
do
	local closingBusy=false
	CBn.MouseButton1Click:Connect(function()
		if closingBusy then return end
		closingBusy=true
		pcall(function()
			if MF then MF.Visible=false end
			if OBtn then OBtn.Visible=true end
			saveC()
		end)
		closingBusy=false
	end)
end

local TC=Instance.new("Frame",MF)TC.Size,TC.Position,TC.BackgroundTransparency=UDim2.new(1,-8,0,30),UDim2.new(0,4,0,40),1

local function cTB(n,px,w)
	local B=Instance.new("TextButton",TC)
	B.Size,B.Position,B.BackgroundColor3,B.Text,B.TextColor3,B.Font,B.TextSize=UDim2.new(w or 0.125,0,1,0),UDim2.new(px,0,0,0),Color3.fromRGB(30,30,30),tostring(n or"Aba"),Color3.fromRGB(160,160,170),Enum.Font.GothamBold,9
	B.TextTruncate=Enum.TextTruncate.AtEnd
	Instance.new("UICorner",B).CornerRadius=UDim.new(0,5)
	return B
end

local tMB=cTB("🔧 Princ.",0.000,0.115)
local tEB=cTB("👁️ ESPS",0.117,0.105)
local tPB=cTB("👤 Player",0.224,0.115)
local tPrB=cTB("🛡️ Prot.",0.341,0.105)
local tHB=cTB("📜 Hist.",0.448,0.105)
local tThB=cTB("🎨 Temas",0.555,0.115)
local tVB=cTB("👀 Viewer",0.672,0.115)
local tDCB=cTB("⚔️ COMBAT & AIMBOT",0.789,0.211)
tMB.BackgroundColor3=Color3.fromRGB(48,48,54)tMB.TextColor3=Color3.fromRGB(255,255,255)

local function cScr()
	local S=Instance.new("ScrollingFrame",MF)
	S.Size,S.Position,S.BackgroundTransparency,S.ScrollBarThickness,S.Visible=UDim2.new(1,-20,1,-80),UDim2.new(0,10,0,75),1,4,false
	S.AutomaticCanvasSize=Enum.AutomaticSize.Y
	S.CanvasSize=UDim2.new(0,0,0,0)
	S.ElasticBehavior=Enum.ElasticBehavior.WhenScrollable
	S.ScrollingDirection=Enum.ScrollingDirection.Y
	local lay=Instance.new("UIListLayout",S)
	lay.Padding,lay.HorizontalAlignment,lay.SortOrder=UDim.new(0,10),Enum.HorizontalAlignment.Center,Enum.SortOrder.LayoutOrder
	local pad=Instance.new("UIPadding",S)
	pad.PaddingTop,pad.PaddingBottom=UDim.new(0,4),UDim.new(0,36)
	lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if S and S.Parent and lay then
			S.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+48)
		end
	end)
	return S
end

local sM,sE,sP,sPr,sH,sTh,sV,sDC=cScr(),cScr(),cScr(),cScr(),cScr(),cScr(),cScr(),cScr()
sM.Visible=true

local function sTab(aB,aS)
	local t={{tMB,sM},{tEB,sE},{tPB,sP},{tPrB,sPr},{tHB,sH},{tThB,sTh},{tVB,sV},{tDCB,sDC}}
	for _,d in pairs(t)do
		local b,s=d[1],d[2]
		if b and s and b.Parent and s.Parent then
			local isActive=(b==aB and s==aS)
			b.BackgroundColor3=isActive and Color3.fromRGB(48,48,54)or Color3.fromRGB(30,30,30)
			b.TextColor3=isActive and Color3.fromRGB(255,255,255)or Color3.fromRGB(160,160,170)
			s.Visible=isActive
		end
	end
end

local function bindTabBtn(btn,targetScr)
	if not btn or not targetScr then return end
	local tabBusy=false
	btn.MouseButton1Click:Connect(function()
		if tabBusy then return end
		tabBusy=true
		pcall(function()sTab(btn,targetScr)end)
		tabBusy=false
	end)
end

bindTabBtn(tMB,sM)
bindTabBtn(tEB,sE)
bindTabBtn(tPB,sP)
bindTabBtn(tPrB,sPr)
bindTabBtn(tHB,sH)
bindTabBtn(tThB,sTh)
bindTabBtn(tVB,sV)
bindTabBtn(tDCB,sDC)

local function cST(n,p)
	if not p then return end
	local T=Instance.new("TextLabel",p)
	T.Size,T.BackgroundTransparency,T.Text,T.TextColor3,T.Font,T.TextSize,T.TextXAlignment=UDim2.new(1,0,0,25),1,tostring(n or""),CTh.A,Enum.Font.GothamBlack,13,Enum.TextXAlignment.Left
	table.insert(TE.Txs,T)
end

local function cTog(n,p,iS,cb,ck)
	if not p then return function()end end
	local F=Instance.new("Frame",p)F.Size,F.BackgroundColor3=UDim2.new(1,0,0,42),Color3.fromRGB(42,42,48)
	Instance.new("UICorner",F).CornerRadius=UDim.new(0,8)
	local fSk=Instance.new("UIStroke",F)fSk.Color,fSk.Thickness,fSk.Transparency=iS and CTh.A or Color3.fromRGB(64,64,74),1,iS and 0.35 or 0.55
	local lbl=Instance.new("TextLabel",F)lbl.Size,lbl.Position,lbl.Text,lbl.TextColor3,lbl.Font,lbl.TextSize,lbl.BackgroundTransparency,lbl.TextXAlignment=UDim2.new(0.72,0,1,0),UDim2.new(0.04,0,0,0),tostring(n or""),Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left lbl.RichText=true
	local SB=Instance.new("Frame",F)SB.Size,SB.Position,SB.BackgroundColor3=UDim2.new(0,42,0,22),UDim2.new(1,-56,0.5,-11),iS and CTh.A or Color3.fromRGB(68,68,76)
	Instance.new("UICorner",SB).CornerRadius=UDim.new(1,0)
	local SK=Instance.new("Frame",SB)SK.Size,SK.Position,SK.BackgroundColor3=UDim2.new(0,18,0,18),iS and UDim2.new(1,-20,0.5,-9)or UDim2.new(0,2,0.5,-9),Color3.fromRGB(255,255,255)
	Instance.new("UICorner",SK).CornerRadius=UDim.new(1,0)
	local flag=(iS==true)
	table.insert(TE.Tgls,{Bg=SB,Stroke=fSk,GetState=function()return flag end})

	local function applyVisual(ns,skipSave)
		flag=(ns==true)
		if SB and SB.Parent then pcall(function()TS:Create(SB,tiFast,{BackgroundColor3=flag and CTh.A or Color3.fromRGB(68,68,76)}):Play()end)end
		if SK and SK.Parent then pcall(function()TS:Create(SK,tiFast,{Position=flag and UDim2.new(1,-20,0.5,-9)or UDim2.new(0,2,0.5,-9)}):Play()end)end
		if fSk and fSk.Parent then
			pcall(function()TS:Create(fSk,tiFast,{
				Color=flag and CTh.A or Color3.fromRGB(64,64,74),
				Transparency=flag and 0.35 or 0.55
			}):Play()end)
		end
		if ck and not skipSave then
			HC[ck]=flag
			saveC()
		end
	end

	local B=Instance.new("TextButton",F)B.Size,B.BackgroundTransparency,B.Text=UDim2.new(1,0,1,0),1,""
	local toggleBusy=false
	B.MouseButton1Click:Connect(function()
		if toggleBusy then return end
		toggleBusy=true
		local nextState=not flag
		applyVisual(nextState,false)
		if type(cb)=="function"then
			local ok,allowState=pcall(cb,nextState)
			if not ok then
				applyVisual(not nextState,false)
			elseif type(allowState)=="boolean"and allowState~=flag then
				applyVisual(allowState,false)
			end
		end
		toggleBusy=false
	end)

	if ck then
		TE.IC[ck]=function()
			applyVisual(flag,true)
			if flag and type(cb)=="function"then
				pcall(cb,true)
			end
		end
	end
	return function(ns)applyVisual(ns,false)end
end

-- Histórico e perfil isolado
do
	local AJT={}
	local function sJET(p,et)
		if not st.jelOn or not p or not SG or not SG.Parent then return end
		local isJ=(et=="JOIN")
		local aC=isJ and Color3.fromRGB(0,255,150)or Color3.fromRGB(255,70,90)
		local Tst=Instance.new("Frame",SG)
		Tst.Size,Tst.BackgroundColor3,Tst.BorderSizePixel,Tst.BackgroundTransparency,Tst.ClipsDescendants=UDim2.new(0,284,0,62),Color3.fromRGB(20,20,26),0,0.04,true
		Instance.new("UICorner",Tst).CornerRadius=UDim.new(0,10)
		local Sk=Instance.new("UIStroke",Tst)Sk.Color,Sk.Thickness,Sk.Transparency=aC,1.4,0.2
		local AB=Instance.new("Frame",Tst)AB.Size,AB.BackgroundColor3,AB.BorderSizePixel=UDim2.new(0,4,1,0),aC,0
		Instance.new("UICorner",AB).CornerRadius=UDim.new(0,10)
		local Im=Instance.new("ImageLabel",Tst)Im.Size,Im.Position,Im.BackgroundColor3,Im.BackgroundTransparency,Im.BorderSizePixel=UDim2.new(0,42,0,42),UDim2.new(0,12,0.5,-21),Color3.fromRGB(30,30,38),0.2,0
		Instance.new("UICorner",Im).CornerRadius=UDim.new(1,0)
		Instance.new("UIStroke",Im).Color=aC
		if p.UserId then task.spawn(function()pcall(function()local c=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if c and Im.Parent then Im.Image=c end end)end)end
		local TL=Instance.new("TextLabel",Tst)TL.Size,TL.Position,TL.BackgroundTransparency,TL.Text,TL.TextColor3,TL.Font,TL.TextSize,TL.TextXAlignment=UDim2.new(1,-65,0,20),UDim2.new(0,62,0,10),1,isJ and"🟢 ENTRADA"or"🔴 SAÍDA",aC,Enum.Font.GothamBlack,11,Enum.TextXAlignment.Left
		local ML=Instance.new("TextLabel",Tst)ML.Size,ML.Position,ML.BackgroundTransparency,ML.Text,ML.TextColor3,ML.Font,ML.TextSize,ML.TextTruncate,ML.TextXAlignment=UDim2.new(1,-68,0,20),UDim2.new(0,62,0,28),1,tostring(p.DisplayName or"Jogador").." (@"..tostring(p.Name or"unknown")..")",Color3.fromRGB(245,245,255),Enum.Font.GothamBold,12,Enum.TextTruncate.AtEnd,Enum.TextXAlignment.Left
		table.insert(AJT,Tst)
		local tY=-92-(#AJT-1)*70
		Tst.Position=UDim2.new(1,24,1,tY)
		pcall(function()TS:Create(Tst,tiNotifIn,{Position=UDim2.new(1,-298,1,tY)}):Play()end)
		task.delay(4,function()
			if Tst and Tst.Parent then
				local oT=TS:Create(Tst,tiNotifOut,{Position=UDim2.new(1,24,1,Tst.Position.Y.Offset),BackgroundTransparency=1})
				oT:Play()
				oT.Completed:Connect(function()
					pcall(function()Tst:Destroy()end)
					for i,v in ipairs(AJT)do if v==Tst then table.remove(AJT,i)break end end
					for i,v in ipairs(AJT)do if v and v.Parent then pcall(function()TS:Create(v,TweenInfo.new(0.28,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-298,1,-92-((i-1)*70))}):Play()end)end end
				end)
			end
		end)
	end

	local function openPlayerProfileModal(p)
		if not p or not SG or not SG.Parent then return end
		local ModalBg=Instance.new("Frame",SG)ModalBg.Size,ModalBg.Position,ModalBg.BackgroundColor3,ModalBg.BackgroundTransparency,ModalBg.ZIndex=UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),Color3.fromRGB(0,0,0),1,200
		local BlurEffect=Instance.new("BlurEffect",L)BlurEffect.Size,BlurEffect.Name=15,"VortexProfileBlur"
		local Card=Instance.new("Frame",ModalBg)Card.Size,Card.Position,Card.BackgroundColor3,Card.Active=UDim2.new(0,380,0,240),UDim2.new(0.5,-190,0.5,-120),Color3.fromRGB(22,22,28),true
		Instance.new("UICorner",Card).CornerRadius=UDim.new(0,14)
		local CardStroke=Instance.new("UIStroke",Card)CardStroke.Color,CardStroke.Thickness=CTh.A,1.5
		local TopHeader=Instance.new("Frame",Card)TopHeader.Size,TopHeader.BackgroundColor3,TopHeader.BorderSizePixel=UDim2.new(1,0,0,45),Color3.fromRGB(28,28,36),0
		Instance.new("UICorner",TopHeader).CornerRadius=UDim.new(0,14)
		local TitleModal=Instance.new("TextLabel",TopHeader)TitleModal.Size,TitleModal.Position,TitleModal.BackgroundTransparency,TitleModal.Text,TitleModal.TextColor3,TitleModal.Font,TitleModal.TextSize,TitleModal.TextXAlignment=UDim2.new(1,-50,1,0),UDim2.new(0,16,0,0),1,"⚡ Perfil do Jogador",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,15,Enum.TextXAlignment.Left
		local CloseBtn=Instance.new("TextButton",TopHeader)CloseBtn.Size,CloseBtn.Position,CloseBtn.BackgroundTransparency,CloseBtn.Text,CloseBtn.TextColor3,CloseBtn.Font,CloseBtn.TextSize=UDim2.new(0,35,0,35),UDim2.new(1,-40,0.5,-17.5),1,"✕",Color3.fromRGB(200,200,210),Enum.Font.GothamBold,16
		CloseBtn.MouseButton1Click:Connect(function()if BlurEffect then pcall(function()BlurEffect:Destroy()end)end pcall(function()ModalBg:Destroy()end)end)
		local AvatarBg=Instance.new("Frame",Card)AvatarBg.Size,AvatarBg.Position,AvatarBg.BackgroundColor3,AvatarBg.BorderSizePixel=UDim2.new(0,85,0,85),UDim2.new(0,18,0,60),Color3.fromRGB(30,30,38),0
		Instance.new("UICorner",AvatarBg).CornerRadius=UDim.new(1,0)
		local AvStk=Instance.new("UIStroke",AvatarBg)AvStk.Color,AvStk.Thickness=CTh.A,2
		local AvatarImg=Instance.new("ImageLabel",AvatarBg)AvatarImg.Size,AvatarImg.Position,AvatarImg.BackgroundTransparency=UDim2.new(1,-6,1,-6),UDim2.new(0,3,0,3),1
		Instance.new("UICorner",AvatarImg).CornerRadius=UDim.new(1,0)
		if p.UserId then task.spawn(function()pcall(function()local thumb=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)if thumb and AvatarImg.Parent then AvatarImg.Image=thumb end end)end)end
		local CreationLbl=Instance.new("TextLabel",Card)CreationLbl.Size,CreationLbl.Position,CreationLbl.BackgroundTransparency,CreationLbl.Text,CreationLbl.TextColor3,CreationLbl.Font,CreationLbl.TextSize=UDim2.new(0,105,0,50),UDim2.new(0,8,0,152),1,"📅 Criado em:\nCalculando...",Color3.fromRGB(150,150,165),Enum.Font.Gotham,10
		CreationLbl.TextWrapped,CreationLbl.TextXAlignment=true,Enum.TextXAlignment.Center
		task.spawn(function()pcall(function()local daysAgo=p.AccountAge or 0 local approxUnix=math.max(0,os.time()-(daysAgo*86400))if CreationLbl and CreationLbl.Parent then CreationLbl.Text="📅 Criado em:\n"..os.date("%d/%m/%Y",approxUnix).." ("..daysAgo.." dias)"end end)end)
		local NameLbl=Instance.new("TextLabel",Card)NameLbl.Size,NameLbl.Position,NameLbl.BackgroundTransparency,NameLbl.Text,NameLbl.TextColor3,NameLbl.Font,NameLbl.TextSize=UDim2.new(1,-130,0,24),UDim2.new(0,120,0,58),1,tostring(p.DisplayName or"Jogador"),Color3.fromRGB(255,255,255),Enum.Font.GothamBold,15
		NameLbl.TextXAlignment,NameLbl.TextTruncate=Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		local UserLbl=Instance.new("TextLabel",Card)UserLbl.Size,UserLbl.Position,UserLbl.BackgroundTransparency,UserLbl.Text,UserLbl.TextColor3,UserLbl.Font,UserLbl.TextSize=UDim2.new(1,-130,0,20),UDim2.new(0,120,0,82),1,"@"..tostring(p.Name or"unknown"),Color3.fromRGB(170,170,185),Enum.Font.Gotham,12
		UserLbl.TextXAlignment,NameLbl.TextTruncate=Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		local IdLbl=Instance.new("TextLabel",Card)IdLbl.Size,IdLbl.Position,IdLbl.BackgroundTransparency,IdLbl.Text,IdLbl.TextColor3,IdLbl.Font,IdLbl.TextSize=UDim2.new(1,-130,0,20),UDim2.new(0,120,0,105),1,"ID: "..tostring(p.UserId or 0),Color3.fromRGB(90,210,255),Enum.Font.GothamBold,12
		IdLbl.TextXAlignment=Enum.TextXAlignment.Left
		local CopyBtn=Instance.new("TextButton",Card)CopyBtn.Size,CopyBtn.Position,CopyBtn.BackgroundColor3,CopyBtn.Text,CopyBtn.TextColor3,CopyBtn.Font,CopyBtn.TextSize=UDim2.new(1,-36,0,38),UDim2.new(0,18,1,-48),CTh.A,"📋 Copiar ID do Jogador",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13
		Instance.new("UICorner",CopyBtn).CornerRadius=UDim.new(0,8)
		CopyBtn.MouseButton1Click:Connect(function()
			if typeof(setclipboard)=="function"then
				pcall(function()setclipboard(tostring(p.UserId or ""))end)
				if sNotif then sNotif("Copiado","ID copiado para a área de transferência!","Success")end
			else
				if sNotif then sNotif("Erro","Seu executor não suporta setclipboard.","Error")end
			end
		end)
	end

	cST("📜 HISTÓRICO DE ENTRADAS E SAÍDAS",sH)
	cTog("🔔 Notificações",sH,st.jelOn,function(v)st.jelOn=v end,"Notifications")
	local HistoryListFrame=Instance.new("ScrollingFrame",sH)HistoryListFrame.Size,HistoryListFrame.Position,HistoryListFrame.BackgroundTransparency,HistoryListFrame.ScrollBarThickness,HistoryListFrame.CanvasSize=UDim2.new(1,0,0,2500),UDim2.new(0,0,0,70),1,4,UDim2.new(0,0,0,0)
	local HistoryLayout=Instance.new("UIListLayout",HistoryListFrame)HistoryLayout.Padding,HistoryLayout.HorizontalAlignment,HistoryLayout.SortOrder=UDim.new(0,8),Enum.HorizontalAlignment.Center,Enum.SortOrder.LayoutOrder
	HistoryLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()if HistoryListFrame and HistoryListFrame.Parent and HistoryLayout then HistoryListFrame.CanvasSize=UDim2.new(0,0,0,HistoryLayout.AbsoluteContentSize.Y+15)end end)

	local trackedHistoryUsers={}
	local function aLH(p,et)
		if not p or not p.UserId then return end
		if et=="JOIN"and trackedHistoryUsers[p.UserId]then return end
		if et=="JOIN"then trackedHistoryUsers[p.UserId]=true end
		if et=="EXIT"then trackedHistoryUsers[p.UserId]=nil end
		local ts,isJ=os.date("%H:%M:%S"),et=="JOIN"
		local aC=isJ and Color3.fromRGB(0,230,120)or Color3.fromRGB(255,65,85)
		local bC=isJ and Color3.fromRGB(25,42,32)or Color3.fromRGB(42,22,26)
		sJET(p,et)
		local IF=Instance.new("TextButton",HistoryListFrame)IF.Size,IF.BackgroundColor3,IF.AutoButtonColor,IF.Text=UDim2.new(1,-10,0,52),Color3.fromRGB(30,30,35),true,""
		Instance.new("UICorner",IF).CornerRadius=UDim.new(0,8)
		Instance.new("UIStroke",IF).Color=aC
		IF.MouseButton1Click:Connect(function()pcall(function()openPlayerProfileModal(p)end)end)
		local SB=Instance.new("Frame",IF)SB.Size,SB.BackgroundColor3,SB.BorderSizePixel=UDim2.new(0,5,1,0),aC,0
		Instance.new("UICorner",SB).CornerRadius=UDim.new(0,8)
		local AB=Instance.new("ImageLabel",IF)AB.Size,AB.Position,AB.BackgroundColor3,AB.BorderSizePixel=UDim2.new(0,36,0,36),UDim2.new(0,12,0.5,-18),bC,0
		Instance.new("UICorner",AB).CornerRadius=UDim.new(1,0)
		Instance.new("UIStroke",AB).Color=aC
		task.spawn(function()pcall(function()local c=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if c and AB.Parent then AB.Image=c end end)end)
		local NL=Instance.new("TextLabel",IF)NL.Size,NL.Position,NL.BackgroundTransparency,NL.Text,NL.TextColor3,NL.Font,NL.TextSize,NL.TextXAlignment,NL.TextTruncate=UDim2.new(1,-185,0,20),UDim2.new(0,56,0,8),1,tostring(p.DisplayName or"Jogador").." (@"..tostring(p.Name or"unknown")..")",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,12,Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		local TiL=Instance.new("TextLabel",IF)TiL.Size,TiL.Position,TiL.BackgroundTransparency,TiL.Text,TiL.TextColor3,TiL.Font,TiL.TextSize,TiL.TextXAlignment=UDim2.new(1,-185,0,16),UDim2.new(0,56,0,28),1,"🕒 Horário: "..ts.." | ID: "..tostring(p.UserId),Color3.fromRGB(160,160,170),Enum.Font.Gotham,10,Enum.TextXAlignment.Left
		local TBx=Instance.new("Frame",IF)TBx.Size,TBx.Position,TBx.BackgroundColor3,TBx.BorderSizePixel=UDim2.new(0,110,0,26),UDim2.new(1,-118,0.5,-13),bC,0
		Instance.new("UICorner",TBx).CornerRadius=UDim.new(0,6)
		Instance.new("UIStroke",TBx).Color=aC
		local TLL=Instance.new("TextLabel",TBx)TLL.Size,TLL.BackgroundTransparency,TLL.Text,TLL.TextColor3,TLL.Font,TLL.TextSize=UDim2.new(1,0,1,0),1,isJ and"🟢 CONECTOU"or"🔴 DESCONECTOU",aC,Enum.Font.GothamBlack,9
	end

	for _,p in ipairs(P:GetPlayers())do if p~=LP then aLH(p,"JOIN")end end
	st.aLH=aLH
end

local function cSli(n,rT,mV,mxV,cV,p,cb,ck)
	if not p then return end
	mV,mxV=tonumber(mV)or 0,tonumber(mxV)or 100
	if mxV<=mV then mxV=mV+1 end
	cV=math.clamp(tonumber(cV)or mV,mV,mxV)
	local SF=Instance.new("Frame",p)SF.Size,SF.BackgroundColor3=UDim2.new(1,0,0,65),Color3.fromRGB(42,42,48)
	Instance.new("UICorner",SF).CornerRadius=UDim.new(0,8)
	local sSk=Instance.new("UIStroke",SF)sSk.Color,sSk.Transparency=Color3.fromRGB(64,64,74),0.45
	local TL=Instance.new("TextLabel",SF)TL.Size,TL.Position,TL.Text,TL.TextColor3,TL.Font,TL.TextSize,TL.BackgroundTransparency,TL.TextXAlignment=UDim2.new(1,-20,0,20),UDim2.new(0,12,0,6),tostring(n or"").." [ "..tostring(cV).." ]",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left
	local RL=Instance.new("TextLabel",SF)RL.Size,RL.Position,RL.Text,RL.TextColor3,RL.Font,RL.TextSize,RL.BackgroundTransparency,RL.TextXAlignment=UDim2.new(1,-20,0,14),UDim2.new(0,12,0,24),"Recomendado: "..tostring(rT or""),Color3.fromRGB(165,165,175),Enum.Font.Gotham,11,1,Enum.TextXAlignment.Left
	local Tk=Instance.new("Frame",SF)Tk.Size,Tk.Position,Tk.BackgroundColor3=UDim2.new(1,-24,0,8),UDim2.new(0,12,0,46),Color3.fromRGB(24,24,28)
	Instance.new("UICorner",Tk).CornerRadius=UDim.new(1,0)
	local pI=math.clamp((cV-mV)/(mxV-mV),0,1)
	local F=Instance.new("Frame",Tk)F.Size,F.BackgroundColor3=UDim2.new(pI,0,1,0),CTh.A Instance.new("UICorner",F).CornerRadius=UDim.new(1,0)table.insert(TE.Accs,F)
	local K=Instance.new("Frame",Tk)K.Size,K.AnchorPoint,K.Position,K.BackgroundColor3=UDim2.new(0,18,0,18),Vector2.new(0.5,0.5),UDim2.new(pI,0,0.5,0),Color3.fromRGB(255,255,255)Instance.new("UICorner",K).CornerRadius=UDim.new(1,0)
	local KS=Instance.new("UIStroke",K)KS.Color,KS.Thickness=CTh.A,2 table.insert(TE.Accs,KS)
	local HB=Instance.new("TextButton",SF)HB.Size,HB.BackgroundTransparency,HB.Text=UDim2.new(1,0,1,0),1,""
	local drag=false
	local function upd(ip)
		if not ip or not ip.Position or not Tk or not Tk.Parent or Tk.AbsoluteSize.X<=0 then return end
		local pX=math.clamp(ip.Position.X-Tk.AbsolutePosition.X,0,Tk.AbsoluteSize.X)
		local pc=pX/Tk.AbsoluteSize.X
		local vl=math.floor(mV+(mxV-mV)*pc)
		pcall(function()TS:Create(F,TweenInfo.new(0.05,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(pc,0,1,0)}):Play()end)
		pcall(function()TS:Create(K,TweenInfo.new(0.05,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(pc,0,0.5,0)}):Play()end)
		TL.Text=tostring(n or"").." [ "..tostring(vl).." ]"
		if ck then HC[ck]=vl saveC()end
		if type(cb)=="function"then pcall(cb,vl)end
	end
	HB.InputBegan:Connect(function(ip)if ip and(ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch)then drag=true upd(ip)end end)
	UIS.InputEnded:Connect(function(ip)if ip and(ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch)then drag=false end end)
	UIS.InputChanged:Connect(function(ip)if drag and ip and(ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch)then upd(ip)end end)
	if ck then TE.IC[ck]=function()if type(cb)=="function"then pcall(cb,cV)end end end
end

local function cTSli(mV,mxV,cV,p,cb)
	if not p then return function()end end
	mV,mxV=tonumber(mV)or 0,tonumber(mxV)or 24
	if mxV<=mV then mxV=mV+1 end
	cV=math.clamp(tonumber(cV)or mV,mV,mxV)
	local SF=Instance.new("Frame",p)SF.Size,SF.BackgroundColor3=UDim2.new(1,0,0,65),Color3.fromRGB(42,42,48)
	Instance.new("UICorner",SF).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",SF).Color=Color3.fromRGB(64,64,74)
	local TL=Instance.new("TextLabel",SF)TL.Size,TL.Position,TL.TextColor3,TL.Font,TL.TextSize,TL.BackgroundTransparency,TL.TextXAlignment=UDim2.new(0.5,-12,0,20),UDim2.new(0,12,0,6),Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left
	local TiL=Instance.new("TextLabel",SF)TiL.Size,TiL.Position,TiL.TextColor3,TiL.Font,TiL.TextSize,TiL.BackgroundTransparency,TiL.TextXAlignment=UDim2.new(0.5,-12,0,20),UDim2.new(0.5,0,0,6),CTh.A,Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Right table.insert(TE.Txs,TiL)
	local RL=Instance.new("TextLabel",SF)RL.Size,RL.Position,RL.Text,RL.TextColor3,RL.Font,RL.TextSize,RL.BackgroundTransparency,RL.TextXAlignment=UDim2.new(1,-20,0,14),UDim2.new(0,12,0,24),"Arraste para ajustar",Color3.fromRGB(165,165,175),Enum.Font.Gotham,11,1,Enum.TextXAlignment.Left
	local Tk=Instance.new("Frame",SF)Tk.Size,Tk.Position,Tk.BackgroundColor3=UDim2.new(1,-24,0,8),UDim2.new(0,12,0,46),Color3.fromRGB(24,24,28)Instance.new("UICorner",Tk).CornerRadius=UDim.new(1,0)
	local pI=math.clamp((cV-mV)/(mxV-mV),0,1)
	local F=Instance.new("Frame",Tk)F.Size,F.BackgroundColor3=UDim2.new(pI,0,1,0),CTh.A Instance.new("UICorner",F).CornerRadius=UDim.new(1,0)table.insert(TE.Accs,F)
	local K=Instance.new("Frame",Tk)K.Size,K.AnchorPoint,K.Position,K.BackgroundColor3=UDim2.new(0,18,0,18),Vector2.new(0.5,0.5),UDim2.new(pI,0,0.5,0),Color3.fromRGB(255,255,255)Instance.new("UICorner",K).CornerRadius=UDim.new(1,0)
	local KS=Instance.new("UIStroke",K)KS.Color,KS.Thickness=CTh.A,2 table.insert(TE.Accs,KS)
	local function fUI(v)
		v=math.clamp(tonumber(v)or 0,mV,mxV)
		local h,m=math.floor(v),math.floor((v-math.floor(v))*60)
		local pt="Noite 🌙"
		if h>=6 and h<13 then pt="Dia ☀️"elseif h>=13 and h<18 then pt="Tarde 🌤️"end
		TL.Text="Período: "..pt
		TiL.Text=string.format("%02d:%02d",h,m)
	end
	fUI(cV)
	local HB=Instance.new("TextButton",SF)HB.Size,HB.BackgroundTransparency,HB.Text=UDim2.new(1,0,1,0),1,""
	local drag=false
	local function upd(ip)
		if not ip or not ip.Position or not Tk or not Tk.Parent or Tk.AbsoluteSize.X<=0 then return end
		local pX=math.clamp(ip.Position.X-Tk.AbsolutePosition.X,0,Tk.AbsoluteSize.X)
		local pc=pX/Tk.AbsoluteSize.X
		local vl=mV+(mxV-mV)*pc
		pcall(function()TS:Create(F,TweenInfo.new(0.05,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(pc,0,1,0)}):Play()end)
		pcall(function()TS:Create(K,TweenInfo.new(0.05,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(pc,0,0.5,0)}):Play()end)
		fUI(vl)if type(cb)=="function"then pcall(cb,vl)end
	end
	HB.InputBegan:Connect(function(ip)if ip and(ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch)then drag=true upd(ip)end end)
	UIS.InputEnded:Connect(function(ip)if ip and(ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch)then drag=false end end)
	UIS.InputChanged:Connect(function(ip)if drag and ip and(ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch)then upd(ip)end end)
	return function(nV,ig)
		if drag and ig then return end
		local numV=tonumber(nV)or mV
		local pc=math.clamp((numV-mV)/(mxV-mV),0,1)
		if F and F.Parent then F.Size=UDim2.new(pc,0,1,0)end
		if K and K.Parent then K.Position=UDim2.new(pc,0,0.5,0)end
		fUI(numV)
	end
end

local function cEGui(tM)if not tM or not tM.Parent then return nil end local r,h=tM:FindFirstChild("HumanoidRootPart"),tM:FindFirstChildOfClass("Humanoid")if not r or not h then return nil end local bg=Instance.new("BillboardGui")bg.Name,bg.Adornee,bg.Size,bg.StudsOffset,bg.AlwaysOnTop,bg.Parent="ESPGui",r,UDim2.new(0,400,0,45),Vector3.new(0,3.5,0),true,SG local el=Instance.new("TextLabel",bg)el.Size,el.BackgroundTransparency,el.RichText,el.TextStrokeTransparency,el.Font,el.TextSize,el.TextYAlignment=UDim2.new(1,0,1,0),1,true,0.5,Enum.Font.GothamBold,13,Enum.TextYAlignment.Center return{Gui=bg,Humanoid=h,Root=r,Label=el,Model=tM}end
local function cETb(tb)for _,d in pairs(tb)do if d and d.Gui then pcall(function()d.Gui:Destroy()end)end end table.clear(tb)end

local espUpdateClock=0
local function uESP()
	if cn.esp then cn.esp:Disconnect()cn.esp=nil end
	if not st.enOn and not st.epOn then return end
	cn.esp=RS.Heartbeat:Connect(function(dt)
		local lC=LP and LP.Character
		local lR=lC and lC:FindFirstChild("HumanoidRootPart")
		if not lR then return end
		espUpdateClock=espUpdateClock+(dt or 0.016)
		local shouldUpdateText=espUpdateClock>=0.18
		if shouldUpdateText then espUpdateClock=0 end
		if st.epOn then
			for _,p in pairs(P:GetPlayers())do
				if p~=LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")and p.Character:FindFirstChild("Humanoid")then
					if isFriend(p)then
						if tPly[p]then if tPly[p].Gui then pcall(function()tPly[p].Gui:Destroy()end)end tPly[p]=nil end
						continue
					end
					if not tPly[p]or tPly[p].Model~=p.Character then
						if tPly[p]and tPly[p].Gui then pcall(function()tPly[p].Gui:Destroy()end)end
						tPly[p]=cEGui(p.Character)
					end
				end
			end
			for p,d in pairs(tPly)do
				if not p or not p.Parent or not p.Character or not d.Humanoid or d.Humanoid.Health<=0 or d.Model~=p.Character or isFriend(p)then
					if d and d.Gui then pcall(function()d.Gui:Destroy()end)end
					tPly[p]=nil
				elseif d.Root and d.Root.Parent and d.Gui and d.Label then
					local dist=(lR.Position-d.Root.Position).Magnitude
					if dist>st.espMaxDistance then
						if d.Gui.Enabled then d.Gui.Enabled=false end
					else
						if not d.Gui.Enabled then d.Gui.Enabled=true end
						if shouldUpdateText then
							d.Label.Text=string.format('<b><font color="%s">%s</font> | <font color="%s">HP: %s</font> | <font color="%s">%d studs</font></b>',ECol.PName,tostring(p.Name or""),ECol.PHP,math.floor(d.Humanoid.Health),ECol.PDist,math.floor(dist))
						end
					end
				end
			end
		elseif next(tPly)then cETb(tPly)end

		if st.enOn then
			for m in pairs(CNPCs)do if m and m.Parent and not tNPC[m]then tNPC[m]=cEGui(m)end end
			for m,d in pairs(tNPC)do
				if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health<=0 or not CNPCs[m]then
					if d and d.Gui then pcall(function()d.Gui:Destroy()end)end
					tNPC[m]=nil
				elseif d.Root and d.Root.Parent and d.Gui and d.Label then
					local dist=(lR.Position-d.Root.Position).Magnitude
					if dist>st.espMaxDistance then
						if d.Gui.Enabled then d.Gui.Enabled=false end
					else
						if not d.Gui.Enabled then d.Gui.Enabled=true end
						if shouldUpdateText then
							d.Label.Text=string.format('<b><font color="%s">NAME: %s</font><br /><font color="%s">HP: %s</font><br /><font color="%s">Dist: %s</font></b>',ECol.NName,tostring(m.Name or""),ECol.NHP,math.floor(d.Humanoid.Health),ECol.NDist,math.floor(dist))
						end
					end
				end
			end
		elseif next(tNPC)then cETb(tNPC)end
	end)
end

local function iHN(n)
	if not n or not n.Parent then return false end
	local hum=n:FindFirstChildOfClass("Humanoid")
	if not hum or P:GetPlayerFromCharacter(n)or hum.Health<=0 then return false end
	for _,c in ipairs(n:GetChildren())do if c:IsA("Tool")then return true end end
	local nm,h=string.lower(tostring(n.Name or"")),{"zombie","enemy","boss","killer","monster","soldier","mutant","dummy","bot","hostile","demon","beast","guard","slayer","vampire","werewolf","criminal","thief","attacker","infect","scp","entity","nextbot"}
	for _,v in ipairs(h)do if string.find(nm,v)then return true end end
	if hum.MaxHealth>105 and hum.MaxHealth<math.huge then return true end
	for _,d in ipairs(n:GetDescendants())do if d:IsA("Script")or d:IsA("LocalScript")then local s=string.lower(tostring(d.Name or""))if string.find(s,"damage")or string.find(s,"kill")or string.find(s,"attack")then return true end end end
	return false
end

local function cDEsp(m)
	if not m or not m.Parent then return nil end
	local r=m:FindFirstChild("HumanoidRootPart")if not r then return nil end
	local bg=Instance.new("BillboardGui")bg.Name,bg.Adornee,bg.Size,bg.StudsOffset,bg.AlwaysOnTop,bg.Parent="DangerESP",r,UDim2.new(0,40,0,40),Vector3.new(0,6,0),true,SG
	local ic=Instance.new("TextLabel",bg)ic.Size,ic.BackgroundTransparency,ic.Text,ic.TextSize=UDim2.new(1,0,1,0),1,"⚠️",16
	return{Gui=bg,Model=m,Humanoid=m:FindFirstChildOfClass("Humanoid")}
end

local function uDEsp()
	if cn.dEsp then cn.dEsp:Disconnect()cn.dEsp=nil end
	if not st.dEspOn then return end
	cn.dEsp=RS.Heartbeat:Connect(function()
		for m in pairs(CNPCs)do if m and m.Parent and not tDNPC[m]and iHN(m)then tDNPC[m]=cDEsp(m)end end
		for m,d in pairs(tDNPC)do if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health<=0 or not CNPCs[m]then if d and d.Gui then pcall(function()d.Gui:Destroy()end)end tDNPC[m]=nil end end
	end)
end

local function rLig()
	L.FogStart,L.FogEnd,L.FogColor,L.Ambient,L.OutdoorAmbient,L.Brightness,L.GlobalShadows,L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale=OL.FS,OL.FE,OL.FC,OL.A,OL.OA,OL.B,OL.GS,OL.EDS,OL.ESS
	pcall(function()L.ShadowSoftness,L.Technology=OL.SS,OL.T end)
	if L:FindFirstChild("VortexAtmosphere")then pcall(function()L.VortexAtmosphere:Destroy()end)end
end

local function uLig()
	if st.fpsOn then
		if cn.sLp then cn.sLp:Disconnect()cn.sLp=nil end
		L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale,L.GlobalShadows=0,0,false
		clrCE()rLig()
	elseif st.shOn then
		L.GlobalShadows=true
		pcall(function()L.Technology,L.ShadowSoftness=Enum.Technology.Future,0.1 end)
		L.EnvironmentSpecularScale,L.EnvironmentDiffuseScale=1.2,1.2
		if not L:FindFirstChild("VortexCC")then
			local CC=Instance.new("ColorCorrectionEffect",L)CC.Name,CC.Contrast,CC.Saturation,CC.Brightness="VortexCC",0.15,0.2,0.02
			local B=Instance.new("BloomEffect",L)B.Name,B.Intensity,B.Size,B.Threshold="VortexBloom",0.15,25,2
			local S=Instance.new("SunRaysEffect",L)S.Name,S.Intensity,S.Spread="VortexSunRays",0.05,0.8
			local A=Instance.new("Atmosphere",L)A.Name,A.Density,A.Offset,A.Glare,A.Haze="VortexAtmosphere",0,0.25,1,1
		end
		if not L:FindFirstChild("VortexWallBlur")then local wB=Instance.new("BlurEffect",L)wB.Name,wB.Size="VortexWallBlur",0 end
		if not cn.sLp then
			local rP=RaycastParams.new()rP.FilterType=Enum.RaycastFilterType.Exclude
			cn.sLp=RS.RenderStepped:Connect(function()
				if st.pDead or st.fbOn then return end
				local t,n,c,cam=L.ClockTime,false,LP and LP.Character,W.CurrentCamera
				if t>=18.2 or t<=6.2 then n=true end
				local tB,i=0,false
				if c and cam then
					rP.FilterDescendantsInstances={c,cam}
					local hrp=c:FindFirstChild("HumanoidRootPart")
					if hrp then i=cInd(hrp,rP)end
					local dB=gPB(cam,c)
					if dB>tB then tB=dB end
				end
				local a,oa,fs,fe,fc,ad,ac
				if i and n then a,oa=Color3.fromRGB(5,5,8),Color3.fromRGB(2,2,5) local cr=Color3.fromRGB(8,12,18) if st.fgOn then fs,fe,fc,ad,ac=0,90,cr,0.95,cr else fs,fe,fc,ad,ac=2000,100000,cr,0,cr end
				elseif i then a,oa=Color3.fromRGB(15,15,20),Color3.fromRGB(10,10,15) local cr=Color3.fromRGB(18,22,30) if st.fgOn then fs,fe,fc,ad,ac=10,220,cr,0.80,cr else fs,fe,fc,ad,ac=2000,100000,cr,0,cr end
				elseif n then a,oa=Color3.fromRGB(25,30,45),Color3.fromRGB(20,25,35) local cr=Color3.fromRGB(35,45,65) if st.fgOn then fs,fe,fc,ad,ac=80,800,cr,0.45,cr else fs,fe,fc,ad,ac=2000,100000,cr,0,cr end
				else a,oa=Color3.fromRGB(105,105,110),Color3.fromRGB(135,135,145) local cr=Color3.fromRGB(200,220,240) if st.fgOn then fs,fe,fc,ad,ac=200,4000,cr,0.15,cr else fs,fe,fc,ad,ac=2000,100000,cr,0,cr end end
				L.Ambient,L.OutdoorAmbient,L.FogStart,L.FogEnd,L.FogColor=L.Ambient:Lerp(a,0.08),L.OutdoorAmbient:Lerp(oa,0.08),L.FogStart+(fs-L.FogStart)*0.08,L.FogEnd+(fe-L.FogEnd)*0.08,L.FogColor:Lerp(fc,0.08)
				local atm=L:FindFirstChild("VortexAtmosphere")if atm then atm.Density,atm.Color=atm.Density+(ad-atm.Density)*0.08,atm.Color:Lerp(ac,0.08)end
				local cb=L:FindFirstChild("VortexWallBlur")if cb then cb.Size=tB>cb.Size and tB or cb.Size+(tB-cb.Size)*0.2 end
			end)
		end
	else
		if cn.sLp then cn.sLp:Disconnect()cn.sLp=nil end
		clrCE()rLig()
		if st.fgOn then L.FogStart,L.FogEnd,L.FogColor=100,2000,Color3.fromRGB(200,215,230)end
	end
end

local originalPartsData={}
local function applyBoostState(state)
	state=(state==true)
	if st.fpsOn==state then return end
	st.fpsOn=state
	HC.FpsBoost=state
	saveC()
	if state then
		if st.shOn then st.shOn=false HC.Shaders=false saveC()end
		L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale,L.GlobalShadows=0,0,false
		clrCE()rLig()
		task.spawn(function()
			local allDesc=W:GetDescendants()
			for idx,obj in ipairs(allDesc)do
				if idx%180==0 then RS.Heartbeat:Wait()end
				if obj and obj.Parent then
					if obj:IsA("BasePart")then
						if not originalPartsData[obj]then originalPartsData[obj]={Material=obj.Material,Reflectance=obj.Reflectance}end
						pcall(function()obj.Material,obj.Reflectance=Enum.Material.SmoothPlastic,0 end)
					elseif obj:IsA("Decal")or obj:IsA("Texture")then
						if not originalPartsData[obj]then originalPartsData[obj]={Transparency=obj.Transparency}end
						pcall(function()obj.Transparency=1 end)
					elseif obj:IsA("ParticleEmitter")or obj:IsA("Trail")or obj:IsA("Beam")or obj:IsA("Fire")or obj:IsA("Smoke")or obj:IsA("Sparkles")then
						if not originalPartsData[obj]then originalPartsData[obj]={Enabled=obj.Enabled}end
						pcall(function()obj.Enabled=false end)
					end
				end
			end
		end)
	else
		uLig()
		task.spawn(function()
			local count=0
			for obj,data in pairs(originalPartsData)do
				count=count+1
				if count%180==0 then RS.Heartbeat:Wait()end
				if obj and obj.Parent and type(data)=="table"then
					pcall(function()
						if obj:IsA("BasePart")then obj.Material,obj.Reflectance=data.Material or Enum.Material.Plastic,data.Reflectance or 0
						elseif obj:IsA("Decal")or obj:IsA("Texture")then obj.Transparency=data.Transparency or 0
						elseif obj:IsA("ParticleEmitter")or obj:IsA("Trail")or obj:IsA("Beam")or obj:IsA("Fire")or obj:IsA("Smoke")or obj:IsA("Sparkles")then obj.Enabled=data.Enabled~=false end
					end)
				end
			end
			table.clear(originalPartsData)
		end)
	end
end

-- Gráficos, Tempo, ESP e Player isolados em blocos para poupar registos locais
do
	cST("✨ GRÁFICOS",sM)
	local ftU
	cTog("✨ Shaders",sM,st.shOn,function(s)st.shOn=s HC.Shaders=s saveC() uLig() if sNotif then sNotif("Shaders",s and"Shaders ativados!"or"Shaders desativados.",s and"Success"or"Info")end end,"Shaders")
	ftU=cTog("🥔 Booster FPS",sM,st.fpsOn,function(s)
		if s and st.shOn then if sNotif then sNotif("Erro","Desative Shaders primeiro.","Error")end st.fpsOn=false if ftU then ftU(false)end return false end
		applyBoostState(s)
		if sNotif then sNotif("FPS Booster",s and"Qualidade reduzida para máxima mobilidade e desempenho!"or"Booster FPS desativado. Qualidade restaurada.",s and"Success"or"Info")end
	end,"FpsBoost")
	cTog("🌫️ Desfoque Parede",sM,st.wbOn,function(s)st.wbOn=s HC.WallBlur=s saveC() if not s then local b=L:FindFirstChild("VortexWallBlur")if b then b.Size=0 end end if sNotif then sNotif("Desfoque Parede",s and"Desfoque de parede ativado."or"Desfoque de parede desativado.",s and"Success"or"Info")end end,"WallBlur")
	cTog("🌫️ Neblina",sM,st.fgOn,function(s)st.fgOn=s HC.Fog=s saveC() uLig() if sNotif then sNotif("Neblina",s and"Neblina ativada."or"Neblina desativada.",s and"Success"or"Info")end end,"Fog")
	local lCR=CFrame.new()
	cTog("🌀 Motion Blur",sM,st.mbOn,function(s)
		st.mbOn=s HC.MotionBlur=s saveC()
		if s then
			local b=L:FindFirstChild("VortexMotionBlur")or Instance.new("BlurEffect",L)b.Name,b.Size="VortexMotionBlur",0
			local c=W.CurrentCamera if c then lCR=c.CFrame-c.CFrame.Position end
			if cn.mb then cn.mb:Disconnect()end
			cn.mb=RS.RenderStepped:Connect(function()
				local cam=W.CurrentCamera if not cam or not b or not b.Parent then return end
				local rot=cam.CFrame-cam.CFrame.Position
				local d=math.clamp(rot.LookVector:Dot(lCR.LookVector),-1,1)
				local tB=math.clamp(math.deg(math.acos(d))*1.5,0,30)
				b.Size,lCR=b.Size+(tB-b.Size)*0.2,rot
			end)
			if sNotif then sNotif("Motion Blur","Motion Blur ativado!","Success")end
		else
			if cn.mb then cn.mb:Disconnect()cn.mb=nil end
			local b=L:FindFirstChild("VortexMotionBlur")if b then pcall(function()b:Destroy()end)end
			if sNotif then sNotif("Motion Blur","Motion Blur desativado.","Info")end
		end
	end,"MotionBlur")
	cTog("☀️ Fullbright",sM,st.fbOn,function(s)
		st.fbOn=s HC.Fullbright=s saveC()
		if s then
			if cn.fb then cn.fb:Disconnect()end
			cn.fb=RS.RenderStepped:Connect(function()
				if not st.fbOn then return end
				L.Brightness,L.GlobalShadows,L.Ambient,L.OutdoorAmbient,L.ColorShift_Bottom,L.ColorShift_Top=2,false,Color3.new(1,1,1),Color3.new(1,1,1),Color3.new(1,1,1),Color3.new(1,1,1)
				pcall(function()L.FogEnd=100000 end)
			end)
			if sNotif then sNotif("Fullbright","Iluminação máxima ativada para mapas escuros!","Success")end
		else
			if cn.fb then cn.fb:Disconnect()cn.fb=nil end
			rLig()
			if sNotif then sNotif("Fullbright","Fullbright desativado.","Info")end
		end
	end,"Fullbright")
	cTog("🔦 Luz Player",sM,st.plOn,function(s)
		st.plOn=s HC.PlayerLight=s saveC()
		if s then
			if cn.pl then cn.pl:Disconnect()end
			cn.pl=RS.Heartbeat:Connect(function()
				local c=LP and LP.Character if c and c:FindFirstChild("HumanoidRootPart")then
					local h=c.HumanoidRootPart
					if not h:FindFirstChild("VortexPlayerLight")then
						local l=Instance.new("PointLight",h)l.Name,l.Brightness,l.Range,l.Shadows,l.Color="VortexPlayerLight",3,60,false,Color3.new(1,1,1)
					end
				end
			end)
			if sNotif then sNotif("Luz Player","Luz pessoal ativada!","Success")end
		else
			if cn.pl then cn.pl:Disconnect()cn.pl=nil end
			local c=LP and LP.Character if c and c:FindFirstChild("HumanoidRootPart")then local l=c.HumanoidRootPart:FindFirstChild("VortexPlayerLight")if l then pcall(function()l:Destroy()end)end end
			if sNotif then sNotif("Luz Player","Luz pessoal desativada.","Info")end
		end
	end,"PlayerLight")

	cST("⏰ TEMPO",sM)
	local manualT=L.ClockTime
	local uTSUI=cTSli(0,24,L.ClockTime,sM,function(v)manualT=v L.ClockTime=v end)
	cTog("🔄 Auto Tempo",sM,st.atOn,function(s)
		st.atOn=s HC.AutoTime=s saveC()
		if s then
			if cn.mt then cn.mt:Disconnect()cn.mt=nil end
			if cn.at then cn.at:Disconnect()end
			cn.at=RS.RenderStepped:Connect(function(dt)L.ClockTime=(L.ClockTime+(0.4*(dt or 0.016)))%24 manualT=L.ClockTime if uTSUI then uTSUI(L.ClockTime,true)end end)
			if sNotif then sNotif("Auto Tempo","Ciclo automático de tempo ativado!","Success")end
		else
			if cn.at then cn.at:Disconnect()cn.at=nil end
			if not cn.mt then cn.mt=RS.RenderStepped:Connect(function()L.ClockTime=manualT end)end
			if sNotif then sNotif("Auto Tempo","Ciclo automático de tempo desativado.","Info")end
		end
	end,"AutoTime")
	if not st.atOn then cn.mt=RS.RenderStepped:Connect(function()L.ClockTime=manualT end)end

	local rainLoop,rPrt,rEmt
	local function stpR()if rEmt then pcall(function()rEmt.Enabled=false end)end end
	local function stRt()
		if not LP or not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart")then return end
		if not rPrt or not rPrt.Parent then
			rPrt=Instance.new("Part")rPrt.Name,rPrt.Anchored,rPrt.CanCollide,rPrt.Transparency,rPrt.Size,rPrt.Parent="VtxRain",true,false,1,Vector3.new(150,1,150),W
			rEmt=Instance.new("ParticleEmitter",rPrt)rEmt.Texture,rEmt.Rate,rEmt.Speed,rEmt.Lifetime,rEmt.EmissionDirection="rbxassetid://2273224484",600,NumberRange.new(60,80),NumberRange.new(1.5,2.5),Enum.NormalId.Bottom
			rEmt.Size,rEmt.Color,rEmt.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.3),NumberSequenceKeypoint.new(1,0.3)}),ColorSequence.new(Color3.fromRGB(150,170,200)),NumberSequence.new(0.5)
		end
		task.spawn(function()if rEmt then pcall(function()rEmt.Enabled=true end)end local d=math.random(10,20)local sT=tick()while st.rrOn and(tick()-sT<d)and LP and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")and rPrt and rPrt.Parent do rPrt.CFrame=LP.Character.HumanoidRootPart.CFrame*CFrame.new(0,50,0)task.wait(0.1)end stpR()end)
	end
	cTog("🌧️ Chuva Aleatória (15% Chance)",sM,st.rrOn,function(s)
		st.rrOn=s HC.RandomRain=s saveC()
		if s then
			if rainLoop then pcall(function()task.cancel(rainLoop)end)rainLoop=nil end
			rainLoop=task.spawn(function()while st.rrOn do task.wait(5)if st.rrOn and math.random(1,100)<=15 then stRt()task.wait(25)end end end)
			if sNotif then sNotif("Chuva Aleatória","Chuva aleatória ativada!","Success")end
		else
			if rainLoop then pcall(function()task.cancel(rainLoop)end)rainLoop=nil end
			stpR()
			if sNotif then sNotif("Chuva Aleatória","Chuva aleatória desativada.","Info")end
		end
	end,"RandomRain")

	cST("👁️ ESP",sE)
	cTog("👤 ESP Player",sE,st.epOn,function(s)st.epOn=s HC.ESPPlayer=s saveC() if not s then cETb(tPly)end uESP() if sNotif then sNotif("ESP Player",s and"ESP de jogadores ativado!"or"ESP de jogadores desativado.",s and"Success"or"Info")end end,"ESPPlayer")
	cTog("🤖 ESP NPC",sE,st.enOn,function(s)st.enOn=s HC.ESPNPC=s saveC() if not s then cETb(tNPC)end uESP() if sNotif then sNotif("ESP NPC",s and"ESP de NPCs ativado!"or"ESP de NPCs desativado.",s and"Success"or"Info")end end,"ESPNPC")
	cTog("⚠️ Alerta NPC Hostil",sE,st.dEspOn,function(s)st.dEspOn=s HC.DangerESP=s saveC() if not s then cETb(tDNPC)end uDEsp() if sNotif then sNotif("Alerta NPC Hostil",s and"Alerta de NPCs hostis ativado!"or"Alerta de NPCs hostis desativado.",s and"Success"or"Info")end end,"DangerESP")
	cSli("O QUÃO LONGE O ESP VAI","0 a 1000 studs",0,1000,st.espMaxDistance,sE,function(v)st.espMaxDistance=v HC.ESPMaxDistance=v saveC()end,"ESPMaxDistance")

	cST("🎨 CORES",sE)
	local function cECBtn(n,c3,hc)
		local b=Instance.new("TextButton",sE)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize=UDim2.new(1,0,0,34),Color3.fromRGB(42,42,48),"🎨 "..tostring(n or""),c3,Enum.Font.GothamBold,12
		Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
		local bSk=Instance.new("UIStroke",b)bSk.Color,bSk.Thickness,bSk.Transparency=Color3.fromRGB(64,64,74),1,0.5
		local colBusy=false
		b.MouseButton1Click:Connect(function()
			if colBusy then return end
			colBusy=true
			pcall(function()ECol.PName,ECol.NName=hc,hc if sNotif then sNotif("Cor ESP","Cor alterada para "..tostring(n or"").."!","Info")end end)
			colBusy=false
		end)
	end
	cECBtn("Branco",Color3.fromRGB(255,255,255),"#FFFFFF")
	cECBtn("Amarelo",Color3.fromRGB(255,215,0),"#FFD700")
	cECBtn("Roxo",Color3.fromRGB(176,38,255),"#B026FF")
	cECBtn("Verde",Color3.fromRGB(50,205,50),"#32CD32")
	cECBtn("Rosa",Color3.fromRGB(255,20,147),"#FF1493")

	cST("👤 MODS PLAYER",sP)
	cTog("🌀 TeleportTool",sP,st.ttOn,function(s)st.ttOn=s HC.TeleportTool=s saveC() if s then gTT()else rTT()end if sNotif then sNotif("TeleportTool",s and"Ferramenta de teleporte adicionada!"or"Ferramenta de teleporte removida.",s and"Success"or"Info")end end,"TeleportTool")
	cTog("⚡ Instant Interact",sP,st.iiOn,function(s)
		st.iiOn=s HC.InstantInteract=s saveC()
		if s then
			for _,p in pairs(W:GetDescendants())do if p:IsA("ProximityPrompt")then pcall(function()p.HoldDuration=0 end)end end
			if cn.ii then cn.ii:Disconnect()end
			cn.ii=PPS.PromptShown:Connect(function(p)if p and p:IsA("ProximityPrompt")then pcall(function()p.HoldDuration=0 end)end end)
			if sNotif then sNotif("Instant Interact","Interação instantânea ativada!","Success")end
		else
			if cn.ii then cn.ii:Disconnect()cn.ii=nil end
			if sNotif then sNotif("Instant Interact","Interação instantânea desativada.","Info")end
		end
	end,"InstantInteract")

	cTog("🚨 Alerta de Anti-Cheat",sP,st.acAlertOn,function(s)
		st.acAlertOn=s HC.AntiCheatAlert=s saveC()
		if sNotif then sNotif("Anti-Cheat Guard",s and"Alertas de bloqueio/rubberband ativos."or"Alertas desativados.",s and"Success"or"Info")end
	end,"AntiCheatAlert")

	local lastAlertClock,lastGoodPos,lastExpectedSpd,lastKnownPos=0,nil,16,nil
	local rbRayParams=RaycastParams.new()
	rbRayParams.FilterType=Enum.RaycastFilterType.Exclude

	local function bindHumanoidWatch(h)
		if cn.pmPropSpd then cn.pmPropSpd:Disconnect()cn.pmPropSpd=nil end
		if cn.pmPropJmp then cn.pmPropJmp:Disconnect()cn.pmPropJmp=nil end
		if not h then return end
		cn.pmPropSpd=h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if st.pmOn and st.antiResetOn and h and h.Parent and math.abs(h.WalkSpeed-lastExpectedSpd)>0.1 then
				pcall(function()h.WalkSpeed=lastExpectedSpd end)
			end
		end)
		cn.pmPropJmp=h:GetPropertyChangedSignal("JumpPower"):Connect(function()
			if st.pmOn and st.antiResetOn and h and h.Parent and math.abs(h.JumpPower-st.pJmp)>0.1 then
				pcall(function()
					if not h.UseJumpPower then h.UseJumpPower=true end
					h.JumpPower=st.pJmp
				end)
			end
		end)
	end

	local function stepPlayerMods(dt)
		local safeDt=math.clamp(dt or 0.016,0.001,0.1)
		local cam=W.CurrentCamera
		if cam and not st.isFlinging then
			local curFov=cam.FieldOfView
			local targetFov=st.pmOn and st.pFov or 70
			if math.abs(curFov-targetFov)>0.05 then
				cam.FieldOfView=curFov+(targetFov-curFov)*math.clamp(safeDt*15,0,1)
			end
		end

		local c=LP and LP.Character
		local h=c and c:FindFirstChildOfClass("Humanoid")
		local hrp=c and c:FindFirstChild("HumanoidRootPart")
		if not h or not hrp or h.Health<=0 then
			lastGoodPos,lastKnownPos=nil,nil
			return
		end

		if st.isFlinging then
			return
		end

		if st.pmOn then
			if not h.UseJumpPower then pcall(function()h.UseJumpPower=true end)end

			if st.antiResetOn and st.pSpd>16.5 and h.WalkSpeed<=16.05 and lastExpectedSpd>18 then
				if st.acAlertOn and (tick()-lastAlertClock)>4 then
					lastAlertClock=tick()
					if sNotif then sNotif("Anti-Cheat Detectado","Script local tentou resetar WalkSpeed!","Error")end
				end
			end

			local targetSpd=st.pSpd
			if st.safeSpdOn then
				local alpha=math.clamp(safeDt*9,0,1)
				targetSpd=h.WalkSpeed+(st.pSpd-h.WalkSpeed)*alpha
				if math.abs(st.pSpd-targetSpd)<0.3 then targetSpd=st.pSpd end
			end

			if math.abs(h.WalkSpeed-targetSpd)>0.05 then
				pcall(function()h.WalkSpeed=targetSpd end)
			end
			lastExpectedSpd=targetSpd

			if math.abs(h.JumpPower-st.pJmp)>0.05 then
				pcall(function()h.JumpPower=st.pJmp end)
			end

			local curPos=hrp.Position
			if lastKnownPos and lastGoodPos then
				local stepDist=(curPos-lastKnownPos).Magnitude
				local distFromGood=(curPos-lastGoodPos).Magnitude
				local expectedStep=(math.max(st.pSpd,16)*safeDt)+3.5

				if stepDist>expectedStep and distFromGood<2.2 and (lastKnownPos-lastGoodPos).Magnitude>3 then
					if st.acAlertOn and (tick()-lastAlertClock)>4 then
						lastAlertClock=tick()
						if sNotif then sNotif("Anti-Cheat / Rubberband","Movimento travado ou puxado de volta pelo jogo.","Error")end
					end
					if st.antiRbOn and not cn.fling and not cn.lg and not cn.hp then
						local moveDir=h.MoveDirection
						if moveDir.Magnitude>0.05 then
							local flatDir=Vector3.new(moveDir.X,0,moveDir.Z)
							if flatDir.Magnitude>0.01 then
								flatDir=flatDir.Unit
								local boostStep=flatDir*(math.clamp(st.pSpd,16,65)*safeDt*0.65)
								rbRayParams.FilterDescendantsInstances={c}
								local wallHit=W:Raycast(curPos,boostStep*1.5,rbRayParams)
								if not wallHit then
									hrp.CFrame=hrp.CFrame+boostStep
									curPos=hrp.Position
								end
							end
						end
					end
				end
			end

			lastKnownPos=curPos
			if not lastGoodPos or (curPos-lastGoodPos).Magnitude>=1.5 then
				lastGoodPos=curPos
			end
		else
			lastKnownPos,lastGoodPos=hrp.Position,hrp.Position
		end
	end

	cTog("⚡ Mods Player",sP,st.pmOn,function(s)
		st.pmOn=s HC.PlayerMods=s saveC()
		if s then
			if cn.pm then cn.pm:Disconnect()cn.pm=nil end
			if cn.pmChar then cn.pmChar:Disconnect()cn.pmChar=nil end
			lastGoodPos,lastKnownPos=nil,nil
			local c=LP and LP.Character
			bindHumanoidWatch(c and c:FindFirstChildOfClass("Humanoid"))
			cn.pmChar=LP.CharacterAdded:Connect(function(newC)
				lastGoodPos,lastKnownPos=nil,nil
				local hum=newC:WaitForChild("Humanoid",5)
				if st.pmOn then bindHumanoidWatch(hum)end
			end)
			cn.pm=RS.Heartbeat:Connect(stepPlayerMods)
			if sNotif then sNotif("Mods Player","Mods ativados com Anti-Cheat Guard integrado!","Success")end
		else
			if cn.pm then cn.pm:Disconnect()cn.pm=nil end
			if cn.pmChar then cn.pmChar:Disconnect()cn.pmChar=nil end
			if cn.pmPropSpd then cn.pmPropSpd:Disconnect()cn.pmPropSpd=nil end
			if cn.pmPropJmp then cn.pmPropJmp:Disconnect()cn.pmPropJmp=nil end
			lastGoodPos,lastKnownPos=nil,nil
			local c=LP and LP.Character
			if c and c:FindFirstChildOfClass("Humanoid")then
				pcall(function()c.Humanoid.WalkSpeed,c.Humanoid.JumpPower=16,50 end)
			end
			if W.CurrentCamera then W.CurrentCamera.FieldOfView=70 end
			if sNotif then sNotif("Mods Player","Mods desativados e padrões restaurados.","Info")end
		end
	end,"PlayerMods")

	cTog("⚡ No Cooldown (Instantâneo)",sP,st.ncOn,function(s)
		st.ncOn=s HC.NoCooldown=s saveC()
		if cn.nc then cn.nc:Disconnect()cn.nc=nil end
		if s then
			cn.nc=RS.Stepped:Connect(function()
				local function cleanTools(cont)
					if not cont then return end
					for _,t in ipairs(cont:GetChildren())do
						if t:IsA("Tool")then
							pcall(function()t.Enabled=true end)
							pcall(function()
								for _,v in ipairs(t:GetDescendants())do
									if v:IsA("NumberValue")or v:IsA("IntValue")then
										local ln=string.lower(tostring(v.Name or""))
										if string.find(ln,"cooldown")or string.find(ln,"cd")or string.find(ln,"time")or string.find(ln,"delay")then v.Value=0 end
									end
								end
							end)
						end
					end
				end
				if LP then
					cleanTools(LP.Character)
					cleanTools(LP:FindFirstChild("Backpack"))
				end
			end)
			if sNotif then sNotif("No Cooldown","Cooldown instantâneo ativado!","Success")end
		else
			if sNotif then sNotif("No Cooldown","Cooldown instantâneo desativado.","Info")end
		end
	end,"NoCooldown")

	cTog("🚀 Inf Jump",sP,st.ijOn,function(s)
		st.ijOn=s HC.InfJump=s saveC()
		if cn.ij then cn.ij:Disconnect()cn.ij=nil end
		if s then
			cn.ij=UIS.JumpRequest:Connect(function()local c=LP and LP.Character if c then local h=c:FindFirstChildOfClass("Humanoid")if h then pcall(function()h:ChangeState(Enum.HumanoidStateType.Jumping)end)end end end)
			if sNotif then sNotif("Inf Jump","Pulo infinito ativado!","Success")end
		else
			if sNotif then sNotif("Inf Jump","Pulo infinito desativado.","Info")end
		end
	end,"InfJump")

	cTog("👻 Noclip",sP,st.nclOn,function(s)
		st.nclOn=s HC.Noclip=s saveC()
		if s then
			if sNotif then sNotif("Aviso Noclip","Ativado! Cuidado: em alguns jogos o NOCLIP pode ser detectado como Exploração Indevida.","Error")end
			if cn.ncl then cn.ncl:Disconnect()end
			cn.ncl=RS.Stepped:Connect(function()
				local c=LP and LP.Character if c then for _,part in ipairs(c:GetDescendants())do if part:IsA("BasePart")then part.CanCollide=false end end end
			end)
		else
			if cn.ncl then cn.ncl:Disconnect()cn.ncl=nil end
			local c=LP and LP.Character if c then for _,part in ipairs(c:GetDescendants())do if part:IsA("BasePart")and part.Name~="HumanoidRootPart"then part.CanCollide=true end end end
			if sNotif then sNotif("Noclip","Noclip desativado com segurança.","Info")end
		end
	end,"Noclip")

	cSli("🏃 WalkSpeed","24 a 55",16,200,st.pSpd,sP,function(v)st.pSpd=v HC.WalkSpeed=v saveC() if st.pmOn then local c=LP and LP.Character if c and c:FindFirstChildOfClass("Humanoid")then pcall(function()c.Humanoid.WalkSpeed=v end)end end end,"WalkSpeed")
	cSli("🦘 JumpPower","50 a 100",50,300,st.pJmp,sP,function(v)st.pJmp=v HC.JumpPower=v saveC() if st.pmOn then local c=LP and LP.Character if c and c:FindFirstChildOfClass("Humanoid")then pcall(function()c.Humanoid.JumpPower=v end)end end end,"JumpPower")
	cSli("🔭 FOV","70 a 90",70,120,st.pFov,sP,function(v)st.pFov=v HC.FOV=v saveC()end,"FOV")
end

-- Proteção e Temas isolados
do
	cST("🛡️ PROTEÇÃO",sPr)
	cTog("🛡️ Anti-Fling",sPr,st.afOn,function(s)
		st.afOn=s HC.AntiFling=s saveC()
		if s then
			if cn.af then cn.af:Disconnect()end
			cn.af=RS.Stepped:Connect(function()
				if not st.afOn then return end
				local c=LP and LP.Character if not c then return end
				for _,p in pairs(c:GetChildren())do if p:IsA("BasePart")then pcall(function()if p.Velocity.Magnitude>1000 then p.Velocity=Vector3.new(0,0,0)end if p.RotVelocity.Magnitude>1000 then p.RotVelocity=Vector3.new(0,0,0)end end)end end
				for _,op in pairs(P:GetPlayers())do
					if op~=LP and op.Character and not isFriend(op)then
						for _,oprt in pairs(op.Character:GetChildren())do
							if oprt:IsA("BasePart")then
								pcall(function()
									oprt.CanCollide=false
									if oprt.Velocity.Magnitude>100 then oprt.Velocity=Vector3.new(0,0,0)end
									if oprt.RotVelocity.Magnitude>100 then oprt.RotVelocity=Vector3.new(0,0,0)end
								end)
							end
						end
					end
				end
			end)
			if sNotif then sNotif("Anti-Fling","Proteção Anti-Fling ativada!","Success")end
		elseif cn.af then
			cn.af:Disconnect()cn.af=nil
			if sNotif then sNotif("Anti-Fling","Proteção Anti-Fling desativada.","Info")end
		end
	end,"AntiFling")

	cTog("🛡️ Proteção Física Do Menu",sPr,st.menuProtOn,function(s)
		st.menuProtOn=s HC.MenuProtection=s saveC()
		if s then
			if sNotif then sNotif("Proteção","Menu protegido contra remoção da tela.","Success")end
			if cn.mp then cn.mp:Disconnect()end
			cn.mp=RS.RenderStepped:Connect(function()
				if not st.menuProtOn then return end
				if MF and not MF.Parent and SG and SG.Parent then
					pcall(function()MF.Parent=SG end)
				end
				if MF and MF.Parent then
					local cam=W.CurrentCamera if not cam then return end
					local vSize,pos,size=cam.ViewportSize,MF.AbsolutePosition,MF.AbsoluteSize
					if pos.X+size.X<50 or pos.X>vSize.X-50 or pos.Y+size.Y<50 or pos.Y>vSize.Y-50 then
						MF.Position=UDim2.new(0.5,-245,0.5,-235)
					end
				end
			end)
		else
			if cn.mp then cn.mp:Disconnect()cn.mp=nil end
			if sNotif then sNotif("Proteção","Proteção Física do Menu desativada.","Info")end
		end
	end,"MenuProtection")

	local antiLagState,boostTriggerTime="IDLE",0
	cTog("⚡ Anti-Lag / FPS Booster",sPr,st.antiLagOn,function(s)
		st.antiLagOn=s HC.AntiLag=s saveC() antiLagState="IDLE"
		if cn.al then cn.al:Disconnect()cn.al=nil end
		if s then
			if sNotif then sNotif("Proteção","Auto-Anti-Lag ativado!","Success")end
			cn.al=RS.RenderStepped:Connect(function(dt)
				if not st.antiLagOn or not dt or dt<=0 then return end
				local fps,now=1/dt,tick()
				if antiLagState=="IDLE"and fps>=7 and fps<=10 then
					antiLagState="BOOSTED" boostTriggerTime=now applyBoostState(true)
				elseif antiLagState=="BOOSTED"and fps>12 and(now-boostTriggerTime>=5)then
					antiLagState="IDLE" applyBoostState(false)
				end
			end)
		else
			applyBoostState(false)
			if sNotif then sNotif("Proteção","Auto-Anti-Lag desativado.","Info")end
		end
	end,"AntiLag")

	-- Anti-Void de precisão: só resgata ao encostar/entrar na barra/quadrado de kill/void ou em queda livre profunda real
	local lSCf=nil
	local lastVoidRescueClock=0
	local voidPartsCache=setmetatable({},{__mode="k"})
	local voidTouchConns={}

	local function isVoidOrKillPart(part)
		if not part or not part:IsA("BasePart")then return false end
		if voidPartsCache[part]~=nil then return voidPartsCache[part]end
		local hit=false
		local nm=string.lower(tostring(part.Name or""))
		local pNm=part.Parent and string.lower(tostring(part.Parent.Name or""))or""
		local kw={"void","kill","killbrick","killpart","death","lava","acid","abyss","outofbounds","fallzone","dangerzone"}
		for _,k in ipairs(kw)do
			if string.find(nm,k,1,true)or string.find(pNm,k,1,true)then
				hit=true
				break
			end
		end
		if not hit then
			for _,ch in ipairs(part:GetChildren())do
				if ch:IsA("TouchTransmitter")then
					local cNm=string.lower(tostring(ch.Name or""))
					if string.find(cNm,"kill",1,true)or string.find(cNm,"void",1,true)or string.find(cNm,"death",1,true)then
						hit=true
						break
					end
				end
			end
		end
		voidPartsCache[part]=hit
		return hit
	end

	local function clearVoidTouchConns()
		for _,c in ipairs(voidTouchConns)do
			if c then pcall(function()c:Disconnect()end)end
		end
		table.clear(voidTouchConns)
	end

	local function findSafeVoidReturnCF(hrp,rp)
		if lSCf and lSCf.Position.Y>-3 then
			return lSCf+Vector3.new(0,3.5,0)
		end
		local sl=W:FindFirstChildWhichIsA("SpawnLocation",true)
		if sl then return sl.CFrame+Vector3.new(0,5,0)end
		if hrp then
			local cr=W:Raycast(Vector3.new(hrp.Position.X,400,hrp.Position.Z),Vector3.new(0,-800,0),rp)
			if cr and cr.Position and not isVoidOrKillPart(cr.Instance)then
				return CFrame.new(cr.Position+Vector3.new(0,5,0))
			end
		end
		return CFrame.new(0,45,0)
	end

	local function triggerVoidRescue(c,hrp,rp)
		if not st.avOn or not c or not hrp or not hrp.Parent then return end
		local now=tick()
		if (now-lastVoidRescueClock)<1.4 then return end
		lastVoidRescueClock=now
		local dest=findSafeVoidReturnCF(hrp,rp)
		pcall(function()
			hrp.AssemblyLinearVelocity=Vector3.new(0,0,0)
			hrp.AssemblyAngularVelocity=Vector3.new(0,0,0)
			hrp.CFrame=dest
		end)
		if sNotif then sNotif("🛡️","Salvo do Void!","Success")end
	end

	local function bindCharacterVoidTouch(c)
		clearVoidTouchConns()
		if not c then return end
		local hrp=c:FindFirstChild("HumanoidRootPart")or c:WaitForChild("HumanoidRootPart",5)
		if not hrp then return end
		local rp=RaycastParams.new()
		rp.FilterType=Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances={c}
		local tConn=hrp.Touched:Connect(function(hit)
			if not st.avOn or not hit then return end
			if hit:IsDescendantOf(c)then return end
			if isVoidOrKillPart(hit)then
				triggerVoidRescue(c,hrp,rp)
			end
		end)
		table.insert(voidTouchConns,tConn)
	end

	cTog("🌌 Anti-Void",sPr,st.avOn,function(s)
		st.avOn=s HC.AntiVoid=s saveC()
		if cn.av then cn.av:Disconnect()cn.av=nil end
		if cn.avChar then cn.avChar:Disconnect()cn.avChar=nil end
		clearVoidTouchConns()
		if s then
			local rp=RaycastParams.new()
			rp.FilterType=Enum.RaycastFilterType.Exclude
			if LP and LP.Character then bindCharacterVoidTouch(LP.Character)end
			cn.avChar=LP.CharacterAdded:Connect(function(newC)
				if st.avOn then bindCharacterVoidTouch(newC)end
			end)
			cn.av=RS.Heartbeat:Connect(function()
				if not st.avOn then return end
				local c=LP and LP.Character if not c then return end
				local h,hu=c:FindFirstChild("HumanoidRootPart"),c:FindFirstChildOfClass("Humanoid")
				if not h or not hu or hu.Health<=0 then return end
				rp.FilterDescendantsInstances={c}

				if hu.FloorMaterial~=Enum.Material.Air and h.Position.Y>-3 then
					local floorHit=W:Raycast(h.Position+Vector3.new(0,1,0),Vector3.new(0,-7,0),rp)
					if floorHit and floorHit.Instance and not isVoidOrKillPart(floorHit.Instance)then
						lSCf=h.CFrame
					end
				end

				local overlapParams=OverlapParams.new()
				overlapParams.FilterType=Enum.RaycastFilterType.Exclude
				overlapParams.FilterDescendantsInstances={c}
				local nearParts=W:GetPartBoundsInBox(h.CFrame,h.Size+Vector3.new(1.5,2.5,1.5),overlapParams)
				for _,np in ipairs(nearParts)do
					if isVoidOrKillPart(np)then
						triggerVoidRescue(c,h,rp)
						return
					end
				end

				if h.Position.Y<-75 and h.AssemblyLinearVelocity.Y<-25 then
					local deepCheck=W:Raycast(h.Position,Vector3.new(0,-250,0),rp)
					if not deepCheck or isVoidOrKillPart(deepCheck.Instance)then
						triggerVoidRescue(c,h,rp)
					end
				end
			end)
			if sNotif then sNotif("Anti-Void","Proteção Anti-Void calibrada ativada!","Success")end
		else
			if sNotif then sNotif("Anti-Void","Proteção Anti-Void desativada.","Info")end
		end
	end,"AntiVoid")

	cTog("🚫 Anti-AFK",sPr,st.aaOn,function(s)
		st.aaOn=s HC.AntiAfk=s saveC()
		if cn.aa then cn.aa:Disconnect()cn.aa=nil end
		if s then
			cn.aa=LP.Idled:Connect(function()pcall(function()VU:CaptureController()VU:ClickButton2(Vector2.new())end)end)
			if sNotif then sNotif("Anti-AFK","Anti-AFK ativado!","Success")end
		else
			if sNotif then sNotif("Anti-AFK","Anti-AFK desativado.","Info")end
		end
	end,"AntiAfk")

	cTog("🔄 Auto-Rejoin (Anti-Disconnect)",sPr,st.arOn,function(s)
		st.arOn=s HC.AutoRejoin=s saveC()
		if cn.ar then cn.ar:Disconnect()cn.ar=nil end
		if s then
			cn.ar=game:GetService("GuiService").ErrorMessageChanged:Connect(function()task.wait(1.5)if st.arOn then pcall(function()game:GetService("TeleportService"):Teleport(game.PlaceId,LP)end)end end)
			if sNotif then sNotif("Auto-Rejoin","Auto-Rejoin ativado!","Success")end
		else
			if sNotif then sNotif("Auto-Rejoin","Auto-Rejoin desativado.","Info")end
		end
	end,"AutoRejoin")

	local function cTBtn(n,mc,tc,ac,tk)
		local b=Instance.new("TextButton",sTh)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize=UDim2.new(1,0,0,40),Color3.fromRGB(42,42,48),"🎨 "..tostring(n or""),ac,Enum.Font.GothamBold,14
		Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
		local bSk=Instance.new("UIStroke",b)bSk.Color,bSk.Thickness,bSk.Transparency=ac,1,0.5
		local themeBusy=false
		b.MouseButton1Click:Connect(function()
			if themeBusy then return end
			themeBusy=true
			pcall(function()appT(mc,tc,ac,tk) if sNotif then sNotif("Tema","Tema "..tostring(n or"").." aplicado!","Success")end end)
			themeBusy=false
		end)
	end
	cTBtn("Orion",Color3.fromRGB(36,36,37),Color3.fromRGB(30,30,30),Color3.fromRGB(52,152,219),"Orion")
	cTBtn("Vampiro",Color3.fromRGB(20,10,10),Color3.fromRGB(15,5,5),Color3.fromRGB(220,50,50),"Vampiro")
	cTBtn("Tóxico",Color3.fromRGB(15,25,15),Color3.fromRGB(10,15,10),Color3.fromRGB(50,220,100),"Tóxico")
	cTBtn("Ametista",Color3.fromRGB(30,20,40),Color3.fromRGB(20,10,30),Color3.fromRGB(155,89,182),"Ametista")
	cTBtn("Ouro",Color3.fromRGB(40,35,20),Color3.fromRGB(30,25,10),Color3.fromRGB(241,196,15),"Ouro")
	cTBtn("Sakura",Color3.fromRGB(40,25,30),Color3.fromRGB(30,15,20),Color3.fromRGB(255,153,204),"Sakura")
	cTBtn("Neon",Color3.fromRGB(15,30,35),Color3.fromRGB(10,20,25),Color3.fromRGB(0,255,255),"Neon")
	cTBtn("Magma",Color3.fromRGB(40,20,10),Color3.fromRGB(30,10,5),Color3.fromRGB(230,126,34),"Magma")
	cTBtn("Cyberpunk",Color3.fromRGB(20,20,25),Color3.fromRGB(15,15,20),Color3.fromRGB(255,255,0),"Cyberpunk")
	cTBtn("Oceano",Color3.fromRGB(10,25,40),Color3.fromRGB(5,15,30),Color3.fromRGB(0,190,255),"Oceano")
	cTBtn("Inferno",Color3.fromRGB(25,5,5),Color3.fromRGB(15,0,0),Color3.fromRGB(255,80,0),"Inferno")
	cTBtn("Fantasma",Color3.fromRGB(45,45,50),Color3.fromRGB(35,35,40),Color3.fromRGB(220,220,230),"Fantasma")
	cTBtn("Floresta",Color3.fromRGB(15,30,15),Color3.fromRGB(10,20,10),Color3.fromRGB(100,255,100),"Floresta")
end

-- Alvo compartilhado entre Viewer e Combat & Aimbot
local sPly,disconnectedTarget,refreshAllPlayerLists

-- COMBAT & AIMBOT (Aimbot, Silent Aim + seletor idêntico)
do
	cST("🎯 CONFIGURAÇÃO DE COMBAT & AIMBOT",sDC)

	local focusBanner=Instance.new("TextLabel",sDC)
	focusBanner.Size,focusBanner.BackgroundColor3,focusBanner.Text,focusBanner.TextColor3,focusBanner.Font,focusBanner.TextSize,focusBanner.TextXAlignment=UDim2.new(1,0,0,30),Color3.fromRGB(32,32,38),"  📌 Parte selecionada: "..tostring(st.selectedAimPart or"Cabeça"),Color3.fromRGB(220,225,235),Enum.Font.GothamBold,12,Enum.TextXAlignment.Left
	Instance.new("UICorner",focusBanner).CornerRadius=UDim.new(0,6)
	local bannerStroke=Instance.new("UIStroke",focusBanner)bannerStroke.Color,bannerStroke.Thickness=CTh.A,1 table.insert(TE.Accs,bannerStroke)

	local partContainer=Instance.new("Frame",sDC)
	partContainer.Size,partContainer.BackgroundColor3=UDim2.new(1,0,0,140),Color3.fromRGB(30,30,35)
	Instance.new("UICorner",partContainer).CornerRadius=UDim.new(0,8)
	local containerStroke=Instance.new("UIStroke",partContainer)containerStroke.Color,containerStroke.Thickness=Color3.fromRGB(55,55,62),1

	local cPad=Instance.new("UIPadding",partContainer)
	cPad.PaddingTop,cPad.PaddingBottom,cPad.PaddingLeft,cPad.PaddingRight=UDim.new(0,8),UDim.new(0,8),UDim.new(0,8),UDim.new(0,8)

	local partGrid=Instance.new("UIGridLayout",partContainer)
	partGrid.CellSize,partGrid.CellPadding,partGrid.HorizontalAlignment,partGrid.FillDirectionMaxCells=UDim2.new(0.485,0,0,36),UDim2.new(0.03,0,0,8),Enum.HorizontalAlignment.Center,2

	local partsList={
		{n="Cabeça",ic="🧠"},
		{n="Tronco",ic="🛡️"},
		{n="Braço Esquerdo",ic="💪"},
		{n="Braço Direito",ic="💪"},
		{n="Perna Esquerda",ic="🦵"},
		{n="Perna Direita",ic="🦵"}
	}
	local partButtons={}
	syncAimPartVisuals=function()
		for pName,data in pairs(partButtons)do
			if data and data.Btn and data.Stroke then
				local isSel=(pName==st.selectedAimPart)
				data.Btn.BackgroundColor3=(isSel and CTh.A or Color3.fromRGB(46,46,53))
				data.Stroke.Color=(isSel and Color3.fromRGB(255,255,255)or CTh.A)
				data.Stroke.Thickness=(isSel and 1.5 or 1)
				data.Stroke.Transparency=(isSel and 0 or 0.65)
			end
		end
	end

	for _,item in ipairs(partsList)do
		local partName=item.n
		local active=(partName==st.selectedAimPart)
		local btn=Instance.new("TextButton",partContainer)
		btn.BackgroundColor3,btn.Text,btn.TextColor3,btn.Font,btn.TextSize=(active and CTh.A or Color3.fromRGB(46,46,53)),tostring(item.ic).."  "..tostring(partName),Color3.fromRGB(255,255,255),Enum.Font.GothamBold,11
		Instance.new("UICorner",btn).CornerRadius=UDim.new(0,6)
		local stroke=Instance.new("UIStroke",btn)
		stroke.Color,stroke.Thickness,stroke.Transparency=(active and Color3.fromRGB(255,255,255)or CTh.A),(active and 1.5 or 1),0.4
		local partBusy=false
		btn.MouseButton1Click:Connect(function()
			if partBusy then return end
			partBusy=true
			pcall(function()
				st.selectedAimPart=partName HC.AimPart=partName saveC()
				if focusBanner and focusBanner.Parent then focusBanner.Text="  📌 Parte selecionada: "..tostring(partName)end
				syncAimPartVisuals()
				if sNotif then sNotif("Aimbot","Foco alterado para: "..tostring(partName),"Info")end
			end)
			partBusy=false
		end)
		partButtons[partName]={Btn=btn,Stroke=stroke}
	end

	cST("👥 SELECIONAR ALVO (COMBAT & AIMBOT)",sDC)
	local DcTgtF=Instance.new("Frame",sDC)DcTgtF.Size,DcTgtF.BackgroundColor3=UDim2.new(1,0,0,50),Color3.fromRGB(35,35,40)
	Instance.new("UICorner",DcTgtF).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",DcTgtF).Color=Color3.fromRGB(60,60,65)
	local DcTarName=Instance.new("TextLabel",DcTgtF)DcTarName.Size,DcTarName.Position,DcTarName.BackgroundTransparency,DcTarName.Text,DcTarName.TextColor3,DcTarName.Font,DcTarName.TextSize,DcTarName.TextXAlignment=UDim2.new(0.4,0,1,0),UDim2.new(0,15,0,0),1,"Select Player",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,14,Enum.TextXAlignment.Left table.insert(TE.Txs,DcTarName)
	local DcSearchIcon=Instance.new("ImageLabel",DcTgtF)DcSearchIcon.Size,DcSearchIcon.Position,DcSearchIcon.BackgroundTransparency,DcSearchIcon.Image=UDim2.new(0,18,0,18),UDim2.new(1,-115,0.5,-9),1,"rbxassetid://6031094667"DcSearchIcon.ImageColor3=Color3.fromRGB(255,255,255)
	local DcSelText=Instance.new("TextLabel",DcTgtF)DcSelText.Size,DcSelText.Position,DcSelText.BackgroundTransparency,DcSelText.Text,DcSelText.TextColor3,DcSelText.Font,DcSelText.TextSize,DcSelText.TextXAlignment=UDim2.new(0,60,0,18),UDim2.new(1,-95,0.5,-9),1,"Selected",Color3.fromRGB(180,180,180),Enum.Font.Gotham,13,Enum.TextXAlignment.Left DcSelText.TextTruncate=Enum.TextTruncate.AtEnd table.insert(TE.Txs,DcSelText)
	local DcArrow=Instance.new("TextLabel",DcTgtF)DcArrow.Size,DcArrow.Position,DcArrow.BackgroundTransparency,DcArrow.Text,DcArrow.TextColor3,DcArrow.Font,DcArrow.TextSize=UDim2.new(0,18,0,18),UDim2.new(1,-25,0.5,-9),1,"▼",Color3.fromRGB(150,150,150),Enum.Font.GothamBold,12
	local DcTgtBtn=Instance.new("TextButton",DcTgtF)DcTgtBtn.Size,DcTgtBtn.BackgroundTransparency,DcTgtBtn.Text=UDim2.new(1,0,1,0),1,""

	local DcPLContainer=Instance.new("Frame",sDC)DcPLContainer.Size,DcPLContainer.BackgroundTransparency,DcPLContainer.Visible=UDim2.new(1,0,0,225),1,false
	local DcSBF=Instance.new("Frame",DcPLContainer)DcSBF.Size,DcSBF.BackgroundColor3=UDim2.new(1,0,0,35),Color3.fromRGB(30,30,35)Instance.new("UICorner",DcSBF).CornerRadius=UDim.new(0,6)
	local DcSIc=Instance.new("ImageLabel",DcSBF)DcSIc.Size,DcSIc.Position,DcSIc.BackgroundTransparency,DcSIc.Image=UDim2.new(0,18,0,18),UDim2.new(0,10,0.5,-9),1,"rbxassetid://6031094667"DcSIc.ImageColor3=Color3.fromRGB(255,255,255)
	local DcSInp=Instance.new("TextBox",DcSBF)DcSBF.Position,DcSInp.Size,DcSInp.Position,DcSInp.BackgroundTransparency,DcSInp.Text,DcSInp.PlaceholderText,DcSInp.TextColor3,DcSInp.Font,DcSInp.TextSize,DcSInp.TextXAlignment=UDim2.new(0,0,0,0),UDim2.new(1,-45,1,0),UDim2.new(0,35,0,0),1,"","Pesquisar jogador...",Color3.fromRGB(255,255,255),Enum.Font.Gotham,13,Enum.TextXAlignment.Left

	local DcPLF=Instance.new("ScrollingFrame",DcPLContainer)DcPLF.Size,DcPLF.Position,DcPLF.BackgroundColor3,DcPLF.BorderSizePixel,DcPLF.ScrollBarThickness=UDim2.new(1,0,1,-45),UDim2.new(0,0,0,45),Color3.fromRGB(30,30,35),0,4 Instance.new("UICorner",DcPLF).CornerRadius=UDim.new(0,6)
	local DcUIL=Instance.new("UIListLayout",DcPLF)DcUIL.Padding,DcUIL.HorizontalAlignment,DcUIL.SortOrder=UDim.new(0,6),Enum.HorizontalAlignment.Center,Enum.SortOrder.Name
	DcUIL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()if DcPLF and DcPLF.Parent and DcUIL then DcPLF.CanvasSize=UDim2.new(0,0,0,DcUIL.AbsoluteContentSize.Y+10)end end)

	do
		local dcDropBusy=false
		DcTgtBtn.MouseButton1Click:Connect(function()
			if dcDropBusy then return end
			dcDropBusy=true
			pcall(function()
				if DcPLContainer and DcArrow then
					DcPLContainer.Visible=not DcPLContainer.Visible
					DcArrow.Text=DcPLContainer.Visible and"▲"or"▼"
				end
			end)
			dcDropBusy=false
		end)
	end

	local function uDcPL()
		for _,child in ipairs(DcPLF:GetChildren())do
			if child:IsA("TextButton")then pcall(function()child:Destroy()end)end
		end
		local f=string.lower(tostring(DcSInp.Text or""))
		if disconnectedTarget then
			local p=disconnectedTarget
			local b=Instance.new("TextButton",DcPLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize,b.TextXAlignment=UDim2.new(1,-12,0,44),Color3.fromRGB(45,30,30),"              "..tostring(p.DisplayName or"Jogador"),Color3.fromRGB(240,240,240),Enum.Font.GothamBold,13,Enum.TextXAlignment.Left
			Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
			local stroke=Instance.new("UIStroke",b)stroke.Color,stroke.Thickness=Color3.fromRGB(255,60,60),1.5
			local subT=Instance.new("TextLabel",b)subT.Size,subT.Position,subT.BackgroundTransparency,subT.Text,subT.TextColor3,subT.Font,subT.TextSize,subT.TextXAlignment=UDim2.new(1,-45,0,15),UDim2.new(0,45,0,24),1,"@"..tostring(p.Name or"unknown"),Color3.fromRGB(200,150,150),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
			local avI=Instance.new("ImageLabel",b)avI.Size,avI.Position,avI.BackgroundTransparency,avI.BackgroundColor3=UDim2.new(0,32,0,32),UDim2.new(0,8,0.5,-16),1,Color3.fromRGB(30,30,35)Instance.new("UICorner",avI).CornerRadius=UDim.new(1,0)
			if p.UserId then task.spawn(function()pcall(function()local r=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if r and avI.Parent then avI.Image=r end end)end)end
			b.MouseButton1Click:Connect(function()pcall(function()disconnectedTarget=nil if refreshAllPlayerLists then refreshAllPlayerLists()end if sNotif then sNotif("Viewer","Jogador offline removido.","Info")end end)end)
		end
		for _,p in ipairs(P:GetPlayers())do
			if p~=LP and not isFriend(p)then
				local b=Instance.new("TextButton",DcPLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize,b.TextXAlignment=UDim2.new(1,-12,0,44),Color3.fromRGB(42,42,48),"              "..tostring(p.DisplayName or p.Name or""),Color3.fromRGB(240,240,240),Enum.Font.GothamBold,13,Enum.TextXAlignment.Left
				Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",b).Color=Color3.fromRGB(60,60,65)
				local subT=Instance.new("TextLabel",b)subT.Size,subT.Position,subT.BackgroundTransparency,subT.Text,subT.TextColor3,subT.Font,subT.TextSize,subT.TextXAlignment=UDim2.new(1,-45,0,15),UDim2.new(0,45,0,24),1,"@"..tostring(p.Name or""),Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
				local avI=Instance.new("ImageLabel",b)avI.Size,avI.Position,avI.BackgroundTransparency,avI.BackgroundColor3=UDim2.new(0,32,0,32),UDim2.new(0,8,0.5,-16),1,Color3.fromRGB(30,30,35)Instance.new("UICorner",avI).CornerRadius=UDim.new(1,0)
				if p.UserId then task.spawn(function()pcall(function()local r=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if r and avI.Parent then avI.Image=r end end)end)end
				b.MouseButton1Click:Connect(function()
					pcall(function()
						if sPly==p then sPly=nil DcSelText.Text="Selected" if sNotif then sNotif("Viewer","Jogador desmarcado.","Info")end
						else sPly=p disconnectedTarget=nil DcTarName.Text="Select Player" DcSelText.Text=tostring(p.DisplayName or p.Name or"") if sNotif then sNotif("Alvo","Selecionado: "..tostring(p.Name or""),"Info")end end
						if refreshAllPlayerLists then refreshAllPlayerLists()end
						DcPLContainer.Visible=false DcArrow.Text="▼"
					end)
				end)
				local pn,pd=string.lower(tostring(p.Name or"")),string.lower(tostring(p.DisplayName or p.Name or""))
				b.Visible=(f==""or string.find(pn,f)or string.find(pd,f))
			end
		end
	end
	DcSInp:GetPropertyChangedSignal("Text"):Connect(uDcPL)

	cST("⚔️ MODOS DE MIRA",sDC)
	cTog("🎯 Aimbot",sDC,st.aimbotOn,function(s)st.aimbotOn=s HC.Aimbot=s saveC() if sNotif then sNotif("Aimbot",s and("Aimbot ativado focando em: "..tostring(st.selectedAimPart or"Cabeça"))or"Aimbot desativado.",s and"Success"or"Info")end end,"Aimbot")
	cTog("👻 Silent Aim",sDC,st.silentAimOn,function(s)st.silentAimOn=s HC.SilentAim=s saveC() if sNotif then sNotif("Silent Aim",s and("Silent Aim ativado focando em: "..tostring(st.selectedAimPart or"Cabeça"))or"Silent Aim desativado.",s and"Success"or"Info")end end,"SilentAim")

	local function getTargetPartObject(char,partName)
		if not char or not char.Parent then return nil end
		if partName=="Cabeça"then return char:FindFirstChild("Head")
		elseif partName=="Tronco"then return char:FindFirstChild("HumanoidRootPart")or char:FindFirstChild("Torso")or char:FindFirstChild("UpperTorso")
		elseif partName=="Braço Esquerdo"then return char:FindFirstChild("LeftUpperArm")or char:FindFirstChild("Left Arm")or char:FindFirstChild("LeftHand")
		elseif partName=="Braço Direito"then return char:FindFirstChild("RightUpperArm")or char:FindFirstChild("Right Arm")or char:FindFirstChild("RightHand")
		elseif partName=="Perna Direita"then return char:FindFirstChild("RightUpperLeg")or char:FindFirstChild("Right Leg")or char:FindFirstChild("RightFoot")
		elseif partName=="Perna Esquerda"then return char:FindFirstChild("LeftUpperLeg")or char:FindFirstChild("Left Leg")or char:FindFirstChild("LeftFoot")end
		return char:FindFirstChild("Head")or char:FindFirstChild("HumanoidRootPart")
	end

	local function getTrueScreenCenter(cam)
		if not cam then return Vector2.new(0,0)end
		local vs=cam.ViewportSize
		return Vector2.new(vs.X*0.5,vs.Y*0.5)
	end

	local function getBestTarget()
		local cam=W.CurrentCamera if not cam then return nil end
		local centerScreen=getTrueScreenCenter(cam)
		if sPly and sPly.Parent and sPly.Character and not isFriend(sPly)then
			local hum=sPly.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health>0 then
				local selPart=getTargetPartObject(sPly.Character,st.selectedAimPart)
				if selPart then return selPart end
			end
		end
		local closestPart,shortestDist=nil,math.huge
		for _,p in ipairs(P:GetPlayers())do
			if p~=LP and p.Character and not isFriend(p)then
				local hum=p.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health>0 then
					local part=getTargetPartObject(p.Character,st.selectedAimPart)
					if part then
						local pos,onScreen=cam:WorldToViewportPoint(part.Position)
						if onScreen and pos.Z>0 then
							local dist=(Vector2.new(pos.X,pos.Y)-centerScreen).Magnitude
							if dist<shortestDist then shortestDist,closestPart=dist,part end
						end
					end
				end
			end
		end
		return closestPart
	end

	if cn.aimLoop then cn.aimLoop:Disconnect()end
	cn.aimLoop=RS.RenderStepped:Connect(function()
		if st.isFlinging then return end
		local cam=W.CurrentCamera
		if not cam then return end
		if st.aimbotOn then
			local target=getBestTarget()
			if target and target.Parent then
				cam.CFrame=CFrame.new(cam.CFrame.Position,target.Position)
			end
		end
	end)

	st.uDcPL=uDcPL
	st.syncDcTargetUI=function()
		if sPly and sPly.Parent then
			DcTarName.Text="Select Player"
			DcSelText.Text=tostring(sPly.DisplayName or sPly.Name or"")
		elseif not disconnectedTarget then
			DcSelText.Text="Selected"
		end
	end
end

-- Viewer e Loop isolados (única aba Viewer & Loop Players e única lista de jogadores)
do
	cST("👥 VIEWER & LOOP PLAYERS",sV)
	local uPL

	cTog("🛡️ Whitelist de Amigos",sV,st.wlOn,function(s)st.wlOn=s HC.Whitelist=s saveC() if refreshAllPlayerLists then refreshAllPlayerLists()end uESP() if sNotif then sNotif("Whitelist",s and"Whitelist de amigos ativada!"or"Whitelist de amigos desativada.",s and"Success"or"Info")end end,"Whitelist")

	local TgtF=Instance.new("Frame",sV)TgtF.Size,TgtF.BackgroundColor3=UDim2.new(1,0,0,50),Color3.fromRGB(35,35,40)
	Instance.new("UICorner",TgtF).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",TgtF).Color=Color3.fromRGB(60,60,65)
	local TarName=Instance.new("TextLabel",TgtF)TarName.Size,TarName.Position,TarName.BackgroundTransparency,TarName.Text,TarName.TextColor3,TarName.Font,TarName.TextSize,TarName.TextXAlignment=UDim2.new(0.4,0,1,0),UDim2.new(0,15,0,0),1,"Select Player",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,14,Enum.TextXAlignment.Left table.insert(TE.Txs,TarName)
	local SelectSearchIcon=Instance.new("ImageLabel",TgtF)SelectSearchIcon.Size,SelectSearchIcon.Position,SelectSearchIcon.BackgroundTransparency,SelectSearchIcon.Image=UDim2.new(0,18,0,18),UDim2.new(1,-115,0.5,-9),1,"rbxassetid://6031094667"SelectSearchIcon.ImageColor3=Color3.fromRGB(255,255,255)
	local SelText=Instance.new("TextLabel",TgtF)SelText.Size,SelText.Position,SelText.BackgroundTransparency,SelText.Text,SelText.TextColor3,SelText.Font,SelText.TextSize,SelText.TextXAlignment=UDim2.new(0,60,0,18),UDim2.new(1,-95,0.5,-9),1,"Selected",Color3.fromRGB(180,180,180),Enum.Font.Gotham,13,Enum.TextXAlignment.Left SelText.TextTruncate=Enum.TextTruncate.AtEnd table.insert(TE.Txs,SelText)
	local Arrow=Instance.new("TextLabel",TgtF)Arrow.Size,Arrow.Position,Arrow.BackgroundTransparency,Arrow.Text,Arrow.TextColor3,Arrow.Font,Arrow.TextSize=UDim2.new(0,18,0,18),UDim2.new(1,-25,0.5,-9),1,"▼",Color3.fromRGB(150,150,150),Enum.Font.GothamBold,12
	local TgtBtn=Instance.new("TextButton",TgtF)TgtBtn.Size,TgtBtn.BackgroundTransparency,TgtBtn.Text=UDim2.new(1,0,1,0),1,""

	local PLContainer=Instance.new("Frame",sV)PLContainer.Size,PLContainer.BackgroundTransparency,PLContainer.Visible=UDim2.new(1,0,0,225),1,false
	local SBF=Instance.new("Frame",PLContainer)SBF.Size,SBF.BackgroundColor3=UDim2.new(1,0,0,35),Color3.fromRGB(30,30,35)Instance.new("UICorner",SBF).CornerRadius=UDim.new(0,6)
	local SIc=Instance.new("ImageLabel",SBF)SIc.Size,SIc.Position,SIc.BackgroundTransparency,SIc.Image=UDim2.new(0,18,0,18),UDim2.new(0,10,0.5,-9),1,"rbxassetid://6031094667"SIc.ImageColor3=Color3.fromRGB(255,255,255)
	local SInp=Instance.new("TextBox",SBF)SInp.Size,SInp.Position,SInp.BackgroundTransparency,SInp.Text,SInp.PlaceholderText,SInp.TextColor3,SInp.Font,SInp.TextSize,SInp.TextXAlignment=UDim2.new(1,-45,1,0),UDim2.new(0,35,0,0),1,"","Pesquisar jogador...",Color3.fromRGB(255,255,255),Enum.Font.Gotham,13,Enum.TextXAlignment.Left

	local PLF=Instance.new("ScrollingFrame",PLContainer)PLF.Size,PLF.Position,PLF.BackgroundColor3,PLF.BorderSizePixel,PLF.ScrollBarThickness=UDim2.new(1,0,1,-45),UDim2.new(0,0,0,45),Color3.fromRGB(30,30,35),0,4 Instance.new("UICorner",PLF).CornerRadius=UDim.new(0,6)
	local UIL=Instance.new("UIListLayout",PLF)UIL.Padding,UIL.HorizontalAlignment,UIL.SortOrder=UDim.new(0,6),Enum.HorizontalAlignment.Center,Enum.SortOrder.Name
	UIL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()if PLF and PLF.Parent and UIL then PLF.CanvasSize=UDim2.new(0,0,0,UIL.AbsoluteContentSize.Y+10)end end)

	do
		local plDropBusy=false
		TgtBtn.MouseButton1Click:Connect(function()
			if plDropBusy then return end
			plDropBusy=true
			pcall(function()
				if PLContainer and Arrow then
					PLContainer.Visible=not PLContainer.Visible
					Arrow.Text=PLContainer.Visible and"▲"or"▼"
				end
			end)
			plDropBusy=false
		end)
	end

	-- Controle unificado e seguro do Loop Fling (sem duplicações, seguro contra NIL e trocas de alvo)
	local flingEntryCF,flingLastSafeCF,flingCamCF,flingCamType,flingCamSubject
	local flingSpinAngle,flingStrikePhase,lastTargetPos,lastActiveTarget=0,0,nil,nil
	local flingSpinForce,flingImpulseForce=nil,nil
	local flingSavedCollide={}
	local flingRayParams=RaycastParams.new()
	flingRayParams.FilterType=Enum.RaycastFilterType.Exclude
	local setFlingToggleVisual

	local function clearFlingBodyMovers(root)
		if flingSpinForce then pcall(function()flingSpinForce:Destroy()end)flingSpinForce=nil end
		if flingImpulseForce then pcall(function()flingImpulseForce:Destroy()end)flingImpulseForce=nil end
		if root and root.Parent then
			for _,ch in ipairs(root:GetChildren())do
				if ch:IsA("BodyAngularVelocity")or ch:IsA("BodyVelocity")or ch:IsA("AngularVelocity")or ch:IsA("LinearVelocity")then
					if ch.Name=="VortexFlingSpin"or ch.Name=="VortexFlingVel"then
						pcall(function()ch:Destroy()end)
					end
				end
			end
		end
	end

	local function ensureFlingBodyMovers(root)
		if not root or not root.Parent then return end
		if not flingSpinForce or not flingSpinForce.Parent then
			local bav=Instance.new("BodyAngularVelocity")
			bav.Name="VortexFlingSpin"
			bav.MaxTorque=Vector3.new(1e7,1e7,1e7)
			bav.P=1e6
			bav.AngularVelocity=Vector3.new(0,1200,0)
			bav.Parent=root
			flingSpinForce=bav
		end
		if not flingImpulseForce or not flingImpulseForce.Parent then
			local bv=Instance.new("BodyVelocity")
			bv.Name="VortexFlingVel"
			bv.MaxForce=Vector3.new(1e7,1e7,1e7)
			bv.P=1e6
			bv.Velocity=Vector3.zero
			bv.Parent=root
			flingImpulseForce=bv
		end
	end

	local function captureAndDisableCharCollisions(char)
		table.clear(flingSavedCollide)
		if not char then return end
		for _,part in ipairs(char:GetDescendants())do
			if part:IsA("BasePart")then
				flingSavedCollide[part]=part.CanCollide
				pcall(function()
					part.CanCollide=(part.Name=="HumanoidRootPart")
					part.Massless=false
				end)
			end
		end
	end

	local function restoreCharCollisions(char)
		if not char then return end
		for part,wasCollide in pairs(flingSavedCollide)do
			if part and part.Parent and part:IsA("BasePart")then
				pcall(function()
					part.CanCollide=(wasCollide==true)
				end)
			end
		end
		table.clear(flingSavedCollide)
	end

	local function isPosSafeFromVoid(cf)
		if not cf then return false end
		if cf.Position.Y<-28 then return false end
		local ray=W:Raycast(cf.Position+Vector3.new(0,3,0),Vector3.new(0,-35,0),flingRayParams)
		if not ray or not ray.Instance then return false end
		local pName=string.lower(tostring(ray.Instance.Name or""))
		if string.find(pName,"void",1,true)or string.find(pName,"kill",1,true)or string.find(pName,"lava",1,true)then
			return false
		end
		return true
	end

	local function resolveSafeReturnPos(hrp)
		if flingEntryCF and isPosSafeFromVoid(flingEntryCF)then
			return flingEntryCF
		end
		if flingLastSafeCF and isPosSafeFromVoid(flingLastSafeCF)then
			return flingLastSafeCF
		end
		if flingEntryCF and flingEntryCF.Position.Y>-28 then
			return flingEntryCF+Vector3.new(0,3.5,0)
		end
		local sl=W:FindFirstChildWhichIsA("SpawnLocation",true)
		if sl then return sl.CFrame+Vector3.new(0,5,0)end
		if hrp and hrp.Parent then
			local downRay=W:Raycast(Vector3.new(hrp.Position.X,300,hrp.Position.Z),Vector3.new(0,-600,0),flingRayParams)
			if downRay and downRay.Position then
				return CFrame.new(downRay.Position+Vector3.new(0,4.5,0))
			end
		end
		return CFrame.new(0,40,0)
	end

	local function stopFlingCompletely(resetStateFlag)
		if resetStateFlag~=false then
			st.isFlinging=false
		end
		if cn.fling then
			pcall(function()cn.fling:Disconnect()end)
			cn.fling=nil
		end

		local char=LP and LP.Character
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		local hum=char and char:FindFirstChildOfClass("Humanoid")

		clearFlingBodyMovers(hrp)
		restoreCharCollisions(char)

		if char then
			for _,part in ipairs(char:GetDescendants())do
				if part:IsA("BasePart")then
					pcall(function()
						part.AssemblyLinearVelocity=Vector3.zero
						part.AssemblyAngularVelocity=Vector3.zero
						part.RotVelocity=Vector3.zero
						part.Velocity=Vector3.zero
					end)
				end
			end
		end

		if hum then
			pcall(function()
				hum.PlatformStand=false
				hum.Sit=false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end)
		end

		local returnCF=resolveSafeReturnPos(hrp)
		if hrp and hrp.Parent and returnCF then
			pcall(function()
				hrp.CanCollide=true
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
				hrp.RotVelocity=Vector3.zero
				hrp.Velocity=Vector3.zero
				hrp.CFrame=returnCF
			end)
		end

		local cam=W.CurrentCamera
		if cam then
			pcall(function()
				if flingCamType then
					cam.CameraType=flingCamType
				elseif hum then
					cam.CameraType=Enum.CameraType.Custom
				end
				if flingCamSubject and flingCamSubject.Parent then
					cam.CameraSubject=flingCamSubject
				elseif hum then
					cam.CameraSubject=hum
				end
				if flingCamCF then
					cam.CFrame=flingCamCF
				end
			end)
		end

		flingEntryCF,flingLastSafeCF,flingCamCF,flingCamType,flingCamSubject=nil,nil,nil,nil,nil
		flingSpinAngle,flingStrikePhase,lastTargetPos,lastActiveTarget=0,0,nil,nil
	end

	local function resolveFlingTarget()
		local targetPlr=sPly
		if not targetPlr or not targetPlr.Parent or targetPlr==LP then
			return nil,nil,nil
		end
		if isFriend(targetPlr)then
			return nil,nil,nil
		end
		local tChar=targetPlr.Character
		if not tChar or not tChar.Parent then
			return nil,nil,nil
		end
		local tHum=tChar:FindFirstChildOfClass("Humanoid")
		local tRoot=tChar:FindFirstChild("HumanoidRootPart")or tChar:FindFirstChild("Torso")or tChar:FindFirstChild("UpperTorso")or tChar.PrimaryPart
		if not tRoot or not tRoot.Parent then
			return nil,nil,nil
		end
		if tHum and tHum.Health<=0 then
			return nil,nil,nil
		end
		return tRoot,tChar,tHum
	end

	local function syncFlingWithSelection()
		if not st.isFlinging then return end
		if not sPly or not sPly.Parent then
			lastTargetPos,lastActiveTarget=nil,nil
			stopFlingCompletely(true)
			if setFlingToggleVisual then pcall(setFlingToggleVisual,false)end
			if sNotif then sNotif("Fling","Alvo saiu ou ficou indisponível. Loop Fling encerrado.","Info")end
			return
		end
		if lastActiveTarget~=sPly then
			lastActiveTarget=sPly
			lastTargetPos=nil
			flingSpinAngle,flingStrikePhase=0,0
			local c=LP and LP.Character
			local hrp=c and c:FindFirstChild("HumanoidRootPart")
			if hrp then
				pcall(function()
					hrp.AssemblyLinearVelocity=Vector3.zero
					hrp.AssemblyAngularVelocity=Vector3.zero
				end)
			end
		end
	end

	uPL=function()
		for _,child in ipairs(PLF:GetChildren())do
			if child:IsA("TextButton")then pcall(function()child:Destroy()end)end
		end
		local f=string.lower(tostring(SInp.Text or""))
		if disconnectedTarget then
			local p=disconnectedTarget
			local b=Instance.new("TextButton",PLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize,b.TextXAlignment=UDim2.new(1,-12,0,44),Color3.fromRGB(45,30,30),"              "..tostring(p.DisplayName or"Jogador"),Color3.fromRGB(240,240,240),Enum.Font.GothamBold,13,Enum.TextXAlignment.Left
			Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
			local stroke=Instance.new("UIStroke",b)stroke.Color,stroke.Thickness=Color3.fromRGB(255,60,60),1.5
			local subT=Instance.new("TextLabel",b)subT.Size,subT.Position,subT.BackgroundTransparency,subT.Text,subT.TextColor3,subT.Font,subT.TextSize,subT.TextXAlignment=UDim2.new(1,-45,0,15),UDim2.new(0,45,0,24),1,"@"..tostring(p.Name or"unknown"),Color3.fromRGB(200,150,150),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
			local avI=Instance.new("ImageLabel",b)avI.Size,avI.Position,avI.BackgroundTransparency,avI.BackgroundColor3=UDim2.new(0,32,0,32),UDim2.new(0,8,0.5,-16),1,Color3.fromRGB(30,30,35)Instance.new("UICorner",avI).CornerRadius=UDim.new(1,0)
			if p.UserId then task.spawn(function()pcall(function()local r=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if r and avI.Parent then avI.Image=r end end)end)end
			b.MouseButton1Click:Connect(function()pcall(function()disconnectedTarget=nil if refreshAllPlayerLists then refreshAllPlayerLists()end if sNotif then sNotif("Viewer","Jogador offline removido.","Info")end end)end)
		end
		for _,p in ipairs(P:GetPlayers())do
			if p~=LP and not isFriend(p)then
				local b=Instance.new("TextButton",PLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize,b.TextXAlignment=UDim2.new(1,-12,0,44),Color3.fromRGB(42,42,48),"              "..tostring(p.DisplayName or p.Name or""),Color3.fromRGB(240,240,240),Enum.Font.GothamBold,13,Enum.TextXAlignment.Left
				Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",b).Color=Color3.fromRGB(60,60,65)
				local subT=Instance.new("TextLabel",b)subT.Size,subT.Position,subT.BackgroundTransparency,subT.Text,subT.TextColor3,subT.Font,subT.TextSize,subT.TextXAlignment=UDim2.new(1,-45,0,15),UDim2.new(0,45,0,24),1,"@"..tostring(p.Name or""),Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
				local avI=Instance.new("ImageLabel",b)avI.Size,avI.Position,avI.BackgroundTransparency,avI.BackgroundColor3=UDim2.new(0,32,0,32),UDim2.new(0,8,0.5,-16),1,Color3.fromRGB(30,30,35)Instance.new("UICorner",avI).CornerRadius=UDim.new(1,0)
				if p.UserId then task.spawn(function()pcall(function()local r=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if r and avI.Parent then avI.Image=r end end)end)end
				b.MouseButton1Click:Connect(function()
					pcall(function()
						if sPly==p then
							sPly=nil
							SelText.Text="Selected"
							if st.isFlinging then
								stopFlingCompletely(true)
								if setFlingToggleVisual then pcall(setFlingToggleVisual,false)end
							end
							if sNotif then sNotif("Viewer","Jogador desmarcado.","Info")end
						else
							sPly=p
							disconnectedTarget=nil
							TarName.Text="Select Player"
							SelText.Text=tostring(p.DisplayName or p.Name or"")
							if st.isFlinging then syncFlingWithSelection()end
							if sNotif then sNotif("Alvo","Selecionado: "..tostring(p.Name or""),"Info")end
						end
						if refreshAllPlayerLists then refreshAllPlayerLists()end
						PLContainer.Visible=false Arrow.Text="▼"
					end)
				end)
				local pn,pd=string.lower(tostring(p.Name or"")),string.lower(tostring(p.DisplayName or p.Name or""))
				b.Visible=(f==""or string.find(pn,f)or string.find(pd,f))
			end
		end
	end
	SInp:GetPropertyChangedSignal("Text"):Connect(uPL)

	refreshAllPlayerLists=function()
		uPL()
		if st.uDcPL then st.uDcPL()end
		if sPly and sPly.Parent then
			TarName.Text="Select Player"
			SelText.Text=tostring(sPly.DisplayName or sPly.Name or"")
		elseif not disconnectedTarget then
			SelText.Text="Selected"
		end
		if st.syncDcTargetUI then st.syncDcTargetUI()end
	end

	P.PlayerRemoving:Connect(function(p)
		if not p then return end
		if sPly==p then
			sPly=nil
			disconnectedTarget={Name=p.Name,DisplayName=p.DisplayName,UserId=p.UserId}
			if st.isFlinging then
				stopFlingCompletely(true)
				if setFlingToggleVisual then pcall(setFlingToggleVisual,false)end
			end
		end
		if st.aLH then st.aLH(p,"EXIT")end
		if refreshAllPlayerLists then refreshAllPlayerLists()end
	end)
	P.PlayerAdded:Connect(function(p)
		if not p then return end
		if disconnectedTarget and p.Name==disconnectedTarget.Name then disconnectedTarget=nil end
		if st.aLH then st.aLH(p,"JOIN")end
		if refreshAllPlayerLists then refreshAllPlayerLists()end
	end)

	refreshAllPlayerLists()

	-- Sistema ULTRA MEGA PRO MAX de Loop Fling integrado à lista do Viewer & Loop Players
	cST("💀 LOOP DEATH",sV)
	setFlingToggleVisual=cTog("🌪️ Loop <font color='#39FF14'><b>Fling</b></font>",sV,false,function(s)
		if s then
			if st.isFlinging then
				stopFlingCompletely(false)
			end
			if not sPly or not sPly.Parent then
				st.isFlinging=false
				if disconnectedTarget then
					if sNotif then sNotif("Aviso","O jogador selecionado desconectou. Selecione um alvo online!","Error")end
				else
					if sNotif then sNotif("Aviso","Selecione um jogador primeiro!","Error")end
				end
				return false
			end

			st.isFlinging=true
			lastActiveTarget=sPly

			local c=LP and LP.Character
			local hrp=c and c:FindFirstChild("HumanoidRootPart")
			local hum=c and c:FindFirstChildOfClass("Humanoid")
			local cam=W.CurrentCamera

			if hrp then
				flingEntryCF=hrp.CFrame
				if isPosSafeFromVoid(hrp.CFrame)then
					flingLastSafeCF=hrp.CFrame
				end
				ensureFlingBodyMovers(hrp)
			end
			if c then
				captureAndDisableCharCollisions(c)
			end
			if cam then
				flingCamCF=cam.CFrame
				flingCamType=cam.CameraType
				flingCamSubject=cam.CameraSubject or hum
				pcall(function()cam.CameraType=Enum.CameraType.Scriptable end)
			end

			flingSpinAngle,flingStrikePhase,lastTargetPos=0,0,nil

			cn.fling=RS.Heartbeat:Connect(function(dt)
				if not st.isFlinging then return end
				syncFlingWithSelection()
				if not st.isFlinging then return end

				local char=LP and LP.Character
				local myHrp=char and char:FindFirstChild("HumanoidRootPart")
				local myHum=char and char:FindFirstChildOfClass("Humanoid")
				if not char or not myHrp or not myHrp.Parent or not myHum or myHum.Health<=0 then
					lastTargetPos=nil
					return
				end

				flingRayParams.FilterDescendantsInstances={char}

				if myHum.FloorMaterial~=Enum.Material.Air and isPosSafeFromVoid(myHrp.CFrame)then
					flingLastSafeCF=myHrp.CFrame
				end

				-- Proteção anti-void durante o fling
				if myHrp.Position.Y<-32 or myHrp.AssemblyLinearVelocity.Y<-115 then
					local safeCF=resolveSafeReturnPos(myHrp)
					pcall(function()
						if flingImpulseForce and flingImpulseForce.Parent then flingImpulseForce.Velocity=Vector3.zero end
						myHrp.AssemblyLinearVelocity=Vector3.zero
						myHrp.AssemblyAngularVelocity=Vector3.zero
						myHrp.RotVelocity=Vector3.zero
						myHrp.CFrame=safeCF
					end)
					return
				end

				local tRoot,tChar,tHum=resolveFlingTarget()
				if not tRoot or not tChar then
					lastTargetPos=nil
					clearFlingBodyMovers(myHrp)
					pcall(function()
						myHrp.AssemblyLinearVelocity=Vector3.zero
						myHrp.AssemblyAngularVelocity=Vector3.zero
						myHrp.RotVelocity=Vector3.zero
					end)
					return
				end

				flingRayParams.FilterDescendantsInstances={char,tChar}
				ensureFlingBodyMovers(myHrp)

				local safeDt=math.clamp(dt or 0.016,0.001,0.08)
				local curTPos=tRoot.Position
				local curTVel=tRoot.AssemblyLinearVelocity
				if curTVel.Magnitude<0.5 and lastTargetPos then
					curTVel=(curTPos-lastTargetPos)/safeDt
				end
				lastTargetPos=curTPos

				-- Antecipação de movimento + órbita agressiva de impacto rápido no alvo
				local leadTime=(tHum and tHum.Sit)and 0.12 or 0.06
				local aimPoint=curTPos+(curTVel*leadTime)

				flingSpinAngle=(flingSpinAngle+(safeDt*68))%(math.pi*2)
				flingStrikePhase=(flingStrikePhase+(safeDt*28))%(math.pi*2)

				local radialOsc=0.45+(math.abs(math.sin(flingStrikePhase))*0.95)
				local offsetVec=Vector3.new(
					math.cos(flingSpinAngle)*radialOsc,
					math.sin(flingStrikePhase)*0.65,
					math.sin(flingSpinAngle)*radialOsc
				)
				local strikeCF=CFrame.new(aimPoint+offsetVec,aimPoint)*CFrame.Angles(flingSpinAngle*1.2,flingSpinAngle*1.8,flingSpinAngle)

				local tangentDir=Vector3.new(-math.sin(flingSpinAngle),0,math.cos(flingSpinAngle))
				local launchVel=Vector3.new(
					(curTVel.X*1.8)+(tangentDir.X*5500)+math.cos(flingSpinAngle)*2500,
					math.max(220,(curTVel.Y*1.4)+180),
					(curTVel.Z*1.8)+(tangentDir.Z*5500)+math.sin(flingSpinAngle)*2500
				)
				local highSpin=Vector3.new(120000,120000,120000)

				pcall(function()
					myHrp.CanCollide=true
					myHrp.CFrame=strikeCF
					if flingSpinForce and flingSpinForce.Parent then
						flingSpinForce.AngularVelocity=highSpin
					end
					if flingImpulseForce and flingImpulseForce.Parent then
						flingImpulseForce.Velocity=launchVel
					end
					myHrp.AssemblyLinearVelocity=launchVel
					myHrp.AssemblyAngularVelocity=highSpin
					myHrp.RotVelocity=highSpin
				end)

				local activeCam=W.CurrentCamera
				if activeCam then
					pcall(function()
						if activeCam.CameraType~=Enum.CameraType.Scriptable then
							activeCam.CameraType=Enum.CameraType.Scriptable
						end
						local camPos=aimPoint+Vector3.new(0,8,13.5)
						local desiredCamCF=CFrame.lookAt(camPos,aimPoint)
						activeCam.CFrame=activeCam.CFrame:Lerp(desiredCamCF,math.clamp(safeDt*16,0,1))
					end)
				end
			end)
			if sNotif then sNotif("Fling","Loop Fling ativado!","Success")end
		else
			stopFlingCompletely(true)
			if sNotif then sNotif("Fling","Loop Fling desativado e local restaurado!","Info")end
		end
	end,nil)

	cST("⚙️ AÇÕES",sV)
	local function cAB(n,p,cb)
		local B=Instance.new("TextButton",p)B.Size,B.BackgroundColor3,B.Text,B.TextColor3,B.Font,B.TextSize=UDim2.new(1,0,0,38),Color3.fromRGB(42,42,48),tostring(n or""),Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13
		Instance.new("UICorner",B).CornerRadius=UDim.new(0,8)
		local bSk=Instance.new("UIStroke",B)bSk.Color,bSk.Thickness,bSk.Transparency=Color3.fromRGB(64,64,74),1,0.5
		local actBusy=false
		B.MouseButton1Click:Connect(function()
			if actBusy then return end
			actBusy=true
			if sPly and sPly.Parent and type(cb)=="function"then
				pcall(cb,sPly)
			else
				if sNotif then sNotif("Aviso","Selecione um jogador na lista acima primeiro!","Error")end
			end
			actBusy=false
		end)
	end
	cAB("🚀 Teleport",sV,function(t)
		local tRoot=t and t.Character and (t.Character:FindFirstChild("HumanoidRootPart")or t.Character:FindFirstChild("Torso")or t.Character:FindFirstChild("UpperTorso"))
		local myHrp=LP and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if tRoot and myHrp then
			pcall(function()
				myHrp.AssemblyLinearVelocity=Vector3.zero
				myHrp.AssemblyAngularVelocity=Vector3.zero
				myHrp.CFrame=tRoot.CFrame*CFrame.new(0,0.5,2.5)
			end)
			if sNotif then sNotif("Teleport","Teleportado!","Success")end
		else
			if sNotif then sNotif("Aviso","Alvo ou personagem indisponível no momento.","Error")end
		end
	end)
	cTog("👁️ View (Spectate)",sV,false,function(s)
		local cam=W.CurrentCamera
		if s then
			if not sPly or not sPly.Parent or not sPly.Character or not sPly.Character:FindFirstChild("Humanoid")then
				if sNotif then sNotif("Aviso","Selecione um jogador válido para assistir!","Error")end
				return false
			end
			if cam then
				pcall(function()cam.CameraSubject=sPly.Character.Humanoid end)
			end
			if sNotif then sNotif("View","Assistindo","Info")end
		else
			local myHum=LP and LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			if cam and myHum then
				pcall(function()cam.CameraSubject=myHum end)
			end
			if sNotif then sNotif("View","Câmera restaurada.","Info")end
		end
	end,nil)
	cTog("🔁 Loopgoto",sV,false,function(s)
		if s then
			if not sPly then
				if sNotif then sNotif("Aviso","Selecione um jogador!","Error")end
				return false
			end
			if cn.lg then cn.lg:Disconnect()cn.lg=nil end
			cn.lg=RS.Heartbeat:Connect(function()
				local tRoot=sPly and sPly.Parent and sPly.Character and sPly.Character:FindFirstChild("HumanoidRootPart")
				local myHrp=LP and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				if tRoot and myHrp then
					pcall(function()
						myHrp.AssemblyLinearVelocity=Vector3.zero
						myHrp.AssemblyAngularVelocity=Vector3.zero
						myHrp.CFrame=tRoot.CFrame*CFrame.new(0,0,3)
					end)
				end
			end)
			if sNotif then sNotif("Loopgoto","Loopgoto ativado!","Success")end
		else
			if cn.lg then cn.lg:Disconnect()cn.lg=nil end
			if sNotif then sNotif("Loopgoto","Loopgoto desativado.","Info")end
		end
	end,nil)
	cTog("🏃 Follow Player",sV,false,function(s)
		if s then
			if not sPly then
				if sNotif then sNotif("Aviso","Selecione um jogador!","Error")end
				return false
			end
			if cn.flw then cn.flw:Disconnect()cn.flw=nil end
			cn.flw=RS.Heartbeat:Connect(function()
				local tRoot=sPly and sPly.Parent and sPly.Character and sPly.Character:FindFirstChild("HumanoidRootPart")
				local myHum=LP and LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
				if tRoot and myHum and myHum.Health>0 then
					pcall(function()myHum:MoveTo(tRoot.Position)end)
				end
			end)
			if sNotif then sNotif("Follow Player","Seguindo jogador!","Success")end
		else
			if cn.flw then cn.flw:Disconnect()cn.flw=nil end
			if sNotif then sNotif("Follow Player","Seguir jogador desativado.","Info")end
		end
	end,nil)

	local hpOrigCF
	cTog("🐶 Headpet",sV,false,function(s)
		if s then
			if not sPly then
				if sNotif then sNotif("Aviso","Selecione um jogador!","Error")end
				return false
			end
			local c=LP and LP.Character
			if c and c:FindFirstChild("HumanoidRootPart")then
				hpOrigCF=c.HumanoidRootPart.CFrame
			end
			if cn.hp then cn.hp:Disconnect()cn.hp=nil end
			cn.hp=RS.RenderStepped:Connect(function()
				local tHead=sPly and sPly.Parent and sPly.Character and sPly.Character:FindFirstChild("Head")
				local myHrp=LP and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				local myHum=LP and LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
				if tHead and myHrp and myHum then
					pcall(function()
						myHum.PlatformStand=true
						myHrp.CFrame=tHead.CFrame*CFrame.new(0,1.15,0)
						myHrp.AssemblyLinearVelocity,myHrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
					end)
				end
			end)
			if sNotif then sNotif("Headpet","Ativado!","Success")end
		else
			if cn.hp then cn.hp:Disconnect()cn.hp=nil end
			if LP and LP.Character then
				local hum=LP.Character:FindFirstChildOfClass("Humanoid")
				if hum then pcall(function()hum.PlatformStand=false end)end
			end
			if hpOrigCF and LP and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")then
				pcall(function()
					LP.Character.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
					LP.Character.HumanoidRootPart.AssemblyAngularVelocity=Vector3.zero
					LP.Character.HumanoidRootPart.CFrame=hpOrigCF
				end)
			end
			hpOrigCF=nil
			if sNotif then sNotif("Headpet","Desativado.","Info")end
		end
	end,nil)

	cAB("📋 Copiar Username",sV,function(t)if typeof(setclipboard)=="function"then pcall(function()setclipboard(tostring(t.Name or""))end)if sNotif then sNotif("Copiado","Username copiado!","Success")end end end)
	cAB("📋 Copiar ID",sV,function(t)if typeof(setclipboard)=="function"then pcall(function()setclipboard(tostring(t.UserId or""))end)if sNotif then sNotif("Copiado","ID copiado!","Success")end end end)
	cAB("📋 Copiar Name",sV,function(t)if typeof(setclipboard)=="function"then pcall(function()setclipboard(tostring(t.DisplayName or""))end)if sNotif then sNotif("Copiado","Display Name copiado!","Success")end end end)
end

-- Auto-Save periódico de segurança (a cada 15s) para garantir persistência total
task.spawn(function()
	while task.wait(15)do
		if not SG or not SG.Parent then break end
		HC.MenuProtection=st.menuProtOn
		HC.AntiFling=st.afOn
		HC.AntiVoid=st.avOn
		HC.AntiAfk=st.aaOn
		HC.AutoRejoin=st.arOn
		HC.AntiLag=st.antiLagOn
		HC.PlayerMods=st.pmOn
		HC.Aimbot=st.aimbotOn
		HC.SilentAim=st.silentAimOn
		HC.AimPart=st.selectedAimPart
		saveC()
	end
end)

task.spawn(function()
	if not LP.Character then LP.CharacterAdded:Wait()end
	task.wait(0.35)
	local sT=HC.SelectedTheme
	if sT=="Vampiro"then appT(Color3.fromRGB(20,10,10),Color3.fromRGB(15,5,5),Color3.fromRGB(220,50,50),"Vampiro")
	elseif sT=="Tóxico"then appT(Color3.fromRGB(15,25,15),Color3.fromRGB(10,15,10),Color3.fromRGB(50,220,100),"Tóxico")
	elseif sT=="Ametista"then appT(Color3.fromRGB(30,20,40),Color3.fromRGB(20,10,30),Color3.fromRGB(155,89,182),"Ametista")
	elseif sT=="Ouro"then appT(Color3.fromRGB(40,35,20),Color3.fromRGB(30,25,10),Color3.fromRGB(241,196,15),"Ouro")
	elseif sT=="Sakura"then appT(Color3.fromRGB(40,25,30),Color3.fromRGB(30,15,20),Color3.fromRGB(255,153,204),"Sakura")
	elseif sT=="Neon"then appT(Color3.fromRGB(15,30,35),Color3.fromRGB(10,20,25),Color3.fromRGB(0,255,255),"Neon")
	elseif sT=="Magma"then appT(Color3.fromRGB(40,20,10),Color3.fromRGB(30,10,5),Color3.fromRGB(230,126,34),"Magma")
	elseif sT=="Cyberpunk"then appT(Color3.fromRGB(20,20,25),Color3.fromRGB(15,15,20),Color3.fromRGB(255,255,0),"Cyberpunk")
	elseif sT=="Oceano"then appT(Color3.fromRGB(10,25,40),Color3.fromRGB(5,15,30),Color3.fromRGB(0,190,255),"Oceano")
	elseif sT=="Inferno"then appT(Color3.fromRGB(25,5,5),Color3.fromRGB(15,0,0),Color3.fromRGB(255,80,0),"Inferno")
	elseif sT=="Fantasma"then appT(Color3.fromRGB(45,45,50),Color3.fromRGB(35,35,40),Color3.fromRGB(220,220,230),"Fantasma")
	elseif sT=="Floresta"then appT(Color3.fromRGB(15,30,15),Color3.fromRGB(10,20,10),Color3.fromRGB(100,255,100),"Floresta")
	else appT(Color3.fromRGB(36,36,37),Color3.fromRGB(30,30,30),Color3.fromRGB(52,152,219),"Orion")end

	for _,iF in pairs(TE.IC)do pcall(function()iF()end)end
	if st.menuProtOn and not cn.mp then
		HC.MenuProtection=true
		saveC()
	end
	uLig()
end)
