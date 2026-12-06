-- ECLIPSE | Melt & Steal an Egg v1.0
-- Independent, keyless client-side prototype. No external downloads or remote guessing.
local Players = game:GetService('Players')
local Workspace = game:GetService('Workspace')
local TweenService = game:GetService('TweenService')
local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.ECLIPSE_MELT_CLEANUP then pcall(env.ECLIPSE_MELT_CLEANUP) end
local alive, auto, busy = true, false, false
local connections = {}
local function connect(signal, fn) local c=signal:Connect(fn); table.insert(connections,c); return c end
local function root() local c=player.Character; return c and c:FindFirstChild('HumanoidRootPart') end
local first = root() or (player.Character or player.CharacterAdded:Wait()):WaitForChild('HumanoidRootPart',10)
local home = first and first.CFrame
local function pos(o)
    if not o or not o.Parent then return nil end
    if o:IsA('BasePart') then return o.Position end
    if o:IsA('Attachment') then return o.WorldPosition end
    if o:IsA('Model') then local ok,c=pcall(o.GetPivot,o); if ok then return c.Position end end
    local p=o:FindFirstChildWhichIsA('BasePart',true)
    return p and p.Position
end
local function low(s) return string.lower(tostring(s or '')) end
local function has(s,words) for _,w in ipairs(words) do if string.find(s,w,1,true) then return true end end return false end
local function labelOf(o) return o and o:GetFullName() or '?' end
local function promptText(o) return low(o.ActionText..' '..o.ObjectText..' '..o.Parent.Name) end
local function isPickup(o)
    local s=promptText(o)
    return o.Enabled and has(s,{'steal','pick up','pickup','collect','grab','take','укра','подобр','забра'}) and not has(s,{'cash','coin','reward','shop','buy','claim','place','sell','index','offline'})
end
local function isEgg(o)
    local n=low(o.Name)
    if not has(n,{'egg','frozen','iceegg','ice_egg','яйц'}) then return false end
    if has(n,{'spawn','folder','template','shop','icon','eventui','index','display','pen','container','eggs'}) then return false end
    return o:IsA('Model') or (o:IsA('BasePart') and not o:FindFirstAncestorWhichIsA('Model'))
end
local function zoneIndex(o)
    local n=low(o.Name)
    if not has(n,{'zone','area','world','map','stage','level','зона','карта'}) then return nil end
    return tonumber(n:match('%d+'))
end
local cache={zones={},eggs={},prompts={},spawns={}}
local lastScan=0
local function scan(force)
    if not force and os.clock()-lastScan<1.5 then return cache end
    local c={zones={},eggs={},prompts={},spawns={}}
    for _,o in ipairs(Workspace:GetDescendants()) do
        if o:IsA('ProximityPrompt') then if o.Parent then table.insert(c.prompts,o) end
        elseif o:IsA('SpawnLocation') then table.insert(c.spawns,o)
        elseif o:IsA('Model') or o:IsA('BasePart') or o:IsA('Folder') then
            local z=zoneIndex(o)
            if z and pos(o) then table.insert(c.zones,{object=o,index=z}) end
            if isEgg(o) and pos(o) then table.insert(c.eggs,o) end
        end
    end
    table.sort(c.zones,function(a,b) if a.index==b.index then return a.object:GetFullName()<b.object:GetFullName() end return a.index>b.index end)
    cache=c; lastScan=os.clock(); return c
end
local function nearest(items,position,point,filter)
    local best,dist=nil,math.huge
    for _,o in ipairs(items) do if o.Parent and (not filter or filter(o)) then local p=point(o); if p then local d=(p-position).Magnitude; if d<dist then best,dist=o,d end end end end
    return best,dist
end
local gui=Instance.new('ScreenGui'); gui.Name='ECLIPSE_MELT_EGG'; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local parent=player:WaitForChild('PlayerGui'); if gethui then local ok,p=pcall(gethui); if ok and p then parent=p end end
gui.Parent=parent
local function make(class,props,p) local o=Instance.new(class); for k,v in pairs(props) do o[k]=v end; o.Parent=p; return o end
local function round(o,r) make('UICorner',{CornerRadius=UDim.new(0,r)},o) end
local panel=make('Frame',{Size=UDim2.fromOffset(292,326),Position=UDim2.new(.5,-146,.5,-163),BackgroundColor3=Color3.fromRGB(19,23,35),BorderSizePixel=0},gui); round(panel,15)
make('UIStroke',{Color=Color3.fromRGB(72,84,113),Thickness=1,Transparency=.25},panel)
local header=make('Frame',{Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,Active=true},panel)
make('TextLabel',{Position=UDim2.fromOffset(13,5),Size=UDim2.new(1,-60,0,20),BackgroundTransparency=1,Text='ECLIPSE • MELT EGG',TextColor3=Color3.fromRGB(235,240,255),Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},header)
make('TextLabel',{Position=UDim2.fromOffset(13,25),Size=UDim2.new(1,-60,0,13),BackgroundTransparency=1,Text='v1.0  /  KEYLESS',TextColor3=Color3.fromRGB(146,162,195),Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},header)
local mini=make('TextButton',{Position=UDim2.new(1,-42,0,8),Size=UDim2.fromOffset(32,28),Text='−',TextSize=22,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(220,230,255),BackgroundColor3=Color3.fromRGB(43,51,70)},header); round(mini,8)
local body=make('ScrollingFrame',{Position=UDim2.fromOffset(10,46),Size=UDim2.new(1,-20,1,-100),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},panel)
make('UIListLayout',{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},body)
local status=make('TextLabel',{Position=UDim2.new(0,12,1,-50),Size=UDim2.new(1,-24,0,44),BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,Font=Enum.Font.Gotham,TextSize=11,TextColor3=Color3.fromRGB(170,192,225),Text='Готово'},panel)
local function say(s) if alive then status.Text=s; print('[ECLIPSE EGG] '..s) end end
local order=0
local function button(text,fn)
    order=order+1
    local b=make('TextButton',{Size=UDim2.new(1,-5,0,34),LayoutOrder=order,Text=text,TextColor3=Color3.fromRGB(235,240,255),Font=Enum.Font.GothamMedium,TextSize=13,BackgroundColor3=Color3.fromRGB(39,48,67),AutoButtonColor=true},body); round(b,8)
    connect(b.Activated,function() if not alive then return end; task.spawn(function() local ok,e=pcall(fn,b); if not ok then say('Ошибка: '..tostring(e):sub(1,140)) end end) end)
    return b
end
local collapsed=false
connect(mini.Activated,function() collapsed=not collapsed; body.Visible=not collapsed; status.Visible=not collapsed; panel.Size=UDim2.fromOffset(292,collapsed and 44 or 326); mini.Text=collapsed and '+' or '−' end)
local UIS=game:GetService('UserInputService'); local dragging,dragStart,startPos,dragInput
connect(header.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true; dragStart=i.Position; startPos=panel.Position; dragInput=i end end)
connect(UIS.InputChanged,function(i) if dragging and (i==dragInput or i.UserInputType==Enum.UserInputType.MouseMovement) then local d=i.Position-dragStart; panel.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end end)
connect(UIS.InputEnded,function(i) if i==dragInput or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
local function tp(cf)
    local r=root(); if not r then say('Персонаж не загружен'); return false end
    r.AssemblyLinearVelocity=Vector3.zero; r.AssemblyAngularVelocity=Vector3.zero; r.CFrame=cf
    task.wait(.25)
    if not root() or (root().Position-cf.Position).Magnitude>18 then say('Перемещение не подтверждено: возможен откат сервера'); return false end
    return true
end
local function goHome()
    local r=root(); if not r then return false end
    local cf=home
    if player.RespawnLocation then cf=player.RespawnLocation.CFrame*CFrame.new(0,4,0) end
    if not cf then local o=nearest(scan().spawns,r.Position,pos); if o then cf=o.CFrame*CFrame.new(0,4,0) end end
    if not cf then say('Спавн не найден. Сохрани точку вручную'); return false end
    if tp(cf) then say('Перемещение на сохранённый спавн'); return true end
    return false
end
local function goLast()
    local r=root(); if not r then return end
    local z=scan(true).zones[1]; if not z then say('Нумерованные зоны не найдены. Проверь диагностику'); return end
    local o=z.object; local p=pos(o)
    local marker=o:FindFirstChild('Spawn',true) or o:FindFirstChild('Entrance',true) or o:FindFirstChild('Teleport',true)
    if marker and pos(marker) then p=pos(marker) end
    if not p then say('Нет позиции зоны'); return end
    if tp(CFrame.new(p+Vector3.new(0,5,0))) then say('Зона '..z.index..': '..o.Name) end
end
local function pickup(maxRange)
    local r=root(); if not r then return false end
    local p,d=nearest(scan().prompts,r.Position,function(o) return pos(o.Parent) end,isPickup)
    if not p then say('Активная кнопка подбора не обнаружена'); return false end
    if d>maxRange then say('Подбор слишком далеко: '..math.floor(d)); return false end
    if d>p.MaxActivationDistance then say('Подойди к питомцу ближе'); return false end
    if type(fireproximityprompt)=='function' then local ok,e=pcall(fireproximityprompt,p); if not ok then say(tostring(e)); return false end
    else local ok=pcall(function() p:InputHoldBegin(); task.wait(p.HoldDuration+.05); p:InputHoldEnd() end); if not ok then return false end end
    say('Запрос подбора: '..p.ObjectText..' (результат не подтверждён)'); return true
end
local function flameTool()
    local ch=player.Character; if not ch then return nil end
    local function find(parent) if not parent then return nil end; for _,o in ipairs(parent:GetChildren()) do if o:IsA('Tool') and has(low(o.Name),{'flame','fire','torch','burn','огнем','плам'}) then return o end end end
    local t=find(ch); if t then return t end
    t=find(player:FindFirstChildOfClass('Backpack')); local h=ch:FindFirstChildOfClass('Humanoid'); if t and h then h:EquipTool(t); task.wait(.1); return t end
end
local function melt()
    local r=root(); if not r then return false end
    local egg,d=nearest(scan().eggs,r.Position,pos)
    if not egg or d>18 then say('Подойди к яйцу (поиск в радиусе 18 studs)'); return false end
    local tool=flameTool(); if not tool then say('Огнемёт не найден среди Tool'); return false end
    -- Run the equipped tool's normal activation for one second, never fabricate server damage.
    local deadline=os.clock()+1
    repeat if not alive or not egg.Parent or not tool.Parent then break end; pcall(tool.Activate,tool); task.wait(.12); pcall(tool.Deactivate,tool); task.wait(.03) until os.clock()>=deadline
    say('Плавление: 1 секунда активации, результат зависит от сервера')
    return true
end
local autoBtn
button('Телепорт на последнюю зону',function() goLast() end)
button('Телепорт на спавн',function() goHome() end)
button('Сохранить текущую точку как спавн',function() if root() then home=root().CFrame; say('Точка возврата сохранена') end end)
button('Подобрать доступного питомца',function() if busy then return end; busy=true; local ok,e=pcall(pickup,25); busy=false; if not ok then say(tostring(e)) end end)
button('Плавить яйцо 1 секунду',function() if busy then return end; busy=true; local ok,e=pcall(melt); busy=false; if not ok then say(tostring(e)) end end)
autoBtn=button('Автоплавление + подбор: ВЫКЛ',function(b) auto=not auto; b.Text='Автоплавление + подбор: '..(auto and 'ВКЛ' or 'ВЫКЛ'); b.BackgroundColor3=auto and Color3.fromRGB(37,104,78) or Color3.fromRGB(39,48,67); say(auto and 'Автоматический режим включён' or 'Автоматический режим остановлен') end)
button('Диагностика / сканирование',function()
    local c=scan(true); say(('Зоны: %d | Яйца: %d | Prompts: %d'):format(#c.zones,#c.eggs,#c.prompts))
    for i=1,math.min(20,#c.zones) do print('[ZONE]',c.zones[i].index,labelOf(c.zones[i].object)) end
    for i=1,math.min(20,#c.eggs) do print('[EGG]',labelOf(c.eggs[i])) end
    for i=1,math.min(30,#c.prompts) do local p=c.prompts[i]; print('[PROMPT]',p.ActionText,p.ObjectText,labelOf(p),p.Enabled) end
end)
button('Выгрузить меню',function() env.ECLIPSE_MELT_CLEANUP() end)
env.ECLIPSE_MELT_CLEANUP=function() alive=false; auto=false; for _,c in ipairs(connections) do c:Disconnect() end; if gui.Parent then gui:Destroy() end end
if game.PlaceId~=111605641107400 then say('Внимание: PlaceId отличается от основного режима') else say('Меню загружено. Сохрани спавн, если ты не на базе.') end
task.spawn(function() while alive do if auto and not busy then busy=true; local ok,e=pcall(function() if not pickup(18) then melt() end end); busy=false; if not ok then say('Ошибка авто: '..tostring(e):sub(1,120)) end end; task.wait(.4) end end)
