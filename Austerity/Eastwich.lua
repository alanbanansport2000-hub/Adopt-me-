-- Austerity • local mobile HUD / no dependencies
local player = game:GetService("Players").LocalPlayer
local host = player:WaitForChild("PlayerGui")
local old = host:FindFirstChild("EastwichHUD")
if old then old:Destroy() end
local function make(kind,parent,props)
    local obj = Instance.new(kind)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local gui = make("ScreenGui",host,{Name="EastwichHUD",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=42})
local dark = Color3.fromRGB(26,32,45)
local teal = Color3.fromRGB(10,110,96)
local white = Color3.fromRGB(245,250,255)
local panel = make("Frame",gui,{Position=UDim2.new(0.035,0,0.48,0),AnchorPoint=Vector2.new(0,0.5),Size=UDim2.fromOffset(212,267),BackgroundTransparency=1})
local function button(parent,x,y,w,label)
    local b=make("TextButton",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,40),Text=label,TextColor3=white,BackgroundColor3=dark,BackgroundTransparency=0.07,Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0})
    make("UICorner",b,{CornerRadius=UDim.new(0,10)})
    return b
end
local hide=button(panel,0,0,166,"EW 2.1   •   Свернуть")
local exit=button(panel,172,0,40,"×")
local light=button(panel,0,45,212,"Ночь   •   выкл")
local aim=button(panel,0,90,212,"Прицел   •   выкл")
local view=button(panel,0,135,212,"Обзор   •   авто")
local pin=button(panel,0,180,212,"Поставить метку")
local mini=button(gui,0,0,106,"Меню  2.1")
mini.Position=UDim2.new(0.035,0,0.44,-20)
mini.Visible=false
hide.Activated:Connect(function() panel.Visible=false mini.Visible=true end)
mini.Activated:Connect(function() mini.Visible=false panel.Visible=true end)
hide.BackgroundColor3=Color3.fromRGB(40,86,197)
mini.BackgroundColor3=hide.BackgroundColor3
exit.BackgroundColor3=Color3.fromRGB(160,45,60)
local dot=make("Frame",gui,{Size=UDim2.fromOffset(5,5),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(111,255,206),BorderSizePixel=0,Visible=false})
make("UICorner",dot,{CornerRadius=UDim.new(1,0)})
make("UIStroke",dot,{Thickness=1.5,Color=Color3.new(0,0,0)})
local color=button(panel,0,225,110,"Мятный")
local fps=button(panel,116,225,96,"FPS  выкл")
local zoom=button(gui,0,0,96,"Зум  ×1")
zoom.Position=UDim2.new(0.035,0,0.44,26)
zoom.Visible=false
local zoomPanel=button(panel,116,135,96,"Зум  ×1")
view.Size=UDim2.fromOffset(110,40)
view.Text="Угол  авто"
hide.Activated:Connect(function() zoom.Visible=true end)
mini.Activated:Connect(function() zoom.Visible=false end)
local bars={}
for i,v in ipairs({{-8,0,8,2},{8,0,8,2},{0,-8,2,8},{0,8,2,8}}) do
    bars[i]=make("Frame",gui,{Position=UDim2.new(.5,v[1],.5,v[2]),AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(v[3],v[4]),BackgroundColor3=dot.BackgroundColor3,BorderSizePixel=0,Visible=false})
    make("UIStroke",bars[i],{Thickness=1,Color=Color3.new(0,0,0)})
end
local mode,shade=0,1
local shades={dot.BackgroundColor3,white,Color3.fromRGB(255,95,95),Color3.fromRGB(255,225,60)}
local names={"Мятный","Белый","Красный","Жёлтый"}
color.TextColor3=shades[1]
color.Activated:Connect(function()
    shade=shade%4+1
    color.Text=names[shade]
    color.TextColor3=shades[shade]
    dot.BackgroundColor3=shades[shade]
    for _,b in ipairs(bars) do b.BackgroundColor3=shades[shade] end
end)
aim.Activated:Connect(function()
    mode=(mode+1)%3
    dot.Visible=mode==1
    for _,b in ipairs(bars) do b.Visible=mode==2 end
    aim.Text="Прицел   •   "..({"выкл","точка","крест"})[mode+1]
    aim.BackgroundColor3=mode>0 and teal or dark
end)
local meter=make("TextLabel",gui,{Position=UDim2.new(.5,-44,0,8),Size=UDim2.fromOffset(88,30),BackgroundColor3=dark,BackgroundTransparency=.2,TextColor3=white,TextSize=15,Font=Enum.Font.GothamBold,Text="",Visible=false})
make("UICorner",meter,{CornerRadius=UDim.new(0,9)})
local counter
fps.Activated:Connect(function()
    if counter then
        counter:Disconnect()
        counter=nil
        meter.Visible=false
        fps.Text="FPS  выкл"
        fps.BackgroundColor3=dark
        return
    end
    local frames,elapsed=0,0
    fps.Text="FPS  вкл"
    fps.BackgroundColor3=teal
    meter.Visible=true
    meter.Text="FPS …"
    counter=game:GetService("RunService").RenderStepped:Connect(function(dt)
        frames=frames+1
        elapsed=elapsed+dt
        if elapsed>=.5 then
            meter.Text=math.floor(frames/elapsed+.5).." FPS"
            frames,elapsed=0,0
        end
    end)
end)
local banner=make("TextLabel",gui,{Position=UDim2.new(.5,-130,.18,0),Size=UDim2.fromOffset(260,40),BackgroundColor3=teal,TextColor3=white,TextSize=16,Font=Enum.Font.GothamBold,Text="EASTWICH 2.1   •   Загружено"})
make("UICorner",banner,{CornerRadius=UDim.new(0,10)})
task.delay(3,function() if banner.Parent then banner:Destroy() end end)
local effect=make("ColorCorrectionEffect",game:GetService("Lighting"),{Name="EastwichLight",Enabled=false,Brightness=0.14,Contrast=-0.12})
light.Activated:Connect(function()
    effect.Enabled=not effect.Enabled
    light.Text=effect.Enabled and "Ночь   •   вкл" or "Ночь   •   выкл"
    light.BackgroundColor3=effect.Enabled and teal or dark
end)
local cam,before,chosen,angleSetting
local factor=1
local function labels()
    view.Text=angleSetting and "Угол  "..angleSetting.."°" or "Угол  авто"
    view.BackgroundColor3=angleSetting and teal or dark
    for _,b in ipairs({zoom,zoomPanel}) do
        b.Text="Зум  ×"..factor
        b.BackgroundColor3=factor>1 and teal or dark
    end
end
local function release()
    if cam and cam.Parent and cam.FieldOfView==chosen then cam.FieldOfView=before end
    cam,before,chosen=nil,nil,nil
end
local function restore()
    release()
    angleSetting,factor=nil,1
    labels()
end
local function apply()
    local current=workspace.CurrentCamera
    if not current then restore() return end
    if cam~=current then release() end
    if not angleSetting and factor==1 then release() labels() return end
    if not cam or current.FieldOfView~=chosen then before=current.FieldOfView end
    cam=current
    local base=angleSetting or before
    cam.FieldOfView=factor==1 and base or math.deg(2*math.atan(math.tan(math.rad(base)/2)/factor))
    chosen=cam.FieldOfView
    labels()
end
view.Activated:Connect(function()
    angleSetting=({[0]=85,[85]=100})[angleSetting or 0]
    apply()
end)
local function cycleZoom()
    factor=factor==1 and 2 or factor==2 and 4 or 1
    apply()
end
zoom.Activated:Connect(cycleZoom)
zoomPanel.Activated:Connect(cycleZoom)
local target,conn
local function clear()
    if conn then conn:Disconnect() conn=nil end
    target=nil
    pin.Text="Поставить метку"
    pin.BackgroundColor3=dark
end
local function root()
    return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local arrows={"↑","↗","→","↘","↓","↙","←","↖"}
local function update()
    local body,c=root(),workspace.CurrentCamera
    if not body or not c then pin.Text="Метка   •   ожидание" return end
    local delta=target-body.Position
    local look=c.CFrame.LookVector
    local angle=math.atan2(delta.X,-delta.Z)-math.atan2(look.X,-look.Z)
    local arrow=arrows[math.floor(angle*4/math.pi+0.5)%8+1]
    if delta.X^2+delta.Z^2<9 then arrow=delta.Y>4 and "Выше" or delta.Y< -4 and "Ниже" or "Здесь" end
    pin.Text=arrow.."   "..math.floor(delta.Magnitude+0.5).." studs    ×"
end
pin.Activated:Connect(function()
    if target then clear() return end
    local body=root()
    if not body then pin.Text="Сначала войди в игру" return end
    target=body.Position
    pin.BackgroundColor3=teal
    local elapsed=0
    conn=game:GetService("RunService").Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt
        if elapsed>=0.15 then elapsed=0 update() end
    end)
    update()
end)
local change=workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(restore)
gui.Destroying:Connect(function()
    change:Disconnect()
    if conn then conn:Disconnect() end
    if cam and cam.Parent and cam.FieldOfView==chosen then cam.FieldOfView=before end
    if counter then counter:Disconnect() end
    effect:Destroy()
end)
exit.Activated:Connect(function() gui:Destroy() end)
