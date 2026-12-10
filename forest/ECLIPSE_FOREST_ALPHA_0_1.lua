-- ECLIPSE FOREST | 0.28.0-ALPHA | standalone, no key UI
-- Independent implementation. Game object names are hypotheses from public references.
-- No external loaders, credential handling or automatic telemetry transmission.
local VERSION = "0.28.0-ALPHA"
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local CollectionService=game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.EclipseForest and env.EclipseForest.stop then pcall(env.EclipseForest.stop) end
local state = {alive=true, started=os.clock(), errors=0, events={}, metrics={}, cache={}, marks={}, conns={}, cfg={chest=false,resource=false,food=false,enemy=false,child=false,tree=false,rare=false,light=false,pickup=false,chop=false,lootWood=true,lootFood=true,lootFuel=true,lootScrap=true,lootRare=true,lootOther=false,foodFarm=false,scrapFarm=false,fuelFarm=false,other=false,lowLag=true,range=1200,radius=1200}, fps=0, scanCount=0, busy=false, lastNotice=0}
env.EclipseForest = state
state.cfg.autoEat=false;state.cfg.autoHeal=false;state.cfg.autoFire=false;state.cfg.autoCook=false;state.cfg.optimize=false;state.cfg.rarityESP=false;state.cfg.recover=true;state.cfg.eatAt=70;state.cfg.healAt=70;state.cfg.fireAt=30
state.survival={busy=false,eaten=0,healed=0,fueled=0,cooked=0,cookDelivered=0,fuelDelivered=0,status="ожидание",hunger=-1,health=-1,fire=-1,errors=0}
state.perf={fpsMin=0,fpsAvg=0,itemsPerMin=0,frames=0,recoveries=0};state.recovery={}
state.stop=function() state.alive=false;for _,connection in ipairs(state.conns) do pcall(function() connection:Disconnect() end) end;if state.gui then pcall(function() state.gui:Destroy() end) end end
local C = {base=Color3.fromRGB(17,20,31),panel=Color3.fromRGB(28,34,49),ink=Color3.fromRGB(232,239,252),muted=Color3.fromRGB(150,163,190),accent=Color3.fromRGB(106,118,255),green=Color3.fromRGB(73,211,158),red=Color3.fromRGB(255,102,113)}
local cats = {chest=Color3.fromRGB(250,190,64),resource=Color3.fromRGB(105,210,244),food=Color3.fromRGB(126,227,107),enemy=C.red,child=Color3.fromRGB(236,125,245),tree=Color3.fromRGB(92,181,115),rare=Color3.fromRGB(180,141,255),other=Color3.fromRGB(220,220,220)}
local names = {
 resource={"log","coal","fuel canister","oil barrel","bolt","sheet metal","tyre","broken fan","old radio","old car engine","scrap","washing machine"},
 food={"apple","berry","carrot","steak","morsel","raw meat","cooked meat","cake","chilli","sandwich"},
 enemy={"wolf","alpha wolf","bear","polar bear","cultist","crossbow cultist","deer"},
 rare={"diamond","cultist gem","good sack","good axe","rifle","revolver","medkit","bandage","riot shield","strong axe","tactical shotgun"}
}
local function contains(s,t) return string.find(s,t,1,true) ~= nil end
local itemContainerNames={items=true,droppeditems=true,worlditems=true,looseitems=true,spawneditems=true,lootitems=true,grounditems=true,physicalitems=true,interactableitems=true,pickupitems=true,collectibleitems=true}
local function itemContainer(o)
 return o and o:IsA("Folder") and itemContainerNames[o.Name:lower():gsub("[%s_%-]","")]==true
end
local function inItemFolder(o,items)
 local p=o.Parent
 while p and p~=workspace do
  if p==items or itemContainer(p) then return true end
  if not p:IsA("Folder") then return false end
  p=p.Parent
 end
 return false
end
state.itemFolders=setmetatable({},{__mode="k"})
state.treeParts=setmetatable({},{__mode="k"})
state.treeNamed=function(o)
 local n=o.Name:lower()
 if contains(n,"stump") or contains(n,"log") or contains(n,"sapling") or contains(n,"fallen") then return false end
 return contains(n,"tree") or contains(n,"pine") or contains(n,"spruce") or contains(n,"oak") or contains(n,"birch") or contains(n,"redwood")
end
state.treePart=function(o)
 if not o:IsA("Model") then return nil end
 local named=state.treeNamed(o)
 if not named and o:GetAttribute("Resource")==nil then return nil end
 local cached=state.treeParts[o]
 if cached and cached:IsDescendantOf(o) then return cached end
 local p=o:FindFirstChild("Trunk",true) or o:FindFirstChild("TreeTrunk",true) or o:FindFirstChild("MainTrunk",true)
 if p and not p:IsA("BasePart") then p=p:FindFirstChildWhichIsA("BasePart",true) end
 if not p and named then
  for _,v in ipairs(o:GetDescendants()) do
   if v:IsA("BasePart") and contains(v.Name:lower(),"trunk") then p=v;break end
  end
 end
 if not p and named and (o:GetAttribute("Health")~=nil or o:GetAttribute("HP")~=nil or o:GetAttribute("MaxHealth")~=nil or o:FindFirstChild("Health")) then p=o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true) end
 if p then state.treeParts[o]=p end
 return p
end
local function classify(obj)
 if not (obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("Tool")) then return nil end
 if obj:IsA("Model") and Players:GetPlayerFromCharacter(obj) then return nil end
 local n=string.lower(obj.Name)
 if contains(n,"lost child") or contains(n,"missing child") then return "child" end
 if contains(n,"chest") then return "chest" end
 if obj:IsA("Model") and state.treePart(obj) and not inItemFolder(obj,workspace:FindFirstChild("Items")) then return "tree" end
 for _,cat in ipairs({"rare","enemy","food","resource"}) do
  for _,v in ipairs(names[cat]) do if n==v then return cat end end
 end
 local items=workspace:FindFirstChild("Items")
 if inItemFolder(obj,items) then
  if obj:GetAttribute("Food") or obj:GetAttribute("HungerRestore") or contains(n,"berry") or contains(n,"berries") or contains(n,"meat") or contains(n,"morsel") or contains(n,"steak") or contains(n,"stew") or contains(n,"fish") or contains(n,"cake") or contains(n,"sandwich") or n=="pumpkin" or n=="corn" then return "food" end
  if contains(n,"gem") or contains(n,"diamond") or contains(n,"ammo") or contains(n,"pelt") or contains(n,"sack") or contains(n,"axe") or contains(n,"medkit") or contains(n,"bandage") or contains(n,"rifle") then return "rare" end
  if obj:GetAttribute("BurnFuel") or obj:GetAttribute("ScrapValue") or obj:GetAttribute("Scrap") or contains(n,"log") or contains(n,"scrap") or contains(n,"broken") or contains(n,"fuel") or contains(n,"wood") or n=="chair" then return "resource" end
  return "other"
 end
 return nil
end
local function part(obj)
 if obj:IsA("BasePart") then return obj end
 local p=(obj:IsA("Model") and obj.PrimaryPart) or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Trunk")
 if p and p:IsA("BasePart") then return p end
 return obj:FindFirstChildWhichIsA("BasePart",true)
end
local function root()
 return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local function new(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent
 return o
end
local function round(o,r) new("UICorner",o,{CornerRadius=UDim.new(0,r or 10)}) end
local function event(kind,msg)
 local s=tostring(msg):sub(1,260)
 table.insert(state.events,{t=math.floor(os.clock()-state.started),kind=kind,message=s})
 if #state.events>100 then table.remove(state.events,1) end
end
local notify
local function metric(name)
 local m=state.metrics[name]
 if not m then m={calls=0,ok=0,errors=0,skipped=0,total_ms=0,max_ms=0};state.metrics[name]=m end
 return m
end
local function guard(name,fn)
 local t=os.clock(); local m=metric(name);m.calls=m.calls+1
 local ok,res=xpcall(fn,function(e) return tostring(e) end)
 local ms=math.floor((os.clock()-t)*1000+.5);m.total_ms=m.total_ms+ms;m.max_ms=math.max(m.max_ms,ms)
 if not ok then
  m.errors=m.errors+1;state.errors=state.errors+1;event("ERROR",name..": "..res)
  if state.alive and notify and os.clock()-state.lastNotice>2 then state.lastNotice=os.clock();notify("Ошибка: "..name,C.red) end
 elseif res==false then m.skipped=m.skipped+1
 else m.ok=m.ok+1 end
 return ok,res
end
local function connect(signal,fn)
 local c=signal:Connect(fn);table.insert(state.conns,c);return c
end
local parent=player:WaitForChild("PlayerGui")
if type(gethui)=="function" then local ok,p=pcall(gethui);if ok and p then parent=p end end
local oldGui=parent:FindFirstChild("EclipseForest");if oldGui then oldGui:Destroy() end
local gui=new("ScreenGui",parent,{Name="EclipseForest",ResetOnSpawn=false,IgnoreGuiInset=false,DisplayOrder=80})
state.gui=gui
local panel=new("Frame",gui,{BackgroundColor3=C.base,BorderSizePixel=0,Size=UDim2.fromOffset(330,420),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),ClipsDescendants=true});round(panel,14)
new("UIStroke",panel,{Color=C.accent,Transparency=.55,Thickness=1})
local scale=new("UIScale",panel,{Scale=1})
local function fit()
 local cam=workspace.CurrentCamera
 if cam then local v=cam.ViewportSize;scale.Scale=math.min(1,math.max(.25,math.min((v.X-20)/330,(v.Y-20)/420))) end
end
fit()
local function label(p,text,size,pos,sz,col)
 return new("TextLabel",p,{BackgroundTransparency=1,Text=text,TextColor3=col or C.ink,TextSize=size,Font=Enum.Font.GothamMedium,Position=pos,Size=sz,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(p,text,pos,sz,cb)
 local b=new("TextButton",p,{BackgroundColor3=C.panel,BorderSizePixel=0,Text=text,TextColor3=C.ink,TextSize=12,Font=Enum.Font.GothamMedium,Position=pos,Size=sz,AutoButtonColor=true});round(b,8)
 connect(b.Activated,function() if state.alive then guard("ui:"..text,cb) end end);return b
end
local title=label(panel,"ECLIPSE / FOREST",18,UDim2.fromOffset(12,5),UDim2.fromOffset(230,27))
label(panel,"99 NIGHTS  •  "..VERSION,10,UDim2.fromOffset(13,32),UDim2.fromOffset(230,15),C.muted)
button(panel,"—",UDim2.fromOffset(290,9),UDim2.fromOffset(30,30),function() panel.Visible=false end)
local orb=button(gui,"E",UDim2.new(0,10,.5,-21),UDim2.fromOffset(42,42),function() panel.Visible=not panel.Visible end);orb.BackgroundColor3=C.accent
local hud=label(panel,"Инициализация",11,UDim2.fromOffset(12,50),UDim2.fromOffset(310,17),C.green)
local bar=new("Frame",panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(10,73),Size=UDim2.fromOffset(310,30)})
local content=new("Frame",panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(10,108),Size=UDim2.fromOffset(310,272)})
local pages,tabButtons={},{}
local function tab(name,x)
 local page=new("ScrollingFrame",content,{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.None,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollingEnabled=true,Active=true,ClipsDescendants=true,ScrollBarThickness=5,Visible=false})
 local layout=new("UIListLayout",page,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
 local function updateCanvas()
  if not state.alive or not page.Parent then return end
  local h=0;local count=0
  for _,child in ipairs(page:GetChildren()) do
   if child:IsA("GuiObject") and child.Visible then h=h+child.Size.Y.Offset+child.Size.Y.Scale*page.AbsoluteSize.Y;count=count+1 end
  end
  page.CanvasSize=UDim2.fromOffset(0,h+math.max(0,count-1)*5+12)
 end
 connect(page.ChildAdded,function() task.defer(updateCanvas) end)
 connect(page.ChildRemoved,function() task.defer(updateCanvas) end)
 task.defer(updateCanvas)
 connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"),updateCanvas)
 connect(page:GetPropertyChangedSignal("Visible"),function() if page.Visible then task.defer(updateCanvas) end end)
 pages[name]=page
 tabButtons[name]=button(bar,name,UDim2.fromOffset(x,0),UDim2.fromOffset(74,29),function()
  for k,v in pairs(pages) do v.Visible=k==name;tabButtons[k].BackgroundColor3=k==name and C.accent or C.panel end
 end)
 return page
end
local esp=tab("ESP",0);local farm=tab("Автофарм",78);local bringPage=tab("Притяг",156);local diag=tab("Логи",234)
pages["ESP"].Visible=true;tabButtons["ESP"].BackgroundColor3=C.accent
local order=0
local function row(p,txt,cb)
 order=order+1;local b=button(p,txt,UDim2.new(),UDim2.new(1,-4,0,31),cb);b.LayoutOrder=order;return b
end
local function statusRow(p,txt)
 order=order+1;local l=label(p,txt,11,UDim2.new(),UDim2.new(1,-4,0,22),C.muted);l.LayoutOrder=order;return l
end
local togglePainters={}
local function toggle(p,key,txt)
 local b
 local function paint() b.Text=txt.."  ·  "..(state.cfg[key] and "ВКЛ" or "ВЫКЛ");b.BackgroundColor3=state.cfg[key] and Color3.fromRGB(44,100,86) or C.panel end
 b=row(p,txt,function() state.cfg[key]=not state.cfg[key];event("toggle",key.."="..tostring(state.cfg[key]));paint() end);togglePainters[key]=paint;paint()
end
local function groupToggle(p,txt,keys)
 local b
 local function enabled() for _,k in ipairs(keys) do if not state.cfg[k] then return false end end;return true end
 local function paint() local on=enabled();b.Text=txt.." · "..(on and "ВКЛ" or "ВЫКЛ");b.BackgroundColor3=on and Color3.fromRGB(44,100,86) or C.panel end
 b=row(p,txt,function() local on=not enabled();for _,k in ipairs(keys) do state.cfg[k]=on end;paint() end);togglePainters[txt]=paint;paint()
end
groupToggle(esp,"Все предметы",{"chest","rare","resource","food","other"})
toggle(esp,"enemy","Враги")
toggle(esp,"child","Пропавшие дети")
toggle(esp,"tree","Деревья")
toggle(esp,"lowLag","Облегчённый ESP")
toggle(esp,"rarityESP","ESP по редкости сундуков")
toggle(esp,"optimize","Режим оптимизации FPS")
local espStatus=statusRow(esp,"Радиус ESP: 1200")
local originalLight
local function restoreLight()
 if originalLight then for k,v in pairs(originalLight) do pcall(function() Lighting[k]=v end) end;originalLight=nil end
end
local lightBtn
lightBtn=row(esp,"Полная яркость · ВЫКЛ",function()
 state.cfg.light=not state.cfg.light
 if state.cfg.light then
  originalLight={Brightness=Lighting.Brightness,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,FogEnd=Lighting.FogEnd}
  Lighting.Brightness=3;Lighting.Ambient=Color3.fromRGB(180,180,180);Lighting.OutdoorAmbient=Color3.fromRGB(180,180,180);Lighting.FogEnd=100000
 else restoreLight() end
 lightBtn.Text="Полная яркость · "..(state.cfg.light and "ВКЛ" or "ВЫКЛ")
end)
toggle(farm,"chop","Автофарм деревьев и мебели")
toggle(farm,"scrapFarm","Автофарм металла")
toggle(farm,"foodFarm","Автофарм еды")
toggle(farm,"fuelFarm","Автофарм топлива")
toggle(farm,"pickup","Автофарм всех ресурсов")
local manualUnloadAction
row(farm,"РАЗГРУЗИТЬ СЕЙЧАС",function() if manualUnloadAction then manualUnloadAction() end end)
statusRow(farm,"— ВЫЖИВАНИЕ —")
toggle(farm,"autoEat","Автоеда • сытость ≤70%")
toggle(farm,"autoHeal","Автолечение • HP ≤70%")
toggle(farm,"autoFire","Автокостёр • топливо ≤30%")
toggle(farm,"autoCook","Автоготовка мяса")
state.survivalLabel=statusRow(farm,"Выживание: выключено")
state.survivalVitals=statusRow(farm,"Голод: — • HP: — • Огонь: —")
local bringAction
local bringModes={{key="All",name="Всё",w=54},{key="Wood",name="Дрова",w=65},{key="Food",name="Еда",w=56},{key="Fuel",name="Топливо",w=78},{key="Scrap",name="Металл",w=74},{key="Rare",name="Ценности",w=88},{key="Other",name="Другое",w=73}}
state.cfg.bringFilters={All=true}
state.cfg.bringRadius=0 -- 0 = all loaded map items, no distance cutoff
statusRow(bringPage,"Категории • листай вправо")
order=order+1
local chips=new("ScrollingFrame",bringPage,{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.new(1,-5,0,38),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.None,ScrollingDirection=Enum.ScrollingDirection.X,ScrollingEnabled=true,Active=true,ScrollBarThickness=3,LayoutOrder=order,ClipsDescendants=true})
new("UIListLayout",chips,{FillDirection=Enum.FillDirection.Horizontal,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,5)})
local chipButtons={}
local function paintChips()
 for _,m in ipairs(bringModes) do local b=chipButtons[m.key];if b then local on=state.cfg.bringFilters[m.key]==true;b.BackgroundColor3=on and C.accent or C.panel;b.TextColor3=on and C.ink or C.muted end end
end
for i,m in ipairs(bringModes) do
 local key=m.key
 local b=button(chips,m.name,UDim2.new(),UDim2.fromOffset(m.w,30),function()
  if state.bring and state.bring.active then return false end
  local selected=state.cfg.bringFilters
  if key=="All" then state.cfg.bringFilters={All=true}
  else
   selected.All=nil;selected[key]=not selected[key] or nil
   if next(selected)==nil then selected.All=true end
  end
  paintChips()
 end)
 b.LayoutOrder=i;chipButtons[key]=b
end
do local width=0;for _,mode in ipairs(bringModes) do width=width+mode.w+5 end;chips.CanvasSize=UDim2.fromOffset(width,0) end
paintChips()
local bringRadiusButton
bringRadiusButton=row(bringPage,"Радиус: ВСЯ КАРТА",function()
 if state.bring and state.bring.active then return false end
 local steps={[0]=100,[100]=300,[300]=600,[600]=1200,[1200]=2500,[2500]=5000,[5000]=7500,[7500]=10000,[10000]=0}
 state.cfg.bringRadius=steps[state.cfg.bringRadius] or 0
 bringRadiusButton.Text=state.cfg.bringRadius==0 and "Радиус: ВСЯ КАРТА" or ("Радиус: "..state.cfg.bringRadius.." studs")
end)
local bringButton=row(bringPage,"ПРИТЯНУТЬ ВОКРУГ СЕБЯ",function() if bringAction then bringAction() end end)
bringButton.BackgroundColor3=C.accent
local farmStatus=statusRow(farm,"Мешок: —")
local farmCount=statusRow(farm,"Металл: 0 • Еда: 0")
state.fuelLabel=statusRow(farm,"Топливо собрано: 0")
local woodLabel=statusRow(farm,"Брёвна: 0 • Деревья: 0")
state.furnitureLabel=statusRow(farm,"Мебель собрано: 0")
local treeStatus=statusRow(farm,"Рубка: выключена")
local unloadLabel=statusRow(farm,"Разгрузка: выключена")
local speedLabel=statusRow(farm,"Скорость: —")
statusRow(farm,"Радиус фарма: 1200 studs")
local bringLabel=statusRow(bringPage,"Притягивание: ожидание")
local bringProgress=statusRow(bringPage,"Перемещено: 0 • Пропущено: 0")
state.cfg.wideStream=true
toggle(bringPage,"wideStream","Подгрузка дальних зон")
statusRow(bringPage,"Без кустов • без мешка")
state.chestLabel=statusRow(bringPage,"Посещено сундуков: 0")
state.chestButton=row(bringPage,"ТП К БЛИЖАЙШЕМУ СУНДУКУ",function()
 if state.chestTeleport then state.chestTeleport() else notify("Модуль сундуков ещё загружается",C.muted) end
end)
state.chestButton.BackgroundColor3=C.accent
statusRow(bringPage,"— НАВИГАЦИЯ —")
row(bringPage,"ТП К КОСТРУ",function() if state.navigate then state.navigate("camp") end end)
row(bringPage,"ТП К БЛИЖАЙШЕМУ РЕБЁНКУ",function() if state.navigate then state.navigate("child") end end)
row(bringPage,"ТП К ТОРГОВЦУ",function() if state.navigate then state.navigate("trader") end end)
row(bringPage,"ТП К ЕДЕ",function() if state.navigate then state.navigate("food") end end)
row(bringPage,"ТП К МЕТАЛЛУ",function() if state.navigate then state.navigate("scrap") end end)
row(bringPage,"СОХРАНИТЬ ТОЧКУ",function() if state.savePoint then state.savePoint() end end)
row(bringPage,"ВЕРНУТЬСЯ К ТОЧКЕ",function() if state.navigate then state.navigate("saved") end end)
row(bringPage,"ПРИТЯНУТЬ К КОСТРУ",function() if bringAction then bringAction("camp") end end).BackgroundColor3=C.accent

state.cfg.foodRadius=1200;state.cfg.scrapRadius=1200;state.cfg.treeRadius=1200;state.cfg.lootOther=true
local function register(obj)
 local items=workspace:FindFirstChild("Items")
 if obj:IsA("Folder") then if itemContainer(obj) then state.itemFolders[obj]=true end;return end
 local candidate=obj;local p=obj.Parent
 while p and p~=workspace and not p:IsA("Folder") do
  if p:IsA("Model") or p:IsA("Tool") then candidate=p end;p=p.Parent
 end
 if inItemFolder(candidate,items) then obj=candidate
 elseif candidate:IsA("Model") and state.treeNamed(candidate) and state.treePart(candidate) then obj=candidate end
 local cat=classify(obj)
 if not cat then return end
 if obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") and classify(obj.Parent) then return end
 state.cache[obj]=cat
end
local function unmark(obj)
 local v=state.marks[obj];if v then v.gui:Destroy();if v.hl then v.hl:Destroy() end;state.marks[obj]=nil end
end
local function rescan()
 if state.busy then return false end
 state.busy=true
 local ok,result=xpcall(function()
  local objects=workspace:GetDescendants()
  for i,obj in ipairs(objects) do
   if not state.alive then return false end
   if obj:IsDescendantOf(workspace) then register(obj) end
   if i%160==0 then task.wait() end
  end
  state.scanCount=state.scanCount+1;event("scan","objects="..#objects);return true
 end,function(e) return tostring(e) end)
 state.busy=false
 if not ok then error(result) end
 return result
end
local function nearest(cat,limit)
 local r=root();if not r then return nil end
 local best,d=nil,limit or math.huge
 for o,k in pairs(state.cache) do
  if o.Parent and (not cat or k==cat) then local p=part(o);if p then local distance=(p.Position-r.Position).Magnitude;if distance<d then best,d=o,distance end end end
 end
 return best,d
end
local toast=label(gui,"",12,UDim2.new(1,-260,0,12),UDim2.fromOffset(248,31),C.ink);toast.BackgroundTransparency=.12;toast.BackgroundColor3=C.panel;toast.Visible=false;round(toast,8)
local toastId=0
notify=function(msg,col)
 if not state.alive or not toast.Parent then return end
 toastId=toastId+1;local id=toastId;toast.Text="  "..msg;toast.TextColor3=col or C.ink;toast.Visible=true
 task.delay(3,function() if state.alive and id==toastId then toast.Visible=false end end)
end
-- Each indexed object gets a label; only the nearest 28 get expensive Highlights.
local function mark(o,cat,p,d,wantHighlight)
 local color=cats[cat];local tier=nil
 if state.cfg.rarityESP and cat=="chest" then
  local n=o.Name:lower().." "..tostring(o:GetAttribute("Rarity") or o:GetAttribute("Tier") or ""):lower()
  if contains(n,"legendary") or contains(n,"ruby") or contains(n,"diamond") then tier="легенд.";color=Color3.fromRGB(255,170,45)
  elseif contains(n,"epic") or contains(n,"gold") or contains(n,"purple") then tier="эпич.";color=Color3.fromRGB(194,120,255)
  elseif contains(n,"rare") or contains(n,"iron") or contains(n,"silver") then tier="редк.";color=Color3.fromRGB(86,174,255)
  else tier="неизв.";color=cats.chest end
 end
 local v=state.marks[o]
 if not v then
  local b=new("BillboardGui",gui,{Adornee=p,AlwaysOnTop=true,Size=UDim2.fromOffset(170,24),StudsOffset=Vector3.new(0,2.5,0),MaxDistance=state.cfg.range})
  local t=label(b,"",11,UDim2.new(),UDim2.fromScale(1,1),cats[cat]);t.TextXAlignment=Enum.TextXAlignment.Center;t.TextStrokeTransparency=.25
  v={gui=b,text=t};state.marks[o]=v
 end
 if wantHighlight and not v.hl then
  v.hl=new("Highlight",gui,{Adornee=o,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillColor=color,OutlineColor=color,FillTransparency=.82,OutlineTransparency=.1})
 elseif not wantHighlight and v.hl then v.hl:Destroy();v.hl=nil end
 if v.hl and v.hl.FillColor~=color then v.hl.FillColor=color;v.hl.OutlineColor=color end
 local text=o.Name..(tier and (" · "..tier) or "").."  ["..math.floor(d).."]"
 if v.text.Text~=text then v.text.Text=text end
 if v.text.TextColor3~=color then v.text.TextColor3=color end;v.cat=cat
 if v.gui.Adornee~=p then v.gui.Adornee=p end
end
local espInfo={candidates=0,labels=0,highlights=0,limit=96}
local lastEspScan=0
local function draw()
 local enabled=state.cfg.rarityESP;for k in pairs(cats) do if state.cfg[k] then enabled=true;break end end
 if not enabled then for o in pairs(state.marks) do unmark(o) end;espInfo.candidates=0;espInfo.labels=0;espInfo.highlights=0;return false end
 local r=root();if not r then return false end
 local items=workspace:FindFirstChild("Items")
 if items and os.clock()-lastEspScan>=3 then lastEspScan=os.clock();for _,o in ipairs(items:GetChildren()) do register(o) end end
 local candidates={};local keep={}
 for o,k in pairs(state.cache) do
  if not o:IsDescendantOf(workspace) then state.cache[o]=nil;unmark(o)
  elseif state.cfg[k] or (k=="chest" and state.cfg.rarityESP) then
   local p=part(o)
   if p then local d=(p.Position-r.Position).Magnitude;if d<=state.cfg.range then candidates[#candidates+1]={o=o,k=k,p=p,d=d,priority=(k=="child" or k=="chest" or k=="rare") and 0 or 1} end end
  end
 end
 table.sort(candidates,function(a,b) if a.priority~=b.priority then return a.priority<b.priority end;return a.d<b.d end)
 local limit=(state.cfg.lowLag or state.cfg.optimize) and (state.fps>0 and state.fps<30 and 32 or 72) or math.min(180,#candidates)
 local visible=math.min(limit,#candidates);local hLimit=(state.cfg.lowLag or state.cfg.optimize) and 0 or 24
 for i=1,visible do keep[candidates[i].o]=true end
 -- Remove obsolete labels before allocating new ones.
 for o in pairs(state.marks) do if not keep[o] then unmark(o) end end
 for i=1,visible do
  local v=candidates[i]
  if v.o:IsDescendantOf(workspace) and v.p:IsDescendantOf(workspace) then mark(v.o,v.k,v.p,v.d,i<=hLimit and (v.o:IsA("Model") or v.o:IsA("BasePart"))) end
  if i%48==0 then task.wait();if not state.alive then return false end end
 end
 espInfo.candidates=#candidates;espInfo.labels=visible;espInfo.highlights=math.min(hLimit,visible);espInfo.limit=limit
 return true
end
-- Collection protocol observed in public community scripts; runtime verification required.
local counts={attempts=0,confirmed=0,unconfirmed=0,errors=0,byCategory={},chopAttempts=0,chopObserved=0,woodCollected=0,furnitureCollected=0,treesFelled=0,chopUnconfirmed=0,foodCollected=0,unloaded=0,unloadAttempts=0,unloadFailed=0}
state.loot=counts
local lootStatus,chopStatus="выключен","выключена"
local cooldown=setmetatable({},{__mode="k"})
local treeCooldown=setmetatable({},{__mode="k"})
local pending={}
local bring={active=false,cancel=false,attempted=0,observed=0,unconfirmed=0,skipped=0,errors=0,total=0,status="ожидание",reasons={},filter="All"}
state.bring=bring
local unloading=false
local unloadStatus="выключена"
local dropped=setmetatable({},{__mode="k"})
-- Retain identities for the session, not names or positions: new logs must remain collectible.
local collected=setmetatable({},{__mode="k"});local collectedIds={};local collectedTotal=0
local function stableId(o)
 for _,key in ipairs({"UniqueId","UniqueID","ItemGUID","ItemGuid","GUID","Guid"}) do
  local v=o:GetAttribute(key)
  if type(v)=="string" and #v>=16 then return key..":"..v end
 end
end
local function seenItem(o) local id=stableId(o);return collected[o] or dropped[o] or (id and collectedIds[id]) end
local function remember(o,id) if not collected[o] then collected[o]=true;collectedTotal=collectedTotal+1 end;if id then collectedIds[id]=true end end
local lastKind=""
local blockUntil=0
local unloadBag=nil
local manualUnload=false
local unloadInfo={method="none",candidates={},lastError="",lastResult="",before=0,after=0}
local function remote(n)
 local folder=RS:FindFirstChild("RemoteEvents");return folder and folder:FindFirstChild(n)
end
local scrapNames={["bolt"]=true,["sheet metal"]=true,["metal sheet"]=true,["tire"]=true,["tyre"]=true,["metal chair"]=true,["old radio"]=true,["old car engine"]=true,["washing machine"]=true,["gears"]=true,["ufo junk"]=true,["ufo component"]=true,["ufo scrap"]=true,["cultist experiment"]=true,["cultist prototype"]=true,["broken microwave"]=true,["broken fan"]=true}
local function woodFurniture(o)
 local n=o.Name:lower()
 if scrapNames[n] or contains(n,"metal") or contains(n,"iron") or contains(n,"steel") or contains(n,"scrap") then return false end
 for _,key in ipairs({"ScrapValue","Scrap"}) do local v=o:GetAttribute(key);if v==true or (type(v)=="number" and v>0) then return false end end
 local material=o:GetAttribute("Material") or o:GetAttribute("FurnitureMaterial")
 if type(material)=="string" then
  local m=material:lower()
  if contains(m,"metal") or contains(m,"iron") or contains(m,"steel") then return false end
 end
 if n=="chair" or n=="table" or n=="stool" or n=="bench" or n=="wooden chair" or n=="wooden table" or n=="wooden stool" or n=="wooden bench" or n=="wood chair" or n=="wood table" then return true end
 local furniture=contains(n,"chair") or contains(n,"table") or contains(n,"stool") or contains(n,"bench") or contains(n,"shelf") or contains(n,"cabinet") or contains(n,"dresser") or contains(n,"bookcase") or contains(n,"wardrobe") or contains(n,"bed") or contains(n,"furniture")
 if not furniture then return false end
 if contains(n,"wood") or (type(material)=="string" and contains(material:lower(),"wood")) then return true end
 local p=part(o)
 return p~=nil and (p.Material==Enum.Material.Wood or p.Material==Enum.Material.WoodPlanks)
end
local function itemKind(o)
 local n=o.Name:lower()
 local function positive(key) local v=o:GetAttribute(key);return v==true or (type(v)=="number" and v>0) end
 if n=="log" or n=="wood" or woodFurniture(o) then return "Wood" end
 if positive("BurnFuel") or n=="coal" or n=="fuel canister" or n=="oil barrel" or n=="biofuel" or n=="gas canister" then return "Fuel" end
 if scrapNames[n] or positive("ScrapValue") or positive("Scrap") or contains(n,"scrap") or contains(n,"junk") or contains(n,"broken") or n=="bolt" or n=="sheet metal" or n=="tyre" or n=="old radio" or n=="old car engine" or n=="washing machine" then return "Scrap" end
 if positive("Food") or positive("HungerRestore") or contains(n,"berry") or contains(n,"berries") or contains(n,"meat") or contains(n,"morsel") or contains(n,"steak") or contains(n,"cake") or contains(n,"sandwich") or contains(n,"stew") or contains(n,"fish") or n=="apple" or n=="carrot" or n=="chilli" or n=="chili" or n=="pumpkin" or n=="corn" then return "Food" end
 if contains(n,"gem") or contains(n,"pelt") or contains(n,"diamond") or contains(n,"ammo") or contains(n,"bandage") or contains(n,"medkit") or contains(n,"coin") or classify(o)=="rare" then return "Rare" end
 return "Other"
end
local function sack(allowFull)
 local inv=player:FindFirstChild("Inventory");if not inv then return nil,"нет инвентаря" end
 local best,free,full,fullBag=nil,0,false,nil
 for _,o in ipairs(inv:GetChildren()) do
  local num,cap=o:GetAttribute("NumberItems"),o:GetAttribute("Capacity")
  if type(num)=="number" and type(cap)=="number" and contains(o.Name:lower(),"sack") then
   if cap-num>free then best,free=o,cap-num end
   if cap<=num and cap>0 then full=true;fullBag=fullBag or o end
  end
 end
 if allowFull and fullBag then return fullBag,"полный" end
 if best then return best,tostring(best:GetAttribute("NumberItems")).."/"..tostring(best:GetAttribute("Capacity")) end
 return nil,full and "мешок полный" or "мешок не найден"
end
local function bounded(key,fn)
 if pending[key] then return false,"previous request pending" end
 local call={done=false};pending[key]=call
 task.spawn(function()
  call.ok,call.result=pcall(fn);call.done=true
  if pending[key]==call then pending[key]=nil end
 end)
 local deadline=os.clock()+4
 while state.alive and not call.done and os.clock()<deadline do task.wait(.02) end
 if not call.done then return false,"request timeout; pending" end
 return call.ok,call.result
end
-- Shared category-aware collection queue. Each mode is independently enabled.
local metalQueue={}
local queueFolder=nil
local queueAt=0
local queueOrigin=nil
local queueIndex=1
local metalStats={batchSize=3,maxBatchSize=6,batches=0,lastMs=0,lastConfirmed=0,queue=0}
local function farmActive() return state.cfg.pickup or state.cfg.chop or state.cfg.foodFarm or state.cfg.scrapFarm or state.cfg.fuelFarm end
local function extraFood(o)
 for _,key in ipairs({"Food","HungerRestore","Hunger","FoodValue","HungerValue","Edible","IsFood","Nutrition","RestoreHunger"}) do
  local v=o:GetAttribute(key);if v==true or (type(v)=="number" and v>0) then return true end
 end
 local n=o.Name:lower()
 for _,word in ipairs({"soup","pie","bread","egg","banana","potato","onion","tomato","cookie","pizza","candy","chocolate","mushroom","cooked","sandwich","meal","fruit","vegetable","chili","chilli"}) do if contains(n,word) then return true end end
 return false
end
local function eligibleKind(o,k)
 local n=o.Name:lower()
 if contains(n,"bush") or contains(n,"shrub") or contains(n,"plant") or contains(n,"chest") or contains(n,"lost child") then return false end
 return (state.cfg.pickup and state.cfg["loot"..k]) or (state.cfg.scrapFarm and k=="Scrap") or (state.cfg.fuelFarm and k=="Fuel") or ((state.cfg.foodFarm) and k=="Food") or (state.cfg.chop and k=="Wood")
end
local queueMode=""
local function modeSignature() return tostring(state.cfg.pickup)..tostring(state.cfg.chop)..tostring(state.cfg.foodFarm)..tostring(state.cfg.scrapFarm)..tostring(state.cfg.fuelFarm) end
local function rebuildMetalQueue(items,r)
 metalQueue={};queueFolder=items;queueAt=os.clock();queueOrigin=r.Position;queueIndex=1;queueMode=modeSignature()
 local objects={};local folders={items};local folderIndex=1
 while folderIndex<=#folders do
  local folder=folders[folderIndex];folderIndex=folderIndex+1
  for _,o in ipairs(folder:GetChildren()) do if o:IsA("Folder") then folders[#folders+1]=o else objects[#objects+1]=o end end
 end
 for i,o in ipairs(objects) do
  if i%100==0 then task.wait();if not state.alive or bring.active then return end end
  local k=itemKind(o)
  if state.cfg.foodFarm and k=="Other" and extraFood(o) then k="Food" end
  if (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) and eligibleKind(o,k) and not seenItem(o) and os.clock()>=(cooldown[o] or 0) and (not state.isVegetation or not state.isVegetation(o,true,true)) then
   local p=part(o)
   if p and not p.Anchored and not (p.AssemblyRootPart and p.AssemblyRootPart.Anchored) then
    local d=(p.Position-r.Position).Magnitude
    if d<=state.cfg.scrapRadius then metalQueue[#metalQueue+1]={o=o,d=d,k=k} end
   end
  end
 end
 table.sort(metalQueue,function(a,b) return a.d<b.d end)
 metalStats.queue=#metalQueue
end
local function pickup()
 if state.survival.busy or state.navBusy or pending.consume then return false end
 if not farmActive() then return false end
 if bring.active or (state.chestNav and state.chestNav.busy) or unloading or (manualUnload and unloadBag~=nil) or pending.unload or os.clock()<blockUntil then lootStatus="пауза разгрузки";return false end
 if pending.loot then
  if pending.loot.remaining==0 then pending.loot=nil;event("loot_recover","completed stale batch") else lootStatus="ожидание ответа";task.wait(.06);return false end
 end
 local r=root();if not r then lootStatus="нет персонажа";return false end
 local bag,info=sack();lootStatus=info;if not bag then task.wait(.06);return false end
 local items=workspace:FindFirstChild("Items");if not items then lootStatus="нет workspace.Items";return false end
 local store=remote("RequestBagStoreItem")
 if not store or not store:IsA("RemoteFunction") then lootStatus="API мешка не найден";return false end
 local before,cap=bag:GetAttribute("NumberItems"),bag:GetAttribute("Capacity")
 if type(before)~="number" or type(cap)~="number" or cap<=before then return false end
 if queueFolder~=items or queueMode~=modeSignature() or not queueOrigin or (r.Position-queueOrigin).Magnitude>25 or os.clock()-queueAt>1.5 or (queueIndex>#metalQueue and os.clock()-queueAt>.65) then rebuildMetalQueue(items,r) end
 if not state.alive or bring.active or not farmActive() or state.survival.busy or state.navBusy or pending.consume or unloading or pending.unload then queueAt=0;return false end
 local batch={};local maxBatch=math.min(metalStats.batchSize,cap-before)
 while #batch<maxBatch and queueIndex<=#metalQueue do
  local target=metalQueue[queueIndex];local o=target.o;queueIndex=queueIndex+1
  local p=inItemFolder(o,items) and part(o)
  if p and not p.Anchored and not (p.AssemblyRootPart and p.AssemblyRootPart.Anchored) and eligibleKind(o,target.k) and (p.Position-r.Position).Magnitude<=state.cfg.scrapRadius and not seenItem(o) and os.clock()>=(cooldown[o] or 0) then
   batch[#batch+1]={o=o,id=stableId(o),name=o.Name,kind=target.k,furniture=target.k=="Wood" and woodFurniture(o),done=false}
   cooldown[o]=os.clock()+3
  end
 end
 if #batch==0 then lootStatus=info.." | нет ресурсов";task.wait(.08);return false end
 local started=os.clock();metalStats.batches=metalStats.batches+1
 local marker={remaining=#batch};pending.loot=marker
 lootStatus=info.." | пакет "..#batch
 for _,entry in ipairs(batch) do
  counts.attempts=counts.attempts+1
  task.spawn(function()
   entry.ok,entry.result=pcall(function() if not state.alive or not inItemFolder(entry.o,items) or not bag.Parent then return false end;return store:InvokeServer(bag,entry.o) end)
   entry.done=true;marker.remaining=marker.remaining-1
   if marker.remaining==0 and marker.timedOut and pending.loot==marker then local current=bag:GetAttribute("NumberItems");if type(current)=="number" then event("loot_late","bag delta="..math.max(0,current-before)) end;pending.loot=nil end
  end)
 end
 local deadline=os.clock()+4
 while state.alive and marker.remaining>0 and os.clock()<deadline do RunService.Heartbeat:Wait() end
 if marker.remaining>0 then
  marker.timedOut=true;metalStats.batchSize=1;counts.errors=counts.errors+1
  event("loot_timeout","pending="..marker.remaining);return false
 end
 -- Confirm the group by the actual bag count; don't credit failed requests.
 if not state.alive then if pending.loot==marker then pending.loot=nil end;return false end
 local after=bag:GetAttribute("NumberItems")
 local settle=os.clock()+.6
 while state.alive and type(after)=="number" and after<before+#batch and os.clock()<settle do
  local allGone=true
  for _,e in ipairs(batch) do if e.ok and inItemFolder(e.o,items) then allGone=false;break end end
  if after>before and allGone then break end
  RunService.Heartbeat:Wait();after=bag:GetAttribute("NumberItems")
 end
 local delta=type(after)=="number" and math.clamp(after-before,0,#batch) or 0
 local credited=0
 -- Prefer objects that actually left the world; never blindly count each RPC.
 for _,entry in ipairs(batch) do
  if credited<delta and entry.ok and not inItemFolder(entry.o,items) then
   remember(entry.o,entry.id);credited=credited+1;entry.confirmed=true
  end
 end
 for _,entry in ipairs(batch) do
  if credited<delta and entry.ok and not entry.confirmed and entry.result==true then
   remember(entry.o,entry.id);credited=credited+1;entry.confirmed=true
  end
 end
 for _,entry in ipairs(batch) do
  if not entry.ok then counts.errors=counts.errors+1;cooldown[entry.o]=os.clock()+5;event("loot_error",entry.name..": "..tostring(entry.result):sub(1,90))
  elseif not entry.confirmed then counts.unconfirmed=counts.unconfirmed+1;cooldown[entry.o]=os.clock()+4 end
 end
 counts.confirmed=counts.confirmed+delta
 for _,entry in ipairs(batch) do
  if entry.confirmed then
   local k=entry.kind;counts.byCategory[k]=(counts.byCategory[k] or 0)+1
   if k=="Food" then counts.foodCollected=counts.foodCollected+1 elseif k=="Wood" then if entry.furniture then counts.furnitureCollected=counts.furnitureCollected+1 else counts.woodCollected=counts.woodCollected+1 end end
  end
 end
 if delta>credited then counts.byCategory.Unknown=(counts.byCategory.Unknown or 0)+delta-credited end
 metalStats.lastConfirmed=delta;metalStats.lastMs=math.floor((os.clock()-started)*1000+.5)
 if delta==#batch then metalStats.batchSize=math.min(metalStats.maxBatchSize,metalStats.batchSize+1)
 elseif delta<#batch then metalStats.batchSize=math.max(1,metalStats.batchSize-1) end
 event("farm_batch",string.format("confirmed=%d/%d in %dms; identified=%d",delta,#batch,metalStats.lastMs,credited))
 if pending.loot==marker then pending.loot=nil end
 return delta>0
end
local handler,handlerTried,handlerPending
local nextHandler=0
local nextEquip=0
local toolRank={["old axe"]=1,["good axe"]=2,["strong axe"]=3,["chainsaw"]=4,["admin axe"]=5}
local function toolName(o) return tostring(o:GetAttribute("ToolName") or o.Name):lower() end
local function findAxe()
 local inv=player:FindFirstChild("Inventory")
 local best,rank,current,currentRank=nil,0,nil,0
 local function score(o)
  local n=toolName(o):gsub("[_%-]"," "):gsub("%s+"," ")
  return toolRank[n] or (contains(n,"chainsaw") and 4 or contains(n,"strong axe") and 3 or contains(n,"good axe") and 2 or contains(n,"axe") and 1 or 0)
 end
 if inv then for _,o in ipairs(inv:GetChildren()) do local v=score(o);if v>rank then best,rank=o,v end end end
 local char=player.Character
 if char then for _,m in ipairs(char:GetChildren()) do
  local original=m:FindFirstChild("OriginalItem")
  local candidate=(original and original:IsA("ObjectValue") and original.Value) or (m:IsA("Tool") and m)
  if candidate then local v=math.max(score(candidate),score(m));if v>currentRank then current,currentRank=candidate,v end end
 end end
 if current and currentRank>=rank then return current,toolName(current),true end
 if best then return best,toolName(best),false end
end
local function getHandler()
 if handler or handlerPending or os.clock()<nextHandler then return handler end
 nextHandler=os.clock()+15
 local ps=player:FindFirstChild("PlayerScripts")
 local m=ps and ps:FindFirstChild("EnemyHandler",true)
 if not m or not m:IsA("ModuleScript") then handlerTried="module missing";return nil end
 handlerPending=true
 task.spawn(function()
  local ok,v=pcall(require,m)
  if ok and type(v)=="table" and type(v.GetHitRegId)=="function" then handler=v;handlerTried="available"
  else handlerTried=ok and "GetHitRegId missing" or tostring(v):sub(1,140) end
  handlerPending=false
 end)
 return nil
end
local treeInfo={found=0,inRange=0,bigFound=0,bigInRange=0,lastTree="",axe="none",equipped=false,handler="not checked",lastResult="",method="",logs=0}
state.treeInfo=treeInfo
local nextScan=0
local trees={}
state.isBigTree=function(o,p)
 local n=o.Name:lower()
 return contains(n,"big") or contains(n,"large") or contains(n,"giant") or contains(n,"huge") or contains(n,"massive") or (p and math.max(p.Size.X,p.Size.Z)>=6) or false
end
local function scanTrees()
 if os.clock()<nextScan then return end
 nextScan=os.clock()+1.25
 local found={}
 for o,k in pairs(state.cache) do
  if k=="tree" and o:IsDescendantOf(workspace) then
   local p=state.treePart(o)
   if p then
    local parent=o.Parent;local nested=false
    while parent and parent~=workspace do
     if state.cache[parent]=="tree" and state.treePart(parent)==p then nested=true;break end
     parent=parent.Parent
    end
    if not nested then found[o]=p end
   end
  end
 end
 trees=found
 local n,b=0,0
 for o,p in pairs(trees) do n=n+1;if state.isBigTree(o,p) then b=b+1 end end
 treeInfo.found=n;treeInfo.bigFound=b
end
local failures=setmetatable({},{__mode="k"})
local function health(o)
 local p=state.treePart(o)
 for _,v in ipairs({"Health","HP","CurrentHealth","HitPoints","CurrentHP"}) do
  local hp=o:GetAttribute(v) or (p and p:GetAttribute(v))
  if type(hp)=="number" then return hp end
  local value=o:FindFirstChild(v) or (p and p:FindFirstChild(v))
  if value and (value:IsA("NumberValue") or value:IsA("IntValue")) then return value.Value end
 end
end
local function chop()
 if state.survival.busy or state.navBusy or pending.consume then return false end
 if not state.cfg.chop then chopStatus="выключено";return false end
 if pending.chop then chopStatus="ожидание ответа";return false end
 if bring.active or (state.chestNav and state.chestNav.busy) or unloading or (manualUnload and unloadBag~=nil) or pending.unload or os.clock()<blockUntil then chopStatus="разгрузка мешка";return false end
 local r=root();if not r then chopStatus="нет персонажа";return false end
 local bag,bagInfo=sack()
 if not bag then chopStatus=bagInfo;return false end
 local axe,n,equipped=findAxe()
 treeInfo.axe=n or "none";treeInfo.equipped=equipped==true
 if not axe then chopStatus="топор не найден";return false end
 if not equipped and os.clock()>=nextEquip then
  nextEquip=os.clock()+1.5
  local eq=remote("EquipItemHandle")
  if eq and eq:IsA("RemoteEvent") then eq:FireServer("FireAllClients",axe);event("axe_equip",n) end
 end
 local dmg=remote("ToolDamageObject")
 if not dmg or not dmg:IsA("RemoteFunction") then chopStatus="ToolDamageObject отсутствует";return false end
 local h=getHandler();treeInfo.handler=handlerTried or (handlerPending and "loading" or "not ready")
 scanTrees()
 local best,dist=nil,math.huge;treeInfo.inRange=0;treeInfo.bigInRange=0
 for o,p in pairs(trees) do
  if o.Parent and p:IsDescendantOf(o) then
   local localPos=p.CFrame:PointToObjectSpace(r.Position)
   local half=p.Size/2
   local closest=Vector3.new(math.clamp(localPos.X,-half.X,half.X),math.clamp(localPos.Y,-half.Y,half.Y),math.clamp(localPos.Z,-half.Z,half.Z))
   local d=(localPos-closest).Magnitude
   local big=state.isBigTree(o,p)
   if d<=state.cfg.treeRadius then
    treeInfo.inRange=treeInfo.inRange+1;if big then treeInfo.bigInRange=treeInfo.bigInRange+1 end
    if d<dist and os.clock()>=(treeCooldown[o] or 0) and (health(o) or 1)>0 then best,dist=o,d end
   end
  end
 end
 if not best then chopStatus="нет доступных деревьев ("..treeInfo.found..")";return false end
 local before=health(best);local name=best.Name;treeInfo.lastTree=name;treeInfo.lastBig=state.isBigTree(best,trees[best]);treeInfo.beforeHP=before
 local mode=h and (failures[best] or 0)<2 and "dynamic" or "compat"
 local id
 if mode=="dynamic" then local ok,v=pcall(h.GetHitRegId);if ok and v~=nil then id=v else mode="compat" end end
 treeInfo.method=mode
 treeCooldown[best]=os.clock()+.18;counts.chopAttempts=counts.chopAttempts+1
 chopStatus=name.." | "..math.floor(dist).." studs"
 local ok,result=bounded("chop",function()
  if mode=="dynamic" then return dmg:InvokeServer(best,axe,id,r.CFrame,true) end
  return dmg:InvokeServer(best,axe,999,r.CFrame)
 end)
 treeInfo.lastResult=tostring(result):sub(1,120)
 if not ok then failures[best]=(failures[best] or 0)+1;treeCooldown[best]=os.clock()+4;error("chop "..name.." "..mode..": "..tostring(result)) end
 local deadline=os.clock()+(treeInfo.lastBig and .55 or .26);local after=health(best)
 while state.alive and best:IsDescendantOf(workspace) and (not before or not after or after>=before) and os.clock()<deadline do task.wait(.02);after=health(best) end
 treeInfo.afterHP=after
 if (after and after<=0) or (not best:IsDescendantOf(workspace) and result==true) then
  counts.treesFelled=counts.treesFelled+1;counts.chopObserved=counts.chopObserved+1;event("tree_felled",name)
 elseif before and after and after<before then
  failures[best]=0;counts.chopObserved=counts.chopObserved+1;event("chop_observed",name.." "..before.." -> "..after)
 else
  counts.chopUnconfirmed=counts.chopUnconfirmed+1
  failures[best]=(failures[best] or 0)+1
  if failures[best]>=3 then treeCooldown[best]=os.clock()+5;failures[best]=0 else treeCooldown[best]=os.clock()+.35 end
  event("chop_unconfirmed",name.." | "..mode.." | "..treeInfo.lastResult)
 end
 return true
end
-- Resolve actual sack-drop remotes from the runtime; mobile GUI signal fallback.
local nextUnload=0
local function loadedSack(fullOnly)
 local inv=player:FindFirstChild("Inventory");if not inv then return nil end
 local best,max=nil,0
 for _,o in ipairs(inv:GetChildren()) do
  local n,cap=o:GetAttribute("NumberItems"),o:GetAttribute("Capacity")
  if type(n)=="number" and type(cap)=="number" and n>max and contains(o.Name:lower(),"sack") and (not fullOnly or n>=cap) then best,max=o,n end
 end
 return best
end
manualUnloadAction=function()
 if unloading or manualUnload or bring.active or (state.chestNav and state.chestNav.busy) then if notify then notify("Действие уже выполняется",C.muted) end;return end
 local bag=loadedSack(false)
 if not bag then notify("Нет заполненного мешка",C.muted);return end
 manualUnload=true;unloadBag=bag;nextUnload=0;unloadStatus="в очереди"
end
local function dropRemotes()
 local folder=RS:FindFirstChild("RemoteEvents")
 local out={};unloadInfo.candidates={}
 if not folder then return out end
 for _,o in ipairs(folder:GetDescendants()) do
  if o:IsA("RemoteFunction") or o:IsA("RemoteEvent") then
   local n=o.Name:lower()
   if (contains(n,"bag") or contains(n,"sack")) and (contains(n,"unstore") or contains(n,"drop") or contains(n,"unload") or contains(n,"empty") or contains(n,"retrieve")) and not (contains(n,"equip") or contains(n,"destroy") or contains(n,"delete") or contains(n,"purchase")) then
    local bulk=contains(n,"all") or contains(n,"empty") or contains(n,"unload")
    out[#out+1]={remote=o,bulk=bulk};unloadInfo.candidates[#unloadInfo.candidates+1]=o.Name..":"..o.ClassName
   end
  end
 end
 table.sort(out,function(a,b) if a.remote.Name==unloadInfo.confirmedRemote then return b.remote.Name~=unloadInfo.confirmedRemote elseif b.remote.Name==unloadInfo.confirmedRemote then return false end;if a.bulk~=b.bulk then return a.bulk end;return a.remote.Name<b.remote.Name end)
 return out
end
local function equippedBag(bag)
 local char=player.Character;if not char then return false end
 for _,o in ipairs(char:GetChildren()) do
  local original=o:FindFirstChild("OriginalItem")
  if o==bag or (original and original:IsA("ObjectValue") and original.Value==bag) or (contains(toolName(o),"sack") and toolName(o)==toolName(bag)) then return true end
 end
 return false
end
local function findUnstore()
 unloadInfo.guiCandidates={}
 local pg=player:FindFirstChild("PlayerGui");if not pg then return nil end
 for _,o in ipairs(pg:GetDescendants()) do
  if o:IsA("GuiButton") and not o:IsDescendantOf(gui) then
   local n=o.Name:lower()
   local t=o:IsA("TextButton") and o.Text:lower() or ""
   for _,d in ipairs(o:GetDescendants()) do if d:IsA("TextLabel") then t=t.." "..d.Text:lower() end end
   local parentName=o.Parent and o.Parent.Name:lower() or ""
   if #unloadInfo.guiCandidates<65 then unloadInfo.guiCandidates[#unloadInfo.guiCandidates+1]={name=o.Name,text=t:sub(1,100),parent=parentName,visible=o.Visible} end
   if contains(n,"unstore") or contains(t,"unstore") or contains(parentName,"unstore") or contains(n,"unload") or contains(t,"unload") or contains(t,"разгруз") or contains(t,"выброс") then
    local visible=o.Visible;local p=o.Parent
    while visible and p and p~=pg do if p:IsA("GuiObject") and not p.Visible or p:IsA("LayerCollector") and not p.Enabled then visible=false end;p=p.Parent end
    if visible then return o end
   end
  end
 end
end
local function waitDecrease(bag,before,limit)
 local deadline=os.clock()+limit
 local n=bag:GetAttribute("NumberItems")
 while state.alive and manualUnload and type(n)=="number" and n>=before and os.clock()<deadline do
  RunService.Heartbeat:Wait();n=bag:GetAttribute("NumberItems")
 end
 return type(n)=="number" and n<before,n
end
local function unload()
 if state.survival.busy or state.navBusy or pending.consume then return false end
 if not manualUnload then unloadBag=nil;unloadStatus="выключена";return false end
 if bring.active or (state.chestNav and state.chestNav.busy) or unloading or pending.loot or pending.chop or pending.unload or os.clock()<nextUnload then return false end
 local bag=unloadBag
 if not bag or not bag.Parent or (bag:GetAttribute("NumberItems") or 0)<=0 then unloadBag=nil;manualUnload=false;unloadStatus="завершено";return false end
 if not bag then manualUnload=false;unloadStatus="ожидание заполнения";return false end
 local before=bag:GetAttribute("NumberItems")
 if type(before)~="number" or before<=0 then unloadBag=nil;manualUnload=false;return false end
 local items=workspace:FindFirstChild("Items");local r=root()
 if not items or not r then unloadStatus="нет мира или персонажа";manualUnload=false;unloadBag=nil;return false end
 unloading=true;counts.unloadAttempts=counts.unloadAttempts+1;unloadInfo.before=before;unloadInfo.lastError=""
 local seen={};for _,o in ipairs(items:GetChildren()) do seen[o]=true end
 local dropPos=r.Position
 local function protect(o)
  if seen[o] then return end
  local p=(o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) and part(o)
  if p and (p.Position-dropPos).Magnitude<=30 then dropped[o]=true;remember(o,stableId(o)) end
 end
 state.dropConnections=state.dropConnections or {}
 local conn=items.ChildAdded:Connect(function(o) task.defer(function() if state.alive and o.Parent then pcall(protect,o) end end) end)
 state.dropConnections[conn]=true
 local ok,err=xpcall(function()
  local remotes=dropRemotes()
  local progressed=false
  for _,entry in ipairs(remotes) do
   if not state.alive or not manualUnload then return end
   local rm=entry.remote
   unloadInfo.method=rm.Name;unloadStatus="выгрузка: "..rm.Name
   local success,result=bounded("unload",function()
    if rm:IsA("RemoteFunction") then return rm:InvokeServer(bag) else rm:FireServer(bag) end
   end)
   unloadInfo.lastResult=tostring(result):sub(1,160)
   if not success then unloadInfo.lastError=tostring(result):sub(1,160) end
   local decreased=waitDecrease(bag,before,.55)
   if decreased then progressed=true;unloadInfo.confirmedRemote=rm.Name;break end
   if pending.unload then error("drop request pending: "..rm.Name) end
  end
  if not progressed then
   -- Use the actual in-game mobile button when a direct request is unavailable.
   unloadInfo.method="mobile_gui"
   if not equippedBag(bag) then
    local eq=remote("EquipItemHandle")
    if not eq then error("EquipItemHandle missing; drop remotes="..table.concat(unloadInfo.candidates,",")) end
    unloadStatus="автоэкипировка"
    local success,result=bounded("unload",function()
     if eq:IsA("RemoteEvent") then eq:FireServer("FireAllClients",bag)
     elseif eq:IsA("RemoteFunction") then return eq:InvokeServer("FireAllClients",bag)
     else error("unsupported equip class") end
    end)
    if not success then error("equip: "..tostring(result)) end
    local deadline=os.clock()+1.5
    while state.alive and manualUnload and not equippedBag(bag) and os.clock()<deadline do RunService.Heartbeat:Wait() end
   end
   if not state.alive or not manualUnload then return end
   local btn=findUnstore()
   local uiDeadline=os.clock()+1.2
   while not btn and state.alive and manualUnload and os.clock()<uiDeadline do task.wait(.1);btn=findUnstore() end
   if not state.alive or not manualUnload then return end
   if not btn then error("mobile Unstore button not found; remotes="..table.concat(unloadInfo.candidates,",")) end
   if type(firesignal)~="function" then error("Delta firesignal unavailable; remotes="..table.concat(unloadInfo.candidates,",")) end
   unloadInfo.method="mobile_hold"
   unloadStatus="удержание Unstore"
   local down,why=pcall(function() firesignal(btn.MouseButton1Down,0,0) end)
   if down then state.releaseUnstore=function() pcall(function() firesignal(btn.MouseButton1Up,0,0) end) end end
   if down then
    local untilHold=os.clock()+3.2
    while state.alive and manualUnload and os.clock()<untilHold and (bag:GetAttribute("NumberItems") or before)>0 do RunService.Heartbeat:Wait() end
    if state.releaseUnstore then state.releaseUnstore();state.releaseUnstore=nil end
    waitDecrease(bag,before,.35)
   else unloadInfo.lastError=tostring(why) end
   if state.alive and manualUnload and (bag:GetAttribute("NumberItems") or before)>=before then
    unloadInfo.method="mobile_click"
    local fired,why2=pcall(function() firesignal(btn.Activated) end)
    if not fired then unloadInfo.lastError=tostring(why2) end
    local decreased=waitDecrease(bag,before,.5)
    if not decreased and state.alive and manualUnload then pcall(function() firesignal(btn.MouseButton1Click) end);waitDecrease(bag,before,.5) end
   end
  end
  if not state.alive or not manualUnload then return end
  local after=bag:GetAttribute("NumberItems");unloadInfo.after=after or -1
  if type(after)=="number" and after<before then
   counts.unloaded=counts.unloaded+before-after;unloadStatus="выгружено "..(before-after);event("unload_ok",before.." -> "..after.." | "..unloadInfo.method)
   if after<=0 then unloadBag=nil;manualUnload=false end
  else error("NumberItems не уменьшился | "..unloadInfo.method) end
 end,function(e) return tostring(e) end)
 for _,o in ipairs(items:GetChildren()) do pcall(protect,o) end
 task.delay(1.2,function() pcall(function() conn:Disconnect() end);state.dropConnections[conn]=nil;if state.alive and items.Parent then for _,o in ipairs(items:GetChildren()) do pcall(protect,o) end end end)
 unloading=false;blockUntil=os.clock()+1.25
 nextUnload=os.clock()+.08
 if not ok then
  if state.releaseUnstore then state.releaseUnstore();state.releaseUnstore=nil end
  unloadInfo.lastError=err;counts.unloadFailed=counts.unloadFailed+1;unloadStatus="ошибка: "..err:sub(1,100)
  manualUnload=false;unloadBag=nil;nextUnload=os.clock()+3
  error(err)
 end
 return true
end
-- Reject vegetation by names, descendants, tags and growth metadata before checking portability.
local blockedWords={"bush","berrybush","berry bush","berry shrub","bushberry","bushes","bramble","hedge","foliagecluster","shrub","foliage","sapling","grass","flower","tree","stump","chest","lost child","missing child","campfire","ground","terrain","decoration","scenery","rock formation","plant","crop","mushroom patch","vegetation","fern","thicket"}
local plantFields={"IsPlant","IsBush","IsCrop","IsVegetation","IsHarvestable","Harvestable","GrowthStage","GrowthTime","GrowthProgress","BerryCount","BerriesRemaining","RegrowTime","RegrowthTime","HarvestCount","PlantType"}
local portableNames={}
for _,category in ipairs({"resource","food","rare"}) do for _,name in ipairs(names[category]) do portableNames[name]=true end end
for _,name in ipairs({"wood","chair","biofuel","fuel","metal barrel","berries","blueberry","blackberry","raspberry","cooked morsel","raw morsel","cooked steak","raw steak","stew","fish","pumpkin","corn","chili","old sack","giant sack","old axe","chainsaw","ammo","rifle ammo","revolver ammo","wolf pelt","bear pelt","rabbit foot","cultist gem","coin","flashlight","strong flashlight","spear","hammer","rope","bandage","medkit","seed","carrot seed","berry seed","gas canister","battery","metal sheet"}) do portableNames[name]=true end
local function blockedName(n)
 n=n:lower()
 for _,word in ipairs(blockedWords) do if contains(n,word) then return true end end
 return false
end
local function plantMetadata(o)
 for _,key in ipairs(plantFields) do
  local v=o:GetAttribute(key)
  if v~=nil and v~=false and v~="" then return true end
 end
 for _,key in ipairs({"ItemType","ResourceType","ObjectType","Category","Type","DisplayName"}) do
  local v=o:GetAttribute(key);if type(v)=="string" and blockedName(v) then return true end
 end
 for _,tag in ipairs(CollectionService:GetTags(o)) do if blockedName(tag) or contains(tag:lower(),"harvest") then return true end end
 return false
end
local function vegetation(o,deep,allowLooseBerry)
 if blockedName(o.Name) or plantMetadata(o) then return true end
 -- Ambiguous berry models can be harvestable bushes under an item-like name.
 local n=o.Name:lower()
 if not allowLooseBerry and (contains(n,"berry") or contains(n,"berries")) then return true end
 if o:IsA("Model") and (o:FindFirstChild("Leaves",true) or o:FindFirstChild("Branches",true) or o:FindFirstChild("Trunk",true)) then return true end
 if not deep then return false end
 local leaf,stem=false,false
 for _,child in ipairs(o:GetDescendants()) do
  if child:IsA("ProximityPrompt") then
   local action=child.ActionText:lower()
   if contains(action,"harvest") or contains(action,"gather berries") or contains(action,"pick berries") or contains(action,"собрать ягоды") then return true end
  elseif child:IsA("Model") or child:IsA("BasePart") or child:IsA("Folder") then
   local n=child.Name:lower()
   if blockedName(n) or plantMetadata(child) then return true end
   if contains(n,"leaf") or contains(n,"leaves") then leaf=true end
   if contains(n,"stem") or contains(n,"branch") or contains(n,"trunk") or contains(n,"root") then stem=true end
  end
  if leaf and stem then return true end
 end
 return false
end
state.isVegetation=vegetation
local brought=setmetatable({},{__mode="k"})
local function nearPrevious(o,p,center)
 local previous=brought[o]
 return previous and (p.Position-previous.target).Magnitude<8 and (center-previous.center).Magnitude<12
end
local function movable(o,items,deep)
 if not inItemFolder(o,items) or not (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) then return nil,"not_item" end
 if vegetation(o,deep) then return nil,"vegetation_or_scenery" end
 local n=o.Name:lower()
 local explicit=false
 local dragEvidence=false
 for _,key in ipairs({"CanDrag","Draggable","IsDraggable","CanBeDragged","CanPickup","CanPickUp","CanInteract","Interactable"}) do
  local v=o:GetAttribute(key);if v==false then return nil,"explicitly_blocked" end
  if v==true and key~="CanInteract" and key~="Interactable" then explicit=true end
  if v==true and (key=="CanDrag" or key=="Draggable" or key=="IsDraggable" or key=="CanBeDragged") then dragEvidence=true end
 end
 local p=part(o)
 if not p or p.Anchored or (p.AssemblyRootPart and p.AssemblyRootPart.Anchored) then return nil,"anchored_or_no_part" end
 if deep and o:IsA("Model") then
  for _,v in ipairs(o:GetDescendants()) do if v:IsA("BasePart") and v.Anchored then return nil,"anchored_child" end end
 end
 local known=portableNames[n] or scrapNames[n] or woodFurniture(o) or o:IsA("Tool")
 -- Unknown models remain excluded, even if they advertise generic pickup flags.
 if not known and not dragEvidence and (o:IsA("Model") or not explicit) then return nil,"no_portable_evidence" end
 local k=itemKind(o);local selected=state.cfg.bringFilters
 if not selected.All and not selected[k] then return nil,"filtered" end
 return p,k
end
local function skip(reason,obj)
 if obj and state.bringSkipSeen then if state.bringSkipSeen[obj] then return end;state.bringSkipSeen[obj]=true end
 bring.skipped=bring.skipped+1;bring.reasons[reason]=(bring.reasons[reason] or 0)+1
 if obj and reason~="already_near" and reason~="filtered" and reason~="outside_radius" then
  local key=obj.Name..":"..reason
  if bring.rejected[key] or bring.rejectedCount<60 then if not bring.rejected[key] then bring.rejectedCount=bring.rejectedCount+1 end;bring.rejected[key]=(bring.rejected[key] or 0)+1 end
 end
end
-- Move eligible loaded items within the selected radius into concentric rings.
bringAction=function(destination)
 if bring.active then bring.cancel=true;bring.status="остановка";return end
 if state.navBusy or state.survival.busy or (state.chestNav and state.chestNav.busy) then notify("Другое действие ещё выполняется",C.muted);return end
 if destination=="camp" and (not state.findCamp or not state.findCamp()) then notify("Костёр не найден",C.red);return end
 state.cfg.pickup=false;state.cfg.chop=false;state.cfg.foodFarm=false;state.cfg.scrapFarm=false;state.cfg.fuelFarm=false;manualUnload=false;unloadBag=nil
 for _,paint in pairs(togglePainters) do paint() end
 bring.active=true;bring.startedAt=os.clock();bring.elapsed=0;bring.rate=0;bring.cancel=false;bring.stream=nil;bring.attempted=0;bring.observed=0;bring.unconfirmed=0;bring.skipped=0;bring.errors=0;bring.total=0;bring.reasons={};state.bringSkipSeen={};bring.rejected={};bring.rejectedCount=0;bring.passes=0;bring.discovered=0;bring.newItems=0;bring.alreadyNear=0;local selected={};for k,v in pairs(state.cfg.bringFilters) do if v then selected[#selected+1]=k end end;table.sort(selected);bring.filter=table.concat(selected,"+");bring.radius=state.cfg.bringRadius==0 and "all_loaded" or state.cfg.bringRadius;bring.status="подготовка"
 bringButton.Text="ОСТАНОВИТЬ ПРИТЯГИВАНИЕ"
 task.spawn(function()
  local completed,completion=guard("bring",function()
   local deadline=os.clock()+5
   while state.alive and not bring.cancel and (unloading or pending.loot or pending.chop or pending.unload) and os.clock()<deadline do task.wait(.05) end
   if unloading or pending.loot or pending.chop or pending.unload then error("previous farm action still pending") end
   if not state.alive or bring.cancel then return false end
   local items=workspace:FindFirstChild("Items")
   local startDrag=remote("RequestStartDraggingItem");local stopDrag=remote("StopDraggingItem")
   if not items then error("workspace.Items missing") end
   if not startDrag or not startDrag:IsA("RemoteEvent") or not stopDrag or not stopDrag:IsA("RemoteEvent") then error("drag remotes missing") end
   local r=root();if not r then error("character missing") end
   local queue={}
   local center=r.Position
   if destination=="camp" then
    local fire=state.findCamp();local fp=fire and part(fire)
    if not fp then error("campfire not loaded") end
    center=fp.Position
   end
   bring.destination=destination=="camp" and "camp" or "player"
   local radius=state.cfg.bringRadius
   local attemptedThisRun={}
   local verified={}
   local scanSeen={}
   local totalPasses=0
   local quiet=0
   local stream={enabled=false,requests=0,returned=0,errors=0,done=true}
   bring.stream=stream
   local streaming=false;pcall(function() streaming=workspace.StreamingEnabled end)
   if state.cfg.wideStream and radius==0 and streaming then
    stream.enabled=true;stream.done=false
    local targetRadius=512;pcall(function() targetRadius=math.clamp(workspace.StreamingTargetRadius,128,1024) end)
    -- Temporary, bounded requests to Roblox; not a server-side map unlock.
    local points={}
    for ring=1,3 do
     for sector=0,7 do
      local angle=sector*math.pi/4+(ring%2)*math.pi/8
      points[#points+1]=center+Vector3.new(math.cos(angle)*targetRadius*ring,0,math.sin(angle)*targetRadius*ring)
     end
    end
    task.spawn(function()
     for _,point in ipairs(points) do
      if not state.alive or bring.cancel or not bring.active or bring.stream~=stream then break end
      stream.requests=stream.requests+1
      local ok,err=pcall(function() player:RequestStreamAroundAsync(point,.65) end)
      if ok then stream.returned=stream.returned+1 else stream.errors=stream.errors+1;stream.lastError=tostring(err):sub(1,140);break end
      RunService.Heartbeat:Wait()
     end
     stream.done=true
    end)
   end
   local scanDeadline=os.clock()+25
   local rejectedOnce={}
   repeat
   if not state.alive or bring.cancel then break end
   totalPasses=totalPasses+1;bring.passes=totalPasses
   bring.status="сканирование "..totalPasses
   queue={}
   local objects={}
   local folders={items};local folderIndex=1
   local folderSeen={[items]=true}
   -- Reuse the live folder index rather than scanning the entire world on each pass.
   for v in pairs(state.itemFolders) do
    if v:IsDescendantOf(workspace) and not folderSeen[v] then folderSeen[v]=true;folders[#folders+1]=v
    elseif not v.Parent then state.itemFolders[v]=nil end
   end
   while folderIndex<=#folders do
    if not state.alive or bring.cancel then return false end
    local folder=folders[folderIndex];folderIndex=folderIndex+1
    for _,o in ipairs(folder:GetChildren()) do
     if o:IsA("Folder") then
      if not blockedName(o.Name) and not folderSeen[o] then folderSeen[o]=true;folders[#folders+1]=o end
     elseif not attemptedThisRun[o] and not rejectedOnce[o] then objects[#objects+1]=o end
    end
    if folderIndex%16==0 then RunService.Heartbeat:Wait() end
   end
   local unique={}
   for index,o in ipairs(objects) do
    if not state.alive or bring.cancel then return false end
    if index%96==0 then RunService.Heartbeat:Wait() end
    if unique[o] or attemptedThisRun[o] or rejectedOnce[o] then continue end
    unique[o]=true
    if not scanSeen[o] then scanSeen[o]=true;bring.discovered=bring.discovered+1 end
    local rawPart=(o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) and part(o)
    if radius>0 and rawPart and (rawPart.Position-center).Magnitude>radius then skip("outside_radius",o)
    else
     local p,k=movable(o,items,true)
     if p and nearPrevious(o,p,center) then
      attemptedThisRun[o]=true;bring.alreadyNear=bring.alreadyNear+1;skip("already_near",o)
     elseif p then
      local size=o:IsA("Model") and o:GetExtentsSize() or p.Size
      queue[#queue+1]={object=o,kind=k,width=math.clamp(math.max(size.X,size.Z),2.8,16),height=math.clamp(size.Y/2,.5,8),distance=(p.Position-center).Magnitude}
     else
      if k~="anchored_or_no_part" and k~="anchored_child" then rejectedOnce[o]=true end
      skip(k,o)
     end
    end
   end
   table.sort(queue,function(a,b) if a.kind~=b.kind then return a.kind<b.kind end;if a.width~=b.width then return a.width>b.width end;return a.distance<b.distance end)
   bring.total=bring.total+#queue;bring.newItems=bring.newItems+#queue
   event("bring_scan","pass="..totalPasses.." eligible="..#queue.." discovered="..bring.discovered.." already_near="..bring.alreadyNear)
   if #queue==0 then quiet=quiet+1;task.wait(stream.done and .10 or .40) else
   quiet=0
   -- Pre-plan each ring, then distribute its slots over the full 360 degrees.
   local rings={}
   local ringRadius=destination=="camp" and 9 or 5.5
   -- Leave room for objects already positioned by earlier presses/passes.
   for o,previous in pairs(brought) do
    local p=o.Parent and part(o)
    if p and nearPrevious(o,p,center) then
     local dx=p.Position.X-center.X;local dz=p.Position.Z-center.Z
     ringRadius=math.max(ringRadius,math.sqrt(dx*dx+dz*dz)+3.5)
    end
   end
   local idx=1
   local orientation=math.atan2(r.CFrame.LookVector.Z,r.CFrame.LookVector.X)
   while idx<=#queue do
    local members={};local arcSum=0;local maxWidth=0
    while idx<=#queue do
     local entry=queue[idx]
     local arc=2*math.asin(math.clamp((entry.width+.65)/(2*ringRadius),0,.98))
     if #members>0 and arcSum+arc>math.pi*2 then break end
     members[#members+1]={entry=entry,arc=arc}
     arcSum=arcSum+arc;maxWidth=math.max(maxWidth,entry.width);idx=idx+1
    end
    local gap=math.max(0,(math.pi*2-arcSum)/#members)
    local angle=orientation+#rings*.37
    for _,member in ipairs(members) do
     local mid=angle+member.arc/2
     member.entry.offset=Vector3.new(math.cos(mid)*ringRadius,0,math.sin(mid)*ringRadius)
     angle=angle+member.arc+gap
    end
    rings[#rings+1]={count=#members,radius=ringRadius}
    local nextWidth=idx<=#queue and queue[idx].width or maxWidth
    ringRadius=ringRadius+(maxWidth+nextWidth)/2+.8
   end
   bring.rings=rings
   local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={items,player.Character}
   local verify={}
   for i,entry in ipairs(queue) do
    if not state.alive or bring.cancel then break end
    local o=entry.object
    attemptedThisRun[o]=true
    local p,reason=movable(o,items,false) -- recheck current ownership and anchoring
    if p and o:IsA("Model") then for _,child in ipairs(o:GetDescendants()) do if child:IsA("BasePart") and child.Anchored then p=nil;reason="anchored_child";break end end end
    if radius>0 and p and (p.Position-center).Magnitude>radius then p=nil;reason="outside_radius" end
    if p then
     local horizontal=center+entry.offset
     bring.attempted=bring.attempted+1;bring.status=string.format("%d/%d",bring.attempted,bring.total)
     local hit=workspace:Raycast(horizontal+Vector3.new(0,15,0),Vector3.new(0,-65,0),params)
     local target=Vector3.new(horizontal.X,hit and (hit.Position.Y+entry.height+.25) or (center.Y+1),horizontal.Z)
     local started=false
     local moved=false
     local ok,err=pcall(function()
      startDrag:FireServer(o);started=true;RunService.Heartbeat:Wait()
      if not state.alive or bring.cancel or not inItemFolder(o,items) then return end
      if o:IsA("Model") then o:PivotTo(o:GetPivot()+target-p.Position)
      else p.CFrame=p.CFrame+target-p.Position end
      moved=true
     end)
     if started then local released,why=pcall(function() stopDrag:FireServer(o) end);if not released then bring.errors=bring.errors+1;event("bring_release_error",tostring(why):sub(1,120)) end end
     if ok and moved then verify[#verify+1]={object=o,target=target} elseif not ok then bring.errors=bring.errors+1;event("bring_error",tostring(err):sub(1,120)) end
     -- The next item starts on the next heartbeat; no fixed per-item sleep.
    else skip(reason,o) end
    if i%64==0 then RunService.Heartbeat:Wait() end
   end
   if #verify>0 then task.wait(.10) end
   for _,v in ipairs(verify) do
    local q=inItemFolder(v.object,items) and part(v.object)
    if q and (Vector3.new(q.Position.X,0,q.Position.Z)-Vector3.new(v.target.X,0,v.target.Z)).Magnitude<4 then
     bring.observed=bring.observed+1;brought[v.object]={target=v.target,center=center};verified[v.object]=true
    else bring.unconfirmed=bring.unconfirmed+1 end
   end
   end
   until (stream.done and quiet>=2 and not state.busy) or os.clock()>=scanDeadline or totalPasses>=60 or not state.alive or bring.cancel
   bring.status=bring.cancel and "остановлено" or "завершено"
   event("bring_end",string.format("observed=%d unconfirmed=%d errors=%d",bring.observed,bring.unconfirmed,bring.errors))
   return true
  end)
  if not completed then bring.status="ошибка" elseif bring.cancel then bring.status="остановлено" elseif completion==false then bring.status="прервано" end
  bring.elapsed=os.clock()-(bring.startedAt or os.clock());bring.rate=bring.observed/math.max(.01,bring.elapsed);bring.active=false;state.bringSkipSeen=nil
  if state.alive then bringButton.Text="ПРИТЯНУТЬ ВОКРУГ СЕБЯ";notify("Перемещение: "..bring.observed.." / "..bring.attempted,completed and C.green or C.red) end
 end)
end
-- Chest navigation history survives streaming out/in during this run.
state.chestNav={visited=0,busy=false,status="ожидание",found=0}
do
 local visitedObjects=setmetatable({},{__mode="k"})
 local visitedIds={}
 local visitedPositions={}
 local function chestRoot(o)
  if not (o:IsA("Model") or o:IsA("BasePart")) then return nil end
  local best=nil
  local p=o
  while p and p~=workspace do
   if p:IsA("Model") or p:IsA("BasePart") then
    local n=p.Name:lower()
    if contains(n,"chest") and not contains(n,"chestplate") and not contains(n,"chest plate") then best=p end
    if p:IsA("Model") and (Players:GetPlayerFromCharacter(p) or p:FindFirstChildOfClass("Humanoid")) then return nil end
   end
   p=p.Parent
  end
  return best
 end
 local function chestPosition(o)
  if o:IsA("Model") then return o:GetPivot().Position end
  return o.Position
 end
 local function visited(o,pos)
  if visitedObjects[o] then return true end
  local id=stableId(o)
  if id and visitedIds[id] then return true end
  for _,v in ipairs(visitedPositions) do
   if (v-pos).Magnitude<=3 then return true end
  end
  return false
 end
 local function navigate()
  if state.navBusy or state.survival.busy then notify("Другое действие ещё выполняется",C.muted);return false end
  local deadline=os.clock()+4.5
  while state.alive and not state.chestNav.cancel and (unloading or pending.loot or pending.chop or pending.unload) and os.clock()<deadline do RunService.Heartbeat:Wait() end
  if not state.alive or state.chestNav.cancel then return false end
  if bring.active or unloading or pending.loot or pending.chop or pending.unload then state.chestNav.status="занято";notify("Дождись окончания текущего действия",C.muted);return false end
  local r=root();local char=player.Character
  if not r or not char then error("character missing") end
  local best,bestPos,bestDistance=nil,nil,math.huge
  local seen={}
  local found=0
  for i,o in ipairs(workspace:GetDescendants()) do
   if not state.alive or state.chestNav.cancel then return false end
   if contains(o.Name:lower(),"chest") then
    local chest=chestRoot(o)
    if chest and not seen[chest] then
     seen[chest]=true
     local p=part(chest)
     if p then
      found=found+1
      local pos=chestPosition(chest)
      local d=(pos-r.Position).Magnitude
      if not visited(chest,pos) and d<bestDistance then best,bestPos,bestDistance=chest,pos,d end
     end
    end
   end
   if i%600==0 then RunService.Heartbeat:Wait() end
  end
  state.chestNav.found=found
  if not best or not best:IsDescendantOf(workspace) then
   state.chestNav.status="нет новых";notify("Новых загруженных сундуков нет",C.muted);return false
  end
  r=root();char=player.Character
  if not r or not char then return false end
  local size=best:IsA("Model") and best:GetExtentsSize() or best.Size
  local direction=Vector3.new(r.Position.X-bestPos.X,0,r.Position.Z-bestPos.Z)
  if direction.Magnitude<.1 then direction=Vector3.new(0,0,1) else direction=direction.Unit end
  local offset=math.clamp(math.max(size.X,size.Z)/2+3,4,12)
  local side=bestPos+direction*offset
  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char,best}
  local hit=workspace:Raycast(side+Vector3.new(0,12,0),Vector3.new(0,-35,0),params)
  local humanoid=char:FindFirstChildOfClass("Humanoid")
  local height=r.Size.Y/2+(humanoid and humanoid.HipHeight or 2)+.25
  local target=Vector3.new(side.X,hit and hit.Position.Y+height or bestPos.Y+3,side.Z)
  local look=Vector3.new(bestPos.X,target.Y,bestPos.Z)
  if not state.alive or state.chestNav.cancel or player.Character~=char then return false end
  local pivotOffset=r.CFrame:ToObjectSpace(char:GetPivot())
  char:PivotTo(CFrame.lookAt(target,look)*pivotOffset)
  task.wait(.35)
  if not state.alive or state.chestNav.cancel or player.Character~=char then return false end
  local actual=root()
  if not actual or (actual.Position-target).Magnitude>12 then state.chestNav.status="не подтверждено";notify("ТП не подтверждён",C.red);return false end
  visitedObjects[best]=true;local id=stableId(best);if id then visitedIds[id]=true end
  visitedPositions[#visitedPositions+1]=bestPos
  state.chestNav.visited=state.chestNav.visited+1
  state.chestNav.status="посещён";state.chestNav.last=best.Name
  event("chest_tp",best.Name.." distance="..math.floor(bestDistance))
  notify("Сундук №"..state.chestNav.visited.." • "..best.Name,C.green)
  return true
 end
 state.chestTeleport=function()
  if state.chestNav.busy then return end
  state.chestNav.busy=true;state.chestNav.cancel=false;state.chestNav.status="поиск";state.chestButton.Text="ПОИСК СУНДУКА..."
  task.spawn(function()
   local ok,result=guard("chest_tp",navigate)
   if not ok then state.chestNav.status="ошибка" elseif state.chestNav.cancel then state.chestNav.status="отменено" elseif result==false and state.chestNav.status=="поиск" then state.chestNav.status="прервано" end
   state.chestNav.busy=false
   if state.alive then state.chestButton.Text="ТП К БЛИЖАЙШЕМУ СУНДУКУ";state.chestLabel.Text="Посещено: "..state.chestNav.visited.." • найдено: "..state.chestNav.found end
  end)
 end
end
-- Optional survival, navigation, performance and configuration modules.
-- All experimental actions are opt-in, bounded and use observable game state.
do
 local function getCamp()
  local map=workspace:FindFirstChild("Map")
  local ground=map and map:FindFirstChild("Campground")
  local fire=ground and ground:FindFirstChild("MainFire")
  if fire and part(fire) then return fire end
  if map then
   local candidate=map:FindFirstChild("MainFire",true)
   if candidate and part(candidate) then return candidate end
  end
  return nil
 end
 state.findCamp=getCamp
 local function idle()
  return state.alive and not bring.active and not unloading and not manualUnload and not (state.chestNav and state.chestNav.busy) and not state.navBusy
 end
 local function pendingActions() return pending.loot or pending.chop or pending.unload or pending.consume end
 local function numberField(o,key)
  if not o then return nil end
  local v=o:GetAttribute(key)
  if type(v)=="number" and v==v then return v end
  local child=o:FindFirstChild(key)
  if child and (child:IsA("NumberValue") or child:IsA("IntValue")) then return child.Value end
 end
 local function percentage(objects,keys,maxKeys)
  for _,o in ipairs(objects) do
   for _,key in ipairs(keys) do
    local v=numberField(o,key)
    if v~=nil then
     local max=nil
     for _,mk in ipairs(maxKeys) do local m=numberField(o,mk);if m and m>0 then max=m;break end end
     if max then return math.clamp(v/max*100,0,100),key end
     if contains(key:lower(),"percent") and v>=0 and v<=100 then return v,key end
    end
   end
  end
 end
 local function fillPercent(bar)
  if not bar or not bar:IsA("GuiObject") then return nil end
  if bar.Size.X.Scale>=0 and bar.Size.X.Scale<=1 and bar.Size.X.Offset==0 and bar.Parent and bar.Parent:IsA("GuiObject") then return bar.Size.X.Scale*100 end
  if bar.Parent and bar.Parent:IsA("GuiObject") and bar.Parent.AbsoluteSize.X>0 then return math.clamp(bar.AbsoluteSize.X/bar.Parent.AbsoluteSize.X*100,0,100) end
 end
 local function hunger()
  local pg=player:FindFirstChild("PlayerGui")
  local ui=pg and pg:FindFirstChild("Interface")
  local bars=ui and ui:FindFirstChild("StatBars")
  local hb=bars and bars:FindFirstChild("HungerBar")
  local bar=hb and hb:FindFirstChild("Bar")
  local raw=numberField(player,"Hunger")
  local cap=numberField(player,"MaxHunger") or numberField(player,"HungerMax")
  if raw and cap and cap>0 then state.survival.hungerSource="Hunger/MaxHunger";return math.clamp(raw/cap*100,0,100) end
  local gui=fillPercent(bar)
  if gui~=nil then state.survival.hungerSource="Interface.StatBars.HungerBar.Bar";return gui end
  if raw and raw>=0 and raw<=200 then state.survival.hungerSource="Hunger/200 (community reference)";return raw/2 end
  local objects={player}
  if player.Character then objects[#objects+1]=player.Character end
  for _,name in ipairs({"Stats","Survival","Data","PlayerStats"}) do local folder=player:FindFirstChild(name);if folder then objects[#objects+1]=folder end end
  local value,source=percentage(objects,{"HungerPercent","Hunger","CurrentHunger","Food","Satiety"},{"MaxHunger","HungerMax","HungerCapacity","MaxFood","MaxSatiety"});state.survival.hungerSource=source or "unavailable";return value
 end
 local function firePercent(fire)
  if not fire then return nil end
  local objects={fire};local p=part(fire);if p and p~=fire then objects[#objects+1]=p end
  for _,name in ipairs({"Stats","Values","Configuration"}) do local o=fire:FindFirstChild(name);if o then objects[#objects+1]=o end end
  local value,source=percentage(objects,{"FuelPercent","FirePercent","Fuel","CurrentFuel","FuelAmount","FireFuel","FuelRemaining"},{"MaxFuel","FuelCapacity","FuelMax","MaxFireFuel"})
  if value~=nil then state.survival.fireSource=source;return value end
  for _,v in ipairs(fire:GetDescendants()) do
   if v:IsA("GuiObject") then
    local n=v.Name:lower()
    if n=="fill" or n=="fillframe" or n=="bar" or n=="fuelbar" or n=="healthfill" then
     local p=v.Parent;local context=""
     while p and p~=fire do context=context.." "..p.Name:lower();p=p.Parent end
     if contains(context,"health") or contains(context,"fuel") or contains(context,"fire") then
      local x=fillPercent(v);if x~=nil then state.survival.fireSource=v:GetFullName();return x end
     end
    end
   end
  end
  state.survival.fireSource="unavailable"
  return nil
 end
 local function hp()
  local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
  if h and h.MaxHealth>0 then return h.Health/h.MaxHealth*100 end
 end
 local function rawFood(o)
  local n=o.Name:lower()
  return not contains(n,"cooked") and not contains(n,"stew") and (contains(n,"raw") and (contains(n,"meat") or contains(n,"morsel") or contains(n,"steak") or contains(n,"fish")) or n=="morsel" or n=="steak" or n=="raw meat")
 end
 local function foodSafe(o)
  local n=o.Name:lower()
  if contains(n,"poison") or contains(n,"rotten") or contains(n,"mushroom") or rawFood(o) then return false end
  return (itemKind(o)=="Food" or (type(o:GetAttribute("RestoreHunger"))=="number" and o:GetAttribute("RestoreHunger")>0)) and (contains(n,"cooked") or contains(n,"stew") or contains(n,"sandwich") or n=="carrot" or n=="apple" or n=="berry" or n=="berries" or n=="corn" or n=="pumpkin" or n=="cake")
 end
 local function healItem(o)
  local n=o.Name:lower();return n=="bandage" or n=="medkit" or n=="medical kit" or n=="med kit"
 end
 local function fuelItem(o)
  local n=o.Name:lower();local v=o:GetAttribute("BurnFuel");return v==true or (type(v)=="number" and v>0) or n=="log" or n=="wood" or n=="chair" or n=="coal" or n=="fuel canister" or n=="oil barrel" or n=="biofuel" or n=="gas canister"
 end
 local cooldowns=setmetatable({},{__mode="k"})
 local function itemsNear(center,limit,predicate)
  local folder=workspace:FindFirstChild("Items");if not folder then return nil end
  local best,dist=nil,limit
  local folders={folder};local index=1
  while index<=#folders do
   local f=folders[index];index=index+1
   for _,o in ipairs(f:GetChildren()) do
    if o:IsA("Folder") then folders[#folders+1]=o
    elseif (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) and predicate(o) and (cooldowns[o] or 0)<=os.clock() and not vegetation(o,true,true) then
     local p=part(o)
     if p and not p.Anchored and not (p.AssemblyRootPart and p.AssemblyRootPart.Anchored) then
      local d=(p.Position-center).Magnitude
      if d<dist then best,dist=o,d end
     end
    end
   end
  end
  return best,dist
 end
 local function promptFor(o,mode)
  local r=root();if not r then return nil end
  for _,p in ipairs(o:GetDescendants()) do
   if p:IsA("ProximityPrompt") and p.Enabled then
    local action=p.ActionText:lower().." "..p.Name:lower()
    local match=mode=="eat" and (contains(action,"eat") or contains(action,"consume") or contains(action,"съесть")) or mode=="heal" and (contains(action,"heal") or contains(action,"use") or contains(action,"леч"))
    local pos=nil;local parent=p.Parent
    if parent and parent:IsA("Attachment") then pos=parent.WorldPosition elseif parent then local pp=part(parent);pos=pp and pp.Position end
    if match and pos and (pos-r.Position).Magnitude<=p.MaxActivationDistance+1 then return p end
   end
  end
 end
 local function activateConsumable(mode,read,predicate,before)
  local char=player.Character;local r=root();if not char or not r then return false end
  local consume=RS:FindFirstChild("RequestConsumeItem",true)
  local candidate=itemsNear(r.Position,30,predicate)
  if candidate and consume and consume:IsA("RemoteFunction") then
   if not state.alive or not state.cfg[mode=="eat" and "autoEat" or "autoHeal"] then return false end
   cooldowns[candidate]=os.clock()+8
   state.survival.method="RequestConsumeItem:"..candidate.Name
   local ok,result=bounded("consume",function() return consume:InvokeServer(candidate) end)
   state.survival.lastResult=tostring(result):sub(1,160)
   local deadline=os.clock()+3
   while state.alive and os.clock()<deadline do
    local v=read()
    if v and v>before+.5 then
     if mode=="eat" then state.survival.eaten=state.survival.eaten+1 else state.survival.healed=state.survival.healed+1 end
     state.survival.status="восстановление подтверждено";event("survival_"..mode,before.." -> "..v);return true
    end
    task.wait(.1)
   end
   if pending.consume then state.survival.status="ожидание ответа RequestConsumeItem";return false end
   state.survival.status=ok and "сервер не подтвердил использование" or "ошибка использования: "..tostring(result):sub(1,80)
   return false
  end
  local item,tool=nil,nil
  for _,o in ipairs(char:GetChildren()) do if o:IsA("Tool") and predicate(o) then tool=o;item=o;break end end
  local prompt=nil
  if not tool then
   local inv=player:FindFirstChild("Backpack")
   if inv then
    for _,o in ipairs(inv:GetChildren()) do
     if o:IsA("Tool") and predicate(o) then
      local h=char:FindFirstChildOfClass("Humanoid")
      if h then h:EquipTool(o);tool=o;item=o;RunService.Heartbeat:Wait() end
      break
     end
    end
   end
  end
  if not tool then item=itemsNear(r.Position,14,predicate);if item then prompt=promptFor(item,mode) end end
  if not item or (not tool and not prompt) then state.survival.status=mode=="eat" and "нет доступной безопасной еды" or "нет доступного лечения";return false end
  if not state.alive or (mode=="eat" and not state.cfg.autoEat) or (mode=="heal" and not state.cfg.autoHeal) then return false end
  if tool and tool.Parent==char then tool:Activate()
  elseif prompt and type(fireproximityprompt)=="function" then fireproximityprompt(prompt)
  else state.survival.status="нет доступного метода использования";return false end
  cooldowns[item]=os.clock()+8
  local deadline=os.clock()+2.5
  while state.alive and os.clock()<deadline do
   local v=read()
   if v and v>before+.5 then
    if mode=="eat" then state.survival.eaten=state.survival.eaten+1 else state.survival.healed=state.survival.healed+1 end
    state.survival.status=mode=="eat" and "сытость восстановлена" or "HP восстановлено";event("survival_"..mode,before.." -> "..v);return true
   end
   task.wait(.1)
  end
  state.survival.status="использование не подтверждено";return false
 end
 local function deliver(o,target,flag)
  local start=remote("RequestStartDraggingItem");local stop=remote("StopDraggingItem")
  if not start or not stop or not start:IsA("RemoteEvent") or not stop:IsA("RemoteEvent") then state.survival.status="API переноски отсутствует";return false end
  local started=false
  local ok,result=pcall(function()
   if not state.alive or not state.cfg[flag] or not o:IsDescendantOf(workspace) then return false end
   start:FireServer(o);started=true;RunService.Heartbeat:Wait()
   if not state.alive or not state.cfg[flag] or not o:IsDescendantOf(workspace) then return false end
   local p=part(o);if not p or p.Anchored then return false end
   if o:IsA("Model") then o:PivotTo(o:GetPivot()+target-p.Position) else p.CFrame=p.CFrame+target-p.Position end
   return true
  end)
  if started then pcall(function() stop:FireServer(o) end) end
  if not ok then error(result) end
  return result==true
 end
 local function deliverCamp(mode,fire,before)
  local p=fire and part(fire);local r=root()
  if not p or not r then state.survival.status="костёр не найден";return false end
  if (r.Position-p.Position).Magnitude>1200 then state.survival.status="костёр вне зоны";return false end
  local predicate=mode=="fuel" and fuelItem or rawFood
  local item=itemsNear(p.Position,1200,predicate)
  if not item then state.survival.status=mode=="fuel" and "топливо не найдено" or "сырое мясо не найдено";return false end
  local oldName=item.Name;cooldowns[item]=os.clock()+20
  local cookedBefore={}
  if mode=="cook" then local folder=workspace:FindFirstChild("Items");if folder then for _,v in ipairs(folder:GetChildren()) do if contains(v.Name:lower(),"cooked") then cookedBefore[v]=true end end end end
  local target=fire:IsA("Model") and fire:GetPivot().Position or p.Position
  if not deliver(item,target,mode=="fuel" and "autoFire" or "autoCook") then return false end
  if mode=="fuel" then state.survival.fuelDelivered=state.survival.fuelDelivered+1 else state.survival.cookDelivered=state.survival.cookDelivered+1 end
  local deadline=os.clock()+4
  while state.alive and os.clock()<deadline do
   if mode=="fuel" then
    local after=firePercent(fire)
    if after and before and after>before+.1 then state.survival.fueled=state.survival.fueled+1;event("survival_fuel",oldName.." | "..before.." -> "..after);state.survival.status="огонь пополнен";return true end
   elseif mode=="cook" then
    local cooked=nil
    if item:IsDescendantOf(workspace) and contains(item.Name:lower(),"cooked") and item.Name~=oldName then cooked=item
    elseif not item:IsDescendantOf(workspace) then
     local folder=workspace:FindFirstChild("Items")
     if folder then for _,v in ipairs(folder:GetChildren()) do
      if not cookedBefore[v] and contains(v.Name:lower(),"cooked") then local q=part(v);if q and (q.Position-target).Magnitude<15 then cooked=v;break end end
     end end
    end
    if cooked then state.survival.cooked=state.survival.cooked+1;event("survival_cook",cooked.Name);state.survival.status="мясо приготовлено";return true end
   end
   task.wait(.15)
  end
  state.survival.status="доставка выполнена; результат не подтверждён"
  return false
 end
 local nextAction=0
 local nextMode={eat=0,heal=0,fuel=0,cook=0}
 state.survivalTick=function()
  if not (state.cfg.autoEat or state.cfg.autoHeal or state.cfg.autoFire or state.cfg.autoCook) then state.survival.status="выключено";return false end
  local fire=getCamp();local h=hp();local food=hunger();local f=firePercent(fire)
  state.survival.health=h or -1;state.survival.hunger=food or -1;state.survival.fire=f or -1
  if state.survival.busy or not idle() or os.clock()<nextAction then return false end
  local mode=nil
  if state.cfg.autoHeal and h and h>0 and h<=state.cfg.healAt and os.clock()>=nextMode.heal then mode="heal"
  elseif state.cfg.autoEat and food and food<=state.cfg.eatAt and os.clock()>=nextMode.eat then mode="eat"
  elseif state.cfg.autoFire and f and f<=state.cfg.fireAt and os.clock()>=nextMode.fuel then mode="fuel"
  elseif state.cfg.autoCook and fire and (f==nil or f>0) and os.clock()>=nextMode.cook then mode="cook" end
  if not mode then
   if state.cfg.autoEat and food==nil then state.survival.status="голод: API не найден"
   elseif state.cfg.autoFire and f==nil then state.survival.status="топливо: API не найден"
   else state.survival.status="ожидание порога" end
   return false
  end
  state.survival.busy=true;state.survival.status="очередь "..mode
  local ok,result=guard("survival_"..mode,function()
   local deadline=os.clock()+4.5
   while state.alive and pendingActions() and os.clock()<deadline do RunService.Heartbeat:Wait() end
   if not state.alive or pendingActions() then state.survival.status="ожидание предыдущего запроса";return false end
   local flag=({eat="autoEat",heal="autoHeal",fuel="autoFire",cook="autoCook"})[mode]
   if not state.cfg[flag] then return false end
   state.survival.status=mode
   if mode=="heal" then return activateConsumable(mode,hp,healItem,h)
   elseif mode=="eat" then return activateConsumable(mode,hunger,foodSafe,food)
   else return deliverCamp(mode,fire,f) end
  end)
  state.survival.busy=false;nextAction=os.clock()+.5;nextMode[mode]=os.clock()+(ok and result and 3 or 8)
  if not ok then state.survival.errors=state.survival.errors+1;state.survival.status="ошибка "..mode end
  return ok and result
 end
 state.savePoint=function()
  local r=root();if not r then notify("Персонаж не найден",C.muted);return end
  state.savedPoint=r.CFrame;notify("Точка сохранена до перезапуска",C.green)
 end
 state.navigate=function(kind)
  if not idle() or state.survival.busy then notify("Действие занято",C.muted);return end
  state.navBusy=true;state.navCancel=false
  task.spawn(function()
   guard("navigate_"..kind,function()
    local deadline=os.clock()+4.5
    while state.alive and not state.navCancel and pendingActions() and os.clock()<deadline do RunService.Heartbeat:Wait() end
    if not state.alive or state.navCancel or pendingActions() then notify("Предыдущее действие не завершено",C.muted);return false end
    local r=root();local char=player.Character;if not r or not char then return false end
    local target=nil
    if kind=="saved" then
     if not state.savedPoint then notify("Сначала сохрани точку",C.muted);return false end
     target=state.savedPoint
    else
     local o=nil
     if kind=="camp" then o=getCamp()
     elseif kind=="food" then o=itemsNear(r.Position,math.huge,foodSafe)
     elseif kind=="scrap" then o=itemsNear(r.Position,math.huge,function(v) return itemKind(v)=="Scrap" end)
     else
      local best=math.huge
      for i,v in ipairs(workspace:GetDescendants()) do
       if not state.alive or state.navCancel then return false end
       if v:IsA("Model") then
        local n=v.Name:lower()
        local match=kind=="child" and classify(v)=="child" or kind=="trader" and (contains(n,"trader") or contains(n,"merchant") or contains(n,"pelt trader"))
        local p=match and part(v)
        if p then local d=(p.Position-r.Position).Magnitude;if d<best then o,best=v,d end end
       end
       if i%600==0 then RunService.Heartbeat:Wait() end
      end
     end
     local p=o and part(o)
     if not p then notify("Цель не найдена среди загруженных объектов",C.muted);return false end
     local pos=p.Position;local side=Vector3.new(r.Position.X-pos.X,0,r.Position.Z-pos.Z)
     if side.Magnitude<.1 then side=Vector3.new(1,0,0) else side=side.Unit end
     local offset=kind=="camp" and 9 or 5
     local dest=pos+side*offset
     local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char,o}
     local hit=workspace:Raycast(dest+Vector3.new(0,15,0),Vector3.new(0,-50,0),params)
     local h=char:FindFirstChildOfClass("Humanoid")
     local y=hit and hit.Position.Y+r.Size.Y/2+(h and h.HipHeight or 2)+.2 or pos.Y+4
     local v=Vector3.new(dest.X,y,dest.Z)
     target=CFrame.lookAt(v,Vector3.new(pos.X,y,pos.Z))
    end
    if not state.alive or state.navCancel or player.Character~=char then return false end
    char:PivotTo(target*r.CFrame:ToObjectSpace(char:GetPivot()))
    task.wait(.3)
    if root() and (root().Position-target.Position).Magnitude<10 then event("navigate_ok",kind);notify("ТП выполнен",C.green);return true end
    notify("ТП не подтверждён",C.red);return false
   end)
   state.navBusy=false
  end)
 end
end
-- Reversible local rendering optimization; no gameplay object deletion.
do
 local originals=setmetatable({},{__mode="k"})
 local oldShadows=nil
 local enabled=false
 local function suppress(o)
  if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("PostEffect") then
   if originals[o]==nil then originals[o]=o.Enabled end
   if o.Enabled then o.Enabled=false end
  end
 end
 state.restoreOptimization=function()
  for o,v in pairs(originals) do if o.Parent then pcall(function() o.Enabled=v end) end end
  originals=setmetatable({},{__mode="k"})
  if oldShadows~=nil then Lighting.GlobalShadows=oldShadows;oldShadows=nil end
  enabled=false
 end
 state.optimizeTick=function()
  if state.cfg.optimize and not enabled then
   enabled=true;oldShadows=Lighting.GlobalShadows;Lighting.GlobalShadows=false
   for _,container in ipairs({workspace,Lighting}) do
    for i,o in ipairs(container:GetDescendants()) do
     if not state.alive or not state.cfg.optimize then state.restoreOptimization();return false end
     suppress(o);if i%500==0 then RunService.Heartbeat:Wait() end
    end
   end
   event("optimization","enabled")
  elseif not state.cfg.optimize and enabled then state.restoreOptimization();event("optimization","restored") end
  return true
 end
 connect(workspace.DescendantAdded,function(o) if state.alive and enabled then pcall(suppress,o) end end)
 connect(Lighting.DescendantAdded,function(o) if state.alive and enabled then pcall(suppress,o) end end)
end
-- Settings persistence: disk when available, otherwise current executor session.
do
 local file="ECLIPSE_FOREST_settings.json"
 local bools={"chest","rare","resource","food","other","enemy","child","tree","lowLag","rarityESP","optimize","wideStream","recover","pickup","chop","foodFarm","scrapFarm","fuelFarm","autoEat","autoHeal","autoFire","autoCook"}
 local allowed={All=true,Wood=true,Food=true,Fuel=true,Scrap=true,Rare=true,Other=true}
 local automation={pickup=true,chop=true,foodFarm=true,scrapFarm=true,fuelFarm=true,autoEat=true,autoHeal=true,autoFire=true,autoCook=true}
 local function snapshot()
  local out={schema=1,bringRadius=state.cfg.bringRadius,bringFilters={}}
  for _,k in ipairs(bools) do out[k]=state.cfg[k]==true end
  for k,v in pairs(state.cfg.bringFilters) do if allowed[k] and v==true then out.bringFilters[k]=true end end
  return out
 end
 local function read()
  local raw=env.EclipseForestPreferences
  if type(readfile)=="function" then
   local ok,v=pcall(readfile,file)
   if ok and type(v)=="string" and #v<20000 then local good,data=pcall(function() return HttpService:JSONDecode(v) end);if good and type(data)=="table" then raw=data end end
  end
  return type(raw)=="table" and raw or nil
 end
 state.saveSettings=function()
  local data=snapshot();env.EclipseForestPreferences=data
  local persisted=false
  if type(writefile)=="function" then persisted=pcall(function() writefile(file,HttpService:JSONEncode(data)) end) end
  state.settingsMode=persisted and "файл" or "сессия"
  notify("Настройки сохранены: "..state.settingsMode,C.green)
 end
 state.loadSettings=function(explicit)
  if bring.active or unloading or state.navBusy or state.survival.busy or (state.chestNav and state.chestNav.busy) then return false end
  local data=read();if not data then if explicit then notify("Нет сохранённых настроек",C.muted) end;return false end
  for _,k in ipairs(bools) do if type(data[k])=="boolean" and (explicit or not automation[k]) then state.cfg[k]=data[k] end end
  if type(data.bringRadius)=="number" then local allowedRadius={[0]=true,[100]=true,[300]=true,[600]=true,[1200]=true,[2500]=true,[5000]=true,[7500]=true,[10000]=true};if allowedRadius[data.bringRadius] then state.cfg.bringRadius=data.bringRadius end end
  if type(data.bringFilters)=="table" then
   local f={};for k,v in pairs(data.bringFilters) do if allowed[k] and v==true then f[k]=true end end
   if next(f)==nil or f.All then f={All=true} end;state.cfg.bringFilters=f
  end
  for _,paint in pairs(togglePainters) do paint() end;paintChips()
  bringRadiusButton.Text=state.cfg.bringRadius==0 and "Радиус: ВСЯ КАРТА" or ("Радиус: "..state.cfg.bringRadius.." studs")
  if explicit then notify("Настройки восстановлены",C.green) end
  return true
 end
end
local function export()
 local categories={};local modules={}
 for _,k in pairs(state.cache) do categories[k]=(categories[k] or 0)+1 end
 for k,m in pairs(state.metrics) do modules[k]={calls=m.calls,ok=m.ok,errors=m.errors,skipped=m.skipped,mean_ms=m.calls>0 and math.floor(m.total_ms/m.calls+.5) or 0,max_ms=m.max_ms} end
 local roots={};for _,obj in ipairs(workspace:GetChildren()) do if not (obj:IsA("Model") and Players:GetPlayerFromCharacter(obj)) and #roots<40 then roots[#roots+1]={name=obj.Name,class=obj.ClassName} end end
 return HttpService:JSONEncode({version=VERSION,schema=26,survival=state.survival,performance=state.perf,recovery=state.recovery,chest_navigation=state.chestNav,collection=metalStats,unload_info=unloadInfo,bring=bring,esp=espInfo,remembered_items=collectedTotal,unload_status=unloadStatus,tree_info=treeInfo,loot=counts,loot_status=lootStatus,chop_status=chopStatus,place_id=game.PlaceId,universe_id=game.GameId,duration_s=math.floor(os.clock()-state.started),fps=state.fps,errors=state.errors,scan_count=state.scanCount,categories=categories,config=state.cfg,modules=modules,events=state.events,workspace_roots=roots,note="Calls count local execution, not server-confirmed rewards."})
end
state.export=export
row(diag,"Копировать отчёт JSON",function()
 local report=export()
 local copy=setclipboard or toclipboard
 if type(copy)=="function" then copy(report);notify("Отчёт скопирован",C.green)
 else
  local box=new("TextBox",gui,{BackgroundColor3=C.panel,TextColor3=C.ink,TextSize=11,Font=Enum.Font.Code,Text=report,ClearTextOnFocus=false,MultiLine=true,TextWrapped=true,Size=UDim2.fromScale(.8,.5),Position=UDim2.fromScale(.1,.25)})
  local close=button(box,"Закрыть",UDim2.new(1,-75,0,0),UDim2.fromOffset(75,27),function() box:Destroy() end)
  notify("Выдели и скопируй отчёт вручную",C.muted)
 end
end)
row(diag,"Диагностика выживания",function()
 local p=player:GetAttributes();local attrs={};for k,v in pairs(p) do if type(v)=="number" or type(v)=="boolean" then attrs[k]=v end end
 local fire=state.findCamp and state.findCamp();local fa={};if fire then for k,v in pairs(fire:GetAttributes()) do if type(v)=="number" or type(v)=="boolean" then fa[k]=v end end end
 local remotes={};for _,o in ipairs(RS:GetDescendants()) do if o:IsA("RemoteFunction") or o:IsA("RemoteEvent") then local n=o.Name:lower();if contains(n,"consume") or contains(n,"heal") or contains(n,"cook") or contains(n,"fuel") then remotes[#remotes+1]=o.Name..":"..o.ClassName end end end
 state.survival.probe={player=attrs,fire=fa,remotes=remotes};notify("Диагностика выживания готова — скопируй JSON",C.green)
end)
row(diag,"Диагностика разгрузки",function()
 local list=dropRemotes();findUnstore();event("unload_probe","remotes="..#list.." gui="..#(unloadInfo.guiCandidates or {}));notify("Диагностика готова — скопируй JSON",C.green)
end)
row(diag,"Сканировать мир повторно",function() task.spawn(function() guard("rescan",rescan) end) end)
toggle(diag,"recover","Автовосстановление модулей")
row(diag,"СОХРАНИТЬ НАСТРОЙКИ",function() state.saveSettings() end)
row(diag,"ЗАГРУЗИТЬ НАСТРОЙКИ",function() state.loadSettings(true) end)
state.perfLabel=statusRow(diag,"FPS: — • средний: —")
state.rateLabel=statusRow(diag,"Сбор/мин: — • восстановления: 0")
state.survivalStats=statusRow(diag,"Еда: 0 • Лечение: 0 • Огонь: 0 • Готовка: 0")
row(diag,"Остановить модули",function() state.cfg.pickup=false;state.cfg.chop=false;state.cfg.foodFarm=false;state.cfg.scrapFarm=false;state.cfg.fuelFarm=false;state.cfg.autoEat=false;state.cfg.autoHeal=false;state.cfg.autoFire=false;state.cfg.autoCook=false;state.navCancel=true;manualUnload=false;unloadBag=nil;bring.cancel=true;if state.chestNav then state.chestNav.cancel=true end;notify("Автоматизация остановлена",C.green) end)
local lastLog=statusRow(diag,"Последнее событие: —")
local footer=label(panel,"Ошибки: 0  •  ожидание",11,UDim2.fromOffset(12,392),UDim2.fromOffset(305,23),C.muted)
local drag,origin,initial
title.Active=true
connect(title.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=i;origin=i.Position;initial=panel.Position end end)
connect(UserInputService.InputChanged,function(i)
 if drag and (i==drag or i.UserInputType==Enum.UserInputType.MouseMovement) then local d=i.Position-origin;panel.Position=UDim2.new(initial.X.Scale,initial.X.Offset+d.X,initial.Y.Scale,initial.Y.Offset+d.Y) end
end)
connect(UserInputService.InputEnded,function(i) if i==drag or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=nil end end)
local indexQueue=setmetatable({},{__mode="k"})
connect(workspace.DescendantAdded,function(o) if state.alive then if itemContainer(o) then state.itemFolders[o]=true elseif o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool") then indexQueue[o]=true end end end)
connect(workspace.DescendantRemoving,function(o) indexQueue[o]=nil;state.itemFolders[o]=nil;state.treeParts[o]=nil;if state.cache[o] then state.cache[o]=nil;unmark(o) end end)
local frames,secs=0,0
connect(RunService.Heartbeat,function(dt) frames=frames+1;secs=secs+dt;if secs>=1 then state.fps=math.floor(frames/secs+.5);frames,secs=0,0 end end)
local function loop(name,period,fn)
 task.spawn(function() while state.alive do guard(name,fn);task.wait(period) end end)
end
local function gated(name,period,active,fn)
 task.spawn(function()
  local streak=0
  while state.alive do
   if active() then
    local ok=guard(name,fn)
    if ok then streak=0;task.wait(period)
    else
     streak=streak+1;state.recovery[name]={streak=streak,last=os.clock()}
     if state.cfg.recover then state.perf.recoveries=state.perf.recoveries+1;task.wait(math.min(5,.25*2^math.min(streak,5))) else task.wait(5) end
    end
   else streak=0;task.wait(.35) end
  end
 end)
end
local function espActive() if state.cfg.rarityESP then return true end;for k in pairs(cats) do if state.cfg[k] then return true end end;return next(state.marks)~=nil end
gated("esp",.85,espActive,draw)
gated("survival",.4,function() return state.cfg.autoEat or state.cfg.autoHeal or state.cfg.autoFire or state.cfg.autoCook end,state.survivalTick)
loop("optimization",.7,state.optimizeTick)
gated("pickup",.04,function() return not bring.active and farmActive() end,function()
 local ok,result=xpcall(pickup,function(e) return tostring(e) end)
 if not ok then
  if pending.loot then if pending.loot.remaining==0 then pending.loot=nil else pending.loot.timedOut=true end end
  error(result)
 end
 return result
end)
gated("chop",.07,function() return state.cfg.chop and not bring.active end,chop)
gated("unload",.05,function() return manualUnload and not bring.active end,unload)
gated("index",.15,function() return next(indexQueue)~=nil end,function()
 local n=0;for o in pairs(indexQueue) do indexQueue[o]=nil;if o.Parent then register(o) end;n=n+1;if n>=80 then break end end
end)
loop("hud",1,function()
 local n,m=0,0;for _ in pairs(state.cache) do n=n+1 end;for _ in pairs(state.marks) do m=m+1 end
 do
  local perf=state.perf;local fps=state.fps
  if fps>0 then perf.frames=perf.frames+1;perf.fpsAvg=perf.fpsAvg+(fps-perf.fpsAvg)/perf.frames;perf.fpsMin=perf.fpsMin==0 and fps or math.min(perf.fpsMin,fps) end
  perf.itemsPerMin=math.floor(counts.confirmed*60/math.max(1,os.clock()-state.started)+.5)
  state.perfLabel.Text=string.format("FPS: %d • средний: %.0f • мин: %d",fps,perf.fpsAvg,perf.fpsMin)
  state.rateLabel.Text=string.format("Сбор/мин: %d • восстановления: %d",perf.itemsPerMin,perf.recoveries)
  local s=state.survival;state.survivalStats.Text=string.format("Еда: %d • HP: %d • Огонь: %d • Готовка: %d",s.eaten,s.healed,s.fueled,s.cooked)
  state.survivalLabel.Text="Выживание: "..((state.cfg.autoEat or state.cfg.autoHeal or state.cfg.autoFire or state.cfg.autoCook) and s.status or "выключено")
  local function fmt(x) return x>=0 and (math.floor(x).."%") or "—" end
  state.survivalVitals.Text="Голод: "..fmt(s.hunger).." • HP: "..fmt(s.health).." • Огонь: "..fmt(s.fire)
 end
 hud.Text=string.format("%d FPS  •  %d объектов  •  %d меток",state.fps,n,m)
 footer.Text="Ошибки: "..state.errors.."  •  "..(state.events[#state.events] and state.events[#state.events].kind or "готово")
 footer.TextColor3=state.errors>0 and C.red or C.muted
 espStatus.Text=string.format("ESP: %d/%d • 1200 studs",espInfo.labels,espInfo.candidates)
 bringLabel.Text=string.format("Статус: %s (%d/%d)",bring.status,bring.attempted,bring.total)
 bringProgress.Text=string.format("Новых: %d • %.1f/с",bring.observed,bring.active and (bring.observed/math.max(.1,os.clock()-(bring.startedAt or os.clock()))) or (bring.rate or 0))
 farmStatus.Text="Мешок: "..(farmActive() and lootStatus or "фарм выключен")
 farmCount.Text="Металл: "..(counts.byCategory.Scrap or 0).." • Еда: "..counts.foodCollected
 state.fuelLabel.Text="Топливо собрано: "..(counts.byCategory.Fuel or 0)
 woodLabel.Text="Брёвна: "..counts.woodCollected.." • Деревья: "..counts.treesFelled
 state.furnitureLabel.Text="Мебель собрано: "..counts.furnitureCollected
 treeStatus.Text="Рубка: "..(state.cfg.chop and (chopStatus.." • больших: "..treeInfo.bigInRange) or "выключена")
 speedLabel.Text=string.format("Пакет: %d • %d мс • цель: %d",metalStats.lastConfirmed,metalStats.lastMs,metalStats.batchSize)
 unloadLabel.Text="Разгрузка: "..unloadStatus
 local e=state.events[#state.events];lastLog.Text=e and (e.kind..": "..e.message):sub(1,60) or "Последнее событие: —"
 for _,paint in pairs(togglePainters) do paint() end
 fit()
end)
function state.stop()
 if not state.alive then return end
 state.alive=false;bring.cancel=true;state.navCancel=true;manualUnload=false;unloadBag=nil
 if state.restoreOptimization then pcall(state.restoreOptimization) end
 if state.chestNav then state.chestNav.cancel=true end
 if state.releaseUnstore then state.releaseUnstore();state.releaseUnstore=nil end
 for conn in pairs(state.dropConnections or {}) do pcall(function() conn:Disconnect() end) end
 restoreLight()
 for _,c in ipairs(state.conns) do pcall(function() c:Disconnect() end) end
 for o in pairs(state.marks) do unmark(o) end
 gui:Destroy()
end
pcall(function() state.loadSettings(false) end)
task.spawn(function() guard("initial_scan",rescan);if state.alive then notify("ECLIPSE FOREST • готово",C.green) end end)
event("start","standalone alpha; automation off at startup; saved visual preferences restored if available")
