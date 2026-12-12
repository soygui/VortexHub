local CG,P,L,W,TS,UIS,RS,VU,PPS,HS=game:GetService("CoreGui"),game:GetService("Players"),game:GetService("Lighting"),game:GetService("Workspace"),game:GetService("TweenService"),game:GetService("UserInputService"),game:GetService("RunService"),game:GetService("VirtualUser"),game:GetService("ProximityPromptService"),game:GetService("HttpService")
local LP=P.LocalPlayer
local TP=(gethui and gethui())or CG
if TP:FindFirstChild("VortexGraphicsHub")then TP.VortexGraphicsHub:Destroy()end

local SFName="VortexHub_Config.json"
local HC={
	Shaders=false,FpsBoost=false,WallBlur=true,Fog=false,MotionBlur=false,
	Fullbright=false,PlayerLight=false,AutoTime=false,RandomRain=false,
	ESPPlayer=false,ESPNPC=false,DangerESP=false,TeleportTool=false,
	InstantInteract=false,PlayerMods=false,NoCooldown=false,InfJump=false,
	Noclip=false,WalkSpeed=16,JumpPower=50,FOV=70,AntiFling=false,
	MenuProtection=true,AntiVoid=false,AntiAfk=false,AutoRejoin=false,
	Notifications=true,SelectedTheme="Orion",Whitelist=true,HealthThreshold=60,
	AutoHeal=false,AutoCollectPotion=false,AntiLag=false,
	LoopExplosion=false,AntiEffect=false,ESPMaxDistance=1000,Aimbot=false,
	SilentAim=false,AimPart="Cabeça",AntiStatue=true,
	MoaiAntiJump=true,MoaiMaxDistance=50
}

local function saveC()
	pcall(function()
		if writefile then
			writefile(SFName,HS:JSONEncode(HC))
		end
	end)
end

local function loadC()
	if readfile and isfile and isfile(SFName)then
		local s,d=pcall(function()return HS:JSONDecode(readfile(SFName))end)
		if s and type(d)=="table"then
			for k,v in pairs(d)do
				if HC[k]~=nil then HC[k]=v end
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
	mpOn=HC.MenuProtection,avOn=HC.AntiVoid,aaOn=HC.AntiAfk,arOn=HC.AutoRejoin,
	jelOn=HC.Notifications,wlOn=HC.Whitelist,healthThresholdPct=HC.HealthThreshold,
	autoHealOn=HC.AutoHeal,autoCollectPotionOn=HC.AutoCollectPotion,antiLagOn=HC.AntiLag,
	loopExplosionOn=HC.LoopExplosion,antiEffectOn=HC.AntiEffect,
	espMaxDistance=HC.ESPMaxDistance,aimbotOn=HC.Aimbot,silentAimOn=HC.SilentAim,
	selectedAimPart=HC.AimPart,antiStatueOn=HC.AntiStatue,
	moaiAntiJumpOn=HC.MoaiAntiJump,moaiMaxDist=HC.MoaiMaxDistance,pDead=false
}

local cn={}
local ECol={PName="#00FFFF",PHP="#32FF32",PDist="#FFAA00",NName="#FF4444",NHP="#32FF32",NDist="#FFAA00"}
local tNPC,tPly,tDNPC={},{},{}
local OL={GS=L.GlobalShadows,B=L.Brightness,EDS=L.EnvironmentDiffuseScale,ESS=L.EnvironmentSpecularScale,FS=L.FogStart,FE=L.FogEnd,FC=L.FogColor,CT=L.ClockTime,A=L.Ambient,OA=L.OutdoorAmbient,T=L.Technology,SS=L.ShadowSoftness}

local function clrCE()
	for _,v in pairs(L:GetChildren())do
		if v.Name:match("Vortex")and v.Name~="VortexMotionBlur"and v.Name~="VortexWallBlur"and v.Name~="VortexDeathFade"then
			pcall(function()v:Destroy()end)
		end
	end
end

local dF=L:FindFirstChild("VortexDeathFade")
if not dF then dF=Instance.new("ColorCorrectionEffect",L)dF.Name="VortexDeathFade"dF.Brightness=0 dF.Contrast=0 end

local fCache={}
local function isLoopFriendRestricted(plr)
	if not st.wlOn then return false end
	if not plr or plr==LP then return false end
	if fCache[plr.UserId]~=nil then return fCache[plr.UserId]end
	local suc,res=pcall(function()return LP:IsFriendsWith(plr.UserId)end)
	if suc then fCache[plr.UserId]=res return res end
	return false
end

local sNotif

-- Sistema Anti-Estátua + Detecção de Spawn do Moai e Peso Anti-Pulo por Distância em Studs
local activeStatues={}
local statueCount=0
local lastSafeHp=100

local moaiItems={}
local moaiCount=0
local savedPartProps=setmetatable({},{__mode="k"})
local isHeavyApplied=false
local lastJumpBlockTick=0
local wasMoaiSpawned=false

local function isMoaiItem(obj)
	if not obj or not obj.Parent or not obj:IsDescendantOf(W)then return false end
	if LP.Character and(obj==LP.Character or obj:IsDescendantOf(LP.Character))then return false end
	local bp=LP:FindFirstChild("Backpack")
	if bp and(obj==bp or obj:IsDescendantOf(bp))then return false end
	local n=string.lower(obj.Name)
	if string.find(n,"moai")or string.find(n,"moyai")then
		return true
	end
	if obj:IsA("Tool")then
		local tt=string.lower(tostring(obj.ToolTip or ""))
		if string.find(tt,"moai")or string.find(tt,"moyai")then
			return true
		end
	end
	return false
end

local function getMoaiAnchorPosition(obj)
	if not obj or not obj.Parent or not obj:IsDescendantOf(W)then return nil end
	if obj:IsA("BasePart")then
		return obj.Position
	elseif obj:IsA("Tool")then
		local h=obj:FindFirstChild("Handle")
		if h and h:IsA("BasePart")then return h.Position end
		local p=obj:FindFirstChildWhichIsA("BasePart",true)
		return p and p.Position or nil
	elseif obj:IsA("Model")then
		if obj.PrimaryPart then return obj.PrimaryPart.Position end
		local p=obj:FindFirstChildWhichIsA("BasePart",true)
		return p and p.Position or nil
	end
	local p=obj:FindFirstChildWhichIsA("BasePart",true)
	return p and p.Position or nil
end

local function registerMoai(obj)
	if isMoaiItem(obj)and not moaiItems[obj]then
		moaiItems[obj]=true
		moaiCount+=1
		if st.moaiAntiJumpOn and not wasMoaiSpawned then
			wasMoaiSpawned=true
			if sNotif then
				sNotif("🗿 Moai Detectado","Moai nasceu no Workspace! Peso anti-pulo ativo perto dele.","Info")
			end
		end
	end
end

local function unregisterMoai(obj)
	if moaiItems[obj]then
		moaiItems[obj]=nil
		moaiCount=math.max(0,moaiCount-1)
		if moaiCount<=0 then
			wasMoaiSpawned=false
		end
	end
end

local function scanWorkspaceForMoai()
	table.clear(moaiItems)
	moaiCount=0
	for _,obj in ipairs(W:GetDescendants())do
		registerMoai(obj)
	end
end

local function getNearestMoaiDistance(hrpPos)
	if not hrpPos or moaiCount<=0 then return nil end
	local bestDist=math.huge
	for obj in pairs(moaiItems)do
		if obj and obj.Parent and obj:IsDescendantOf(W)then
			local pos=getMoaiAnchorPosition(obj)
			if pos then
				local d=(hrpPos-pos).Magnitude
				if d<bestDist then bestDist=d end
			end
		else
			unregisterMoai(obj)
		end
	end
	return bestDist<math.huge and bestDist or nil
end

local function setCharacterHeavyState(char,hum,hrp,enableHeavy)
	if not char or not hum or not hrp then return end
	if enableHeavy then
		for _,part in ipairs(char:GetDescendants())do
			if part:IsA("BasePart")then
				if not savedPartProps[part]then
					savedPartProps[part]={
						CustomPhysicalProperties=part.CustomPhysicalProperties
					}
				end
				-- Alta densidade para deixar o personagem pesado contra impulsos/pulos
				pcall(function()
					part.CustomPhysicalProperties=PhysicalProperties.new(35,0.8,0,100,1)
				end)
			end
		end
		-- Reduz velocidade vertical ascendente quando perto do Moai para cortar pulo forçado
		if hrp.AssemblyLinearVelocity.Y>2 then
			hrp.AssemblyLinearVelocity=Vector3.new(hrp.AssemblyLinearVelocity.X,math.min(hrp.AssemblyLinearVelocity.Y*0.25,2),hrp.AssemblyLinearVelocity.Z)
		end
		if not st.pmOn then
			pcall(function()
				hum.UseJumpPower=true
				if hum.JumpPower>0 then hum.JumpPower=0 end
			end)
		end
		isHeavyApplied=true
	elseif isHeavyApplied then
		for part,props in pairs(savedPartProps)do
			if part and part.Parent then
				pcall(function()
					part.CustomPhysicalProperties=props.CustomPhysicalProperties
				end)
			end
		end
		table.clear(savedPartProps)
		if not st.pmOn then
			pcall(function()
				hum.UseJumpPower=true
				hum.JumpPower=st.pJmp or 50
			end)
		end
		isHeavyApplied=false
	end
end

local function isMoaiOrStatueObj(obj)
	if not obj or not obj.Parent then return false end
	if not obj:IsDescendantOf(W)then return false end
	if not(obj:IsA("Model")or obj:IsA("BasePart")or obj:IsA("Tool"))then return false end
	local n=string.lower(obj.Name)
	if string.find(n,"moai")or string.find(n,"moyai")or string.find(n,"statue")or string.find(n,"estátua")or string.find(n,"estatua")then
		return true
	end
	if obj:IsA("Tool")then
		local tt=string.lower(tostring(obj.ToolTip or ""))
		if string.find(tt,"moai")or string.find(tt,"moyai")then
			return true
		end
	end
	return false
end

local function registerStatue(obj)
	if isMoaiOrStatueObj(obj)and not activeStatues[obj]then
		activeStatues[obj]=true
		statueCount+=1
	end
end

local function unregisterStatue(obj)
	if activeStatues[obj]then
		activeStatues[obj]=nil
		statueCount=math.max(0,statueCount-1)
	end
end

local function scanWorkspaceForStatues()
	table.clear(activeStatues)
	statueCount=0
	for _,obj in ipairs(W:GetDescendants())do
		registerStatue(obj)
	end
end

local function hasLiveStatueInWorkspace()
	if statueCount<=0 then return false end
	for obj in pairs(activeStatues)do
		if obj and obj.Parent and obj:IsDescendantOf(W)then
			return true
		else
			unregisterStatue(obj)
		end
	end
	return false
end

local function clearStatueScreenImages()
	local pGui=LP:FindFirstChildOfClass("PlayerGui")
	if not pGui then return end
	for _,guiObj in ipairs(pGui:GetDescendants())do
		if guiObj and guiObj.Parent then
			local gn=string.lower(guiObj.Name)
			local isStatueGuiName=string.find(gn,"moai")
				or string.find(gn,"moyai")
				or string.find(gn,"statue")
				or string.find(gn,"estátua")
				or string.find(gn,"estatua")
				or string.find(gn,"jumpscare")

			if guiObj:IsA("ImageLabel")or guiObj:IsA("ImageButton")then
				local isFullScreenOverlay=guiObj.Visible and guiObj.AbsoluteSize.X>=220 and guiObj.AbsoluteSize.Y>=220
				local parentName=guiObj.Parent and string.lower(guiObj.Parent.Name)or ""
				local parentIsStatue=string.find(parentName,"moai")or string.find(parentName,"moyai")or string.find(parentName,"statue")or string.find(parentName,"jumpscare")
				if isStatueGuiName or parentIsStatue or(isFullScreenOverlay and guiObj.Image~=""and string.find(gn,"image"))then
					guiObj.Visible=false
					guiObj.ImageTransparency=1
				end
			elseif guiObj:IsA("ScreenGui")and isStatueGuiName then
				guiObj.Enabled=false
			end
		end
	end
end

local function preventStatueSitClean(char,hum,seatPart)
	if not char or not hum or hum.Health<=0 then return end

	for _,d in ipairs(char:GetDescendants())do
		if d:IsA("SeatWeld")or(d:IsA("Weld")and d.Name=="SeatWeld")then
			pcall(function()d:Destroy()end)
		end
	end

	if seatPart and seatPart:IsA("Seat")then
		pcall(function()
			seatPart.Disabled=true
			seatPart:Sit(nil)
		end)
	end

	if hum.Sit then
		hum.Sit=false
	end

	if hum:GetState()==Enum.HumanoidStateType.Seated then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end)
	end
end

scanWorkspaceForStatues()
scanWorkspaceForMoai()
W.DescendantAdded:Connect(function(obj)
	registerStatue(obj)
	registerMoai(obj)
	if st.antiStatueOn and hasLiveStatueInWorkspace()and isMoaiOrStatueObj(obj)then
		clearStatueScreenImages()
	end
end)
W.DescendantRemoving:Connect(function(obj)
	unregisterStatue(obj)
	unregisterMoai(obj)
end)

local function setupAntiStatueDefense(char)
	if not char then return end
	isHeavyApplied=false
	table.clear(savedPartProps)
	local hum=char:WaitForChild("Humanoid",5)
	local hrp=char:WaitForChild("HumanoidRootPart",5)
	if not hum or not hrp then return end
	lastSafeHp=hum.Health

	hum.StateChanged:Connect(function(_,newState)
		if not st.moaiAntiJumpOn then return end
		if newState==Enum.HumanoidStateType.Jumping or newState==Enum.HumanoidStateType.Freefall then
			local dist=getNearestMoaiDistance(hrp.Position)
			if dist and dist<=st.moaiMaxDist then
				local now=os.clock()
				if now-lastJumpBlockTick>=0.08 then
					lastJumpBlockTick=now
					pcall(function()
						hum:ChangeState(Enum.HumanoidStateType.Running)
					end)
				end
			end
		end
	end)

	hum.Seated:Connect(function(active,seatPart)
		if not st.antiStatueOn or not active then return end
		if hasLiveStatueInWorkspace()then
			preventStatueSitClean(char,hum,seatPart)
			clearStatueScreenImages()
		end
	end)

	hum.HealthChanged:Connect(function(newHp)
		if not st.antiStatueOn or not hasLiveStatueInWorkspace()then
			lastSafeHp=newHp
			return
		end
		if newHp<lastSafeHp and hum.Health>0 then
			local dmg=lastSafeHp-newHp
			local recoveredHp=math.clamp(newHp+(dmg*0.8),1,hum.MaxHealth)
			if recoveredHp>newHp then
				hum.Health=recoveredHp
				newHp=recoveredHp
			end
		end
		lastSafeHp=hum.Health
	end)
end

local function startAntiStatueLoop()
	if cn.antiStatue then cn.antiStatue:Disconnect()end
	cn.antiStatue=RS.Heartbeat:Connect(function()
		local char=LP.Character
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		if not char or not hum or not hrp or hum.Health<=0 then
			if isHeavyApplied then isHeavyApplied=false table.clear(savedPartProps)end
			return
		end

		-- Sistema de peso e anti-pulo infinito apenas quando o Moai nasceu e está dentro da distância em studs
		local nearMoai=false
		if st.moaiAntiJumpOn and moaiCount>0 then
			local dist=getNearestMoaiDistance(hrp.Position)
			if dist and dist<=st.moaiMaxDist then
				nearMoai=true
			end
		end

		if nearMoai then
			setCharacterHeavyState(char,hum,hrp,true)
			if hum:GetState()==Enum.HumanoidStateType.Jumping then
				pcall(function()hum:ChangeState(Enum.HumanoidStateType.Running)end)
			end
		else
			setCharacterHeavyState(char,hum,hrp,false)
		end

		if st.antiStatueOn and hasLiveStatueInWorkspace()then
			clearStatueScreenImages()
			if hum.Sit or hum:GetState()==Enum.HumanoidStateType.Seated then
				preventStatueSitClean(char,hum,hum.SeatPart)
			end
		end
	end)
end
startAntiStatueLoop()
