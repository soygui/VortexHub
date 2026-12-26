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
	SilentAim=false,AimPart="Cabeca",AntiStatue=true,MoaiHeavyRadius=25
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

local function isFiniteNum(n)
	return type(n)=="number"and n==n and math.abs(n)~=math.huge
end

local function isFiniteVec3(v)
	return typeof(v)=="Vector3"and isFiniteNum(v.X)and isFiniteNum(v.Y)and isFiniteNum(v.Z)
end

-- =========================================================================
-- LOOP EXPLOSION SYSTEM (ISOLADO)
-- =========================================================================
local loopExplosionTask=nil

local function isMotoStrictName(name)
	local n=string.lower(tostring(name or ""))
	if not (string.find(n,"call tool moto no dmg",1,true)or string.find(n,"calltoolmotonodmg",1,true)or string.find(n,"call tool moto",1,true))then
		return false
	end
	return not (string.find(n,"health",1,true)or string.find(n,"heal",1,true)or string.find(n,"vida",1,true)or string.find(n,"hp",1,true)or string.find(n,"pocao",1,true)or string.find(n,"potion",1,true))
end

local function findMotoWorldParts()
	for _,obj in ipairs(W:GetDescendants())do
		if isInst(obj)and obj.Parent and isMotoStrictName(obj.Name)then
			local root=obj
			while root.Parent and root.Parent~=W and root.Parent~=game and isMotoStrictName(root.Parent.Name)do
				root=root.Parent
			end
			if root:IsA("BasePart")then return root,root end
			local part=root:FindFirstChild("Handle")
			if not (part and part:IsA("BasePart"))then part=root:FindFirstChildWhichIsA("BasePart",true)end
			if part then return root,part end
		end
	end
	return nil,nil
end

local function fireMotoTriggers(root,part)
	for _,box in ipairs({root,part})do
		if isInst(box)and box.Parent then
			for _,d in ipairs(box:GetDescendants())do
				if d:IsA("ClickDetector")and typeof(fireclickdetector)=="function"then
					pcall(function()fireclickdetector(d,0)fireclickdetector(d)end)
				elseif d:IsA("ProximityPrompt")then
					pcall(function()d.HoldDuration=0 end)
					if typeof(fireproximityprompt)=="function"then pcall(function()fireproximityprompt(d)end)end
				end
			end
		end
	end
end

local function getMotoTool(char)
	local bp=LP and LP:FindFirstChild("Backpack")
	for _,bag in ipairs({char,bp})do
		if isInst(bag)then
			for _,it in ipairs(bag:GetChildren())do
				if it:IsA("Tool")and isMotoStrictName(it.Name)then return it end
			end
		end
	end
	return nil
end

local function ensureMotoTool(char,hrp,root,part)
	local tool=getMotoTool(char)
	if tool then return tool end
	if root and part then fireMotoTriggers(root,part) task.wait(0.08) tool=getMotoTool(char) if tool then return tool end end
	if hrp and part then
		for _=1,3 do
			if not st.loopExplosionOn then return nil end
			pcall(function()
				hrp.AssemblyLinearVelocity,hrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
				hrp.CFrame=part.CFrame+Vector3.new(0,1.2,0)
			end)
			fireMotoTriggers(root,part)
			if typeof(firetouchinterest)=="function"then
				pcall(function()firetouchinterest(hrp,part,0)task.wait(0.02)firetouchinterest(hrp,part,1)end)
			end
			task.wait(0.08)
			tool=getMotoTool(char)
			if tool then return tool end
		end
	end
	return getMotoTool(char)
end

local function runLoopExplosionStep(getTargetFn)
	if not st.loopExplosionOn then return end
	local targetPlr=getTargetFn()
	if not targetPlr then return end
	local char,hum,hrp=getCharParts()
	if not char or not hum or not hrp or hum.Health<=0 then return end
	local root,part=findMotoWorldParts()
	if root and part then fireMotoTriggers(root,part) task.wait(0.08) end
	local tool=ensureMotoTool(char,hrp,root,part)
	if not tool then return end
	if tool.Parent~=char then pcall(function()tool.Parent=char end) task.wait(0.08) end
	local equipped=getMotoTool(char)
	if not equipped then return end
	pcall(function()equipped:Activate()end)
	task.wait(0.06)
	for _,d in ipairs(equipped:GetDescendants())do if d:IsA("RemoteEvent")then pcall(function()d:FireServer()end)end end
	task.wait(0.12)
	targetPlr=getTargetFn()
	if targetPlr and targetPlr.Character then
		local tHrp=targetPlr.Character:FindFirstChild("HumanoidRootPart")or targetPlr.Character:FindFirstChild("Torso")or targetPlr.Character.PrimaryPart
		local _,cHum,cHrp=getCharParts()
		if tHrp and cHrp and cHum and cHum.Health>0 then
			cHrp.AssemblyLinearVelocity,cHrp.AssemblyAngularVelocity=Vector3.zero,Vector3.zero
			if not pcall(function()cHrp.CFrame=tHrp.CFrame end)then cHrp.CFrame=tHrp.CFrame+Vector3.new(0,2.5,0)end
			task.wait(0.1)
		end
	end
	local _,fHum=getCharParts()
	if st.loopExplosionOn and fHum and fHum.Parent and fHum.Health>0 then
		pcall(function()fHum.Health=0 end)
		task.wait(1.3)
	end
end

local function initLoopExplosionSection(parent,cST,cTog,getTargetFn,getSelectedRawFn)
	cST("LOOP EXPLOSION SYSTEM",parent)
	cTog("LOOP EXPLOSION",parent,st.loopExplosionOn,function(s,setV)
		if s then
			local raw=getSelectedRawFn()
			if raw and isLoopFriendRestricted(raw)then
				safeNotify("Whitelist","Amigo bloqueado no Viewer & Loop.","Error")
				st.loopExplosionOn,HC.LoopExplosion=false,false
				safeSaveC()
				if setV then setV(false,true)end
				return
			end
			st.loopExplosionOn,HC.LoopExplosion=true,true
			safeSaveC()
			safeNotify("LOOP EXPLOSION","Ciclo ativado!","Success")
			loopExplosionTask=cancelTask(loopExplosionTask)
			loopExplosionTask=task.spawn(function()
				while st.loopExplosionOn do
					task.wait(0.25)
					pcall(runLoopExplosionStep,getTargetFn)
				end
			end)
		else
			st.loopExplosionOn,HC.LoopExplosion=false,false
			safeSaveC()
			loopExplosionTask=cancelTask(loopExplosionTask)
			safeNotify("LOOP EXPLOSION","Desativado.","Info")
		end
	end,"LoopExplosion")
end

-- =========================================================================
-- SISTEMA ANTI-EFFECT
-- =========================================================================
local AE={
	queue={},
	queued=setmetatable({},{__mode="k"}),
	busy=false,
	protectedLight={
		vortexcc=true,vortexdeathfade=true,vortexmotionblur=true,
		vortexwallblur=true,vortexprofileblur=true,vortexbloom=true,
	},
	guiRef=nil,
	parentRef=nil,
}

local function aeProtectedGui(obj)
	if not obj then return false end
	local sg=AE.guiRef
	if sg and(obj==sg or obj:IsDescendantOf(sg))then return true end
	local hub=AE.parentRef and AE.parentRef:FindFirstChild("VortexGraphicsHub")
	return hub and(obj==hub or obj:IsDescendantOf(hub))or false
end

local function aeEffectName(name)
	local n=string.lower(tostring(name or ""))
	return string.find(n,"flashbang",1,true)or string.find(n,"moai",1,true)
		or string.find(n,"moyai",1,true)or string.find(n,"flash",1,true)
		or string.find(n,"blind",1,true)or string.find(n,"jumpscare",1,true)
		or string.find(n,"overlay",1,true)or string.find(n,"musica",1,true)
end

local function aeFullOverlay(obj)
	if not obj or not obj:IsA("GuiObject")then return false end
	local cam=W.CurrentCamera
	local vp=cam and cam.ViewportSize or Vector2.new(1920,1080)
	local sz=obj.AbsoluteSize
	if sz.X<vp.X*0.72 or sz.Y<vp.Y*0.72 then return false end
	if obj:IsA("ImageLabel")or obj:IsA("ImageButton")then
		return type(obj.Image)=="string"and #obj.Image>0 and(obj.ZIndex>=5 or obj.ImageTransparency<0.95)
	end
	return obj:IsA("Frame")and obj.BackgroundTransparency<0.35 and obj.ZIndex>=10
end

local function aeCleanGui(obj)
	if not obj or not obj.Parent or aeProtectedGui(obj)then return end
	local byName,byOv=aeEffectName(obj.Name),aeFullOverlay(obj)
	if not byName and not byOv then return end
	if obj:IsA("ScreenGui")then
		pcall(function()obj.Enabled=false obj.ResetOnSpawn=false end)
		if byName then safeDestroy(obj)end
	elseif obj:IsA("GuiObject")then
		pcall(function()
			obj.Visible=false
			if obj:IsA("ImageLabel")or obj:IsA("ImageButton")then obj.ImageTransparency=1 obj.Image="" end
		end)
		if byOv or byName then safeDestroy(obj)end
	elseif(obj:IsA("LocalScript")or obj:IsA("Script"))and byName then
		pcall(function()obj.Disabled=true end)
	end
end

local function aeCleanLight(eff)
	if not eff or not eff.Parent then return end
	if not(eff:IsA("ColorCorrectionEffect")or eff:IsA("BlurEffect")or eff:IsA("BloomEffect"))then return end
	local n=string.lower(tostring(eff.Name or ""))
	if AE.protectedLight[n]then return end
	local bad=string.find(n,"flash",1,true)or string.find(n,"moai",1,true)
		or string.find(n,"moyai",1,true)or string.find(n,"bang",1,true)or string.find(n,"blind",1,true)
	if bad or(eff:IsA("ColorCorrectionEffect")and(eff.Brightness>=0.75 or eff.Contrast>=2))
		or(eff:IsA("BlurEffect")and eff.Size>=22)then
		safeDestroy(eff)
	end
end

local function aeEnqueue(obj)
	if not st.antiEffectOn or not obj or AE.queued[obj]then return end
	AE.queued[obj]=true
	table.insert(AE.queue,obj)
end

local function aeFlush(limit)
	if AE.busy or not st.antiEffectOn then return end
	AE.busy=true
	local n=0
	while n<limit and #AE.queue>0 do
		local obj=table.remove(AE.queue,1)
		if obj then AE.queued[obj]=nil end
		n+=1
		if obj and obj.Parent then
			if obj:IsDescendantOf(L)then aeCleanLight(obj)else aeCleanGui(obj)end
		end
	end
	AE.busy=false
end

local function aeBind()
	discConn("aeGuiAdded") discConn("aeLightAdded")
	local pGui=LP and LP:FindFirstChildOfClass("PlayerGui")
	if pGui then
		for _,d in ipairs(pGui:GetDescendants())do
			if aeEffectName(d.Name)or aeFullOverlay(d)then aeEnqueue(d)end
		end
		cn.aeGuiAdded=pGui.DescendantAdded:Connect(function(obj)
			if not st.antiEffectOn or aeProtectedGui(obj)then return end
			aeCleanGui(obj)
			if obj:IsA("GuiObject")then
				task.defer(function()if st.antiEffectOn and obj and obj.Parent then aeCleanGui(obj)end end)
			end
		end)
	end
	for _,eff in ipairs(L:GetChildren())do aeCleanLight(eff)end
	cn.aeLightAdded=L.ChildAdded:Connect(function(eff)if st.antiEffectOn then aeCleanLight(eff)end end)
end

local function setAntiEffectState(s,sg,tp)
	if sg then AE.guiRef=sg end
	if tp then AE.parentRef=tp end
	st.antiEffectOn,HC.AntiEffect=s,s
	safeSaveC()
	discConn("ae") discConn("aeGuiAdded") discConn("aeLightAdded")
	table.clear(AE.queue)
	if s then
		aeBind() aeFlush(80)
		local acc=0
		cn.ae=RS.RenderStepped:Connect(function(dt)
			if not st.antiEffectOn then return end
			aeFlush(30)
			acc+=dt if acc<0.45 then return end acc=0
			local pGui=LP and LP:FindFirstChildOfClass("PlayerGui")
			if pGui then
				for _,child in ipairs(pGui:GetChildren())do
					if not aeProtectedGui(child)then
						if aeEffectName(child.Name)then aeCleanGui(child)
						elseif child:IsA("ScreenGui")and child.Enabled then
							for _,d in ipairs(child:GetDescendants())do
								if aeEffectName(d.Name)or aeFullOverlay(d)then aeEnqueue(d)end
							end
						end
					end
				end
			end
			for _,eff in ipairs(L:GetChildren())do aeCleanLight(eff)end
		end)
		safeNotify("Anti-Effect","Anti-Effect PRO ativo!","Success")
	else
		safeNotify("Anti-Effect","Anti-Effect desativado.","Info")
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
	if root:IsA("BasePart")then part=root
	elseif root:IsA("Tool")then
		local h=root:FindFirstChild("Handle")
		if h and h:IsA("BasePart")then part=h end
	end
	if not part then
		for _,d in ipairs(root:GetDescendants())do
			if d:IsA("BasePart")and isFiniteVec3(d.Position)and d.Transparency<0.98 then part=d break end
		end
	end
	if not part or not isFiniteVec3(part.Position)then return nil end
	local excl={root}
	if LP and LP.Character then table.insert(excl,LP.Character)end
	moaiRayParams.FilterDescendantsInstances=excl
	local rayDown=W:Raycast(part.Position+Vector3.new(0,1.5,0),Vector3.new(0,-8.5,0),moaiRayParams)
	if rayDown and rayDown.Instance and rayDown.Distance<=9.5 then return part end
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
	moaiCycleNotified=false moaiWorldNotified=false moaiNearNotified=false moaiNearActive=false
end

local function releaseMoaiJumpLock(hum)
	if not moaiJumpLocked then return end
	moaiJumpLocked=false
	local targetHum=hum
	if not targetHum then local _,h=getCharParts() targetHum=h end
	if targetHum and targetHum.Parent then
		local targetJump=(st.pmOn and tonumber(st.pJmp))or savedJumpPower or 50
		pcall(function()
			targetHum.UseJumpPower=(savedUseJumpPower~=nil)and savedUseJumpPower or true
			if targetHum.UseJumpPower then targetHum.JumpPower=targetJump
			elseif savedJumpHeight~=nil then targetHum.JumpHeight=savedJumpHeight end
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
	if moaiDetectedCount<=0 then resetMoaiCycleFlags() releaseMoaiJumpLock() end
	return count
end

local function isAnyMoaiWithinRadius(hrp)
	if not hrp or not hrp.Parent or not isFiniteVec3(hrp.Position)then return false end
	local maxR=tonumber(st.moaiHeavyRadius)or 25
	if maxR<=0 then return false end
	if pruneDeadMoaiRoots()<=0 then return false end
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
				if root and not freshRoots[root]then freshRoots[root]=true count+=1 end
			end
		end
	end
	table.clear(verifiedMoaiRoots)
	for root,_ in pairs(freshRoots)do verifiedMoaiRoots[root]=true end
	moaiDetectedCount=count
	if moaiDetectedCount<=0 then resetMoaiCycleFlags() releaseMoaiJumpLock() return false,0 end
	return true,moaiDetectedCount
end

local function hasVerifiedMoaiActive(force)
	if not st.antiStatueOn then return false end
	return verifyMoaiInWorkspace(force and true or false)==true
end

local function shouldApplyMoaiRadiusDefense(char,hum,hrp)
	if not st.antiStatueOn or not char or not hum or not hrp or hum.Health<=0 then moaiNearActive=false return false end
	if not hasVerifiedMoaiActive(false)then moaiNearActive=false return false end
	local near=isAnyMoaiWithinRadius(hrp)
	moaiNearActive=near
	if near and not moaiNearNotified then moaiNearNotified=true safeNotify("Anti-Moai","Moai no chão dentro do raio!","Success")
	elseif not near then moaiNearNotified=false end
	return near
end

local function forceAntiSit(char,hum,seatPart)
	if not st.antiStatueOn or not hum or hum.Health<=0 then return end
	local _,_,hrp=getCharParts()
	if not hrp or not isAnyMoaiWithinRadius(hrp)then return end
	if hum.Sit or hum.SeatPart~=nil or hum:GetState()==Enum.HumanoidStateType.Seated then
		pcall(function() hum.Sit=false if hum.SeatPart~=nil then hum.SeatPart=nil end end)
		if char then
			for _,d in ipairs(char:GetDescendants())do
				if d:IsA("SeatWeld")or(d:IsA("Weld")and d.Name=="SeatWeld")then safeDestroy(d)end
			end
		end
		local seat=seatPart or hum.SeatPart
		if seat and(seat:IsA("Seat")or seat:IsA("VehicleSeat"))then
			pcall(function() if seat.Occupant==hum then seat.Occupant=nil end seat:Sit(nil)end)
		end
		if hum:GetState()==Enum.HumanoidStateType.Seated then
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) hum:ChangeState(Enum.HumanoidStateType.Running)end)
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
		savedUseJumpPower=okU and u or true savedJumpPower=okP and pVal or 50
		savedJumpHeight=okH and hVal or 7.2 savedJumpStateEnabled=okS and sVal or true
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
		if hum and hrp and hum.FloorMaterial~=Enum.Material.Air and math.abs(hrp.AssemblyLinearVelocity.Y)<5 then lastSafeGroundCFrame=hrp.CFrame end
		return
	end
	forceAntiSit(char,hum,hum.SeatPart) applyMoaiJumpLock(hum) stripUpwardBodyMovers(char) stripUpwardBodyMovers(hrp)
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
					elseif obj:IsA("GuiObject")then obj.Visible=false if obj:IsA("ImageLabel")or obj:IsA("ImageButton")then obj.ImageTransparency=1 end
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
	if not moaiWorldNotified then moaiWorldNotified=true moaiCycleNotified=true safeNotify("Anti-Moai","Moai no chão ("..tostring(count)..").","Info")end
	local char,hum,hrp=getCharParts()
	if not char or not hum or not hrp or hum.Health<=0 then return end
	if not humStateConn or not humStateConn.Connected then bindMoaiCharacterEvents(char,hum,hrp)end
	if shouldApplyMoaiRadiusDefense(char,hum,hrp)then forceAntiSit(char,hum,hum.SeatPart) applyMoaiJumpLock(hum) preventMoaiLaunch(char,hum,hrp) cleanMoaiVisuals()
	elseif moaiJumpLocked then releaseMoaiJumpLock(hum)end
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
				if shouldApplyMoaiRadiusDefense(newChar,hum,hrp)then forceAntiSit(newChar,hum,hum.SeatPart) applyMoaiJumpLock(hum) preventMoaiLaunch(newChar,hum,hrp)end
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
		verifiedMoaiRoots[root]=true lastMoaiVerifyClock=0
		if not moaiWorldNotified then moaiWorldNotified=true moaiCycleNotified=true safeNotify("Anti-Moai","Moai no chão detectado!","Info")end
	end)
end)

discConn("moaiDescRemoving")
cn.moaiDescRemoving=W.DescendantRemoving:Connect(function(obj)
	if verifiedMoaiRoots[obj]then verifiedMoaiRoots[obj]=nil end
end)

local function setupAntiStatueDefense(char)
	discConn("moaiCharAdded") discConn("moaiSeated")
	if not char then return end
	local hum=char:WaitForChild("Humanoid",5)
	local hrp=char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end
	bindMoaiCharacterEvents(char,hum,hrp)
	cn.moaiCharAdded=char.DescendantAdded:Connect(function(d)
		if not st.antiStatueOn or not shouldApplyMoaiRadiusDefense(char,hum,hrp)then return end
		if d:IsA("SeatWeld")or(d:IsA("Weld")and d.Name=="SeatWeld")then safeDestroy(d) forceAntiSit(char,hum,hum.SeatPart)
		elseif d:IsA("BodyVelocity")or d:IsA("LinearVelocity")or d:IsA("VectorForce")or d:IsA("BodyThrust")or d:IsA("BodyPosition")then preventMoaiLaunch(char,hum,hrp)end
	end)
	cn.moaiSeated=hum.Seated:Connect(function(active,seatPart)
		if not st.antiStatueOn or not active then return end
		if shouldApplyMoaiRadiusDefense(char,hum,hrp)then forceAntiSit(char,hum,seatPart) cleanMoaiVisuals()end
	end)
	if hasVerifiedMoaiActive(true)and shouldApplyMoaiRadiusDefense(char,hum,hrp)then forceAntiSit(char,hum,hum.SeatPart) applyMoaiJumpLock(hum) preventMoaiLaunch(char,hum,hrp)end
end

local function startAntiStatueLoop()
	discConn("antiStatue") discConn("antiStatueStep") discConn("antiStatueRender")
	local acc=0
	cn.antiStatue=RS.Heartbeat:Connect(function(dt)
		acc+=dt if acc<0.08 then return end acc=0
		local char,hum,hrp=getCharParts()
		if not char or not hum or not hrp or hum.Health<=0 then return end
		if not st.antiStatueOn or not hasVerifiedMoaiActive(false)then moaiNearActive=false moaiNearNotified=false if moaiJumpLocked then releaseMoaiJumpLock(hum)end return end
		if shouldApplyMoaiRadiusDefense(char,hum,hrp)then forceAntiSit(char,hum,hum.SeatPart) applyMoaiJumpLock(hum) preventMoaiLaunch(char,hum,hrp)
		elseif moaiJumpLocked then releaseMoaiJumpLock(hum)end
	end)
	startMoaiMaintenanceLoop()
end
startAntiStatueLoop()

-- =========================================================================
-- SISTEMA ANTI-KIRBY
-- =========================================================================
local kirbySources,kirbyLastAnchorCF,kirbyLastAlert,kirbyScanClock={},nil,0,0

local function isKirbySource(obj)
	if not isInst(obj)or not obj.Parent then return false end
	local n=string.lower(tostring(obj.Name or ""))
	if string.find(n,"kirby",1,true)or string.find(n,"blackhole",1,true)or string.find(n,"vortex",1,true)or string.find(n,"harpoon",1,true)or string.find(n,"mouseremote",1,true)then return true end
	if obj:IsA("Tool")then
		local tt=string.lower(tostring(obj.ToolTip or ""))
		if string.find(tt,"kirby",1,true)or n=="gravity"then return true end
	end
	return false
end

local function stripPullMoversFromChar(char,hrp)
	for _,root in ipairs({char,hrp})do
		if isInst(root)and root.Parent then
			for _,d in ipairs(root:GetDescendants())do
				if d:IsA("BodyPosition")or d:IsA("BodyVelocity")or d:IsA("BodyGyro")or d:IsA("RocketPropulsion")then safeDestroy(d)
				elseif d:IsA("AlignPosition")or d:IsA("LinearVelocity")or d:IsA("VectorForce")then pcall(function()d.Enabled=false end)end
			end
		end
	end
end

local function refreshKirbySources()
	table.clear(kirbySources)
	local ok,desc=pcall(function()return W:GetDescendants()end)
	if ok and type(desc)=="table"then
		for _,d in ipairs(desc)do if isKirbySource(d)then kirbySources[d]=true end end
	end
end

local function isAnyKirbyNear(hrp)
	if not hrp or not isFiniteVec3(hrp.Position)then return false end
	for src,_ in pairs(kirbySources)do
		if not isInst(src)or not src.Parent then kirbySources[src]=nil
		else
			local pos=nil
			if src:IsA("BasePart")then pos=src.Position
			elseif src:IsA("Attachment")then pos=src.WorldPosition
			elseif src:IsA("Model")then local pp=src.PrimaryPart or src:FindFirstChildWhichIsA("BasePart",true) if pp then pos=pp.Position end end
			if pos and isFiniteVec3(pos)and(pos-hrp.Position).Magnitude<=140 then return true end
		end
	end
	return false
end

local function startAntiKirbySystem()
	discConn("kirbyAdded") discConn("kirbyRemoved") discConn("kirbyStep")
	cn.kirbyAdded=W.DescendantAdded:Connect(function(d)if st.antiKirbyOn and isKirbySource(d)then kirbySources[d]=true end end)
	cn.kirbyRemoved=W.DescendantRemoving:Connect(function(d)if kirbySources[d]then kirbySources[d]=nil end end)
	cn.kirbyStep=RS.Heartbeat:Connect(function(dt)
		if not st.antiKirbyOn then return end
		kirbyScanClock+=dt if kirbyScanClock>=2.0 then kirbyScanClock=0 refreshKirbySources()end
		local char,hum,hrp=getCharParts()
		if not char or not hum or not hrp or hum.Health<=0 then return end
		stripPullMoversFromChar(char,hrp)
		local vel=hrp.AssemblyLinearVelocity
		local suddenPull=(vel.Magnitude>115)or(isAnyKirbyNear(hrp)and vel.Magnitude>55)
		if suddenPull then
			hrp.AssemblyLinearVelocity=Vector3.new(vel.X*0.1,math.clamp(vel.Y,-25,15),vel.Z*0.1)
			hrp.AssemblyAngularVelocity=Vector3.zero
			if kirbyLastAnchorCF and(hrp.Position-kirbyLastAnchorCF.Position).Magnitude>26 then hrp.CFrame=CFrame.new(kirbyLastAnchorCF.Position)*(hrp.CFrame-hrp.CFrame.Position)end
			if os.clock()-kirbyLastAlert>3 then kirbyLastAlert=os.clock() safeNotify("Anti-Kirby","Puxão bloqueado!","Success")end
		elseif hum.FloorMaterial~=Enum.Material.Air and vel.Magnitude<35 then
			kirbyLastAnchorCF=hrp.CFrame
		end
	end)
end
startAntiKirbySystem()

local function stDE(c)
	discConn("charDied")
	if not c then return end
	local h=c:WaitForChild("Humanoid",5)
	if not h then return end
	cn.charDied=h.Died:Connect(function()
		st.pDead=true
		local wb=L:FindFirstChild("VortexWallBlur")or Instance.new("BlurEffect",L)
		wb.Name="VortexWallBlur"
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
			safeNotify("Teleport","Teleporte realizado!","Success")
		end
	end)
	local bp=LP:WaitForChild("Backpack",3)
	if bp then T.Parent=bp tT=T end
end

local function isHealthPotionStrict(name,parentName)
	local n,p=string.lower(tostring(name or "")),string.lower(tostring(parentName or ""))
	local hasHealth=string.find(n,"health")or string.find(n,"heal")or string.find(n,"vida")or string.find(n,"hp")or string.find(n,"pocao")or string.find(n,"cura")or string.find(n,"potion")or string.find(n,"remedy")
		or string.find(p,"health")or string.find(p,"heal")or string.find(p,"vida")or string.find(p,"hp")or string.find(p,"pocao")or string.find(p,"cura")or string.find(p,"potion")or string.find(p,"remedy")
	local isExcluded=string.find(n,"fire")or string.find(n,"speed")or string.find(n,"jump")or string.find(n,"sword")or string.find(n,"rainbow")or string.find(n,"carpet")or string.find(n,"launcher")or string.find(n,"spellbook")or string.find(n,"bat")or string.find(n,"rocket")or string.find(n,"thunder")or string.find(n,"moto")or string.find(n,"car")or string.find(n,"carro")or string.find(n,"vehicle")
		or string.find(p,"fire")or string.find(p,"speed")or string.find(p,"jump")or string.find(p,"sword")or string.find(p,"rainbow")or string.find(p,"carpet")or string.find(p,"launcher")or string.find(p,"spellbook")or string.find(p,"bat")or string.find(p,"moto")or string.find(p,"car")or string.find(p,"carro")or string.find(p,"vehicle")
	return hasHealth and not isExcluded
end

local lastPotionUse,lastCombatToolName=0,nil
local function setupToolTracking()
	discConn("tool")
	local acc=0
	cn.tool=RS.Heartbeat:Connect(function(dt)
		acc+=dt if acc<0.25 then return end acc=0
		local c=LP and LP.Character if not c then return end
		for _,item in ipairs(c:GetChildren())do
			if item:IsA("Tool")and not isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then lastCombatToolName=item.Name end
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
	local currentTool,potion=nil,nil
	for _,item in ipairs(c:GetChildren())do
		if item:IsA("Tool")and not isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then currentTool=item lastCombatToolName=item.Name break end
	end
	for _,item in ipairs(c:GetChildren())do if item:IsA("Tool")and isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then potion=item break end end
	if not potion then for _,item in ipairs(bp:GetChildren())do if item:IsA("Tool")and isHealthPotionStrict(item.Name,item.Parent and item.Parent.Name or "")then potion=item break end end end
	if potion then
		pcall(function()potion.Parent=c end) pcall(function()potion:Activate()end) task.wait(0.05) pcall(function()potion:Activate()end)
		task.delay(0.12,function()
			if not c or not c:FindFirstChildOfClass("Humanoid")or hum.Health<=0 then return end
			local targetTool=(currentTool and currentTool.Parent)and currentTool or nil
			if not targetTool and lastCombatToolName then targetTool=(bp and bp:FindFirstChild(lastCombatToolName))or c:FindFirstChild(lastCombatToolName)end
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
	local rP=RaycastParams.new() rP.FilterType=Enum.RaycastFilterType.Exclude rP.FilterDescendantsInstances={c,cam}
	for _,a in ipairs({CFrame.Angles(0,0,0),CFrame.Angles(0,math.rad(25),0),CFrame.Angles(0,math.rad(-25),0),CFrame.Angles(math.rad(15),0,0),CFrame.Angles(math.rad(-15),0,0)})do
		local h=W:Raycast(cam.CFrame.Position,(cam.CFrame*a).LookVector*mD,rP)
		if h and h.Instance and h.Instance.Transparency<0.8 and h.Instance.CanCollide and h.Distance<cD then cD=h.Distance end
	end
	local vS=cam.ViewportSize
	for _,p in ipairs(P:GetPlayers())do
		if p~=LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")then
			local hrp=p.Character.HumanoidRootPart local d=(hrp.Position-cam.CFrame.Position).Magnitude
			if d<mD then
				local sP,oS=cam:WorldToViewportPoint(hrp.Position)
				if oS and sP.X>=0 and sP.X<=vS.X and sP.Y>=0 and sP.Y<=vS.Y then
					local ry=W:Raycast(cam.CFrame.Position,(hrp.Position-cam.CFrame.Position),rP)
					if not ry or ry.Instance:IsDescendantOf(p.Character)then if d<cD then cD=d end end
				end
			end
		end
	end
	return cD<mD and((1-(cD/mD))*mB)or 0
end

local function cInd(hrp,rP)
	if not hrp then return false end
	local hs=0
	for _,o in ipairs({Vector3.zero,Vector3.new(8,0,0),Vector3.new(-8,0,0),Vector3.new(0,0,8),Vector3.new(0,0,-8)})do
		local h=W:Raycast(hrp.Position+o,Vector3.new(0,120,0),rP)
		if h and h.Instance and h.Instance.CanCollide and h.Instance.Transparency<0.5 then hs+=1 end
	end
	return hs>=3
end

local CNPCs={}
local function cNPC(o)if isInst(o)and o:IsA("Model")and o:FindFirstChild("Humanoid")and o:FindFirstChild("HumanoidRootPart")and not P:GetPlayerFromCharacter(o)then CNPCs[o]=true end end
for _,o in ipairs(W:GetDescendants())do cNPC(o)end
discConn("npcAdded") cn.npcAdded=W.DescendantAdded:Connect(function(o)if isInst(o)and o:IsA("Humanoid")and isInst(o.Parent)and o.Parent:IsA("Model")then task.defer(function()if isInst(o.Parent)then cNPC(o.Parent)end end)end end)
discConn("npcRemoving") cn.npcRemoving=W.DescendantRemoving:Connect(function(o)if CNPCs[o]then CNPCs[o]=nil end end)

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
AE.guiRef,AE.parentRef=SG,TP
local ANotif={}

sNotif=function(tl,tx,nt)
	if not st.jelOn and(nt=="Info"or tl=="ON"or tl=="OFF")then return end
	if not isInst(SG)or not SG.Parent then return end
	if tl=="Alvo"then
		for i=#ANotif,1,-1 do local v=ANotif[i] if isInst(v)and v:FindFirstChild("NTitle")and v.NTitle.Text=="Alvo"then safeDestroy(v)table.remove(ANotif,i)end end
		for i,v in ipairs(ANotif)do if isInst(v)and v.Parent then TS:Create(v,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(1,-320,1,-85-((i-1)*75))}):Play()end end
	end
	local cls={Error=Color3.fromRGB(255,75,75),Info=CTh.A,Success=Color3.fromRGB(75,255,75)}
	local cc=cls[nt]or cls.Info
	local NF=Instance.new("Frame",SG)NF.Size,NF.Position,NF.BackgroundColor3,NF.BorderSizePixel=UDim2.new(0,300,0,65),UDim2.new(1,20,1,-85-(#ANotif*75)),Color3.fromRGB(25,25,28),0
	Instance.new("UICorner",NF).CornerRadius=UDim.new(0,6)
	Instance.new("UIStroke",NF).Color=Color3.fromRGB(50,50,55)
	local Sd=Instance.new("Frame",NF)Sd.Size,Sd.BackgroundColor3,Sd.BorderSizePixel=UDim2.new(0,4,1,0),cc,0 Instance.new("UICorner",Sd).CornerRadius=UDim.new(0,6)
	local Txt=Instance.new("TextLabel",NF)Txt.Name="NTitle" Txt.Size,Txt.Position,Txt.BackgroundTransparency,Txt.Text,Txt.TextColor3,Txt.Font,Txt.TextSize,Txt.TextXAlignment=UDim2.new(1,-30,0,20),UDim2.new(0,16,0,10),1,tostring(tl or ""),cc,Enum.Font.GothamBold,14,Enum.TextXAlignment.Left
	local Dsc=Instance.new("TextLabel",NF)Dsc.Size,Dsc.Position,Dsc.BackgroundTransparency,Dsc.Text,Dsc.TextColor3,Dsc.Font,Dsc.TextSize,Dsc.TextWrapped,Dsc.TextXAlignment=UDim2.new(1,-30,0,25),UDim2.new(0,16,0,30),1,tostring(tx or ""),Color3.fromRGB(240,240,240),Enum.Font.Gotham,12,true,Enum.TextXAlignment.Left Dsc.RichText=true
	local PBg=Instance.new("Frame",NF)PBg.Size,PBg.Position,PBg.BackgroundColor3,PBg.BorderSizePixel=UDim2.new(1,0,0,3),UDim2.new(0,0,1,-3),Color3.fromRGB(40,40,45),0 Instance.new("UICorner",PBg).CornerRadius=UDim.new(0,6)
	local PBar=Instance.new("Frame",PBg)PBar.Size,PBar.BackgroundColor3,PBar.BorderSizePixel=UDim2.new(1,0,1,0),cc,0 Instance.new("UICorner",PBar).CornerRadius=UDim.new(0,6)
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
		local now=os.clock() if (now-lastClick)<cd then return end
		lastClick=now lock=true
		local ok=pcall(fn)
		lock=false
		if not ok and isInst(btn)and btn.Parent then safeNotify("Aviso","Ação protegida contra erro temporário.","Error")end
	end)
end

local OBtn=Instance.new("TextButton",SG)OBtn.Size,OBtn.Position,OBtn.BackgroundColor3,OBtn.Text,OBtn.TextColor3,OBtn.Font,OBtn.TextSize,OBtn.Visible=UDim2.new(0,50,0,50),UDim2.new(0,20,0,20),Color3.fromRGB(36,36,37),"OPEN",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,12,false
Instance.new("UICorner",OBtn).CornerRadius=UDim.new(0,10)table.insert(TE.Bgs,OBtn)

local MF=Instance.new("Frame",SG)MF.Size,MF.Position,MF.BackgroundColor3,MF.Active,MF.Draggable=UDim2.new(0,480,0,530),UDim2.new(0.5,-240,0.5,-265),CTh.MBG,true,true
Instance.new("UICorner",MF).CornerRadius=UDim.new(0,8)table.insert(TE.Bgs,MF)

local TB=Instance.new("Frame",MF)TB.Size,TB.BackgroundColor3=UDim2.new(1,0,0,40),CTh.TB
Instance.new("UICorner",TB).CornerRadius=UDim.new(0,8)table.insert(TE.TBs,TB)

local PIco=Instance.new("ImageLabel",TB)PIco.Size,PIco.Position,PIco.BackgroundColor3,PIco.BorderSizePixel,PIco.ClipsDescendants=UDim2.new(0,26,0,26),UDim2.new(0,10,0.5,-13),Color3.fromRGB(50,50,50),0,true
Instance.new("UICorner",PIco).CornerRadius=UDim.new(1,0)
if LP and LP.UserId then getHeadshotCached(LP.UserId,Enum.ThumbnailSize.Size100x100,function(img)if isInst(PIco)and PIco.Parent then PIco.Image=img end end)end

local Ttl=Instance.new("TextLabel",TB)Ttl.Size,Ttl.Position,Ttl.Text,Ttl.TextColor3,Ttl.Font,Ttl.TextSize,Ttl.BackgroundTransparency,Ttl.TextXAlignment=UDim2.new(1,-80,1,0),UDim2.new(0,45,0,0),"Vortex Hub V18 - Supreme",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,14,1,Enum.TextXAlignment.Left

local CBn=Instance.new("TextButton",TB)CBn.Size,CBn.Position,CBn.BackgroundTransparency,CBn.Text,CBn.TextColor3,CBn.Font,CBn.TextSize=UDim2.new(0,40,0,40),UDim2.new(1,-40,0,0),1,"X",Color3.fromRGB(200,200,200),Enum.Font.GothamBold,16

local function setHubMinimized(minimized)
	if not isInst(MF)or not isInst(OBtn)or not MF.Parent or not OBtn.Parent then return end
	local isMin=minimized and true or false
	MF.Visible=not isMin OBtn.Visible=isMin
end
bindSmoothButton(CBn,function()setHubMinimized(true)end)
bindSmoothButton(OBtn,function()setHubMinimized(false)end)

local TC=Instance.new("Frame",MF)TC.Size,TC.Position,TC.BackgroundTransparency=UDim2.new(1,0,0,30),UDim2.new(0,0,0,40),1
local TAB_COUNT,TAB_W=9,1/9
local function cTB(n,idx,w)
	local B=Instance.new("TextButton",TC)
	B.Size,B.Position,B.BackgroundColor3,B.Text,B.TextColor3,B.Font,B.TextSize=UDim2.new(w or TAB_W,0,1,0),UDim2.new(idx*TAB_W,0,0,0),Color3.fromRGB(30,30,30),n,Color3.fromRGB(150,150,150),Enum.Font.GothamBold,9.5
	return B
end

local tMB,tEB,tPB,tPrB,tHB,tThB,tVB,tDCB,tMiscB=cTB("Princ.",0),cTB("ESPS",1),cTB("Player",2),cTB("Prot.",3),cTB("Hist.",4),cTB("Temas",5),cTB("Viewer",6),cTB("Comb.",7),cTB("Misc",8)
tMB.BackgroundColor3,tMB.TextColor3=Color3.fromRGB(45,45,45),Color3.fromRGB(255,255,255)

local function cScr(extraBottomPad)
	local S=Instance.new("ScrollingFrame",MF)
	S.Size,S.Position,S.BackgroundTransparency,S.ScrollBarThickness,S.Visible=UDim2.new(1,-20,1,-82),UDim2.new(0,10,0,75),1,4,false
	S.ScrollingEnabled,S.AutomaticCanvasSize,S.CanvasSize=true,Enum.AutomaticSize.Y,UDim2.new(0,0,0,0)
	local lay=Instance.new("UIListLayout",S) lay.Padding,lay.HorizontalAlignment,lay.SortOrder=UDim.new(0,10),Enum.HorizontalAlignment.Center,Enum.SortOrder.LayoutOrder
	local pad=Instance.new("UIPadding",S) pad.PaddingBottom=UDim.new(0,extraBottomPad or 36)
	return S
end

local sM,sE,sP,sPr,sH,sTh,sV,sDC,sMisc=cScr(36),cScr(36),cScr(36),cScr(36),cScr(120),cScr(36),cScr(48),cScr(42),cScr(36)
sM.Visible=true

local activeTabBtn=tMB
local function sTab(aB,aS)
	if not isInst(aB)or not isInst(aS)or not aB.Parent or not aS.Parent then return end
	if activeTabBtn==aB and aS.Visible then return end
	activeTabBtn=aB
	for _,d in ipairs({{tMB,sM},{tEB,sE},{tPB,sP},{tPrB,sPr},{tHB,sH},{tThB,sTh},{tVB,sV},{tDCB,sDC},{tMiscB,sMisc}})do
		local b,s=d[1],d[2]
		if isInst(b)and isInst(s)and b.Parent and s.Parent then
			if b==aB then b.BackgroundColor3,b.TextColor3,s.Visible=Color3.fromRGB(45,45,45),Color3.fromRGB(255,255,255),true
			else b.BackgroundColor3,b.TextColor3,s.Visible=Color3.fromRGB(30,30,30),Color3.fromRGB(150,150,150),false end
		end
	end
end

for _,pair in ipairs({{tMB,sM},{tEB,sE},{tPB,sP},{tPrB,sPr},{tHB,sH},{tThB,sTh},{tVB,sV},{tDCB,sDC},{tMiscB,sMisc}})do
	bindSmoothButton(pair[1],function()sTab(pair[1],pair[2])end,0.02)
end

local function cST(n,p,order)
	local T=Instance.new("TextLabel",p)
	T.Size,T.BackgroundTransparency,T.Text,T.TextColor3,T.Font,T.TextSize,T.TextXAlignment=UDim2.new(1,0,0,25),1,tostring(n or ""),CTh.A,Enum.Font.GothamBlack,13,Enum.TextXAlignment.Left
	if order then T.LayoutOrder=order end
	table.insert(TE.Txs,T)
end

local function toggleClickHandler(btn,stateBox,cb,ck)
	if stateBox.busy or not isInst(btn)or not btn.Parent then return end
	stateBox.busy=true stateBox.seq+=1 local seq=stateBox.seq local nextState=not stateBox.flag
	stateBox.setVS(nextState)
	if type(cb)=="function"then local ok=pcall(cb,nextState,stateBox.setVS) if not ok then stateBox.setVS(not nextState,true)end end
	if seq==stateBox.seq then stateBox.busy=false end
end

local function cTog(n,p,iS,cb,ck,order)
	local initFlag=(ck and HC[ck]~=nil)and(HC[ck]and true or false)or(iS and true or false)
	local F=Instance.new("Frame",p)F.Size,F.BackgroundColor3=UDim2.new(1,0,0,42),Color3.fromRGB(45,45,45)
	if order then F.LayoutOrder=order end Instance.new("UICorner",F).CornerRadius=UDim.new(0,6)
	local lbl=Instance.new("TextLabel",F)lbl.Size,lbl.Position,lbl.Text,lbl.TextColor3,lbl.Font,lbl.TextSize,lbl.BackgroundTransparency,lbl.TextXAlignment=UDim2.new(0.7,0,1,0),UDim2.new(0.05,0,0,0),tostring(n or ""),Color3.fromRGB(255,255,255),Enum.Font.Gotham,13,1,Enum.TextXAlignment.Left lbl.RichText=true
	local SB=Instance.new("Frame",F)SB.Size,SB.Position,SB.BackgroundColor3=UDim2.new(0,40,0,20),UDim2.new(1,-55,0.5,-10),initFlag and CTh.A or Color3.fromRGB(70,70,70) Instance.new("UICorner",SB).CornerRadius=UDim.new(1,0)
	local SK=Instance.new("Frame",SB)SK.Size,SK.Position,SK.BackgroundColor3=UDim2.new(0,16,0,16),initFlag and UDim2.new(1,-18,0.5,-8)or UDim2.new(0,2,0.5,-8),Color3.fromRGB(255,255,255) Instance.new("UICorner",SK).CornerRadius=UDim.new(1,0)
	local box={flag=initFlag,busy=false,seq=0,setVS=nil}
	box.setVS=function(ns,skipSave)
		box.flag=ns and true or false
		if isInst(SB)and SB.Parent then TS:Create(SB,TweenInfo.new(0.14),{BackgroundColor3=box.flag and CTh.A or Color3.fromRGB(70,70,70)}):Play()end
		if isInst(SK)and SK.Parent then TS:Create(SK,TweenInfo.new(0.14),{Position=box.flag and UDim2.new(1,-18,0.5,-8)or UDim2.new(0,2,0.5,-8)}):Play()end
		if ck and not skipSave then HC[ck]=box.flag safeSaveC()end
	end
	TE.Tgls[SB]=function()return box.flag end
	local B=Instance.new("TextButton",F)B.Size,B.BackgroundTransparency,B.Text=UDim2.new(1,0,1,0),1,""
	bindSmoothButton(B,function()toggleClickHandler(B,box,cb,ck)end,0.035)
	if ck then TE.IC[ck]=function()if box.flag and type(cb)=="function"then pcall(cb,true,box.setVS)end end end
	return box.setVS
end

-- Historico
do
	local MAX_HISTORY_ITEMS,AJT=60,{}
	local function sJET(p,et)
		if not st.jelOn or not p or not isInst(SG)or not SG.Parent then return end
		local isJ=(et=="JOIN") local aC=isJ and Color3.fromRGB(0,255,150)or Color3.fromRGB(255,70,90)
		local Tst=Instance.new("Frame",SG)Tst.Size,Tst.BackgroundColor3,Tst.BorderSizePixel,Tst.BackgroundTransparency,Tst.ClipsDescendants=UDim2.new(0,280,0,60),Color3.fromRGB(20,20,25),0,0.05,true
		Instance.new("UICorner",Tst).CornerRadius=UDim.new(0,10) local Sk=Instance.new("UIStroke",Tst)Sk.Color,Sk.Thickness,Sk.Transparency=aC,1.5,0.2
		local Im=Instance.new("ImageLabel",Tst)Im.Size,Im.Position,Im.BackgroundColor3,Im.BackgroundTransparency,Im.BorderSizePixel=UDim2.new(0,42,0,42),UDim2.new(0,12,0.5,-21),Color3.fromRGB(30,30,38),0.2,0 Instance.new("UICorner",Im).CornerRadius=UDim.new(1,0)
		if p.UserId then getHeadshotCached(p.UserId,Enum.ThumbnailSize.Size100x100,function(img)if isInst(Im)and Im.Parent then Im.Image=img end end)end
		local TL=Instance.new("TextLabel",Tst)TL.Size,TL.Position,TL.BackgroundTransparency,TL.Text,TL.TextColor3,TL.Font,TL.TextSize,TL.TextXAlignment=UDim2.new(1,-65,0,20),UDim2.new(0,62,0,10),1,isJ and"ENTRADA"or"SAIDA",aC,Enum.Font.GothamBlack,11,Enum.TextXAlignment.Left
		local ML=Instance.new("TextLabel",Tst)ML.Size,ML.Position,ML.BackgroundTransparency,ML.Text,ML.TextColor3,ML.Font,ML.TextSize,ML.TextTruncate,ML.TextXAlignment=UDim2.new(1,-68,0,20),UDim2.new(0,62,0,28),1,(p.DisplayName or p.Name or "Jogador").." (@"..(p.Name or "?")..")",Color3.fromRGB(245,245,255),Enum.Font.GothamBold,12,Enum.TextTruncate.AtEnd,Enum.TextXAlignment.Left
		table.insert(AJT,Tst)
		local tY=-85-(#AJT-1)*68 Tst.Position=UDim2.new(1,20,1,tY)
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

	cST("HISTORICO DE ENTRADAS E SAIDAS",sH)
	cTog("Notificações",sH,st.jelOn,function(v)st.jelOn=v end,"Notifications")
	local HistoryListFrame=Instance.new("Frame",sH)HistoryListFrame.Size,HistoryListFrame.BackgroundTransparency,HistoryListFrame.AutomaticSize=UDim2.new(1,0,0,0),1,Enum.AutomaticSize.Y
	local HistoryLayout=Instance.new("UIListLayout",HistoryListFrame)HistoryLayout.Padding,HistoryLayout.HorizontalAlignment,HistoryLayout.SortOrder=UDim.new(0,8),Enum.HorizontalAlignment.Center,Enum.SortOrder.LayoutOrder
	local trackedHistoryUsers,historyBtns={},{}
	local function aLH(p,et)
		if not p or not p.UserId then return end
		if et=="JOIN"and trackedHistoryUsers[p.UserId]then return end
		if et=="JOIN"then trackedHistoryUsers[p.UserId]=true end
		if et=="EXIT"then trackedHistoryUsers[p.UserId]=nil end
		local ts,isJ=os.date("%H:%M:%S"),et=="JOIN"
		local aC=isJ and Color3.fromRGB(0,230,120)or Color3.fromRGB(255,65,85)
		sJET(p,et)
		local IF=Instance.new("Frame",HistoryListFrame)IF.Size,IF.BackgroundColor3=UDim2.new(1,-4,0,46),Color3.fromRGB(30,30,35) Instance.new("UICorner",IF).CornerRadius=UDim.new(0,8) Instance.new("UIStroke",IF).Color=aC
		local NL=Instance.new("TextLabel",IF)NL.Size,NL.Position,NL.BackgroundTransparency,NL.Text,NL.TextColor3,NL.Font,NL.TextSize,NL.TextXAlignment=UDim2.new(1,-120,1,0),UDim2.new(0,12,0,0),1,(isJ and"[IN] "or"[OUT] ")..(p.DisplayName or p.Name or "?").." ("..ts..")",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,12,Enum.TextXAlignment.Left
		table.insert(historyBtns,IF)
		while #historyBtns>MAX_HISTORY_ITEMS do safeDestroy(table.remove(historyBtns,1))end
	end
	for _,p in ipairs(P:GetPlayers())do if p~=LP then aLH(p,"JOIN")end end
	st.aLH=aLH
end

local function bindSliderInput(SF,Tk,onUpdate)
	if not isInst(SF)or not isInst(Tk)or type(onUpdate)~="function"then return end
	local drag=false
	local function upd(ip)
		if not isInst(Tk)or not Tk.Parent then return end
		local ok,pos=pcall(function()return ip and ip.Position end)
		local x=(ok and typeof(pos)=="Vector3")and pos.X or nil
		if not x then return end
		local absPos,absSize=Tk.AbsolutePosition,Tk.AbsoluteSize
		if not absSize or absSize.X<=0 then return end
		pcall(onUpdate,math.clamp(x-absPos.X,0,absSize.X)/absSize.X)
	end
	SF.InputBegan:Connect(function(ip)if isPressInput(ip)then drag=true upd(ip)end end)
	SF.InputEnded:Connect(function(ip)if isPressInput(ip)then drag=false end end)
	UIS.InputEnded:Connect(function(ip)if drag and isPressInput(ip)then drag=false end end)
	UIS.InputChanged:Connect(function(ip)if drag and isMoveInput(ip)then upd(ip)end end)
end

local function cSli(n,rT,mV,mxV,cV,p,cb,ck)
	local initV=(ck and type(HC[ck])=="number")and HC[ck]or cV
	local SF=Instance.new("Frame",p)SF.Size,SF.BackgroundColor3=UDim2.new(1,0,0,65),Color3.fromRGB(42,42,45) Instance.new("UICorner",SF).CornerRadius=UDim.new(0,8)
	local TL=Instance.new("TextLabel",SF)TL.Size,TL.Position,TL.Text,TL.TextColor3,TL.Font,TL.TextSize,TL.BackgroundTransparency,TL.TextXAlignment=UDim2.new(1,-20,0,20),UDim2.new(0,12,0,6),n.." ["..tostring(initV).."]",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left
	local RL=Instance.new("TextLabel",SF)RL.Size,RL.Position,RL.Text,RL.TextColor3,RL.Font,RL.TextSize,RL.BackgroundTransparency,RL.TextXAlignment=UDim2.new(1,-20,0,14),UDim2.new(0,12,0,24),"Rec: "..rT,Color3.fromRGB(160,160,165),Enum.Font.Gotham,11,1,Enum.TextXAlignment.Left
	local Tk=Instance.new("Frame",SF)Tk.Size,Tk.Position,Tk.BackgroundColor3=UDim2.new(1,-24,0,8),UDim2.new(0,12,0,46),Color3.fromRGB(25,25,28) Instance.new("UICorner",Tk).CornerRadius=UDim.new(1,0)
	local span=(mxV~=mV)and(mxV-mV)or 1 local pI=math.clamp((initV-mV)/span,0,1)
	local F=Instance.new("Frame",Tk)F.Size,F.BackgroundColor3=UDim2.new(pI,0,1,0),CTh.A Instance.new("UICorner",F).CornerRadius=UDim.new(1,0) table.insert(TE.Accs,F)
	local K=Instance.new("Frame",Tk)K.Size,K.AnchorPoint,K.Position,K.BackgroundColor3=UDim2.new(0,18,0,18),Vector2.new(0.5,0.5),UDim2.new(pI,0,0.5,0),Color3.fromRGB(255,255,255) Instance.new("UICorner",K).CornerRadius=UDim.new(1,0)
	local box={lastFired=nil,curV=initV}
	bindSliderInput(SF,Tk,function(pc)
		local vl=math.floor(mV+(mxV-mV)*pc)
		if vl==box.lastFired and box.curV==vl then return end
		box.lastFired,box.curV=vl,vl
		F.Size,K.Position,TL.Text=UDim2.new(pc,0,1,0),UDim2.new(pc,0,0.5,0),n.." ["..tostring(vl).."]"
		if ck then HC[ck]=vl safeSaveC()end
		if type(cb)=="function"then pcall(cb,vl)end
	end)
	if ck then TE.IC[ck]=function()if type(cb)=="function"then pcall(cb,box.curV)end end end
end

local function cTSli(mV,mxV,cV,p,cb)
	local SF=Instance.new("Frame",p)SF.Size,SF.BackgroundColor3=UDim2.new(1,0,0,65),Color3.fromRGB(42,42,45) Instance.new("UICorner",SF).CornerRadius=UDim.new(0,8)
	local TL=Instance.new("TextLabel",SF)TL.Size,TL.Position,TL.TextColor3,TL.Font,TL.TextSize,TL.BackgroundTransparency,TL.TextXAlignment=UDim2.new(0.5,-12,0,20),UDim2.new(0,12,0,6),Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Left
	local TiL=Instance.new("TextLabel",SF)TiL.Size,TiL.Position,TiL.TextColor3,TiL.Font,TiL.TextSize,TiL.BackgroundTransparency,TiL.TextXAlignment=UDim2.new(0.5,-12,0,20),UDim2.new(0.5,0,0,6),CTh.A,Enum.Font.GothamBold,13,1,Enum.TextXAlignment.Right table.insert(TE.Txs,TiL)
	local Tk=Instance.new("Frame",SF)Tk.Size,Tk.Position,Tk.BackgroundColor3=UDim2.new(1,-24,0,8),UDim2.new(0,12,0,46),Color3.fromRGB(25,25,28) Instance.new("UICorner",Tk).CornerRadius=UDim.new(1,0)
	local span=(mxV~=mV)and(mxV-mV)or 1 local pI=math.clamp((cV-mV)/span,0,1)
	local F=Instance.new("Frame",Tk)F.Size,F.BackgroundColor3=UDim2.new(pI,0,1,0),CTh.A Instance.new("UICorner",F).CornerRadius=UDim.new(1,0) table.insert(TE.Accs,F)
	local K=Instance.new("Frame",Tk)K.Size,K.AnchorPoint,K.Position,K.BackgroundColor3=UDim2.new(0,18,0,18),Vector2.new(0.5,0.5),UDim2.new(pI,0,0.5,0),Color3.fromRGB(255,255,255) Instance.new("UICorner",K).CornerRadius=UDim.new(1,0)
	local function fUI(v)local h,m=math.floor(v),math.floor((v-math.floor(v))*60) TL.Text="Tempo" TiL.Text=string.format("%02d:%02d",h,m)end
	fUI(cV)
	bindSliderInput(SF,Tk,function(pc)
		local vl=mV+(mxV-mV)*pc F.Size,K.Position=UDim2.new(pc,0,1,0),UDim2.new(pc,0,0.5,0) fUI(vl)
		if type(cb)=="function"then pcall(cb,vl)end
	end)
	return function(nV)local pc=math.clamp((nV-mV)/span,0,1) F.Size,K.Position=UDim2.new(pc,0,1,0),UDim2.new(pc,0,0.5,0) fUI(nV)end
end

local function cEGui(tM)
	local r,h=tM:FindFirstChild("HumanoidRootPart"),tM:FindFirstChildOfClass("Humanoid") if not r or not h then return nil end
	local bg=Instance.new("BillboardGui")bg.Name,bg.Adornee,bg.Size,bg.StudsOffset,bg.AlwaysOnTop,bg.Parent="ESPGui",r,UDim2.new(0,400,0,45),Vector3.new(0,3.5,0),true,SG
	local el=Instance.new("TextLabel",bg)el.Size,el.BackgroundTransparency,el.RichText,el.TextStrokeTransparency,el.Font,el.TextSize=UDim2.new(1,0,1,0),1,true,0.5,Enum.Font.GothamBold,13
	return{Gui=bg,Humanoid=h,Root=r,Label=el,Model=tM}
end
local function cETb(tb)for _,d in pairs(tb)do if d and d.Gui then safeDestroy(d.Gui)end end table.clear(tb)end

local espUpdateClock=0
local function uESP()
	discConn("esp") if not st.enOn and not st.epOn then return end
	cn.esp=RS.Heartbeat:Connect(function(dt)
		espUpdateClock+=dt if espUpdateClock<0.12 then return end espUpdateClock=0
		local _,_,lR=getCharParts() if not lR then return end
		if st.epOn then
			for _,p in ipairs(P:GetPlayers())do
				if p~=LP and p.Character then
					local d=tPly[p] if not d or d.Model~=p.Character then if d and d.Gui then safeDestroy(d.Gui)end tPly[p]=cEGui(p.Character)end
				end
			end
			for p,d in pairs(tPly)do
				if not p or not p.Parent or not p.Character or not d.Humanoid or d.Humanoid.Health<=0 or d.Model~=p.Character then if d.Gui then safeDestroy(d.Gui)end tPly[p]=nil
				else
					local dist=(lR.Position-d.Root.Position).Magnitude local vis=dist<=st.espMaxDistance d.Gui.Enabled=vis
					if vis then d.Label.Text=string.format('<b><font color="%s">%s</font> | HP:%s | %d</b>',ECol.PName,p.Name,math.floor(d.Humanoid.Health),math.floor(dist))end
				end
			end
		elseif next(tPly)then cETb(tPly)end
		if st.enOn then
			for m in pairs(CNPCs)do if m and m.Parent and not tNPC[m]then tNPC[m]=cEGui(m)end end
			for m,d in pairs(tNPC)do
				if not m or not m.Parent or not d.Humanoid or d.Humanoid.Health<=0 or not CNPCs[m]then if d.Gui then safeDestroy(d.Gui)end tNPC[m]=nil
				else
					local dist=(lR.Position-d.Root.Position).Magnitude local vis=dist<=st.espMaxDistance d.Gui.Enabled=vis
					if vis then d.Label.Text=string.format('<b><font color="%s">%s</font> | HP:%s | %d</b>',ECol.NName,m.Name,math.floor(d.Humanoid.Health),math.floor(dist))end
				end
			end
		elseif next(tNPC)then cETb(tNPC)end
	end)
end

local function rLig()
	L.FogStart,L.FogEnd,L.FogColor,L.Ambient,L.OutdoorAmbient,L.Brightness,L.GlobalShadows,L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale=OL.FS,OL.FE,OL.FC,OL.A,OL.OA,OL.B,OL.GS,OL.EDS,OL.ESS
	pcall(function()L.ShadowSoftness,L.Technology=OL.SS,OL.T end)
	if L:FindFirstChild("VortexAtmosphere")then safeDestroy(L.VortexAtmosphere)end
end

local function uLig()
	if st.fpsOn then discConn("sLp") L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale,L.GlobalShadows=0,0,false clrCE() rLig()
	elseif st.shOn then
		L.GlobalShadows=true pcall(function()L.Technology,L.ShadowSoftness=Enum.Technology.Future,0.1 end)
		if not L:FindFirstChild("VortexCC")then
			local CC=Instance.new("ColorCorrectionEffect",L)CC.Name,CC.Contrast,CC.Saturation,CC.Brightness="VortexCC",0.15,0.2,0.02
			local B=Instance.new("BloomEffect",L)B.Name,B.Intensity,B.Size,B.Threshold="VortexBloom",0.15,25,2
		end
	else discConn("sLp") clrCE() rLig() if st.fgOn then L.FogStart,L.FogEnd,L.FogColor=100,2000,Color3.fromRGB(200,215,230)end end
end

local originalPartsData,boostTask={},nil
local function applyBoostState(state,force)
	if not force and st.fpsOn==state then return end
	st.fpsOn,HC.FpsBoost=state,state safeSaveC() boostTask=cancelTask(boostTask)
	if state then
		if st.shOn then st.shOn,HC.Shaders=false,false safeSaveC()end
		L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale,L.GlobalShadows=0,0,false clrCE() rLig()
		boostTask=task.spawn(function()
			local ok,list=pcall(function()return W:GetDescendants()end) if not ok or type(list)~="table"then return end
			for idx,obj in ipairs(list)do
				if not st.fpsOn then return end
				if obj and obj.Parent and obj:IsA("BasePart")then
					if not originalPartsData[obj]then originalPartsData[obj]={Material=obj.Material,Reflectance=obj.Reflectance}end
					pcall(function()obj.Material,obj.Reflectance=Enum.Material.SmoothPlastic,0 end)
				end
				if idx%600==0 then task.wait()end
			end
		end)
	else uLig() end
end

-- Tabs
cST("GRAFICOS",sM)
cTog("Shaders",sM,st.shOn,function(s)st.shOn=s uLig()end,"Shaders")
cTog("Booster FPS",sM,st.fpsOn,function(s,setV)if s and st.shOn then safeNotify("Erro","Desative Shaders primeiro.","Error") if setV then setV(false,true)end return end applyBoostState(s,true)end,"FpsBoost")
cTog("Neblina",sM,st.fgOn,function(s)st.fgOn=s uLig()end,"Fog")
cTog("Fullbright",sM,st.fbOn,function(s)
	st.fbOn,HC.Fullbright=s,s safeSaveC() discConn("fb")
	if s then cn.fb=RS.RenderStepped:Connect(function()if not st.fbOn then return end L.Brightness,L.GlobalShadows,L.Ambient,L.OutdoorAmbient=2,false,Color3.new(1,1,1),Color3.new(1,1,1)end)
	else rLig()end
end,"Fullbright")
local timeBox={manualT=L.ClockTime,uTSUI=nil}
timeBox.uTSUI=cTSli(0,24,L.ClockTime,sM,function(v)timeBox.manualT=v L.ClockTime=v end)
cTog("Auto Tempo",sM,st.atOn,function(s)st.atOn=s discConn("at") if s then cn.at=RS.RenderStepped:Connect(function(dt)L.ClockTime=(L.ClockTime+(0.4*dt))%24 timeBox.manualT=L.ClockTime if timeBox.uTSUI then timeBox.uTSUI(L.ClockTime)end end)end end,"AutoTime")

cST("ESP",sE)
cTog("ESP Player",sE,st.epOn,function(s)st.epOn=s if not s then cETb(tPly)end uESP()end,"ESPPlayer")
cTog("ESP NPC",sE,st.enOn,function(s)st.enOn=s if not s then cETb(tNPC)end uESP()end,"ESPNPC")
cSli("Distancia ESP","0 a 1000",0,1000,st.espMaxDistance,sE,function(v)st.espMaxDistance,HC.ESPMaxDistance=v,v safeSaveC()end,"ESPMaxDistance")

cST("MODS",sP)
cTog("TeleportTool",sP,st.ttOn,function(s)st.ttOn=s if s then gTT()else rTT()end end,"TeleportTool")
cTog("Instant Interact",sP,st.iiOn,function(s)st.iiOn=s discConn("ii") if s then cn.ii=PPS.PromptShown:Connect(function(p)if p and p:IsA("ProximityPrompt")then p.HoldDuration=0 end end)end end,"InstantInteract")
cTog("Mods Player",sP,st.pmOn,function(s)
	st.pmOn=s discConn("pm")
	if s then cn.pm=RS.Stepped:Connect(function()if W.CurrentCamera then W.CurrentCamera.FieldOfView=st.pFov end local _,h=getCharParts() if h then h.UseJumpPower=true if h.WalkSpeed~=st.pSpd then h.WalkSpeed=st.pSpd end if not moaiJumpLocked and h.JumpPower~=st.pJmp then h.JumpPower=st.pJmp end end end)
	else local _,h=getCharParts() if h then h.WalkSpeed=16 if not moaiJumpLocked then h.JumpPower=50 end end if W.CurrentCamera then W.CurrentCamera.FieldOfView=70 end end
end,"PlayerMods")
cTog("Inf Jump",sP,st.ijOn,function(s)st.ijOn=s discConn("ij") if s then cn.ij=UIS.JumpRequest:Connect(function()local c,h,r=getCharParts() if c and h and h.Health>0 and not shouldApplyMoaiRadiusDefense(c,h,r)then h:ChangeState(Enum.HumanoidStateType.Jumping)end end)end end,"InfJump")
cTog("Noclip",sP,st.nclOn,function(s)st.nclOn,HC.Noclip=s,s safeSaveC() discConn("ncl") if s then cn.ncl=RS.Stepped:Connect(function()local c=LP and LP.Character if c then for _,part in ipairs(c:GetDescendants())do if part:IsA("BasePart")then part.CanCollide=false end end end end)end end,"Noclip")
cTog("Anti-Effect",sP,st.antiEffectOn,function(s)setAntiEffectState(s,SG,TP)end,"AntiEffect")
cTog("Anti-Kirby",sP,st.antiKirbyOn,function(s)st.antiKirbyOn,HC.AntiKirby=s,s safeSaveC() if s then refreshKirbySources()end end,"AntiKirby")
cTog("Anti-Moai",sP,st.antiStatueOn,function(s)st.antiStatueOn,HC.AntiStatue=s,s safeSaveC() local c,h,_=getCharParts() if s then lastMoaiVerifyClock=0 resetMoaiCycleFlags() verifyMoaiInWorkspace(true) setupAntiStatueDefense(c) startMoaiMaintenanceLoop() else resetMoaiCycleFlags() releaseMoaiJumpLock(h)end end,"AntiStatue")
cSli("Distancia Peso Moai","0 a 35",0,35,st.moaiHeavyRadius,sP,function(v)st.moaiHeavyRadius,HC.MoaiHeavyRadius=v,v safeSaveC()end,"MoaiHeavyRadius")
cSli("WalkSpeed","16 a 200",16,200,st.pSpd,sP,function(v)st.pSpd=v end,"WalkSpeed")
cSli("JumpPower","50 a 300",50,300,st.pJmp,sP,function(v)st.pJmp=v end,"JumpPower")
cSli("FOV","70 a 120",70,120,st.pFov,sP,function(v)st.pFov=v end,"FOV")

cST("PROTECAO",sPr)
cTog("Anti-Fling",sPr,st.afOn,function(s)st.afOn=s discConn("af") if s then cn.af=RS.Stepped:Connect(function()local c=LP and LP.Character if not c then return end for _,p in ipairs(c:GetChildren())do if p:IsA("BasePart")and p.Velocity.Magnitude>1000 then p.Velocity=Vector3.zero end end end)end end,"AntiFling")
cTog("Anti-AFK",sPr,st.aaOn,function(s)st.aaOn=s discConn("aa") if s then cn.aa=LP.Idled:Connect(function()pcall(function()VU:CaptureController()VU:ClickButton2(Vector2.new())end)end)end end,"AntiAfk")
cTog("Auto-Rejoin",sPr,st.arOn,function(s)st.arOn=s discConn("ar") if s then cn.ar=game:GetService("GuiService").ErrorMessageChanged:Connect(function()task.wait(1.5)pcall(function()game:GetService("TeleportService"):Teleport(game.PlaceId,LP)end)end)end end,"AutoRejoin")

for _,t in ipairs({
	{"Orion",Color3.fromRGB(36,36,37),Color3.fromRGB(30,30,30),Color3.fromRGB(52,152,219)},
	{"Vampiro",Color3.fromRGB(20,10,10),Color3.fromRGB(15,5,5),Color3.fromRGB(220,50,50)},
	{"Toxico",Color3.fromRGB(15,25,15),Color3.fromRGB(10,15,10),Color3.fromRGB(50,220,100)},
	{"Neon",Color3.fromRGB(15,30,35),Color3.fromRGB(10,20,25),Color3.fromRGB(0,255,255)},
})do
	local b=Instance.new("TextButton",sTh)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize=UDim2.new(1,0,0,40),Color3.fromRGB(45,45,45),t[1],t[4],Enum.Font.GothamBold,14 Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
	bindSmoothButton(b,function()appT(t[2],t[3],t[4],t[1])end)
end

-- Combate / Cura / Aimbot
cST("DEFENSE & COMBAT",sDC)
cTog("Auto-Usar Pocao de Vida",sDC,st.autoHealOn,function(s)
	st.autoHealOn,HC.AutoHeal=s,s safeSaveC() discConn("heal")
	if s then cn.heal=RS.Heartbeat:Connect(function()local _,hum=getCharParts() if hum and hum.Health>0 and(hum.Health/(hum.MaxHealth>0 and hum.MaxHealth or 100))*100<=st.healthThresholdPct then autoUseHealthPotion()end end)end
end,"AutoHeal")
cSli("Limite HP Pocao","0 a 100",0,100,st.healthThresholdPct,sDC,function(v)st.healthThresholdPct,HC.HealthThreshold=v,v safeSaveC()end,"HealthThreshold")

local function getTargetPartObject(char,partName)
	if not char then return nil end
	if partName=="Cabeca"then return char:FindFirstChild("Head")
	elseif partName=="Tronco"then return char:FindFirstChild("HumanoidRootPart")or char:FindFirstChild("Torso")
	elseif partName=="Braco Esquerdo"then return char:FindFirstChild("LeftUpperArm")or char:FindFirstChild("Left Arm")or char:FindFirstChild("LeftHand")
	elseif partName=="Braco Direito"then return char:FindFirstChild("RightUpperArm")or char:FindFirstChild("Right Arm")or char:FindFirstChild("RightHand")
	elseif partName=="Perna Direita"then return char:FindFirstChild("RightUpperLeg")or char:FindFirstChild("Right Leg")or char:FindFirstChild("RightFoot")
	elseif partName=="Perna Esquerda"then return char:FindFirstChild("LeftUpperLeg")or char:FindFirstChild("Left Leg")or char:FindFirstChild("LeftFoot")end
	return char:FindFirstChild("Head")or char:FindFirstChild("HumanoidRootPart")
end

local function getBestTarget()
	local cam=W.CurrentCamera if not cam then return nil end
	local closestPart,shortestDist,center=nil,math.huge,Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
	for _,p in ipairs(P:GetPlayers())do
		if p~=LP and p.Character then
			local hum=p.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health>0 then
				local part=getTargetPartObject(p.Character,st.selectedAimPart)
				if part then
					local pos,onScreen=cam:WorldToViewportPoint(part.Position)
					if onScreen then local d=(Vector2.new(pos.X,pos.Y)-center).Magnitude if d<shortestDist then shortestDist,closestPart=d,part end end
				end
			end
		end
	end
	return closestPart
end

cTog("Aimbot",sDC,st.aimbotOn,function(s)
	st.aimbotOn,HC.Aimbot=s,s safeSaveC() discConn("aimbot")
	if s then cn.aimbot=RS.RenderStepped:Connect(function()if not st.aimbotOn then return end local t,cam=getBestTarget(),W.CurrentCamera if t and cam then cam.CFrame=CFrame.new(cam.CFrame.Position,t.Position)end end)end
end,"Aimbot")

cTog("Silent Aim",sDC,st.silentAimOn,function(s)
	st.silentAimOn,HC.SilentAim=s,s safeSaveC() discConn("silentAim") st.silentAimTarget,st.silentAimPart=nil,nil
	if s then cn.silentAim=RS.RenderStepped:Connect(function()if not st.silentAimOn then return end local bp=getBestTarget() st.silentAimPart,st.silentAimTarget=bp,bp and bp.Parent or nil end)end
end,"SilentAim")

local env=type(getgenv)=="function"and getgenv()or _G
env.getVortexSilentAimTarget=function()if not st.silentAimOn then return nil,nil end return st.silentAimPart,st.silentAimTarget end

-- Viewer & Loop
do
	cST("VIEWER & LOOP PLAYERS",sV)
	local sPly,disconnectedTarget,uPL
	cTog("Whitelist de Amigos",sV,st.wlOn,function(s)st.wlOn,HC.Whitelist=s,s safeSaveC() if uPL then uPL()end end,"Whitelist")
	discConn("plrRemoving") cn.plrRemoving=P.PlayerRemoving:Connect(function(p)if sPly==p then disconnectedTarget={Name=p.Name,DisplayName=p.DisplayName,UserId=p.UserId}end if st.aLH then st.aLH(p,"EXIT")end if uPL then uPL()end end)
	discConn("plrAdded") cn.plrAdded=P.PlayerAdded:Connect(function(p)if disconnectedTarget and p.Name==disconnectedTarget.Name then disconnectedTarget=nil end if st.aLH then st.aLH(p,"JOIN")end if uPL then uPL()end end)

	local SelText=Instance.new("TextLabel",sV)SelText.Size,SelText.BackgroundColor3,SelText.Text,SelText.TextColor3,SelText.Font,SelText.TextSize=UDim2.new(1,0,0,36),Color3.fromRGB(35,35,40),"Alvo: Nenhum",Color3.fromRGB(255,255,255),Enum.Font.GothamBold,13 Instance.new("UICorner",SelText).CornerRadius=UDim.new(0,6)
	local PLF=Instance.new("ScrollingFrame",sV)PLF.Size,PLF.BackgroundColor3,PLF.ScrollBarThickness=UDim2.new(1,0,0,150),Color3.fromRGB(30,30,35),4 Instance.new("UICorner",PLF).CornerRadius=UDim.new(0,6)
	local UIL=Instance.new("UIListLayout",PLF)UIL.Padding,UIL.HorizontalAlignment=UDim.new(0,6),Enum.HorizontalAlignment.Center
	UIL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()PLF.CanvasSize=UDim2.new(0,0,0,UIL.AbsoluteContentSize.Y+10)end)

	uPL=function()
		for _,child in ipairs(PLF:GetChildren())do if child:IsA("TextButton")then safeDestroy(child)end end
		if sPly and isLoopFriendRestricted(sPly)then sPly=nil SelText.Text="Alvo: Nenhum" end
		for _,p in ipairs(P:GetPlayers())do
			if p~=LP and not isLoopFriendRestricted(p)then
				local b=Instance.new("TextButton",PLF)b.Size,b.BackgroundColor3,b.Text,b.TextColor3,b.Font,b.TextSize=UDim2.new(1,-12,0,34),Color3.fromRGB(42,42,48),p.DisplayName.." (@"..p.Name..")",Color3.fromRGB(240,240,240),Enum.Font.GothamBold,12 Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
				bindSmoothButton(b,function()sPly=p SelText.Text="Alvo: "..p.Name safeNotify("Alvo","Selecionado: "..p.Name,"Info")end)
			end
		end
	end
	uPL()

	local function getSelectedValidTargetPlayer()
		if not sPly or not sPly.Parent or not P:FindFirstChild(sPly.Name)then return nil end
		if isLoopFriendRestricted(sPly)then return nil end
		return sPly
	end

	initLoopExplosionSection(sV,cST,cTog,getSelectedValidTargetPlayer,function()return sPly end)
end

local miscLbl=Instance.new("TextLabel",sMisc)miscLbl.Size,miscLbl.BackgroundTransparency,miscLbl.Text,miscLbl.TextColor3,miscLbl.Font,miscLbl.TextSize=UDim2.new(1,0,0,36),1,"Tsunami de Zumbis removido para estabilidade.",Color3.fromRGB(180,180,190),Enum.Font.Gotham,12

task.spawn(function()
	if not LP.Character then LP.CharacterAdded:Wait()end
	task.wait(0.4)
	for k,iF in pairs(TE.IC)do if k=="FpsBoost"and HC.FpsBoost then applyBoostState(true,true) else pcall(function()iF()end)end end
	uLig() safeSaveC()
end)
