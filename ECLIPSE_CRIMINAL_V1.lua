-- ECLIPSE CRIMINAL V1.2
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
local status=make("TextLabel",panel,{Size=UDim2.new(1,-14,0,30),Position=UDim2.new(0,7,1,-32),BackgroundTransparency=1,TextWrapped=true,Text="Готово • V1.2",TextColor3=C(170,184,205),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left})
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
-- Passive movement-state diagnostics. Does not simulate key presses or modify detection.
local recording=false
local function recordMovement()
 if recording then status.Text="Запись уже идёт"; return end
 recording=true
 local lines={"ECLIPSE CRIMINAL V1.2 movement diagnostic","PlaceId: "..game.PlaceId}
 local start=os.clock()
 local last={}
 local function add(label,val)
  local v=tostring(val)
  if last[label]~=v and #lines<180 then
   last[label]=v
   table.insert(lines,string.format("%.2fs | %s = %s",os.clock()-start,label,v))
  end
 end
 local function inspect(o,label)
  if not o then return end
  for k,v in pairs(o:GetAttributes()) do
   if type(v)=="boolean" or type(v)=="number" then add(label.."."..k,v) end
  end
  for _,d in ipairs(o:GetChildren()) do
   if d:IsA("BoolValue") or d:IsA("NumberValue") or d:IsA("IntValue") then add(label.."."..d.Name,d.Value) end
  end
 end
 task.spawn(function()
  local ok,err=pcall(function()
   for _,o in ipairs(RS:GetDescendants()) do
    if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") or o:IsA("UnreliableRemoteEvent") then
     local n=o.Name:lower()
     if n:find("noise",1,true) or n:find("sneak",1,true) or n:find("crouch",1,true) or n:find("detect",1,true) or n:find("move",1,true) or n:find("sound",1,true) or n:find("step",1,true) or n:find("stealth",1,true) or n:find("sprint",1,true) then
      if #lines<60 then table.insert(lines,o.ClassName.." | "..o:GetFullName()) end
     end
    end
   end
   while alive and os.clock()-start<15 do
    local ch=me.Character
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    inspect(me,"player"); inspect(ch,"character"); inspect(hum,"humanoid")
    if hum then add("Humanoid.State",hum:GetState().Name); add("Humanoid.WalkSpeed",hum.WalkSpeed) end
    status.Text="Запись стелса: "..math.max(0,math.ceil(15-(os.clock()-start))).." с"
    task.wait(.25)
   end
  end)
  recording=false
  if not alive then return end
  if not ok then table.insert(lines,"Error: "..tostring(err)) end
  local txt=table.concat(lines,"\n")
  print(txt)
  local copied=type(setclipboard)=="function" and pcall(setclipboard,txt)
  status.Text=copied and "Лог скопирован" or "Лог в консоли Delta"
 end)
end
button("Стелс: запись 15 секунд",recordMovement)
button("NPC: диагностика обнаружения",function() report("стелс") end)
button("Снаряжение • диагностика",function() report("снаряжение") end)
button("Обновить ESP",function() dirty=true; status.Text="Запрошено обновление" end)
local function stop()
 if not alive then return end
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
print("ECLIPSE CRIMINAL V1.2 loaded")
