-- ECLIPSE FOREST | 0.1.0-ALPHA | standalone, no key UI
-- Independent implementation. Game object names are hypotheses from public references.
-- No external loaders, credential handling or automatic telemetry transmission.
local VERSION = "0.1.0-ALPHA"
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.EclipseForest and env.EclipseForest.stop then pcall(env.EclipseForest.stop) end
local state = {alive=true, started=os.clock(), errors=0, events={}, metrics={}, cache={}, marks={}, conns={}, cfg={chest=false,resource=false,food=false,enemy=false,child=false,tree=false,rare=false,light=false,pickup=false,chop=false,range=450,radius=12}, fps=0, scanCount=0, busy=false, lastNotice=0}
env.EclipseForest = state
local C = {base=Color3.fromRGB(17,20,31),panel=Color3.fromRGB(28,34,49),ink=Color3.fromRGB(232,239,252),muted=Color3.fromRGB(150,163,190),accent=Color3.fromRGB(106,118,255),green=Color3.fromRGB(73,211,158),red=Color3.fromRGB(255,102,113)}
local cats = {chest=Color3.fromRGB(250,190,64),resource=Color3.fromRGB(105,210,244),food=Color3.fromRGB(126,227,107),enemy=C.red,child=Color3.fromRGB(236,125,245),tree=Color3.fromRGB(92,181,115),rare=Color3.fromRGB(180,141,255)}
local names = {
 resource={"log","coal","fuel canister","oil barrel","bolt","sheet metal","tyre","broken fan","old radio","old car engine","scrap","washing machine"},
 food={"apple","berry","carrot","steak","morsel","raw meat","cooked meat","cake","chilli","sandwich"},
 enemy={"wolf","alpha wolf","bear","polar bear","cultist","crossbow cultist","deer"},
 rare={"diamond","cultist gem","good sack","good axe","rifle","revolver","medkit","bandage","riot shield","strong axe","tactical shotgun"}
}
local function contains(s,t) return string.find(s,t,1,true) ~= nil end
local function classify(obj)
 if not (obj:IsA("Model") or obj:IsA("BasePart")) then return nil end
 if obj:IsA("Model") and Players:GetPlayerFromCharacter(obj) then return nil end
 local n=string.lower(obj.Name)
 if contains(n,"lost child") then return "child" end
 if contains(n,"chest") then return "chest" end
 if n=="small tree" or n=="big tree" or n=="tree" then return "tree" end
 for _,cat in ipairs({"rare","enemy","food","resource"}) do
  for _,v in ipairs(names[cat]) do if n==v then return cat end end
 end
 return nil
end
local function part(obj)
 if obj:IsA("BasePart") then return obj end
 return obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Trunk") or obj:FindFirstChildWhichIsA("BasePart",true)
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
local notify,refresh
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
  if notify and os.clock()-state.lastNotice>2 then state.lastNotice=os.clock();notify("Ошибка: "..name,C.red) end
 elseif res==false then m.skipped=m.skipped+1
 else m.ok=m.ok+1 end
 return ok,res
end
local function connect(signal,fn)
 local c=signal:Connect(fn);table.insert(state.conns,c);return c
end
local parent=player:WaitForChild("PlayerGui")
if type(gethui)=="function" then local ok,p=pcall(gethui);if ok and p then parent=p end end
local gui=new("ScreenGui",parent,{Name="EclipseForest",ResetOnSpawn=false,IgnoreGuiInset=false,DisplayOrder=80})
local panel=new("Frame",gui,{BackgroundColor3=C.base,BorderSizePixel=0,Size=UDim2.fromOffset(310,342),Position=UDim2.new(.5,-155,.5,-171),ClipsDescendants=true});round(panel,14)
new("UIStroke",panel,{Color=C.accent,Transparency=.55,Thickness=1})
local scale=new("UIScale",panel,{Scale=1})
local function fit()
 local cam=workspace.CurrentCamera
 if cam then local v=cam.ViewportSize;scale.Scale=math.min(1,math.max(.55,math.min((v.X-20)/310,(v.Y-20)/342))) end
end
fit()
local function label(p,text,size,pos,sz,col)
 return new("TextLabel",p,{BackgroundTransparency=1,Text=text,TextColor3=col or C.ink,TextSize=size,Font=Enum.Font.GothamMedium,Position=pos,Size=sz,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(p,text,pos,sz,cb)
 local b=new("TextButton",p,{BackgroundColor3=C.panel,BorderSizePixel=0,Text=text,TextColor3=C.ink,TextSize=12,Font=Enum.Font.GothamMedium,Position=pos,Size=sz,AutoButtonColor=true});round(b,8)
 connect(b.Activated,function() guard("ui:"..text,cb) end);return b
end
local title=label(panel,"ECLIPSE / FOREST",18,UDim2.fromOffset(12,5),UDim2.fromOffset(230,27))
label(panel,"99 NIGHTS  •  "..VERSION,10,UDim2.fromOffset(13,32),UDim2.fromOffset(230,15),C.muted)
button(panel,"—",UDim2.fromOffset(270,9),UDim2.fromOffset(30,30),function() panel.Visible=false end)
local orb=button(gui,"E",UDim2.new(0,10,.5,-21),UDim2.fromOffset(42,42),function() panel.Visible=not panel.Visible end);orb.BackgroundColor3=C.accent
local hud=label(panel,"Инициализация",11,UDim2.fromOffset(12,50),UDim2.fromOffset(290,17),C.green)
local bar=new("Frame",panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(10,73),Size=UDim2.fromOffset(290,30)})
local content=new("Frame",panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(10,108),Size=UDim2.fromOffset(290,193)})
local pages,tabButtons={},{}
local function tab(name,x)
 local page=new("ScrollingFrame",content,{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,Visible=false})
 local layout=new("UIListLayout",page,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
 pages[name]=page
 tabButtons[name]=button(bar,name,UDim2.fromOffset(x,0),UDim2.fromOffset(94,29),function()
  for k,v in pairs(pages) do v.Visible=k==name;tabButtons[k].BackgroundColor3=k==name and C.accent or C.panel end
 end)
 return page
end
local esp=tab("ESP",0);local farm=tab("Выживание",98);local diag=tab("Лаборатория",196)
pages.ESP.Visible=true;tabButtons.ESP.BackgroundColor3=C.accent
local function row(p,txt,cb)
 return button(p,txt,UDim2.new(),UDim2.new(1,-4,0,31),cb)
end
local togglePainters={}
local function toggle(p,key,txt)
 local b
 local function paint() b.Text=txt.."  ·  "..(state.cfg[key] and "ВКЛ" or "ВЫКЛ");b.BackgroundColor3=state.cfg[key] and Color3.fromRGB(44,100,86) or C.panel end
 b=row(p,txt,function() state.cfg[key]=not state.cfg[key];event("toggle",key.."="..tostring(state.cfg[key]));paint() end);togglePainters[key]=paint;paint()
end
for _,v in ipairs({{"chest","Сундуки"},{"rare","Ценные предметы"},{"child","Пропавшие дети"},{"enemy","Противники"},{"resource","Ресурсы"},{"food","Еда"},{"tree","Деревья"}}) do toggle(esp,v[1],v[2]) end
local rangeBtn
rangeBtn=row(esp,"Дальность: 450",function() local nextRange={[150]=300,[300]=450,[450]=800,[800]=150};state.cfg.range=nextRange[state.cfg.range] or 450;rangeBtn.Text="Дальность: "..state.cfg.range end)
local originalLight
local function restoreLight()
 if originalLight then for k,v in pairs(originalLight) do pcall(function() Lighting[k]=v end) end;originalLight=nil end
end
local lightBtn
lightBtn=row(farm,"Полная яркость · ВЫКЛ",function()
 state.cfg.light=not state.cfg.light
 if state.cfg.light then
  originalLight={Brightness=Lighting.Brightness,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,FogEnd=Lighting.FogEnd}
  Lighting.Brightness=3;Lighting.Ambient=Color3.fromRGB(180,180,180);Lighting.OutdoorAmbient=Color3.fromRGB(180,180,180);Lighting.FogEnd=100000
 else restoreLight() end
 lightBtn.Text="Полная яркость · "..(state.cfg.light and "ВКЛ" or "ВЫКЛ")
end)
toggle(farm,"pickup","Автоподбор рядом [LAB]")
toggle(farm,"chop","Автоудар топором рядом [LAB]")
local radiusBtn
radiusBtn=row(farm,"Радиус: 12 studs",function() state.cfg.radius=state.cfg.radius==8 and 12 or state.cfg.radius==12 and 16 or 8;radiusBtn.Text="Радиус: "..state.cfg.radius.." studs" end)
local function register(obj)
 local cat=classify(obj)
 if not cat then return end
 if obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") and classify(obj.Parent) then return end
 state.cache[obj]=cat
end
local function unmark(obj)
 local v=state.marks[obj];if v then v.gui:Destroy();v.hl:Destroy();state.marks[obj]=nil end
end
local function rescan()
 if state.busy then return false end
 state.busy=true
 local objects=workspace:GetDescendants()
 for i,obj in ipairs(objects) do
  if not state.alive then state.busy=false;return false end
  if obj.Parent then register(obj) end
  if i%400==0 then task.wait() end
 end
 state.scanCount=state.scanCount+1;state.busy=false;event("scan","objects="..#objects);return true
end
local function nearest(cat,limit)
 local r=root();if not r then return nil end
 local best,d=nil,limit or math.huge
 for o,k in pairs(state.cache) do
  if o.Parent and (not cat or k==cat) then local p=part(o);if p then local distance=(p.Position-r.Position).Magnitude;if distance<d then best,d=o,distance end end end
 end
 return best,d
end
row(farm,"Навигация: ближайший сундук",function()
 local o,d=nearest("chest");if not o then notify("Сундук не найден",C.muted);return false end
 notify(o.Name.." • "..math.floor(d).." studs",C.green);state.cfg.chest=true;return true
end)
local toast=label(gui,"",12,UDim2.new(1,-260,0,12),UDim2.fromOffset(248,31),C.ink);toast.BackgroundTransparency=.12;toast.BackgroundColor3=C.panel;toast.Visible=false;round(toast,8)
local toastId=0
notify=function(msg,col)
 toastId=toastId+1;local id=toastId;toast.Text="  "..msg;toast.TextColor3=col or C.ink;toast.Visible=true
 task.delay(3,function() if state.alive and id==toastId then toast.Visible=false end end)
end
local function mark(o,cat,p,d)
 local v=state.marks[o]
 if not v then
  local h=new("Highlight",gui,{Adornee=o,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillColor=cats[cat],OutlineColor=cats[cat],FillTransparency=.82,OutlineTransparency=.1})
  local b=new("BillboardGui",gui,{Adornee=p,AlwaysOnTop=true,Size=UDim2.fromOffset(140,25),StudsOffset=Vector3.new(0,2.5,0),MaxDistance=state.cfg.range})
  local t=label(b,"",11,UDim2.new(),UDim2.fromScale(1,1),cats[cat]);t.TextXAlignment=Enum.TextXAlignment.Center;t.TextStrokeTransparency=.35
  v={gui=b,hl=h,text=t};state.marks[o]=v
 end
 v.gui.Adornee=p;v.gui.MaxDistance=state.cfg.range;v.text.Text=o.Name.."  ["..math.floor(d).."]"
end
local function draw()
 local enabled=false;for k in pairs(cats) do if state.cfg[k] then enabled=true;break end end
 if not enabled then for o in pairs(state.marks) do unmark(o) end;return false end
 local r=root()
 if not r then return false end
 local candidates={}
 for o,k in pairs(state.cache) do
  if not o.Parent then state.cache[o]=nil;unmark(o)
  elseif state.cfg[k] then
   local p=part(o)
   if p then local d=(p.Position-r.Position).Magnitude;if d<=state.cfg.range then candidates[#candidates+1]={o=o,k=k,p=p,d=d} end end
  end
 end
 table.sort(candidates,function(a,b) return a.d<b.d end)
 local keep={}
 for i=1,math.min(28,#candidates) do local v=candidates[i];keep[v.o]=true;mark(v.o,v.k,v.p,v.d) end
 for o in pairs(state.marks) do if not keep[o] then unmark(o) end end
 return true
end
local lastPickup=setmetatable({},{__mode="k"})
local function pickup()
 if not state.cfg.pickup then return false end
 if type(fireproximityprompt)~="function" then state.cfg.pickup=false;error("fireproximityprompt unavailable") end
 local r=root();if not r then return false end
 local best,dist=nil,math.huge
 for o,k in pairs(state.cache) do
  if o.Parent and (k=="resource" or k=="food" or k=="rare") then
   local p=part(o)
   if p then
    local d=(p.Position-r.Position).Magnitude
    if d<=state.cfg.radius and d<dist then
     local prompt=o:FindFirstChildWhichIsA("ProximityPrompt",true)
     if prompt and prompt.Enabled and d<=prompt.MaxActivationDistance and os.clock()-(lastPickup[prompt] or -100)>3 then best,dist=prompt,d end
    end
   end
  end
 end
 if not best then return false end
 lastPickup[best]=os.clock();fireproximityprompt(best);event("pickup","prompt fired; outcome unverified");return true
end
local function chop()
 if not state.cfg.chop then return false end
 local char=player.Character;local tool=char and char:FindFirstChildWhichIsA("Tool")
 if not tool or not contains(string.lower(tool.Name),"axe") then return false end
 local o=nearest("tree",state.cfg.radius)
 if not o then return false end
 tool:Activate();event("chop","tool activation; outcome unverified");return true
end
local function export()
 local counts={};local modules={}
 for _,k in pairs(state.cache) do counts[k]=(counts[k] or 0)+1 end
 for k,m in pairs(state.metrics) do modules[k]={calls=m.calls,ok=m.ok,errors=m.errors,skipped=m.skipped,mean_ms=m.calls>0 and math.floor(m.total_ms/m.calls+.5) or 0,max_ms=m.max_ms} end
 local roots={};for _,obj in ipairs(workspace:GetChildren()) do if not (obj:IsA("Model") and Players:GetPlayerFromCharacter(obj)) and #roots<40 then roots[#roots+1]={name=obj.Name,class=obj.ClassName} end end
 return HttpService:JSONEncode({version=VERSION,schema=1,place_id=game.PlaceId,universe_id=game.GameId,duration_s=math.floor(os.clock()-state.started),fps=state.fps,errors=state.errors,scan_count=state.scanCount,categories=counts,config=state.cfg,modules=modules,events=state.events,workspace_roots=roots,note="Calls count local execution, not server-confirmed rewards."})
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
row(diag,"Сканировать мир повторно",function() task.spawn(function() guard("rescan",rescan) end) end)
row(diag,"Сбросить счётчики",function() state.errors=0;state.events={};state.metrics={};state.started=os.clock();notify("Диагностика сброшена",C.green) end)
row(diag,"Остановить модули",function() state.cfg.pickup=false;state.cfg.chop=false;notify("Автоматизация остановлена",C.green) end)
local lastLog=row(diag,"Последнее событие: —",function() local e=state.events[#state.events];if e then notify(e.kind..": "..e.message,C.muted) end end)
local footer=label(panel,"Ошибки: 0  •  ожидание",11,UDim2.fromOffset(12,310),UDim2.fromOffset(285,23),C.muted)
local drag,origin,initial
title.Active=true
connect(title.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=i;origin=i.Position;initial=panel.Position end end)
connect(UserInputService.InputChanged,function(i)
 if drag and (i==drag or i.UserInputType==Enum.UserInputType.MouseMovement) then local d=i.Position-origin;panel.Position=UDim2.new(initial.X.Scale,initial.X.Offset+d.X,initial.Y.Scale,initial.Y.Offset+d.Y) end
end)
connect(UserInputService.InputEnded,function(i) if i==drag or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=nil end end)
connect(workspace.DescendantAdded,function(o) if state.alive then guard("index",function() register(o) end) end end)
connect(workspace.DescendantRemoving,function(o) if state.cache[o] then state.cache[o]=nil;unmark(o) end end)
local frames,secs=0,0
connect(RunService.Heartbeat,function(dt) frames=frames+1;secs=secs+dt;if secs>=1 then state.fps=math.floor(frames/secs+.5);frames,secs=0,0 end end)
local function loop(name,period,fn)
 task.spawn(function() while state.alive do guard(name,fn);task.wait(period) end end)
end
loop("esp",.65,draw)
loop("pickup",.8,function() if state.cfg.pickup then return pickup() end;return false end)
loop("chop",.65,function() if state.cfg.chop then return chop() end;return false end)
loop("hud",1,function()
 local n,m=0,0;for _ in pairs(state.cache) do n=n+1 end;for _ in pairs(state.marks) do m=m+1 end
 hud.Text=string.format("%d FPS  •  %d объектов  •  %d меток",state.fps,n,m)
 footer.Text="Ошибки: "..state.errors.."  •  "..(state.events[#state.events] and state.events[#state.events].kind or "готово")
 footer.TextColor3=state.errors>0 and C.red or C.muted
 local e=state.events[#state.events];lastLog.Text=e and (e.kind..": "..e.message):sub(1,60) or "Последнее событие: —"
 for _,paint in pairs(togglePainters) do paint() end
 fit()
end)
function state.stop()
 state.alive=false
 restoreLight()
 for _,c in ipairs(state.conns) do pcall(function() c:Disconnect() end) end
 for o in pairs(state.marks) do unmark(o) end
 gui:Destroy()
end
task.spawn(function() guard("initial_scan",rescan);if state.alive then notify("ECLIPSE FOREST • готово",C.green) end end)
event("start","standalone alpha; features off by default")
