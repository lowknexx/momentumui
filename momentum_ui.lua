-- momentum_ui.lua | Momentum UI library
local Momentum={}
function Momentum.CreateWindow(selfOrOptions,maybeOptions)
    local windowOptions=selfOrOptions
    if selfOrOptions==Momentum then windowOptions=maybeOptions end
    windowOptions=windowOptions or {}
    assert(type(windowOptions)=="table","Window options must be a table")
    local windowTitle=tostring(windowOptions.Title or "momentum")
    local Players = game:GetService("Players")
    local CoreGui = game:GetService("CoreGui")
    local UIS = game:GetService("UserInputService")
    local Run = game:GetService("RunService")
    local Tween = game:GetService("TweenService")
    local Http = game:GetService("HttpService")
    local player = Players.LocalPlayer
    local env = getgenv and getgenv() or _G
    if type(env.MomentumUnload)=="function" then
        pcall(env.MomentumUnload)
    elseif type(env.ZenithUnload)=="function" then
        pcall(env.ZenithUnload)
    end

    local C = {
        black=Color3.fromRGB(8,8,8), panel=Color3.fromRGB(16,16,16),
        rail=Color3.fromRGB(10,10,10), fill=Color3.fromRGB(25,25,25),
        hover=Color3.fromRGB(36,36,36), border=Color3.fromRGB(62,62,62),
        white=Color3.fromRGB(245,245,245), gray=Color3.fromRGB(150,150,150),
        accent=Color3.fromRGB(248,248,248), selected=Color3.fromRGB(40,40,40)
    }
    local W,H,RAIL=720,540,76
    local PAGE_W,PAGE_H=W-RAIL-24,H-72
    local PW,PH=(PAGE_W-12)/2,PAGE_H
    local COL=PW
    -- Icon data: https://github.com/Footagesus/Icons/tree/46d30c19ba7bc601d6ec794a48dc3a89568b1eec
    --[[
    MIT License

    Copyright (c) 2025 Footages

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
    ]]
    local lucideIcons={
        Combat="rbxassetid://134242818164054", -- crosshair
        ESP="rbxassetid://100033680381365", -- eye
        Visuals="rbxassetid://86350350950064", -- palette
        World="rbxassetid://114238209622913", -- globe
        Player="rbxassetid://136485052187963", -- user-round
        Settings="rbxassetid://80758916183665", -- settings
        ["crosshair"]="rbxassetid://134242818164054",
        ["eye"]="rbxassetid://100033680381365",
        ["palette"]="rbxassetid://86350350950064",
        ["globe"]="rbxassetid://114238209622913",
        ["user-round"]="rbxassetid://136485052187963",
        ["settings"]="rbxassetid://80758916183665",
        ["layout-grid"]="rbxassetid://81344910161871",
        ["activity"]="rbxassetid://94212016861936",
        ["box"]="rbxassetid://101768155599700",
        ["circle-dot"]="rbxassetid://82947033619201",
        ["code"]="rbxassetid://107380207681249",
        ["folder"]="rbxassetid://80846616596607",
        ["gamepad-2"]="rbxassetid://92483947987410",
        ["layers"]="rbxassetid://81973586053257",
        ["mouse"]="rbxassetid://73096068864710",
        ["shield"]="rbxassetid://110987169760162",
        ["sliders-horizontal"]="rbxassetid://85538382643347",
        ["star"]="rbxassetid://136141469398409",
        ["wrench"]="rbxassetid://112148279212860",
        ["zap"]="rbxassetid://130551565616516"
    }
    -- Roblox catalog bundle 124845482342005 ("Realistic Movement").
    local REALISTIC_WALK,REALISTIC_IDLE="133035731246661","116552590636640"
    -- Resolved from Animate on an official R15 model created from outfit
    -- 5647368239187777 using Players:CreateHumanoidModelFromDescriptionAsync.
    -- Both clips were successfully loaded on the connected Madium client.
    local REALISTIC_WALK_CLIP_ID,REALISTIC_IDLE_CLIP_ID="88274961600345","75759024661257"
    local WALK_DURATION,IDLE_FADE=2.10,.30
    local ENABLE_REALISTIC_MOVEMENT=true
    local connections = {}
    local alive = true
    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
        return connection
    end
    local function new(class, parent, props)
        local object = Instance.new(class)
        for k, v in pairs(props or {}) do object[k] = v end
        object.Parent = parent
        return object
    end
    local function rect(parent, x, y, w, h, color)
        return new("Frame", parent, {Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h),
            BackgroundColor3=color or C.panel, BorderSizePixel=0})
    end
    local function border(parent, color)
        return new("UIStroke", parent, {Color=color or C.border, Thickness=1,Transparency=.42,
            ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    end
    local function round(parent,radius)
        return new("UICorner",parent,{CornerRadius=UDim.new(0,radius or 8)})
    end
    local function card(parent,x,y,w,h)
        local f=rect(parent,x,y,w,h,C.panel)
        f.BackgroundTransparency=.10
        round(f,10); border(f)
        return f
    end
    local function label(parent, text, x, y, w, h, color)
        return new("TextLabel", parent, {Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h),
            BackgroundTransparency=1, Text=text, TextColor3=color or C.white, TextSize=13,
            Font=Enum.Font.GothamMedium, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0})
    end
    local function section(parent,title,x,y,w,h)
        local f=card(parent,x,y,w,h)
        local heading=label(f,title,12,5,w-24,28)
        heading.Font=Enum.Font.GothamBold
        heading.TextSize=14
        local line=rect(f,12,34,32,2,C.accent); round(line,1)
        return f
    end
    local function button(parent, text, x, y, w, h, callback)
        local b = new("TextButton", parent, {Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h),
            BackgroundColor3=C.fill, BorderSizePixel=0, Text=text, TextColor3=C.white,
            Font=Enum.Font.GothamMedium, TextSize=12, AutoButtonColor=false})
        round(b,6)
        border(b)
        connect(b.MouseEnter,function() b.BackgroundColor3=C.hover end)
        connect(b.MouseLeave,function() b.BackgroundColor3=C.fill end)
        if callback then connect(b.Activated,callback) end
        return b
    end
    local function tween(object, duration, properties)
        local t = Tween:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), properties)
        t:Play()
        return t
    end
    local function icon(parent,x,y,size,role,color)
        local asset=lucideIcons[role]
        if not asset and type(role)=="string" and role:match("^rbxassetid://%d+$") then asset=role end
        local image=new("ImageLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(size,size),
            BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,ImageColor3=color or C.white,
            Image=asset or lucideIcons["layout-grid"]})
        return image
    end

    local gui = new("ScreenGui", CoreGui, {Name=tostring(windowOptions.Name or "momentum"), IgnoreGuiInset=true, ResetOnSpawn=false,
        DisplayOrder=100, ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local canvas = new("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
    local screen=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
    local initialScale=math.min(1,screen.X/(W+28),screen.Y/(H+28))
    local scale = new("UIScale",canvas,{Scale=initialScale})
    local state = {watermark=true,keylist=true,user=true,fps=true,ping=true,menuKey="Insert",
        blur=windowOptions.Blur~=false,selected={},espSelected={},flags={}}
    if windowOptions.MenuKey~=nil then
        local name=tostring(windowOptions.MenuKey):gsub("^Enum.KeyCode%.","")
        local ok,key=pcall(function() return Enum.KeyCode[name] end)
        if ok and key and key~=Enum.KeyCode.Unknown then state.menuKey=key.Name end
    end
    local activeTab,open="Combat",windowOptions.Open~=false
    local modules = {}
    local refreshKeys
    local captureControl
    local main = rect(canvas,(screen.X/initialScale-W)/2,(screen.Y/initialScale-H)/2,W,H,C.black)
    main.Name="Main"
    main.Visible=open
    main.BackgroundTransparency=.10
    round(main,13); border(main)
    new("UIGradient",main,{Rotation=90,Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(205,205,205))
    })})

    -- Prefer the native panel-local backdrop blur. The camera effect is only used
    -- if this Roblox client does not expose UIBlur yet.
    local panelBlur,cameraBlur
    local blurOk=pcall(function()
        panelBlur=Instance.new("UIBlur")
        panelBlur.Color=Color3.fromRGB(90,90,90)
        panelBlur.Strength=Enum.UIBlurStrength.Medium
        panelBlur.Transparency=.30
        panelBlur.Parent=main
    end)
    if not blurOk and panelBlur then panelBlur:Destroy(); panelBlur=nil end
    local function refreshBlur()
        if panelBlur then
            panelBlur.Enabled=state.blur and open
        else
            local current=workspace.CurrentCamera
            if not cameraBlur then
                cameraBlur=new("BlurEffect",current,{Name="MomentumBackdropBlur",Size=9,Enabled=false})
            end
            if current and cameraBlur.Parent~=current then
                local ok=pcall(function() cameraBlur.Parent=current end)
                if not ok then
                    cameraBlur=new("BlurEffect",current,{Name="MomentumBackdropBlur",Size=9,Enabled=false})
                end
            end
            cameraBlur.Enabled=state.blur and open
        end
        main.BackgroundTransparency=state.blur and .10 or .02
    end
    connect(workspace:GetPropertyChangedSignal("CurrentCamera"),refreshBlur)
    refreshBlur()

    local rail=rect(main,0,0,RAIL,H,C.rail)
    rail.BackgroundTransparency=.08
    round(rail,13)
    local divider=rect(rail,RAIL-1,12,1,H-24,C.border); divider.BackgroundTransparency=.72
    local titlebar=rect(main,RAIL+12,0,PAGE_W,54,C.black)
    titlebar.BackgroundTransparency=1
    local pageTitle=label(titlebar,"Combat",0,0,240,54,C.white)
    pageTitle.Font=Enum.Font.GothamBold
    pageTitle.TextSize=21
    local logo = new("ImageLabel",rail,{Name="MomentumLogo",Position=UDim2.fromOffset(17,14),Size=UDim2.fromOffset(42,42),
        BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,ImageColor3=Color3.new(1,1,1),
        ImageRectOffset=Vector2.new(113,184),ImageRectSize=Vector2.new(668,681)})
    local fallback = label(rail,"M",18,16,40,40,C.accent)
    fallback.TextXAlignment=Enum.TextXAlignment.Center
    fallback.Font=Enum.Font.GothamBold
    fallback.TextSize=26
    task.spawn(function()
        local ok, asset = pcall(function()
            if not (writefile and getcustomasset) then return nil end
            local path = "momentum_logo_xmas_973dd83.png"
            if not (isfile and isfile(path)) then
                local body = game:HttpGet("https://raw.githubusercontent.com/lowknexx/kontra/9acedc1aa50992fd91e2e726205cf2a22fa2aa32/assets/logo-xmas.png")
                assert(body:sub(1,8)==string.char(137,80,78,71,13,10,26,10),"invalid PNG")
                writefile(path,body)
            end
            return getcustomasset(path)
        end)
        if alive and ok and asset then logo.Image=asset; fallback.Visible=false end
    end)

    local tabs={"Combat","ESP","Visuals","World","Player","Settings"}
    local tabButtons,navIcons,navLabels,navIndicators,pages={},{},{},{},{}
    local content=rect(main,RAIL+12,60,PAGE_W,PAGE_H,C.black)
    content.BackgroundTransparency=1
    content.ClipsDescendants=true
    local function createPage(name)
        local page=new("CanvasGroup",content,{Name=name,Position=UDim2.fromOffset(0,0),
            Size=UDim2.fromOffset(PAGE_W,PAGE_H),BackgroundTransparency=1,
            BorderSizePixel=0,GroupTransparency=1,Visible=false})
        pages[name]=page
        return page
    end
    for _,name in ipairs(tabs) do
        createPage(name)
    end
    local preview=card(pages.Combat,COL+12,0,PW,PH)
    preview.Name="CombatPreview"
    local espPreview=card(pages.ESP,COL+12,0,PW,PH)
    espPreview.Name="ESPPreview"
    espPreview.Visible=false
    local viewport=new("ViewportFrame",preview,{Position=UDim2.fromOffset(8,8),
        Size=UDim2.fromOffset(PW-16,PH-16),BackgroundColor3=Color3.fromRGB(10,10,10),
        BackgroundTransparency=.06,BorderSizePixel=0,ClipsDescendants=true,
        ImageTransparency=1,Ambient=Color3.fromRGB(170,170,170),LightColor=C.white,
        LightDirection=Vector3.new(-1,-1,-1),Active=true})
    round(viewport,8)
    local world=new("WorldModel",viewport)
    local camera=new("Camera",viewport,{FieldOfView=35})
    viewport.CurrentCamera=camera
    local markers=rect(viewport,0,0,PW-16,PH-16,C.black)
    markers.BackgroundTransparency=1
    markers.ZIndex=4
    local hitLayer=new("TextButton",viewport,{Name="BodyHitArea",Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1,BorderSizePixel=0,Text="",AutoButtonColor=false,
        Active=true,ZIndex=8})
    local regions = {"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
    local zoneMembers = {
        Head={"Head"},
        Torso={"UpperTorso","LowerTorso"},
        ["Left Arm"]={"LeftUpperArm","LeftLowerArm","LeftHand"},
        ["Right Arm"]={"RightUpperArm","RightLowerArm","RightHand"},
        ["Left Leg"]={"LeftUpperLeg","LeftLowerLeg","LeftFoot"},
        ["Right Leg"]={"RightUpperLeg","RightLowerLeg","RightFoot"}
    }
    local model, regionParts = nil, {}
    local markerButtons, overlays, motors = {}, {}, {}
    local partToRegion,pickParts={},{}
    local regionCallbacks={}
    local pickParams=RaycastParams.new()
    pickParams.FilterType=Enum.RaycastFilterType.Include
    pickParams.RespectCanCollide=false
    local function isPreviewTab(tab) return tab=="Combat" or tab=="ESP" end
    local function selections(tab) return tab=="ESP" and state.espSelected or state.selected end
    local function notifyRegion(name,value,tab)
        for _,callback in ipairs(regionCallbacks) do
            local ok,err=pcall(callback,name,value,tab)
            if not ok then warn("[momentum] Region callback: "..tostring(err)) end
        end
    end
    local originalColors,selectionRevision={},{}
    local highlightAsset
    local headMask,headPattern
    local headTileSize=112
    local selectedPartColor=Color3.fromRGB(190,190,190)
    -- The head mask is a screen-space image and has no viewport lighting.
    local headPatternGain=.76
    local modelReady, animationStart, generation = false, nil, 0
    local walkTrack,idleTrack
    local walking,transitioned=false,false
    local loadingModel,previewWanted=false,false
    local avatarCenter,avatarSize
    local introDuration,travelDistance=0,3.25
    local previewStatus=label(preview,"",10,PH-29,PW-20,20,C.gray)
    previewStatus.TextXAlignment=Enum.TextXAlignment.Center
    previewStatus.ZIndex=6
    previewStatus.Visible=false

    local function setPreviewStatus(message)
        previewStatus.Text=message or ""
        previewStatus.Visible=message~=nil
    end

    local function fitCamera()
        if not avatarCenter or not avatarSize then return end
        local size=viewport.AbsoluteSize
        if size.X<=0 or size.Y<=0 then return end
        local aspect=size.X/size.Y
        local halfAngle=math.tan(math.rad(camera.FieldOfView)/2)
        local horizontal=avatarSize.X/(2*halfAngle*aspect*.74)
        local vertical=avatarSize.Y/(2*halfAngle*.78)
        local distance=math.max(horizontal,vertical)+avatarSize.Z/2
        camera.CFrame=CFrame.lookAt(avatarCenter+Vector3.new(0,0,-distance),avatarCenter)
    end
    connect(viewport:GetPropertyChangedSignal("AbsoluteSize"),fitCamera)

    local function setPatternVisible(name,visible)
        for _,texture in ipairs(overlays[name] or {}) do
            tween(texture,.24,{Transparency=visible and .08 or 1})
        end
        if name=="Head" and headMask then
            if visible then headMask.Visible=true end
            tween(headMask,.24,{GroupTransparency=visible and .08 or 1})
        end
    end
    local function setBaseHighlight(name,enabled)
        for _,part in ipairs(regionParts[name] or {}) do
            local original=originalColors[part]
            if original then
                local color=enabled and selectedPartColor or original
                tween(part,.17,{Color=color})
            end
        end
    end
    local function updateSelected(name)
        local chosen=selections(activeTab)[name]==true
        local selected=chosen and isPreviewTab(activeTab)
        local marker=markerButtons[name]
        if marker then
            marker.BackgroundColor3=chosen and C.accent or C.black
            marker.Horizontal.BackgroundColor3=chosen and C.black or C.white
            marker.Vertical.BackgroundColor3=chosen and C.black or C.white
            marker.Vertical.Visible=not chosen
        end
        selectionRevision[name]=(selectionRevision[name] or 0)+1
        local revision=selectionRevision[name]
        local serial=generation
        local tab=activeTab
        setPatternVisible(name,false)
        if selected then
            setBaseHighlight(name,true)
            task.delay(.18,function()
                if alive and generation==serial and selectionRevision[name]==revision and activeTab==tab
                    and selections(tab)[name] and isPreviewTab(tab) then
                    setPatternVisible(name,true)
                end
            end)
        else
            task.delay(.10,function()
                if alive and generation==serial and selectionRevision[name]==revision
                    and (not selections(activeTab)[name] or not isPreviewTab(activeTab)) then
                    setBaseHighlight(name,false)
                end
            end)
        end
    end

    for _,name in ipairs(regions) do
        local b=rect(markers,0,0,18,18,C.black)
        b.Name=name; b.ZIndex=5; b.Visible=false
        round(b,9); border(b,C.white)
        local horizontal=rect(b,5,8,8,2,C.white); horizontal.Name="Horizontal"; horizontal.ZIndex=6; round(horizontal,1)
        local vertical=rect(b,8,5,2,8,C.white); vertical.Name="Vertical"; vertical.ZIndex=6; round(vertical,1)
        markerButtons[name]=b
    end

    local function selectBodyAt(position)
        if not (open and modelReady and isPreviewTab(activeTab)) then return nil end
        local size,origin=viewport.AbsoluteSize,viewport.AbsolutePosition
        if size.X<=0 or size.Y<=0 then return nil end
        local x,y=(position.X-origin.X)/size.X,(position.Y-origin.Y)/size.Y
        if x<0 or x>1 or y<0 or y>1 then return nil end
        local half=math.tan(math.rad(camera.FieldOfView)/2)
        local localDirection=Vector3.new((2*x-1)*size.X/size.Y*half,(1-2*y)*half,-1)
        local direction=camera.CFrame:VectorToWorldSpace(localDirection).Unit
        local hit=world:Raycast(camera.CFrame.Position,direction*200,pickParams)
        local name=hit and partToRegion[hit.Instance]
        if not name then return nil end
        local chosen=selections(activeTab)
        chosen[name]=not chosen[name]
        updateSelected(name)
        notifyRegion(name,chosen[name],activeTab)
        return name
    end
    connect(hitLayer.Activated,function(input)
        if input and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then
            selectBodyAt(input.Position)
        elseif not input then
            selectBodyAt(UIS:GetMouseLocation())
        end
    end)


    local function makeModel()
        -- A neutral, blocky R15 mannequin. The actual player's avatar is not used.
        local description=Instance.new("HumanoidDescription")
        description.UseAvatarSettings=false
        description.Torso=0
        description.LeftArm=0
        description.RightArm=0
        description.LeftLeg=0
        description.RightLeg=0
        description.Head=0
        description.BodyTypeScale=0
        description.ProportionScale=0
        description.HeightScale=1
        description.WidthScale=1
        description.DepthScale=1
        description.HeadScale=1
        description.HeadColor=Color3.fromRGB(178,178,178)
        description.LeftArmColor=Color3.fromRGB(162,162,162)
        description.RightArmColor=description.LeftArmColor
        description.TorsoColor=Color3.fromRGB(112,112,112)
        description.LeftLegColor=Color3.fromRGB(135,135,135)
        description.RightLegColor=description.LeftLegColor
        local ok,result=pcall(function()
            return Players:CreateHumanoidModelFromDescriptionAsync(description,Enum.HumanoidRigType.R15)
        end)
        if not ok then
            ok,result=pcall(function()
                return Players:CreateHumanoidModelFromDescription(description,Enum.HumanoidRigType.R15)
            end)
        end
        description:Destroy()
        if not ok then error(result) end
        return result,{}
    end

    local function scaleFrame(frame,ratio)
        local p=frame.Position
        return CFrame.new(p.X*ratio.X,p.Y*ratio.Y,p.Z*ratio.Z)*frame.Rotation
    end
    local function applyClassicProportions(rig)
        local humanoid=rig:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.AutomaticScalingEnabled=false end
        local ratios,sizes={},{}
        for _,zone in ipairs(regions) do
            if zone~="Head" then
                local parts,total={},0
                for _,name in ipairs(zoneMembers[zone]) do
                    local part=rig:FindFirstChild(name)
                    if part and part:IsA("BasePart") then
                        table.insert(parts,part)
                        total+=part.Size.Y
                    end
                end
                if total>0 then
                    local width=zone=="Torso" and 2 or 1
                    for _,part in ipairs(parts) do
                        local size=Vector3.new(width,part.Size.Y*2/total,1)
                        sizes[part]=size
                        ratios[part]=Vector3.new(size.X/part.Size.X,size.Y/part.Size.Y,size.Z/part.Size.Z)
                    end
                end
            end
        end
        local joints,attachments={},{}
        for _,object in ipairs(rig:GetDescendants()) do
            if object:IsA("JointInstance") and (ratios[object.Part0] or ratios[object.Part1]) then
                table.insert(joints,{joint=object,c0=object.C0,c1=object.C1})
            elseif object:IsA("Attachment") and ratios[object.Parent] then
                table.insert(attachments,{attachment=object,frame=object.CFrame})
            end
        end
        for part,size in pairs(sizes) do part.Size=size end
        for _,record in ipairs(joints) do
            local joint=record.joint
            if ratios[joint.Part0] then joint.C0=scaleFrame(record.c0,ratios[joint.Part0]) end
            if ratios[joint.Part1] then joint.C1=scaleFrame(record.c1,ratios[joint.Part1]) end
        end
        for _,record in ipairs(attachments) do
            local attachment=record.attachment
            attachment.CFrame=scaleFrame(record.frame,ratios[attachment.Parent])
        end
    end

    local function stopAnimations(fade)
        for _,track in pairs({walk=walkTrack,idle=idleTrack}) do
            pcall(function() track:Stop(fade or 0) end)
        end
    end

    local function awaitTrack(animator,name,id)
        local animation=new("Animation",model,{Name=name,AnimationId=id})
        local ok,track=pcall(function() return animator:LoadAnimation(animation) end)
        if ok and track then
            -- Begin an invisible, paused track so the engine requests its clip immediately.
            pcall(function() track:Play(0,.001,0) end)
            local deadline=os.clock()+5
            while alive and track.Length==0 and os.clock()<deadline do task.wait(.04) end
            if alive and track.Length>0 then
                track:Stop(0)
                print("[momentum] "..name.." loaded "..id)
                return track
            end
            warn("[momentum] "..name.." received no playable clip from "..id)
            track:Stop(0)
            track:Destroy()
        else
            warn("[momentum] "..name.." LoadAnimation: "..tostring(track))
        end
        animation:Destroy()
        return nil
    end

    local function loadPackTrack(animator,name,catalogId,resolvedId,explicitId)
        local attempted={}
        local function tryClip(id)
            if not id or not alive then return nil end
            local digits=tostring(id):match("(%d+)$")
            if not digits or attempted[digits] then return nil end
            attempted[digits]=true
            return awaitTrack(animator,name,"rbxassetid://"..digits)
        end
        local track=tryClip(explicitId) or tryClip(resolvedId)
        if track then return track end
        local loaders={
            {"InsertService",function() return game:GetService("InsertService"):LoadAsset(tonumber(catalogId)) end},
            {"AssetService",function() return game:GetService("AssetService"):LoadAssetAsync(tonumber(catalogId)) end}
        }
        for _,loader in ipairs(loaders) do
            if not alive then return nil end
            local ok,container=pcall(loader[2])
            if ok and container then
                local clip=container:FindFirstChildWhichIsA("Animation",true)
                local clipId=clip and clip.AnimationId
                container:Destroy()
                track=tryClip(clipId)
                if track then return track end
            else
                warn("[momentum] "..name.." "..loader[1]..": "..tostring(container))
            end
        end
        -- Some avatar animation items also resolve through Animator directly.
        return tryClip(catalogId)
    end

    local function startIntro()
        stopAnimations(0)
        for _,motor in ipairs(motors) do motor.Transform=CFrame.identity end
        walking=false
        transitioned=false
        introDuration=.3
        if activeTab=="ESP" or not ENABLE_REALISTIC_MOVEMENT then
            -- ESP is a stationary preview. Use the same final pivot as Combat.
            model:PivotTo(CFrame.identity)
            setPreviewStatus(nil)
            transitioned=true
            introDuration=.18
            if ENABLE_REALISTIC_MOVEMENT then
                local idlePlaying=idleTrack and pcall(function()
                    idleTrack.Looped=true
                    idleTrack.Priority=Enum.AnimationPriority.Idle
                    idleTrack:Play(.15,1,1)
                end)
                if not idlePlaying then setPreviewStatus("Pack idle unavailable") end
            end
            animationStart=os.clock()
            viewport.ImageTransparency=1
            tween(viewport,.22,{ImageTransparency=0})
            return
        end
        if walkTrack and walkTrack.Length>0 then
            walking=pcall(function()
                walkTrack.Looped=true
                walkTrack.Priority=Enum.AnimationPriority.Movement
                walkTrack:Play(.12,1,1.5*walkTrack.Length/WALK_DURATION)
                walkTrack.TimePosition=0
            end)
        end
        setPreviewStatus(nil)
        if walking then
            introDuration=WALK_DURATION+IDLE_FADE
            model:PivotTo(CFrame.new(0,0,travelDistance))
            if not idleTrack then setPreviewStatus("Pack idle unavailable") end
        else
            model:PivotTo(CFrame.identity)
            local idlePlaying=idleTrack and pcall(function()
                idleTrack.Looped=true
                idleTrack.Priority=Enum.AnimationPriority.Idle
                idleTrack:Play(.15)
            end)
            if idlePlaying then
                setPreviewStatus("Pack walk unavailable")
            else
                setPreviewStatus("Pack clips inaccessible")
            end
        end
        animationStart=os.clock()
        viewport.ImageTransparency=1
        tween(viewport,.3,{ImageTransparency=0})
    end

    local function loadHighlightTexture()
        if highlightAsset then return highlightAsset end
        local ok,asset=pcall(function()
            assert(type(writefile)=="function" and type(getcustomasset)=="function","Custom asset API unavailable")
            -- Exact 512x512 RGBA texture supplied by the user.
            local path="momentum_parthighlight_1348111.png"
            if not (isfile and isfile(path)) then
                local body=game:HttpGet("https://raw.githubusercontent.com/lowknexx/kontra/9acedc1aa50992fd91e2e726205cf2a22fa2aa32/assets/parthighlight.png")
                assert(body:sub(1,8)==string.char(137,80,78,71,13,10,26,10),"Invalid highlight PNG")
                writefile(path,body)
            end
            return getcustomasset(path)
        end)
        if ok and asset then
            highlightAsset=asset
            task.spawn(function()
                pcall(function() game:GetService("ContentProvider"):PreloadAsync({asset}) end)
            end)
            return asset
        end
        warn("[momentum] Invalid or unavailable parthighlight.png: "..tostring(asset))
        return nil
    end

    local function applyPartTexture(part,asset,output)
        if not asset then return end
        for _,face in ipairs(Enum.NormalId:GetEnumItems()) do
            local texture=new("Texture",part,{
                Name="MomentumPartHighlight",
                Face=face,
                Texture=asset,
                Color3=Color3.new(1,1,1),
                StudsPerTileU=2.2,
                StudsPerTileV=2.2,
                ZIndex=10,
                Transparency=1
            })
            table.insert(output,texture)
        end
    end

    local function makeHeadHighlight(asset)
        if headMask then headMask:Destroy(); headMask=nil; headPattern=nil end
        if not asset then return end
        -- MeshPart heads distort face-projected textures. A rounded 2D mask
        -- tracks the head's visible projection without wrapping the stripes.
        headMask=new("CanvasGroup",viewport,{
            Name="MomentumHeadHighlight",
            BackgroundTransparency=1,
            BorderSizePixel=0,
            GroupTransparency=1,
            Size=UDim2.fromOffset(0,0),
            Visible=false,
            ZIndex=3
        })
        new("UICorner",headMask,{CornerRadius=UDim.new(.22,0)})
        headPattern=new("ImageLabel",headMask,{
            Name="MomentumHeadPattern",
            Image=asset,
            ImageColor3=C.white,
            BackgroundTransparency=1,
            BorderSizePixel=0,
            ScaleType=Enum.ScaleType.Tile,
            TileSize=UDim2.fromOffset(headTileSize,headTileSize),
            Size=UDim2.new(1,headTileSize*2,1,headTileSize*2),
            Position=UDim2.fromOffset(-headTileSize,-headTileSize),
            ZIndex=3
        })
    end

    local function loadModel()
        if loadingModel then return end
        loadingModel=true
        generation+=1
        local serial=generation
        modelReady=false
        setPreviewStatus("Loading avatar...")
        task.spawn(function()
            local ok,result,clips=pcall(makeModel)
            if not alive or serial~=generation then
                if ok and result then result:Destroy() end
                return
            end
            if not ok or not result then
                loadingModel=false
                setPreviewStatus("Avatar unavailable")
                return
            end
            stopAnimations(0)
            if walkTrack then walkTrack:Destroy(); walkTrack=nil end
            if idleTrack then idleTrack:Destroy(); idleTrack=nil end
            if headMask then headMask:Destroy(); headMask=nil; headPattern=nil end
            if model then model:Destroy() end
            model=result
            clips=clips or {}
            table.clear(regionParts); table.clear(overlays); table.clear(motors)
            table.clear(originalColors); table.clear(selectionRevision)
            table.clear(partToRegion); table.clear(pickParts)
            for _,object in ipairs(model:GetDescendants()) do
                if object:IsA("BaseScript") or object:IsA("Tool") or object:IsA("Sound")
                    or object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam")
                    or object:IsA("BillboardGui") or object:IsA("Highlight") then
                    object:Destroy()
                elseif object:IsA("BasePart") then
                    object.Anchored=object.Name=="HumanoidRootPart"
                    object.CanCollide=false; object.CanTouch=false; object.CanQuery=false
                    object.LocalTransparencyModifier=0
                elseif object:IsA("Motor6D") then
                    table.insert(motors,object)
                    object.Transform=CFrame.identity
                end
            end
            applyClassicProportions(model)
            model.Parent=world
            local root=model:FindFirstChild("HumanoidRootPart")
            if root then model.PrimaryPart=root end
            local humanoid=model:FindFirstChildOfClass("Humanoid")
            local animator
            if humanoid then
                humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
                animator=humanoid:FindFirstChildOfClass("Animator") or new("Animator",humanoid)
                for _,track in ipairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) end
            end
            model:PivotTo(CFrame.identity)
            local bounds; bounds,avatarSize=model:GetBoundingBox()
            avatarCenter=bounds.Position
            travelDistance=math.clamp(avatarSize.Y*.62,2.8,4.1)
            fitCamera()

            local textureAsset=loadHighlightTexture()
            if not alive or serial~=generation then return end
            makeHeadHighlight(textureAsset)
            for _,name in ipairs(regions) do
                local parts={}
                local textures={}
                for _,partName in ipairs(zoneMembers[name]) do
                    local part=model:FindFirstChild(partName)
                    if part and part:IsA("BasePart") then
                        table.insert(parts,part)
                        part.CanQuery=true
                        partToRegion[part]=name
                        table.insert(pickParts,part)
                        originalColors[part]=part.Color
                        if name~="Head" then applyPartTexture(part,textureAsset,textures) end
                    end
                end
                regionParts[name]=parts
                overlays[name]=textures
                updateSelected(name)
            end
            pickParams.FilterDescendantsInstances=pickParts
            if animator and ENABLE_REALISTIC_MOVEMENT then
                setPreviewStatus("Loading movement...")
                local pending=2
                task.spawn(function()
                    local loaded,track=pcall(loadPackTrack,animator,"RealisticWalk",REALISTIC_WALK,clips.walk,REALISTIC_WALK_CLIP_ID)
                    if loaded and alive then walkTrack=track end
                    if not loaded then warn("[momentum] Walk: "..tostring(track)) end
                    pending-=1
                end)
                task.spawn(function()
                    local loaded,track=pcall(loadPackTrack,animator,"RealisticIdle",REALISTIC_IDLE,clips.idle,REALISTIC_IDLE_CLIP_ID)
                    if loaded and alive then idleTrack=track end
                    if not loaded then warn("[momentum] Idle: "..tostring(track)) end
                    pending-=1
                end)
                while alive and pending>0 do task.wait(.04) end
            end
            if not alive or serial~=generation then return end
            loadingModel=false
            modelReady=true
            if previewWanted then startIntro() else setPreviewStatus(nil) end
        end)
    end

    local function ease(t)
        t=math.clamp(t,0,1)
        return t*t*(3-2*t)
    end

    local function advance(t)
        -- Constant travel through the middle stride, with eased start and stop.
        local ramp=.12
        if t<ramp then return t*t/(2*ramp*(1-ramp)) end
        if t>1-ramp then return 1-(1-t)^2/(2*ramp*(1-ramp)) end
        return (t-ramp/2)/(1-ramp)
    end

    local function zoneAnchor(name)
        local sum,weight=Vector3.zero,0
        for _,part in ipairs(regionParts[name] or {}) do
            local w=math.max(.15,part.Size.Y)
            sum+=part.Position*w
            weight+=w
        end
        if weight>0 then return sum/weight end
    end
    local function projectXY(point)
        local p=camera.CFrame:PointToObjectSpace(point)
        local size=viewport.AbsoluteSize
        local depth=-p.Z
        if depth<=0 or size.Y<=0 or size.X<=0 then return end
        local focal=size.Y/(2*math.tan(math.rad(camera.FieldOfView)/2))
        local x=.5+p.X*focal/depth/size.X
        local y=.5-p.Y*focal/depth/size.Y
        return x,y
    end
    local function project(point)
        local x,y=projectXY(point)
        if not x then return end
        if x<.045 or x>.955 or y<.025 or y>.975 then return end
        return UDim2.fromScale(x,y)
    end

    local function updateHeadHighlight(time,brightness)
        if not headMask or not headPattern then return end
        local head=regionParts.Head and regionParts.Head[1]
        if not head or (not selections(activeTab).Head and headMask.GroupTransparency>=.999) then
            headMask.Visible=false
            return
        end
        local minX,minY=math.huge,math.huge
        local maxX,maxY=-math.huge,-math.huge
        local half=head.Size*.5
        -- Project the four corners of the forward face. Inset the mask to keep
        -- its rounded border within the head silhouette.
        for _,x in ipairs({-half.X,half.X}) do
            for _,y in ipairs({-half.Y,half.Y}) do
                local sx,sy=projectXY(head.CFrame:PointToWorldSpace(Vector3.new(x,y,-half.Z)))
                if not sx then headMask.Visible=false; return end
                minX=math.min(minX,sx); maxX=math.max(maxX,sx)
                minY=math.min(minY,sy); maxY=math.max(maxY,sy)
            end
        end
        local width,height=maxX-minX,maxY-minY
        local size=viewport.AbsoluteSize
        local insetX,insetY=width*.045,height*.045
        local pixelWidth=math.max(1,math.floor((width-2*insetX)*size.X+.5))
        local pixelHeight=math.max(1,math.floor((height-2*insetY)*size.Y+.5))
        headMask.Position=UDim2.new(minX+insetX,0,minY+insetY,2)
        local newSize=UDim2.fromScale(pixelWidth/size.X,pixelHeight/size.Y)
        if headMask.Size~=newSize then headMask.Size=newSize end
        local phase=(time*22)%headTileSize
        headPattern.Position=UDim2.fromOffset(-headTileSize-phase,-headTileSize)
        local litBrightness=brightness*headPatternGain
        headPattern.ImageColor3=Color3.new(litBrightness,litBrightness,litBrightness)
        headMask.Visible=true
    end
    local function resetPreviewHighlights()
        for _,name in ipairs(regions) do
            selectionRevision[name]=(selectionRevision[name] or 0)+1
            for _,part in ipairs(regionParts[name] or {}) do
                if originalColors[part] then tween(part,0,{Color=originalColors[part]}) end
            end
            for _,texture in ipairs(overlays[name] or {}) do
                tween(texture,0,{Transparency=1})
            end
        end
        if headMask then
            tween(headMask,0,{GroupTransparency=1})
            headMask.Visible=false
        end
    end
    local function showPreview(show)
        previewWanted=show
        local useESP=activeTab=="ESP"
        preview.Visible=show and not useESP
        espPreview.Visible=show and useESP
        if show then
            local target=useESP and espPreview or preview
            viewport.Parent=target
            previewStatus.Parent=target
            markers.Visible=not useESP
            resetPreviewHighlights()
            for _,name in ipairs(regions) do updateSelected(name) end
            viewport.ImageTransparency=1
            for _,b in pairs(markerButtons) do b.Visible=false end
            if modelReady then startIntro() else loadModel() end
        else
            stopAnimations(.15)
            markers.Visible=false
            for _,b in pairs(markerButtons) do b.Visible=false end
        end
    end

    local navVisualState={}
    local function refreshNavigation()
        for _,tab in ipairs(tabs) do
            local selected=tab==activeTab
            local b=tabButtons[tab]
            if b and navVisualState[tab]~=selected then
                navVisualState[tab]=selected
                tween(b,.21,{
                    BackgroundColor3=selected and C.selected or C.rail,
                    BackgroundTransparency=selected and .10 or 1
                })
                tween(navIcons[tab],.21,{ImageColor3=selected and C.accent or C.gray})
                tween(navLabels[tab],.21,{TextColor3=selected and C.white or C.gray})
                local indicator=navIndicators[tab]
                indicator.Visible=true
                tween(indicator,.25,{
                    BackgroundTransparency=selected and 0 or 1,
                    Size=UDim2.fromOffset(3,selected and 30 or 8),
                    Position=UDim2.fromOffset(0,selected and 13 or 24)
                })
            end
        end
    end

    local pageTweens={}
    local tabTransition=0
    local function selectTab(name)
        if not pages[name] or (activeTab==name and pages[name].Visible) then return end
        if captureControl then
            local control=captureControl
            captureControl=nil
            control:SetValue(control:GetValue(),true)
        end
        local old=pages[activeTab]
        local target=pages[name]
        local direction=(table.find(tabs,name) or 1)>=(table.find(tabs,activeTab) or 1) and 1 or -1
        tabTransition+=1
        local serial=tabTransition
        for tab,page in pairs(pages) do
            if pageTweens[tab] then pageTweens[tab]:Cancel(); pageTweens[tab]=nil end
            if page~=old and page~=target then page.Visible=false end
            page.ZIndex=1
        end
        activeTab=name
        pageTitle.Text=name
        pageTitle.TextTransparency=1
        tween(pageTitle,.24,{TextTransparency=0})
        target.ZIndex=2
        target.Position=UDim2.fromOffset(direction*22,0)
        target.GroupTransparency=1
        target.Visible=true
        if old~=target and old.Visible then
            pageTweens[old.Name]=tween(old,.25,{GroupTransparency=1,Position=UDim2.fromOffset(-direction*18,0)})
        end
        pageTweens[name]=tween(target,.32,{GroupTransparency=0,Position=UDim2.fromOffset(0,0)})
        task.delay(.33,function()
            if not alive or serial~=tabTransition then return end
            for tab,page in pairs(pages) do
                page.Visible=tab==activeTab
                if not page.Visible then page.Position=UDim2.fromOffset(0,0) end
            end
        end)
        refreshNavigation()
        showPreview(open and isPreviewTab(name))
    end

    local navScroll=new("ScrollingFrame",rail,{Name="Navigation",
        Position=UDim2.fromOffset(0,69),Size=UDim2.fromOffset(RAIL,H-139),
        BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,
        ScrollBarThickness=2,ScrollBarImageColor3=C.gray,ScrollBarImageTransparency=.6})
    new("UIListLayout",navScroll,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder,
        HorizontalAlignment=Enum.HorizontalAlignment.Center})
    new("UIPadding",navScroll,{PaddingBottom=UDim.new(0,4)})
    local function createNavigationButton(name,role)
        local parent=name=="Settings" and rail or navScroll
        local b=new("TextButton",parent,{Position=UDim2.fromOffset(name=="Settings" and 8 or 0,name=="Settings" and H-65 or 0),
            LayoutOrder=table.find(tabs,name) or 0,Size=UDim2.fromOffset(RAIL-16,56),
            BackgroundColor3=C.rail,BackgroundTransparency=1,BorderSizePixel=0,Text="",AutoButtonColor=false})
        round(b,9)
        tabButtons[name]=b
        b.Name="Nav"..name
        navIcons[name]=icon(b,(RAIL-16-21)/2,8,21,role or name,C.gray)
        local text=label(b,name,0,32,RAIL-16,18,C.gray)
        text.TextSize=10
        text.TextXAlignment=Enum.TextXAlignment.Center
        text.TextTruncate=Enum.TextTruncate.AtEnd
        navLabels[name]=text
        local active=rect(b,0,24,3,8,C.accent)
        active.Name="ActiveLine"; active.BackgroundTransparency=1; round(active,2)
        navIndicators[name]=active
        connect(b.Activated,function() selectTab(name) end)
        connect(b.MouseEnter,function()
            if activeTab~=name then b.BackgroundTransparency=.45 end
        end)
        connect(b.MouseLeave,function()
            if activeTab~=name then b.BackgroundTransparency=1 end
        end)
    end
    for _,name in ipairs(tabs) do createNavigationButton(name,name) end
    refreshNavigation()

    local watermark=rect(canvas,12,12,350,30,C.black)
    watermark.BackgroundTransparency=.08
    round(watermark,7); border(watermark)
    local waterText=label(watermark,windowTitle,12,0,500,30)
    waterText.TextSize=12
    local keylist=rect(canvas,12,330,182,32,C.black)
    keylist.BackgroundTransparency=.08
    round(keylist,8); border(keylist)
    local keyHeader=label(keylist,"Keybinds",12,0,158,30)
    local keyDivider=rect(keylist,10,29,162,1,C.accent); keyDivider.BackgroundTransparency=.50
    refreshKeys=function()
        for _,child in ipairs(keylist:GetChildren()) do if child.Name=="BindRow" then child:Destroy() end end
        local y=34
        local names={}
        for name in pairs(modules) do table.insert(names,name) end
        table.sort(names)
        for _,name in ipairs(names) do
            local m=modules[name]
            if m.key and m.key~="" then
                local row=rect(keylist,7,y,168,22,C.black); row.Name="BindRow"
                row.BackgroundTransparency=1
                local color=m.enabled and C.white or C.gray
                label(row,name,5,0,107,22,color).TextTruncate=Enum.TextTruncate.AtEnd
                local bind=label(row,"["..m.key.."]",110,0,53,22,color)
                bind.TextXAlignment=Enum.TextXAlignment.Right
                y+=22
            end
        end
        keylist.Size=UDim2.fromOffset(182,math.max(32,y+4))
    end
    local dragStates={}
    local function drag(frame,handle)
        local motion={frame=frame}
        table.insert(dragStates,motion)
        handle.Active=true
        connect(handle.InputBegan,function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 then
                motion.start=input.Position
                motion.origin=Vector2.new(frame.Position.X.Offset,frame.Position.Y.Offset)
                motion.target=motion.origin
            end
        end)
        connect(UIS.InputChanged,function(input)
            if motion.start and input.UserInputType==Enum.UserInputType.MouseMovement then
                local delta=(input.Position-motion.start)/scale.Scale
                motion.target=motion.origin+Vector2.new(delta.X,delta.Y)
            end
        end)
        connect(UIS.InputEnded,function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 then motion.start=nil end
        end)
    end
    drag(main,titlebar); drag(watermark,watermark); drag(keylist,keyHeader)
    local function updateDrags(dt,screenSize)
        local blend=1-math.exp(-11*dt)
        for _,motion in ipairs(dragStates) do
            if motion.target then
                local frame=motion.frame
                local target=motion.target
                if frame==main and screenSize then
                    target=Vector2.new(
                        math.clamp(target.X,8,math.max(8,screenSize.X/scale.Scale-W-8)),
                        math.clamp(target.Y,8,math.max(8,screenSize.Y/scale.Scale-H-8))
                    )
                end
                local current=Vector2.new(frame.Position.X.Offset,frame.Position.Y.Offset)
                local nextPosition=current:Lerp(target,blend)
                if not motion.start and (nextPosition-target).Magnitude<.35 then
                    nextPosition=target
                    motion.target=nil
                end
                frame.Position=UDim2.fromOffset(nextPosition.X,nextPosition.Y)
            end
        end
    end
    local function cancelDrags()
        for _,motion in ipairs(dragStates) do
            motion.start=nil
            motion.target=nil
        end
    end

    local settings=pages.Settings
    local configs=section(settings,"Configs",0,0,COL,136)
    local general=section(settings,"Interface",COL+12,0,COL,PAGE_H)
    local toggles={}

    local function toggle(parent,text,key,y)
        label(parent,text,12,y,COL-84,28,C.white)
        local shell=new("TextButton",parent,{Position=UDim2.fromOffset(COL-51,y+5),
            Size=UDim2.fromOffset(36,18),BackgroundColor3=C.fill,BorderSizePixel=0,Text="",AutoButtonColor=false})
        round(shell,9)
        local thumb=rect(shell,2,2,14,14,C.white)
        round(thumb,7)
        local function refresh()
            shell.BackgroundColor3=state[key] and C.accent or C.fill
            thumb.BackgroundColor3=state[key] and C.black or C.gray
            tween(thumb,.17,{Position=UDim2.fromOffset(state[key] and 20 or 2,2)})
        end
        toggles[key]=refresh
        connect(shell.Activated,function()
            state[key]=not state[key]
            refresh()
            watermark.Visible=state.watermark
            keylist.Visible=state.keylist
            refreshBlur()
        end)
        refresh()
    end

    local capturing=false
    label(general,"Menu key",12,41,160,29)
    local keyButton=button(general,"["..(state.menuKey=="Insert" and "INS" or state.menuKey).."]",COL-100,43,88,25,function() capturing=true end)
    toggle(general,"Watermark","watermark",77)
    toggle(general,"Username","user",108)
    toggle(general,"FPS","fps",139)
    toggle(general,"Ping","ping",170)
    toggle(general,"Keybind list","keylist",201)
    toggle(general,"Backdrop blur","blur",232)

    local status=label(configs,"",12,111,COL-24,20,C.gray)
    status.TextSize=11
    local configName=new("TextBox",configs,{Position=UDim2.fromOffset(12,43),Size=UDim2.fromOffset(COL-24,29),
        BackgroundColor3=C.fill,BorderSizePixel=0,Text="default",PlaceholderText="Config name",ClearTextOnFocus=false,
        TextColor3=C.white,PlaceholderColor3=C.gray,TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.GothamMedium,TextSize=12})
    new("UIPadding",configName,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)})
    round(configName,6); border(configName)

    -- Public controls ---------------------------------------------------------
    local columns,controlsByFlag,keyActions={},{},{}
    local activeSlider
    local unloadCallbacks={}
    local function safeCallback(callback,...)
        if type(callback)=="function" then
            local ok,err=pcall(callback,...)
            if not ok then warn("[momentum] UI callback: "..tostring(err)) end
        end
    end
    local function getColumn(tab,column)
        assert(pages[tab],"Unknown tab: "..tostring(tab))
        assert(tab~="Settings","Settings is reserved for the built-in controls")
        column=column=="Right" and "Right" or "Left"
        assert(not isPreviewTab(tab) or column=="Left","The right column is reserved for the preview")
        local key=tab..":"..column
        if columns[key] then return columns[key] end
        local scroll=new("ScrollingFrame",pages[tab],{
            Name=column.."Column",
            Position=UDim2.fromOffset(column=="Right" and COL+12 or 0,0),
            Size=UDim2.fromOffset(COL,PAGE_H),
            BackgroundTransparency=1,BorderSizePixel=0,
            CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,
            ScrollBarThickness=3,ScrollBarImageColor3=C.gray,ScrollBarImageTransparency=.35,
            ScrollingDirection=Enum.ScrollingDirection.Y
        })
        new("UIListLayout",scroll,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
        new("UIPadding",scroll,{PaddingRight=UDim.new(0,4),PaddingBottom=UDim.new(0,5)})
        columns[key]=scroll
        return scroll
    end
    local function normalizeSettings(opts)
        if type(opts)=="string" then return {Name=opts} end
        assert(type(opts)=="table","Control options must be a table")
        return opts
    end
    local function controlName(opts,fallback)
        return tostring(opts.Name or opts.Title or fallback)
    end
    local function dynamicButton(parent,text)
        local b=new("TextButton",parent,{Text=text or "",TextColor3=C.white,
            BackgroundColor3=C.fill,BorderSizePixel=0,AutoButtonColor=false,
            Font=Enum.Font.GothamMedium,TextSize=12})
        round(b,6); border(b)
        connect(b.MouseEnter,function() b.BackgroundColor3=C.hover end)
        connect(b.MouseLeave,function() b.BackgroundColor3=C.fill end)
        return b
    end
    local function flexibleLabel(parent,text,x,y,w,h,color)
        return new("TextLabel",parent,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.new(1,w,0,h),
            BackgroundTransparency=1,TextColor3=color or C.white,Font=Enum.Font.GothamMedium,
            TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
    end
    local function bindValue(row,opts,default,normalize,paint)
        local flag=opts.Flag
        if flag~=nil then
            assert(type(flag)=="string" and flag~="","Flag must be a non-empty string")
            assert(not controlsByFlag[flag],"Duplicate flag: "..flag)
        end
        local value,destroyed
        local listeners={}
        local control={Instance=row}
        function control:GetValue() return value end
        function control:SetValue(nextValue,silent)
            if destroyed then return false end
            local normalized=normalize(nextValue)
            if normalized==nil then return false end
            local changed=value~=normalized
            value=normalized
            if flag then state.flags[flag]=value end
            paint(value)
            if changed then
                if not silent then safeCallback(opts.Callback,value) end
                for _,listener in ipairs(listeners) do safeCallback(listener,value) end
            end
            return true
        end
        function control:OnChanged(callback)
            assert(type(callback)=="function","Callback must be a function")
            table.insert(listeners,callback)
            return function()
                local index=table.find(listeners,callback)
                if index then table.remove(listeners,index) end
            end
        end
        function control:Destroy()
            if destroyed then return end
            destroyed=true
            table.clear(listeners)
            if flag and controlsByFlag[flag]==control then controlsByFlag[flag]=nil end
            row:Destroy()
        end
        if flag then controlsByFlag[flag]=control end
        local saved=flag and state.flags[flag]
        if saved==nil or not control:SetValue(saved,true) then
            assert(control:SetValue(default,true),"Invalid default for "..controlName(opts,"control"))
        end
        return control
    end
    local function createSection(tab,title,settings)
        settings=settings or {}
        local column=getColumn(tab,settings.Column)
        local frame=new("Frame",column,{Name=tostring(title),Size=UDim2.new(1,0,0,0),
            AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=C.panel,BackgroundTransparency=.10,BorderSizePixel=0})
        round(frame,10); border(frame)
        new("UIPadding",frame,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12),
            PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,12)})
        new("UIListLayout",frame,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
        local heading=flexibleLabel(frame,tostring(title),0,0,0,23,C.white)
        heading.Font=Enum.Font.GothamBold; heading.TextSize=14; heading.LayoutOrder=0
        local accent=rect(frame,0,0,32,2,C.accent); accent.LayoutOrder=1; round(accent,1)
        local order=1
        local sectionApi={Instance=frame}
        local sectionControls={}
        local function remember(control)
            table.insert(sectionControls,control)
            return control
        end
        local function row(height)
            order+=1
            return new("Frame",frame,{Size=UDim2.new(1,0,0,height),BackgroundTransparency=1,
                BorderSizePixel=0,LayoutOrder=order})
        end
        function sectionApi:AddLabel(text)
            local r=row(22)
            local l=flexibleLabel(r,tostring(type(text)=="table" and (text.Text or text.Name) or text),0,0,0,22,C.gray)
            return remember({Instance=r,SetText=function(_,value) l.Text=tostring(value) end,Destroy=function() r:Destroy() end})
        end
        function sectionApi:AddDivider()
            local r=row(9)
            local line=rect(r,0,4,0,1,C.border); line.Size=UDim2.new(1,0,0,1)
            return remember({Instance=r,Destroy=function() r:Destroy() end})
        end
        function sectionApi:AddButton(opts)
            opts=normalizeSettings(opts)
            local r=row(33); local b=dynamicButton(r,controlName(opts,"Button")); b.Size=UDim2.fromScale(1,1)
            connect(b.Activated,function() safeCallback(opts.Callback) end)
            return remember({Instance=r,Destroy=function() r:Destroy() end})
        end
        function sectionApi:AddToggle(opts)
            opts=normalizeSettings(opts)
            local r=row(29)
            flexibleLabel(r,controlName(opts,"Toggle"),0,0,-52,29)
            local shell=new("TextButton",r,{Position=UDim2.new(1,-36,0,5),Size=UDim2.fromOffset(36,18),
                BackgroundColor3=C.fill,BorderSizePixel=0,Text="",AutoButtonColor=false})
            round(shell,9)
            local thumb=rect(shell,2,2,14,14,C.gray); round(thumb,7)
            local c=bindValue(r,opts,opts.Default==true,function(v) if type(v)=="boolean" then return v end end,function(v)
                shell.BackgroundColor3=v and C.accent or C.fill
                thumb.BackgroundColor3=v and C.black or C.gray
                tween(thumb,.16,{Position=UDim2.fromOffset(v and 20 or 2,2)})
            end)
            connect(shell.Activated,function() c:SetValue(not c:GetValue()) end)
            return remember(c)
        end
        function sectionApi:AddCheckbox(opts)
            opts=normalizeSettings(opts)
            local r=row(27)
            local box=dynamicButton(r,""); box.Size=UDim2.fromOffset(22,22)
            box.Position=UDim2.fromOffset(0,2); box.TextColor3=C.black
            flexibleLabel(r,controlName(opts,"Checkbox"),32,0,-32,27)
            local c=bindValue(r,opts,opts.Default==true,function(v) if type(v)=="boolean" then return v end end,function(v)
                box.Text=v and "✓" or ""; box.BackgroundColor3=v and C.accent or C.fill
            end)
            connect(box.Activated,function() c:SetValue(not c:GetValue()) end)
            connect(box.MouseLeave,function() box.BackgroundColor3=c:GetValue() and C.accent or C.fill end)
            return remember(c)
        end
        function sectionApi:AddSlider(opts)
            opts=normalizeSettings(opts)
            local minimum,maximum=tonumber(opts.Min) or 0,tonumber(opts.Max) or 100
            local step=tonumber(opts.Step) or 1
            assert(maximum>minimum and step>0,"Invalid slider range")
            local r=row(47)
            flexibleLabel(r,controlName(opts,"Slider"),0,0,-88,20)
            local display=flexibleLabel(r,"",0,0,0,20,C.gray)
            display.TextXAlignment=Enum.TextXAlignment.Right
            local hit=new("TextButton",r,{Position=UDim2.fromOffset(0,22),Size=UDim2.new(1,0,0,24),
                BackgroundTransparency=1,Text="",AutoButtonColor=false,BorderSizePixel=0})
            local track=rect(hit,0,9,0,6,C.fill); track.Size=UDim2.new(1,0,0,6); round(track,3)
            local fill=rect(track,0,0,0,6,C.accent); round(fill,3)
            local knob=rect(track,0,-3,12,12,C.accent); knob.AnchorPoint=Vector2.new(.5,0); round(knob,6)
            local c=bindValue(r,opts,tonumber(opts.Default) or minimum,function(v)
                if type(v)~="number" or v~=v then return nil end
                return math.clamp(minimum+math.floor((math.clamp(v,minimum,maximum)-minimum)/step+.5)*step,minimum,maximum)
            end,function(v)
                local fraction=(v-minimum)/(maximum-minimum)
                fill.Size=UDim2.new(fraction,0,1,0)
                knob.Position=UDim2.new(fraction,0,0,-3)
                display.Text=tostring(v)..tostring(opts.Suffix or "")
            end)
            local function slide(x)
                if track.Parent and track.AbsoluteSize.X>0 then
                    local fraction=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
                    c:SetValue(minimum+(maximum-minimum)*fraction)
                end
            end
            connect(hit.InputBegan,function(input)
                if input.UserInputType==Enum.UserInputType.MouseButton1 then activeSlider=slide; slide(input.Position.X) end
            end)
            return remember(c)
        end
        function sectionApi:AddDropdown(opts)
            opts=normalizeSettings(opts)
            local values=opts.Values or opts.Options or {}
            assert(type(values)=="table" and #values>0,"Dropdown requires Values")
            local r=row(57)
            flexibleLabel(r,controlName(opts,"Dropdown"),0,0,0,20)
            local b=dynamicButton(r,"")
            b.Position=UDim2.fromOffset(0,24); b.Size=UDim2.new(1,0,0,33)
            local text=flexibleLabel(b,"",9,0,-32,33)
            local arrow=label(b,"⌄",0,0,20,33,C.gray); arrow.Position=UDim2.new(1,-24,0,0)
            local list=new("Frame",r,{Position=UDim2.fromOffset(0,60),Size=UDim2.new(1,0,0,#values*31),
                BackgroundTransparency=1,Visible=false})
            local c=bindValue(r,opts,opts.Default or values[1],function(v)
                if table.find(values,v) then return v end
            end,function(v) text.Text=tostring(v) end)
            local function toggleList(openList)
                list.Visible=openList
                r.Size=UDim2.new(1,0,0,openList and (60+#values*31) or 57)
            end
            connect(b.Activated,function() toggleList(not list.Visible) end)
            for i,v in ipairs(values) do
                local choice=dynamicButton(list,tostring(v)); choice.Position=UDim2.fromOffset(0,(i-1)*31)
                choice.Size=UDim2.new(1,0,0,28)
                connect(choice.Activated,function() c:SetValue(v); toggleList(false) end)
            end
            return remember(c)
        end
        function sectionApi:AddTextbox(opts)
            opts=normalizeSettings(opts)
            local r=row(57)
            flexibleLabel(r,controlName(opts,"Textbox"),0,0,0,20)
            local box=new("TextBox",r,{Position=UDim2.fromOffset(0,24),Size=UDim2.new(1,0,0,33),
                Text="",PlaceholderText=tostring(opts.Placeholder or ""),TextColor3=C.white,
                PlaceholderColor3=C.gray,Font=Enum.Font.GothamMedium,TextSize=12,
                TextXAlignment=Enum.TextXAlignment.Left,BackgroundColor3=C.fill,BorderSizePixel=0,ClearTextOnFocus=false})
            round(box,6); border(box); new("UIPadding",box,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})
            local c=bindValue(r,opts,opts.Default or "",function(v) if type(v)=="string" then return v end end,
                function(v) if box.Text~=v then box.Text=v end end)
            connect(box.FocusLost,function() c:SetValue(box.Text) end)
            return remember(c)
        end
        function sectionApi:AddKeybind(opts)
            opts=normalizeSettings(opts)
            local r=row(33)
            local name=controlName(opts,"Keybind")
            flexibleLabel(r,name,0,0,-112,33)
            local b=dynamicButton(r,"[None]"); b.Size=UDim2.fromOffset(100,31); b.Position=UDim2.new(1,-100,0,1)
            local c=bindValue(r,opts,opts.Default or "",function(v)
                local key=tostring(v):gsub("^Enum.KeyCode%.","")
                if key=="" or key=="None" then return "" end
                local ok,enum=pcall(function() return Enum.KeyCode[key] end)
                if ok and enum and enum~=Enum.KeyCode.Unknown then return enum.Name end
            end,function(v)
                b.Text=v~="" and ("["..v.."]") or "[None]"
                local enabled=opts.BindTo and type(opts.BindTo.GetValue)=="function" and opts.BindTo:GetValue()==true
                modules[name]={key=v~="" and v or nil,enabled=enabled==true}
                refreshKeys()
            end)
            keyActions[c]={name=name,callback=opts.OnPressed,bindTo=opts.BindTo}
            function c:SetActive(value)
                if modules[name] then modules[name].enabled=value==true; refreshKeys() end
            end
            local unbind
            if opts.BindTo and type(opts.BindTo.OnChanged)=="function" then
                c:SetActive(opts.BindTo:GetValue())
                unbind=opts.BindTo:OnChanged(function(value) c:SetActive(value) end)
            end
            local destroy=c.Destroy
            local keybindDestroyed=false
            function c:Destroy()
                if keybindDestroyed then return end
                keybindDestroyed=true
                if unbind then unbind(); unbind=nil end
                if captureControl==c then captureControl=nil end
                keyActions[c]=nil; modules[name]=nil; refreshKeys(); destroy(self)
            end
            connect(b.Activated,function() captureControl=c; b.Text="[...]" end)
            return remember(c)
        end
        function sectionApi:Destroy()
            for i=#sectionControls,1,-1 do sectionControls[i]:Destroy() end
            table.clear(sectionControls)
            frame:Destroy()
        end
        return sectionApi
    end

    connect(UIS.InputChanged,function(input)
        if activeSlider and input.UserInputType==Enum.UserInputType.MouseMovement then activeSlider(input.Position.X) end
    end)
    connect(UIS.InputEnded,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then activeSlider=nil end
    end)

    local function configPath()
        local name=configName.Text
        assert(#name>0 and #name<=40 and name:match("^[%w_%-]+$"),"Invalid config name")
        return "momentum_"..name..".json"
    end
    local function save()
        local positions={}
        for name,frame in pairs({main=main,watermark=watermark,keylist=keylist}) do
            positions[name]={frame.Position.X.Offset,frame.Position.Y.Offset}
        end
        assert(type(writefile)=="function","Filesystem unavailable")
        writefile(configPath(),Http:JSONEncode({version=1,state=state,positions=positions}))
    end
    local function load()
        assert(type(readfile)=="function","Filesystem unavailable")
        local ok,raw=pcall(readfile,configPath())
        if not ok then
            local legacyOk,legacy=pcall(readfile,"zenith_"..configName.Text..".json")
            if not legacyOk then error(raw) end
            raw=legacy
        end
        local data=Http:JSONDecode(raw)
        assert(type(data)=="table" and data.version==1 and type(data.state)=="table","Invalid config")
        for key in pairs(toggles) do if type(data.state[key])=="boolean" then state[key]=data.state[key] end end
        if type(data.state.menuKey)=="string" then
            local ok,key=pcall(function() return Enum.KeyCode[data.state.menuKey] end)
            if ok and key and key~=Enum.KeyCode.Unknown then state.menuKey=key.Name end
        end
        if type(data.state.selected)=="table" then
            for _,name in ipairs(regions) do state.selected[name]=data.state.selected[name]==true; updateSelected(name) end
        end
        if type(data.state.espSelected)=="table" then
            for _,name in ipairs(regions) do state.espSelected[name]=data.state.espSelected[name]==true; updateSelected(name) end
        end
        if type(data.state.flags)=="table" then
            for flag,value in pairs(data.state.flags) do
                if type(flag)=="string" and (type(value)=="boolean" or type(value)=="number" or type(value)=="string") then
                    local control=controlsByFlag[flag]
                    if control then control:SetValue(value)
                    else state.flags[flag]=value end
                end
            end
        end
        if type(data.positions)=="table" then
            cancelDrags()
            for name,frame in pairs({main=main,watermark=watermark,keylist=keylist}) do
                local pos=data.positions[name]
                if type(pos)=="table" and type(pos[1])=="number" and type(pos[2])=="number" then
                    frame.Position=UDim2.fromOffset(pos[1],pos[2])
                end
            end
        end
        for _,refresh in pairs(toggles) do refresh() end
        watermark.Visible=state.watermark; keylist.Visible=state.keylist
        keyButton.Text="["..(state.menuKey=="Insert" and "INS" or state.menuKey).."]"
        refreshBlur()
    end
    local function configAction(fn,message)
        local ok,err=pcall(fn)
        status.Text=ok and message or tostring(err):sub(1,32)
    end
    local configButtonWidth=(COL-32)/2
    button(configs,"Save",12,79,configButtonWidth,27,function() configAction(save,"Saved") end)
    button(configs,"Load",20+configButtonWidth,79,configButtonWidth,27,function() configAction(load,"Loaded") end)

    local function unload()
        alive=false
        generation+=1
        stopAnimations(0)
        for _,callback in ipairs(unloadCallbacks) do safeCallback(callback) end
        for _,connection in ipairs(connections) do connection:Disconnect() end
        if cameraBlur then pcall(function() cameraBlur:Destroy() end) end
        gui:Destroy()
        if env.MomentumUnload==unload then env.MomentumUnload=nil; env.MomentumUI=nil end
        if env.ZenithUnload==unload then env.ZenithUnload=nil; env.ZenithUI=nil end
    end
    env.MomentumUnload=unload
    -- Retain the previous callback name for callers migrating to Momentum.
    env.ZenithUnload=unload
    button(general,"Unload",12,PAGE_H-42,COL-24,29,unload)
    connect(UIS.InputBegan,function(input,processed)
        if input.UserInputType~=Enum.UserInputType.Keyboard then return end
        if captureControl then
            local control=captureControl
            captureControl=nil
            if input.KeyCode==Enum.KeyCode.Backspace then
                control:SetValue("")
            elseif input.KeyCode~=Enum.KeyCode.Escape and input.KeyCode~=Enum.KeyCode.Unknown
                and input.KeyCode.Name~=state.menuKey then
                control:SetValue(input.KeyCode.Name)
            else
                control:SetValue(control:GetValue(),true)
            end
            return
        end
        if capturing then
            capturing=false
            if input.KeyCode~=Enum.KeyCode.Escape and input.KeyCode~=Enum.KeyCode.Unknown then state.menuKey=input.KeyCode.Name end
            keyButton.Text="["..(state.menuKey=="Insert" and "INS" or state.menuKey).."]"
            return
        end
        if processed or UIS:GetFocusedTextBox() then return end
        if input.KeyCode.Name==state.menuKey then
            open=not open; main.Visible=open
            refreshBlur()
            if open and (activeTab=="Combat" or activeTab=="ESP") then showPreview(true) end
            if not open then previewWanted=false; stopAnimations(0) end
            return
        end
        for control,action in pairs(keyActions) do
            if control:GetValue()~="" and control:GetValue()==input.KeyCode.Name then
                if action.bindTo and type(action.bindTo.SetValue)=="function" then
                    action.bindTo:SetValue(not action.bindTo:GetValue())
                    control:SetActive(action.bindTo:GetValue())
                end
                safeCallback(action.callback,input.KeyCode)
            end
        end
    end)
    connect(keyButton.Activated,function() keyButton.Text="[...]" end)
    local elapsed,frames=0,0
    local function updateWatermark(dt)
        elapsed+=dt; frames+=1
        if elapsed<.5 then return end
        local fps=math.floor(frames/elapsed+.5)
        elapsed=0; frames=0
        local fields={windowTitle}
        if state.user then table.insert(fields,"@"..player.Name) end
        if state.fps then table.insert(fields,"FPS: "..fps) end
        if state.ping then
            local ok,ping=pcall(function() return player:GetNetworkPing()*1000 end)
            table.insert(fields,"Ping: "..(ok and math.floor(ping+.5) or "--"))
        end
        waterText.Text=table.concat(fields," | ")
        watermark.Size=UDim2.fromOffset(math.max(85,waterText.TextBounds.X+24),30)
    end
    connect(Run.RenderStepped,function(dt)
        local screen=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
        if screen then
            scale.Scale=math.min(1,screen.X/(W+28),screen.Y/(H+28))
            updateDrags(dt,screen)
            if open then
                local px=math.clamp(main.Position.X.Offset,8,math.max(8,screen.X/scale.Scale-W-8))
                local py=math.clamp(main.Position.Y.Offset,8,math.max(8,screen.Y/scale.Scale-H-8))
                if px~=main.Position.X.Offset or py~=main.Position.Y.Offset then
                    main.Position=UDim2.fromOffset(px,py)
                end
            end
        else
            updateDrags(dt,nil)
        end
        updateWatermark(dt)
        if not (open and (activeTab=="Combat" or activeTab=="ESP") and modelReady and animationStart) then return end
        local time=os.clock()-animationStart
        if walking and not transitioned then
            local alpha=math.clamp(time/WALK_DURATION,0,1)
            model:PivotTo(CFrame.new(0,0,travelDistance*(1-advance(alpha))))
            if alpha>=1 then
                transitioned=true
                local idlePlaying=idleTrack and pcall(function()
                    idleTrack.Looped=true
                    idleTrack.Priority=Enum.AnimationPriority.Idle
                    idleTrack:Play(IDLE_FADE,1,1)
                end)
                if idlePlaying then
                    walkTrack:Stop(IDLE_FADE)
                else
                    walkTrack:AdjustSpeed(0)
                    setPreviewStatus("Pack idle unavailable")
                end
            end
        end
        local markerOpacity=ease((time-introDuration)/.22)
        local brightness=.80+.20*(.5+.5*math.sin(time*2.7))
        local tint=Color3.new(brightness,brightness,brightness)
        local textureOffset=(time*.24)%2.2
        updateHeadHighlight(time,brightness)
        for _,name in ipairs(regions) do
            local b=markerButtons[name]
            for _,texture in ipairs(overlays[name] or {}) do
                if selections(activeTab)[name] or texture.Transparency<.999 then
                    texture.OffsetStudsU=textureOffset
                    texture.Color3=tint
                end
            end
            local anchor=zoneAnchor(name)
            local projected=anchor and project(anchor)
            b.Visible=activeTab=="Combat" and markerOpacity>0 and projected~=nil
            b.BackgroundTransparency=1-markerOpacity*.92
            b.Horizontal.BackgroundTransparency=1-markerOpacity
            b.Vertical.BackgroundTransparency=1-markerOpacity
            b:FindFirstChildOfClass("UIStroke").Transparency=1-markerOpacity*.78
            if projected then b.Position=projected; b.AnchorPoint=Vector2.new(.5,.5) end
        end
    end)
    local window={
        Gui=gui, Pages=pages,
        Flags=state.flags,
        Tabs={},
        SetKeybind=function(name,key,enabled)
            assert(type(name)=="string" and name~="","Invalid name")
            modules[name]={key=key and tostring(key):gsub("^Enum.KeyCode%.","") or nil,enabled=enabled==true}
            refreshKeys()
        end,
        RemoveKeybind=function(name) modules[name]=nil; refreshKeys() end,
        SetIconPack=function(name) return name=="lucide" end,
        GetIconPack=function() return "lucide" end,
        Unload=unload
    }
    function window:GetTab(name) return self.Tabs[name] end
    function window:CreateSection(tab,title,settings) return createSection(tab,title,settings) end
    function window:SelectTab(name) selectTab(name) end
    function window:SetRegionSelected(tab,name,value)
        if not isPreviewTab(tab) or not zoneMembers[name] then return false end
        local chosen=selections(tab)
        chosen[name]=value==true
        if activeTab==tab then updateSelected(name) end
        notifyRegion(name,chosen[name],tab)
        return true
    end
    window.GetSelectedRegions=function(first,second)
        local tab=first==window and second or first
        local chosen=selections(tab or "Combat")
        local result={}
        for _,name in ipairs(regions) do if chosen[name] then table.insert(result,name) end end
        return result
    end
    function window:SelectBodyAt(position) return selectBodyAt(position) end
    function window:OnRegionChanged(callback)
        assert(type(callback)=="function","Callback must be a function")
        table.insert(regionCallbacks,callback)
        return function()
            local index=table.find(regionCallbacks,callback)
            if index then table.remove(regionCallbacks,index) end
        end
    end
    function window:OnUnload(callback)
        assert(type(callback)=="function","Callback must be a function")
        table.insert(unloadCallbacks,callback)
    end
    local function registerTab(name)
        local tab={Name=name,Instance=pages[name]}
        function tab:CreateSection(title,settings) return createSection(name,title,settings) end
        function tab:Select() selectTab(name) end
        window.Tabs[name]=tab
        return tab
    end
    for _,name in ipairs(tabs) do registerTab(name) end
    function window:CreateTab(name,role)
        if type(name)=="table" then
            role=name.Icon
            name=name.Name or name.Title
        end
        assert(type(name)=="string" and name:match("%S"),"Tab name must be a non-empty string")
        if self.Tabs[name] then return self.Tabs[name] end
        table.insert(tabs,#tabs,name)
        createPage(name)
        createNavigationButton(name,role or "layout-grid")
        refreshNavigation()
        return registerTab(name)
    end
    env.MomentumUI=window
    env.ZenithUI=window
    refreshKeys()
    selectTab("Combat")
    return window
end
return Momentum
