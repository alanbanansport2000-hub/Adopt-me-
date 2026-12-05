-- ECLIPSE CRIMINAL V1.4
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
local body=make("ScrollingFrame",panel,{Size=UDim2.new(1,-12,1,-71),Position=UDim2.fromOffset(6,38),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.fromOffset(0,0)})
make("UIListLayout",body,{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder})
local status=make("TextLabel",panel,{Size=UDim2.new(1,-14,0,30),Position=UDim2.new(0,7,1,-32),BackgroundTransparency=1,TextWrapped=true,Text="Готово • V1.4",TextColor3=C(170,184,205),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left})
local seq=0
local function button(text,fn)
 seq=seq+1
 local b=make("TextButton",body,{Size=UDim2.new(1,-4,0,29),BackgroundColor3=C(32,40,55),TextColor3=C(224,231,245),Font=Enum.Font.GothamMedium,TextSize=12,Text=text,LayoutOrder=seq})
 corner(b)
 bind(b.Activated,function() local ok,e=pcall(fn,b); if not ok then status.Text="Ошибка: "..tostring(e):sub(1,90) end end)
 return b
end
local function section(t)
 seq=seq+1
 make("TextLabel",body,{Size=UDim2.new(1,-4,0,18),BackgroundTransparency=1,Text=t,TextColor3=accent,Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=seq})
end
local collapsed=false
bind(mini.Activated,function()
 collapsed=not collapsed
 body.Visible=not collapsed; status.Visible=not collapsed
 panel.Size=UDim2.fromOffset(236,collapsed and 38 or 272)
 mini.Text=collapsed and "+" or "—"
end)
local drag,origin,start
bind(head.InputBegan,function(i)
 if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=i; origin=i.Position; start=panel.Position end
end)
bind(UIS.InputChanged,function(i)
 if drag and (i==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
 local d=i.Position-origin; panel.Position=UDim2.new(start.X.Scale,start.X.Offset+d.X,start.Y.Scale,start.Y.Offset+d.Y)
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
 local v=value(o)
 local parent=o.Parent
 local inLoot=false
 for _=1,5 do
  if not parent or parent==W then break end
  local n=parent.Name:lower()
  if n=="loot" or n=="lootitems" or n=="stealableitems" or n=="valuables" then inLoot=true; break end
  parent=parent.Parent
 end
 if inLoot and (v~=nil or o:IsA("Model")) then return true end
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
 if (o:IsA("Model") or o:IsA("BasePart") or o:IsA("ProximityPrompt") or o:IsA("ValueBase")) and (cfg.loot or cfg.npc) then dirty=true end
end)
local lastCount=0
local function update()
 if not cfg.loot and not cfg.npc then clear(); lastCount=0; return end
 local ch=me.Character; local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not root then clear(); return end
 local rows={}
 for o,k in pairs(candidates) do
  if not o:IsDescendantOf(W) then candidates[o]=nil
  elseif (k and cfg.npc) or (not k and cfg.loot and not isCharacter(o)) then
   local p=part(o)
   if p then
    local d=(root.Position-p.Position).Magnitude
    local v=not k and value(o) or nil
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
  dirty=true
  if not cfg.loot and not cfg.npc then clear(); lastCount=0 end
 end)
 b.Text=title.."  •  "..(cfg[key] and "ВКЛ" or "ВЫКЛ")
 b.TextColor3=cfg[key] and accent or C(224,231,245)
end
section("ПЕРСОНАЖ • ТЕСТ")
local staminaOn,hpOn=false,false
local staminaBtn,hpBtn
local tracked={}
local maxNames={stamina={"MaxStamina","StaminaMax","MaximumStamina"},currentstamina={"MaxStamina","StaminaMax","MaximumStamina"},sprintstamina={"MaxSprintStamina","MaxStamina"},endurance={"MaxEndurance","EnduranceMax"},energy={"MaxEnergy","EnergyMax"}}
local function normalize(n) return n:lower():gsub("[^%w]","") end
local function findMax(o,keys)
 if not o then return nil end
 for _,k in ipairs(keys) do
  local a=o:GetAttribute(k)
  if type(a)=="number" and a>0 and a<1e7 then return a end
  local v=o:FindFirstChild(k)
  if v and (v:IsA("NumberValue") or v:IsA("IntValue")) and v.Value>0 and v.Value<1e7 then return v.Value end
 end
end
local function discoverStamina()
 local ch=me.Character
 local roots={me}
 if ch then table.insert(roots,ch) end
 local ps=me:FindFirstChild("PlayerScripts"); if ps then table.insert(roots,ps) end
 local found={}
 local seen={}
 local function inspect(o)
  if seen[o] then return end
  seen[o]=true
  for k,v in pairs(o:GetAttributes()) do
   local keys=maxNames[normalize(k)]
   if keys and type(v)=="number" then
    local mx=findMax(o,keys) or findMax(o.Parent,keys)
    if mx then table.insert(found,{o=o,k=k,max=mx}) end
   end
  end
  local keys=maxNames[normalize(o.Name)]
  if keys and (o:IsA("NumberValue") or o:IsA("IntValue")) then
   local mx=findMax(o.Parent,keys)
   if mx then table.insert(found,{o=o,max=mx}) end
  end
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
    local ratio=math.clamp(hpHum.Health/math.max(1,hpTarget),0,1)
    hpHum.MaxHealth=hpOriginal
    if hpHum.Health>0 then hpHum.Health=hpOriginal*ratio end
   end
  end)
 end
 hpHum,hpOriginal,hpTarget=nil,nil,nil
end
staminaBtn=button("Бег без усталости • ВЫКЛ",function(b)
 staminaOn=not staminaOn
 if staminaOn then
  discoverStamina()
  b.Text=#tracked>0 and "Выносливость • тест ВКЛ" or "Выносливость • поиск..."
  status.Text=#tracked>0 and ("Найдено полей: "..#tracked.." (клиент)") or "Поля не найдены; сервер не проверен"
 else tracked={}; b.Text="Бег без усталости • ВЫКЛ" end
 b.TextColor3=staminaOn and accent or C(224,231,245)
end)
hpBtn=button("Здоровье ×2 • ВЫКЛ",function(b)
 hpOn=not hpOn
 if not hpOn then releaseHP() end
 b.Text=hpOn and "Здоровье ×2 • тест ВКЛ" or "Здоровье ×2 • ВЫКЛ"
 b.TextColor3=hpOn and accent or C(224,231,245)
 if hpOn then status.Text="Изменение HP на клиенте; сервер не проверен" end
end)
bind(me.CharacterRemoving,function()
 releaseHP()
 tracked={}
end)
task.spawn(function()
 local nextScan=0
 while alive do
  if staminaOn then
   if os.clock()>=nextScan then
    nextScan=os.clock()+3
    pcall(discoverStamina)
    staminaBtn.Text=#tracked>0 and ("Выносливость • "..#tracked.." полей") or "Выносливость • нет полей"
   end
   for _,x in ipairs(tracked) do
    if x.o.Parent then pcall(function()
     if x.k then
      local v=x.o:GetAttribute(x.k)
      if type(v)=="number" and v<x.max then x.o:SetAttribute(x.k,x.max) end
     elseif x.o.Value<x.max then x.o.Value=x.max end
    end) end
   end
  end
  if hpOn then
   local ch=me.Character
   local hum=ch and ch:FindFirstChildOfClass("Humanoid")
   if hum and hum.Health>0 and hum~=hpHum then
    releaseHP()
    hpHum=hum; hpOriginal=hum.MaxHealth; hpTarget=hpOriginal*2
    local ratio=hum.Health/math.max(1,hpOriginal)
    local ok=pcall(function() hum.MaxHealth=hpTarget; hum.Health=math.min(hpTarget,hpTarget*ratio) end)
    hpBtn.Text=ok and ("HP ×2 • "..math.floor(hum.MaxHealth).." (лок.)") or "HP ×2 • ошибка"
   elseif hum and hum==hpHum and hum.MaxHealth~=hpTarget then
    hpBtn.Text="HP ×2 • сброшено игрой"
   end
  end
  task.wait(.2)
 end
end)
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
button("Обновить ESP",function() dirty=true; status.Text="Запрошено обновление" end)
local function stop()
 if not alive then return end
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
   if dirty or os.clock()-last>10 then
    dirty=false; last=os.clock()
    local ok,e=pcall(rebuild); if not ok then warn("Eclipse scan: "..tostring(e)) end
   end
   if alive then
    local ok,e=pcall(update)
    if not ok then warn("Eclipse ESP: "..tostring(e)) end
   end
  end
  task.wait(cfg.optimized and .8 or .3)
 end
end)
section("СТАТУС")
local countLabel=make("TextLabel",body,{Size=UDim2.new(1,-4,0,22),BackgroundTransparency=1,TextColor3=C(170,184,205),TextSize=12,Text="Метки: 0",Font=Enum.Font.Gotham,LayoutOrder=seq+1})
task.spawn(function() while alive do countLabel.Text="Метки: "..lastCount; task.wait(1) end end)
print("ECLIPSE CRIMINAL V1.4 loaded")
