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
	SilentAim=false,AimPart="Cabeça",AntiStatue=true,MoaiHeavyRadius=25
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
	selectedAimPart=HC.AimPart,antiStatueOn=HC.AntiStatue,moaiHeavyRadius=HC.MoaiHeavyRadius,
	pDead=false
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

-- Sistema Profissional Anti-Moai / Anti-Estatua (Loop 4s + Anti-Sit Forcado + Anti-Pulo Forcado)
local MOAI_CYCLE_SECONDS=4
local activeStatues={}
local statueCount=0
local lastSafeHp=100
local moaiNotifiedForCurrentCycle=false
local moaiHeavyActive=false
local moaiJumpLocked=false
local moaiSitLocked=false
local savedJumpPower=nil
local savedJumpHeight=nil
local savedCustomPhysicalProps={}
local humJumpConn=nil
local humStateConn=nil
local moaiFourSecTask=nil

local function isMoaiOrStatueObj(obj)
	if not obj or not obj.Parent then return false end
	if not obj:IsDescendantOf(W)then return false end
	if not(obj:IsA("Model")or obj:IsA("BasePart")or obj:IsA("Tool")or obj:IsA("Attachment")or obj:IsA("Sound"))then return false end

	local n=string.lower(obj.Name)
	if string.find(n,"moai",1,true)or string.find(n,"moyai",1,true)or string.find(n,"statue",1,true)or string.find(n,"estátua",1,true)or string.find(n,"estatua",1,true)then
		return true
	end

	if obj:IsA("Tool")then
		local tt=string.lower(tostring(obj.ToolTip or ""))
		if string.find(tt,"moai",1,true)or string.find(tt,"moyai",1,true)then
			return true
		end
	end

	local anc=obj:FindFirstAncestorWhichIsA("Tool")or obj:FindFirstAncestorWhichIsA("Model")
	if anc and anc~=obj then
		local an=string.lower(anc.Name)
		local att=anc:IsA("Tool")and string.lower(tostring(anc.ToolTip or ""))or ""
		if string.find(an,"moai",1,true)or string.find(an,"moyai",1,true)or string.find(att,"moai",1,true)or string.find(att,"moyai",1,true)then
			if n=="handle"or n=="glass"or n=="mesh"or n=="musica"or string.find(n,"moai",1,true)or string.find(n,"moyai",1,true)then
				return true
			end
		end
	end

	return false
end

local function getStatueWorldPosition(obj)
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart")then
		return obj.Position
	elseif obj:IsA("Attachment")then
		return obj.WorldPosition
	elseif obj:IsA("Sound")then
		local p=obj.Parent
		if p and p:IsA("BasePart")then return p.Position end
	elseif obj:IsA("Tool")then
		local h=obj:FindFirstChild("Handle")or obj:FindFirstChild("Glass")or obj:FindFirstChildWhichIsA("BasePart",true)
		return h and h.Position or nil
	elseif obj:IsA("Model")then
		local pp=obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart")or obj:FindFirstChild("Handle")or obj:FindFirstChildWhichIsA("BasePart",true)
		if pp then return pp.Position end
		local ok,cf=pcall(function()return obj:GetPivot()end)
		if ok and cf then return cf.Position end
	end
	return nil
end

local function pruneInvalidStatues()
	for obj in pairs(activeStatues)do
		if not obj or not obj.Parent or not obj:IsDescendantOf(W)then
			activeStatues[obj]=nil
			statueCount=math.max(0,statueCount-1)
		end
	end
	if statueCount<=0 then
		moaiNotifiedForCurrentCycle=false
	end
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
	if statueCount<=0 then
		moaiNotifiedForCurrentCycle=false
	end
end

local function scanWorkspaceForStatues()
	table.clear(activeStatues)
	statueCount=0
	for _,obj in ipairs(W:GetDescendants())do
		registerStatue(obj)
	end
	if statueCount<=0 then
		moaiNotifiedForCurrentCycle=false
	end
end

local function hasLiveStatueInWorkspace()
	pruneInvalidStatues()
	return statueCount>0
end

local function getNearestStatueDistance(hrpPos)
	if not hrpPos or not hasLiveStatueInWorkspace()then return math.huge,nil end
	local bestDist,bestObj=math.huge,nil
	for obj in pairs(activeStatues)do
		if obj and obj.Parent and obj:IsDescendantOf(W)then
			local pos=getStatueWorldPosition(obj)
			if pos then
				local d=(pos-hrpPos).Magnitude
				if d<bestDist then
					bestDist=d
					bestObj=obj
				end
			end
		end
	end
	return bestDist,bestObj
end

local function isNearAnyMoai(hrpPos)
	if not st.antiStatueOn or not hrpPos then
		return false,math.huge
	end
	if not hasLiveStatueInWorkspace()then
		return false,math.huge
	end
	local dist=getNearestStatueDistance(hrpPos)
	local radius=math.max(tonumber(st.moaiHeavyRadius)or 25,10)
	return dist<=radius,dist
end

local function setCharacterHeavyState(char,enableHeavy)
	if not char then return end
	if enableHeavy then
		for _,part in ipairs(char:GetDescendants())do
			if part:IsA("BasePart")and part.Name~="HumanoidRootPart"then
				if savedCustomPhysicalProps[part]==nil then
					savedCustomPhysicalProps[part]=part.CustomPhysicalProperties or false
				end
				pcall(function()
					part.CustomPhysicalProperties=PhysicalProperties.new(18.0,0.95,0,1,1)
				end)
			end
		end
		moaiHeavyActive=true
	else
		for part,prevProp in pairs(savedCustomPhysicalProps)do
			if part and part.Parent then
				pcall(function()
					part.CustomPhysicalProperties=(prevProp==false)and nil or prevProp
				end)
			end
			savedCustomPhysicalProps[part]=nil
		end
		moaiHeavyActive=false
	end
end

local function forceAntiSitNow(char,hum,seatPart)
	if not hum or hum.Health<=0 then return end
	moaiSitLocked=true
	pcall(function()
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated,false)
		hum.Sit=false
		if hum.SeatPart~=nil then
			hum.SeatPart=nil
		end
	end)
	if char then
		for _,d in ipairs(char:GetDescendants())do
			if d:IsA("SeatWeld")or(d:IsA("Weld")and d.Name=="SeatWeld")then
				pcall(function()d:Destroy()end)
			end
		end
	end
	local targetSeat=seatPart or hum.SeatPart
	if targetSeat and targetSeat:IsA("Seat")then
		pcall(function()
			targetSeat:Sit(nil)
		end)
	end
	if hum:GetState()==Enum.HumanoidStateType.Seated then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end)
	end
end

local function unlockMoaiSit(hum)
	if not hum then return end
	if moaiSitLocked then
		pcall(function()
			hum:SetStateEnabled(Enum.HumanoidStateType.Seated,true)
		end)
		moaiSitLocked=false
	end
end

local function cancelForcedJumpImpulse(char,hum,hrp)
	if hum then
		hum.Jump=false
		hum.UseJumpPower=true
		hum.JumpPower=0
		pcall(function()
			if hum.JumpHeight~=nil then hum.JumpHeight=0 end
			hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
			local curState=hum:GetState()
			if curState==Enum.HumanoidStateType.Jumping or curState==Enum.HumanoidStateType.Freefall then
				hum:ChangeState(Enum.HumanoidStateType.Landed)
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end
		end)
	end
	if hrp then
		local vel=hrp.AssemblyLinearVelocity
		if vel.Y>0 then
			hrp.AssemblyLinearVelocity=Vector3.new(vel.X,0,vel.Z)
		end
		for _,obj in ipairs(hrp:GetChildren())do
			if obj:IsA("BodyVelocity")and obj.Velocity.Y>0 then
				obj.Velocity=Vector3.new(obj.Velocity.X,0,obj.Velocity.Z)
			elseif obj:IsA("LinearVelocity")then
				local ok,lv=pcall(function()return obj.VectorVelocity end)
				if ok and typeof(lv)=="Vector3"and lv.Y>0 then
					pcall(function()obj.VectorVelocity=Vector3.new(lv.X,0,lv.Z)end)
				end
			end
		end
	end
end

local function forceAntiJumpNow(hum)
	if not hum or hum.Health<=0 then return end
	if not moaiJumpLocked then
		savedJumpPower=(hum.JumpPower>0)and hum.JumpPower or (st.pmOn and st.pJmp or 50)
		pcall(function()
			if hum.JumpHeight~=nil then
				savedJumpHeight=(hum.JumpHeight>0)and hum.JumpHeight or 7.2
			end
		end)
		moaiJumpLocked=true
	end
	local char=hum.Parent
	local hrp=char and char:FindFirstChild("HumanoidRootPart")
	cancelForcedJumpImpulse(char,hum,hrp)
end

local function unlockMoaiJump(hum)
	if not hum then return end
	if moaiJumpLocked then
		local targetJump=st.pmOn and st.pJmp or (savedJumpPower or 50)
		hum.UseJumpPower=true
		hum.JumpPower=targetJump
		pcall(function()
			if savedJumpHeight~=nil and hum.JumpHeight~=nil then
				hum.JumpHeight=savedJumpHeight
			end
			hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,true)
		end)
		savedJumpPower=nil
		savedJumpHeight=nil
		moaiJumpLocked=false
	end
end

local function clearStatueScreenImages()
	local pGui=LP:FindFirstChildOfClass("PlayerGui")
	if not pGui then return end
	for _,guiObj in ipairs(pGui:GetDescendants())do
		if guiObj and guiObj.Parent then
			local gn=string.lower(guiObj.Name)
			local isStatueGuiName=string.find(gn,"moai",1,true)
				or string.find(gn,"moyai",1,true)
				or string.find(gn,"statue",1,true)
				or string.find(gn,"estátua",1,true)
				or string.find(gn,"estatua",1,true)
				or string.find(gn,"jumpscare",1,true)

			if guiObj:IsA("ImageLabel")or guiObj:IsA("ImageButton")then
				local isFullScreenOverlay=guiObj.Visible and guiObj.AbsoluteSize.X>=220 and guiObj.AbsoluteSize.Y>=220
				local parentName=guiObj.Parent and string.lower(guiObj.Parent.Name)or ""
				local parentIsStatue=string.find(parentName,"moai",1,true)or string.find(parentName,"moyai",1,true)or string.find(parentName,"statue",1,true)or string.find(parentName,"jumpscare",1,true)
				if isStatueGuiName or parentIsStatue or(isFullScreenOverlay and guiObj.Image~=""and string.find(gn,"image",1,true))then
					guiObj.Visible=false
					guiObj.ImageTransparency=1
				end
			elseif guiObj:IsA("ScreenGui")and isStatueGuiName then
				guiObj.Enabled=false
			end
		end
	end
end

local function enforceAntiMoaiFrame(char,hum,hrp)
	if not st.antiStatueOn or not char or not hum or not hrp or hum.Health<=0 then return false end
	local nearMoai=isNearAnyMoai(hrp.Position)
	if not nearMoai then return false end

	forceAntiSitNow(char,hum,hum.SeatPart)
	forceAntiJumpNow(hum)

	local stNow=hum:GetState()
	if stNow==Enum.HumanoidStateType.Jumping or stNow==Enum.HumanoidStateType.Freefall then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Landed)
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end)
	end

	local vel=hrp.AssemblyLinearVelocity
	if vel.Y>0 then
		local clampedY=(hum.FloorMaterial==Enum.Material.Air)and -20 or 0
		hrp.AssemblyLinearVelocity=Vector3.new(vel.X,clampedY,vel.Z)
	elseif vel.Y<-20 then
		hrp.AssemblyLinearVelocity=Vector3.new(vel.X,math.max(vel.Y-5,-130),vel.Z)
	end

	for _,obj in ipairs(hrp:GetChildren())do
		if obj:IsA("BodyVelocity")and obj.Velocity.Y>0 then
			obj.Velocity=Vector3.new(obj.Velocity.X,0,obj.Velocity.Z)
		elseif obj:IsA("LinearVelocity")then
			local ok,lv=pcall(function()return obj.VectorVelocity end)
			if ok and typeof(lv)=="Vector3"and lv.Y>0 then
				pcall(function()obj.VectorVelocity=Vector3.new(lv.X,0,lv.Z)end)
			end
		end
	end

	return true
end

local function restoreNormalMoaiState(char,hum)
	unlockMoaiJump(hum)
	unlockMoaiSit(hum)
	if moaiHeavyActive then
		setCharacterHeavyState(char,false)
	end
end

local function runFourSecondMoaiCycle()
	if not st.antiStatueOn then return end
	scanWorkspaceForStatues()

	local char=LP.Character
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	local hrp=char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not hrp or hum.Health<=0 then return end

	-- Re-vincula travas no Humanoid atual caso tenha ocorrido respawn
	if humJumpConn==nil or humStateConn==nil or humJumpConn.Connected==false or humStateConn.Connected==false then
		if humJumpConn then pcall(function()humJumpConn:Disconnect()end)humJumpConn=nil end
		if humStateConn then pcall(function()humStateConn:Disconnect()end)humStateConn=nil end
		humJumpConn=hum.Jumping:Connect(function(active)
			if active and st.antiStatueOn and hrp and isNearAnyMoai(hrp.Position)then
				forceAntiJumpNow(hum)
			end
		end)
		humStateConn=hum.StateChanged:Connect(function(_,newState)
			if st.antiStatueOn and hrp and isNearAnyMoai(hrp.Position)then
				if newState==Enum.HumanoidStateType.Jumping or newState==Enum.HumanoidStateType.Freefall then
					forceAntiJumpNow(hum)
				elseif newState==Enum.HumanoidStateType.Seated then
					forceAntiSitNow(char,hum,hum.SeatPart)
				end
			end
		end)
	end

	if hasLiveStatueInWorkspace()then
		local nearMoai=enforceAntiMoaiFrame(char,hum,hrp)
		if nearMoai then
			forceAntiSitNow(char,hum,hum.SeatPart)
			forceAntiJumpNow(hum)
			clearStatueScreenImages()
			setCharacterHeavyState(char,true)
		else
			restoreNormalMoaiState(char,hum)
		end
	else
		restoreNormalMoaiState(char,hum)
	end
end

local function startFourSecondMoaiLoop()
	if moaiFourSecTask then
		pcall(function()task.cancel(moaiFourSecTask)end)
		moaiFourSecTask=nil
	end
	moaiFourSecTask=task.spawn(function()
		while true do
			if st.antiStatueOn then
				pcall(runFourSecondMoaiCycle)
			end
			task.wait(MOAI_CYCLE_SECONDS)
		end
	end)
end

W.DescendantAdded:Connect(function(obj)
	if not isMoaiOrStatueObj(obj)then return end
	local wasEmpty=(statueCount<=0)
	registerStatue(obj)
	if st.antiStatueOn and(wasEmpty or not moaiNotifiedForCurrentCycle)then
		moaiNotifiedForCurrentCycle=true
		if sNotif then
			sNotif("🗿 Moai Detectado","Moai encontrado no Workspace! Loop de 4s, anti-pulo e anti-sentar ativos.","Info")
		end
	end
end)
W.DescendantRemoving:Connect(function(obj)
	unregisterStatue(obj)
	if statueCount<=0 then
		moaiNotifiedForCurrentCycle=false
		local char=LP.Character
		restoreNormalMoaiState(char,char and char:FindFirstChildOfClass("Humanoid"))
	end
end)

if not cn.moaiJumpReq then
	cn.moaiJumpReq=UIS.JumpRequest:Connect(function()
		local char=LP.Character
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		if char and hum and hrp and st.antiStatueOn and isNearAnyMoai(hrp.Position)then
			forceAntiJumpNow(hum)
		end
	end)
end

local function setupAntiStatueDefense(char)
	if not char then return end
	table.clear(savedCustomPhysicalProps)
	moaiHeavyActive=false
	moaiJumpLocked=false
	moaiSitLocked=false
	savedJumpPower=nil
	savedJumpHeight=nil
	local hum=char:WaitForChild("Humanoid",5)
	local hrp=char:WaitForChild("HumanoidRootPart",5)
	if not hum or not hrp then return end
	lastSafeHp=hum.Health

	if humJumpConn then humJumpConn:Disconnect()humJumpConn=nil end
	if humStateConn then humStateConn:Disconnect()humStateConn=nil end

	humJumpConn=hum.Jumping:Connect(function(active)
		if active and st.antiStatueOn and hrp and isNearAnyMoai(hrp.Position)then
			forceAntiJumpNow(hum)
		end
	end)

	humStateConn=hum.StateChanged:Connect(function(_,newState)
		if st.antiStatueOn and hrp and isNearAnyMoai(hrp.Position)then
			if newState==Enum.HumanoidStateType.Jumping or newState==Enum.HumanoidStateType.Freefall then
				forceAntiJumpNow(hum)
			elseif newState==Enum.HumanoidStateType.Seated then
				forceAntiSitNow(char,hum,hum.SeatPart)
			end
		end
	end)

	char.DescendantAdded:Connect(function(d)
		if st.antiStatueOn and isNearAnyMoai(hrp.Position)then
			if d:IsA("SeatWeld")or(d:IsA("Weld")and d.Name=="SeatWeld")then
				pcall(function()d:Destroy()end)
				forceAntiSitNow(char,hum,hum.SeatPart)
			elseif d:IsA("BodyVelocity")or d:IsA("LinearVelocity")then
				cancelForcedJumpImpulse(char,hum,hrp)
			end
		end
	end)

	hum.Seated:Connect(function(active,seatPart)
		if not st.antiStatueOn or not active then return end
		if isNearAnyMoai(hrp.Position)then
			forceAntiSitNow(char,hum,seatPart)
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

	scanWorkspaceForStatues()
	if st.antiStatueOn and isNearAnyMoai(hrp.Position)then
		enforceAntiMoaiFrame(char,hum,hrp)
	end
end

local function startAntiStatueLoop()
	if cn.antiStatue then cn.antiStatue:Disconnect()end
	if cn.antiStatueStep then cn.antiStatueStep:Disconnect()end
	if cn.antiStatueRender then cn.antiStatueRender:Disconnect()end

	cn.antiStatueRender=RS.RenderStepped:Connect(function()
		local char=LP.Character
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		if not char or not hum or not hrp or hum.Health<=0 then return end
		if st.antiStatueOn and isNearAnyMoai(hrp.Position)then
			forceAntiJumpNow(hum)
			forceAntiSitNow(char,hum,hum.SeatPart)
		end
	end)

	cn.antiStatue=RS.Heartbeat:Connect(function()
		local char=LP.Character
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		if not char or not hum or not hrp or hum.Health<=0 then
			moaiHeavyActive=false
			moaiJumpLocked=false
			moaiSitLocked=false
			return
		end

		if not st.antiStatueOn or not hasLiveStatueInWorkspace()then
			restoreNormalMoaiState(char,hum)
			return
		end

		local nearMoai=enforceAntiMoaiFrame(char,hum,hrp)
		if nearMoai then
			clearStatueScreenImages()
			setCharacterHeavyState(char,true)
		else
			restoreNormalMoaiState(char,hum)
		end
	end)

	cn.antiStatueStep=RS.Stepped:Connect(function()
		local char=LP.Character
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		if char and hum and hrp and hum.Health>0 and st.antiStatueOn then
			if isNearAnyMoai(hrp.Position)then
				enforceAntiMoaiFrame(char,hum,hrp)
			end
		end
	end)

	startFourSecondMoaiLoop()
end
startAntiStatueLoop()

local function stDE(c)
	if not c then return end
	local h=c:WaitForChild("Humanoid",5)
	if not h then return end
	h.Died:Connect(function()
		st.pDead=true
		local wb=L:FindFirstChild("VortexWallBlur")
		if not wb then wb=Instance.new("BlurEffect",L)wb.Name="VortexWallBlur"end
		local ti=TweenInfo.new(2.5,Enum.EasingStyle.Sine,Enum.EasingDirection.Out)
		TS:Create(wb,ti,{Size=45}):Play()
		TS:Create(dF,ti,{Brightness=-1,Contrast=-0.5}):Play()
	end)
end

local tT=nil
local function rTT()
	if tT then pcall(function()tT:Destroy()end)tT=nil end
	if LP:FindFirstChild("Backpack")then local b=LP.Backpack:FindFirstChild("TeleportTool")if b then pcall(function()b:Destroy()end)end end
	if LP.Character then local c=LP.Character:FindFirstChild("TeleportTool")if c then pcall(function()c:Destroy()end)end end
end

local function gTT()
	rTT()
	if not st.ttOn then return end
	local T=Instance.new("Tool")
	T.Name,T.RequiresHandle,T.CanBeDropped="TeleportTool",false,false
	T.Activated:Connect(function()
		local m=LP:GetMouse()
		if m and m.Hit and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")then
			LP.Character.HumanoidRootPart.CFrame=CFrame.new(m.Hit.Position+Vector3.new(0,3,0))
			if sNotif then sNotif("✨","Teleporte realizado!","Success")end
		end
	end)
	local bp=LP:WaitForChild("Backpack",3)
	if bp then T.Parent=bp tT=T end
end

local function isHealthPotionStrict(name,parentName)
	local n=string.lower(name or "")
	local p=string.lower(parentName or "")
	local hasHealth=string.find(n,"health")or string.find(n,"heal")or string.find(n,"vida")or string.find(n,"hp")or string.find(n,"poção")or string.find(n,"pocao")or string.find(n,"cura")or string.find(n,"potion")or string.find(n,"remedy")or
		string.find(p,"health")or string.find(p,"heal")or string.find(p,"vida")or string.find(p,"hp")or string.find(p,"poção")or string.find(p,"pocao")or string.find(p,"cura")or string.find(p,"potion")or string.find(p,"remedy")
	local isExcluded=string.find(n,"fire")or string.find(n,"speed")or string.find(n,"jump")or string.find(n,"sword")or string.find(n,"rainbow")or string.find(n,"carpet")or string.find(n,"launcher")or string.find(n,"spellbook")or string.find(n,"bat")or string.find(n,"rocket")or string.find(n,"thunder")or string.find(n,"moto")or string.find(n,"car")or string.find(n,"carro")or string.find(n,"vehicle")or
		string.find(p,"fire")or string.find(p,"speed")or string.find(p,"jump")or string.find(p,"sword")or string.find(p,"rainbow")or string.find(p,"carpet")or string.find(p,"launcher")or string.find(p,"spellbook")or string.find(p,"bat")or string.find(p,"moto")or string.find(p,"car")or string.find(p,"carro")or string.find(p,"vehicle")
	return hasHealth and not isExcluded
end

local lastPotionUse=0
local lastCombatToolName=nil

local function setupToolTracking()
	if cn.tool then cn.tool:Disconnect()end
	cn.tool=RS.Heartbeat:Connect(function()
		local c=LP.Character
		if not c then return end
		for _,item in ipairs(c:GetChildren())do
			if item:IsA("Tool")and not isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then
				lastCombatToolName=item.Name
			end
		end
	end)
end
setupToolTracking()

local function autoUseHealthPotion()
	if tick()-lastPotionUse<0.4 then return end
	local c=LP.Character
	local hum=c and c:FindFirstChildOfClass("Humanoid")
	local bp=c and c:FindFirstChild("Backpack")or LP:FindFirstChild("Backpack")
	if not c or not hum or not bp or hum.Health<=0 then return end
	lastPotionUse=tick()
	local currentTool=nil
	for _,item in ipairs(c:GetChildren())do
		if item:IsA("Tool")and not isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then
			currentTool=item
			lastCombatToolName=item.Name
			break
		end
	end
	local potion=nil
	for _,item in ipairs(c:GetChildren())do
		if item:IsA("Tool")and isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then
			potion=item break
		end
	end
	if not potion then
		for _,item in ipairs(bp:GetChildren())do
			if item:IsA("Tool")and isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then
				potion=item break
			end
		end
	end
	if potion then
		potion.Parent=c
		pcall(function()potion:Activate()end)
		task.wait(0.05)
		pcall(function()potion:Activate()end)
		task.delay(0.12,function()
			if not c or not c:FindFirstChildOfClass("Humanoid")or hum.Health<=0 then return end
			local targetTool=nil
			if currentTool and currentTool.Parent then
				targetTool=currentTool
			elseif lastCombatToolName then
				if bp then targetTool=bp:FindFirstChild(lastCombatToolName)end
				if not targetTool and c then targetTool=c:FindFirstChild(lastCombatToolName)end
			end
			if targetTool and targetTool.Parent then targetTool.Parent=c end
		end)
	end
end

LP.CharacterAdded:Connect(function(c)
	st.pDead=false
	if dF then TS:Create(dF,TweenInfo.new(0.2,Enum.EasingStyle.Sine),{Brightness=0,Contrast=0}):Play()end
	local wb=L:FindFirstChild("VortexWallBlur")if wb then TS:Create(wb,TweenInfo.new(0.2,Enum.EasingStyle.Sine),{Size=0}):Play()end
	stDE(c)
	setupAntiStatueDefense(c)
	setupToolTracking()
	if st.ttOn then task.spawn(function()task.wait(0.5)gTT()end)end
end)
if LP.Character then
	stDE(LP.Character)
	setupAntiStatueDefense(LP.Character)
end

local function gPB(cam,c)
	if not st.wbOn then return 0 end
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
		local d=(hrp.Position-cam.CFrame.Position).Magnitude
		if d<mD then
			local sP,oS=cam:WorldToViewportPoint(hrp.Position)
			if oS and sP.X>=0 and sP.X<=vS.X and sP.Y>=0 and sP.Y<=vS.Y then
				local ry=W:Raycast(cam.CFrame.Position,(hrp.Position-cam.CFrame.Position),rP)
				if not ry or ry.Instance:IsDescendantOf(obj)then if d<cD then cD=d end end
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
local function cNPC(o)if o:IsA("Model")and o:FindFirstChild("Humanoid")and o:FindFirstChild("HumanoidRootPart")and not P:GetPlayerFromCharacter(o)then CNPCs[o]=true end end
for _,o in ipairs(W:GetDescendants())do cNPC(o)end
W.DescendantAdded:Connect(function(o)task.delay(0.2,function()if o and o.Parent then if o:IsA("Model")then cNPC(o)end if o.Parent:IsA("Model")then cNPC(o.Parent)end end end)end)
W.DescendantRemoving:Connect(function(o)if CNPCs[o]then CNPCs[o]=nil end end)

local CTh={MBG=Color3.fromRGB(36,36,37),TB=Color3.fromRGB(30,30,30),A=Color3.fromRGB(52,152,219)}
local TE={Bgs={},TBs={},Accs={},Tgls={},Txs={},IC={}}
local function appT(m,t,a,tn)
	CTh.MBG,CTh.TB,CTh.A=m,t,a
	if tn then HC.SelectedTheme=tn saveC()end
	for _,f in pairs(TE.Bgs)do f.BackgroundColor3=m end
	for _,f in pairs(TE.TBs)do f.BackgroundColor3=t end
	for _,o in pairs(TE.Accs)do if o:IsA("UIStroke")then o.Color=a else o.BackgroundColor3=a end end
	for _,tx in pairs(TE.Txs)do tx.TextColor3=a end
	for bg,sF in pairs(TE.Tgls)do if sF()then TS:Create(bg,TweenInfo.new(0.2),{BackgroundColor3=a}):Play()end end
end

local SG=Instance.new("ScreenGui",TP)SG.Name="VortexGraphicsHub"SG.ResetOnSpawn=false
local ANotif={}

sNotif=function(tl,tx,nt)
	if not st.jelOn and(nt=="Info"or tl=="🟢"or tl=="🔴")then return end
	if tl=="Alvo"then
		for i=#ANotif,1,-1 do
			local v=ANotif[i]
			if v:FindFirstChild("NTitle")and v.NTitle.Text=="Alvo"then pcall(function()v:Destroy()end)table.remove(ANotif,i)end
		end
		for i,v in ipairs(ANotif)do TS:Create(v,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-320,1,-85-((i-1)*75))}):Play()end
	end
	local cls={Error=Color3.fromRGB(255,75,75),Info=CTh.A,Success=Color3.fromRGB(75,255,75)}
	local cc=cls[nt]or cls.Info
	local icn=nt=="Error"and"⚠️"or(nt=="Success"and"✅"or"ℹ️")
	local NF=Instance.new("Frame",SG)NF.Size,NF.Position,NF.BackgroundColor3,NF.BorderSizePixel=UDim2.new(0,300,0,65),UDim2.new(1,20,1,-85-(#ANotif*75)),Color3.fromRGB(25,25,28),0
	Instance.new("UICorner",NF).CornerRadius=UDim.new(0,6)
	local sk=Instance.new("UIStroke",NF)sk.Color,sk.Thickness=Color3.fromRGB(50,50,55),1
	local Sd=Instance.new("Frame",NF)Sd.Size,Sd.BackgroundColor3,Sd.BorderSizePixel=UDim2.new(0,4,1,0),cc,0
	Instance.new("UICorner",Sd).CornerRadius=UDim.new(0,6)
	local Ic=Instance.new("TextLabel",NF)Ic.Size,Ic.Position,Ic.BackgroundTransparency,Ic.Text,Ic.TextSize=UDim2.new(0,40,0,40),UDim2.new(0,10,0.5,-20),1,icn,24
	local Txt=Instance.new("TextLabel",NF)Txt.Name="NTitle" Txt.Size,Txt.Position,Txt.BackgroundTransparency,Txt.Text,Txt.TextColor3,Txt.Font,Txt.TextSize,Txt.TextXAlignment=UDim2.new(1,-65,0,20),UDim2.new(0,55,0,10),1,tl,cc,Enum.Font.GothamBold,14,Enum.TextXAlignment.Left
	local Dsc=Instance.new("TextLabel",NF)Dsc.Size,Dsc.Position,Dsc.BackgroundTransparency,Dsc.Text,Dsc.TextColor3,Dsc.Font,Dsc.TextSize,Dsc.TextWrapped,Dsc.TextXAlignment=UDim2.new(1,-65,0,25),UDim2.new(0,55,0,30),1,tx,Color3.fromRGB(240,240,240),Enum.Font.Gotham,12,true,Enum.TextXAlignment.Left Dsc.RichText=true
	local PBg=Instance.new("Frame",NF)PBg.Size,PBg.Position,PBg.BackgroundColor3,PBg.BorderSizePixel=UDim2.new(1,0,0,3),UDim2.new(0,0,1,-3),Color3.fromRGB(40,40,45),0
	Instance.new("UICorner",PBg).CornerRadius=UDim.new(0,6)
	local PBar=Instance.new("Frame",PBg)PBar.Size,PBar.BackgroundColor3,PBar.BorderSizePixel=UDim2.new(1,0,1,0),cc,0
	Instance.new("UICorner",PBar).CornerRadius=UDim.new(0,6)
	table.insert(ANotif,NF)
	TS:Create(NF,TweenInfo.new(0.4,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.new(1,-320,1,-85-(#ANotif-1)*75)}):Play()
	TS:Create(PBar,TweenInfo.new(4,Enum.EasingStyle.Linear),{Size=UDim2.new(0,0,1,0)}):Play()
	task.delay(4,function()
		if NF.Parent then
			local oT=TS:Create(NF,TweenInfo.new(0.4,Enum.EasingStyle.Quint,Enum.EasingDirection.In),{Position=UDim2.new(1,20,1,NF.Position.Y.Offset)})
			oT:Play()
			oT.Completed:Connect(function()
				pcall(function()NF:Destroy()end)
				for i,v in ipairs(ANotif)do if v==NF then table.remove(ANotif,i)break end end
				for i,v in ipairs(ANotif)do TS:Create(v,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-320,1,-85-((i-1)*75))}):Play()end
			end)
		end
	end)
end

local OBtn=Instance.new("TextButton",SG)OBtn.Size,OBtn.Position,OBtn.BackgroundColor3,OBtn.Text,OBtn.TextColor3,OBtn.Font,OBtn.TextSize,OBtn.Visible=UDim2.new(0,50,0,50),UDim2.new(0,20,0,20),Color3.fromRGB(36,36,37),"⚡\nOPEN",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,12,false
Instance.new("UICorner",OBtn).CornerRadius=UDim.new(0,10)table.insert(TE.Bgs,OBtn)

local MF=Instance.new("Frame",SG)MF.Size,MF.Position,MF.BackgroundColor3,MF.Active,MF.Draggable=UDim2.new(0,480,0,530),UDim2.new(0.5,-240,0.5,-265),CTh.MBG,true,true
Instance.new("UICorner",MF).CornerRadius=UDim.new(0,8)table.insert(TE.Bgs,MF)

local TB=Instance.new("Frame",MF)TB.Size,TB.BackgroundColor3=UDim2.new(1,0,0,40),CTh.TB
Instance.new("UICorner",TB).CornerRadius=UDim.new(0,8)table.insert(TE.TBs,TB)

local PIco=Instance.new("ImageLabel",TB)PIco.Size,PIco.Position,PIco.BackgroundColor3,PIco.BorderSizePixel,PIco.ClipsDescendants=UDim2.new(0,26,0,26),UDim2.new(0,10,0.5,-13),Color3.fromRGB(50,50,50),0,true
Instance.new("UICorner",PIco).CornerRadius=UDim.new(1,0)
task.spawn(function()pcall(function()PIco.Image=P:GetUserThumbnailAsync(LP.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)end)end)

local Ttl=Instance.new("TextLabel",TB)Ttl.Size,Ttl.Position,Ttl.Text,Ttl.TextColor3,Ttl.Font,Ttl.TextSize,Ttl.BackgroundTransparency,Ttl.TextXAlignment=UDim2.new(1,-80,1,0),UDim2.new(0,45,0,0),"⚡ Vortex Hub V18 - Supreme",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,14,1,Enum.TextXAlignment.Left

local CBn=Instance.new("TextButton",TB)CBn.Size,CBn.Position,CBn.BackgroundTransparency,CBn.Text,CBn.TextColor3,CBn.Font,CBn.TextSize=UDim2.new(0,40,0,40),UDim2.new(1,-40,0,0),1,"X",Color3.fromRGB(200,200,200),Enum.Font.GothamBold,16
CBn.MouseButton1Click:Connect(function()MF.Visible=false OBtn.Visible=true end)
OBtn.MouseButton1Click:Connect(function()MF.Visible=true OBtn.Visible=false end)

local TC=Instance.new("Frame",MF)TC.Size,TC.Position,TC.BackgroundTransparency=UDim2.new(1,0,0,30),UDim2.new(0,0,0,40),1

local function cTB(n,px,w)
	local B=Instance.new("TextButton",TC)
	B.Size,B.Position,B.BackgroundColor3,B.Text,B.TextColor3,B.Font,B.TextSize=UDim2.new(w or 0.125,0,1,0),UDim2.new(px,0,0,0),Color3.fromRGB(30,30,30),n,Color3.fromRGB(150,150,150),Enum.Font.GothamBold,10
	return B
end

local tMB,tEB,tPB,tPrB,tHB,tThB,tVB,tDCB=cTB("🔧 Princ.",0,0.125),cTB("👁️ ESPS",0.125,0.125),cTB("👤 Player",0.250,0.125),cTB("🛡️ Prot.",0.375,0.125),cTB("📜 Hist.",0.500,0.125),cTB("🎨 Temas",0.625,0.125),cTB("👀 Viewer & Loop",0.750,0.125),cTB("⚔️ Comb.",0.875,0.125)
tMB.BackgroundColor3=Color3.fromRGB(45,45,45)tMB.TextColor3=Color3.fromRGB(255,255,255)

local function cScr(extraBottomPad)
	local S=Instance.new("ScrollingFrame",MF)
	S.Size,S.Position,S.BackgroundTransparency,S.ScrollBarThickness,S.Visible=UDim2.new(1,-20,1,-82),UDim2.new(0,10,0,75),1,4,false
	S.ScrollingEnabled=true
	S.AutomaticCanvasSize=Enum.AutomaticSize.Y
	S.CanvasSize=UDim2.new(0,0,0,0)
	local lay=Instance.new("UIListLayout",S)
	lay.Padding,lay.HorizontalAlignment,lay.SortOrder=UDim.new(0,10),Enum.HorizontalAlignment.Center,Enum.SortOrder.LayoutOrder
	local pad=Instance.new("UIPadding",S)
	pad.PaddingBottom=UDim.new(0,extraBottomPad or 36)
	return S
end

local sM,sE,sP,sPr,sH,sTh,sV,sDC=cScr(36),cScr(36),cScr(36),cScr(36),cScr(120),cScr(36),cScr(48),cScr(42)
sM.Visible=true

local function sTab(aB,aS)
	local t={{tMB,sM},{tEB,sE},{tPB,sP},{tPrB,sPr},{tHB,sH},{tThB,sTh},{tVB,sV},{tDCB,sDC}}
	for _,d in pairs(t)do
		local b,s=d[1],d[2]
		if b==aB then b.BackgroundColor3=Color3.fromRGB(45,45,45)b.TextColor3=Color3.fromRGB(255,255,255)s.Visible=true
		else b.BackgroundColor3=Color3.fromRGB(30,30,30)b.TextColor3=Color3.fromRGB(150,150,150)s.Visible=false end
	end
end

tMB.MouseButton1Click:Connect(function()sTab(tMB,sM)end)
tEB.MouseButton1Click:Connect(function()sTab(tEB,sE)end)
tPB.MouseButton1Click:Connect(function()sTab(tPB,sP)end)
tPrB.MouseButton1Click:Connect(function()sTab(tPrB,sPr)end)
tHB.MouseButton1Click:Connect(function()sTab(tHB,sH)end)
tThB.MouseButton1Click:Connect(function()sTab(tThB,sTh)end)
tVB.MouseButton1Click:Connect(function()sTab(tVB,sV)end)
tDCB.MouseButton1Click:Connect(function()sTab(tDCB,sDC)end)

local function cST(n,p,order)
	local T=Instance.new("TextLabel",p)
	T.Size,T.BackgroundTransparency,T.Text,T.TextColor3,T.Font,T.TextSize,T.TextXAlignment=UDim2.new(1,0,0,25),1,n,CTh.A,Enum.Font.GothamBlack,13,Enum.TextXAlignment.Left
	if order then T.LayoutOrder=order end
	table.insert(TE.Txs,T)
end

local function cTog(n,p,iS,cb,ck,order)
	local F=Instance.new("Frame",p)F.Size,F.BackgroundColor3=UDim2.new(1,0,0,42),Color3.fromRGB(45,45,45)
	if order then F.LayoutOrder=order end
	Instance.new("UICorner",F).CornerRadius=UDim.new(0,6)
	local lbl=Instance.new("TextLabel",F)lbl.Size,lbl.Position,lbl.Text,lbl.TextColor3,lbl.Font,lbl.TextSize,lbl.BackgroundTransparency,lbl.TextXAlignment=UDim2.new(0.7,0,1,0),UDim2.new(0.05,0,0,0),n,Color3.fromRGB(255,255,255),Enum.Font.Gotham,13,1,Enum.TextXAlignment.Left lbl.RichText=true
	local SB=Instance.new("Frame",F)SB.Size,SB.Position,SB.BackgroundColor3=UDim2.new(0,40,0,20),UDim2.new(1,-55,0.5,-10),iS and CTh.A or Color3.fromRGB(70,70,70)
	Instance.new("UICorner",SB).CornerRadius=UDim.new(1,0)
	local SK=Instance.new("Frame",SB)SK.Size,SK.Position,SK.BackgroundColor3=UDim2.new(0,16,0,16),iS and UDim2.new(1,-18,0.5,-8)or UDim2.new(0,2,0.5,-8),Color3.fromRGB(255,255,255)
	Instance.new("UICorner",SK).CornerRadius=UDim.new(1,0)
	local flag=iS
	TE.Tgls[SB]=function()return flag end
	local function sVS(ns)
		flag=ns
		TS:Create(SB,TweenInfo.new(0.2),{BackgroundColor3=flag and CTh.A or Color3.fromRGB(70,70,70)}):Play()
		TS:Create(SK,TweenInfo.new(0.2),{Position=flag and UDim2.new(1,-18,0.5,-8)or UDim2.new(0,2,0.5,-8)}):Play()
		if ck then HC[ck]=flag saveC()end
	end
	local B=Instance.new("TextButton",F)B.Size,B.BackgroundTransparency,B.Text=UDim2.new(1,0,1,0),1,""
	B.MouseButton1Click:Connect(function()sVS(not flag)cb(flag,sVS)end)
	if ck then TE.IC[ck]=function()if flag then cb(true,sVS)end end end
	return sVS
end

-- Histórico e perfil isolado
do
	local AJT={}
	local function sJET(p,et)
		if not st.jelOn then return end
		local isJ=(et=="JOIN")
		local aC=isJ and Color3.fromRGB(0,255,150)or Color3.fromRGB(255,70,90)
		local Tst=Instance.new("Frame",SG)
		Tst.Size,Tst.BackgroundColor3,Tst.BorderSizePixel,Tst.BackgroundTransparency,Tst.ClipsDescendants=UDim2.new(0,280,0,60),Color3.fromRGB(20,20,25),0,0.05,true
		Instance.new("UICorner",Tst).CornerRadius=UDim.new(0,10)
		local Sk=Instance.new("UIStroke",Tst)Sk.Color,Sk.Thickness,Sk.Transparency=aC,1.5,0.2
		local AB=Instance.new("Frame",Tst)AB.Size,AB.BackgroundColor3,AB.BorderSizePixel=UDim2.new(0,4,1,0),aC,0
		Instance.new("UICorner",AB).CornerRadius=UDim.new(0,10)
		local Im=Instance.new("ImageLabel",Tst)Im.Size,Im.Position,Im.BackgroundColor3,Im.BackgroundTransparency,Im.BorderSizePixel=UDim2.new(0,42,0,42),UDim2.new(0,12,0.5,-21),Color3.fromRGB(30,30,38),0.2,0
		Instance.new("UICorner",Im).CornerRadius=UDim.new(1,0)
		Instance.new("UIStroke",Im).Color=aC
		task.spawn(function()pcall(function()local c=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if c then Im.Image=c end end)end)
		local TL=Instance.new("TextLabel",Tst)TL.Size,TL.Position,TL.BackgroundTransparency,TL.Text,TL.TextColor3,TL.Font,TL.TextSize,TL.TextXAlignment=UDim2.new(1,-65,0,20),UDim2.new(0,62,0,10),1,isJ and"🟢 ENTRADA"or"🔴 SAÍDA",aC,Enum.Font.GothamBlack,11,Enum.TextXAlignment.Left
		local ML=Instance.new("TextLabel",Tst)ML.Size,ML.Position,ML.BackgroundTransparency,ML.Text,ML.TextColor3,ML.Font,ML.TextSize,ML.TextTruncate,ML.TextXAlignment=UDim2.new(1,-68,0,20),UDim2.new(0,62,0,28),1,p.DisplayName.." (@"..p.Name..")",Color3.fromRGB(245,245,255),Enum.Font.GothamBold,12,Enum.TextTruncate.AtEnd,Enum.TextXAlignment.Left
		table.insert(AJT,Tst)
		local tY=-85-(#AJT-1)*68
		Tst.Position=UDim2.new(1,20,1,tY)
		TS:Create(Tst,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(1,-295,1,tY)}):Play()
		task.delay(4,function()
			if Tst.Parent then
				local oT=TS:Create(Tst,TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(1,20,1,Tst.Position.Y.Offset),BackgroundTransparency=1})
				oT:Play()
				oT.Completed:Connect(function()
					pcall(function()Tst:Destroy()end)
					for i,v in ipairs(AJT)do if v==Tst then table.remove(AJT,i)break end end
					for i,v in ipairs(AJT)do TS:Create(v,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-295,1,-85-((i-1)*68))}):Play()end
				end)
			end
		end)
	end

	local function openPlayerProfileModal(p)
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
		task.spawn(function()pcall(function()local thumb=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)if thumb then AvatarImg.Image=thumb end end)end)
		local CreationLbl=Instance.new("TextLabel",Card)CreationLbl.Size,CreationLbl.Position,CreationLbl.BackgroundTransparency,CreationLbl.Text,CreationLbl.TextColor3,CreationLbl.Font,CreationLbl.TextSize=UDim2.new(0,105,0,50),UDim2.new(0,8,0,152),1,"📅 Criado em:\nCalculando...",Color3.fromRGB(150,150,165),Enum.Font.Gotham,10
		CreationLbl.TextWrapped,CreationLbl.TextXAlignment=true,Enum.TextXAlignment.Center
		task.spawn(function()pcall(function()local daysAgo=p.AccountAge or 0 local approxUnix=os.time()-(daysAgo*86400)CreationLbl.Text="📅 Criado em:\n"..os.date("%d/%m/%Y",approxUnix).." ("..daysAgo.." dias)"end)end)
		local NameLbl=Instance.new("TextLabel",Card)NameLbl.Size,NameLbl.Position,NameLbl.BackgroundTransparency,NameLbl.Text,NameLbl.TextColor3,NameLbl.Font,NameLbl.TextSize=UDim2.new(1,-130,0,24),UDim2.new(0,120,0,58),1,p.DisplayName,Color3.fromRGB(255,255,255),Enum.Font.GothamBold,15
		NameLbl.TextXAlignment,NameLbl.TextTruncate=Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		local UserLbl=Instance.new("TextLabel",Card)UserLbl.Size,UserLbl.Position,UserLbl.BackgroundTransparency,UserLbl.Text,UserLbl.TextColor3,UserLbl.Font,UserLbl.TextSize=UDim2.new(1,-130,0,20),UDim2.new(0,120,0,82),1,"@"..p.Name,Color3.fromRGB(170,170,185),Enum.Font.Gotham,12
		UserLbl.TextXAlignment,NameLbl.TextTruncate=Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		local IdLbl=Instance.new("TextLabel",Card)IdLbl.Size,IdLbl.Position,IdLbl.BackgroundTransparency,IdLbl.Text,IdLbl.TextColor3,IdLbl.Font,IdLbl.TextSize=UDim2.new(1,-130,0,20),UDim2.new(0,120,0,105),1,"ID: "..tostring(p.UserId),Color3.fromRGB(90,210,255),Enum.Font.GothamBold,12
		IdLbl.TextXAlignment=Enum.TextXAlignment.Left
		local CopyBtn=Instance.new("TextButton",Card)CopyBtn.Size,CopyBtn.Position,CopyBtn.BackgroundColor3,CopyBtn.Text,CopyBtn.TextColor3,CopyBtn.Font,CopyBtn.TextSize=UDim2.new(1,-36,0,38),UDim2.new(0,18,1,-48),CTh.A,"📋 Copiar ID do Jogador",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13
		Instance.new("UICorner",CopyBtn).CornerRadius=UDim.new(0,8)
		CopyBtn.MouseButton1Click:Connect(function()
			if typeof(setclipboard)=="function"then
				pcall(function()setclipboard(tostring(p.UserId))end)
				sNotif("Copiado","ID copiado para a área de transferência!","Success")
			else
				sNotif("Erro","Seu executor não suporta setclipboard.","Error")
			end
		end)
	end

	cST("📜 HISTÓRICO DE ENTRADAS E SAÍDAS",sH)
	cTog("🔔 Notificações",sH,st.jelOn,function(v)st.jelOn=v end,"Notifications")
	local HistoryListFrame=Instance.new("Frame",sH)
	HistoryListFrame.Size,HistoryListFrame.BackgroundTransparency,HistoryListFrame.AutomaticSize=UDim2.new(1,0,0,0),1,Enum.AutomaticSize.Y
	local HistoryLayout=Instance.new("UIListLayout",HistoryListFrame)HistoryLayout.Padding,HistoryLayout.HorizontalAlignment,HistoryLayout.SortOrder=UDim.new(0,8),Enum.HorizontalAlignment.Center,Enum.SortOrder.LayoutOrder

	local trackedHistoryUsers={}
	local function aLH(p,et)
		if not p then return end
		if et=="JOIN"and trackedHistoryUsers[p.UserId]then return end
		if et=="JOIN"then trackedHistoryUsers[p.UserId]=true end
		if et=="EXIT"then trackedHistoryUsers[p.UserId]=nil end
		local ts,isJ=os.date("%H:%M:%S"),et=="JOIN"
		local aC=isJ and Color3.fromRGB(0,230,120)or Color3.fromRGB(255,65,85)
		local bC=isJ and Color3.fromRGB(25,42,32)or Color3.fromRGB(42,22,26)
		sJET(p,et)
		local IF=Instance.new("TextButton",HistoryListFrame)IF.Size,IF.BackgroundColor3,IF.AutoButtonColor,IF.Text=UDim2.new(1,-4,0,52),Color3.fromRGB(30,30,35),true,""
		Instance.new("UICorner",IF).CornerRadius=UDim.new(0,8)
		Instance.new("UIStroke",IF).Color=aC
		IF.MouseButton1Click:Connect(function()openPlayerProfileModal(p)end)
		local SB=Instance.new("Frame",IF)SB.Size,SB.BackgroundColor3,SB.BorderSizePixel=UDim2.new(0,5,1,0),aC,0
		Instance.new("UICorner",SB).CornerRadius=UDim.new(0,8)
		local AB=Instance.new("ImageLabel",IF)AB.Size,AB.Position,AB.BackgroundColor3,AB.BorderSizePixel=UDim2.new(0,36,0,36),UDim2.new(0,12,0.5,-18),bC,0
		Instance.new("UICorner",AB).CornerRadius=UDim.new(1,0)
		Instance.new("UIStroke",AB).Color=aC
		task.spawn(function()pcall(function()local c=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if c then AB.Image=c end end)end)
		local NL=Instance.new("TextLabel",IF)NL.Size,NL.Position,NL.BackgroundTransparency,NL.Text,NL.TextColor3,NL.Font,NL.TextSize,NL.TextXAlignment,NL.TextTruncate=UDim2.new(1,-185,0,20),UDim2.new(0,56,0,8),1,p.DisplayName.." (@"..p.Name..")",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,12,Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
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
	local SF=Instance.new("Frame",p)SF.Size,SF.BackgroundColor3=UDim2.new(1,0,0,65),Color3.fromRGB(42,42,45)
	Instance.new("UICorner",SF).CornerRadius=UDim.new(0,8)
	Instance.new("UIStroke",SF).Color=Color3.fromRGB(60,60,65)
	local TL=Instance.new("TextLabel",SF)TL.Size,TL.Position,TL.Text,TL.TextColor3,TL.Font,TL.TextSize,TL.BackgroundTransparency,TL.TextXAlignment=UDim2.new(1,-20,0,20),UDim2.new(0,12,0,6),n.." [ "..tostring(cV).." ]",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left
	local RL=Instance.new("TextLabel",SF)RL.Size,RL.Position,RL.Text,RL.TextColor3,RL.Font,RL.TextSize,RL.BackgroundTransparency,RL.TextXAlignment=UDim2.new(1,-20,0,14),UDim2.new(0,12,0,24),"Recomendado: "..rT,Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,1,Enum.TextXAlignment.Left
	local Tk=Instance.new("Frame",SF)Tk.Size,Tk.Position,Tk.BackgroundColor3=UDim2.new(1,-24,0,8),UDim2.new(0,12,0,46),Color3.fromRGB(25,25,28)
	Instance.new("UICorner",Tk).CornerRadius=UDim.new(1,0)
	local pI=math.clamp((cV-mV)/(mxV-mV),0,1)
	local F=Instance.new("Frame",Tk)F.Size,F.BackgroundColor3=UDim2.new(pI,0,1,0),CTh.A Instance.new("UICorner",F).CornerRadius=UDim.new(1,0)table.insert(TE.Accs,F)
	local K=Instance.new("Frame",Tk)K.Size,K.AnchorPoint,K.Position,K.BackgroundColor3=UDim2.new(0,18,0,18),Vector2.new(0.5,0.5),UDim2.new(pI,0,0.5,0),Color3.fromRGB(255,255,255)Instance.new("UICorner",K).CornerRadius=UDim.new(1,0)
	local KS=Instance.new("UIStroke",K)KS.Color,KS.Thickness=CTh.A,2 table.insert(TE.Accs,KS)
	local HB=Instance.new("TextButton",SF)HB.Size,HB.BackgroundTransparency,HB.Text=UDim2.new(1,0,1,0),1,""
	local drag=false
	local function upd(ip)
		local pX=math.clamp(ip.Position.X-Tk.AbsolutePosition.X,0,Tk.AbsoluteSize.X)
		local pc=pX/Tk.AbsoluteSize.X
		local vl=math.floor(mV+(mxV-mV)*pc)
		TS:Create(F,TweenInfo.new(0.05,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(pc,0,1,0)}):Play()
		TS:Create(K,TweenInfo.new(0.05,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(pc,0,0.5,0)}):Play()
		TL.Text=n.." [ "..tostring(vl).." ]"
		if ck then HC[ck]=vl saveC()end
		cb(vl)
	end
	HB.InputBegan:Connect(function(ip)if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then drag=true upd(ip)end end)
	UIS.InputEnded:Connect(function(ip)if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then drag=false end end)
	UIS.InputChanged:Connect(function(ip)if drag and(ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch)then upd(ip)end end)
	if ck then TE.IC[ck]=function()cb(cV)end end
end

local function cTSli(mV,mxV,cV,p,cb)
	local SF=Instance.new("Frame",p)SF.Size,SF.BackgroundColor3=UDim2.new(1,0,0,65),Color3.fromRGB(42,42,45)
	Instance.new("UICorner",SF).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",SF).Color=Color3.fromRGB(60,60,65)
	local TL=Instance.new("TextLabel",SF)TL.Size,TL.Position,TL.TextColor3,TL.Font,TL.TextSize,TL.BackgroundTransparency,TL.TextXAlignment=UDim2.new(0.5,-12,0,20),UDim2.new(0,12,0,6),Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left
	local TiL=Instance.new("TextLabel",SF)TiL.Size,TiL.Position,TiL.TextColor3,TiL.Font,TiL.TextSize,TiL.BackgroundTransparency,TiL.TextXAlignment=UDim2.new(0.5,-12,0,20),UDim2.new(0.5,0,0,6),CTh.A,Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Right table.insert(TE.Txs,TiL)
	local RL=Instance.new("TextLabel",SF)RL.Size,RL.Position,RL.Text,RL.TextColor3,RL.Font,RL.TextSize,RL.BackgroundTransparency,RL.TextXAlignment=UDim2.new(1,-20,0,14),UDim2.new(0,12,0,24),"Arraste para ajustar",Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,1,Enum.TextXAlignment.Left
	local Tk=Instance.new("Frame",SF)Tk.Size,Tk.Position,Tk.BackgroundColor3=UDim2.new(1,-24,0,8),UDim2.new(0,12,0,46),Color3.fromRGB(25,25,28)Instance.new("UICorner",Tk).CornerRadius=UDim.new(1,0)
	local pI=math.clamp((cV-mV)/(mxV-mV),0,1)
	local F=Instance.new("Frame",Tk)F.Size,F.BackgroundColor3=UDim2.new(pI,0,1,0),CTh.A Instance.new("UICorner",F).CornerRadius=UDim.new(1,0)table.insert(TE.Accs,F)
	local K=Instance.new("Frame",Tk)K.Size,K.AnchorPoint,K.Position,K.BackgroundColor3=UDim2.new(0,18,0,18),Vector2.new(0.5,0.5),UDim2.new(pI,0,0.5,0),Color3.fromRGB(255,255,255)Instance.new("UICorner",K).CornerRadius=UDim.new(1,0)
	local KS=Instance.new("UIStroke",K)KS.Color,KS.Thickness=CTh.A,2 table.insert(TE.Accs,KS)
	local function fUI(v)local h,m=math.floor(v),math.floor((v-math.floor(v))*60)local pt="Noite 🌙"if h>=6 and h<13 then pt="Dia ☀️"elseif h>=13 and h<18 then pt="Tarde 🌤️"end TL.Text="Período: "..pt TiL.Text=string.format("%02d:%02d",h,m)end
	fUI(cV)
	local HB=Instance.new("TextButton",SF)HB.Size,HB.BackgroundTransparency,HB.Text=UDim2.new(1,0,1,0),1,""
	local drag=false
	local function upd(ip)
		local pX=math.clamp(ip.Position.X-Tk.AbsolutePosition.X,0,Tk.AbsoluteSize.X)
		local pc=pX/Tk.AbsoluteSize.X
		local vl=mV+(mxV-mV)*pc
		TS:Create(F,TweenInfo.new(0.05,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(pc,0,1,0)}):Play()
		TS:Create(K,TweenInfo.new(0.05,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(pc,0,0.5,0)}):Play()
		fUI(vl)cb(vl)
	end
	HB.InputBegan:Connect(function(ip)if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then drag=true upd(ip)end end)
	UIS.InputEnded:Connect(function(ip)if ip.UserInputType==Enum.UserInputType.MouseButton1 or ip.UserInputType==Enum.UserInputType.Touch then drag=false end end)
	UIS.InputChanged:Connect(function(ip)if drag and(ip.UserInputType==Enum.UserInputType.MouseMovement or ip.UserInputType==Enum.UserInputType.Touch)then upd(ip)end end)
	return function(nV,ig)if drag and ig then return end local pc=math.clamp((nV-mV)/(mxV-mV),0,1)F.Size=UDim2.new(pc,0,1,0)K.Position=UDim2.new(pc,0,0.5,0)fUI(nV)end
end

local function cEGui(tM)local r,h=tM:FindFirstChild("HumanoidRootPart"),tM:FindFirstChildOfClass("Humanoid")if not r or not h then return nil end local bg=Instance.new("BillboardGui")bg.Name,bg.Adornee,bg.Size,bg.StudsOffset,bg.AlwaysOnTop,bg.Parent="ESPGui",r,UDim2.new(0,400,0,45),Vector3.new(0,3.5,0),true,SG local el=Instance.new("TextLabel",bg)el.Size,el.BackgroundTransparency,el.RichText,el.TextStrokeTransparency,el.Font,el.TextSize,el.TextYAlignment=UDim2.new(1,0,1,0),1,true,0.5,Enum.Font.GothamBold,13,Enum.TextYAlignment.Center return{Gui=bg,Humanoid=h,Root=r,Label=el,Model=tM}end
local function cETb(tb)for _,d in pairs(tb)do if d.Gui then pcall(function()d.Gui:Destroy()end)end end table.clear(tb)end

local espUpdateClock=0
local function uESP()
	if cn.esp then cn.esp:Disconnect()cn.esp=nil end
	if not st.enOn and not st.epOn then return end
	cn.esp=RS.Heartbeat:Connect(function(dt)
		local lC=LP.Character
		local lR=lC and lC:FindFirstChild("HumanoidRootPart")
		if not lR then return end
		espUpdateClock=espUpdateClock+dt
		local shouldUpdateText=espUpdateClock>=0.15
		if shouldUpdateText then espUpdateClock=0 end
		if st.epOn then
			for _,p in pairs(P:GetPlayers())do
				if p~=LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")and p.Character:FindFirstChild("Humanoid")then
					if not tPly[p]or tPly[p].Model~=p.Character then
						if tPly[p]and tPly[p].Gui then pcall(function()tPly[p].Gui:Destroy()end)end
						tPly[p]=cEGui(p.Character)
					end
				end
			end
			for p,d in pairs(tPly)do
				if not p or not p.Parent or not p.Character or not d.Humanoid or d.Humanoid.Health<=0 or d.Model~=p.Character then
					if d.Gui then pcall(function()d.Gui:Destroy()end)end
					tPly[p]=nil
				else
					local dist=(lR.Position-d.Root.Position).Magnitude
					if dist>st.espMaxDistance then
						if d.Gui.Enabled then d.Gui.Enabled=false end
					else
						if not d.Gui.Enabled then d.Gui.Enabled=true end
						if shouldUpdateText then
							d.Label.Text=string.format('<b><font color="%s">%s</font> | <font color="%s">HP: %s</font> | <font color="%s">%d studs</font></b>',ECol.PName,p.Name,ECol.PHP,math.floor(d.Humanoid.Health),ECol.PDist,math.floor(dist))
						end
					end
				end
			end
		elseif next(tPly)then cETb(tPly)end

		if st.enOn then
			for m in pairs(CNPCs)do if m.Parent and not tNPC[m]then tNPC[m]=cEGui(m)end end
			for m,d in pairs(tNPC)do
				if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health<=0 or not CNPCs[m]then
					if d.Gui then pcall(function()d.Gui:Destroy()end)end
					tNPC[m]=nil
				else
					local dist=(lR.Position-d.Root.Position).Magnitude
					if dist>st.espMaxDistance then
						if d.Gui.Enabled then d.Gui.Enabled=false end
					else
						if not d.Gui.Enabled then d.Gui.Enabled=true end
						if shouldUpdateText then
							d.Label.Text=string.format('<b><font color="%s">NAME: %s</font><br /><font color="%s">HP: %s</font><br /><font color="%s">Dist: %s</font></b>',ECol.NName,m.Name,ECol.NHP,math.floor(d.Humanoid.Health),ECol.NDist,math.floor(dist))
						end
					end
				end
			end
		elseif next(tNPC)then cETb(tNPC)end
	end)
end

local function iHN(n)
	if not n:FindFirstChild("Humanoid")or P:GetPlayerFromCharacter(n)or n.Humanoid.Health<=0 then return false end
	for _,c in ipairs(n:GetChildren())do if c:IsA("Tool")then return true end end
	local nm,h=string.lower(n.Name),{"zombie","enemy","boss","killer","monster","soldier","mutant","dummy","bot","hostile","demon","beast","guard","slayer","vampire","werewolf","criminal","thief","attacker","infect","scp","entity","nextbot"}
	for _,v in ipairs(h)do if string.find(nm,v)then return true end end
	if n.Humanoid.MaxHealth>105 and n.Humanoid.MaxHealth<math.huge then return true end
	for _,d in ipairs(n:GetDescendants())do if d:IsA("Script")or d:IsA("LocalScript")then local s=string.lower(d.Name)if string.find(s,"damage")or string.find(s,"kill")or string.find(s,"attack")then return true end end end
	return false
end

local function cDEsp(m)
	local r=m:FindFirstChild("HumanoidRootPart")if not r then return end
	local bg=Instance.new("BillboardGui")bg.Name,bg.Adornee,bg.Size,bg.StudsOffset,bg.AlwaysOnTop,bg.Parent="DangerESP",r,UDim2.new(0,40,0,40),Vector3.new(0,6,0),true,SG
	local ic=Instance.new("TextLabel",bg)ic.Size,ic.BackgroundTransparency,ic.Text,ic.TextSize=UDim2.new(1,0,1,0),1,"⚠️",16
	task.spawn(function()while bg.Parent do TS:Create(ic,TweenInfo.new(0.5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{TextSize=22}):Play()break end end)
	return{Gui=bg,Model=m,Humanoid=m:FindFirstChild("Humanoid")}
end

local function uDEsp()
	if cn.dEsp then cn.dEsp:Disconnect()cn.dEsp=nil end
	if not st.dEspOn then return end
	cn.dEsp=RS.Heartbeat:Connect(function()
		for m in pairs(CNPCs)do if m.Parent and not tDNPC[m]and iHN(m)then tDNPC[m]=cDEsp(m)end end
		for m,d in pairs(tDNPC)do if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health<=0 or not CNPCs[m]then if d.Gui then pcall(function()d.Gui:Destroy()end)end tDNPC[m]=nil end end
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
				local t,n,c,cam=L.ClockTime,false,LP.Character,W.CurrentCamera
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
	if st.fpsOn==state then return end
	st.fpsOn=state
	HC.FpsBoost=state
	saveC()
	if state then
		if st.shOn then st.shOn=false HC.Shaders=false saveC()end
		L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale,L.GlobalShadows=0,0,false
		clrCE()rLig()
		task.spawn(function()
			for _,obj in ipairs(W:GetDescendants())do
				if obj:IsA("BasePart")then
					if not originalPartsData[obj]then originalPartsData[obj]={Material=obj.Material,Reflectance=obj.Reflectance}end
					obj.Material,obj.Reflectance=Enum.Material.SmoothPlastic,0
				elseif obj:IsA("Decal")or obj:IsA("Texture")then
					if not originalPartsData[obj]then originalPartsData[obj]={Transparency=obj.Transparency}end
					obj.Transparency=1
				elseif obj:IsA("ParticleEmitter")or obj:IsA("Trail")or obj:IsA("Beam")or obj:IsA("Fire")or obj:IsA("Smoke")or obj:IsA("Sparkles")then
					if not originalPartsData[obj]then originalPartsData[obj]={Enabled=obj.Enabled}end
					obj.Enabled=false
				end
			end
		end)
	else
		uLig()
		task.spawn(function()
			for obj,data in pairs(originalPartsData)do
				if obj and obj.Parent then
					if obj:IsA("BasePart")then obj.Material,obj.Reflectance=data.Material or Enum.Material.Plastic,data.Reflectance or 0
					elseif obj:IsA("Decal")or obj:IsA("Texture")then obj.Transparency=data.Transparency or 0
					elseif obj:IsA("ParticleEmitter")or obj:IsA("Trail")or obj:IsA("Beam")or obj:IsA("Fire")or obj:IsA("Smoke")or obj:IsA("Sparkles")then obj.Enabled=data.Enabled~=false end
				end
			end
			table.clear(originalPartsData)
		end)
	end
end

-- Gráficos, Tempo, ESP e Player
do
	cST("✨ GRÁFICOS",sM)
	local ftU
	cTog("✨ Shaders",sM,st.shOn,function(s)st.shOn=s uLig()end,"Shaders")
	ftU=cTog("🥔 Booster FPS",sM,st.fpsOn,function(s)
		if s and st.shOn then sNotif("Erro","Desative Shaders primeiro.","Error") st.fpsOn=false HC.FpsBoost=false saveC() if ftU then ftU(false)end return end
		applyBoostState(s)
		sNotif("FPS Booster",s and"Qualidade reduzida para máxima mobilidade e desempenho!"or"Booster FPS desativado. Qualidade restaurada.",s and"Success"or"Info")
	end,"FpsBoost")
	cTog("🌫️ Desfoque Parede",sM,st.wbOn,function(s)st.wbOn=s if not s then local b=L:FindFirstChild("VortexWallBlur")if b then b.Size=0 end end end,"WallBlur")
	cTog("🌫️ Neblina",sM,st.fgOn,function(s)st.fgOn=s uLig()end,"Fog")
	local lCR=CFrame.new()
	cTog("🌀 Motion Blur",sM,st.mbOn,function(s)
		st.mbOn=s
		if s then
			local b=Instance.new("BlurEffect",L)b.Name,b.Size="VortexMotionBlur",0
			local c=W.CurrentCamera if c then lCR=c.CFrame-c.CFrame.Position end
			cn.mb=RS.RenderStepped:Connect(function()
				local cam=W.CurrentCamera if not cam then return end
				local rot=cam.CFrame-cam.CFrame.Position
				local d=math.clamp(rot.LookVector:Dot(lCR.LookVector),-1,1)
				local tB=math.clamp(math.deg(math.acos(d))*1.5,0,30)
				b.Size,lCR=b.Size+(tB-b.Size)*0.2,rot
			end)
		else
			if cn.mb then cn.mb:Disconnect()cn.mb=nil end
			local b=L:FindFirstChild("VortexMotionBlur")if b then pcall(function()b:Destroy()end)end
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
			sNotif("Fullbright","Iluminação máxima ativada para mapas escuros!","Success")
		else
			if cn.fb then cn.fb:Disconnect()cn.fb=nil end
			rLig()
			sNotif("Fullbright","Fullbright desativado.","Info")
		end
	end,"Fullbright")
	cTog("🔦 Luz Player",sM,st.plOn,function(s)
		st.plOn=s
		if s then
			cn.pl=RS.Heartbeat:Connect(function()
				local c=LP.Character if c and c:FindFirstChild("HumanoidRootPart")then
					local h=c.HumanoidRootPart
					if not h:FindFirstChild("VortexPlayerLight")then
						local l=Instance.new("PointLight",h)l.Name,l.Brightness,l.Range,l.Shadows,l.Color="VortexPlayerLight",3,60,false,Color3.new(1,1,1)
					end
				end
			end)
		else
			if cn.pl then cn.pl:Disconnect()cn.pl=nil end
			local c=LP.Character if c and c:FindFirstChild("HumanoidRootPart")then local l=c.HumanoidRootPart:FindFirstChild("VortexPlayerLight")if l then pcall(function()l:Destroy()end)end end
		end
	end,"PlayerLight")

	cST("⏰ TEMPO",sM)
	local manualT=L.ClockTime
	local uTSUI=cTSli(0,24,L.ClockTime,sM,function(v)manualT=v L.ClockTime=v end)
	cTog("🔄 Auto Tempo",sM,st.atOn,function(s)
		st.atOn=s
		if s then
			if cn.mt then cn.mt:Disconnect()cn.mt=nil end
			cn.at=RS.RenderStepped:Connect(function(dt)L.ClockTime=(L.ClockTime+(0.4*dt))%24 manualT=L.ClockTime if uTSUI then uTSUI(L.ClockTime,true)end end)
		else
			if cn.at then cn.at:Disconnect()cn.at=nil end
			if not cn.mt then cn.mt=RS.RenderStepped:Connect(function()L.ClockTime=manualT end)end
		end
	end,"AutoTime")
	if not st.atOn then cn.mt=RS.RenderStepped:Connect(function()L.ClockTime=manualT end)end

	local rainLoop,rPrt,rEmt
	local function stpR()if rEmt then rEmt.Enabled=false end end
	local function stRt()
		if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart")then return end
		if not rPrt then
			rPrt=Instance.new("Part")rPrt.Name,rPrt.Anchored,rPrt.CanCollide,rPrt.Transparency,rPrt.Size,rPrt.Parent="VtxRain",true,false,1,Vector3.new(150,1,150),W
			rEmt=Instance.new("ParticleEmitter",rPrt)rEmt.Texture,rEmt.Rate,rEmt.Speed,rEmt.Lifetime,rEmt.EmissionDirection="rbxassetid://2273224484",600,NumberRange.new(60,80),NumberRange.new(1.5,2.5),Enum.NormalId.Bottom
			rEmt.Size,rEmt.Color,rEmt.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.3),NumberSequenceKeypoint.new(1,0.3)}),ColorSequence.new(Color3.fromRGB(150,170,200)),NumberSequence.new(0.5)
		end
		task.spawn(function()rEmt.Enabled=true local d=math.random(10,20)local sT=tick()while st.rrOn and(tick()-sT<d)and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")do rPrt.CFrame=LP.Character.HumanoidRootPart.CFrame*CFrame.new(0,50,0)task.wait(0.1)end stpR()end)
	end
	cTog("🌧️ Chuva Aleatória (15% Chance)",sM,st.rrOn,function(s)
		st.rrOn=s
		if s then rainLoop=task.spawn(function()while st.rrOn do task.wait(5)if math.random(1,100)<=15 then stRt()task.wait(25)end end end)
		else if rainLoop then task.cancel(rainLoop)rainLoop=nil end stpR()end
	end,"RandomRain")

	cST("👁️ ESP",sE)
	cTog("👤 ESP Player",sE,st.epOn,function(s)st.epOn=s if not s then cETb(tPly)end uESP()end,"ESPPlayer")
	cTog("🤖 ESP NPC",sE,st.enOn,function(s)st.enOn=s if not s then cETb(tNPC)end uESP()end,"ESPNPC")
	cTog("⚠️ Alerta NPC Hostil",sE,st.dEspOn,function(s)st.dEspOn=s if not s then cETb(tDNPC)end uDEsp()end,"DangerESP")
	cSli("O QUÃO LONGE O ESP VAI","0 a 1000 studs",0,1000,st.espMaxDistance,sE,function(v)st.espMaxDistance=v HC.ESPMaxDistance=v saveC()end,"ESPMaxDistance")

	cST("🎨 CORES",sE)
	local function cECBtn(n,c3,hc)
		local b=Instance.new("TextButton",sE)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize=UDim2.new(1,0,0,32),Color3.fromRGB(45,45,45),"🎨 "..n,c3,Enum.Font.GothamBold,12
		Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
		b.MouseButton1Click:Connect(function()ECol.PName,ECol.NName=hc,hc end)
	end
	cECBtn("Branco",Color3.fromRGB(255,255,255),"#FFFFFF")
	cECBtn("Amarelo",Color3.fromRGB(255,215,0),"#FFD700")
	cECBtn("Roxo",Color3.fromRGB(176,38,255),"#B026FF")
	cECBtn("Verde",Color3.fromRGB(50,205,50),"#32CD32")
	cECBtn("Rosa",Color3.fromRGB(255,20,147),"#FF1493")

	cST("👤 MODS",sP)
	cTog("🌀 TeleportTool",sP,st.ttOn,function(s)st.ttOn=s if s then gTT()else rTT()end end,"TeleportTool")
	cTog("⚡ Instant Interact",sP,st.iiOn,function(s)
		st.iiOn=s
		if s then
			for _,p in pairs(W:GetDescendants())do if p:IsA("ProximityPrompt")then p.HoldDuration=0 end end
			cn.ii=PPS.PromptShown:Connect(function(p)p.HoldDuration=0 end)
		elseif cn.ii then cn.ii:Disconnect()cn.ii=nil end
	end,"InstantInteract")

	cTog("⚡ Mods Player",sP,st.pmOn,function(s)
		st.pmOn=s
		if s then
			cn.pm=RS.Stepped:Connect(function()
				if W.CurrentCamera then W.CurrentCamera.FieldOfView=st.pFov end
				local c=LP.Character
				if c then
					local h=c:FindFirstChildOfClass("Humanoid")
					local hrp=c:FindFirstChild("HumanoidRootPart")
					if h then
						h.UseJumpPower=true
						if h.WalkSpeed~=st.pSpd then h.WalkSpeed=st.pSpd end
						local blockedByMoai=hrp and isNearAnyMoai(hrp.Position)
						if blockedByMoai then
							forceAntiJumpNow(h)
						elseif not moaiJumpLocked and h.JumpPower~=st.pJmp then
							h.JumpPower=st.pJmp
						end
					end
				end
			end)
		else
			if cn.pm then cn.pm:Disconnect()cn.pm=nil end
			local c=LP.Character
			if c and c:FindFirstChildOfClass("Humanoid")then
				local h=c.Humanoid
				h.WalkSpeed=16
				if not moaiJumpLocked then h.JumpPower=50 end
			end
			if W.CurrentCamera then W.CurrentCamera.FieldOfView=70 end
		end
	end,"PlayerMods")

	cTog("⚡ No Cooldown (Instantâneo)",sP,st.ncOn,function(s)
		st.ncOn=s
		if s then
			cn.nc=RS.Stepped:Connect(function()
				local function cleanTools(cont)
					if not cont then return end
					for _,t in ipairs(cont:GetChildren())do
						if t:IsA("Tool")then
							t.Enabled=true
							pcall(function()
								if t.Cooldown then t.Cooldown=0 end
								for _,v in ipairs(t:GetDescendants())do
									if v:IsA("NumberValue")or v:IsA("IntValue")then
										local ln=string.lower(v.Name)
										if string.find(ln,"cooldown")or string.find(ln,"cd")or string.find(ln,"time")or string.find(ln,"delay")then v.Value=0 end
									end
								end
							end)
						end
					end
				end
				cleanTools(LP.Character)
				cleanTools(LP:FindFirstChild("Backpack"))
			end)
		elseif cn.nc then cn.nc:Disconnect()cn.nc=nil end
	end,"NoCooldown")

	cTog("🚀 Inf Jump",sP,st.ijOn,function(s)
		st.ijOn=s
		if s then
			cn.ij=UIS.JumpRequest:Connect(function()
				local c=LP.Character
				local h=c and c:FindFirstChildOfClass("Humanoid")
				local hrp=c and c:FindFirstChild("HumanoidRootPart")
				if c and h and hrp then
					if isNearAnyMoai(hrp.Position)then
						forceAntiJumpNow(h)
						return
					end
					h:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end)
		elseif cn.ij then cn.ij:Disconnect()cn.ij=nil end
	end,"InfJump")

	cTog("👻 Noclip",sP,st.nclOn,function(s)
		st.nclOn=s HC.Noclip=s saveC()
		if s then
			sNotif("Aviso Noclip","Ativado! Cuidado: em alguns jogos o NOCLIP pode ser detectado como Exploração Indevida.","Error")
			if cn.ncl then cn.ncl:Disconnect()end
			cn.ncl=RS.Stepped:Connect(function()
				local c=LP.Character if c then for _,part in ipairs(c:GetDescendants())do if part:IsA("BasePart")then part.CanCollide=false end end end
			end)
		else
			if cn.ncl then cn.ncl:Disconnect()cn.ncl=nil end
			local c=LP.Character if c then for _,part in ipairs(c:GetDescendants())do if part:IsA("BasePart")and part.Name~="HumanoidRootPart"then part.CanCollide=true end end end
			sNotif("Noclip","Noclip desativado com segurança.","Info")
		end
	end,"Noclip")

	cTog("🛡️ Anti-Effect",sP,st.antiEffectOn,function(s)
		st.antiEffectOn=s HC.AntiEffect=s saveC()
		if s then
			if cn.ae then cn.ae:Disconnect()end
			cn.ae=RS.RenderStepped:Connect(function()
				if not st.antiEffectOn then return end
				pcall(function()
					local pGui=LP:FindFirstChildOfClass("PlayerGui")
					if pGui then
						for _,obj in ipairs(pGui:GetDescendants())do
							if obj and obj.Parent then
								if obj:IsA("ScreenGui")or obj:IsA("Frame")or obj:IsA("ImageLabel")then
									local n=string.lower(obj.Name)
									if string.find(n,"flashbang")or string.find(n,"moai")or string.find(n,"flash")or string.find(n,"blind")or string.find(n,"white")then
										if obj:IsA("ScreenGui")then obj.Enabled=false end
										if obj:IsA("Frame")or obj:IsA("ImageLabel")then obj.Visible=false obj.BackgroundTransparency=1 end
									end
								elseif obj:IsA("LocalScript")then
									local n=string.lower(obj.Name)
									if string.find(n,"flashbang")or string.find(n,"moai")then obj.Disabled=true end
								end
							end
						end
					end
					for _,eff in ipairs(L:GetChildren())do
						if eff and eff.Parent and(eff:IsA("ColorCorrectionEffect")or eff:IsA("BlurEffect")or eff:IsA("BloomEffect"))then
							local n=string.lower(eff.Name)
							if string.find(n,"flash")or string.find(n,"moai")or string.find(n,"bang")or(eff:IsA("ColorCorrectionEffect")and eff.Brightness>=0.8 and eff.Name~="VortexCC"and eff.Name~="VortexDeathFade")then
								pcall(function()eff:Destroy()end)
							end
						end
					end
				end)
			end)
			sNotif("Anti-Effect","Anti-Effect ativado!","Success")
		else
			if cn.ae then cn.ae:Disconnect()cn.ae=nil end
			sNotif("Anti-Effect","Anti-Effect desativado.","Info")
		end
	end,"AntiEffect")

	cTog("🗿 Anti-Moai / Estátua (Loop 4s + Anti-Sit & Anti-Pulo)",sP,st.antiStatueOn,function(s)
		st.antiStatueOn=s HC.AntiStatue=s saveC()
		if s then
			scanWorkspaceForStatues()
			setupAntiStatueDefense(LP.Character)
			startFourSecondMoaiLoop()
			sNotif("Anti-Moai","Ativado: loop de 4s forçando anti-pulo e anti-sentar.","Success")
		else
			moaiNotifiedForCurrentCycle=false
			local c=LP.Character
			restoreNormalMoaiState(c,c and c:FindFirstChildOfClass("Humanoid"))
			sNotif("Anti-Moai","Desativado.","Info")
		end
	end,"AntiStatue")

	cSli("🗿 Distância Peso Moai","20 a 35 studs",5,80,st.moaiHeavyRadius,sP,function(v)st.moaiHeavyRadius=v HC.MoaiHeavyRadius=v saveC()end,"MoaiHeavyRadius")
	cSli("🏃 WalkSpeed","16 a 50",16,200,st.pSpd,sP,function(v)st.pSpd=v if st.pmOn then local c=LP.Character if c and c:FindFirstChildOfClass("Humanoid")then c.Humanoid.WalkSpeed=v end end end,"WalkSpeed")
	cSli("🦘 JumpPower","50 a 100",50,300,st.pJmp,sP,function(v)st.pJmp=v if st.pmOn and not moaiJumpLocked then local c=LP.Character if c and c:FindFirstChildOfClass("Humanoid")then c.Humanoid.JumpPower=v end end end,"JumpPower")
	cSli("🔭 FOV","70 a 90",70,120,st.pFov,sP,function(v)st.pFov=v end,"FOV")
end

-- Proteção e Temas isolados
do
	cST("🛡️ PROTEÇÃO",sPr)
	cTog("🛡️ Anti-Fling",sPr,st.afOn,function(s)
		st.afOn=s
		if s then
			if cn.af then cn.af:Disconnect()end
			cn.af=RS.Stepped:Connect(function()
				if not st.afOn then return end
				local c=LP.Character if not c then return end
				for _,p in pairs(c:GetChildren())do if p:IsA("BasePart")then if p.Velocity.Magnitude>1000 then p.Velocity=Vector3.new(0,0,0)end if p.RotVelocity.Magnitude>1000 then p.RotVelocity=Vector3.new(0,0,0)end end end
				for _,op in pairs(P:GetPlayers())do
					if op~=LP and op.Character and not isLoopFriendRestricted(op)then
						for _,oprt in pairs(op.Character:GetChildren())do
							if oprt:IsA("BasePart")then
								oprt.CanCollide=false
								if oprt.Velocity.Magnitude>100 then oprt.Velocity=Vector3.new(0,0,0)end
								if oprt.RotVelocity.Magnitude>100 then oprt.RotVelocity=Vector3.new(0,0,0)end
							end
						end
					end
				end
			end)
		elseif cn.af then cn.af:Disconnect()cn.af=nil end
	end,"AntiFling")

	cTog("🛡️ Proteção Física Do Menu",sPr,st.mpOn,function(s)
		st.mpOn=s HC.MenuProtection=s saveC()
		if s then
			sNotif("Proteção","Menu protegido contra remoção da tela (Auto-Save ativo).","Success")
			if cn.mp then cn.mp:Disconnect()end
			cn.mp=RS.RenderStepped:Connect(function()
				if not st.mpOn or not MF or not MF.Parent then return end
				local cam=W.CurrentCamera if not cam then return end
				local vSize,pos,size=cam.ViewportSize,MF.AbsolutePosition,MF.AbsoluteSize
				if pos.X+size.X<50 or pos.X>vSize.X-50 or pos.Y+size.Y<50 or pos.Y>vSize.Y-50 then
					MF.Position=UDim2.new(0.5,-240,0.5,-265)
				end
			end)
		else
			if cn.mp then cn.mp:Disconnect()cn.mp=nil end
			sNotif("Proteção","Proteção Física do Menu desativada.","Info")
		end
	end,"MenuProtection")

	local antiLagState,boostTriggerTime="IDLE",0
	cTog("⚡ Anti-Lag / FPS Booster",sPr,st.antiLagOn,function(s)
		st.antiLagOn=s HC.AntiLag=s saveC() antiLagState="IDLE"
		if cn.al then cn.al:Disconnect()cn.al=nil end
		if s then
			sNotif("Proteção","Auto-Anti-Lag ativado (Auto-Save ativo)!","Success")
			cn.al=RS.RenderStepped:Connect(function(dt)
				if not st.antiLagOn then return end
				local fps,now=1/dt,tick()
				if antiLagState=="IDLE"and fps>=7 and fps<=10 then
					antiLagState="BOOSTED" boostTriggerTime=now applyBoostState(true)
				elseif antiLagState=="BOOSTED"and fps>12 and(now-boostTriggerTime>=5)then
					antiLagState="IDLE" applyBoostState(false)
				end
			end)
		else
			applyBoostState(false)
		end
	end,"AntiLag")

	local lSCf=nil
	cTog("🌌 Anti-Void",sPr,st.avOn,function(s)
		st.avOn=s
		if s then
			local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
			cn.av=RS.Heartbeat:Connect(function()
				if not st.avOn then return end
				local c=LP.Character if not c then return end
				local h,hu=c:FindFirstChild("HumanoidRootPart"),c:FindFirstChildOfClass("Humanoid")
				if not h or not hu or hu.Health<=0 then return end
				rp.FilterDescendantsInstances={c}
				if hu.FloorMaterial~=Enum.Material.Air and h.Position.Y>-5 then lSCf=h.CFrame end
				local groundCheck=W:Raycast(h.Position+Vector3.new(0,5,0),Vector3.new(0,-200,0),rp)
				if h.Position.Y<-10 or(not groundCheck and h.Position.Y<5)then
					h.AssemblyLinearVelocity,h.AssemblyAngularVelocity=Vector3.new(0,0,0),Vector3.new(0,0,0)
					pcall(function()h.Velocity,h.RotVelocity=Vector3.new(0,0,0),Vector3.new(0,0,0)end)
					local sCF=(lSCf and lSCf.Position.Y>0)and(lSCf+Vector3.new(0,3,0))or nil
					if not sCF then local sl=W:FindFirstChildWhichIsA("SpawnLocation",true)if sl then sCF=sl.CFrame+Vector3.new(0,5,0)end end
					if not sCF then local cr=W:Raycast(Vector3.new(h.Position.X,500,h.Position.Z),Vector3.new(0,-1000,0),rp)if cr and cr.Position then sCF=CFrame.new(cr.Position+Vector3.new(0,5,0))end end
					h.CFrame=sCF or CFrame.new(0,50,0)
					sNotif("🛡️","Salvo do Void!","Success")
				end
			end)
		elseif cn.av then cn.av:Disconnect()cn.av=nil end
	end,"AntiVoid")

	cTog("🚫 Anti-AFK",sPr,st.aaOn,function(s)
		st.aaOn=s
		if s then cn.aa=LP.Idled:Connect(function()VU:CaptureController()VU:ClickButton2(Vector2.new())end)
		elseif cn.aa then cn.aa:Disconnect()cn.aa=nil end
	end,"AntiAfk")

	cTog("🔄 Auto-Rejoin (Anti-Disconnect)",sPr,st.arOn,function(s)
		st.arOn=s
		if s then cn.ar=game:GetService("GuiService").ErrorMessageChanged:Connect(function()task.wait(1.5)game:GetService("TeleportService"):Teleport(game.PlaceId,LP)end)
		elseif cn.ar then cn.ar:Disconnect()cn.ar=nil end
	end,"AutoRejoin")

	local function cTBtn(n,mc,tc,ac,tk)
		local b=Instance.new("TextButton",sTh)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize=UDim2.new(1,0,0,40),Color3.fromRGB(45,45,45),"🎨 "..n,ac,Enum.Font.GothamBold,14
		Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
		b.MouseButton1Click:Connect(function()appT(mc,tc,ac,tk)end)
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

-- Defense & Combat
do
	local orderIdx=1
	local function nextOrder()local o=orderIdx orderIdx=orderIdx+1 return o end

	local potionCooldowns=setmetatable({},{__mode="k"})
	local trackedPotions3=setmetatable({},{__mode="k"})
	local isGrabPipelineBusy=false

	local function isPlayerOrCharacterDescendant(obj)
		if not obj then return false end
		if LP.Character and(obj==LP.Character or obj:IsDescendantOf(LP.Character))then return true end
		local bp=LP:FindFirstChild("Backpack")
		if bp and(obj==bp or obj:IsDescendantOf(bp))then return true end
		for _,plr in ipairs(P:GetPlayers())do
			if plr.Character and(obj==plr.Character or obj:IsDescendantOf(plr.Character))then return true end
		end
		return false
	end

	local function getExactHealthPotion3Root(obj)
		if not obj or not obj.Parent then return nil end
		if isPlayerOrCharacterDescendant(obj)then return nil end
		if not obj:IsDescendantOf(W)then return nil end
		if obj.Name=="HealthPotion3"then
			local parentAnc=obj.Parent and obj.Parent:FindFirstAncestor("HealthPotion3")
			if not parentAnc and obj.Parent and obj.Parent.Name=="HealthPotion3"then
				return obj.Parent
			end
			return obj
		end
		local anc=obj:FindFirstAncestor("HealthPotion3")
		if anc and not isPlayerOrCharacterDescendant(anc)and anc:IsDescendantOf(W)then
			return anc
		end
		return nil
	end

	local function isStrictHealthPotion3(obj)
		if not obj or not obj.Parent then return false end
		if isPlayerOrCharacterDescendant(obj)then return false end
		if not obj:IsDescendantOf(W)then return false end
		return obj.Name=="HealthPotion3"
	end

	local function resolvePotion3Part(potionObj)
		if not potionObj or not potionObj.Parent then return nil end
		if potionObj:IsA("BasePart")then return potionObj end
		if potionObj:IsA("Tool")then
			local glass=potionObj:FindFirstChild("Glass")
			if glass and glass:IsA("BasePart")then return glass end
			local h=potionObj:FindFirstChild("Handle")
			if h and h:IsA("BasePart")then return h end
			return potionObj:FindFirstChildWhichIsA("BasePart",true)
		end
		if potionObj:IsA("Model")then
			if potionObj.PrimaryPart and potionObj.PrimaryPart:IsA("BasePart")then return potionObj.PrimaryPart end
			return potionObj:FindFirstChildWhichIsA("BasePart",true)
		end
		return potionObj:FindFirstChildWhichIsA("BasePart",true)
	end

	local function findPotion3OnlyInteractables(potionObj,part)
		local detectors,prompts={},{}
		local seen={}
		local function scanContainer(container,recursive)
			if not container or not container.Parent or container==W or container:IsA("Folder")or isPlayerOrCharacterDescendant(container)then return end
			if container:IsA("ClickDetector")and not seen[container]then
				seen[container]=true
				table.insert(detectors,container)
			elseif container:IsA("ProximityPrompt")and not seen[container]then
				seen[container]=true
				table.insert(prompts,container)
			end
			local list=recursive and container:GetDescendants()or container:GetChildren()
			for _,d in ipairs(list)do
				if not seen[d]and not isPlayerOrCharacterDescendant(d)then
					if d:IsA("ClickDetector")then
						seen[d]=true
						table.insert(detectors,d)
					elseif d:IsA("ProximityPrompt")then
						seen[d]=true
						table.insert(prompts,d)
					end
				end
			end
		end

		scanContainer(potionObj,true)
		scanContainer(part,true)

		local p1=potionObj and potionObj.Parent
		if p1 and p1~=W and not p1:IsA("Folder")then
			scanContainer(p1,false)
		end

		return detectors,prompts
	end

	local function triggerInvisiblePotion3Detector(potionObj,part)
		if not st.autoCollectPotionOn or not isStrictHealthPotion3(potionObj)then return end
		local detectors,prompts=findPotion3OnlyInteractables(potionObj,part)

		for _,cd in ipairs(detectors)do
			if cd and cd.Parent and typeof(fireclickdetector)=="function"then
				pcall(function()fireclickdetector(cd,0)end)
				pcall(function()fireclickdetector(cd)end)
			end
		end

		for _,pp in ipairs(prompts)do
			if pp and pp.Parent then
				pcall(function()pp.HoldDuration=0 end)
				if typeof(fireproximityprompt)=="function"then
					pcall(function()fireproximityprompt(pp)end)
				end
			end
		end
	end

	local function registerPotion3Candidate(obj)
		local root=getExactHealthPotion3Root(obj)
		if isStrictHealthPotion3(root)then
			trackedPotions3[root]=true
		end
	end

	local function rebuildPotion3CacheOnce()
		table.clear(trackedPotions3)
		for _,d in ipairs(W:GetDescendants())do
			if d.Name=="HealthPotion3"then
				registerPotion3Candidate(d)
			end
		end
	end

	local function executeClickThenGrabPipeline(potionObj)
		if not st.autoCollectPotionOn or isGrabPipelineBusy then return end
		local exactRoot=getExactHealthPotion3Root(potionObj)
		if not isStrictHealthPotion3(exactRoot)then
			trackedPotions3[potionObj]=nil
			return
		end

		local now=os.clock()
		if now-(potionCooldowns[exactRoot] or 0)<1.2 then return end

		local char=LP.Character
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum or hum.Health<=0 then return end

		local part=resolvePotion3Part(exactRoot)
		if not part then return end

		isGrabPipelineBusy=true
		potionCooldowns[exactRoot]=now

		task.spawn(function()
			pcall(function()
				if not st.autoCollectPotionOn or not isStrictHealthPotion3(exactRoot)or not part.Parent then return end

				local returnCF=hrp.CFrame
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
				hrp.CFrame=CFrame.new(part.Position+Vector3.new(0,1.2,0))

				task.wait(0.03)
				triggerInvisiblePotion3Detector(exactRoot,part)
				task.wait(0.03)
				if isStrictHealthPotion3(exactRoot)and part.Parent then
					triggerInvisiblePotion3Detector(exactRoot,part)
				end

				if isStrictHealthPotion3(exactRoot)and part and part.Parent and typeof(firetouchinterest)=="function"then
					pcall(function()
						firetouchinterest(hrp,part,0)
						task.wait(0.02)
						firetouchinterest(hrp,part,1)
					end)
				end

				task.wait(0.03)
				if hrp and hrp.Parent and hum.Health>0 then
					hrp.AssemblyLinearVelocity=Vector3.zero
					hrp.AssemblyAngularVelocity=Vector3.zero
					hrp.CFrame=returnCF
				end
			end)
			isGrabPipelineBusy=false
		end)
	end

	local function scanClickThenGrabCycle()
		if not st.autoCollectPotionOn or isGrabPipelineBusy then return end
		local char=LP.Character
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		local now=os.clock()
		local bestRoot,bestDist=nil,math.huge

		for root,_ in pairs(trackedPotions3)do
			if not isStrictHealthPotion3(root)then
				trackedPotions3[root]=nil
			elseif(now-(potionCooldowns[root] or 0))>=1.2 then
				local part=resolvePotion3Part(root)
				local dist=part and(part.Position-hrp.Position).Magnitude or 0
				if dist<bestDist then
					bestDist=dist
					bestRoot=root
				end
			end
		end

		if bestRoot then
			executeClickThenGrabPipeline(bestRoot)
		end
	end

	cST("🛡️ DEFENSE & COMBAT",sDC,nextOrder())
	local warnPotionLbl=Instance.new("TextLabel",sDC)
	warnPotionLbl.Size,warnPotionLbl.BackgroundTransparency,warnPotionLbl.Text,warnPotionLbl.TextColor3,warnPotionLbl.Font,warnPotionLbl.TextSize,warnPotionLbl.TextWrapped,warnPotionLbl.TextXAlignment,warnPotionLbl.LayoutOrder=UDim2.new(1,0,0,24),1,"É Preciso Ter O Item, Poção De vida para Continuar",Color3.fromRGB(255,200,50),Enum.Font.GothamBold,11,true,Enum.TextXAlignment.Left,nextOrder()
	table.insert(TE.Txs,warnPotionLbl)

	cTog("🧪 Auto-Usar Poção de Vida",sDC,st.autoHealOn,function(s)
		st.autoHealOn=s HC.AutoHeal=s saveC()
		if s then
			if cn.heal then cn.heal:Disconnect()end
			cn.heal=RS.Heartbeat:Connect(function()
				if not st.autoHealOn then return end
				local c=LP.Character local hum=c and c:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health>0 then
					local maxH=hum.MaxHealth>0 and hum.MaxHealth or 100
					if(hum.Health/maxH)*100<=st.healthThresholdPct then autoUseHealthPotion()end
				end
			end)
			sNotif("Defense & Combat","Auto-Cura ativada com sucesso!","Success")
		else
			if cn.heal then cn.heal:Disconnect()cn.heal=nil end
			sNotif("Defense & Combat","Auto-Cura desativada.","Info")
		end
	end,"AutoHeal",nextOrder())

	cSli("Em Que Momento Usar O Item","60 (%)",0,100,st.healthThresholdPct,sDC,function(v)st.healthThresholdPct=v HC.HealthThreshold=v saveC()end,"HealthThreshold")

	cTog("🎒 Auto-Grab Poção De Vida",sDC,st.autoCollectPotionOn,function(s)
		st.autoCollectPotionOn=s
		HC.AutoCollectPotion=s
		saveC()
		if cn.grabAdded then cn.grabAdded:Disconnect()cn.grabAdded=nil end
		if cn.grabRemoved then cn.grabRemoved:Disconnect()cn.grabRemoved=nil end
		if cn.grabPoll then cn.grabPoll:Disconnect()cn.grabPoll=nil end

		if s then
			rebuildPotion3CacheOnce()
			scanClickThenGrabCycle()

			cn.grabAdded=W.DescendantAdded:Connect(function(obj)
				if not st.autoCollectPotionOn then return end
				if obj.Name=="HealthPotion3"or(obj.Parent and obj.Parent.Name=="HealthPotion3")then
					registerPotion3Candidate(obj)
					local root=getExactHealthPotion3Root(obj)
					if isStrictHealthPotion3(root)then
						task.defer(function()
							executeClickThenGrabPipeline(root)
						end)
					end
				end
			end)

			cn.grabRemoved=W.DescendantRemoving:Connect(function(obj)
				if trackedPotions3[obj]then
					trackedPotions3[obj]=nil
				end
			end)

			local acc=0
			cn.grabPoll=RS.Heartbeat:Connect(function(dt)
				if not st.autoCollectPotionOn then return end
				acc=acc+dt
				if acc>=0.4 then
					acc=0
					scanClickThenGrabCycle()
				end
			end)

			sNotif("Auto-Grab","Auto-Grab invisível na HealthPotion3 ativado!","Success")
		else
			table.clear(trackedPotions3)
			sNotif("Auto-Grab","Auto-Grab desativado.","Info")
		end
	end,"AutoCollectPotion",nextOrder())

	cST("🎯 CONFIGURAÇÃO DE AIMBOT & SILENT",sDC,nextOrder())
	local partContainer=Instance.new("Frame",sDC)
	partContainer.Size,partContainer.BackgroundTransparency,partContainer.LayoutOrder=UDim2.new(1,0,0,122),1,nextOrder()
	local partGrid=Instance.new("UIGridLayout",partContainer)
	partGrid.CellSize,partGrid.CellPadding,partGrid.HorizontalAlignment=UDim2.new(0.48,0,0,32),UDim2.new(0.04,0,0,8),Enum.HorizontalAlignment.Center
	local partsList={"Cabeça","Tronco","Braço Esquerdo","Braço Direito","Perna Direita","Perna Esquerda"}
	local partButtons={}
	for _,partName in ipairs(partsList)do
		local btn=Instance.new("TextButton",partContainer)btn.Size,btn.BackgroundColor3,btn.Text,btn.TextColor3,btn.Font,btn.TextSize=UDim2.new(0,0,0,0),(partName==st.selectedAimPart and CTh.A or Color3.fromRGB(45,45,45)),partName,Color3.fromRGB(255,255,255),Enum.Font.GothamBold,11
		Instance.new("UICorner",btn).CornerRadius=UDim.new(0,6)
		local stroke=Instance.new("UIStroke",btn)stroke.Color=(partName==st.selectedAimPart and Color3.fromRGB(255,255,255)or Color3.fromRGB(60,60,65))
		btn.MouseButton1Click:Connect(function()
			st.selectedAimPart=partName HC.AimPart=partName saveC()
			for pName,data in pairs(partButtons)do
				data.Btn.BackgroundColor3=(pName==st.selectedAimPart and CTh.A or Color3.fromRGB(45,45,45))
				data.Stroke.Color=(pName==st.selectedAimPart and Color3.fromRGB(255,255,255)or Color3.fromRGB(60,60,65))
			end
			sNotif("Aimbot","Foco alterado para: "..partName,"Info")
		end)
		partButtons[partName]={Btn=btn,Stroke=stroke}
	end

	cTog("🎯 Aimbot",sDC,st.aimbotOn,function(s)st.aimbotOn=s HC.Aimbot=s saveC() sNotif("Aimbot",s and("Aimbot ativado focando em: "..st.selectedAimPart)or"Aimbot desativado.",s and"Success"or"Info")end,"Aimbot",nextOrder())
	cTog("🎯 Silent Aim",sDC,st.silentAimOn,function(s)st.silentAimOn=s HC.SilentAim=s saveC() sNotif("Silent Aim",s and("Silent Aim ativado focando em: "..st.selectedAimPart)or"Silent Aim desativado.",s and"Success"or"Info")end,"SilentAim",nextOrder())

	local function getTargetPartObject(char,partName)
		if not char then return nil end
		if partName=="Cabeça"then return char:FindFirstChild("Head")
		elseif partName=="Tronco"then return char:FindFirstChild("HumanoidRootPart")or char:FindFirstChild("Torso")
		elseif partName=="Braço Esquerdo"then return char:FindFirstChild("LeftUpperArm")or char:FindFirstChild("Left Arm")or char:FindFirstChild("LeftHand")
		elseif partName=="Braço Direito"then return char:FindFirstChild("RightUpperArm")or char:FindFirstChild("Right Arm")or char:FindFirstChild("RightHand")
		elseif partName=="Perna Direita"then return char:FindFirstChild("RightUpperLeg")or char:FindFirstChild("Right Leg")or char:FindFirstChild("RightFoot")
		elseif partName=="Perna Esquerda"then return char:FindFirstChild("LeftUpperLeg")or char:FindFirstChild("Left Leg")or char:FindFirstChild("LeftFoot")end
		return char:FindFirstChild("Head")or char:FindFirstChild("HumanoidRootPart")
	end

	local function getBestTarget()
		local cam=W.CurrentCamera if not cam then return nil end
		local closestPart,shortestDist=nil,math.huge
		for _,p in ipairs(P:GetPlayers())do
			if p~=LP and p.Character and p.Character:FindFirstChild("Humanoid")and p.Character.Humanoid.Health>0 then
				local part=getTargetPartObject(p.Character,st.selectedAimPart)
				if part then
					local pos,onScreen=cam:WorldToViewportPoint(part.Position)
					if onScreen then
						local dist=(Vector2.new(pos.X,pos.Y)-Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)).Magnitude
						if dist<shortestDist then shortestDist,closestPart=dist,part end
					end
				end
			end
		end
		return closestPart
	end

	RS.RenderStepped:Connect(function()
		if st.aimbotOn then
			local target,cam=getBestTarget(),W.CurrentCamera
			if target and cam then cam.CFrame=CFrame.new(cam.CFrame.Position,target.Position)end
		end
	end)
end

-- Viewer e Loop isolados
do
	cST("👥 VIEWER & LOOP PLAYERS",sV)
	local sPly,disconnectedTarget,uPL

	cTog("🛡️ Whitelist de Amigos",sV,st.wlOn,function(s)
		st.wlOn=s HC.Whitelist=s saveC()
		if uPL then uPL()end
		sNotif("Whitelist","Restrição de amigos aplicada apenas em Viewer & Loop Players.","Info")
	end,"Whitelist")

	P.PlayerRemoving:Connect(function(p)
		if sPly==p then disconnectedTarget={Name=p.Name,DisplayName=p.DisplayName,UserId=p.UserId}end
		if st.aLH then st.aLH(p,"EXIT")end
		if uPL then uPL()end
	end)
	P.PlayerAdded:Connect(function(p)
		if disconnectedTarget and p.Name==disconnectedTarget.Name then disconnectedTarget=nil end
		if st.aLH then st.aLH(p,"JOIN")end
		if uPL then uPL()end
	end)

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
	UIL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()PLF.CanvasSize=UDim2.new(0,0,0,UIL.AbsoluteContentSize.Y+10)end)

	TgtBtn.MouseButton1Click:Connect(function()PLContainer.Visible=not PLContainer.Visible Arrow.Text=PLContainer.Visible and"▲"or"▼"end)

	uPL=function()
		for _,child in ipairs(PLF:GetChildren())do
			if child:IsA("TextButton")then pcall(function()child:Destroy()end)end
		end
		if sPly and isLoopFriendRestricted(sPly)then
			sPly=nil
			SelText.Text="Selected"
		end
		local f=string.lower(SInp.Text or"")
		if disconnectedTarget then
			local p=disconnectedTarget
			local b=Instance.new("TextButton",PLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize,b.TextXAlignment=UDim2.new(1,-12,0,44),Color3.fromRGB(45,30,30),"              "..p.DisplayName,Color3.fromRGB(240,240,240),Enum.Font.GothamBold,13,Enum.TextXAlignment.Left
			Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
			local stroke=Instance.new("UIStroke",b)stroke.Color,stroke.Thickness=Color3.fromRGB(255,60,60),1.5
			local subT=Instance.new("TextLabel",b)subT.Size,subT.Position,subT.BackgroundTransparency,subT.Text,subT.TextColor3,subT.Font,subT.TextSize,subT.TextXAlignment=UDim2.new(1,-45,0,15),UDim2.new(0,45,0,24),1,"@"..p.Name,Color3.fromRGB(200,150,150),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
			local avI=Instance.new("ImageLabel",b)avI.Size,avI.Position,avI.BackgroundTransparency,avI.BackgroundColor3=UDim2.new(0,32,0,32),UDim2.new(0,8,0.5,-16),1,Color3.fromRGB(30,30,35)Instance.new("UICorner",avI).CornerRadius=UDim.new(1,0)
			task.spawn(function()pcall(function()local r=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if r then avI.Image=r end end)end)
			b.MouseButton1Click:Connect(function()disconnectedTarget=nil uPL() sNotif("Viewer","Jogador offline removido.","Info")end)
		end
		for _,p in ipairs(P:GetPlayers())do
			if p~=LP and not isLoopFriendRestricted(p)then
				local b=Instance.new("TextButton",PLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize,b.TextXAlignment=UDim2.new(1,-12,0,44),Color3.fromRGB(42,42,48),"              "..p.DisplayName,Color3.fromRGB(240,240,240),Enum.Font.GothamBold,13,Enum.TextXAlignment.Left
				Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",b).Color=Color3.fromRGB(60,60,65)
				local subT=Instance.new("TextLabel",b)subT.Size,subT.Position,subT.BackgroundTransparency,subT.Text,subT.TextColor3,subT.Font,subT.TextSize,subT.TextXAlignment=UDim2.new(1,-45,0,15),UDim2.new(0,45,0,24),1,"@"..p.Name,Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
				local avI=Instance.new("ImageLabel",b)avI.Size,avI.Position,avI.BackgroundTransparency,avI.BackgroundColor3=UDim2.new(0,32,0,32),UDim2.new(0,8,0.5,-16),1,Color3.fromRGB(30,30,35)Instance.new("UICorner",avI).CornerRadius=UDim.new(1,0)
				task.spawn(function()pcall(function()local r=P:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)if r then avI.Image=r end end)end)
				b.MouseButton1Click:Connect(function()
					if sPly==p then sPly=nil SelText.Text="Selected" sNotif("Viewer","Jogador desmarcado.","Info")
					else sPly=p disconnectedTarget=nil TarName.Text="Select Player" SelText.Text=p.DisplayName sNotif("Alvo","Selecionado: "..p.Name,"Info")end
					PLContainer.Visible=false Arrow.Text="▼"
				end)
				local pn,pd=string.lower(p.Name),string.lower(p.DisplayName)
				b.Visible=(f==""or string.find(pn,f)or string.find(pd,f))
			end
		end
	end
	SInp:GetPropertyChangedSignal("Text"):Connect(uPL)uPL()

	cST("💥 LOOP EXPLOSION SYSTEM",sV)
	local function isMotoStrict(name)
		local n=string.lower(name or "")
		return(string.find(n,"call tool moto no dmg")or string.find(n,"calltoolmotonodmg")or string.find(n,"call tool moto"))
			and not(string.find(n,"health")or string.find(n,"heal")or string.find(n,"vida")or string.find(n,"hp")or string.find(n,"poção")or string.find(n,"pocao")or string.find(n,"potion"))
	end
	local function hasMotoItem()
		for _,cont in ipairs({LP:FindFirstChild("Backpack"),LP.Character})do
			if cont then for _,item in ipairs(cont:GetChildren())do if item:IsA("Tool")and isMotoStrict(item.Name)then return true end end end
		end
		return false
	end
	local function getMotoPlatePart()
		local wallPlate=W:FindFirstChild("WALLDELANTERA2",true)or W:FindFirstChild("WALLDELANTERA1",true)or W:FindFirstChild("wallgenen3",true)
		if wallPlate then return wallPlate:IsA("Model")and(wallPlate.PrimaryPart or wallPlate:FindFirstChildWhichIsA("BasePart",true))or(wallPlate:IsA("BasePart")and wallPlate or nil)end
		for _,obj in ipairs(W:GetDescendants())do
			if obj.Name=="WALLDELANTERA2"or obj.Name=="wallgenen3"or string.find(string.lower(obj.Name),"walldelantera")then
				if obj:IsA("Model")then local p=obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true)if p then return p end
				elseif obj:IsA("BasePart")then return obj end
			end
		end
		return nil
	end

	local loopExplosionTask
	cTog("💥 Loop Explosion",sV,st.loopExplosionOn,function(s)
		st.loopExplosionOn=s HC.LoopExplosion=s saveC()
		if s then
			if not sPly and not disconnectedTarget then sNotif("Aviso","Selecione um jogador na lista do Viewer primeiro!","Error") st.loopExplosionOn=false return end
			if sPly and isLoopFriendRestricted(sPly)then sNotif("Whitelist","Amigo bloqueado no Viewer & Loop.","Error") st.loopExplosionOn=false return end
			sNotif("Loop Explosion","Sistema iniciado!","Success")
			if loopExplosionTask then task.cancel(loopExplosionTask)end
			loopExplosionTask=task.spawn(function()
				while st.loopExplosionOn do
					task.wait(0.3)
					pcall(function()
						if sPly and isLoopFriendRestricted(sPly)then return end
						local char=LP.Character local hrp=char and char:FindFirstChild("HumanoidRootPart")local hum=char and char:FindFirstChildOfClass("Humanoid")
						if not hrp or not hum or hum.Health<=0 then return end
						if not hasMotoItem()then
							local platePart=getMotoPlatePart()
							if platePart then
								hrp.CFrame=platePart.CFrame+Vector3.new(0,3,0)
								local plateCD=platePart:FindFirstChildOfClass("ClickDetector")or(platePart.Parent and(platePart.Parent:FindFirstChildOfClass("ClickDetector")or platePart.Parent:FindFirstChildWhichIsA("ClickDetector",true)))
								if plateCD and typeof(fireclickdetector)=="function"then pcall(function()fireclickdetector(plateCD)end)end
								task.wait(0.15)
							end
							for _,obj in ipairs(W:GetDescendants())do
								if not st.loopExplosionOn then break end
								if obj and obj.Parent and isMotoStrict(obj.Name)then
									local motoPart=obj:IsA("Tool")and(obj:FindFirstChild("Handle")or obj:FindFirstChildWhichIsA("BasePart",true))or(obj:IsA("BasePart")and obj or nil)
									if motoPart then
										hrp.CFrame=motoPart.CFrame+Vector3.new(0,1,0)
										task.wait(0.08)
										pcall(function()if typeof(firetouchinterest)=="function"then firetouchinterest(hrp,motoPart,0)task.wait()firetouchinterest(hrp,motoPart,1)end end)
										break
									end
								end
							end
						else
							local bp=LP:FindFirstChild("Backpack")local motoTool
							for _,cont in ipairs({char,bp})do
								if cont and not motoTool then for _,item in ipairs(cont:GetChildren())do if item:IsA("Tool")and isMotoStrict(item.Name)then motoTool=item break end end end
							end
							if motoTool then
								motoTool.Parent=char pcall(function()motoTool:Activate()end)task.wait(0.15)pcall(function()motoTool:Activate()end)task.wait(0.2)
							end
							if sPly and sPly.Character and sPly.Character:FindFirstChild("HumanoidRootPart")then
								hrp.CFrame=sPly.Character.HumanoidRootPart.CFrame+Vector3.new(0,3,0)
								task.wait(0.25)
								if hum.Health>0 then hum.Health=0 task.wait(1.2)end
							end
						end
					end)
				end
			end)
		else
			if loopExplosionTask then task.cancel(loopExplosionTask)loopExplosionTask=nil end
			sNotif("Loop Explosion","Desativado.","Info")
		end
	end,"LoopExplosion")

	cST("💀 LOOP DEATH",sV)
	local flingOrigCF
	cTog("🌪️ Loop <font color='#39FF14'><b>Fling</b></font>",sV,false,function(s)
		if s then
			if not sPly and not disconnectedTarget then sNotif("Aviso","Selecione um jogador primeiro!","Error")return end
			if sPly and isLoopFriendRestricted(sPly)then sNotif("Whitelist","Amigo bloqueado no Viewer & Loop.","Error")return end
			local c=LP.Character if c and c:FindFirstChild("HumanoidRootPart")then flingOrigCF=c.HumanoidRootPart.CFrame end
			if cn.fling then cn.fling:Disconnect()end
			cn.fling=RS.Heartbeat:Connect(function()
				local char=LP.Character
				if char and sPly and not isLoopFriendRestricted(sPly)and sPly.Character and char:FindFirstChild("HumanoidRootPart")and sPly.Character:FindFirstChild("HumanoidRootPart")then
					local hrp,tHrp=char.HumanoidRootPart,sPly.Character.HumanoidRootPart
					hrp.RotVelocity=Vector3.new(30000,30000,30000)
					hrp.AssemblyLinearVelocity=tHrp.AssemblyLinearVelocity+Vector3.new(0,50,0)
					for _,part in ipairs(char:GetChildren())do if part:IsA("BasePart")then part.CanCollide=false end end
					hrp.CFrame=tHrp.CFrame+(tHrp.AssemblyLinearVelocity*0.15)
				end
			end)
			sNotif("Fling","Fling ativado!","Success")
		else
			if cn.fling then cn.fling:Disconnect()cn.fling=nil end
			local c=LP.Character
			if c and c:FindFirstChild("HumanoidRootPart")then
				local hrp=c.HumanoidRootPart
				hrp.RotVelocity,hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.new(0,0,0),Vector3.new(0,0,0),Vector3.new(0,0,0)
				for _,part in ipairs(c:GetChildren())do if part:IsA("BasePart")then part.CanCollide=true end end
				if flingOrigCF then hrp.CFrame=flingOrigCF+Vector3.new(0,3,0)end
			end
			sNotif("Fling","Fling desativado. Posição restaurada com segurança.","Info")
		end
	end,nil)

	cST("⚙️ AÇÕES",sV)
	local function cAB(n,p,cb)
		local B=Instance.new("TextButton",p)B.Size,B.BackgroundColor3,B.Text,B.TextColor3,B.Font,B.TextSize=UDim2.new(1,0,0,38),Color3.fromRGB(45,45,45),n,Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13
		Instance.new("UICorner",B).CornerRadius=UDim.new(0,6)
		B.MouseButton1Click:Connect(function()
			if sPly then
				if isLoopFriendRestricted(sPly)then sNotif("Whitelist","Amigo bloqueado no Viewer & Loop.","Error")return end
				cb(sPly)
			else sNotif("Aviso","Selecione um jogador na lista acima primeiro!","Error")end
		end)
	end
	cAB("🚀 Teleport",sV,function(t)if t.Character and t.Character:FindFirstChild("HumanoidRootPart")and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")then LP.Character.HumanoidRootPart.CFrame=t.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,2)sNotif("Teleport","Teleportado!","Success")end end)
	cTog("👁️ View (Spectate)",sV,false,function(s)
		if s and sPly and not isLoopFriendRestricted(sPly)and sPly.Character and sPly.Character:FindFirstChild("Humanoid")then W.CurrentCamera.CameraSubject=sPly.Character.Humanoid sNotif("View","Assistindo","Info")
		elseif LP.Character and LP.Character:FindFirstChild("Humanoid")then W.CurrentCamera.CameraSubject=LP.Character.Humanoid end
	end,nil)
	cTog("🔁 Loopgoto",sV,false,function(s)
		if s then
			if not sPly or isLoopFriendRestricted(sPly)then sNotif("Aviso","Selecione um jogador válido!","Error")return end
			if cn.lg then cn.lg:Disconnect()end
			cn.lg=RS.Heartbeat:Connect(function()if sPly and not isLoopFriendRestricted(sPly)and sPly.Character and sPly.Character:FindFirstChild("HumanoidRootPart")and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")then LP.Character.HumanoidRootPart.CFrame=sPly.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,3)end end)
		elseif cn.lg then cn.lg:Disconnect()cn.lg=nil end
	end,nil)
	cTog("🏃 Follow Player",sV,false,function(s)
		if s then
			if not sPly or isLoopFriendRestricted(sPly)then sNotif("Aviso","Selecione um jogador válido!","Error")return end
			if cn.flw then cn.flw:Disconnect()end
			cn.flw=RS.Heartbeat:Connect(function()if sPly and not isLoopFriendRestricted(sPly)and sPly.Character and sPly.Character:FindFirstChild("HumanoidRootPart")and LP.Character and LP.Character:FindFirstChild("Humanoid")then LP.Character.Humanoid:MoveTo(sPly.Character.HumanoidRootPart.Position)end end)
		elseif cn.flw then cn.flw:Disconnect()cn.flw=nil end
	end,nil)

	local hpOrigCF
	cTog("🐶 Headpet",sV,false,function(s)
		if s then
			if not sPly or isLoopFriendRestricted(sPly)then sNotif("Aviso","Selecione um jogador válido!","Error")return end
			local c=LP.Character if c and c:FindFirstChild("HumanoidRootPart")then hpOrigCF=c.HumanoidRootPart.CFrame end
			if cn.hp then cn.hp:Disconnect()end
			cn.hp=RS.RenderStepped:Connect(function()
				if sPly and not isLoopFriendRestricted(sPly)and sPly.Character and sPly.Character:FindFirstChild("Head")and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")then
					local hrp,hum=LP.Character.HumanoidRootPart,LP.Character:FindFirstChildOfClass("Humanoid")
					if hum then hum.PlatformStand=true end
					hrp.CFrame=sPly.Character.Head.CFrame*CFrame.new(0,1.15,0)
					hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.new(0,0,0),Vector3.new(0,0,0)
				end
			end)
			sNotif("Headpet","Ativado!","Info")
		else
			if cn.hp then cn.hp:Disconnect()cn.hp=nil end
			if LP.Character then local hum=LP.Character:FindFirstChildOfClass("Humanoid")if hum then hum.PlatformStand=false end end
			if hpOrigCF and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")then LP.Character.HumanoidRootPart.CFrame=hpOrigCF end
			sNotif("Headpet","Desativado.","Info")
		end
	end,nil)

	cAB("📋 Copiar Username",sV,function(t)if typeof(setclipboard)=="function"then pcall(function()setclipboard(t.Name)end)sNotif("Copiado","Username copiado!","Success")end end)
	cAB("📋 Copiar ID",sV,function(t)if typeof(setclipboard)=="function"then pcall(function()setclipboard(tostring(t.UserId))end)sNotif("Copiado","ID copiado!","Success")end end)
	cAB("📋 Copiar Name",sV,function(t)if typeof(setclipboard)=="function"then pcall(function()setclipboard(t.DisplayName)end)sNotif("Copiado","Display Name copiado!","Success")end end)
end

-- Auto-Save inicialização
task.spawn(function()
	if not LP.Character then LP.CharacterAdded:Wait()end
	task.wait(0.4)
	local sT=HC.SelectedTheme
	if sT=="Vampiro"then appT(Color3.fromRGB(20,10,10),Color3.fromRGB(15,5,5),Color3.fromRGB(220,50,50))
	elseif sT=="Tóxico"then appT(Color3.fromRGB(15,25,15),Color3.fromRGB(10,15,10),Color3.fromRGB(50,220,100))
	elseif sT=="Ametista"then appT(Color3.fromRGB(30,20,40),Color3.fromRGB(20,10,30),Color3.fromRGB(155,89,182))
	elseif sT=="Ouro"then appT(Color3.fromRGB(40,35,20),Color3.fromRGB(30,25,10),Color3.fromRGB(241,196,15))
	elseif sT=="Sakura"then appT(Color3.fromRGB(40,25,30),Color3.fromRGB(30,15,20),Color3.fromRGB(255,153,204))
	elseif sT=="Neon"then appT(Color3.fromRGB(15,30,35),Color3.fromRGB(10,20,25),Color3.fromRGB(0,255,255))
	elseif sT=="Magma"then appT(Color3.fromRGB(40,20,10),Color3.fromRGB(30,10,5),Color3.fromRGB(230,126,34))
	elseif sT=="Cyberpunk"then appT(Color3.fromRGB(20,20,25),Color3.fromRGB(15,15,20),Color3.fromRGB(255,255,0))
	elseif sT=="Oceano"then appT(Color3.fromRGB(10,25,40),Color3.fromRGB(5,15,30),Color3.fromRGB(0,190,255))
	elseif sT=="Inferno"then appT(Color3.fromRGB(25,5,5),Color3.fromRGB(15,0,0),Color3.fromRGB(255,80,0))
	elseif sT=="Fantasma"then appT(Color3.fromRGB(45,45,50),Color3.fromRGB(35,35,40),Color3.fromRGB(220,220,230))
	elseif sT=="Floresta"then appT(Color3.fromRGB(15,30,15),Color3.fromRGB(10,20,10),Color3.fromRGB(100,255,100))end
	for _,iF in pairs(TE.IC)do pcall(function()iF()end)end
	uLig()
	saveC()
end)
