local Player = game:GetService("Players").LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local CONFIG_FILE = "KayyMaster_Config_V11.json"
local settings = {
    key = "K",
    auto_enabled = false,
    gui_visible_on_start = true,
    global_mesh = "136273049724604",
    global_tex = "128312481343540",
    auto_profile = "Default",
    presets = {
        ["Default"] = {y = 0.2, h = true, k = true}
    }
}

local function save()
    if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(settings)) end
end

local function load()
    if isfile and isfile(CONFIG_FILE) then
        local success, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
        if success then settings = data end
    end
end

load()

local offset_Y = 0.2
local headless_active = false
local korblox_active = false

local function muatProfilDiSesi(nama)
    local data = settings.presets[nama] or settings.presets["Default"]
    offset_Y = data.y
    headless_active = data.h
    korblox_active = data.k
end

if settings.auto_enabled then
    muatProfilDiSesi(settings.auto_profile)
end

local function TerapkanSkin(char)
    if not char then return end
    
    local head = char:FindFirstChild("Head") or char:WaitForChild("Head", 2)
    local rUpper = char:FindFirstChild("RightUpperLeg") or char:WaitForChild("RightUpperLeg", 2)
    
    if head then
        head.Transparency = headless_active and 1 or 0
        local decal = head:FindFirstChildOfClass("Decal")
        if decal then decal.Transparency = headless_active and 1 or 0 end
    end

    if rUpper then
        local partes = {"RightUpperLeg", "RightLowerLeg", "RightFoot"}
        for _, n in pairs(partes) do
            local p = char:FindFirstChild(n)
            if p then p.Transparency = korblox_active and 1 or 0 end
        end

        local palito = rUpper:FindFirstChild("VisualLeg")
        if korblox_active then
            if not palito then
                palito = Instance.new("Part")
                palito.Name = "VisualLeg"
                palito.Parent = rUpper
                palito.CanCollide = false
                palito.Massless = true
                Instance.new("SpecialMesh", palito)
                Instance.new("Weld", palito)
            end
            
            local mesh = palito:FindFirstChildOfClass("SpecialMesh")
            local weld = palito:FindFirstChildOfClass("Weld")
            
            mesh.MeshId = "rbxassetid://" .. tostring(settings.global_mesh):gsub("%D", "")
            mesh.TextureId = "rbxassetid://" .. tostring(settings.global_tex):gsub("%D", "")
            palito.Transparency = 0
            
            local scaleRatio = rUpper.Size.Y / 1.217
            mesh.Scale = Vector3.new(scaleRatio, scaleRatio, scaleRatio)
            
            weld.Part0, weld.Part1 = palito, rUpper
            weld.C0 = CFrame.new(0, -(rUpper.Size.Y / 2) + offset_Y, 0)
        elseif palito then
            palito:Destroy()
        end
    end
end

local sg = Instance.new("ScreenGui", PlayerGui)
sg.Name = "KayyV11_Instant"
sg.ResetOnSpawn = false

local main = Instance.new("Frame", sg)
main.BackgroundColor3 = Color3.fromRGB(13, 13, 13)
main.BackgroundTransparency = 0.16
main.Visible = settings.gui_visible_on_start
main.Active = true

-- Liquid-glass shell: translucent dark surface, soft gradient, and a fine edge.
local mainCorner = Instance.new("UICorner", main)
mainCorner.CornerRadius = UDim.new(0, 18)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(198, 198, 198)
mainStroke.Thickness = 1.15
mainStroke.Transparency = 0.38
local mainGradient = Instance.new("UIGradient", main)
mainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 40)),
    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(21, 21, 21)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 10))
})
mainGradient.Rotation = 90

-- Sesuaikan ukuran panel dengan layar agar tetap muat di HP maupun desktop.
local function getViewportSize()
    local camera = workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(800, 600)
end

local function fitMainToScreen(centerPanel)
    local viewport = getViewportSize()
    local width = math.min(480, math.max(280, viewport.X - 24))
    local height = math.min(400, math.max(320, viewport.Y - 80))
    main.Size = UDim2.fromOffset(width, height)

    if centerPanel then
        main.Position = UDim2.fromOffset((viewport.X - width) / 2, (viewport.Y - height) / 2)
    else
        local x = main.Position.X.Offset
        local y = main.Position.Y.Offset
        main.Position = UDim2.fromOffset(
            math.clamp(x, 8, math.max(8, viewport.X - width - 8)),
            math.clamp(y, 8, math.max(8, viewport.Y - height - 8))
        )
    end
end

fitMainToScreen(true)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.defer(function() fitMainToScreen(false) end)
    local camera = workspace.CurrentCamera
    if camera then
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            fitMainToScreen(false)
        end)
    end
end)
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        fitMainToScreen(false)
    end)
end

local pagePrincipal = Instance.new("Frame", main)
pagePrincipal.Size, pagePrincipal.Position = UDim2.new(1, 0, 1, -50), UDim2.new(0, 0, 0, 50)
pagePrincipal.BackgroundTransparency = 1

local pageAjustes = Instance.new("Frame", main)
pageAjustes.Size, pageAjustes.Position = UDim2.new(1, 0, 1, -50), UDim2.new(0, 0, 0, 50)
pageAjustes.BackgroundTransparency, pageAjustes.Visible = 1, false

local function CreateBtn(text, pos, size, color, parent)
    local b = Instance.new("TextButton", parent)
    b.Size, b.Position, b.Text, b.BackgroundColor3 = size, pos, text, color
    b.BackgroundTransparency = 0.18
    b.TextColor3, b.Font, b.TextSize = Color3.fromRGB(249, 249, 249), Enum.Font.GothamBold, 10
    b.TextStrokeTransparency = 0.88
    b.AutoButtonColor = false

    local corner = Instance.new("UICorner", b)
    corner.CornerRadius = UDim.new(0, 9)
    local stroke = Instance.new("UIStroke", b)
    stroke.Color = Color3.fromRGB(198, 198, 198)
    stroke.Thickness = 0.8
    stroke.Transparency = 0.68
    local gradient = Instance.new("UIGradient", b)
    gradient.Color = ColorSequence.new(
        color:Lerp(Color3.fromRGB(255, 255, 255), 0.12),
        color:Lerp(Color3.fromRGB(0, 0, 0), 0.16)
    )
    gradient.Rotation = 90
    return b
end

local btnP = CreateBtn("UTAMA", UDim2.new(0.04, 0, 0.02, 5), UDim2.new(0.37, 0, 0, 35), Color3.fromRGB(37, 37, 37), main)
local btnA = CreateBtn("PENGATURAN", UDim2.new(0.43, 0, 0.02, 5), UDim2.new(0.37, 0, 0, 35), Color3.fromRGB(37, 37, 37), main)
local dragHandle = CreateBtn("⠿", UDim2.new(0.82, 0, 0.02, 5), UDim2.new(0.075, 0, 0, 35), Color3.fromRGB(57, 57, 57), main)
local btnClose = CreateBtn("×", UDim2.new(0.905, 0, 0.02, 5), UDim2.new(0.075, 0, 0, 35), Color3.fromRGB(57, 57, 57), main)
btnClose.TextSize = 20
btnClose.TextColor3 = Color3.fromRGB(245, 245, 245)

-- Tombol kecil tetap tersedia untuk membuka panel setelah ditutup.
local reopenButton = CreateBtn("MENU", UDim2.new(0, 14, 0, 100), UDim2.fromOffset(72, 34), Color3.fromRGB(39, 39, 39), sg)
reopenButton.Visible = not settings.gui_visible_on_start
reopenButton.ZIndex = 10

local function setMenuVisible(visible)
    main.Visible = visible
    reopenButton.Visible = not visible
end

btnClose.MouseButton1Click:Connect(function()
    setMenuVisible(false)
end)
reopenButton.MouseButton1Click:Connect(function()
    setMenuVisible(true)
end)

btnP.MouseButton1Click:Connect(function() pagePrincipal.Visible = true pageAjustes.Visible = false end)
btnA.MouseButton1Click:Connect(function() pagePrincipal.Visible = false pageAjustes.Visible = true end)

local bKorb = CreateBtn("KORBLOX", UDim2.new(0.05, 0, 0.05, 0), UDim2.new(0.4, 0, 0, 35), Color3.fromRGB(42, 42, 42), pagePrincipal)
local bHead = CreateBtn("HEADLESS", UDim2.new(0.05, 0, 0.17, 0), UDim2.new(0.4, 0, 0, 35), Color3.fromRGB(42, 42, 42), pagePrincipal)
local bUp = CreateBtn("NAIK (+)", UDim2.new(0.05, 0, 0.3, 0), UDim2.new(0.18, 0, 0, 35), Color3.fromRGB(67, 67, 67), pagePrincipal)
local bDown = CreateBtn("TURUN (-)", UDim2.new(0.27, 0, 0.3, 0), UDim2.new(0.18, 0, 0, 35), Color3.fromRGB(64, 64, 64), pagePrincipal)
local inputName = Instance.new("TextBox", pagePrincipal)
inputName.Size, inputName.Position = UDim2.new(0.4, 0, 0, 35), UDim2.new(0.05, 0, 0.65, 0)
inputName.PlaceholderText, inputName.BackgroundColor3, inputName.TextColor3 = "Nama Profil...", Color3.fromRGB(27, 27, 27), Color3.fromRGB(249, 249, 249)
inputName.BackgroundTransparency = 0.14
inputName.PlaceholderColor3 = Color3.fromRGB(173, 173, 173)
inputName.Font, inputName.TextSize, inputName.ClearTextOnFocus = Enum.Font.Gotham, 12, false
local inputNameCorner = Instance.new("UICorner", inputName)
inputNameCorner.CornerRadius = UDim.new(0, 9)
local inputNameStroke = Instance.new("UIStroke", inputName)
inputNameStroke.Color, inputNameStroke.Transparency = Color3.fromRGB(185, 185, 185), 0.68
local bSave = CreateBtn("SIMPAN PROFIL BARU", UDim2.new(0.05, 0, 0.8, 0), UDim2.new(0.4, 0, 0, 40), Color3.fromRGB(116, 116, 116), pagePrincipal)

local list = Instance.new("ScrollingFrame", pagePrincipal)
list.Size, list.Position = UDim2.new(0.45, 0, 0, 320), UDim2.new(0.5, 0, 0, 5)
list.BackgroundColor3, list.BorderSizePixel = Color3.fromRGB(19, 19, 19), 0
list.BackgroundTransparency = 0.20
list.ScrollBarImageColor3 = Color3.fromRGB(142, 142, 142)
list.ScrollBarThickness = 3
local listCorner = Instance.new("UICorner", list)
listCorner.CornerRadius = UDim.new(0, 12)
local listStroke = Instance.new("UIStroke", list)
listStroke.Color, listStroke.Transparency = Color3.fromRGB(181, 181, 181), 0.72
listStroke.Thickness = 0.8
local listGradient = Instance.new("UIGradient", list)
listGradient.Color = ColorSequence.new(Color3.fromRGB(34, 34, 34), Color3.fromRGB(16, 16, 16))
listGradient.Rotation = 90

local function CreateLabel(text, pos, parent)
    local l = Instance.new("TextLabel", parent)
    l.Text, l.Size, l.Position = text, UDim2.new(0.4,0,0,20), pos
    l.TextColor3, l.BackgroundTransparency, l.Font, l.TextXAlignment = Color3.fromRGB(247, 247, 247), 1, Enum.Font.GothamBold, Enum.TextXAlignment.Left
    l.TextSize = 11
    l.TextStrokeTransparency = 0.9
    return l
end

CreateLabel("ID MESH:", UDim2.new(0.05,0,0,10), pageAjustes)
local inMesh = Instance.new("TextBox", pageAjustes)
inMesh.Size, inMesh.Position, inMesh.Text = UDim2.new(0.4,0,0,35), UDim2.new(0.05,0,0,35), settings.global_mesh
inMesh.BackgroundColor3, inMesh.TextColor3 = Color3.fromRGB(27, 27, 27), Color3.fromRGB(249, 249, 249)
inMesh.BackgroundTransparency = 0.14
inMesh.Font, inMesh.TextSize, inMesh.ClearTextOnFocus = Enum.Font.Gotham, 12, false
local inMeshCorner = Instance.new("UICorner", inMesh)
inMeshCorner.CornerRadius = UDim.new(0, 9)
local inMeshStroke = Instance.new("UIStroke", inMesh)
inMeshStroke.Color, inMeshStroke.Transparency = Color3.fromRGB(185, 185, 185), 0.68

CreateLabel("ID TEKSTUR:", UDim2.new(0.05,0,0,85), pageAjustes)
local inTex = Instance.new("TextBox", pageAjustes)
inTex.Size, inTex.Position, inTex.Text = UDim2.new(0.4,0,0,35), UDim2.new(0.05,0,0,110), settings.global_tex
inTex.BackgroundColor3, inTex.TextColor3 = Color3.fromRGB(27, 27, 27), Color3.fromRGB(249, 249, 249)
inTex.BackgroundTransparency = 0.14
inTex.Font, inTex.TextSize, inTex.ClearTextOnFocus = Enum.Font.Gotham, 12, false
local inTexCorner = Instance.new("UICorner", inTex)
inTexCorner.CornerRadius = UDim.new(0, 9)
local inTexStroke = Instance.new("UIStroke", inTex)
inTexStroke.Color, inTexStroke.Transparency = Color3.fromRGB(185, 185, 185), 0.68

local bAutoG = CreateBtn("OTOMATIS: MATI", UDim2.new(0.05, 0, 0.45, 0), UDim2.new(0.4, 0, 0, 35), Color3.fromRGB(42, 42, 42), pageAjustes)
local bGuiG = CreateBtn("GUI SAAT MULAI: NYALA", UDim2.new(0.05, 0, 0.58, 0), UDim2.new(0.4, 0, 0, 35), Color3.fromRGB(42, 42, 42), pageAjustes)
local bSaveSettings = CreateBtn("SIMPAN PENGATURAN", UDim2.new(0.05, 0, 0.8, 0), UDim2.new(0.4, 0, 0, 40), Color3.fromRGB(97, 97, 97), pageAjustes)

local function SetGlassButtonColor(button, color)
    button.BackgroundColor3 = color
    local gradient = button:FindFirstChildOfClass("UIGradient")
    if gradient then
        gradient.Color = ColorSequence.new(
            color:Lerp(Color3.fromRGB(255, 255, 255), 0.12),
            color:Lerp(Color3.fromRGB(0, 0, 0), 0.16)
        )
    end
end

local function updateUI()
    SetGlassButtonColor(bKorb, korblox_active and Color3.fromRGB(116, 116, 116) or Color3.fromRGB(46, 46, 46))
    SetGlassButtonColor(bHead, headless_active and Color3.fromRGB(116, 116, 116) or Color3.fromRGB(46, 46, 46))
    bAutoG.Text = settings.auto_enabled and "OTOMATIS: NYALA" or "OTOMATIS: MATI"
    SetGlassButtonColor(bAutoG, settings.auto_enabled and Color3.fromRGB(116, 116, 116) or Color3.fromRGB(46, 46, 46))
    bGuiG.Text = settings.gui_visible_on_start and "GUI SAAT MULAI: NYALA" or "GUI SAAT MULAI: MATI"
    SetGlassButtonColor(bGuiG, settings.gui_visible_on_start and Color3.fromRGB(116, 116, 116) or Color3.fromRGB(46, 46, 46))
end

local function refresh()
    for _, v in pairs(list:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    local count = 0
    for name, data in pairs(settings.presets) do
        local f = Instance.new("Frame", list)
        f.Size, f.Position = UDim2.new(0.9, 0, 0, 40), UDim2.new(0.05, 0, 0, count * 45)
        f.BackgroundColor3, f.BackgroundTransparency = Color3.fromRGB(47, 47, 47), 0.18
        local cardCorner = Instance.new("UICorner", f)
        cardCorner.CornerRadius = UDim.new(0, 9)
        local cardStroke = Instance.new("UIStroke", f)
        cardStroke.Color, cardStroke.Thickness, cardStroke.Transparency = Color3.fromRGB(190, 190, 190), 0.75, 0.72
        local cardGradient = Instance.new("UIGradient", f)
        cardGradient.Color = ColorSequence.new(Color3.fromRGB(64, 64, 64), Color3.fromRGB(31, 31, 31))
        cardGradient.Rotation = 90
        local b = CreateBtn(name, UDim2.new(0, 0, 0, 0), UDim2.new(0.5, 0, 1, 0), (settings.auto_profile == name and Color3.fromRGB(97, 97, 97) or Color3.fromRGB(42, 42, 42)), f)
        b.MouseButton1Click:Connect(function() muatProfilDiSesi(name) updateUI() TerapkanSkin(Player.Character) end)
        local bSet = CreateBtn("OTOMATIS", UDim2.new(0.55, 0, 0, 0), UDim2.new(0.25, 0, 1, 0), (settings.auto_profile == name and Color3.fromRGB(116, 116, 116) or Color3.fromRGB(48, 48, 48)), f)
        bSet.MouseButton1Click:Connect(function() settings.auto_profile = name save() refresh() end)
        local bD = CreateBtn("X", UDim2.new(0.85, 0, 0, 0), UDim2.new(0.15, 0, 1, 0), Color3.fromRGB(59, 59, 59), f)
        bD.MouseButton1Click:Connect(function() if name ~= "Default" then settings.presets[name] = nil save() refresh() end end)
        count = count + 1
    end
    list.CanvasSize = UDim2.new(0,0,0, count * 45)
end

bKorb.MouseButton1Click:Connect(function() korblox_active = not korblox_active updateUI() TerapkanSkin(Player.Character) end)
bHead.MouseButton1Click:Connect(function() headless_active = not headless_active updateUI() TerapkanSkin(Player.Character) end)
bUp.MouseButton1Click:Connect(function() offset_Y = offset_Y + 0.1 TerapkanSkin(Player.Character) end)
bDown.MouseButton1Click:Connect(function() offset_Y = offset_Y - 0.1 TerapkanSkin(Player.Character) end)
bAutoG.MouseButton1Click:Connect(function() settings.auto_enabled = not settings.auto_enabled updateUI() end)
bGuiG.MouseButton1Click:Connect(function() settings.gui_visible_on_start = not settings.gui_visible_on_start updateUI() end)

bSaveSettings.MouseButton1Click:Connect(function()
    settings.global_mesh, settings.global_tex = inMesh.Text, inTex.Text
    save() TerapkanSkin(Player.Character)
    bSaveSettings.Text = "TERSIMPAN!"
    task.wait(1) bSaveSettings.Text = "SIMPAN PENGATURAN"
end)

bSave.MouseButton1Click:Connect(function()
    local n = inputName.Text ~= "" and inputName.Text or "Set_"..os.time()
    settings.presets[n] = {y = offset_Y, h = headless_active, k = korblox_active}
    save() refresh()
end)

Player.CharacterAppearanceLoaded:Connect(function(c)
    if settings.auto_enabled then muatProfilDiSesi(settings.auto_profile) end
    TerapkanSkin(c)
end)

Player.CharacterAdded:Connect(function(c)
    if settings.auto_enabled then muatProfilDiSesi(settings.auto_profile) end
    repeat task.wait() until c:FindFirstChild("Head") and c:FindFirstChild("RightUpperLeg")
    TerapkanSkin(c)
end)

-- Panel dapat digeser dari pegangan khusus dengan mouse maupun sentuhan.
local dragging = false
local dragStart = nil
local panelStart = nil

dragHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        panelStart = Vector2.new(main.Position.X.Offset, main.Position.Y.Offset)

        if input.UserInputType == Enum.UserInputType.Touch then
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        local viewport = getViewportSize()
        local maxX = math.max(8, viewport.X - main.AbsoluteSize.X - 8)
        local maxY = math.max(8, viewport.Y - main.AbsoluteSize.Y - 8)
        local x = math.clamp(panelStart.X + delta.X, 8, maxX)
        local y = math.clamp(panelStart.Y + delta.Y, 8, maxY)
        main.Position = UDim2.fromOffset(x, y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode[settings.key] then
        setMenuVisible(not main.Visible)
    end
end)

if Player.Character then TerapkanSkin(Player.Character) end
updateUI() refresh()