-- ECLIPSE CRIMINAL V1.6
-- Client-side overlay. No third-party loader, token or external requests.
-- Server NPC immunity and free equipment are NOT implemented.
local P=game:GetService("Players")
local W=game:GetService("Workspace")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local me=P.LocalPlayer
local pg=me:WaitForChild("PlayerGui")
local env=(getgenv and getgenv()) or _G
if type(env.EclipseCriminalStop)=="function" then pcall(env.EclipseCriminalStop) end
local old=pg:FindFirstChild("EclipseCriminalV1")
if old then old:Destroy() end
local alive=true
local links={}
local function bind(signal,fn)
 local c=signal:Connect(fn); table.insert(links,c); return c
end
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent
 return o
end
local C=Color3.fromRGB
local accent=C(135,177,255)
local gui=make("ScreenGui",pg,{Name="EclipseCriminalV1",ResetOnSpawn=false,DisplayOrder=90})
local function corner(o,n) make("UICorner",o,{CornerRadius=UDim.new(0,n or 9)}) end
local panel=make("Frame",gui,{Size=UDim2.fromOffset(236,272),Position=UDim2.new(.5,-118,.5,-136),BackgroundColor3=C(18,21,30),BorderSizePixel=0,Active=true})
corner(panel,14)
make("UIStroke",panel,{Color=C(60,76,106),Thickness=1})
local head=make("Frame",panel,{Size=UDim2.new(1,0,0,38),BackgroundTransparency=1,Active=true})
make("TextLabel",head,{Size=UDim2.new(1,-60,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Text="ECLIPSE  /  CRIMINAL",TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=accent})
local mini=make("TextButton",head,{Size=UDim2.fromOffset(29,27),Position=UDim2.new(1,-35,0,5),Text="—",Font=Enum.Font.GothamBold,TextSize=18,TextColor3=accent,BackgroundColor3=C(32,40,55),AutoButtonColor=true})
corner(mini)
local body=make("ScrollingFrame",panel,{Size=UDim2.new(1,-12,1,-103),Position=UDim2.fromOffset(6,70),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.fromOffset(0,0)})
make("UIListLayout",body,{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder})
local status=make("TextLabel",panel,{Size=UDim2.new(1,-14,0,30),Position=UDim2.new(0,7,1,-32),BackgroundTransparency=1,TextWrapped=true,Text="Готово • V1.6",TextColor3=C(170,184,205),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left})
local seq=0
local page="player"
local groups={player={},esp={},settings={}}
local tabButtons={}
local currentGroup="player"
local function register(o) table.insert(groups[currentGroup],o); o.Visible=currentGroup==page end
local function showPage(p)
 page=p
 for k,items in pairs(groups) do for _,o in ipairs(items) do o.Visible=k==p end end
 for k,b in pairs(tabButtons) do b.BackgroundColor3=k==p and C(53,73,104) or C(32,40,55) end
 body.CanvasPosition=Vector2.zero
end
local tabs=make("Frame",panel,{Size=UDim2.new(1,-12,0,29),Position=UDim2.fromOffset(6,38),BackgroundTransparency=1})
for i,t in ipairs({{"player","Игрок"},{"esp","ESP"},{"settings","Опции"}}) do
 local b=make("TextButton",tabs,{Size=UDim2.new(1/3,-3,1,0),Position=UDim2.new((i-1)/3,0,0,0),Text=t[2],Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C(224,231,245),BackgroundColor3=C(32,40,55)})
 corner(b,6); tabButtons[t[1]]=b; bind(b.Activated,function() showPage(t[1]) end)
end
local function button(text,fn)
 seq=seq+1
 local b=make("TextButton",body,{Size=UDim2.new(1,-4,0,29),BackgroundColor3=C(32,40,55),TextColor3=C(224,231,245),Font=Enum.Font.GothamMedium,TextSize=12,Text=text,LayoutOrder=seq})
 corner(b); register(b)
 bind(b.Activated,function() local ok,e=pcall(fn,b); if not ok then status.Text="Ошибка: "..tostring(e):sub(1,90) end end)
 return b
end
local function section(t)
 seq=seq+1
 register(make("TextLabel",body,{Size=UDim2.new(1,-4,0,18),BackgroundTransparency=1,Text=t,TextColor3=accent,Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=seq}))
end
local collapsed=false
bind(mini.Activated,function()
 collapsed=not collapsed
 body.Visible=not collapsed; status.Visible=not collapsed; tabs.Visible=not collapsed
 panel.Size=UDim2.fromOffset(236,collapsed and 38 or 272)
 mini.Text=collapsed and "+" or "—"
end)
local drag,origin,start
bind(head.InputBegan,function(i)
 if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=i; origin=i.Position; start=panel.Position end
end)
bind(UIS.InputChanged,function(i)
 if drag and (i==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
 local d=i.Position-origin; local size=gui.AbsoluteSize; local abs=Vector2.new(start.X.Scale*size.X+start.X.Offset,start.Y.Scale*size.Y+start.Y.Offset)+Vector2.new(d.X,d.Y); panel.Position=UDim2.fromOffset(math.clamp(abs.X,0,math.max(0,size.X-panel.AbsoluteSize.X)),math.clamp(abs.Y,0,math.max(0,size.Y-38)))
 end
end)
bind(UIS.InputEnded,function(i) if i==drag then drag=nil end end)
local cfg={loot=false,npc=false,distance=true,price=true,rarity=true,optimized=false,range=500,min=0}
local known={}
for _,n in ipairs({"CashBag","GoldBar","DiamondNecklace","Handbag","SeizedCash","TaserItem","CashBox","PoliceRadio","PoliceBadge","Ring","RingBox","Wallet","Watch","Necklace","Valuables","GiftCard","CryptoWallet","ColdKey","StolenPhone","EvidenceBag","Package"}) do known[n:lower()]=true end
local valueKeys={"Value","Price","SellPrice","SellValue","Worth","CashValue","MoneyValue","ItemValue","ItemPrice","LootValue","BaseValue"}
local function num(v)
 if type(v)=="number" and v>=0 and v<math.huge then return v end
 if type(v)=="string" then local s=v:gsub("[,$%s]",""); local n=tonumber(s); if n and n>=0 then return n end end
end
local function value(o)
 for _,k in ipairs(valueKeys) do
  local n=num(o:GetAttribute(k)); if n then return n end
  local v=o:FindFirstChild(k)
  if v and (v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue")) then n=num(v.Value); if n then return n end end
 end
end
local function part(o)
 if o:IsA("BasePart") then return o end
 if o:IsA("Model") then return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true) end
end
local function isCharacter(o)
 local x=o
 while x and x~=W do
  if x:IsA("Model") and x:FindFirstChildOfClass("Humanoid") then return true end
  x=x.Parent
 end
 return false
end
local function npcKind(o)
 if not o:IsA("Model") or not o:FindFirstChildOfClass("Humanoid") or P:GetPlayerFromCharacter(o) then return end
 local x=o.Parent
 while x and x~=W do
  local n=x.Name:lower()
  if n=="police" or n=="guards" or n=="npcs" or n=="civilians" or n=="dogs" then return n end
  x=x.Parent
 end
end
local function loot(o)
 if not (o:IsA("Model") or o:IsA("BasePart")) or isCharacter(o) then return false end
 if known[o.Name:lower()] or o:GetAttribute("IsLoot")==true or o:GetAttribute("Loot")==true then return true end
 local parent=o.Parent
 local inLoot=false
 for _=1,5 do
  if not parent or parent==W then break end
  local n=parent.Name:lower()
  if n=="loot" or n=="lootitems" or n=="stealableitems" or n=="valuables" then inLoot=true; break end
  parent=parent.Parent
 end
 if inLoot and (o:IsA("Model") or value(o)~=nil) then return true end
 local pr=o:FindFirstChildOfClass("ProximityPrompt")
 if pr then
  local a=pr.ActionText:lower()
  if a:find("steal",1,true) or a:find("pick up",1,true) or a:find("grab",1,true) or a:find("украсть",1,true) or a:find("забрать",1,true) then return true end
 end
 return false
end
local marks={}
local function unmark(o)
 local m=marks[o]; if not m then return end
 m.b:Destroy(); if m.h then m.h:Destroy() end
 marks[o]=nil
end
local function clear()
 for o in pairs(marks) do unmark(o) end
end
local function color(v,k)
 if k then return k=="police" and C(255,80,90) or C(255,155,80) end
 if not cfg.rarity or not v then return C(130,218,255) end
 if v>=1800 then return C(255,105,224) elseif v>=1000 then return C(255,197,60) elseif v>=500 then return C(112,164,255) end
 return C(119,233,158)
end
local function render(row,i)
 local o,p,v,k,d=row.o,row.p,row.v,row.k,row.d
 local m=marks[o]
 if not m then
  local b=make("BillboardGui",gui,{Adornee=p,AlwaysOnTop=true,Size=UDim2.fromOffset(180,44),StudsOffset=Vector3.new(0,1.7,0),MaxDistance=cfg.range})
  local t=make("TextLabel",b,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,TextStrokeTransparency=.15,Font=Enum.Font.GothamBold,TextSize=12,TextWrapped=true})
  m={b=b,t=t}; marks[o]=m
 end
 m.b.Adornee=p; m.b.MaxDistance=cfg.range
 local col=color(v,k)
 m.t.TextColor3=col
 local info={}
 if cfg.price and not k then table.insert(info,v and ("$"..tostring(v)) or "цена: ?") end
 if cfg.distance then table.insert(info,math.floor(d+.5).." studs") end
 m.t.Text=o.Name..(#info>0 and ("\n"..table.concat(info,"  •  ")) or "")
 local highlight=not cfg.optimized and i<=25
 if highlight and not m.h then
  m.h=make("Highlight",gui,{Adornee=o,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=.78,OutlineTransparency=.1})
 elseif not highlight and m.h then m.h:Destroy(); m.h=nil end
 if m.h then m.h.FillColor=col; m.h.OutlineColor=col end
end
local candidates={}
local dirty=true
local forceScan=true
local pending={}
local function queue(o)
 if o and (o:IsA("Model") or o:IsA("BasePart")) then pending[o]=true end
end
local function refreshPending()
 local n=0
 for o in pairs(pending) do
  pending[o]=nil
  if o:IsDescendantOf(W) then
   local k=cfg.npc and npcKind(o)
   if k or (cfg.loot and loot(o)) then candidates[o]=k or false else candidates[o]=nil end
  else candidates[o]=nil end
  n=n+1; if n>=350 then break end
 end
end
local function rebuild()
 local nextSet={}
 local all=W:GetDescendants()
 for i,o in ipairs(all) do
  if not alive then return end
  local k=cfg.npc and npcKind(o)
  if k or (cfg.loot and loot(o)) then nextSet[o]=k or false end
  if i%700==0 then task.wait() end
 end
 -- Suppress nested loot parts if the parent itself is loot.
 for o,k in pairs(nextSet) do
  if not k then
   local x=o.Parent
   while x and x~=W do
    if nextSet[x]~=nil then nextSet[o]=nil; break end
    x=x.Parent
   end
  end
 end
 candidates=nextSet
end
bind(W.DescendantAdded,function(o)
 if cfg.loot or cfg.npc then
  if o:IsA("Model") or o:IsA("BasePart") then queue(o)
  elseif o:IsA("ProximityPrompt") or o:IsA("ValueBase") or o:IsA("Humanoid") then queue(o.Parent); if o.Parent then queue(o.Parent.Parent) end end
 end
end)
bind(W.DescendantRemoving,function(o) pending[o]=nil; candidates[o]=nil; if marks[o] then unmark(o) end end)
local lastCount=0
local function update()
 if not cfg.loot and not cfg.npc then clear(); lastCount=0; return end
 local ch=me.Character; local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not root then clear(); return end
 local rows={}
 for o,k in pairs(candidates) do
  if not o:IsDescendantOf(W) then candidates[o]=nil
  elseif (k and cfg.npc) or (not k and cfg.loot and not isCharacter(o)) then
   local nested=false
   if not k then local x=o.Parent; while x and x~=W do if candidates[x]~=nil then nested=true; break end; x=x.Parent end end
   local p=not nested and part(o)
   if p then
    local d=(root.Position-p.Position).Magnitude
    local v=d<=cfg.range and not k and value(o) or nil
    if d<=cfg.range and (k or cfg.min==0 or (v and v>=cfg.min)) then table.insert(rows,{o=o,p=p,k=k,v=v,d=d}) end
   end
  end
 end
 table.sort(rows,function(a,b) return a.d<b.d end)
 local keep={}
 local cap=cfg.optimized and 35 or 100
 for i=1,math.min(cap,#rows) do local r=rows[i]; keep[r.o]=true; render(r,i) end
 for o in pairs(marks) do if not keep[o] then unmark(o) end end
 lastCount=math.min(cap,#rows)
end
local function toggle(key,title)
 local b=button("",function(self)
  cfg[key]=not cfg[key]
  self.Text=title.."  •  "..(cfg[key] and "ВКЛ" or "ВЫКЛ")
  self.TextColor3=cfg[key] and accent or C(224,231,245)
  if key=="loot" or key=="npc" then forceScan=true end
  if not cfg.loot and not cfg.npc then clear(); lastCount=0; candidates={}; pending={} end
 end)
 b.Text=title.."  •  "..(cfg[key] and "ВКЛ" or "ВЫКЛ")
 b.TextColor3=cfg[key] and accent or C(224,231,245)
end
section("ПЕРСОНАЖ")
local staminaOn,hpOn=false,false
local staminaBtn,hpBtn
local tracked={}
local observed=setmetatable({},{__mode="k"})
local maxNames={stamina={"MaxStamina","StaminaMax","MaximumStamina"},currentstamina={"MaxStamina","StaminaMax","MaximumStamina"},sprintstamina={"MaxSprintStamina","MaxStamina"},sprintenergy={"MaxSprintEnergy","MaxStamina"},endurance={"MaxEndurance","EnduranceMax"},currentendurance={"MaxEndurance","EnduranceMax"}}
local function norm(n) return n:lower():gsub("[^%w]","") end
local function finite(v) return type(v)=="number" and v==v and v>=0 and v<1e7 end
local function findMax(o,keys)
 if not o then return nil end
 for _,k in ipairs(keys) do
  local a=o:GetAttribute(k)
  if finite(a) and a>0 then return a end
  local v=o:FindFirstChild(k)
  if v and (v:IsA("NumberValue") or v:IsA("IntValue")) and finite(v.Value) and v.Value>0 then return v.Value end
 end
end
local function discoverStamina()
 local roots={me}
 if me.Character then table.insert(roots,me.Character) end
 local found,seen={},{}
 local function add(o,k,v,keys)
  if not finite(v) then return end
  local saved=observed[o] or {}; observed[o]=saved
  local name=k or "__value"
  saved[name]=math.max(saved[name] or 0,v)
  local mx=findMax(o,keys) or findMax(o.Parent,keys) or findMax(me,keys) or findMax(me.Character,keys)
  -- No guessed maximum: use only an explicit maximum or the highest observed value.
  local target=mx or saved[name]
  if target>0 then table.insert(found,{o=o,k=k,max=target,explicit=mx~=nil}) end
 end
 local function inspect(o)
  if seen[o] then return end; seen[o]=true
  for k,v in pairs(o:GetAttributes()) do local keys=maxNames[norm(k)]; if keys then add(o,k,v,keys) end end
  local keys=maxNames[norm(o.Name)]
  if keys and (o:IsA("NumberValue") or o:IsA("IntValue")) then add(o,nil,o.Value,keys) end
 end
 for _,root in ipairs(roots) do
  inspect(root)
  for _,o in ipairs(root:GetDescendants()) do
   if o:IsA("Folder") or o:IsA("Configuration") or o:IsA("Model") or o:IsA("Humanoid") or o:IsA("NumberValue") or o:IsA("IntValue") or o:IsA("LocalScript") or o:IsA("ModuleScript") then inspect(o) end
  end
 end
 tracked=found
end
local hpHum,hpOriginal,hpTarget
local function releaseHP()
 if hpHum and hpHum.Parent and hpOriginal then
  pcall(function()
   if hpHum.MaxHealth==hpTarget then
    local current=hpHum.Health
    hpHum.MaxHealth=hpOriginal
    if current>0 then hpHum.Health=math.min(current,hpOriginal) end
   end
  end)
 end
 hpHum,hpOriginal,hpTarget=nil,nil,nil
end
local nextScan=0
staminaBtn=button("Бег без усталости • ВЫКЛ",function(b)
 staminaOn=not staminaOn; nextScan=0
 if staminaOn then
  discoverStamina()
  status.Text=#tracked>0 and "Найдены локальные поля выносливости" or "Поля не найдены: включи бег и проверь"
 else tracked={}; b.Text="Бег без усталости • ВЫКЛ" end
 b.TextColor3=staminaOn and accent or C(224,231,245)
end)
hpBtn=button("HP ∞ • ВЫКЛ",function(b)
 hpOn=not hpOn
 if not hpOn then releaseHP() end
 b.Text=hpOn and "HP ∞ • локальный тест" or "HP ∞ • ВЫКЛ"
 b.TextColor3=hpOn and accent or C(224,231,245)
 if hpOn then status.Text="HP ∞ на клиенте; сервер может отклонить" end
end)
bind(me.CharacterRemoving,function() releaseHP(); tracked={}; nextScan=0 end)
bind(me.CharacterAdded,function() nextScan=0 end)
task.spawn(function()
 local nextStatus=0
 while alive do
  if staminaOn then
   if os.clock()>=nextScan then nextScan=os.clock()+4; pcall(discoverStamina) end
   local valid=0
   for _,x in ipairs(tracked) do
    if x.o.Parent then
     local ok=pcall(function()
      if x.k then
       local v=x.o:GetAttribute(x.k)
       if type(v)=="number" and v<x.max then x.o:SetAttribute(x.k,x.max) end
      elseif x.o.Value<x.max then x.o.Value=x.max end
     end)
     if ok then valid=valid+1 end
    end
   end
   if os.clock()>=nextStatus then staminaBtn.Text=valid>0 and ("Бег • "..valid.." лок. полей") or "Стамина • не найдена"; nextStatus=os.clock()+1 end
  end
  if hpOn then
   local ch=me.Character
   local hum=ch and ch:FindFirstChildOfClass("Humanoid")
   if hum and hum.Health>0 then
    if hum~=hpHum then
     releaseHP()
     hpHum=hum; hpOriginal=hum.MaxHealth
     -- Infinity may be clamped by the engine. A large finite fallback avoids NaN arithmetic.
     local ok=pcall(function() hum.MaxHealth=math.huge end)
     if not ok or hum.MaxHealth<1e8 then pcall(function() hum.MaxHealth=1e9 end) end
     hpTarget=hum.MaxHealth
    end
    if hum.MaxHealth~=hpTarget then
     hpBtn.Text="HP ∞ • сброс игрой"
    elseif hpTarget and hpTarget>=1e8 then
     pcall(function() if hum.Health<hpTarget then hum.Health=hpTarget end end)
     hpBtn.Text="HP ∞ • локально"
    else hpBtn.Text="HP ∞ • отклонено" end
   end
  end
  task.wait((staminaOn or hpOn) and .1 or .5)
 end
end)
-- Auto-run and fall protection are independent of the stamina/HP fields.
local RunService=game:GetService("RunService")
local autoRun,softFall=false,false
local speedTarget=26
local runHum,originalSpeed,lastApplied
local function restoreSpeed()
 if runHum and runHum.Parent and originalSpeed and runHum.WalkSpeed==lastApplied then
  pcall(function() runHum.WalkSpeed=originalSpeed end)
 end
 runHum,originalSpeed,lastApplied=nil,nil,nil
end
local autoBtn=button("Автобег • ВЫКЛ",function(b)
 autoRun=not autoRun
 if not autoRun then restoreSpeed() end
 b.Text=autoRun and "Автобег • ВКЛ" or "Автобег • ВЫКЛ"
 b.TextColor3=autoRun and accent or C(224,231,245)
 status.Text=autoRun and "Скорость движения: "..speedTarget.." (клиент)" or "Автобег выключен"
end)
local speeds={22,26,30,36}; local speedIndex=2
button("Скорость: 26",function(b)
 speedIndex=speedIndex%#speeds+1; speedTarget=speeds[speedIndex]
 b.Text="Скорость: "..speedTarget
end)
local fallBtn=button("Анти-падение • ВЫКЛ",function(b)
 softFall=not softFall
 b.Text=softFall and "Анти-падение • ВКЛ" or "Анти-падение • ВЫКЛ"
 b.TextColor3=softFall and accent or C(224,231,245)
 if softFall then status.Text="Ограничение скорости падения; не гарантия бессмертия" end
end)
bind(me.CharacterRemoving,restoreSpeed)
local elapsed=0
bind(RunService.Heartbeat,function(dt)
 if not alive or (not autoRun and not softFall) then return end
 local ch=me.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not hum or hum.Health<=0 or not root then return end
 if softFall and not hum.SeatPart and hum:GetState()==Enum.HumanoidStateType.Freefall then
  local v=root.AssemblyLinearVelocity
  if v.Y< -24 then root.AssemblyLinearVelocity=Vector3.new(v.X,-24,v.Z) end
 end
 elapsed=elapsed+dt
 if elapsed<.075 then return end
 elapsed=0
 if autoRun then
  if runHum~=hum then restoreSpeed(); runHum=hum; originalSpeed=hum.WalkSpeed end
  local state=hum:GetState()
  local moving=hum.MoveDirection.Magnitude>.05 and not hum.SeatPart and state~=Enum.HumanoidStateType.Swimming and state~=Enum.HumanoidStateType.Climbing and state~=Enum.HumanoidStateType.Physics and state~=Enum.HumanoidStateType.Ragdoll
  if moving then
   if hum.WalkSpeed~=lastApplied and hum.WalkSpeed~=speedTarget then originalSpeed=hum.WalkSpeed end
   if hum.WalkSpeed<speedTarget then hum.WalkSpeed=speedTarget; lastApplied=speedTarget end
  elseif lastApplied and hum.WalkSpeed==lastApplied then hum.WalkSpeed=originalSpeed; lastApplied=nil end
 end
end)
currentGroup="esp"
section("ДОБЫЧА И NPC")
toggle("loot","ESP предметов")
toggle("npc","ESP охраны и NPC")
toggle("distance","Расстояние")
toggle("price","Стоимость")
toggle("rarity","Цвет по стоимости")
local ranges={250,500,1000,2000}; local ri=2
button("Радиус: 500 studs",function(b) ri=ri%#ranges+1; cfg.range=ranges[ri]; b.Text="Радиус: "..cfg.range.." studs" end)
local mins={0,500,1000,1800}; local mi=1
button("Цена: все",function(b) mi=mi%#mins+1; cfg.min=mins[mi]; b.Text=cfg.min==0 and "Цена: все" or ("Цена: от $"..cfg.min) end)
toggle("optimized","Режим оптимизации")
currentGroup="settings"
section("ДИАГНОСТИКА")
local function report(kind)
 local lines={"ECLIPSE CRIMINAL V1", "PlaceId: "..game.PlaceId, "UniverseId: "..game.GameId, "Раздел: "..kind}
 local words=kind=="стелс" and {"sneak","crouch","stealth","noise","detect","footstep","visibility"} or {"equip","gear","shop","buy","unlock","inventory","item"}
 local count=0
 for _,o in ipairs(RS:GetDescendants()) do
  if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") or o:IsA("ModuleScript") then
   local n=o.Name:lower()
   for _,w in ipairs(words) do if n:find(w,1,true) then
    count=count+1
    if count<=100 then table.insert(lines,o.ClassName.." | "..o:GetFullName()) end
    break
   end end
  end
 end
 local ch=me.Character
 for _,o in ipairs({me,ch}) do
  if o then for k,v in pairs(o:GetAttributes()) do
   for _,w in ipairs(words) do if k:lower():find(w,1,true) then table.insert(lines,o.Name.." attr "..k.."="..tostring(v)); break end end
  end end
 end
 if kind=="снаряжение" then
  for _,o in ipairs(me:WaitForChild("Backpack"):GetChildren()) do if o:IsA("Tool") then table.insert(lines,"Backpack | "..o.Name) end end
 end
 table.insert(lines,"Найдено совпадений: "..count)
 local txt=table.concat(lines,"\n")
 print(txt)
 if type(setclipboard)=="function" then local ok=pcall(setclipboard,txt); status.Text=ok and "Диагностика скопирована. Пришли её в чат." or "Диагностика в консоли." else status.Text="Диагностика в консоли Delta." end
end
button("Снаряжение • диагностика",function() report("снаряжение") end)
button("Обновить ESP",function() forceScan=true; status.Text="Запрошено обновление" end)
local function stop()
 if not alive then return end
 restoreSpeed()
 releaseHP()
 alive=false
 for _,c in ipairs(links) do c:Disconnect() end
 clear(); gui:Destroy()
end
env.EclipseCriminalStop=stop
button("Остановить скрипт",stop)
task.spawn(function()
 local last=0
 while alive do
  if cfg.loot or cfg.npc then
   if forceScan or os.clock()-last>(cfg.optimized and 30 or 15) then
    forceScan=false; dirty=false; last=os.clock()
    local ok,e=pcall(rebuild); if not ok then warn("Eclipse scan: "..tostring(e)) end
   end
   if alive then
    local ok,e=pcall(function() refreshPending(); update() end)
    if not ok then warn("Eclipse ESP: "..tostring(e)) end
   end
  end
  task.wait(cfg.optimized and .8 or .3)
 end
end)
section("СТАТУС")
local countLabel=make("TextLabel",body,{Size=UDim2.new(1,-4,0,22),BackgroundTransparency=1,TextColor3=C(170,184,205),TextSize=12,Text="Метки: 0",Font=Enum.Font.Gotham,LayoutOrder=seq+1})
register(countLabel)
showPage("player")
task.spawn(function() while alive do countLabel.Text="Метки: "..lastCount; task.wait(1) end end)
print("ECLIPSE CRIMINAL V1.6 loaded")
