local CG,P,L,W,TS,UIS,RS,VU,PPS,HS=game:GetService("CoreGui"),game:GetService("Players"),game:GetService("Lighting"),game:GetService("Workspace"),game:GetService("TweenService"),game:GetService("UserInputService"),game:GetService("RunService"),game:GetService("VirtualUser"),game:GetService("ProximityPromptService"),game:GetService("HttpService")
local LP=P.LocalPlayer
while not LP do
	P:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LP=P.LocalPlayer
end

local function isInst(obj)
	return obj~=nil and typeof(obj)=="Instance"
end

local function safeCall(fn,...)
	if type(fn)~="function"then return false,nil end
	return pcall(fn,...)
end

local function safeDestroy(inst)
	if isInst(inst)then
		pcall(function()inst:Destroy()end)
	end
end

local function safeDisconnect(conn)
	if conn and typeof(conn)=="RBXScriptConnection"then
		pcall(function()conn:Disconnect()end)
	end
end

local function safeEnum(enumObj,name)
	if not enumObj or type(name)~="string"then return nil end
	local ok,val=pcall(function()return enumObj[name]end)
	return ok and val or nil
end

local POINTER_TYPES={}
do
	local mb1=safeEnum(Enum.UserInputType,"MouseButton1")
	local mmv=safeEnum(Enum.UserInputType,"MouseMovement")
	local tch=safeEnum(Enum.UserInputType,"Touch")
	if mb1 then POINTER_TYPES[mb1]=true end
	if mmv then POINTER_TYPES[mmv]=true end
	if tch then POINTER_TYPES[tch]=true end
end

local function isPressInput(ip)
	if not ip then return false end
	local ok,t=pcall(function()return ip.UserInputType end)
	if not ok or not t then return false end
	return t==safeEnum(Enum.UserInputType,"MouseButton1")or t==safeEnum(Enum.UserInputType,"Touch")
end

local function isMoveInput(ip)
	if not ip then return false end
	local ok,t=pcall(function()return ip.UserInputType end)
	if not ok or not t then return false end
	return t==safeEnum(Enum.UserInputType,"MouseMovement")or t==safeEnum(Enum.UserInputType,"Touch")
end

local TP=(safeCall(function()return gethui and gethui()end)and select(2,safeCall(function()return gethui and gethui()end)))or CG
if isInst(TP)and TP:FindFirstChild("VortexGraphicsHub")then
	safeDestroy(TP.VortexGraphicsHub)
end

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
	LoopExplosion=false,AntiEffect=false,AntiKirby=false,ESPMaxDistance=1000,Aimbot=false,
	SilentAim=false,AimPart="Cabeça",AntiStatue=true,MoaiHeavyRadius=25,
	ZombieTsunami=false
}

local function safeSaveC()
	pcall(function()
		if typeof(writefile)=="function"and type(HC)=="table"then
			local encoded=HS:JSONEncode(HC)
			if type(encoded)=="string"then
				writefile(SFName,encoded)
			end
		end
	end)
end

local function loadC()
	pcall(function()
		if typeof(readfile)=="function"and typeof(isfile)=="function"and isfile(SFName)then
			local raw=readfile(SFName)
			if type(raw)=="string"and #raw>0 then
				local s,d=pcall(function()return HS:JSONDecode(raw)end)
				if s and type(d)=="table"then
					for k,v in pairs(d)do
						if HC[k]~=nil and type(v)==type(HC[k])then
							HC[k]=v
						end
					end
				end
			end
		end
	end)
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
	loopExplosionOn=HC.LoopExplosion,antiEffectOn=HC.AntiEffect,antiKirbyOn=HC.AntiKirby,
	espMaxDistance=HC.ESPMaxDistance,aimbotOn=HC.Aimbot,silentAimOn=HC.SilentAim,
	selectedAimPart=HC.AimPart,antiStatueOn=HC.AntiStatue,moaiHeavyRadius=HC.MoaiHeavyRadius,
	zombieTsunamiOn=HC.ZombieTsunami,
	pDead=false,silentAimTarget=nil,silentAimPart=nil
}

local cn={}
local function discConn(key)
	if key and cn[key]then
		safeDisconnect(cn[key])
		cn[key]=nil
	end
end

local function cancelTask(taskRef)
	if taskRef then
		pcall(function()task.cancel(taskRef)end)
	end
	return nil
end

local function getCharParts()
	local char=LP and LP.Character
	if not isInst(char)or not char.Parent then return nil,nil,nil end
	local hum=char:FindFirstChildOfClass("Humanoid")
	local hrp=char:FindFirstChild("HumanoidRootPart")
	return char,hum,hrp
end

local thumbCache={}
local function getHeadshotCached(userId,sizeEnum,cb)
	if not userId then return end
	local key=tostring(userId).."_"..tostring(sizeEnum)
	if thumbCache[key]then
		if type(cb)=="function"then pcall(cb,thumbCache[key])end
		return
	end
	task.spawn(function()
		local ok,img=pcall(function()
			return P:GetUserThumbnailAsync(userId,Enum.ThumbnailType.HeadShot,sizeEnum)
		end)
		if ok and img then
			thumbCache[key]=img
			if type(cb)=="function"then pcall(cb,img)end
		end
	end)
end

local ECol={PName="#00FFFF",PHP="#32FF32",PDist="#FFAA00",NName="#FF4444",NHP="#32FF32",NDist="#FFAA00"}
local tNPC,tPly,tDNPC={},{},{}
local OL={GS=L.GlobalShadows,B=L.Brightness,EDS=L.EnvironmentDiffuseScale,ESS=L.EnvironmentSpecularScale,FS=L.FogStart,FE=L.FogEnd,FC=L.FogColor,CT=L.ClockTime,A=L.Ambient,OA=L.OutdoorAmbient,T=L.Technology,SS=L.ShadowSoftness}

local function clrCE()
	for _,v in ipairs(L:GetChildren())do
		if isInst(v)and v.Name and string.find(v.Name,"Vortex",1,true)and v.Name~="VortexMotionBlur"and v.Name~="VortexWallBlur"and v.Name~="VortexDeathFade"then
			safeDestroy(v)
		end
	end
end

local dF=L:FindFirstChild("VortexDeathFade")
if not dF then
	dF=Instance.new("ColorCorrectionEffect",L)
	dF.Name="VortexDeathFade"
	dF.Brightness=0
	dF.Contrast=0
end

local fCache={}
local function isLoopFriendRestricted(plr)
	if not st.wlOn then return false end
	if not plr or plr==LP or not plr.UserId then return false end
	if fCache[plr.UserId]~=nil then return fCache[plr.UserId]end
	local suc,res=pcall(function()return LP:IsFriendsWith(plr.UserId)end)
	if suc and type(res)=="boolean"then
		fCache[plr.UserId]=res
		return res
	end
	return false
end

local sNotif
local function safeNotify(tl,tx,nt)
	if type(sNotif)=="function"then
		pcall(sNotif,tostring(tl or ""),tostring(tx or ""),nt)
	end
end

-- =========================================================================
-- SISTEMA ANTI-MOAI (OTIMIZADO)
-- =========================================================================
local MOAI_CYCLE_SECONDS=2.0
local verifiedMoaiRoots={}
local moaiDetectedCount=0
local moaiNearActive=false
local moaiWorldNotified=false
local moaiNearNotified=false
local moaiCycleNotified=false
local moaiMaintenanceTask=nil
local moaiJumpLocked=false
local savedJumpPower=nil
local savedJumpHeight=nil
local savedUseJumpPower=nil
local savedJumpStateEnabled=nil
local humStateConn=nil
local humSitPropConn=nil
local humJumpPropConn=nil
local charAddedGuardConn=nil
local lastSafeGroundCFrame=nil
local lastLaunchMitigation=0
local lastMoaiVerifyClock=0
local lastMoaiDeferClock=0

local function isFiniteNum(n)
	return type(n)=="number"and n==n and math.abs(n)~=math.huge
end

local function isFiniteVec3(v)
	return typeof(v)=="Vector3"and isFiniteNum(v.X)and isFiniteNum(v.Y)and isFiniteNum(v.Z)
end

local function isPaintingOrBoard(obj)
	local cur=obj
	while cur and cur~=W and cur~=game do
		if cur:IsA("ClickDetector")or cur:IsA("Decal")or cur:IsA("Texture")or cur:IsA("SurfaceGui")or cur:IsA("BillboardGui")then
			return true
		end
		local n=string.lower(tostring(cur.Name or ""))
		if string.find(n,"board",1,true)or string.find(n,"paint",1,true)or string.find(n,"quadro",1,true)or string.find(n,"poster",1,true)or string.find(n,"art",1,true)or string.find(n,"frame",1,true)then
			return true
		end
		cur=cur.Parent
	end
	return false
end

local function isInOtherPlayerOrGui(obj)
	if not isInst(obj)then return true end
	if isInst(CG)and obj:IsDescendantOf(CG)then return true end
	if LP and obj:IsDescendantOf(LP)then return true end
	for _,plr in ipairs(P:GetPlayers())do
		if plr~=LP then
			local char=plr.Character
			if char and(obj==char or obj:IsDescendantOf(char))then
				return true
			end
		end
	end
	return false
end

local function isOwnBackpackTool(obj)
	local bp=LP and LP:FindFirstChild("Backpack")
	if not bp or not obj then return false end
	return obj==bp or obj:IsDescendantOf(bp)
end

local function matchesMoaiItem(obj)
	if not isInst(obj)or not obj.Parent then return false end
	local n=string.lower(tostring(obj.Name or ""))
	if n=="moai tool"or n=="moaitool"or string.find(n,"moai",1,true)or string.find(n,"moyai",1,true)then
		return not isPaintingOrBoard(obj)and not isInOtherPlayerOrGui(obj)
	end
	if obj:IsA("Tool")then
		local tt=string.lower(tostring(obj.ToolTip or ""))
		if string.find(tt,"moyai",1,true)or string.find(tt,"moai",1,true)or obj:FindFirstChild("FlashBangScript")then
			return not isPaintingOrBoard(obj)and not isInOtherPlayerOrGui(obj)
		end
	end
	return false
end

local moaiRayParams=RaycastParams.new()
moaiRayParams.FilterType=Enum.RaycastFilterType.Exclude

local function getMoaiAnchorPart(root)
	if not isInst(root)or not root.Parent then return nil end
	if isOwnBackpackTool(root)or not root:IsDescendantOf(W)then return nil end
	if isPaintingOrBoard(root)or isInOtherPlayerOrGui(root)then return nil end

	local part=nil
	if root:IsA("BasePart")then
		part=root
	elseif root:IsA("Tool")then
		local h=root:FindFirstChild("Handle")
		if h and h:IsA("BasePart")then part=h end
	end
	if not part then
		for _,d in ipairs(root:GetDescendants())do
			if d:IsA("BasePart")and isFiniteVec3(d.Position)and d.Transparency<0.98 then
				part=d
				break
			end
		end
	end
	if not part or not isFiniteVec3(part.Position)then return nil end

	local excl={root}
	if LP and LP.Character then table.insert(excl,LP.Character)end
	moaiRayParams.FilterDescendantsInstances=excl

	local rayDown=W:Raycast(part.Position+Vector3.new(0,1.5,0),Vector3.new(0,-8.5,0),moaiRayParams)
	if rayDown and rayDown.Instance and rayDown.Distance<=9.5 then
		return part
	end
	return nil
end

local function resolveGroundedMoaiRoot(obj)
	if not isInst(obj)or not obj.Parent or not obj:IsDescendantOf(W)then return nil end
	if isPaintingOrBoard(obj)or isInOtherPlayerOrGui(obj)then return nil end
	local cur,top=obj,nil
	while cur and cur~=W and cur~=game do
		if matchesMoaiItem(cur)then top=cur end
		cur=cur.Parent
	end
	if top and getMoaiAnchorPart(top)then return top end
	return nil
end

local function isMoaiRootStillGrounded(root)
	if not isInst(root)or not root.Parent then return false end
	if not matchesMoaiItem(root)then return false end
	return getMoaiAnchorPart(root)~=nil
end

local function getMoaiRootPosition(root)
	local part=getMoaiAnchorPart(root)
	return part and part.Position or nil
end

local function resetMoaiCycleFlags()
	moaiCycleNotified=false
	moaiWorldNotified=false
	moaiNearNotified=false
	moaiNearActive=false
end

local function releaseMoaiJumpLock(hum)
	if not moaiJumpLocked then return end
	moaiJumpLocked=false
	local targetHum=hum
	if not targetHum then
		local _,h=getCharParts()
		targetHum=h
	end
	if targetHum and targetHum.Parent then
		local targetJump=(st.pmOn and tonumber(st.pJmp))or savedJumpPower or 50
		pcall(function()
			targetHum.UseJumpPower=(savedUseJumpPower~=nil)and savedUseJumpPower or true
			if targetHum.UseJumpPower then
				targetHum.JumpPower=targetJump
			elseif savedJumpHeight~=nil then
				targetHum.JumpHeight=savedJumpHeight
			end
			targetHum:SetStateEnabled(Enum.HumanoidStateType.Jumping,(savedJumpStateEnabled~=nil)and savedJumpStateEnabled or true)
		end)
	end
	savedJumpPower,savedJumpHeight,savedUseJumpPower,savedJumpStateEnabled=nil,nil,nil,nil
end

local function pruneDeadMoaiRoots()
	local count=0
	for root,_ in pairs(verifiedMoaiRoots)do
		if isMoaiRootStillGrounded(root)then count+=1 else verifiedMoaiRoots[root]=nil end
	end
	moaiDetectedCount=count
	if moaiDetectedCount<=0 then
		resetMoaiCycleFlags()
		releaseMoaiJumpLock()
	end
	return count
end

local function isAnyMoaiWithinRadius(hrp)
	if not hrp or not hrp.Parent or not isFiniteVec3(hrp.Position)then return false end
	local maxR=tonumber(st.moaiHeavyRadius)or 25
	if maxR<=0 then return false end
	local count=pruneDeadMoaiRoots()
	if count<=0 then return false end
	local r2=maxR*maxR
	for root,_ in pairs(verifiedMoaiRoots)do
		local pos=getMoaiRootPosition(root)
		if pos then
			local d=pos-hrp.Position
			if (d.X*d.X+d.Y*d.Y+d.Z*d.Z)<=r2 then return true end
		else
			verifiedMoaiRoots[root]=nil
		end
	end
	return false
end

local function verifyMoaiInWorkspace(force)
	local now=os.clock()
	if not force and (now-lastMoaiVerifyClock)<1.5 then
		local count=pruneDeadMoaiRoots()
		if count<=0 then releaseMoaiJumpLock() return false,0 end
		return true,count
	end
	lastMoaiVerifyClock=now
	local freshRoots,count={},0
	local ok,descendants=pcall(function()return W:GetDescendants()end)
	if ok and type(descendants)=="table"then
		for _,d in ipairs(descendants)do
			if matchesMoaiItem(d)then
				local root=resolveGroundedMoaiRoot(d)
				if root and not freshRoots[root]then
					freshRoots[root]=true
					count+=1
				end
			end
		end
	end
	table.clear(verifiedMoaiRoots)
	for root,_ in pairs(freshRoots)do verifiedMoaiRoots[root]=true end
	moaiDetectedCount=count
	if moaiDetectedCount<=0 then
		resetMoaiCycleFlags()
		releaseMoaiJumpLock()
		return false,0
	end
	return true,moaiDetectedCount
end

local function hasVerifiedMoaiActive(force)
	if not st.antiStatueOn then return false end
	return verifyMoaiInWorkspace(force and true or false)==true
end

local function shouldApplyMoaiRadiusDefense(char,hum,hrp)
	if not st.antiStatueOn or not char or not hum or not hrp or hum.Health<=0 then
		moaiNearActive=false
		return false
	end
	if not hasVerifiedMoaiActive(false)then
		moaiNearActive=false
		return false
	end
	local near=isAnyMoaiWithinRadius(hrp)
	moaiNearActive=near
	if near and not moaiNearNotified then
		moaiNearNotified=true
		safeNotify("🗿 Anti-Moai na Área","Moai no chão dentro do raio! Proteção ativa.","Success")
	elseif not near then
		moaiNearNotified=false
	end
	return near
end

local function forceAntiSit(char,hum,seatPart)
	if not st.antiStatueOn or not hum or hum.Health<=0 then return end
	local _,_,hrp=getCharParts()
	if not hrp or not isAnyMoaiWithinRadius(hrp)then return end
	if hum.Sit or hum.SeatPart~=nil or hum:GetState()==Enum.HumanoidStateType.Seated then
		pcall(function()
			hum.Sit=false
			if hum.SeatPart~=nil then hum.SeatPart=nil end
		end)
		if char then
			for _,d in ipairs(char:GetDescendants())do
				if d:IsA("SeatWeld")or(d:IsA("Weld")and d.Name=="SeatWeld")then safeDestroy(d)end
			end
		end
		local seat=seatPart or hum.SeatPart
		if seat and(seat:IsA("Seat")or seat:IsA("VehicleSeat"))then
			pcall(function()
				if seat.Occupant==hum then seat.Occupant=nil end
				seat:Sit(nil)
			end)
		end
		if hum:GetState()==Enum.HumanoidStateType.Seated then
			pcall(function()
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end)
		end
	end
end

local function applyMoaiJumpLock(hum)
	if not hum or hum.Health<=0 then return end
	if not moaiJumpLocked then
		local okU,u=pcall(function()return hum.UseJumpPower end)
		local okP,pVal=pcall(function()return hum.JumpPower end)
		local okH,hVal=pcall(function()return hum.JumpHeight end)
		local okS,sVal=pcall(function()return hum:GetStateEnabled(Enum.HumanoidStateType.Jumping)end)
		savedUseJumpPower=okU and u or true
		savedJumpPower=okP and pVal or 50
		savedJumpHeight=okH and hVal or 7.2
		savedJumpStateEnabled=okS and sVal or true
		moaiJumpLocked=true
	end
	pcall(function()
		hum.Jump=false
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
		if hum.UseJumpPower then hum.JumpPower=0 else hum.JumpHeight=0 end
		if hum:GetState()==Enum.HumanoidStateType.Jumping then hum:ChangeState(Enum.HumanoidStateType.Running)end
	end)
end

local function stripUpwardBodyMovers(root)
	if not root then return end
	for _,obj in ipairs(root:GetDescendants())do
		if obj:IsA("BodyVelocity")then
			if obj.Velocity.Y>0 then obj.Velocity=Vector3.new(obj.Velocity.X,0,obj.Velocity.Z)end
			if obj.MaxForce.Y>0 then obj.MaxForce=Vector3.new(obj.MaxForce.X,0,obj.MaxForce.Z)end
		elseif obj:IsA("LinearVelocity")then
			local ok,lv=pcall(function()return obj.VectorVelocity end)
			if ok and typeof(lv)=="Vector3"and lv.Y>0 then pcall(function()obj.VectorVelocity=Vector3.new(lv.X,0,lv.Z)end)end
		elseif obj:IsA("VectorForce")then
			local ok,f=pcall(function()return obj.Force end)
			if ok and typeof(f)=="Vector3"and f.Y>0 then pcall(function()obj.Force=Vector3.new(f.X,0,f.Z)end)end
		elseif obj:IsA("BodyThrust")then
			if obj.Force.Y>0 then obj.Force=Vector3.new(obj.Force.X,0,obj.Force.Z)end
		elseif obj:IsA("BodyPosition")then
			if obj.Position.Y>root.Position.Y+2 then obj.Position=Vector3.new(obj.Position.X,root.Position.Y,obj.Position.Z)end
		end
	end
end

local function preventMoaiLaunch(char,hum,hrp)
	if not shouldApplyMoaiRadiusDefense(char,hum,hrp)then
		if moaiJumpLocked then releaseMoaiJumpLock(hum)end
		if hum and hrp and hum.FloorMaterial~=Enum.Material.Air and math.abs(hrp.AssemblyLinearVelocity.Y)<5 then
			lastSafeGroundCFrame=hrp.CFrame
		end
		return
	end
	forceAntiSit(char,hum,hum.SeatPart)
	applyMoaiJumpLock(hum)
	stripUpwardBodyMovers(char)
	stripUpwardBodyMovers(hrp)
	local vel=hrp.AssemblyLinearVelocity
	local isLaunchedUp=(vel.Y>6)or(hum:GetState()==Enum.HumanoidStateType.Freefall and vel.Y>3)or(hum:GetState()==Enum.HumanoidStateType.Jumping)
	if isLaunchedUp then
		local now=os.clock()
		if now-lastLaunchMitigation>=0.04 then
			lastLaunchMitigation=now
			hrp.AssemblyLinearVelocity=Vector3.new(vel.X*0.25,0,vel.Z*0.25)
			pcall(function()hrp.Velocity=Vector3.new(vel.X*0.25,0,vel.Z*0.25)end)
			if lastSafeGroundCFrame and(hrp.Position.Y-lastSafeGroundCFrame.Position.Y)>3.5 then
				hrp.CFrame=CFrame.new(hrp.Position.X,lastSafeGroundCFrame.Position.Y+2.5,hrp.Position.Z)*(hrp.CFrame-hrp.CFrame.Position)
			end
			pcall(function()hum:ChangeState(Enum.HumanoidStateType.Running)end)
		end
	elseif hum.FloorMaterial~=Enum.Material.Air and math.abs(vel.Y)<5 then
		lastSafeGroundCFrame=hrp.CFrame
	end
end

local function cleanMoaiVisuals()
	if not hasVerifiedMoaiActive(false)then return end
	local _,_,hrp=getCharParts()
	if not hrp or not isAnyMoaiWithinRadius(hrp)then return end
	local pGui=LP and LP:FindFirstChildOfClass("PlayerGui")
	if pGui then
		for _,obj in ipairs(pGui:GetDescendants())do
			if obj and obj.Parent then
				local n=string.lower(tostring(obj.Name or ""))
				if string.find(n,"moai",1,true)or string.find(n,"moyai",1,true)or string.find(n,"flashbang",1,true)or string.find(n,"jumpscare",1,true)then
					if obj:IsA("ScreenGui")then obj.Enabled=false
					elseif obj:IsA("GuiObject")then
						obj.Visible=false
						if obj:IsA("ImageLabel")or obj:IsA("ImageButton")then obj.ImageTransparency=1 end
					elseif obj:IsA("LocalScript")then pcall(function()obj.Disabled=true end)end
				end
			end
		end
	end
	for _,eff in ipairs(L:GetChildren())do
		if eff and eff.Parent and(eff:IsA("ColorCorrectionEffect")or eff:IsA("BlurEffect")or eff:IsA("BloomEffect"))then
			local en=string.lower(tostring(eff.Name or ""))
			if string.find(en,"moai",1,true)or string.find(en,"moyai",1,true)or string.find(en,"flash",1,true)then safeDestroy(eff)end
		end
	end
end

local function bindMoaiCharacterEvents(char,hum,hrp)
	safeDisconnect(humStateConn)humStateConn=nil
	safeDisconnect(humSitPropConn)humSitPropConn=nil
	safeDisconnect(humJumpPropConn)humJumpPropConn=nil
	if not char or not hum or not hrp then return end
	humStateConn=hum.StateChanged:Connect(function(_,newState)
		if not st.antiStatueOn or not shouldApplyMoaiRadiusDefense(char,hum,hrp)then return end
		if newState==Enum.HumanoidStateType.Seated then forceAntiSit(char,hum,hum.SeatPart)
		elseif newState==Enum.HumanoidStateType.Freefall or newState==Enum.HumanoidStateType.Jumping then preventMoaiLaunch(char,hum,hrp)end
	end)
	humSitPropConn=hum:GetPropertyChangedSignal("Sit"):Connect(function()
		if st.antiStatueOn and hum.Sit and shouldApplyMoaiRadiusDefense(char,hum,hrp)then forceAntiSit(char,hum,hum.SeatPart)end
	end)
	humJumpPropConn=hum:GetPropertyChangedSignal("Jump"):Connect(function()
		if shouldApplyMoaiRadiusDefense(char,hum,hrp)then applyMoaiJumpLock(hum) preventMoaiLaunch(char,hum,hrp)end
	end)
end

local function runMoaiMaintenanceCycle(forceVerify)
	if not st.antiStatueOn then resetMoaiCycleFlags() releaseMoaiJumpLock() return end
	local moaiPresent,count=verifyMoaiInWorkspace(forceVerify and true or false)
	if not moaiPresent or count<=0 then resetMoaiCycleFlags() releaseMoaiJumpLock() return end
	if not moaiWorldNotified then
		moaiWorldNotified=true moaiCycleNotified=true
		safeNotify("🗿 Anti-Moai Pronto","Moai no chão ("..tostring(count).."). Proteção ativa no raio.","Info")
	end
	local char,hum,hrp=getCharParts()
	if not char or not hum or not hrp or hum.Health<=0 then return end
	if not humStateConn or not humStateConn.Connected then bindMoaiCharacterEvents(char,hum,hrp)end
	if shouldApplyMoaiRadiusDefense(char,hum,hrp)then
		forceAntiSit(char,hum,hum.SeatPart)
		applyMoaiJumpLock(hum)
		preventMoaiLaunch(char,hum,hrp)
		cleanMoaiVisuals()
	elseif moaiJumpLocked then
		releaseMoaiJumpLock(hum)
	end
end

local function startMoaiMaintenanceLoop()
	moaiMaintenanceTask=cancelTask(moaiMaintenanceTask)
	moaiMaintenanceTask=task.spawn(function()
		while true do
			if st.antiStatueOn then pcall(runMoaiMaintenanceCycle,true)end
			task.wait(MOAI_CYCLE_SECONDS)
		end
	end)
end

if not charAddedGuardConn then
	charAddedGuardConn=LP.CharacterAdded:Connect(function(newChar)
		moaiJumpLocked=false lastSafeGroundCFrame=nil moaiNearNotified=false
		if not st.antiStatueOn then return end
		task.spawn(function()
			local hum=newChar:WaitForChild("Humanoid",5)
			local hrp=newChar:WaitForChild("HumanoidRootPart",5)
			if st.antiStatueOn and hum and hrp and hasVerifiedMoaiActive(true)then
				bindMoaiCharacterEvents(newChar,hum,hrp)
				if shouldApplyMoaiRadiusDefense(newChar,hum,hrp)then
					forceAntiSit(newChar,hum,hum.SeatPart) applyMoaiJumpLock(hum) preventMoaiLaunch(newChar,hum,hrp)
				end
			end
		end)
	end)
end

discConn("moaiDescAdded")
cn.moaiDescAdded=W.DescendantAdded:Connect(function(obj)
	if not st.antiStatueOn or not matchesMoaiItem(obj)then return end
	local now=os.clock()
	if now-lastMoaiDeferClock<0.5 then return end
	lastMoaiDeferClock=now
	task.defer(function()
		if not st.antiStatueOn or not obj or not obj.Parent then return end
		local root=resolveGroundedMoaiRoot(obj)
		if not root then return end
		verifiedMoaiRoots[root]=true
		lastMoaiVerifyClock=0
		if not moaiWorldNotified then
			moaiWorldNotified=true moaiCycleNotified=true
			safeNotify("🗿 Anti-Moai Pronto","Moai no chão detectado!","Info")
		end
	end)
end)

discConn("moaiDescRemoving")
cn.moaiDescRemoving=W.DescendantRemoving:Connect(function(obj)
	if verifiedMoaiRoots[obj]then verifiedMoaiRoots[obj]=nil end
end)

local function setupAntiStatueDefense(char)
	discConn("moaiCharAdded")
	discConn("moaiSeated")
	if not char then return end
	local hum=char:WaitForChild("Humanoid",5)
	local hrp=char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end
	bindMoaiCharacterEvents(char,hum,hrp)
	cn.moaiCharAdded=char.DescendantAdded:Connect(function(d)
		if not st.antiStatueOn or not shouldApplyMoaiRadiusDefense(char,hum,hrp)then return end
		if d:IsA("SeatWeld")or(d:IsA("Weld")and d.Name=="SeatWeld")then
			safeDestroy(d) forceAntiSit(char,hum,hum.SeatPart)
		elseif d:IsA("BodyVelocity")or d:IsA("LinearVelocity")or d:IsA("VectorForce")or d:IsA("BodyThrust")or d:IsA("BodyPosition")then
			preventMoaiLaunch(char,hum,hrp)
		end
	end)
	cn.moaiSeated=hum.Seated:Connect(function(active,seatPart)
		if not st.antiStatueOn or not active then return end
		if shouldApplyMoaiRadiusDefense(char,hum,hrp)then forceAntiSit(char,hum,seatPart) cleanMoaiVisuals()end
	end)
	if hasVerifiedMoaiActive(true)and shouldApplyMoaiRadiusDefense(char,hum,hrp)then
		forceAntiSit(char,hum,hum.SeatPart) applyMoaiJumpLock(hum) preventMoaiLaunch(char,hum,hrp)
	end
end

local function startAntiStatueLoop()
	discConn("antiStatue") discConn("antiStatueStep") discConn("antiStatueRender")
	local acc=0
	cn.antiStatue=RS.Heartbeat:Connect(function(dt)
		acc+=dt
		if acc<0.08 then return end
		acc=0
		local char,hum,hrp=getCharParts()
		if not char or not hum or not hrp or hum.Health<=0 then return end
		if not st.antiStatueOn or not hasVerifiedMoaiActive(false)then
			moaiNearActive=false moaiNearNotified=false
			if moaiJumpLocked then releaseMoaiJumpLock(hum)end
			return
		end
		if shouldApplyMoaiRadiusDefense(char,hum,hrp)then
			forceAntiSit(char,hum,hum.SeatPart) applyMoaiJumpLock(hum) preventMoaiLaunch(char,hum,hrp)
		elseif moaiJumpLocked then
			releaseMoaiJumpLock(hum)
		end
	end)
	startMoaiMaintenanceLoop()
end
startAntiStatueLoop()

-- =========================================================================
-- SISTEMA ANTI-KIRBY (BURACO NEGRO EM QUALQUER LOCAL)
-- =========================================================================
local kirbySources={}
local kirbyLastAnchorCF=nil
local kirbyLastAlert=0
local kirbyScanClock=0

local function isKirbySource(obj)
	if not isInst(obj)or not obj.Parent then return false end
	local n=string.lower(tostring(obj.Name or ""))
	if string.find(n,"kirby",1,true)or string.find(n,"blackhole",1,true)or string.find(n,"vortex",1,true)or string.find(n,"harpoon",1,true)or string.find(n,"mouseremote",1,true)then
		return true
	end
	if obj:IsA("Tool")then
		local tt=string.lower(tostring(obj.ToolTip or ""))
		if string.find(tt,"kirby",1,true)or n=="gravity"then return true end
	end
	return false
end

local function stripPullMoversFromChar(char,hrp)
	local targets={char,hrp}
	for _,root in ipairs(targets)do
		if isInst(root)and root.Parent then
			for _,d in ipairs(root:GetDescendants())do
				if d:IsA("BodyPosition")or d:IsA("BodyVelocity")or d:IsA("BodyGyro")or d:IsA("RocketPropulsion")then
					safeDestroy(d)
				elseif d:IsA("AlignPosition")or d:IsA("LinearVelocity")or d:IsA("VectorForce")then
					pcall(function()d.Enabled=false end)
				end
			end
		end
	end
end

local function refreshKirbySources()
	table.clear(kirbySources)
	local ok,desc=pcall(function()return W:GetDescendants()end)
	if ok and type(desc)=="table"then
		for _,d in ipairs(desc)do
			if isKirbySource(d)then
				kirbySources[d]=true
			end
		end
	end
end

local function isAnyKirbyNear(hrp)
	if not hrp or not isFiniteVec3(hrp.Position)then return false end
	for src,_ in pairs(kirbySources)do
		if not isInst(src)or not src.Parent then
			kirbySources[src]=nil
		else
			local pos=nil
			if src:IsA("BasePart")then pos=src.Position
			elseif src:IsA("Attachment")then pos=src.WorldPosition
			elseif src:IsA("Model")then
				local pp=src.PrimaryPart or src:FindFirstChildWhichIsA("BasePart",true)
				if pp then pos=pp.Position end
			end
			if pos and isFiniteVec3(pos)and(pos-hrp.Position).Magnitude<=140 then
				return true
			end
		end
	end
	return false
end

local function startAntiKirbySystem()
	discConn("kirbyAdded") discConn("kirbyRemoved") discConn("kirbyStep")
	cn.kirbyAdded=W.DescendantAdded:Connect(function(d)
		if st.antiKirbyOn and isKirbySource(d)then kirbySources[d]=true end
	end)
	cn.kirbyRemoved=W.DescendantRemoving:Connect(function(d)
		if kirbySources[d]then kirbySources[d]=nil end
	end)
	cn.kirbyStep=RS.Heartbeat:Connect(function(dt)
		if not st.antiKirbyOn then return end
		kirbyScanClock+=dt
		if kirbyScanClock>=2.0 then
			kirbyScanClock=0
			refreshKirbySources()
		end
		local char,hum,hrp=getCharParts()
		if not char or not hum or not hrp or hum.Health<=0 then return end
		stripPullMoversFromChar(char,hrp)

		local vel=hrp.AssemblyLinearVelocity
		local nearKirby=isAnyKirbyNear(hrp)
		local suddenPull=(vel.Magnitude>115)or(nearKirby and vel.Magnitude>55)
		if suddenPull then
			hrp.AssemblyLinearVelocity=Vector3.new(vel.X*0.1,math.clamp(vel.Y,-25,15),vel.Z*0.1)
			hrp.AssemblyAngularVelocity=Vector3.zero
			if kirbyLastAnchorCF and(hrp.Position-kirbyLastAnchorCF.Position).Magnitude>26 then
				hrp.CFrame=CFrame.new(kirbyLastAnchorCF.Position)*(hrp.CFrame-hrp.CFrame.Position)
			end
			if os.clock()-kirbyLastAlert>3 then
				kirbyLastAlert=os.clock()
				safeNotify("🌀 Anti-Kirby","Puxão de gravidade/Kirby bloqueado!","Success")
			end
		elseif hum.FloorMaterial~=Enum.Material.Air and vel.Magnitude<35 then
			kirbyLastAnchorCF=hrp.CFrame
		end
	end)
end
startAntiKirbySystem()

-- =========================================================================
-- SISTEMA TSUNAMI DE ZOMBIES (ATUALIZADO - BUTTON_SNOWBALL + WALLDELANTERA2)
-- =========================================================================
local ZOMBIE_GRAB_RADIUS=24
local ZOMBIE_LOOP_DELAY=0.14
local ZOMBIE_SWAP_PAUSE=0.08
local zombieTsunamiTask=nil

local function getZombieWallModel()
	return isInst(W)and W:FindFirstChild("WALLDELANTERA2")or nil
end

local function getZombieMachine()
	local wall=getZombieWallModel()
	if isInst(wall)then
		local m=wall:FindFirstChild("Machine")
		if isInst(m)then return m end
	end
	return isInst(W)and W:FindFirstChild("Machine")or nil
end

local function getZombieDropPoint()
	local machine=getZombieMachine()
	local dropPoint=isInst(machine)and machine:FindFirstChild("DropPoint1")or nil
	if isInst(dropPoint)and dropPoint:IsA("BasePart")then
		return dropPoint
	end
	return nil
end

local function getZombieWallTopCFrame()
	local wall=getZombieWallModel()
	if not isInst(wall)then return nil end
	if wall:IsA("Model")then
		local okBox,boxCF,boxSize=pcall(function()return wall:GetBoundingBox()end)
		if okBox and typeof(boxCF)=="CFrame"and typeof(boxSize)=="Vector3"and isFiniteVec3(boxCF.Position)then
			return CFrame.new(boxCF.Position+Vector3.new(0,(boxSize.Y*0.5)+4,0))
		end
		local okPivot,pivot=pcall(function()return wall:GetPivot()end)
		if okPivot and typeof(pivot)=="CFrame"and isFiniteVec3(pivot.Position)then
			return pivot+Vector3.new(0,8,0)
		end
	elseif wall:IsA("BasePart")and isFiniteVec3(wall.Position)then
		return CFrame.new(wall.Position+Vector3.new(0,(wall.Size.Y*0.5)+4,0))
	end
	return nil
end

local function teleportAboveZombieWall(hrp)
	if not isInst(hrp)or not hrp.Parent or not isFiniteVec3(hrp.Position)then return false end
	local topCF=getZombieWallTopCFrame()
	if not topCF then return false end
	if (hrp.Position-topCF.Position).Magnitude>14 then
		pcall(function()
			hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
			hrp.CFrame=topCF
		end)
		return true
	end
	return false
end

local function findSnowballButton()
	local machine=getZombieMachine()
	local roots={}
	if isInst(machine)then
		local btns=machine:FindFirstChild("Buttons")
		if isInst(btns)then table.insert(roots,btns)end
		table.insert(roots,machine)
	end
	if isInst(W)then table.insert(roots,W)end

	for _,root in ipairs(roots)do
		local okFind,exact=pcall(function()return root:FindFirstChild("Button_Snowball",true)end)
		if okFind and isInst(exact)then
			local cd=exact:FindFirstChildOfClass("ClickDetector")or exact:FindFirstChildWhichIsA("ClickDetector",true)
			if isInst(cd)then return cd,exact end
		end
	end

	for _,root in ipairs(roots)do
		local okDesc,desc=pcall(function()return root:GetDescendants()end)
		if okDesc and type(desc)=="table"then
			for _,obj in ipairs(desc)do
				if isInst(obj)and obj:IsA("ClickDetector")then
					local parent=obj.Parent
					local pName=string.lower(tostring(isInst(parent)and parent.Name or ""))
					if string.find(pName,"snowball",1,true)or string.find(pName,"zombie",1,true)then
						return obj,parent
					end
				end
			end
		end
	end
	return nil,nil
end

local function tryClickSnowballButton()
	local cd,btn=findSnowballButton()
	if isInst(cd)and typeof(fireclickdetector)=="function"then
		pcall(function()
			fireclickdetector(cd,0)
			fireclickdetector(cd)
		end)
		return true
	end
	if isInst(btn)then
		local okDesc,desc=pcall(function()return btn:GetDescendants()end)
		if okDesc and type(desc)=="table"then
			for _,d in ipairs(desc)do
				if isInst(d)and d:IsA("ProximityPrompt")then
					pcall(function()d.HoldDuration=0 end)
					if typeof(fireproximityprompt)=="function"then
						pcall(function()fireproximityprompt(d)end)
						return true
					end
				end
			end
		end
	end
	return false
end

local function findDroppedZombieLauncher()
	local dp=getZombieDropPoint()
	local machine=getZombieMachine()
	local inserted=isInst(machine)and machine:FindFirstChild("InsertedObjects")or nil
	local best,bestDist=nil,math.huge

	local okDesc,desc=pcall(function()return W:GetDescendants()end)
	if not okDesc or type(desc)~="table"then return nil end
	for _,obj in ipairs(desc)do
		if isInst(obj)and obj:IsA("Tool")and string.lower(tostring(obj.Name or ""))=="zombielauncher"then
			local handle=obj:FindFirstChild("Handle")
			if isInst(handle)and handle:IsA("BasePart")and isFiniteVec3(handle.Position)then
				local d=dp and(handle.Position-dp.Position).Magnitude or 0
				if isInst(inserted)and obj:IsDescendantOf(inserted)then
					d=d*0.5
				end
				if d<bestDist then
					bestDist,best=d,obj
				end
			end
		end
	end
	return best
end

local function tryGrabZombieLauncher(hrp)
	if not isInst(hrp)or not hrp.Parent or not isFiniteVec3(hrp.Position)then return end
	local dropped=findDroppedZombieLauncher()
	if not isInst(dropped)then return end
	local handle=dropped:FindFirstChild("Handle")
	if not isInst(handle)and handle:IsA("BasePart")and isFiniteVec3(handle.Position)then return end
	local dp=getZombieDropPoint()
	local nearDrop=not dp or(handle.Position-dp.Position).Magnitude<=(ZOMBIE_GRAB_RADIUS*3)
	if not nearDrop then return end

	if typeof(firetouchinterest)=="function"then
		local oldCF=hrp.CFrame
		pcall(function()
			hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
			hrp.CFrame=handle.CFrame
			firetouchinterest(hrp,handle,0)
			task.wait(0.03)
			firetouchinterest(hrp,handle,1)
			task.wait(0.03)
			hrp.CFrame=oldCF
		end)
	end
end

local function getZombieSwapTool(backpack)
	if not isInst(backpack)then return nil end
	for _,item in ipairs(backpack:GetChildren())do
		if isInst(item)and item:IsA("Tool")and string.lower(tostring(item.Name or ""))~="zombielauncher"then
			return item
		end
	end
	return nil
end

local function setZombieTsunamiState(active)
	local state=active and true or false
	st.zombieTsunamiOn=state
	HC.ZombieTsunami=state
	safeSaveC()
	zombieTsunamiTask=cancelTask(zombieTsunamiTask)
	if not state then return end
	zombieTsunamiTask=task.spawn(function()
		while st.zombieTsunamiOn do
			local char,hum,hrp=getCharParts()
			local backpack=LP and LP:FindFirstChildOfClass("Backpack")
			if isInst(char)and isInst(hum)and isInst(hrp)and isInst(backpack)and hum.Health>0 then
				local launcher=char:FindFirstChild("ZombieLauncher")or backpack:FindFirstChild("ZombieLauncher")
				if not isInst(launcher)then
					teleportAboveZombieWall(hrp)
					tryClickSnowballButton()
					task.wait(0.12)
					tryGrabZombieLauncher(hrp)
					launcher=char:FindFirstChild("ZombieLauncher")or backpack:FindFirstChild("ZombieLauncher")
				end
				if isInst(launcher)and launcher:IsA("Tool")then
					if launcher.Parent~=char then
						pcall(function()hum:EquipTool(launcher)end)
						task.wait(0.04)
					end
					pcall(function()launcher:Activate()end)
					local swapTool=getZombieSwapTool(backpack)
					if isInst(swapTool)then
						task.wait(ZOMBIE_SWAP_PAUSE)
						pcall(function()hum:EquipTool(swapTool)end)
					end
				end
			end
			task.wait(ZOMBIE_LOOP_DELAY)
		end
	end)
end

local function stDE(c)
	discConn("charDied")
	if not c then return end
	local h=c:WaitForChild("Humanoid",5)
	if not h then return end
	cn.charDied=h.Died:Connect(function()
		st.pDead=true
		local wb=L:FindFirstChild("VortexWallBlur")
		if not wb then wb=Instance.new("BlurEffect",L)wb.Name="VortexWallBlur"end
		local ti=TweenInfo.new(2.5,Enum.EasingStyle.Sine,Enum.EasingDirection.Out)
		TS:Create(wb,ti,{Size=45}):Play()
		if dF then TS:Create(dF,ti,{Brightness=-1,Contrast=-0.5}):Play()end
	end)
end

local tT=nil
local function rTT()
	if tT then safeDestroy(tT)tT=nil end
	if LP:FindFirstChild("Backpack")then local b=LP.Backpack:FindFirstChild("TeleportTool")if b then safeDestroy(b)end end
	if LP.Character then local c=LP.Character:FindFirstChild("TeleportTool")if c then safeDestroy(c)end end
end

local function gTT()
	rTT()
	if not st.ttOn then return end
	local T=Instance.new("Tool")
	T.Name,T.RequiresHandle,T.CanBeDropped="TeleportTool",false,false
	T.Activated:Connect(function()
		local m=LP and LP:GetMouse()
		local _,_,hrp=getCharParts()
		if m and m.Hit and hrp then
			hrp.CFrame=CFrame.new(m.Hit.Position+Vector3.new(0,3,0))
			safeNotify("✨","Teleporte realizado!","Success")
		end
	end)
	local bp=LP:WaitForChild("Backpack",3)
	if bp then T.Parent=bp tT=T end
end

local function isHealthPotionStrict(name,parentName)
	local n=string.lower(tostring(name or ""))
	local p=string.lower(tostring(parentName or ""))
	local hasHealth=string.find(n,"health")or string.find(n,"heal")or string.find(n,"vida")or string.find(n,"hp")or string.find(n,"poção")or string.find(n,"pocao")or string.find(n,"cura")or string.find(n,"potion")or string.find(n,"remedy")or
		string.find(p,"health")or string.find(p,"heal")or string.find(p,"vida")or string.find(p,"hp")or string.find(p,"poção")or string.find(p,"pocao")or string.find(p,"cura")or string.find(p,"potion")or string.find(p,"remedy")
	local isExcluded=string.find(n,"fire")or string.find(n,"speed")or string.find(n,"jump")or string.find(n,"sword")or string.find(n,"rainbow")or string.find(n,"carpet")or string.find(n,"launcher")or string.find(n,"spellbook")or string.find(n,"bat")or string.find(n,"rocket")or string.find(n,"thunder")or string.find(n,"moto")or string.find(n,"car")or string.find(n,"carro")or string.find(n,"vehicle")or
		string.find(p,"fire")or string.find(p,"speed")or string.find(p,"jump")or string.find(p,"sword")or string.find(p,"rainbow")or string.find(p,"carpet")or string.find(p,"launcher")or string.find(p,"spellbook")or string.find(p,"bat")or string.find(p,"moto")or string.find(p,"car")or string.find(p,"carro")or string.find(p,"vehicle")
	return hasHealth and not isExcluded
end

local lastPotionUse=0
local lastCombatToolName=nil

local function setupToolTracking()
	discConn("tool")
	local acc=0
	cn.tool=RS.Heartbeat:Connect(function(dt)
		acc+=dt
		if acc<0.25 then return end
		acc=0
		local c=LP and LP.Character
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
	if os.clock()-lastPotionUse<0.4 then return end
	local c,hum,_=getCharParts()
	local bp=(c and c:FindFirstChild("Backpack"))or(LP and LP:FindFirstChild("Backpack"))
	if not c or not hum or not bp or hum.Health<=0 then return end
	lastPotionUse=os.clock()
	local currentTool=nil
	for _,item in ipairs(c:GetChildren())do
		if item:IsA("Tool")and not isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then
			currentTool=item lastCombatToolName=item.Name break
		end
	end
	local potion=nil
	for _,item in ipairs(c:GetChildren())do
		if item:IsA("Tool")and isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then potion=item break end
	end
	if not potion then
		for _,item in ipairs(bp:GetChildren())do
			if item:IsA("Tool")and isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then potion=item break end
		end
	end
	if potion then
		pcall(function()potion.Parent=c end)
		pcall(function()potion:Activate()end)
		task.wait(0.05)
		pcall(function()potion:Activate()end)
		task.delay(0.12,function()
			if not c or not c:FindFirstChildOfClass("Humanoid")or hum.Health<=0 then return end
			local targetTool=(currentTool and currentTool.Parent)and currentTool or nil
			if not targetTool and lastCombatToolName then
				targetTool=(bp and bp:FindFirstChild(lastCombatToolName))or c:FindFirstChild(lastCombatToolName)
			end
			if targetTool and targetTool.Parent then pcall(function()targetTool.Parent=c end)end
		end)
	end
end

discConn("lpCharAdded")
cn.lpCharAdded=LP.CharacterAdded:Connect(function(c)
	st.pDead=false kirbyLastAnchorCF=nil
	if dF then TS:Create(dF,TweenInfo.new(0.2,Enum.EasingStyle.Sine),{Brightness=0,Contrast=0}):Play()end
	local wb=L:FindFirstChild("VortexWallBlur")if wb then TS:Create(wb,TweenInfo.new(0.2,Enum.EasingStyle.Sine),{Size=0}):Play()end
	stDE(c) setupAntiStatueDefense(c) setupToolTracking()
	if st.ttOn then task.spawn(function()task.wait(0.5)gTT()end)end
end)
if LP.Character then stDE(LP.Character) setupAntiStatueDefense(LP.Character) end

local function gPB(cam,c)
	if not st.wbOn or not cam then return 0 end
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
local function cNPC(o)if isInst(o)and o:IsA("Model")and o:FindFirstChild("Humanoid")and o:FindFirstChild("HumanoidRootPart")and not P:GetPlayerFromCharacter(o)then CNPCs[o]=true end end
for _,o in ipairs(W:GetDescendants())do cNPC(o)end
discConn("npcAdded")
cn.npcAdded=W.DescendantAdded:Connect(function(o)
	if isInst(o)and o:IsA("Humanoid")and isInst(o.Parent)and o.Parent:IsA("Model")then
		task.defer(function()if isInst(o.Parent)then cNPC(o.Parent)end end)
	end
end)
discConn("npcRemoving")
cn.npcRemoving=W.DescendantRemoving:Connect(function(o)if CNPCs[o]then CNPCs[o]=nil end end)

local CTh={MBG=Color3.fromRGB(36,36,37),TB=Color3.fromRGB(30,30,30),A=Color3.fromRGB(52,152,219)}
local TE={Bgs={},TBs={},Accs={},Tgls={},Txs={},IC={}}
local function appT(m,t,a,tn)
	if not m or not t or not a then return end
	CTh.MBG,CTh.TB,CTh.A=m,t,a
	if tn then HC.SelectedTheme=tostring(tn) safeSaveC()end
	for _,f in pairs(TE.Bgs)do if isInst(f)and f.Parent then f.BackgroundColor3=m end end
	for _,f in pairs(TE.TBs)do if isInst(f)and f.Parent then f.BackgroundColor3=t end end
	for _,o in pairs(TE.Accs)do if isInst(o)and o.Parent then if o:IsA("UIStroke")then o.Color=a else o.BackgroundColor3=a end end end
	for _,tx in pairs(TE.Txs)do if isInst(tx)and tx.Parent then tx.TextColor3=a end end
	for bg,sF in pairs(TE.Tgls)do if isInst(bg)and bg.Parent and type(sF)=="function"then local ok,res=pcall(sF)if ok and res then TS:Create(bg,TweenInfo.new(0.2),{BackgroundColor3=a}):Play()end end end
end

local SG=Instance.new("ScreenGui",TP)SG.Name="VortexGraphicsHub"SG.ResetOnSpawn=false
local ANotif={}

sNotif=function(tl,tx,nt)
	if not st.jelOn and(nt=="Info"or tl=="🟢"or tl=="🔴")then return end
	if not isInst(SG)or not SG.Parent then return end
	if tl=="Alvo"then
		for i=#ANotif,1,-1 do
			local v=ANotif[i]
			if isInst(v)and v:FindFirstChild("NTitle")and v.NTitle.Text=="Alvo"then safeDestroy(v)table.remove(ANotif,i)end
		end
		for i,v in ipairs(ANotif)do if isInst(v)and v.Parent then TS:Create(v,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-320,1,-85-((i-1)*75))}):Play()end end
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
	local Txt=Instance.new("TextLabel",NF)Txt.Name="NTitle" Txt.Size,Txt.Position,Txt.BackgroundTransparency,Txt.Text,Txt.TextColor3,Txt.Font,Txt.TextSize,Txt.TextXAlignment=UDim2.new(1,-65,0,20),UDim2.new(0,55,0,10),1,tostring(tl or ""),cc,Enum.Font.GothamBold,14,Enum.TextXAlignment.Left
	local Dsc=Instance.new("TextLabel",NF)Dsc.Size,Dsc.Position,Dsc.BackgroundTransparency,Dsc.Text,Dsc.TextColor3,Dsc.Font,Dsc.TextSize,Dsc.TextWrapped,Dsc.TextXAlignment=UDim2.new(1,-65,0,25),UDim2.new(0,55,0,30),1,tostring(tx or ""),Color3.fromRGB(240,240,240),Enum.Font.Gotham,12,true,Enum.TextXAlignment.Left Dsc.RichText=true
	local PBg=Instance.new("Frame",NF)PBg.Size,PBg.Position,PBg.BackgroundColor3,PBg.BorderSizePixel=UDim2.new(1,0,0,3),UDim2.new(0,0,1,-3),Color3.fromRGB(40,40,45),0
	Instance.new("UICorner",PBg).CornerRadius=UDim.new(0,6)
	local PBar=Instance.new("Frame",PBg)PBar.Size,PBar.BackgroundColor3,PBar.BorderSizePixel=UDim2.new(1,0,1,0),cc,0
	Instance.new("UICorner",PBar).CornerRadius=UDim.new(0,6)
	table.insert(ANotif,NF)
	TS:Create(NF,TweenInfo.new(0.4,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.new(1,-320,1,-85-(#ANotif-1)*75)}):Play()
	TS:Create(PBar,TweenInfo.new(4,Enum.EasingStyle.Linear),{Size=UDim2.new(0,0,1,0)}):Play()
	task.delay(4,function()
		if isInst(NF)and NF.Parent then
			local oT=TS:Create(NF,TweenInfo.new(0.4,Enum.EasingStyle.Quint,Enum.EasingDirection.In),{Position=UDim2.new(1,20,1,NF.Position.Y.Offset)})
			oT:Play()
			oT.Completed:Connect(function()
				safeDestroy(NF)
				for i,v in ipairs(ANotif)do if v==NF then table.remove(ANotif,i)break end end
				for i,v in ipairs(ANotif)do if isInst(v)and v.Parent then TS:Create(v,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-320,1,-85-((i-1)*75))}):Play()end end
			end)
		end
	end)
end

local function bindSmoothButton(btn,fn,cooldown)
	if not isInst(btn)or not btn:IsA("GuiButton")or type(fn)~="function"then return end
	local lock,lastClick,cd=false,0,math.max(0,tonumber(cooldown)or 0.05)
	return btn.MouseButton1Click:Connect(function()
		if lock or not isInst(btn)or not btn.Parent then return end
		local now=os.clock()
		if (now-lastClick)<cd then return end
		lastClick=now lock=true
		local ok=pcall(fn)
		lock=false
		if not ok and isInst(btn)and btn.Parent then
			safeNotify("Aviso","Ação protegida contra erro temporário.","Error")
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
if LP and LP.UserId then getHeadshotCached(LP.UserId,Enum.ThumbnailSize.Size100x100,function(img)if isInst(PIco)and PIco.Parent then PIco.Image=img end end)end

local Ttl=Instance.new("TextLabel",TB)Ttl.Size,Ttl.Position,Ttl.Text,Ttl.TextColor3,Ttl.Font,Ttl.TextSize,Ttl.BackgroundTransparency,Ttl.TextXAlignment=UDim2.new(1,-80,1,0),UDim2.new(0,45,0,0),"⚡ Vortex Hub V18 - Supreme",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,14,1,Enum.TextXAlignment.Left

local CBn=Instance.new("TextButton",TB)CBn.Size,CBn.Position,CBn.BackgroundTransparency,CBn.Text,CBn.TextColor3,CBn.Font,CBn.TextSize=UDim2.new(0,40,0,40),UDim2.new(1,-40,0,0),1,"X",Color3.fromRGB(200,200,200),Enum.Font.GothamBold,16

local function setHubMinimized(minimized)
	if not isInst(MF)or not isInst(OBtn)or not MF.Parent or not OBtn.Parent then return end
	local isMin=minimized and true or false
	MF.Visible=not isMin
	OBtn.Visible=isMin
end

bindSmoothButton(CBn,function()setHubMinimized(true)end)
bindSmoothButton(OBtn,function()setHubMinimized(false)end)

local TC=Instance.new("Frame",MF)TC.Size,TC.Position,TC.BackgroundTransparency=UDim2.new(1,0,0,30),UDim2.new(0,0,0,40),1

local TAB_COUNT=9
local TAB_W=1/TAB_COUNT
local function cTB(n,idx,w)
	local B=Instance.new("TextButton",TC)
	B.Size,B.Position,B.BackgroundColor3,B.Text,B.TextColor3,B.Font,B.TextSize=UDim2.new(w or TAB_W,0,1,0),UDim2.new(idx*TAB_W,0,0,0),Color3.fromRGB(30,30,30),n,Color3.fromRGB(150,150,150),Enum.Font.GothamBold,9.5
	return B
end

local tMB,tEB,tPB,tPrB,tHB,tThB,tVB,tDCB,tMiscB=
	cTB("🔧 Princ.",0),cTB("👁️ ESPS",1),cTB("👤 Player",2),cTB("🛡️ Prot.",3),
	cTB("📜 Hist.",4),cTB("🎨 Temas",5),cTB("👀 Viewer",6),cTB("⚔️ Comb.",7),
	cTB("🧩 Misc",8)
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

local sM,sE,sP,sPr,sH,sTh,sV,sDC,sMisc=cScr(36),cScr(36),cScr(36),cScr(36),cScr(120),cScr(36),cScr(48),cScr(42),cScr(36)
sM.Visible=true

local activeTabBtn=tMB
local function sTab(aB,aS)
	if not isInst(aB)or not isInst(aS)or not aB.Parent or not aS.Parent then return end
	if activeTabBtn==aB and aS.Visible then return end
	activeTabBtn=aB
	local t={{tMB,sM},{tEB,sE},{tPB,sP},{tPrB,sPr},{tHB,sH},{tThB,sTh},{tVB,sV},{tDCB,sDC},{tMiscB,sMisc}}
	for _,d in ipairs(t)do
		local b,s=d[1],d[2]
		if isInst(b)and isInst(s)and b.Parent and s.Parent then
			if b==aB then b.BackgroundColor3=Color3.fromRGB(45,45,45) b.TextColor3=Color3.fromRGB(255,255,255) s.Visible=true
			else b.BackgroundColor3=Color3.fromRGB(30,30,30) b.TextColor3=Color3.fromRGB(150,150,150) s.Visible=false end
		end
	end
end

bindSmoothButton(tMB,function()sTab(tMB,sM)end,0.02)
bindSmoothButton(tEB,function()sTab(tEB,sE)end,0.02)
bindSmoothButton(tPB,function()sTab(tPB,sP)end,0.02)
bindSmoothButton(tPrB,function()sTab(tPrB,sPr)end,0.02)
bindSmoothButton(tHB,function()sTab(tHB,sH)end,0.02)
bindSmoothButton(tThB,function()sTab(tThB,sTh)end,0.02)
bindSmoothButton(tVB,function()sTab(tVB,sV)end,0.02)
bindSmoothButton(tDCB,function()sTab(tDCB,sDC)end,0.02)
bindSmoothButton(tMiscB,function()sTab(tMiscB,sMisc)end,0.02)

local function cST(n,p,order)
	local T=Instance.new("TextLabel",p)
	T.Size,T.BackgroundTransparency,T.Text,T.TextColor3,T.Font,T.TextSize,T.TextXAlignment=UDim2.new(1,0,0,25),1,tostring(n or ""),CTh.A,Enum.Font.GothamBlack,13,Enum.TextXAlignment.Left
	if order then T.LayoutOrder=order end
	table.insert(TE.Txs,T)
end

local function cTog(n,p,iS,cb,ck,order)
	local initFlag=(ck and HC[ck]~=nil)and(HC[ck]and true or false)or(iS and true or false)
	local F=Instance.new("Frame",p)F.Size,F.BackgroundColor3=UDim2.new(1,0,0,42),Color3.fromRGB(45,45,45)
	if order then F.LayoutOrder=order end
	Instance.new("UICorner",F).CornerRadius=UDim.new(0,6)
	local lbl=Instance.new("TextLabel",F)lbl.Size,lbl.Position,lbl.Text,lbl.TextColor3,lbl.Font,lbl.TextSize,lbl.BackgroundTransparency,lbl.TextXAlignment=UDim2.new(0.7,0,1,0),UDim2.new(0.05,0,0,0),tostring(n or ""),Color3.fromRGB(255,255,255),Enum.Font.Gotham,13,1,Enum.TextXAlignment.Left lbl.RichText=true
	local SB=Instance.new("Frame",F)SB.Size,SB.Position,SB.BackgroundColor3=UDim2.new(0,40,0,20),UDim2.new(1,-55,0.5,-10),initFlag and CTh.A or Color3.fromRGB(70,70,70)
	Instance.new("UICorner",SB).CornerRadius=UDim.new(1,0)
	local SK=Instance.new("Frame",SB)SK.Size,SK.Position,SK.BackgroundColor3=UDim2.new(0,16,0,16),initFlag and UDim2.new(1,-18,0.5,-8)or UDim2.new(0,2,0.5,-8),Color3.fromRGB(255,255,255)
	Instance.new("UICorner",SK).CornerRadius=UDim.new(1,0)
	local flag,busy,toggleSeq=initFlag,false,0
	TE.Tgls[SB]=function()return flag end
	local function sVS(ns,skipSave)
		flag=ns and true or false
		if isInst(SB)and SB.Parent then TS:Create(SB,TweenInfo.new(0.14),{BackgroundColor3=flag and CTh.A or Color3.fromRGB(70,70,70)}):Play()end
		if isInst(SK)and SK.Parent then TS:Create(SK,TweenInfo.new(0.14),{Position=flag and UDim2.new(1,-18,0.5,-8)or UDim2.new(0,2,0.5,-8)}):Play()end
		if ck and not skipSave then HC[ck]=flag safeSaveC()end
	end
	local B=Instance.new("TextButton",F)B.Size,B.BackgroundTransparency,B.Text=UDim2.new(1,0,1,0),1,""
	bindSmoothButton(B,function()
		if busy or not isInst(B)or not B.Parent then return end
		busy=true toggleSeq+=1 local seq=toggleSeq local nextState=not flag
		sVS(nextState)
		local ok=true
		if type(cb)=="function"then
			ok=pcall(cb,nextState,sVS)
			if not ok then
				sVS(not nextState,true)
			end
		end
		if seq==toggleSeq then busy=false end
	end,0.035)
	if ck then TE.IC[ck]=function()if flag and type(cb)=="function"then pcall(cb,true,sVS)end end end
	return sVS
end

do
	local MAX_HISTORY_ITEMS=60
	local AJT={}
	local function sJET(p,et)
		if not st.jelOn or not p or not isInst(SG)or not SG.Parent then return end
		local isJ=(et=="JOIN")
		local aC=isJ and Color3.fromRGB(0,255,150)or Color3.fromRGB(255,70,90)
		local Tst=Instance.new("Frame",SG)
		Tst.Size,Tst.BackgroundColor3,Tst.BorderSizePixel,Tst.BackgroundTransparency,Tst.ClipsDescendants=UDim2.new(0,280,0,60),Color3.fromRGB(20,20,25),0,0.05,true
		Instance.new("UICorner",Tst).CornerRadius=UDim.new(0,10)
		local Sk=Instance.new("UIStroke",Tst)Sk.Color,Sk.Thickness,Sk.Transparency=aC,1.5,0.2
		local AB=Instance.new("Frame",Tst)AB.Size,AB.BackgroundColor3,AB.BorderSizePixel=UDim2.new(0,4,1,0),aC,0
		Instance.new("UICorner",AB).CornerRadius=UDim.new(0,10)
		local Im=Instance.new("ImageLabel",Tst)Im.Size,Im.Position,Im.BackgroundColor3,Im.BackgroundTransparency,Im.BorderSizePixel=UDim2.new(0,42,0,42),UDim2.new(0,12,0.5,-21),Color3.fromRGB(30,30,38),0.2,0
		Instance.new("UICorner",Im).CornerRadius=UDim.new(1,0)Instance.new("UIStroke",Im).Color=aC
		if p.UserId then getHeadshotCached(p.UserId,Enum.ThumbnailSize.Size100x100,function(img)if isInst(Im)and Im.Parent then Im.Image=img end end)end
		local TL=Instance.new("TextLabel",Tst)TL.Size,TL.Position,TL.BackgroundTransparency,TL.Text,TL.TextColor3,TL.Font,TL.TextSize,TL.TextXAlignment=UDim2.new(1,-65,0,20),UDim2.new(0,62,0,10),1,isJ and"🟢 ENTRADA"or"🔴 SAÍDA",aC,Enum.Font.GothamBlack,11,Enum.TextXAlignment.Left
		local ML=Instance.new("TextLabel",Tst)ML.Size,ML.Position,ML.BackgroundTransparency,ML.Text,ML.TextColor3,ML.Font,ML.TextSize,ML.TextTruncate,ML.TextXAlignment=UDim2.new(1,-68,0,20),UDim2.new(0,62,0,28),1,(p.DisplayName or p.Name or "Jogador").." (@"..(p.Name or "?")..")",Color3.fromRGB(245,245,255),Enum.Font.GothamBold,12,Enum.TextTruncate.AtEnd,Enum.TextXAlignment.Left
		table.insert(AJT,Tst)
		local tY=-85-(#AJT-1)*68
		Tst.Position=UDim2.new(1,20,1,tY)
		TS:Create(Tst,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(1,-295,1,tY)}):Play()
		task.delay(4,function()
			if isInst(Tst)and Tst.Parent then
				local oT=TS:Create(Tst,TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(1,20,1,Tst.Position.Y.Offset),BackgroundTransparency=1})
				oT:Play()
				oT.Completed:Connect(function()
					safeDestroy(Tst)
					for i,v in ipairs(AJT)do if v==Tst then table.remove(AJT,i)break end end
					for i,v in ipairs(AJT)do if isInst(v)and v.Parent then TS:Create(v,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-295,1,-85-((i-1)*68))}):Play()end end
				end)
			end
		end)
	end

	local function openPlayerProfileModal(p)
		if not p or not isInst(SG)or not SG.Parent then return end
		local ModalBg=Instance.new("Frame",SG)ModalBg.Size,ModalBg.Position,ModalBg.BackgroundColor3,ModalBg.BackgroundTransparency,ModalBg.ZIndex=UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),Color3.fromRGB(0,0,0),1,200
		local BlurEffect=Instance.new("BlurEffect",L)BlurEffect.Size,BlurEffect.Name=15,"VortexProfileBlur"
		local Card=Instance.new("Frame",ModalBg)Card.Size,Card.Position,Card.BackgroundColor3,Card.Active=UDim2.new(0,380,0,240),UDim2.new(0.5,-190,0.5,-120),Color3.fromRGB(22,22,28),true
		Instance.new("UICorner",Card).CornerRadius=UDim.new(0,14)
		local CardStroke=Instance.new("UIStroke",Card)CardStroke.Color,CardStroke.Thickness=CTh.A,1.5
		local TopHeader=Instance.new("Frame",Card)TopHeader.Size,TopHeader.BackgroundColor3,TopHeader.BorderSizePixel=UDim2.new(1,0,0,45),Color3.fromRGB(28,28,36),0
		Instance.new("UICorner",TopHeader).CornerRadius=UDim.new(0,14)
		local TitleModal=Instance.new("TextLabel",TopHeader)TitleModal.Size,TitleModal.Position,TitleModal.BackgroundTransparency,TitleModal.Text,TitleModal.TextColor3,TitleModal.Font,TitleModal.TextSize,TitleModal.TextXAlignment=UDim2.new(1,-50,1,0),UDim2.new(0,16,0,0),1,"⚡ Perfil do Jogador",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,15,Enum.TextXAlignment.Left
		local CloseBtn=Instance.new("TextButton",TopHeader)CloseBtn.Size,CloseBtn.Position,CloseBtn.BackgroundTransparency,CloseBtn.Text,CloseBtn.TextColor3,CloseBtn.Font,CloseBtn.TextSize=UDim2.new(0,35,0,35),UDim2.new(1,-40,0.5,-17.5),1,"✕",Color3.fromRGB(200,200,210),Enum.Font.GothamBold,16
		bindSmoothButton(CloseBtn,function()safeDestroy(BlurEffect)safeDestroy(ModalBg)end)
		local AvatarBg=Instance.new("Frame",Card)AvatarBg.Size,AvatarBg.Position,AvatarBg.BackgroundColor3,AvatarBg.BorderSizePixel=UDim2.new(0,85,0,85),UDim2.new(0,18,0,60),Color3.fromRGB(30,30,38),0
		Instance.new("UICorner",AvatarBg).CornerRadius=UDim.new(1,0)
		local AvStk=Instance.new("UIStroke",AvatarBg)AvStk.Color,AvStk.Thickness=CTh.A,2
		local AvatarImg=Instance.new("ImageLabel",AvatarBg)AvatarImg.Size,AvatarImg.Position,AvatarImg.BackgroundTransparency=UDim2.new(1,-6,1,-6),UDim2.new(0,3,0,3),1
		Instance.new("UICorner",AvatarImg).CornerRadius=UDim.new(1,0)
		if p.UserId then getHeadshotCached(p.UserId,Enum.ThumbnailSize.Size150x150,function(img)if isInst(AvatarImg)and AvatarImg.Parent then AvatarImg.Image=img end end)end
		local CreationLbl=Instance.new("TextLabel",Card)CreationLbl.Size,CreationLbl.Position,CreationLbl.BackgroundTransparency,CreationLbl.Text,CreationLbl.TextColor3,CreationLbl.Font,CreationLbl.TextSize=UDim2.new(0,105,0,50),UDim2.new(0,8,0,152),1,"📅 Criado em:\nCalculando...",Color3.fromRGB(150,150,165),Enum.Font.Gotham,10
		CreationLbl.TextWrapped,CreationLbl.TextXAlignment=true,Enum.TextXAlignment.Center
		local daysAgo=p.AccountAge or 0
		CreationLbl.Text="📅 Criado em:\n"..os.date("%d/%m/%Y",os.time()-(daysAgo*86400)).." ("..daysAgo.." dias)"
		local NameLbl=Instance.new("TextLabel",Card)NameLbl.Size,NameLbl.Position,NameLbl.BackgroundTransparency,NameLbl.Text,NameLbl.TextColor3,NameLbl.Font,NameLbl.TextSize=UDim2.new(1,-130,0,24),UDim2.new(0,120,0,58),1,p.DisplayName or p.Name or "",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,15
		NameLbl.TextXAlignment,NameLbl.TextTruncate=Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		local UserLbl=Instance.new("TextLabel",Card)UserLbl.Size,UserLbl.Position,UserLbl.BackgroundTransparency,UserLbl.Text,UserLbl.TextColor3,UserLbl.Font,UserLbl.TextSize=UDim2.new(1,-130,0,20),UDim2.new(0,120,0,82),1,"@"..(p.Name or ""),Color3.fromRGB(170,170,185),Enum.Font.Gotham,12
		UserLbl.TextXAlignment,UserLbl.TextTruncate=Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		local IdLbl=Instance.new("TextLabel",Card)IdLbl.Size,IdLbl.Position,IdLbl.BackgroundTransparency,IdLbl.Text,IdLbl.TextColor3,IdLbl.Font,IdLbl.TextSize=UDim2.new(1,-130,0,20),UDim2.new(0,120,0,105),1,"ID: "..tostring(p.UserId or ""),Color3.fromRGB(90,210,255),Enum.Font.GothamBold,12
		IdLbl.TextXAlignment=Enum.TextXAlignment.Left
		local CopyBtn=Instance.new("TextButton",Card)CopyBtn.Size,CopyBtn.Position,CopyBtn.BackgroundColor3,CopyBtn.Text,CopyBtn.TextColor3,CopyBtn.Font,CopyBtn.TextSize=UDim2.new(1,-36,0,38),UDim2.new(0,18,1,-48),CTh.A,"📋 Copiar ID do Jogador",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13
		Instance.new("UICorner",CopyBtn).CornerRadius=UDim.new(0,8)
		bindSmoothButton(CopyBtn,function()
			if typeof(setclipboard)=="function"then
				pcall(function()setclipboard(tostring(p.UserId or ""))end)
				safeNotify("Copiado","ID copiado para a área de transferência!","Success")
			else
				safeNotify("Erro","Seu executor não suporta setclipboard.","Error")
			end
		end)
	end

	cST("📜 HISTÓRICO DE ENTRADAS E SAÍDAS",sH)
	cTog("🔔 Notificações",sH,st.jelOn,function(v)st.jelOn=v end,"Notifications")
	local HistoryListFrame=Instance.new("Frame",sH)
	HistoryListFrame.Size,HistoryListFrame.BackgroundTransparency,HistoryListFrame.AutomaticSize=UDim2.new(1,0,0,0),1,Enum.AutomaticSize.Y
	local HistoryLayout=Instance.new("UIListLayout",HistoryListFrame)HistoryLayout.Padding,HistoryLayout.HorizontalAlignment,HistoryLayout.SortOrder=UDim.new(0,8),Enum.HorizontalAlignment.Center,Enum.SortOrder.LayoutOrder

	local trackedHistoryUsers,historyBtns={},{}
	local function aLH(p,et)
		if not p or not p.UserId then return end
		if et=="JOIN"and trackedHistoryUsers[p.UserId]then return end
		if et=="JOIN"then trackedHistoryUsers[p.UserId]=true end
		if et=="EXIT"then trackedHistoryUsers[p.UserId]=nil end
		local ts,isJ=os.date("%H:%M:%S"),et=="JOIN"
		local aC=isJ and Color3.fromRGB(0,230,120)or Color3.fromRGB(255,65,85)
		local bC=isJ and Color3.fromRGB(25,42,32)or Color3.fromRGB(42,22,26)
		sJET(p,et)
		local IF=Instance.new("TextButton",HistoryListFrame)IF.Size,IF.BackgroundColor3,IF.AutoButtonColor,IF.Text=UDim2.new(1,-4,0,52),Color3.fromRGB(30,30,35),true,""
		Instance.new("UICorner",IF).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",IF).Color=aC
		bindSmoothButton(IF,function()openPlayerProfileModal(p)end)
		local SB=Instance.new("Frame",IF)SB.Size,SB.BackgroundColor3,SB.BorderSizePixel=UDim2.new(0,5,1,0),aC,0 Instance.new("UICorner",SB).CornerRadius=UDim.new(0,8)
		local AB=Instance.new("ImageLabel",IF)AB.Size,AB.Position,AB.BackgroundColor3,AB.BorderSizePixel=UDim2.new(0,36,0,36),UDim2.new(0,12,0.5,-18),bC,0
		Instance.new("UICorner",AB).CornerRadius=UDim.new(1,0)Instance.new("UIStroke",AB).Color=aC
		getHeadshotCached(p.UserId,Enum.ThumbnailSize.Size100x100,function(img)if isInst(AB)and AB.Parent then AB.Image=img end end)
		local NL=Instance.new("TextLabel",IF)NL.Size,NL.Position,NL.BackgroundTransparency,NL.Text,NL.TextColor3,NL.Font,NL.TextSize,NL.TextXAlignment,NL.TextTruncate=UDim2.new(1,-185,0,20),UDim2.new(0,56,0,8),1,(p.DisplayName or p.Name or "Jogador").." (@"..(p.Name or "?")..")",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,12,Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		local TiL=Instance.new("TextLabel",IF)TiL.Size,TiL.Position,TiL.BackgroundTransparency,TiL.Text,TiL.TextColor3,TiL.Font,TiL.TextSize,TiL.TextXAlignment=UDim2.new(1,-185,0,16),UDim2.new(0,56,0,28),1,"🕒 Horário: "..ts.." | ID: "..tostring(p.UserId),Color3.fromRGB(160,160,170),Enum.Font.Gotham,10,Enum.TextXAlignment.Left
		local TBx=Instance.new("Frame",IF)TBx.Size,TBx.Position,TBx.BackgroundColor3,TBx.BorderSizePixel=UDim2.new(0,110,0,26),UDim2.new(1,-118,0.5,-13),bC,0 Instance.new("UICorner",TBx).CornerRadius=UDim.new(0,6)Instance.new("UIStroke",TBx).Color=aC
		local TLL=Instance.new("TextLabel",TBx)TLL.Size,TLL.BackgroundTransparency,TLL.Text,TLL.TextColor3,TLL.Font,TLL.TextSize=UDim2.new(1,0,1,0),1,isJ and"🟢 CONECTOU"or"🔴 DESCONECTOU",aC,Enum.Font.GothamBlack,9
		table.insert(historyBtns,IF)
		while #historyBtns>MAX_HISTORY_ITEMS do safeDestroy(table.remove(historyBtns,1))end
	end

	for _,p in ipairs(P:GetPlayers())do if p~=LP then aLH(p,"JOIN")end end
	st.aLH=aLH
end

local function bindSliderInput(SF,Tk,onUpdate)
	if not isInst(SF)or not isInst(Tk)or type(onUpdate)~="function"then return end
	local drag=false
	local function getPosX(ip)
		local ok,pos=pcall(function()return ip and ip.Position end)
		return (ok and typeof(pos)=="Vector3")and pos.X or nil
	end
	local function upd(ip)
		if not isInst(Tk)or not Tk.Parent then return end
		local x=getPosX(ip)
		if not x then return end
		local absPos,absSize=Tk.AbsolutePosition,Tk.AbsoluteSize
		if not absSize or absSize.X<=0 then return end
		local pX=math.clamp(x-absPos.X,0,absSize.X)
		pcall(onUpdate,pX/absSize.X)
	end
	SF.InputBegan:Connect(function(ip)
		if isPressInput(ip)then drag=true upd(ip)end
	end)
	SF.InputEnded:Connect(function(ip)
		if isPressInput(ip)then drag=false end
	end)
	UIS.InputEnded:Connect(function(ip)
		if drag and isPressInput(ip)then drag=false end
	end)
	UIS.InputChanged:Connect(function(ip)
		if drag and isMoveInput(ip)then upd(ip)end
	end)
end

local function cSli(n,rT,mV,mxV,cV,p,cb,ck)
	local initV=(ck and type(HC[ck])=="number")and HC[ck]or cV
	local curV=initV
	local SF=Instance.new("Frame",p)SF.Size,SF.BackgroundColor3=UDim2.new(1,0,0,65),Color3.fromRGB(42,42,45)
	Instance.new("UICorner",SF).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",SF).Color=Color3.fromRGB(60,60,65)
	local TL=Instance.new("TextLabel",SF)TL.Size,TL.Position,TL.Text,TL.TextColor3,TL.Font,TL.TextSize,TL.BackgroundTransparency,TL.TextXAlignment=UDim2.new(1,-20,0,20),UDim2.new(0,12,0,6),n.." [ "..tostring(initV).." ]",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left
	local RL=Instance.new("TextLabel",SF)RL.Size,RL.Position,RL.Text,RL.TextColor3,RL.Font,RL.TextSize,RL.BackgroundTransparency,RL.TextXAlignment=UDim2.new(1,-20,0,14),UDim2.new(0,12,0,24),"Recomendado: "..rT,Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,1,Enum.TextXAlignment.Left
	local Tk=Instance.new("Frame",SF)Tk.Size,Tk.Position,Tk.BackgroundColor3=UDim2.new(1,-24,0,8),UDim2.new(0,12,0,46),Color3.fromRGB(25,25,28)Instance.new("UICorner",Tk).CornerRadius=UDim.new(1,0)
	local span=(mxV~=mV)and(mxV-mV)or 1
	local pI=math.clamp((initV-mV)/span,0,1)
	local F=Instance.new("Frame",Tk)F.Size,F.BackgroundColor3=UDim2.new(pI,0,1,0),CTh.A Instance.new("UICorner",F).CornerRadius=UDim.new(1,0)table.insert(TE.Accs,F)
	local K=Instance.new("Frame",Tk)K.Size,K.AnchorPoint,K.Position,K.BackgroundColor3=UDim2.new(0,18,0,18),Vector2.new(0.5,0.5),UDim2.new(pI,0,0.5,0),Color3.fromRGB(255,255,255)Instance.new("UICorner",K).CornerRadius=UDim.new(1,0)
	local KS=Instance.new("UIStroke",K)KS.Color,KS.Thickness=CTh.A,2 table.insert(TE.Accs,KS)
	local lastFired=nil
	bindSliderInput(SF,Tk,function(pc)
		local vl=math.floor(mV+(mxV-mV)*pc)
		if vl==lastFired and curV==vl then return end
		lastFired=vl curV=vl
		if isInst(F)and F.Parent then TS:Create(F,TweenInfo.new(0.04,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(pc,0,1,0)}):Play()end
		if isInst(K)and K.Parent then TS:Create(K,TweenInfo.new(0.04,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(pc,0,0.5,0)}):Play()end
		if isInst(TL)and TL.Parent then TL.Text=n.." [ "..tostring(vl).." ]" end
		if ck then HC[ck]=vl safeSaveC()end
		if type(cb)=="function"then pcall(cb,vl)end
	end)
	if ck then TE.IC[ck]=function()if type(cb)=="function"then pcall(cb,curV)end end end
end

local function cTSli(mV,mxV,cV,p,cb)
	local SF=Instance.new("Frame",p)SF.Size,SF.BackgroundColor3=UDim2.new(1,0,0,65),Color3.fromRGB(42,42,45)
	Instance.new("UICorner",SF).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",SF).Color=Color3.fromRGB(60,60,65)
	local TL=Instance.new("TextLabel",SF)TL.Size,TL.Position,TL.TextColor3,TL.Font,TL.TextSize,TL.BackgroundTransparency,TL.TextXAlignment=UDim2.new(0.5,-12,0,20),UDim2.new(0,12,0,6),Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left
	local TiL=Instance.new("TextLabel",SF)TiL.Size,TiL.Position,TiL.TextColor3,TiL.Font,TiL.TextSize,TiL.BackgroundTransparency,TiL.TextXAlignment=UDim2.new(0.5,-12,0,20),UDim2.new(0.5,0,0,6),CTh.A,Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Right table.insert(TE.Txs,TiL)
	local RL=Instance.new("TextLabel",SF)RL.Size,RL.Position,RL.Text,RL.TextColor3,RL.Font,RL.TextSize,RL.BackgroundTransparency,RL.TextXAlignment=UDim2.new(1,-20,0,14),UDim2.new(0,12,0,24),"Arraste para ajustar",Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,1,Enum.TextXAlignment.Left
	local Tk=Instance.new("Frame",SF)Tk.Size,Tk.Position,Tk.BackgroundColor3=UDim2.new(1,-24,0,8),UDim2.new(0,12,0,46),Color3.fromRGB(25,25,28)Instance.new("UICorner",Tk).CornerRadius=UDim.new(1,0)
	local span=(mxV~=mV)and(mxV-mV)or 1
	local pI=math.clamp((cV-mV)/span,0,1)
	local F=Instance.new("Frame",Tk)F.Size,F.BackgroundColor3=UDim2.new(pI,0,1,0),CTh.A Instance.new("UICorner",F).CornerRadius=UDim.new(1,0)table.insert(TE.Accs,F)
	local K=Instance.new("Frame",Tk)K.Size,K.AnchorPoint,K.Position,K.BackgroundColor3=UDim2.new(0,18,0,18),Vector2.new(0.5,0.5),UDim2.new(pI,0,0.5,0),Color3.fromRGB(255,255,255)Instance.new("UICorner",K).CornerRadius=UDim.new(1,0)
	local KS=Instance.new("UIStroke",K)KS.Color,KS.Thickness=CTh.A,2 table.insert(TE.Accs,KS)
	local function fUI(v)local h,m=math.floor(v),math.floor((v-math.floor(v))*60)local pt="Noite 🌙"if h>=6 and h<13 then pt="Dia ☀️"elseif h>=13 and h<18 then pt="Tarde 🌤️"end TL.Text="Período: "..pt TiL.Text=string.format("%02d:%02d",h,m)end
	fUI(cV)
	local drag=false
	bindSliderInput(SF,Tk,function(pc)
		drag=true
		local vl=mV+(mxV-mV)*pc
		if isInst(F)and F.Parent then TS:Create(F,TweenInfo.new(0.04,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(pc,0,1,0)}):Play()end
		if isInst(K)and K.Parent then TS:Create(K,TweenInfo.new(0.04,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(pc,0,0.5,0)}):Play()end
		fUI(vl)
		if type(cb)=="function"then pcall(cb,vl)end
		task.defer(function()drag=false end)
	end)
	return function(nV,ig)if drag and ig then return end local pc=math.clamp((nV-mV)/span,0,1)F.Size=UDim2.new(pc,0,1,0)K.Position=UDim2.new(pc,0,0.5,0)fUI(nV)end
end

local function cEGui(tM)
	local r,h=tM:FindFirstChild("HumanoidRootPart"),tM:FindFirstChildOfClass("Humanoid")
	if not r or not h then return nil end
	local bg=Instance.new("BillboardGui")bg.Name,bg.Adornee,bg.Size,bg.StudsOffset,bg.AlwaysOnTop,bg.Parent="ESPGui",r,UDim2.new(0,400,0,45),Vector3.new(0,3.5,0),true,SG
	local el=Instance.new("TextLabel",bg)el.Size,el.BackgroundTransparency,el.RichText,el.TextStrokeTransparency,el.Font,el.TextSize,el.TextYAlignment=UDim2.new(1,0,1,0),1,true,0.5,Enum.Font.GothamBold,13,Enum.TextYAlignment.Center
	return{Gui=bg,Humanoid=h,Root=r,Label=el,Model=tM}
end
local function cETb(tb)for _,d in pairs(tb)do if d and d.Gui then safeDestroy(d.Gui)end end table.clear(tb)end

local espUpdateClock=0
local function uESP()
	discConn("esp")
	if not st.enOn and not st.epOn then return end
	cn.esp=RS.Heartbeat:Connect(function(dt)
		espUpdateClock+=dt
		if espUpdateClock<0.12 then return end
		espUpdateClock=0
		local _,_,lR=getCharParts()
		if not lR then return end
		if st.epOn then
			for _,p in ipairs(P:GetPlayers())do
				if p~=LP and p.Character then
					local d=tPly[p]
					if not d or d.Model~=p.Character then
						if d and d.Gui then safeDestroy(d.Gui)end
						tPly[p]=cEGui(p.Character)
					end
				end
			end
			for p,d in pairs(tPly)do
				if not p or not p.Parent or not p.Character or not d.Humanoid or d.Humanoid.Health<=0 or d.Model~=p.Character then
					if d.Gui then safeDestroy(d.Gui)end tPly[p]=nil
				else
					local dist=(lR.Position-d.Root.Position).Magnitude
					local vis=dist<=st.espMaxDistance
					if d.Gui.Enabled~=vis then d.Gui.Enabled=vis end
					if vis then
						d.Label.Text=string.format('<b><font color="%s">%s</font> | <font color="%s">HP: %s</font> | <font color="%s">%d studs</font></b>',ECol.PName,p.Name,ECol.PHP,math.floor(d.Humanoid.Health),ECol.PDist,math.floor(dist))
					end
				end
			end
		elseif next(tPly)then cETb(tPly)end

		if st.enOn then
			for m in pairs(CNPCs)do if m and m.Parent and not tNPC[m]then tNPC[m]=cEGui(m)end end
			for m,d in pairs(tNPC)do
				if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health<=0 or not CNPCs[m]then
					if d.Gui then safeDestroy(d.Gui)end tNPC[m]=nil
				else
					local dist=(lR.Position-d.Root.Position).Magnitude
					local vis=dist<=st.espMaxDistance
					if d.Gui.Enabled~=vis then d.Gui.Enabled=vis end
					if vis then
						d.Label.Text=string.format('<b><font color="%s">NAME: %s</font><br /><font color="%s">HP: %s</font><br /><font color="%s">Dist: %s</font></b>',ECol.NName,m.Name,ECol.NHP,math.floor(d.Humanoid.Health),ECol.NDist,math.floor(dist))
					end
				end
			end
		elseif next(tNPC)then cETb(tNPC)end
	end)
end

local function iHN(n)
	if not n or not n:FindFirstChild("Humanoid")or P:GetPlayerFromCharacter(n)or n.Humanoid.Health<=0 then return false end
	for _,c in ipairs(n:GetChildren())do if c:IsA("Tool")then return true end end
	local nm,h=string.lower(n.Name),{"zombie","enemy","boss","killer","monster","soldier","mutant","dummy","bot","hostile","demon","beast","guard","slayer","vampire","werewolf","criminal","thief","attacker","infect","scp","entity","nextbot"}
	for _,v in ipairs(h)do if string.find(nm,v)then return true end end
	return n.Humanoid.MaxHealth>105 and n.Humanoid.MaxHealth<math.huge
end

local function cDEsp(m)
	local r=m:FindFirstChild("HumanoidRootPart")if not r then return nil end
	local bg=Instance.new("BillboardGui")bg.Name,bg.Adornee,bg.Size,bg.StudsOffset,bg.AlwaysOnTop,bg.Parent="DangerESP",r,UDim2.new(0,40,0,40),Vector3.new(0,6,0),true,SG
	local ic=Instance.new("TextLabel",bg)ic.Size,ic.BackgroundTransparency,ic.Text,ic.TextSize=UDim2.new(1,0,1,0),1,"⚠️",16
	if bg.Parent then TS:Create(ic,TweenInfo.new(0.5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{TextSize=22}):Play()end
	return{Gui=bg,Model=m,Humanoid=m:FindFirstChild("Humanoid")}
end

local function uDEsp()
	discConn("dEsp")
	if not st.dEspOn then return end
	local acc=0
	cn.dEsp=RS.Heartbeat:Connect(function(dt)
		acc+=dt if acc<0.25 then return end acc=0
		for m in pairs(CNPCs)do if m and m.Parent and not tDNPC[m]and iHN(m)then tDNPC[m]=cDEsp(m)end end
		for m,d in pairs(tDNPC)do if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health<=0 or not CNPCs[m]then if d.Gui then safeDestroy(d.Gui)end tDNPC[m]=nil end end
	end)
end

local function rLig()
	L.FogStart,L.FogEnd,L.FogColor,L.Ambient,L.OutdoorAmbient,L.Brightness,L.GlobalShadows,L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale=OL.FS,OL.FE,OL.FC,OL.A,OL.OA,OL.B,OL.GS,OL.EDS,OL.ESS
	pcall(function()L.ShadowSoftness,L.Technology=OL.SS,OL.T end)
	if L:FindFirstChild("VortexAtmosphere")then safeDestroy(L.VortexAtmosphere)end
end

local function uLig()
	if st.fpsOn then
		discConn("sLp")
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
			local acc=0
			cn.sLp=RS.RenderStepped:Connect(function(dt)
				if st.pDead or st.fbOn then return end
				acc+=dt if acc<0.1 then return end acc=0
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
				L.Ambient,L.OutdoorAmbient,L.FogStart,L.FogEnd,L.FogColor=L.Ambient:Lerp(a,0.16),L.OutdoorAmbient:Lerp(oa,0.16),L.FogStart+(fs-L.FogStart)*0.16,L.FogEnd+(fe-L.FogEnd)*0.16,L.FogColor:Lerp(fc,0.16)
				local atm=L:FindFirstChild("VortexAtmosphere")if atm then atm.Density,atm.Color=atm.Density+(ad-atm.Density)*0.16,atm.Color:Lerp(ac,0.16)end
				local cb=L:FindFirstChild("VortexWallBlur")if cb then cb.Size=tB>cb.Size and tB or cb.Size+(tB-cb.Size)*0.25 end
			end)
		end
	else
		discConn("sLp") clrCE() rLig()
		if st.fgOn then L.FogStart,L.FogEnd,L.FogColor=100,2000,Color3.fromRGB(200,215,230)end
	end
end

local originalPartsData={}
local boostTask=nil
local function applyBoostState(state,force)
	if not force and st.fpsOn==state then return end
	st.fpsOn=state HC.FpsBoost=state safeSaveC()
	boostTask=cancelTask(boostTask)
	if state then
		if st.shOn then st.shOn=false HC.Shaders=false safeSaveC()end
		L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale,L.GlobalShadows=0,0,false
		clrCE() rLig()
		boostTask=task.spawn(function()
			local ok,list=pcall(function()return W:GetDescendants()end)
			if not ok or type(list)~="table"then return end
			for idx,obj in ipairs(list)do
				if not st.fpsOn then return end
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
				if idx%600==0 then task.wait()end
			end
		end)
	else
		uLig()
		boostTask=task.spawn(function()
			local count=0
			for obj,data in pairs(originalPartsData)do
				if obj and obj.Parent then
					if obj:IsA("BasePart")then pcall(function()obj.Material,obj.Reflectance=data.Material or Enum.Material.Plastic,data.Reflectance or 0 end)
					elseif obj:IsA("Decal")or obj:IsA("Texture")then pcall(function()obj.Transparency=data.Transparency or 0 end)
					elseif obj:IsA("ParticleEmitter")or obj:IsA("Trail")or obj:IsA("Beam")or obj:IsA("Fire")or obj:IsA("Smoke")or obj:IsA("Sparkles")then pcall(function()obj.Enabled=data.Enabled~=false end)end
				end
				count+=1
				if count%600==0 then task.wait()end
			end
			table.clear(originalPartsData)
		end)
	end
end

do
	cST("✨ GRÁFICOS",sM)
	cTog("✨ Shaders",sM,st.shOn,function(s)st.shOn=s uLig()end,"Shaders")
	cTog("🥔 Booster FPS",sM,st.fpsOn,function(s,setV)
		if s and st.shOn then
			safeNotify("Erro","Desative Shaders primeiro.","Error")
			st.fpsOn=false HC.FpsBoost=false safeSaveC()
			if setV then setV(false,true)end
			return
		end
		applyBoostState(s,true)
		safeNotify("FPS Booster",s and"Qualidade reduzida para máxima mobilidade e desempenho!"or"Booster FPS desativado. Qualidade restaurada.",s and"Success"or"Info")
	end,"FpsBoost")
	cTog("🌫️ Desfoque Parede",sM,st.wbOn,function(s)st.wbOn=s if not s then local b=L:FindFirstChild("VortexWallBlur")if b then b.Size=0 end end end,"WallBlur")
	cTog("🌫️ Neblina",sM,st.fgOn,function(s)st.fgOn=s uLig()end,"Fog")
	local lCR=CFrame.new()
	cTog("🌀 Motion Blur",sM,st.mbOn,function(s)
		st.mbOn=s discConn("mb")
		if s then
			local b=L:FindFirstChild("VortexMotionBlur")or Instance.new("BlurEffect",L)
			b.Name,b.Size="VortexMotionBlur",0
			local c=W.CurrentCamera if c then lCR=c.CFrame-c.CFrame.Position end
			cn.mb=RS.RenderStepped:Connect(function()
				local cam=W.CurrentCamera if not cam then return end
				local rot=cam.CFrame-cam.CFrame.Position
				local d=math.clamp(rot.LookVector:Dot(lCR.LookVector),-1,1)
				local tB=math.clamp(math.deg(math.acos(d))*1.5,0,30)
				b.Size,lCR=b.Size+(tB-b.Size)*0.2,rot
			end)
		else
			local b=L:FindFirstChild("VortexMotionBlur")if b then safeDestroy(b)end
		end
	end,"MotionBlur")
	cTog("☀️ Fullbright",sM,st.fbOn,function(s)
		st.fbOn=s HC.Fullbright=s safeSaveC() discConn("fb")
		if s then
			cn.fb=RS.RenderStepped:Connect(function()
				if not st.fbOn then return end
				L.Brightness,L.GlobalShadows,L.Ambient,L.OutdoorAmbient,L.ColorShift_Bottom,L.ColorShift_Top=2,false,Color3.new(1,1,1),Color3.new(1,1,1),Color3.new(1,1,1),Color3.new(1,1,1)
				pcall(function()L.FogEnd=100000 end)
			end)
			safeNotify("Fullbright","Iluminação máxima ativada para mapas escuros!","Success")
		else
			rLig() safeNotify("Fullbright","Fullbright desativado.","Info")
		end
	end,"Fullbright")
	cTog("🔦 Luz Player",sM,st.plOn,function(s)
		st.plOn=s discConn("pl")
		if s then
			local acc=0
			cn.pl=RS.Heartbeat:Connect(function(dt)
				acc+=dt if acc<0.35 then return end acc=0
				local _,_,h=getCharParts()
				if h and not h:FindFirstChild("VortexPlayerLight")then
					local l=Instance.new("PointLight",h)l.Name,l.Brightness,l.Range,l.Shadows,l.Color="VortexPlayerLight",3,60,false,Color3.new(1,1,1)
				end
			end)
		else
			local _,_,h=getCharParts()
			if h then local l=h:FindFirstChild("VortexPlayerLight")if l then safeDestroy(l)end end
		end
	end,"PlayerLight")

	cST("⏰ TEMPO",sM)
	local manualT=L.ClockTime
	local uTSUI=cTSli(0,24,L.ClockTime,sM,function(v)manualT=v L.ClockTime=v end)
	cTog("🔄 Auto Tempo",sM,st.atOn,function(s)
		st.atOn=s discConn("at") discConn("mt")
		if s then
			cn.at=RS.RenderStepped:Connect(function(dt)L.ClockTime=(L.ClockTime+(0.4*dt))%24 manualT=L.ClockTime if uTSUI then uTSUI(L.ClockTime,true)end end)
		else
			cn.mt=RS.RenderStepped:Connect(function()L.ClockTime=manualT end)
		end
	end,"AutoTime")
	if not st.atOn and not cn.mt then cn.mt=RS.RenderStepped:Connect(function()L.ClockTime=manualT end)end

	local rainLoop,rPrt,rEmt
	local function stpR()if rEmt then rEmt.Enabled=false end end
	local function stRt()
		local _,_,hrp=getCharParts() if not hrp then return end
		if not rPrt then
			rPrt=Instance.new("Part")rPrt.Name,rPrt.Anchored,rPrt.CanCollide,rPrt.Transparency,rPrt.Size,rPrt.Parent="VtxRain",true,false,1,Vector3.new(150,1,150),W
			rEmt=Instance.new("ParticleEmitter",rPrt)rEmt.Texture,rEmt.Rate,rEmt.Speed,rEmt.Lifetime,rEmt.EmissionDirection="rbxassetid://2273224484",600,NumberRange.new(60,80),NumberRange.new(1.5,2.5),Enum.NormalId.Bottom
			rEmt.Size,rEmt.Color,rEmt.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.3),NumberSequenceKeypoint.new(1,0.3)}),ColorSequence.new(Color3.fromRGB(150,170,200)),NumberSequence.new(0.5)
		end
		task.spawn(function()rEmt.Enabled=true local d=math.random(10,20)local sT=tick()while st.rrOn and(tick()-sT<d)do local _,_,curHrp=getCharParts() if not curHrp then break end rPrt.CFrame=curHrp.CFrame*CFrame.new(0,50,0)task.wait(0.1)end stpR()end)
	end
	cTog("🌧️ Chuva Aleatória (15% Chance)",sM,st.rrOn,function(s)
		st.rrOn=s rainLoop=cancelTask(rainLoop)
		if s then rainLoop=task.spawn(function()while st.rrOn do task.wait(5)if math.random(1,100)<=15 then stRt()task.wait(25)end end end)
		else stpR()end
	end,"RandomRain")

	cST("👁️ ESP",sE)
	cTog("👤 ESP Player",sE,st.epOn,function(s)st.epOn=s if not s then cETb(tPly)end uESP()end,"ESPPlayer")
	cTog("🤖 ESP NPC",sE,st.enOn,function(s)st.enOn=s if not s then cETb(tNPC)end uESP()end,"ESPNPC")
	cTog("⚠️ Alerta NPC Hostil",sE,st.dEspOn,function(s)st.dEspOn=s if not s then cETb(tDNPC)end uDEsp()end,"DangerESP")
	cSli("O QUÃO LONGE O ESP VAI","0 a 1000 studs",0,1000,st.espMaxDistance,sE,function(v)st.espMaxDistance=v HC.ESPMaxDistance=v safeSaveC()end,"ESPMaxDistance")

	cST("🎨 CORES",sE)
	local function cECBtn(n,c3,hc)
		local b=Instance.new("TextButton",sE)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize=UDim2.new(1,0,0,32),Color3.fromRGB(45,45,45),"🎨 "..n,c3,Enum.Font.GothamBold,12
		Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
		bindSmoothButton(b,function()ECol.PName,ECol.NName=hc,hc end)
	end
	cECBtn("Branco",Color3.fromRGB(255,255,255),"#FFFFFF")
	cECBtn("Amarelo",Color3.fromRGB(255,215,0),"#FFD700")
	cECBtn("Roxo",Color3.fromRGB(176,38,255),"#B026FF")
	cECBtn("Verde",Color3.fromRGB(50,205,50),"#32CD32")
	cECBtn("Rosa",Color3.fromRGB(255,20,147),"#FF1493")

	cST("👤 MODS",sP)
	cTog("🌀 TeleportTool",sP,st.ttOn,function(s)st.ttOn=s if s then gTT()else rTT()end end,"TeleportTool")
	cTog("⚡ Instant Interact",sP,st.iiOn,function(s)
		st.iiOn=s discConn("ii")
		if s then
			cn.ii=PPS.PromptShown:Connect(function(p)if p and p:IsA("ProximityPrompt")then p.HoldDuration=0 end end)
		end
	end,"InstantInteract")

	cTog("⚡ Mods Player",sP,st.pmOn,function(s)
		st.pmOn=s discConn("pm")
		if s then
			cn.pm=RS.Stepped:Connect(function()
				if W.CurrentCamera then W.CurrentCamera.FieldOfView=st.pFov end
				local _,h=getCharParts()
				if h then
					h.UseJumpPower=true
					if h.WalkSpeed~=st.pSpd then h.WalkSpeed=st.pSpd end
					if not moaiJumpLocked and h.JumpPower~=st.pJmp then h.JumpPower=st.pJmp end
				end
			end)
		else
			local _,h=getCharParts()
			if h then h.WalkSpeed=16 if not moaiJumpLocked then h.JumpPower=50 end end
			if W.CurrentCamera then W.CurrentCamera.FieldOfView=70 end
		end
	end,"PlayerMods")

	cTog("⚡ No Cooldown (Instantâneo)",sP,st.ncOn,function(s)
		st.ncOn=s discConn("nc")
		if s then
			local acc=0
			cn.nc=RS.Stepped:Connect(function(dt)
				acc+=dt if acc<0.25 then return end acc=0
				local function cleanTools(cont)
					if not cont then return end
					for _,t in ipairs(cont:GetChildren())do
						if t:IsA("Tool")then
							t.Enabled=true
							pcall(function()if t.Cooldown then t.Cooldown=0 end end)
						end
					end
				end
				cleanTools(LP and LP.Character)
				cleanTools(LP and LP:FindFirstChild("Backpack"))
			end)
		end
	end,"NoCooldown")

	cTog("🚀 Inf Jump",sP,st.ijOn,function(s)
		st.ijOn=s discConn("ij")
		if s then
			cn.ij=UIS.JumpRequest:Connect(function()
				local c,h,r=getCharParts()
				if c and h and h.Health>0 and not shouldApplyMoaiRadiusDefense(c,h,r)then h:ChangeState(Enum.HumanoidStateType.Jumping)end
			end)
		end
	end,"InfJump")

	cTog("👻 Noclip",sP,st.nclOn,function(s)
		st.nclOn=s HC.Noclip=s safeSaveC() discConn("ncl")
		if s then
			safeNotify("Aviso Noclip","Ativado! Cuidado: em alguns jogos o NOCLIP pode ser detectado como Exploração Indevida.","Error")
			cn.ncl=RS.Stepped:Connect(function()
				local c=LP and LP.Character if c then for _,part in ipairs(c:GetDescendants())do if part:IsA("BasePart")then part.CanCollide=false end end end
			end)
		else
			local c=LP and LP.Character if c then for _,part in ipairs(c:GetDescendants())do if part:IsA("BasePart")and part.Name~="HumanoidRootPart"then part.CanCollide=true end end end
			safeNotify("Noclip","Noclip desativado com segurança.","Info")
		end
	end,"Noclip")

	cTog("🌊 Tsunami de Zumbis",sP,st.zombieTsunamiOn,function(s)
		setZombieTsunamiState(s)
		safeNotify("Tsunami de Zumbis",s and"Teleportando na WALLDELANTERA2, clicando e pegando!"or"Desativado.",s and"Success"or"Info")
	end,"ZombieTsunami")

	do
		local effectQueue={}
		local effectQueuedSet=setmetatable({},{__mode="k"})
		local effectFlushBusy=false
		local PROTECTED_LIGHTING_NAMES={
			vortexcc=true,vortexdeathfade=true,vortexmotionblur=true,
			vortexwallblur=true,vortexprofileblur=true,vortexbloom=true,
		}

		local function isProtectedVortexGui(obj)
			if not obj then return false end
			if SG and (obj==SG or obj:IsDescendantOf(SG))then return true end
			if TP and TP:FindFirstChild("VortexGraphicsHub")and(obj==TP.VortexGraphicsHub or obj:IsDescendantOf(TP.VortexGraphicsHub))then
				return true
			end
			return false
		end

		local function isEffectKeyword(name)
			local n=string.lower(tostring(name or ""))
			return string.find(n,"flashbang",1,true)or string.find(n,"moai",1,true)or string.find(n,"moyai",1,true)
				or string.find(n,"flash",1,true)or string.find(n,"blind",1,true)or string.find(n,"jumpscare",1,true)
				or string.find(n,"overlay",1,true)or string.find(n,"musica",1,true)
		end

		local function isFullscreenPngOverlay(obj)
			if not obj or not obj:IsA("GuiObject")then return false end
			local cam=W.CurrentCamera
			local vp=cam and cam.ViewportSize or Vector2.new(1920,1080)
			local sz=obj.AbsoluteSize
			local coversScreen=(sz.X>=vp.X*0.72 and sz.Y>=vp.Y*0.72)
			if not coversScreen then return false end
			if obj:IsA("ImageLabel")or obj:IsA("ImageButton")then
				local hasImg=type(obj.Image)=="string"and #obj.Image>0
				return hasImg and (obj.ZIndex>=5 or obj.ImageTransparency<0.95)
			end
			if obj:IsA("Frame")and obj.BackgroundTransparency<0.35 and obj.ZIndex>=10 then
				return true
			end
			return false
		end

		local function neutralizeGuiEffect(obj)
			if not obj or not obj.Parent or isProtectedVortexGui(obj)then return end
			local byName=isEffectKeyword(obj.Name)
			local byOverlay=isFullscreenPngOverlay(obj)
			if not byName and not byOverlay then return end

			if obj:IsA("ScreenGui")then
				pcall(function()obj.Enabled=false obj.ResetOnSpawn=false end)
				if byName then safeDestroy(obj)end
			elseif obj:IsA("GuiObject")then
				pcall(function()
					obj.Visible=false
					if obj:IsA("ImageLabel")or obj:IsA("ImageButton")then obj.ImageTransparency=1 obj.Image="" end
				end)
				if byOverlay or string.find(string.lower(tostring(obj.Name or "")),"jumpscare",1,true)or string.find(string.lower(tostring(obj.Name or "")),"moai",1,true)or string.find(string.lower(tostring(obj.Name or "")),"moyai",1,true)then
					safeDestroy(obj)
				end
			elseif obj:IsA("LocalScript")or obj:IsA("Script")then
				if byName then pcall(function()obj.Disabled=true end)end
			end
		end

		local function neutralizeLightingEffect(eff)
			if not eff or not eff.Parent then return end
			if not(eff:IsA("ColorCorrectionEffect")or eff:IsA("BlurEffect")or eff:IsA("BloomEffect"))then return end
			local n=string.lower(tostring(eff.Name or ""))
			if PROTECTED_LIGHTING_NAMES[n]then return end
			local isFlashOrMoai=string.find(n,"flash",1,true)or string.find(n,"moai",1,true)or string.find(n,"moyai",1,true)or string.find(n,"bang",1,true)or string.find(n,"blind",1,true)
			local isExtremeBlind=(eff:IsA("ColorCorrectionEffect")and(eff.Brightness>=0.75 or eff.Contrast>=2))
			local isHeavyBlur=(eff:IsA("BlurEffect")and eff.Size>=22)
			if isFlashOrMoai or isExtremeBlind or isHeavyBlur then safeDestroy(eff)end
		end

		local function enqueueEffectTarget(obj)
			if not st.antiEffectOn or not obj or effectQueuedSet[obj]then return end
			effectQueuedSet[obj]=true table.insert(effectQueue,obj)
		end

		local function flushEffectQueue(maxItems)
			if effectFlushBusy or not st.antiEffectOn then return end
			effectFlushBusy=true
			local limit,processed=maxItems or 40,0
			while processed<limit and #effectQueue>0 do
				local obj=table.remove(effectQueue,1)
				if obj then effectQueuedSet[obj]=nil end
				processed+=1
				if obj and obj.Parent then
					if obj:IsDescendantOf(L)then neutralizeLightingEffect(obj)else neutralizeGuiEffect(obj)end
				end
			end
			effectFlushBusy=false
		end

		local function bindEffectListeners()
			discConn("aeGuiAdded") discConn("aeLightAdded") discConn("aeCharGuiAdded")
			local pGui=LP and LP:FindFirstChildOfClass("PlayerGui")
			if pGui then
				for _,d in ipairs(pGui:GetDescendants())do
					if isEffectKeyword(d.Name)or isFullscreenPngOverlay(d)then enqueueEffectTarget(d)end
				end
				cn.aeGuiAdded=pGui.DescendantAdded:Connect(function(obj)
					if not st.antiEffectOn or isProtectedVortexGui(obj)then return end
					neutralizeGuiEffect(obj)
					if obj:IsA("GuiObject")then
						task.defer(function()if st.antiEffectOn and obj and obj.Parent then neutralizeGuiEffect(obj)end end)
					end
				end)
			end
			for _,eff in ipairs(L:GetChildren())do neutralizeLightingEffect(eff)end
			cn.aeLightAdded=L.ChildAdded:Connect(function(eff)if st.antiEffectOn then neutralizeLightingEffect(eff)end end)
		end

		cTog("🛡️ Anti-Effect",sP,st.antiEffectOn,function(s)
			st.antiEffectOn=s HC.AntiEffect=s safeSaveC()
			discConn("ae") discConn("aeGuiAdded") discConn("aeLightAdded")
			table.clear(effectQueue)
			if s then
				bindEffectListeners() flushEffectQueue(80)
				local acc=0
				cn.ae=RS.RenderStepped:Connect(function(dt)
					if not st.antiEffectOn then return end
					flushEffectQueue(30)
					acc+=dt if acc<0.45 then return end acc=0
					local pGui=LP and LP:FindFirstChildOfClass("PlayerGui")
					if pGui then
						for _,child in ipairs(pGui:GetChildren())do
							if not isProtectedVortexGui(child)then
								if isEffectKeyword(child.Name)then neutralizeGuiEffect(child)
								elseif child:IsA("ScreenGui")and child.Enabled then
									for _,d in ipairs(child:GetDescendants())do
										if isEffectKeyword(d.Name)or isFullscreenPngOverlay(d)then enqueueEffectTarget(d)end
									end
								end
							end
						end
					end
					for _,eff in ipairs(L:GetChildren())do neutralizeLightingEffect(eff)end
				end)
				safeNotify("Anti-Effect","Anti-Effect PRO ativo (destruição instantânea sem lag)!","Success")
			else
				safeNotify("Anti-Effect","Anti-Effect desativado.","Info")
			end
		end,"AntiEffect")
	end

	cTog("🌀 Anti-Kirby",sP,st.antiKirbyOn,function(s)
		st.antiKirbyOn=s HC.AntiKirby=s safeSaveC()
		if s then
			refreshKirbySources()
			local char,_,hrp=getCharParts()
			if char and hrp then stripPullMoversFromChar(char,hrp)end
			safeNotify("Anti-Kirby","Proteção contra puxão do Kirby ativada!","Success")
		else
			safeNotify("Anti-Kirby","Anti-Kirby desativado.","Info")
		end
	end,"AntiKirby")

	cTog("🗿 Anti-Moai / Estátua (Anti-Launch & No-Jump)",sP,st.antiStatueOn,function(s)
		st.antiStatueOn=s HC.AntiStatue=s safeSaveC()
		local c,h,r=getCharParts()
		if s then
			lastMoaiVerifyClock=0 resetMoaiCycleFlags()
			local exists,count=verifyMoaiInWorkspace(true)
			setupAntiStatueDefense(c) startMoaiMaintenanceLoop()
			if exists and count>0 then
				moaiWorldNotified=true moaiCycleNotified=true
				if c and h and r and shouldApplyMoaiRadiusDefense(c,h,r)then
					forceAntiSit(c,h,h.SeatPart) applyMoaiJumpLock(h) preventMoaiLaunch(c,h,r) cleanMoaiVisuals()
					safeNotify("Anti-Moai","Moai no chão perto de você ("..tostring(count)..")!","Success")
				else
					releaseMoaiJumpLock(h)
					safeNotify("Anti-Moai","Moai no chão ("..tostring(count).."). Aguardando raio.","Info")
				end
			else
				releaseMoaiJumpLock(h)
				safeNotify("Anti-Moai","Ativado e em espera: nenhum Moai no chão agora.","Info")
			end
		else
			resetMoaiCycleFlags() releaseMoaiJumpLock(h)
			safeNotify("Anti-Moai","Desativado e pulo restaurado.","Info")
		end
	end,"AntiStatue")

	cSli("🗿 Distância Peso Moai","0 a 35 studs",0,35,st.moaiHeavyRadius,sP,function(v)
		st.moaiHeavyRadius=v HC.MoaiHeavyRadius=v safeSaveC()
		local c,h,r=getCharParts()
		if st.antiStatueOn and c and h and r then
			if shouldApplyMoaiRadiusDefense(c,h,r)then forceAntiSit(c,h,h.SeatPart) applyMoaiJumpLock(h) preventMoaiLaunch(c,h,r)
			elseif moaiJumpLocked then releaseMoaiJumpLock(h)end
		end
	end,"MoaiHeavyRadius")
	cSli("🏃 WalkSpeed","16 a 50",16,200,st.pSpd,sP,function(v)st.pSpd=v if st.pmOn then local _,h=getCharParts() if h then h.WalkSpeed=v end end end,"WalkSpeed")
	cSli("🦘 JumpPower","50 a 100",50,300,st.pJmp,sP,function(v)st.pJmp=v if st.pmOn and not moaiJumpLocked then local _,h=getCharParts() if h then h.JumpPower=v end end end,"JumpPower")
	cSli("🔭 FOV","70 a 90",70,120,st.pFov,sP,function(v)st.pFov=v end,"FOV")
end

do
	cST("🛡️ PROTEÇÃO",sPr)
	cTog("🛡️ Anti-Fling",sPr,st.afOn,function(s)
		st.afOn=s discConn("af")
		if s then
			cn.af=RS.Stepped:Connect(function()
				if not st.afOn then return end
				local c=LP and LP.Character if not c then return end
				for _,p in ipairs(c:GetChildren())do if p:IsA("BasePart")then if p.Velocity.Magnitude>1000 then p.Velocity=Vector3.new(0,0,0)end if p.RotVelocity.Magnitude>1000 then p.RotVelocity=Vector3.new(0,0,0)end end end
				for _,op in ipairs(P:GetPlayers())do
					if op~=LP and op.Character and not isLoopFriendRestricted(op)then
						for _,oprt in ipairs(op.Character:GetChildren())do
							if oprt:IsA("BasePart")then
								oprt.CanCollide=false
								if oprt.Velocity.Magnitude>100 then oprt.Velocity=Vector3.new(0,0,0)end
								if oprt.RotVelocity.Magnitude>100 then oprt.RotVelocity=Vector3.new(0,0,0)end
							end
						end
					end
				end
			end)
		end
	end,"AntiFling")

	cTog("🛡️ Proteção Física Do Menu",sPr,st.mpOn,function(s)
		st.mpOn=s HC.MenuProtection=s safeSaveC() discConn("mp")
		if s then
			safeNotify("Proteção","Menu protegido contra remoção da tela (Auto-Save ativo).","Success")
			local acc=0
			cn.mp=RS.RenderStepped:Connect(function(dt)
				if not st.mpOn or not isInst(MF)or not MF.Parent then return end
				acc+=dt if acc<0.2 then return end acc=0
				local cam=W.CurrentCamera if not cam then return end
				local vSize,pos,size=cam.ViewportSize,MF.AbsolutePosition,MF.AbsoluteSize
				if pos.X+size.X<50 or pos.X>vSize.X-50 or pos.Y+size.Y<50 or pos.Y>vSize.Y-50 then
					MF.Position=UDim2.new(0.5,-240,0.5,-265)
				end
			end)
		else
			safeNotify("Proteção","Proteção Física do Menu desativada.","Info")
		end
	end,"MenuProtection")

	local antiLagState,boostTriggerTime="IDLE",0
	cTog("⚡ Anti-Lag / FPS Booster",sPr,st.antiLagOn,function(s)
		st.antiLagOn=s HC.AntiLag=s safeSaveC() antiLagState="IDLE" discConn("al")
		if s then
			safeNotify("Proteção","Auto-Anti-Lag ativado (Auto-Save ativo)!","Success")
			local acc=0
			cn.al=RS.RenderStepped:Connect(function(dt)
				if not st.antiLagOn then return end
				acc+=dt if acc<0.35 then return end
				local fps,now=(dt>0 and(1/dt)or 60),tick() acc=0
				if antiLagState=="IDLE"and fps>=7 and fps<=10 then antiLagState="BOOSTED" boostTriggerTime=now applyBoostState(true,true)
				elseif antiLagState=="BOOSTED"and fps>12 and(now-boostTriggerTime>=5)then antiLagState="IDLE" applyBoostState(false,true)end
			end)
		else
			applyBoostState(false,true)
		end
	end,"AntiLag")

	local lSCf=nil
	cTog("🌌 Anti-Void",sPr,st.avOn,function(s)
		st.avOn=s discConn("av")
		if s then
			local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
			local acc=0
			cn.av=RS.Heartbeat:Connect(function(dt)
				if not st.avOn then return end
				acc+=dt if acc<0.08 then return end acc=0
				local c,hu,h=getCharParts() if not h or not hu or hu.Health<=0 then return end
				rp.FilterDescendantsInstances={c}
				if hu.FloorMaterial~=Enum.Material.Air and h.Position.Y>-5 then lSCf=h.CFrame end
				local groundCheck=W:Raycast(h.Position+Vector3.new(0,5,0),Vector3.new(0,-200,0),rp)
				if h.Position.Y<-10 or(not groundCheck and h.Position.Y<5)then
					h.AssemblyLinearVelocity,h.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
					local sCF=(lSCf and lSCf.Position.Y>0)and(lSCf+Vector3.new(0,3,0))or nil
					if not sCF then local sl=W:FindFirstChildWhichIsA("SpawnLocation",true)if sl then sCF=sl.CFrame+Vector3.new(0,5,0)end end
					if not sCF then local cr=W:Raycast(Vector3.new(h.Position.X,500,h.Position.Z),Vector3.new(0,-1000,0),rp)if cr and cr.Position then sCF=CFrame.new(cr.Position+Vector3.new(0,5,0))end end
					h.CFrame=sCF or CFrame.new(0,50,0)
					safeNotify("🛡️","Salvo do Void!","Success")
				end
			end)
		end
	end,"AntiVoid")

	cTog("🚫 Anti-AFK",sPr,st.aaOn,function(s)
		st.aaOn=s discConn("aa")
		if s then cn.aa=LP.Idled:Connect(function()pcall(function()VU:CaptureController()VU:ClickButton2(Vector2.new())end)end)end
	end,"AntiAfk")

	cTog("🔄 Auto-Rejoin (Anti-Disconnect)",sPr,st.arOn,function(s)
		st.arOn=s discConn("ar")
		if s then cn.ar=game:GetService("GuiService").ErrorMessageChanged:Connect(function()task.wait(1.5)pcall(function()game:GetService("TeleportService"):Teleport(game.PlaceId,LP)end)end)end
	end,"AutoRejoin")

	local function cTBtn(n,mc,tc,ac,tk)
		local b=Instance.new("TextButton",sTh)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize=UDim2.new(1,0,0,40),Color3.fromRGB(45,45,45),"🎨 "..n,ac,Enum.Font.GothamBold,14
		Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
		bindSmoothButton(b,function()appT(mc,tc,ac,tk)end)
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

do
	local orderIdx=1
	local function nextOrder()local o=orderIdx orderIdx=orderIdx+1 return o end

	do
		local potionCooldowns=setmetatable({},{__mode="k"})
		local trackedPotions3=setmetatable({},{__mode="k"})
		local isGrabPipelineBusy=false

		local function isFiniteNumber(n)return type(n)=="number"and n==n and math.abs(n)~=math.huge end
		local function isFiniteVector3(v)return typeof(v)=="Vector3"and isFiniteNumber(v.X)and isFiniteNumber(v.Y)and isFiniteNumber(v.Z)end
		local function isHealthPotion3Name(name)return type(name)=="string"and string.lower(name)=="healthpotion3"end

		local function isPlayerOrCharacterDescendant(obj)
			if not obj then return false end
			if LP.Character and(obj==LP.Character or obj:IsDescendantOf(LP.Character))then return true end
			local bp=LP:FindFirstChild("Backpack")
			if bp and(obj==bp or obj:IsDescendantOf(bp))then return true end
			return false
		end

		local function findAncestorHealthPotion3(obj)
			local cur,matched=obj,nil
			while cur and cur~=W and cur~=game do
				if isHealthPotion3Name(cur.Name)and not isPlayerOrCharacterDescendant(cur)then matched=cur end
				cur=cur.Parent
			end
			return matched
		end

		local function getExactHealthPotion3Root(obj)
			if not obj or not obj.Parent or isPlayerOrCharacterDescendant(obj)or not obj:IsDescendantOf(W)then return nil end
			return findAncestorHealthPotion3(obj)
		end

		local function isStrictHealthPotion3(obj)
			return obj and obj.Parent and not isPlayerOrCharacterDescendant(obj)and obj:IsDescendantOf(W)and isHealthPotion3Name(obj.Name)
		end

		local function resolvePotion3Part(potionObj)
			if not potionObj or not potionObj.Parent or not potionObj:IsDescendantOf(W)then return nil end
			if potionObj:IsA("BasePart")then return isFiniteVector3(potionObj.Position)and potionObj or nil end
			if potionObj:IsA("Tool")then
				local glass=potionObj:FindFirstChild("Glass")
				if glass and glass:IsA("BasePart")and isFiniteVector3(glass.Position)then return glass end
				local h=potionObj:FindFirstChild("Handle")
				if h and h:IsA("BasePart")and isFiniteVector3(h.Position)then return h end
			end
			if potionObj:IsA("Model")and potionObj.PrimaryPart and potionObj.PrimaryPart:IsA("BasePart")and isFiniteVector3(potionObj.PrimaryPart.Position)then
				return potionObj.PrimaryPart
			end
			for _,d in ipairs(potionObj:GetDescendants())do if d:IsA("BasePart")and isFiniteVector3(d.Position)then return d end end
			return nil
		end

		local function verifyPotion3InWorkspace(potionObj,waitForSpawn)
			local root=getExactHealthPotion3Root(potionObj)
			if not isStrictHealthPotion3(root)then return nil,nil end
			if waitForSpawn then
				for _=1,4 do
					if not root or not root.Parent or not root:IsDescendantOf(W)or isPlayerOrCharacterDescendant(root)then return nil,nil end
					local p=resolvePotion3Part(root)
					if p then return root,p end
					task.wait(0.05)
				end
			end
			local part=resolvePotion3Part(root)
			if not part then return nil,nil end
			return root,part
		end

		local function computePotion3TargetCFrame(potionObj,part)
			local centerPos,rotCF=nil,CFrame.identity
			if potionObj and potionObj:IsA("Model")then
				local okBox,boxCF,boxSize=pcall(function()return potionObj:GetBoundingBox()end)
				if okBox and typeof(boxCF)=="CFrame"and isFiniteVector3(boxCF.Position)and typeof(boxSize)=="Vector3"then
					centerPos=boxCF.Position rotCF=boxCF-boxCF.Position
				end
			end
			if not centerPos and part and part.Parent and isFiniteVector3(part.Position)then
				centerPos=part.Position rotCF=part.CFrame-part.CFrame.Position
			end
			if not centerPos then return nil end
			return CFrame.new(centerPos)*rotCF
		end

		local function triggerInvisiblePotion3Detector(potionObj,part)
			if not st.autoCollectPotionOn or not isStrictHealthPotion3(potionObj)then return end
			for _,container in ipairs({potionObj,part})do
				if container and container.Parent then
					for _,d in ipairs(container:GetDescendants())do
						if d:IsA("ClickDetector")and typeof(fireclickdetector)=="function"then
							pcall(function()fireclickdetector(d,0)end) pcall(function()fireclickdetector(d)end)
						elseif d:IsA("ProximityPrompt")then
							pcall(function()d.HoldDuration=0 end)
							if typeof(fireproximityprompt)=="function"then pcall(function()fireproximityprompt(d)end)end
						end
					end
				end
			end
		end

		local function registerPotion3Candidate(obj)
			local root=getExactHealthPotion3Root(obj)
			if isStrictHealthPotion3(root)then trackedPotions3[root]=true end
		end

		local function rebuildPotion3CacheOnce()
			table.clear(trackedPotions3)
			for _,d in ipairs(W:GetDescendants())do if isHealthPotion3Name(d.Name)then registerPotion3Candidate(d)end end
		end

		local function executeClickThenGrabPipeline(potionObj,waitForSpawn)
			if not st.autoCollectPotionOn or isGrabPipelineBusy then return end
			local exactRoot,part=verifyPotion3InWorkspace(potionObj,waitForSpawn)
			if not exactRoot or not part then if potionObj then trackedPotions3[potionObj]=nil end return end
			local now=os.clock()
			if now-(potionCooldowns[exactRoot]or 0)<1.2 then return end
			local _,hum,hrp=getCharParts()
			if not hrp or not hum or hum.Health<=0 then return end
			local targetCF=computePotion3TargetCFrame(exactRoot,part)
			if not targetCF then return end
			isGrabPipelineBusy=true potionCooldowns[exactRoot]=now
			task.spawn(function()
				pcall(function()
					local returnCF=hrp.CFrame
					hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
					hrp.CFrame=targetCF
					task.wait(0.03)
					triggerInvisiblePotion3Detector(exactRoot,part)
					if typeof(firetouchinterest)=="function"then
						pcall(function()firetouchinterest(hrp,part,0)task.wait(0.02)firetouchinterest(hrp,part,1)end)
					end
					task.wait(0.03)
					if hrp and hrp.Parent and hum.Health>0 and returnCF then
						hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
						hrp.CFrame=returnCF
					end
				end)
				isGrabPipelineBusy=false
			end)
		end

		local function scanClickThenGrabCycle()
			if not st.autoCollectPotionOn or isGrabPipelineBusy then return end
			local _,_,hrp=getCharParts() if not hrp then return end
			local now,bestRoot,bestDist=os.clock(),nil,math.huge
			for root,_ in pairs(trackedPotions3)do
				local verifiedRoot,part=verifyPotion3InWorkspace(root,false)
				if not verifiedRoot or not part then trackedPotions3[root]=nil
				elseif(now-(potionCooldowns[verifiedRoot]or 0))>=1.2 then
					local dist=(part.Position-hrp.Position).Magnitude
					if dist<bestDist then bestDist=dist bestRoot=verifiedRoot end
				end
			end
			if bestRoot then executeClickThenGrabPipeline(bestRoot,false)end
		end

		cST("🛡️ DEFENSE & COMBAT",sDC,nextOrder())
		local warnPotionLbl=Instance.new("TextLabel",sDC)
		warnPotionLbl.Size,warnPotionLbl.BackgroundTransparency,warnPotionLbl.Text,warnPotionLbl.TextColor3,warnPotionLbl.Font,warnPotionLbl.TextSize,warnPotionLbl.TextWrapped,warnPotionLbl.TextXAlignment,warnPotionLbl.LayoutOrder=UDim2.new(1,0,0,24),1,"É Preciso Ter O Item, Poção De vida para Continuar",Color3.fromRGB(255,200,50),Enum.Font.GothamBold,11,true,Enum.TextXAlignment.Left,nextOrder()
		table.insert(TE.Txs,warnPotionLbl)

		cTog("🧪 Auto-Usar Poção de Vida",sDC,st.autoHealOn,function(s)
			st.autoHealOn=s HC.AutoHeal=s safeSaveC() discConn("heal")
			if s then
				local acc=0
				cn.heal=RS.Heartbeat:Connect(function(dt)
					if not st.autoHealOn then return end
					acc+=dt if acc<0.15 then return end acc=0
					local _,hum=getCharParts()
					if hum and hum.Health>0 then
						local maxH=hum.MaxHealth>0 and hum.MaxHealth or 100
						if(hum.Health/maxH)*100<=st.healthThresholdPct then autoUseHealthPotion()end
					end
				end)
				safeNotify("Defense & Combat","Auto-Cura ativada com sucesso!","Success")
			else
				safeNotify("Defense & Combat","Auto-Cura desativada.","Info")
			end
		end,"AutoHeal",nextOrder())

		cSli("Em Que Momento Usar O Item","60 (%)",0,100,st.healthThresholdPct,sDC,function(v)st.healthThresholdPct=v HC.HealthThreshold=v safeSaveC()end,"HealthThreshold")

		cTog("🎒 Auto-Grab Poção De Vida",sDC,st.autoCollectPotionOn,function(s)
			st.autoCollectPotionOn=s HC.AutoCollectPotion=s safeSaveC()
			discConn("grabAdded") discConn("grabRemoved") discConn("grabPoll")
			if s then
				rebuildPotion3CacheOnce() scanClickThenGrabCycle()
				cn.grabAdded=W.DescendantAdded:Connect(function(obj)
					if not st.autoCollectPotionOn or not isHealthPotion3Name(obj.Name)then return end
					local root=getExactHealthPotion3Root(obj)
					if isStrictHealthPotion3(root)then
						trackedPotions3[root]=true
						task.defer(function()if st.autoCollectPotionOn then executeClickThenGrabPipeline(root,true)end end)
					end
				end)
				cn.grabRemoved=W.DescendantRemoving:Connect(function(obj)if trackedPotions3[obj]then trackedPotions3[obj]=nil end end)
				local acc=0
				cn.grabPoll=RS.Heartbeat:Connect(function(dt)acc+=dt if acc>=0.6 then acc=0 scanClickThenGrabCycle()end end)
				safeNotify("Auto-Grab","Auto-Grab verificado na HealthPotion3 ativado!","Success")
			else
				table.clear(trackedPotions3)
				safeNotify("Auto-Grab","Auto-Grab desativado.","Info")
			end
		end,"AutoCollectPotion",nextOrder())
	end

	do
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
			bindSmoothButton(btn,function()
				if st.selectedAimPart==partName then return end
				st.selectedAimPart=partName HC.AimPart=partName safeSaveC()
				for pName,data in pairs(partButtons)do
					if data and isInst(data.Btn)and isInst(data.Stroke)and data.Btn.Parent then
						data.Btn.BackgroundColor3=(pName==st.selectedAimPart and CTh.A or Color3.fromRGB(45,45,45))
						data.Stroke.Color=(pName==st.selectedAimPart and Color3.fromRGB(255,255,255)or Color3.fromRGB(60,60,65))
					end
				end
				safeNotify("Aimbot","Foco alterado para: "..partName,"Info")
			end)
			partButtons[partName]={Btn=btn,Stroke=stroke}
		end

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
			local center=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
			for _,p in ipairs(P:GetPlayers())do
				if p~=LP and p.Character then
					local hum=p.Character:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health>0 then
						local part=getTargetPartObject(p.Character,st.selectedAimPart)
						if part then
							local pos,onScreen=cam:WorldToViewportPoint(part.Position)
							if onScreen then
								local dist=(Vector2.new(pos.X,pos.Y)-center).Magnitude
								if dist<shortestDist then shortestDist,closestPart=dist,part end
							end
						end
					end
				end
			end
			return closestPart
		end

		local function setAimbotLoop(active)
			discConn("aimbot")
			if active then
				cn.aimbot=RS.RenderStepped:Connect(function()
					if not st.aimbotOn then return end
					local target,cam=getBestTarget(),W.CurrentCamera
					if target and cam then cam.CFrame=CFrame.new(cam.CFrame.Position,target.Position)end
				end)
			end
		end

		local function setSilentAimLoop(active)
			discConn("silentAim")
			st.silentAimTarget,st.silentAimPart=nil,nil
			if active then
				local acc=0
				cn.silentAim=RS.RenderStepped:Connect(function(dt)
					if not st.silentAimOn then return end
					acc+=dt if acc<0.06 then return end acc=0
					local bestPart=getBestTarget()
					st.silentAimPart=bestPart st.silentAimTarget=bestPart and bestPart.Parent or nil
				end)
			end
		end

		local env=type(getgenv)=="function"and getgenv()or _G
		env.getVortexSilentAimTarget=function()
			if not st.silentAimOn then return nil,nil end
			return st.silentAimPart,st.silentAimTarget
		end

		cTog("🎯 Aimbot",sDC,st.aimbotOn,function(s)
			st.aimbotOn=s HC.Aimbot=s safeSaveC() setAimbotLoop(s)
			safeNotify("Aimbot",s and("Aimbot ativado focando em: "..st.selectedAimPart)or"Aimbot desativado.",s and"Success"or"Info")
		end,"Aimbot",nextOrder())

		cTog("🎯 Silent Aim",sDC,st.silentAimOn,function(s)
			st.silentAimOn=s HC.SilentAim=s safeSaveC() setSilentAimLoop(s)
			safeNotify("Silent Aim",s and("Silent Aim ativado focando em: "..st.selectedAimPart)or"Silent Aim desativado.",s and"Success"or"Info")
		end,"SilentAim",nextOrder())
	end
end

do
	cST("🧩 MISC",sMisc)
	local miscInfo=Instance.new("TextLabel",sMisc)
	miscInfo.Size,miscInfo.BackgroundTransparency,miscInfo.Text,miscInfo.TextColor3,miscInfo.Font,miscInfo.TextSize,miscInfo.TextWrapped,miscInfo.TextXAlignment=UDim2.new(1,0,0,36),1,"Tsunami de Zumbis movido para a aba Player.",Color3.fromRGB(180,180,190),Enum.Font.Gotham,12,true,Enum.TextXAlignment.Left
	table.insert(TE.Txs,miscInfo)
end

do
	cST("👥 VIEWER & LOOP PLAYERS",sV)
	local sPly,disconnectedTarget,uPL

	cTog("🛡️ Whitelist de Amigos",sV,st.wlOn,function(s)
		st.wlOn=s HC.Whitelist=s safeSaveC()
		if uPL then uPL()end
		safeNotify("Whitelist","Restrição de amigos aplicada apenas em Viewer & Loop Players.","Info")
	end,"Whitelist")

	discConn("plrRemoving")
	cn.plrRemoving=P.PlayerRemoving:Connect(function(p)
		if sPly==p then disconnectedTarget={Name=p.Name,DisplayName=p.DisplayName,UserId=p.UserId}end
		if st.aLH then st.aLH(p,"EXIT")end
		if uPL then uPL()end
	end)
	discConn("plrAdded")
	cn.plrAdded=P.PlayerAdded:Connect(function(p)
		if disconnectedTarget and p.Name==disconnectedTarget.Name then disconnectedTarget=nil end
		if st.aLH then st.aLH(p,"JOIN")end
		if uPL then uPL()end
	end)

	local TgtF=Instance.new("Frame",sV)TgtF.Size,TgtF.BackgroundColor3=UDim2.new(1,0,0,50),Color3.fromRGB(35,35,40)
	Instance.new("UICorner",TgtF).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",TgtF).Color=Color3.fromRGB(60,60,65)
	local TarName=Instance.new("TextLabel",TgtF)TarName.Size,TarName.Position,TarName.BackgroundTransparency,TarName.Text,TarName.TextColor3,TarName.Font,TarName.TextSize,TarName.TextXAlignment=UDim2.new(0.4,0,1,0),UDim2.new(0,15,0,0),1,"Select Player",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,14,Enum.TextXAlignment.Left table.insert(TE.Txs,TarName)
	local SelectSearchIcon=Instance.new("ImageLabel",TgtF)SelectSearchIcon.Size,SelectSearchIcon.Position,SelectSearchIcon.BackgroundTransparency,SelectSearchIcon.Image=UDim2.new(0,18,0,18),UDim2.new(1,-115,0.5,-9),1,"rbxassetid://6031094667"SelectSearchIcon.ImageColor3=Color3.fromRGB(255,255,255)
	local SelText=Instance.new("TextLabel",TgtF)SelText.Size,SelText.Position,SelText.BackgroundTransparency,SelText.Text,SelText.TextColor3,SelText.Font,SelText.TextSize,SelText.TextXAlignment=UDim2.new(0,60,0,18),UDim2.new(1,-95,0.5,-9),1,"Selected",Color3.fromRGB(180,180,180),Enum.Font.Gotham,13,Enum.TextXAlignment.Left SelText.TextTruncate=UDim.TextTruncate.AtEnd table.insert(TE.Txs,SelText)
	local Arrow=Instance.new("TextLabel",TgtF)Arrow.Size,Arrow.Position,Arrow.BackgroundTransparency,Arrow.Text,Arrow.TextColor3,Arrow.Font,Arrow.TextSize=UDim2.new(0,18,0,18),UDim2.new(1,-25,0.5,-9),1,"▼",Color3.fromRGB(150,150,150),Enum.Font.GothamBold,12
	local TgtBtn=Instance.new("TextButton",TgtF)TgtBtn.Size,TgtBtn.BackgroundTransparency,TgtBtn.Text=UDim2.new(1,0,1,0),1,""

	local PLContainer=Instance.new("Frame",sV)PLContainer.Size,PLContainer.BackgroundTransparency,PLContainer.Visible=UDim2.new(1,0,0,225),1,false
	local SBF=Instance.new("Frame",PLContainer)SBF.Size,SBF.BackgroundColor3=UDim2.new(1,0,0,35),Color3.fromRGB(30,30,35)Instance.new("UICorner",SBF).CornerRadius=UDim.new(0,6)
	local SIc=Instance.new("ImageLabel",SBF)SIc.Size,SIc.Position,SIc.BackgroundTransparency,SIc.Image=UDim2.new(0,18,0,18),UDim2.new(0,10,0.5,-9),1,"rbxassetid://6031094667"SIc.ImageColor3=Color3.fromRGB(255,255,255)
	local SInp=Instance.new("TextBox",SBF)SInp.Size,SInp.Position,SInp.BackgroundTransparency,SInp.Text,SInp.PlaceholderText,SInp.TextColor3,SInp.Font,SInp.TextSize,SInp.TextXAlignment=UDim2.new(1,-45,1,0),UDim2.new(0,35,0,0),1,"","Pesquisar jogador...",Color3.fromRGB(255,255,255),Enum.Font.Gotham,13,Enum.TextXAlignment.Left

	local PLF=Instance.new("ScrollingFrame",PLContainer)PLF.Size,PLF.Position,PLF.BackgroundColor3,PLF.BorderSizePixel,PLF.ScrollBarThickness=UDim2.new(1,0,1,-45),UDim2.new(0,0,0,45),Color3.fromRGB(30,30,35),0,4 Instance.new("UICorner",PLF).CornerRadius=UDim.new(0,6)
	local UIL=Instance.new("UIListLayout",PLF)UIL.Padding,UIL.HorizontalAlignment,UIL.SortOrder=UDim.new(0,6),Enum.HorizontalAlignment.Center,Enum.SortOrder.Name
	UIL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()PLF.CanvasSize=UDim2.new(0,0,0,UIL.AbsoluteContentSize.Y+10)end)

	bindSmoothButton(TgtBtn,function()
		if not isInst(PLContainer)or not isInst(Arrow)then return end
		PLContainer.Visible=not PLContainer.Visible
		Arrow.Text=PLContainer.Visible and"▲"or"▼"
	end)

	uPL=function()
		for _,child in ipairs(PLF:GetChildren())do if child:IsA("TextButton")then safeDestroy(child)end end
		if sPly and isLoopFriendRestricted(sPly)then sPly=nil SelText.Text="Selected" end
		local f=string.lower(SInp.Text or"")
		if disconnectedTarget then
			local p=disconnectedTarget
			local b=Instance.new("TextButton",PLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize,b.TextXAlignment=UDim2.new(1,-12,0,44),Color3.fromRGB(45,30,30),"              "..(p.DisplayName or p.Name or ""),Color3.fromRGB(240,240,240),Enum.Font.GothamBold,13,Enum.TextXAlignment.Left
			Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
			local stroke=Instance.new("UIStroke",b)stroke.Color,stroke.Thickness=Color3.fromRGB(255,60,60),1.5
			local subT=Instance.new("TextLabel",b)subT.Size,subT.Position,subT.BackgroundTransparency,subT.Text,subT.TextColor3,subT.Font,subT.TextSize,subT.TextXAlignment=UDim2.new(1,-45,0,15),UDim2.new(0,45,0,24),1,"@"..(p.Name or ""),Color3.fromRGB(200,150,150),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
			local avI=Instance.new("ImageLabel",b)avI.Size,avI.Position,avI.BackgroundTransparency,avI.BackgroundColor3=UDim2.new(0,32,0,32),UDim2.new(0,8,0.5,-16),1,Color3.fromRGB(30,30,35)Instance.new("UICorner",avI).CornerRadius=UDim.new(1,0)
			if p.UserId then getHeadshotCached(p.UserId,Enum.ThumbnailSize.Size100x100,function(img)if isInst(avI)and avI.Parent then avI.Image=img end end)end
			bindSmoothButton(b,function()disconnectedTarget=nil uPL() safeNotify("Viewer","Jogador offline removido.","Info")end)
		end
		for _,p in ipairs(P:GetPlayers())do
			if p~=LP and not isLoopFriendRestricted(p)then
				local b=Instance.new("TextButton",PLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize,b.TextXAlignment=UDim2.new(1,-12,0,44),Color3.fromRGB(42,42,48),"              "..(p.DisplayName or p.Name or ""),Color3.fromRGB(240,240,240),Enum.Font.GothamBold,13,Enum.TextXAlignment.Left
				Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)Instance.new("UIStroke",b).Color=Color3.fromRGB(60,60,65)
				local subT=Instance.new("TextLabel",b)subT.Size,subT.Position,subT.BackgroundTransparency,subT.Text,subT.TextColor3,subT.Font,subT.TextSize,subT.TextXAlignment=UDim2.new(1,-45,0,15),UDim2.new(0,45,0,24),1,"@"..(p.Name or ""),Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
				local avI=Instance.new("ImageLabel",b)avI.Size,avI.Position,avI.BackgroundTransparency,avI.BackgroundColor3=UDim2.new(0,32,0,32),UDim2.new(0,8,0.5,-16),1,Color3.fromRGB(30,30,35)Instance.new("UICorner",avI).CornerRadius=UDim.new(1,0)
				if p.UserId then getHeadshotCached(p.UserId,Enum.ThumbnailSize.Size100x100,function(img)if isInst(avI)and avI.Parent then avI.Image=img end end)end
				bindSmoothButton(b,function()
					if sPly==p then sPly=nil SelText.Text="Selected" safeNotify("Viewer","Jogador desmarcado.","Info")
					else sPly=p disconnectedTarget=nil TarName.Text="Select Player" SelText.Text=p.DisplayName or p.Name safeNotify("Alvo","Selecionado: "..p.Name,"Info")end
					PLContainer.Visible=false Arrow.Text="▼"
				end)
				local pn,pd=string.lower(p.Name or ""),string.lower(p.DisplayName or "")
				b.Visible=(f==""or string.find(pn,f,1,true)or string.find(pd,f,1,true))
			end
		end
	end
	SInp:GetPropertyChangedSignal("Text"):Connect(uPL)uPL()

	local function getSelectedValidTargetPlayer()
		if not sPly or not sPly.Parent or not P:FindFirstChild(sPly.Name)then return nil end
		if isLoopFriendRestricted(sPly)then return nil end
		return sPly
	end

	do
		cST("💥 LOOP EXPLOSION SYSTEM",sV)
		local function isMotoStrict(name)
			local n=string.lower(tostring(name or ""))
			return(string.find(n,"call tool moto no dmg",1,true)or string.find(n,"calltoolmotonodmg",1,true)or string.find(n,"call tool moto",1,true))
				and not(string.find(n,"health",1,true)or string.find(n,"heal",1,true)or string.find(n,"vida",1,true)or string.find(n,"hp",1,true)or string.find(n,"poção",1,true)or string.find(n,"pocao",1,true)or string.find(n,"potion",1,true))
		end

		local function resolveMotoTarget(obj)
			if not obj or not obj.Parent then return nil,nil end
			local cur,rootTool=obj,nil
			while cur and cur~=W and cur~=game do
				if isMotoStrict(cur.Name)then rootTool=cur end
				cur=cur.Parent
			end
			if not rootTool then return nil,nil end
			if rootTool:IsA("BasePart")then return rootTool,rootTool end
			local handle=rootTool:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart")then return rootTool,handle end
			for _,d in ipairs(rootTool:GetDescendants())do if d:IsA("BasePart")then return rootTool,d end end
			return rootTool,nil
		end

		local cachedMotoRoot,cachedMotoPart,lastMotoScan=nil,nil,0
		local function findMotoInWorld()
			local now=os.clock()
			if cachedMotoRoot and cachedMotoPart and cachedMotoRoot.Parent and cachedMotoPart.Parent and (now-lastMotoScan)<3 then
				return cachedMotoRoot,cachedMotoPart
			end
			lastMotoScan=now
			for _,obj in ipairs(W:GetDescendants())do
				if obj and obj.Parent and isMotoStrict(obj.Name)then
					local root,part=resolveMotoTarget(obj)
					if root and part then cachedMotoRoot,cachedMotoPart=root,part return root,part end
				end
			end
			cachedMotoRoot,cachedMotoPart=nil,nil
			return nil,nil
		end

		local function triggerMotoClick(root,part)
			for _,container in ipairs({root,part})do
				if container and container.Parent then
					for _,d in ipairs(container:GetDescendants())do
						if d:IsA("ClickDetector")and typeof(fireclickdetector)=="function"then
							pcall(function()fireclickdetector(d,0)end) pcall(function()fireclickdetector(d)end)
						elseif d:IsA("ProximityPrompt")then
							pcall(function()d.HoldDuration=0 end)
							if typeof(fireproximityprompt)=="function"then pcall(function()fireproximityprompt(d)end)end
						end
					end
				end
			end
		end

		local function getVerifiedMotoInInventory(char)
			local bp=LP and LP:FindFirstChild("Backpack")
			if char and char.Parent then
				for _,item in ipairs(char:GetChildren())do if item.Parent==char and item:IsA("Tool")and isMotoStrict(item.Name)then return item,"Character"end end
			end
			if bp and bp.Parent then
				for _,item in ipairs(bp:GetChildren())do if item.Parent==bp and item:IsA("Tool")and isMotoStrict(item.Name)then return item,"Backpack"end end
			end
			return nil,nil
		end

		local function ensureMotoInInventory(char,hrp,motoRoot,motoPart)
			local tool=getVerifiedMotoInInventory(char)
			if tool then return tool end
			if motoRoot and motoPart and motoPart.Parent then
				triggerMotoClick(motoRoot,motoPart) task.wait(0.08)
				tool=getVerifiedMotoInInventory(char)
				if tool then return tool end
			end
			if hrp and hrp.Parent and motoPart and motoPart.Parent then
				for _=1,3 do
					if not st.loopExplosionOn then return nil end
					pcall(function()
						hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
						hrp.CFrame=motoPart.CFrame+Vector3.new(0,1.2,0)
					end)
					triggerMotoClick(motoRoot,motoPart)
					if typeof(firetouchinterest)=="function"then
						pcall(function()firetouchinterest(hrp,motoPart,0)task.wait(0.02)firetouchinterest(hrp,motoPart,1)end)
					end
					task.wait(0.08)
					tool=getVerifiedMotoInInventory(char)
					if tool then return tool end
				end
			end
			return getVerifiedMotoInInventory(char)
		end

		local function activateMotoToolInvisibly(tool,char)
			if not tool or not tool.Parent or not char or not char.Parent then return false end
			if tool.Parent~=char then pcall(function()tool.Parent=char end) task.wait(0.08)end
			local equipped=getVerifiedMotoInInventory(char)
			if not equipped then return false end
			pcall(function()equipped:Activate()end)
			task.wait(0.06)
			for _,d in ipairs(equipped:GetDescendants())do if d:IsA("RemoteEvent")then pcall(function()d:FireServer()end)end end
			return true
		end

		local loopExplosionTask
		cTog("LOOP EXPLOSION",sV,st.loopExplosionOn,function(s,setV)
			if s then
				if sPly and isLoopFriendRestricted(sPly)then
					safeNotify("Whitelist","Amigo bloqueado no Viewer & Loop.","Error")
					st.loopExplosionOn=false HC.LoopExplosion=false safeSaveC()
					if setV then setV(false,true)end
					return
				end
				st.loopExplosionOn=true HC.LoopExplosion=true safeSaveC()
				safeNotify("LOOP EXPLOSION","Ciclo ativado!","Success")
				loopExplosionTask=cancelTask(loopExplosionTask)
				loopExplosionTask=task.spawn(function()
					while st.loopExplosionOn do
						task.wait(0.25)
						pcall(function()
							if not st.loopExplosionOn then return end
							local targetPlr=getSelectedValidTargetPlayer()
							if sPly and not targetPlr then return end
							local char,hum,hrp=getCharParts()
							if not char or not hum or not hrp or hum.Health<=0 then return end
							local motoRoot,motoPart=findMotoInWorld()
							if motoRoot and motoPart then triggerMotoClick(motoRoot,motoPart) task.wait(0.08)end
							local motoTool=ensureMotoInInventory(char,hrp,motoRoot,motoPart)
							if not motoTool then return end
							if not activateMotoToolInvisibly(motoTool,char)then return end
							task.wait(0.12)
							targetPlr=getSelectedValidTargetPlayer()
							if targetPlr and targetPlr.Character then
								local tHrp=targetPlr.Character:FindFirstChild("HumanoidRootPart")or targetPlr.Character:FindFirstChild("Torso")or targetPlr.Character.PrimaryPart
								local _,curHum,curHrp=getCharParts()
								if tHrp and curHrp and curHum and curHum.Health>0 then
									curHrp.AssemblyLinearVelocity,curHrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
									if not pcall(function()curHrp.CFrame=tHrp.CFrame end)then curHrp.CFrame=tHrp.CFrame+Vector3.new(0,2.5,0)end
									task.wait(0.1)
								end
							end
							local _,finalHum=getCharParts()
							if st.loopExplosionOn and finalHum and finalHum.Parent and finalHum.Health>0 then
								pcall(function()finalHum.Health=0 end)
								task.wait(1.3)
							end
						end)
					end
				end)
			else
				st.loopExplosionOn=false HC.LoopExplosion=false safeSaveC()
				loopExplosionTask=cancelTask(loopExplosionTask)
				safeNotify("LOOP EXPLOSION","Desativado.","Info")
			end
		end,"LoopExplosion")
	end

	do
		cST("💀 LOOP DEATH",sV)
		local flingOrigCF
		cTog("🌪️ Loop <font color='#39FF14'><b>Fling</b></font>",sV,false,function(s,setV)
			discConn("fling")
			if s then
				local targetPlr=getSelectedValidTargetPlayer()
				if not targetPlr and not disconnectedTarget then safeNotify("Aviso","Selecione um jogador primeiro!","Error") if setV then setV(false,true)end return end
				if sPly and not targetPlr then safeNotify("Whitelist","Amigo bloqueado no Viewer & Loop.","Error") if setV then setV(false,true)end return end
				local _,_,origHrp=getCharParts() if origHrp then flingOrigCF=origHrp.CFrame end
				cn.fling=RS.Heartbeat:Connect(function()
					local activeTarget=getSelectedValidTargetPlayer()
					local char,_,hrp=getCharParts()
					if char and hrp and activeTarget and activeTarget.Character and activeTarget.Character:FindFirstChild("HumanoidRootPart")then
						local tHrp=activeTarget.Character.HumanoidRootPart
						hrp.RotVelocity=Vector3.new(30000,30000,30000)
						hrp.AssemblyLinearVelocity=tHrp.AssemblyLinearVelocity+Vector3.new(0,50,0)
						for _,part in ipairs(char:GetChildren())do if part:IsA("BasePart")then part.CanCollide=false end end
						hrp.CFrame=tHrp.CFrame+(tHrp.AssemblyLinearVelocity*0.15)
					end
				end)
				safeNotify("Fling","Fling ativado!","Success")
			else
				local char,_,hrp=getCharParts()
				if hrp then
					hrp.RotVelocity,hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero,Vector3.zero
					if char then for _,part in ipairs(char:GetChildren())do if part:IsA("BasePart")then part.CanCollide=true end end end
					if flingOrigCF then hrp.CFrame=flingOrigCF+Vector3.new(0,3,0)end
				end
				safeNotify("Fling","Fling desativado. Posição restaurada com segurança.","Info")
			end
		end,nil)

		cST("⚙️ AÇÕES",sV)
		local function cAB(n,p,cb)
			local B=Instance.new("TextButton",p)B.Size,B.BackgroundColor3,B.Text,B.TextColor3,B.Font,B.TextSize=UDim2.new(1,0,0,38),Color3.fromRGB(45,45,45),n,Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13
			Instance.new("UICorner",B).CornerRadius=UDim.new(0,6)
			bindSmoothButton(B,function()
				local targetPlr=getSelectedValidTargetPlayer()
				if targetPlr then pcall(cb,targetPlr)
				elseif sPly and isLoopFriendRestricted(sPly)then safeNotify("Whitelist","Amigo bloqueado no Viewer & Loop.","Error")
				else safeNotify("Aviso","Selecione um jogador na lista acima primeiro!","Error")end
			end)
		end
		cAB("🚀 Teleport",sV,function(t)local _,_,hrp=getCharParts() if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")and hrp then hrp.CFrame=t.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,2)safeNotify("Teleport","Teleportado!","Success")end end)
		cTog("👁️ View (Spectate)",sV,false,function(s,setV)
			local cam=W.CurrentCamera
			if s then
				local targetPlr=getSelectedValidTargetPlayer()
				if not targetPlr or not targetPlr.Character or not targetPlr.Character:FindFirstChild("Humanoid")or not cam then safeNotify("Aviso","Selecione um jogador válido para assistir!","Error") if setV then setV(false,true)end return end
				cam.CameraSubject=targetPlr.Character.Humanoid safeNotify("View","Assistindo","Info")
			else
				local _,hum=getCharParts() if hum and cam then cam.CameraSubject=hum end
			end
		end,nil)
		cTog("🔁 Loopgoto",sV,false,function(s,setV)
			discConn("lg")
			if s then
				local targetPlr=getSelectedValidTargetPlayer()
				if not targetPlr then safeNotify("Aviso","Selecione um jogador válido!","Error") if setV then setV(false,true)end return end
				cn.lg=RS.Heartbeat:Connect(function()
					local activeTarget=getSelectedValidTargetPlayer() local _,_,hrp=getCharParts()
					if activeTarget and activeTarget.Character and activeTarget.Character:FindFirstChild("HumanoidRootPart")and hrp then hrp.CFrame=activeTarget.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,3)end
				end)
			end
		end,nil)
		cTog("🏃 Follow Player",sV,false,function(s,setV)
			discConn("flw")
			if s then
				local targetPlr=getSelectedValidTargetPlayer()
				if not targetPlr then safeNotify("Aviso","Selecione um jogador válido!","Error") if setV then setV(false,true)end return end
				cn.flw=RS.Heartbeat:Connect(function()
					local activeTarget=getSelectedValidTargetPlayer() local _,hum=getCharParts()
					if activeTarget and activeTarget.Character and activeTarget.Character:FindFirstChild("HumanoidRootPart")and hum then hum:MoveTo(activeTarget.Character.HumanoidRootPart.Position)end
				end)
			end
		end,nil)

		local hpOrigCF
		cTog("🐶 Headpet",sV,false,function(s,setV)
			discConn("hp")
			if s then
				local targetPlr=getSelectedValidTargetPlayer()
				if not targetPlr then safeNotify("Aviso","Selecione um jogador válido!","Error") if setV then setV(false,true)end return end
				local _,_,origHrp=getCharParts() if origHrp then hpOrigCF=origHrp.CFrame end
				cn.hp=RS.RenderStepped:Connect(function()
					local activeTarget=getSelectedValidTargetPlayer() local _,hum,hrp=getCharParts()
					if activeTarget and activeTarget.Character and activeTarget.Character:FindFirstChild("Head")and hrp then
						if hum then hum.PlatformStand=true end
						hrp.CFrame=activeTarget.Character.Head.CFrame*CFrame.new(0,1.15,0)
						hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
					end
				end)
				safeNotify("Headpet","Ativado!","Info")
			else
				local _,hum,hrp=getCharParts() if hum then hum.PlatformStand=false end if hpOrigCF and hrp then hrp.CFrame=hpOrigCF end
				safeNotify("Headpet","Desativado.","Info")
			end
		end,nil)

		cAB("📋 Copiar Username",sV,function(t)if t and typeof(setclipboard)=="function"then pcall(function()setclipboard(tostring(t.Name or ""))end)safeNotify("Copiado","Username copiado!","Success")end end)
		cAB("📋 Copiar ID",sV,function(t)if t and typeof(setclipboard)=="function"then pcall(function()setclipboard(tostring(t.UserId or ""))end)safeNotify("Copiado","ID copiado!","Success")end end)
		cAB("📋 Copiar Name",sV,function(t)if t and typeof(setclipboard)=="function"then pcall(function()setclipboard(tostring(t.DisplayName or ""))end)safeNotify("Copiado","Display Name copiado!","Success")end end)
	end
end

task.spawn(function()
	if not LP.Character then LP.CharacterAdded:Wait()end
	task.wait(0.4)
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
	elseif sT=="Floresta"then appT(Color3.fromRGB(15,30,15),Color3.fromRGB(10,20,10),Color3.fromRGB(100,255,100),"Floresta")end
	for k,iF in pairs(TE.IC)do
		if k=="FpsBoost"and HC.FpsBoost then applyBoostState(true,true)
		else pcall(function()iF()end)end
	end
	uLig()
	safeSaveC()
end)
