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
local panel = make("Frame",gui,{Position=UDim2.new(0.035,0,0.44,0),AnchorPoint=Vector2.new(0,0.5),Size=UDim2.fromOffset(186,222),BackgroundTransparency=1})
local function button(parent,x,y,w,label)
    local b=make("TextButton",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,40),Text=label,TextColor3=white,BackgroundColor3=dark,BackgroundTransparency=0.07,Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0})
    make("UICorner",b,{CornerRadius=UDim.new(0,10)})
    return b
end
local hide=button(panel,0,0,140,"EASTWICH   −")
local exit=button(panel,146,0,40,"×")
local light=button(panel,0,45,186,"Свет   •   выкл")
local aim=button(panel,0,90,186,"Прицел   •   выкл")
local view=button(panel,0,135,186,"Обзор   •   авто")
local pin=button(panel,0,180,186,"Поставить метку")
local mini=button(gui,0,0,54,"EW")
mini.Position=UDim2.new(0.035,0,0.44,-20)
mini.Visible=false
hide.Activated:Connect(function() panel.Visible=false mini.Visible=true end)
mini.Activated:Connect(function() mini.Visible=false panel.Visible=true end)
local dot=make("Frame",gui,{Size=UDim2.fromOffset(5,5),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(111,255,206),BorderSizePixel=0,Visible=false})
make("UICorner",dot,{CornerRadius=UDim.new(1,0)})
make("UIStroke",dot,{Thickness=1.5,Color=Color3.new(0,0,0)})
aim.Activated:Connect(function()
    dot.Visible=not dot.Visible
    aim.Text=dot.Visible and "Прицел   •   вкл" or "Прицел   •   выкл"
    aim.BackgroundColor3=dot.Visible and teal or dark
end)
local effect=make("ColorCorrectionEffect",game:GetService("Lighting"),{Name="EastwichLight",Enabled=false,Brightness=0.14,Contrast=-0.12})
light.Activated:Connect(function()
    effect.Enabled=not effect.Enabled
    light.Text=effect.Enabled and "Свет   •   вкл" or "Свет   •   выкл"
    light.BackgroundColor3=effect.Enabled and teal or dark
end)
local cam,before,chosen
local function restore()
    if cam and cam.Parent and cam.FieldOfView==chosen then cam.FieldOfView=before end
    cam,before,chosen=nil,nil,nil
    view.Text="Обзор   •   авто"
    view.BackgroundColor3=dark
end
view.Activated:Connect(function()
    local current=workspace.CurrentCamera
    if current~=cam then restore() end
    if not current then return end
    if chosen==100 then restore() return end
    if not cam then cam=current before=cam.FieldOfView end
    chosen=chosen and 100 or 85
    cam.FieldOfView=chosen
    view.Text="Обзор   •   "..chosen.."°"
    view.BackgroundColor3=teal
end)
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
    effect:Destroy()
end)
exit.Activated:Connect(function() gui:Destroy() end)
