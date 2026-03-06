--[[
    ╔══════════════════════════════════════════════════════════╗
    ║           SWITCH HUB - PREMIUM  |  Fluent UI            ║
    ║                   By - tbobiito                         ║
    ╚══════════════════════════════════════════════════════════╝
]]

-- ══════════════════════════════════════════════════════════
-- ══                  SERVICES & INIT                     ══
-- ══════════════════════════════════════════════════════════
local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local TeleportService   = game:GetService("TeleportService")
local HttpService       = game:GetService("HttpService")
local VirtualUser       = game:GetService("VirtualUser")
local VIM               = game:GetService("VirtualInputManager")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")

local Plr     = Players.LocalPlayer
local PlaceId = game.PlaceId
local JobId   = game.JobId

-- World Detection
local World1, World2, World3 = false, false, false
if PlaceId == 2753915549 or PlaceId == 85211729168715 then
    World1 = true
elseif PlaceId == 4442272183 or PlaceId == 79091703265657 then
    World2 = true
elseif PlaceId == 7449423635 or PlaceId == 100117331123089 then
    World3 = true
end

-- ══════════════════════════════════════════════════════════
-- ══                  GLOBAL FLAGS                        ══
-- ══════════════════════════════════════════════════════════
_G.SelectWeapon    = "Melee"
_G.AutoFarm        = false
_G.FarmBone        = false
_G.FarmCake        = false
_G.Fullykatakuri   = false
_G.IgnoreKata      = false
_G.Hallow          = false
_G.Rdbone          = false
_G.RandomAuto      = false
_G.AutoStoreFruit  = false
_G.BringMonster    = true
_G.AutoHaki        = false
_G.AutoRaceV3      = false
_G.AutoRaceV4      = false
_G.AutoRejoin30m   = false
_G.AutoAttack      = false
_G.Grabfruit       = false
_G.TweenFruit      = false

StartBring = false
MonFarm    = ""
PosMon     = CFrame.new(0,0,0)

-- ══════════════════════════════════════════════════════════
-- ══               HELPER FUNCTIONS                       ══
-- ══════════════════════════════════════════════════════════
local function HRP()
    return Plr.Character and Plr.Character:FindFirstChild("HumanoidRootPart")
end

local function topos(cf)
    pcall(function()
        local hrp = HRP()
        if hrp then hrp.CFrame = cf end
    end)
end

local function TweenTo(cf) topos(cf) end
local function TP1(cf)     topos(cf) end

-- ══════════════════════════════════════════════════════════
-- ══              SELECTED WEAPON                         ══
-- ══════════════════════════════════════════════════════════
function FindWeapon(weaponType)
    local bp = Plr.Backpack
    for _, tool in pairs(bp:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == weaponType then
            return tool.Name
        end
    end
    return nil
end

function EquipWeapon(weaponName)
    pcall(function()
        if not _G.NotAutoEquip and Plr.Backpack:FindFirstChild(weaponName) then
            local tool = Plr.Backpack:FindFirstChild(weaponName)
            task.wait(0.1)
            Plr.Character.Humanoid:EquipTool(tool)
        end
    end)
end

function UnEquipWeapon(weaponName)
    pcall(function()
        if Plr.Character:FindFirstChild(weaponName) then
            _G.NotAutoEquip = true
            task.wait(0.5)
            Plr.Character:FindFirstChild(weaponName).Parent = Plr.Backpack
            task.wait(0.1)
            _G.NotAutoEquip = false
        end
    end)
end

task.spawn(function()
    while task.wait() do
        pcall(function()
            if _G.SelectWeapon == "Sword" then
                local n = FindWeapon("Sword")
                if n then _G.SelectWeapon = n end
            elseif _G.SelectWeapon == "Gun" then
                local n = FindWeapon("Gun")
                if n then _G.SelectWeapon = n end
            elseif _G.SelectWeapon == "Blox Fruit" or _G.SelectWeapon == "Fruit" then
                local n = FindWeapon("Blox Fruit")
                if n then _G.SelectWeapon = n end
            elseif _G.SelectWeapon == "Melee" then
                local n = FindWeapon("Melee")
                if n then _G.SelectWeapon = n end
            end
        end)
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══                  FLY (TWEEN 350)                     ══
-- ══════════════════════════════════════════════════════════
-- ══              FLY BẰNG TWEEN (Speed 350)              ══
-- ══════════════════════════════════════════════════════════
_G.FlyEnabled  = false
local FlySpeed = 350   -- studs/giây mặc định
local flyConn  = nil
local flyTween = nil

local function stopFly()
    _G.FlyEnabled = false
    if flyConn  then flyConn:Disconnect();  flyConn  = nil end
    if flyTween then flyTween:Cancel();     flyTween = nil end
    pcall(function()
        local char = Plr.Character
        if not char then return end
        local hum = char:FindFirstChild("Humanoid")
        if hum then hum.PlatformStand = false end
    end)
end

local function startFly()
    _G.FlyEnabled = true
    pcall(function()
        local char = Plr.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")
        if not hrp or not hum then return end

        hum.PlatformStand = true

        local cam = workspace.CurrentCamera

        flyConn = RunService.Heartbeat:Connect(function(dt)
            if not _G.FlyEnabled then return end
            pcall(function()
                local c = Plr.Character
                if not c then return end
                local r = c:FindFirstChild("HumanoidRootPart")
                if not r then return end

                -- Tính hướng di chuyển từ input
                local dir = Vector3.new(0, 0, 0)
                local cf  = cam.CFrame

                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    dir = dir + cf.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    dir = dir - cf.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    dir = dir - cf.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    dir = dir + cf.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    dir = dir + Vector3.new(0, 1, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    dir = dir - Vector3.new(0, 1, 0)
                end

                if dir.Magnitude > 0 then
                    -- Tính vị trí đích dựa trên speed và deltaTime
                    local dist      = FlySpeed * dt
                    local targetPos = r.Position + dir.Unit * dist
                    local targetCF  = CFrame.new(targetPos, targetPos + cf.LookVector)

                    -- Cancel tween cũ nếu còn
                    if flyTween then flyTween:Cancel() end

                    -- Tween mượt đến vị trí mới
                    flyTween = TweenService:Create(r,
                        TweenInfo.new(dt, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                        { CFrame = targetCF }
                    )
                    flyTween:Play()
                end
            end)
        end)
    end)
end

-- Tự bật lại sau respawn
Plr.CharacterAdded:Connect(function()
    if _G.FlyEnabled then
        task.wait(1)
        startFly()
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══                  ANTI KICK                           ══
-- ══════════════════════════════════════════════════════════
pcall(function()
    hookfunction(require(ReplicatedStorage.Effect.Container.Death), function() end)
    hookfunction(require(ReplicatedStorage.Effect.Container.Respawn), function() end)
end)

pcall(function()
    local meta = getrawmetatable(game)
    local old  = meta.__namecall
    setreadonly(meta, false)
    meta.__namecall = newcclosure(function(...)
        local method = getnamecallmethod()
        if method == "Kick" then return end
        return old(...)
    end)
end)

task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            local char = Plr.Character
            if char then
                local hum = char:FindFirstChild("Humanoid")
                if hum and hum.Health < 50 then hum.Health = hum.MaxHealth end
            end
        end)
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══               AUTO BUSO (AUTO HAKI)                  ══
-- ══════════════════════════════════════════════════════════
function Buso()
    pcall(function()
        local char = Plr.Character
        if char and not char:FindFirstChild("HasBuso") then
            local CommF = ReplicatedStorage.Remotes.CommF_
            if CommF then CommF:InvokeServer("Buso") end
        end
    end)
end
AutoHaki = Buso

task.spawn(function()
    while task.wait(0.1) do
        if _G.AutoHaki then pcall(Buso) end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══                 AUTO RACE V3                         ══
-- ══════════════════════════════════════════════════════════
task.spawn(function()
    while wait() do
        pcall(function()
            if _G.AutoRaceV3 then
                ReplicatedStorage.Remotes.CommE:FireServer("ActivateAbility")
            end
        end)
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══                 AUTO RACE V4                         ══
-- ══════════════════════════════════════════════════════════
task.spawn(function()
    while task.wait(0.5) do
        if _G.AutoRaceV4 then
            pcall(function()
                local char = Plr.Character
                if not char then return end
                local energy      = char:FindFirstChild("RaceEnergy")
                local transformed = char:FindFirstChild("RaceTransformed")
                if energy and transformed then
                    if energy.Value >= 1 and not transformed.Value then
                        VIM:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
                        task.wait(0.1)
                        VIM:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
                        task.wait(5)
                    end
                end
            end)
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══                  BRING MOB                           ══
-- ══════════════════════════════════════════════════════════
task.spawn(function()
    while task.wait() do
        pcall(function()
            for _, mob in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
                if _G.BringMonster and mob:FindFirstChild("Humanoid") and mob:FindFirstChild("HumanoidRootPart") then
                    local hrp = HRP()
                    if hrp and (StartBring and mob.Name == MonFarm or mob.Name == MonFarm) then
                        if (mob.HumanoidRootPart.Position - hrp.Position).Magnitude <= 320 then
                            if (mob.HumanoidRootPart.Position - PosMon.Position).Magnitude <= 320 then
                                mob.HumanoidRootPart.Size = Vector3.new(60, 60, 60)
                                mob.HumanoidRootPart.CanCollide = false
                                mob.Head.CanCollide = false
                                mob.HumanoidRootPart.CFrame = PosMon
                                mob.Humanoid.WalkSpeed = 0
                                if mob.Humanoid:FindFirstChild("Animator") then
                                    mob.Humanoid.Animator:Destroy()
                                end
                                pcall(function()
                                    sethiddenproperty(Plr, "SimulationRadius", math.huge)
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══              FARM KATAKURI                           ══
-- ══════════════════════════════════════════════════════════
local KataSpawnPos = CFrame.new(-2130.80712890625, 69.95634460449219, -12327.83984375)

task.spawn(function()
    while task.wait() do
        if _G.FarmCake then
            pcall(function()
                local enemies = game:GetService("Workspace").Enemies
                if not enemies:FindFirstChild("Cake Prince") then
                    local mobs = {"Cookie Crafter","Cake Guard","Baking Staff","Head Baker"}
                    local found = false
                    for _, name in ipairs(mobs) do
                        if enemies:FindFirstChild(name) then found = true break end
                    end
                    if found then
                        for _, mob in pairs(enemies:GetChildren()) do
                            if (mob.Name=="Cookie Crafter" or mob.Name=="Cake Guard" or
                                mob.Name=="Baking Staff"   or mob.Name=="Head Baker")
                                and mob:FindFirstChild("Humanoid")
                                and mob:FindFirstChild("HumanoidRootPart")
                                and mob.Humanoid.Health > 0
                            then
                                repeat
                                    task.wait()
                                    Buso()
                                    EquipWeapon(_G.SelectWeapon)
                                    mob.HumanoidRootPart.CanCollide = false
                                    mob.Humanoid.WalkSpeed = 0
                                    mob.Head.CanCollide = false
                                    mob.HumanoidRootPart.Size = Vector3.new(50,50,50)
                                    StartBring = true
                                    MonFarm = mob.Name
                                    PosMon  = mob.HumanoidRootPart.CFrame
                                    topos(mob.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                                    VirtualUser:CaptureController()
                                    VirtualUser:Button1Down(Vector2.new(1280, 672))
                                until not _G.FarmCake or not mob.Parent or mob.Humanoid.Health <= 0
                            end
                        end
                    else
                        StartBring = false
                        TP1(KataSpawnPos)
                        task.wait(0.5)
                    end
                else
                    if not _G.IgnoreKata then
                        for _, boss in pairs(enemies:GetChildren()) do
                            if boss.Name == "Cake Prince" and boss:FindFirstChild("Humanoid")
                                and boss:FindFirstChild("HumanoidRootPart") and boss.Humanoid.Health > 0
                            then
                                repeat
                                    task.wait()
                                    Buso()
                                    EquipWeapon(_G.SelectWeapon)
                                    boss.HumanoidRootPart.CanCollide = false
                                    boss.Humanoid.WalkSpeed = 0
                                    boss.HumanoidRootPart.Size = Vector3.new(70,70,70)
                                    if game:GetService("Workspace")._WorldOrigin:FindFirstChild("MochiSwirl") then
                                        topos(boss.HumanoidRootPart.CFrame * CFrame.new(0, -40, 0))
                                    else
                                        topos(boss.HumanoidRootPart.CFrame * CFrame.new(4, 10, 10))
                                    end
                                    VirtualUser:CaptureController()
                                    VirtualUser:Button1Down(Vector2.new(1280, 672))
                                until not _G.FarmCake or not boss.Parent or boss.Humanoid.Health <= 0
                                task.wait(1)
                            end
                        end
                    end
                end
            end)
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══            KILL DOUGH KING                           ══
-- ══════════════════════════════════════════════════════════
task.spawn(function()
    while wait() do
        if _G.Fullykatakuri then
            pcall(function()
                local enemies = game:GetService("Workspace").Enemies
                local RS = ReplicatedStorage
                if RS:FindFirstChild("Dough King") or enemies:FindFirstChild("Dough King") then
                    if not enemies:FindFirstChild("Dough King") then
                        topos(CFrame.new(-2009.2802734375, 4532.97216796875, -14937.3076171875))
                    else
                        for _, boss in pairs(enemies:GetChildren()) do
                            if boss.Name == "Dough King" and boss:FindFirstChild("Humanoid")
                                and boss:FindFirstChild("HumanoidRootPart") and boss.Humanoid.Health > 0
                            then
                                repeat
                                    wait()
                                    Buso()
                                    EquipWeapon(_G.SelectWeapon)
                                    boss.HumanoidRootPart.Size = Vector3.new(70,70,70)
                                    boss.HumanoidRootPart.CanCollide = false
                                    topos(boss.HumanoidRootPart.CFrame * CFrame.new(0, -40, 0))
                                    VirtualUser:CaptureController()
                                    VirtualUser:Button1Down(Vector2.new(1280, 672))
                                until _G.Fullykatakuri == false or not boss.Parent or boss.Humanoid.Health <= 0
                            end
                        end
                    end
                    return
                end
                if not Plr.PlayerGui.Main.Quest.Visible then
                    wait(0.5)
                    RS.Remotes.CommF_:InvokeServer("EliteHunter")
                end
            end)
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══                 FARM BONE                            ══
-- ══════════════════════════════════════════════════════════
local BoneAreaPos = CFrame.new(-9508.5673828125, 142.1398468017578, 5737.3603515625)
local BoneWaitPos = CFrame.new(-9506.234375, 172.130615234375, 6117.0771484375)

task.spawn(function()
    while wait() do
        if _G.FarmBone and World3 then
            pcall(function()
                local enemies    = game:GetService("Workspace").Enemies
                local boneEnemies = {"Reborn Skeleton","Living Zombie","Demonic Soul","Posessed Mummy"}
                local hrp = HRP()
                if hrp and (hrp.Position - BoneAreaPos.Position).Magnitude > 2000 then
                    TP1(BoneAreaPos)
                    task.wait(0.5)
                end
                local hasEnemy = false
                for _, name in ipairs(boneEnemies) do
                    if enemies:FindFirstChild(name) then hasEnemy = true break end
                end
                if not hasEnemy then
                    StartBring = false
                    topos(BoneWaitPos)
                    for _, obj in pairs(ReplicatedStorage:GetChildren()) do
                        for _, name in ipairs(boneEnemies) do
                            if obj.Name == name and obj:FindFirstChild("HumanoidRootPart") then
                                topos(obj.HumanoidRootPart.CFrame * CFrame.new(2, 20, 2))
                                break
                            end
                        end
                    end
                else
                    for _, mob in pairs(enemies:GetChildren()) do
                        local isBone = false
                        for _, name in ipairs(boneEnemies) do
                            if mob.Name == name then isBone = true break end
                        end
                        if isBone and mob:FindFirstChild("Humanoid")
                            and mob:FindFirstChild("HumanoidRootPart")
                            and mob.Humanoid.Health > 0
                        then
                            repeat
                                task.wait()
                                Buso()
                                EquipWeapon(_G.SelectWeapon)
                                mob.HumanoidRootPart.CanCollide = false
                                mob.Humanoid.WalkSpeed = 0
                                mob.Head.CanCollide = false
                                mob.HumanoidRootPart.Size = Vector3.new(50,50,50)
                                StartBring = true
                                MonFarm = mob.Name
                                PosMon  = mob.HumanoidRootPart.CFrame
                                topos(mob.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                                pcall(function()
                                    sethiddenproperty(Plr, "SimulationRadius", math.huge)
                                end)
                            until not _G.FarmBone or not mob.Parent or mob.Humanoid.Health <= 0
                        end
                    end
                end
            end)
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══           AUTO HALLOW SCYTHE (Soul Reaper)           ══
-- ══════════════════════════════════════════════════════════
local SoulReaperSpawnPos = CFrame.new(-8932.322265625, 146.83154296875, 6062.55078125)

task.spawn(function()
    while wait() do
        pcall(function()
            if _G.Hallow then
                local enemies = game:GetService("Workspace").Enemies

                -- Hallow Boss không tồn tại → đến khu vực spawn
                if not enemies:FindFirstChild("Soul Reaper") then
                    local bp   = Plr.Backpack
                    local char = Plr.Character

                    if bp:FindFirstChild("Hallow Essence") or (char and char:FindFirstChild("Hallow Essence")) then
                        repeat
                            TP1(SoulReaperSpawnPos)
                            wait()
                        until (SoulReaperSpawnPos.Position - HRP().Position).Magnitude <= 8
                        EquipWeapon("Hallow Essence")
                    elseif ReplicatedStorage:FindFirstChild("Soul Reaper") then
                        local sr = ReplicatedStorage:FindFirstChild("Soul Reaper")
                        TP1(sr.HumanoidRootPart.CFrame * CFrame.new(2, 20, 2))
                    else
                        -- Từ file spawn_boss_hallow.txt: di chuyển tới Haunted Castle
                        topos(CFrame.new(-5248.12, 15.88, 6284.34))
                    end
                else
                    -- Boss xuất hiện → tiêu diệt
                    for _, mob in pairs(enemies:GetChildren()) do
                        if mob.Name == "Soul Reaper" and mob:FindFirstChild("HumanoidRootPart")
                            and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0
                        then
                            repeat
                                task.wait()
                                AutoHaki()
                                EquipWeapon(_G.SelectWeapon)
                                mob.HumanoidRootPart.CanCollide = false
                                mob.Humanoid.WalkSpeed = 0
                                mob.HumanoidRootPart.Size = Vector3.new(50, 50, 50)
                                topos(mob.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                                VirtualUser:CaptureController()
                                VirtualUser:Button1Down(Vector2.new(1280, 672))
                            until not _G.Hallow or not mob.Parent or mob.Humanoid.Health <= 0
                        end
                    end
                end
            end
        end)
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══               TRADE BONE                             ══
-- ══════════════════════════════════════════════════════════
task.spawn(function()
    while wait(0.1) do
        if _G.Rdbone then
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
            end)
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══             AUTO RANDOM FRUIT                        ══
-- ══════════════════════════════════════════════════════════
task.spawn(function()
    pcall(function()
        while wait() do
            if _G.RandomAuto then
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Cousin", "Buy")
            end
        end
    end)
end)

-- ══════════════════════════════════════════════════════════
-- ══               STORE FRUIT                            ══
-- ══════════════════════════════════════════════════════════
local fruitList = {
    {"Rocket Fruit","Rocket-Rocket"},   {"Spin Fruit","Spin-Spin"},
    {"Blade Fruit","Blade-Blade"},      {"Spring Fruit","Spring-Spring"},
    {"Bomb Fruit","Bomb-Bomb"},         {"Smoke Fruit","Smoke-Smoke"},
    {"Spike Fruit","Spike-Spike"},      {"Flame Fruit","Flame-Flame"},
    {"Eagle Fruit","Eagle-Eagle"},      {"Ice Fruit","Ice-Ice"},
    {"Sand Fruit","Sand-Sand"},         {"Dark Fruit","Dark-Dark"},
    {"Diamond Fruit","Diamond-Diamond"},{"Light Fruit","Light-Light"},
    {"Rubber Fruit","Rubber-Rubber"},   {"Creation Fruit","Creation-Creation"},
    {"Ghost Fruit","Ghost-Ghost"},      {"Magma Fruit","Magma-Magma"},
    {"Quake Fruit","Quake-Quake"},      {"Buddha Fruit","Buddha-Buddha"},
    {"Love Fruit","Love-Love"},         {"Spider Fruit","Spider-Spider"},
    {"Sound Fruit","Sound-Sound"},      {"Phoenix Fruit","Phoenix-Phoenix"},
    {"Portal Fruit","Portal-Portal"},   {"Lightning Fruit","Lightning-Lightning"},
    {"Pain Fruit","Pain-Pain"},         {"Blizzard Fruit","Blizzard-Blizzard"},
    {"Gravity Fruit","Gravity-Gravity"},{"Mammoth Fruit","Mammoth-Mammoth"},
    {"T-Rex Fruit","T-Rex-T-Rex"},      {"Dough Fruit","Dough-Dough"},
    {"Shadow Fruit","Shadow-Shadow"},   {"Venom Fruit","Venom-Venom"},
    {"Gas Fruit","Gas-Gas"},            {"Control Fruit","Control-Control"},
    {"Spirit Fruit","Spirit-Spirit"},   {"Leopard Fruit","Leopard-Leopard"},
    {"Yeti Fruit","Yeti-Yeti"},         {"Kitsune Fruit","Kitsune-Kitsune"},
    {"Dragon Fruit","Dragon-Dragon"}
}

task.spawn(function()
    while task.wait(0.2) do
        if _G.AutoStoreFruit then
            pcall(function()
                local char = Plr.Character or Plr.CharacterAdded:Wait()
                local bp   = Plr:WaitForChild("Backpack")
                for _, pair in ipairs(fruitList) do
                    local fruitName     = pair[1]
                    local fruitOriginal = pair[2]
                    local tool = bp:FindFirstChild(fruitName) or char:FindFirstChild(fruitName)
                    if tool then
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", fruitOriginal, tool)
                        break
                    end
                end
            end)
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══                AUTO REJOIN                           ══
-- ══════════════════════════════════════════════════════════
local RejoinRunning = false

function GetNewServer()
    local Servers = {}
    pcall(function()
        local req  = game:HttpGet("https://games.roblox.com/v1/games/"..PlaceId.."/servers/Public?sortOrder=Asc&limit=100")
        local data = HttpService:JSONDecode(req)
        for _, server in pairs(data.data) do
            if server.playing < server.maxPlayers and server.id ~= JobId then
                table.insert(Servers, server.id)
            end
        end
    end)
    if #Servers > 0 then return Servers[math.random(1, #Servers)] end
end

task.spawn(function()
    while task.wait(1) do
        if _G.AutoRejoin30m and not RejoinRunning then
            RejoinRunning = true
            task.spawn(function()
                while _G.AutoRejoin30m do
                    task.wait(1800)
                    if not _G.AutoRejoin30m then break end
                    local newServer = GetNewServer()
                    if newServer then
                        TeleportService:TeleportToPlaceInstance(PlaceId, newServer, Plr)
                    else
                        TeleportService:Teleport(PlaceId, Plr)
                    end
                end
                RejoinRunning = false
            end)
        end
    end
end)

local Admins = {
    red_game43=true, rip_indra=true, Axiore=true, Polkster=true,
    wenlocktoad=true, Daigrock=true, toilamvidamme=true, oofficialnoobie=true,
    Uzoth=true, Azarth=true, arlthmetic=true, Death_King=true,
    Lunoven=true, TheGreateAced=true, rip_fud=true, drip_mama=true,
    layandikit12=true, Hingoi=true,
}
task.spawn(function()
    while task.wait(1) do
        for _, player in pairs(Players:GetPlayers()) do
            if Admins[player.Name] then
                local newServer = GetNewServer()
                if newServer then
                    TeleportService:TeleportToPlaceInstance(PlaceId, newServer, Plr)
                else
                    TeleportService:Teleport(PlaceId, Plr)
                end
                break
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══              FAST ATTACK SETUP                       ══
-- ══════════════════════════════════════════════════════════
local v1 = next
local v2 = {
    game.ReplicatedStorage.Util,
    game.ReplicatedStorage.Common,
    game.ReplicatedStorage.Remotes,
    game.ReplicatedStorage.Assets,
    game.ReplicatedStorage.FX,
}
local v3_fa = nil
local u4 = nil
local u5 = nil

while true do
    local v6
    v3_fa, v6 = v1(v2, v3_fa)
    if v3_fa == nil then break end
    local v7 = next
    local v8, v9 = v6:GetChildren()
    while true do
        local v10
        v9, v10 = v7(v8, v9)
        if v9 == nil then break end
        if v10:IsA('RemoteEvent') and v10:GetAttribute('Id') then
            u5 = v10:GetAttribute('Id')
            u4 = v10
        end
    end
    v6.ChildAdded:Connect(function(p11)
        if p11:IsA('RemoteEvent') and p11:GetAttribute('Id') then
            u5 = p11:GetAttribute('Id')
            u4 = p11
        end
    end)
end

task.spawn(function()
    while task.wait(0.0001) do
        if _G.AutoAttack then
            local _Character = game.Players.LocalPlayer.Character
            local v13
            if _Character then
                v13 = _Character:FindFirstChild('HumanoidRootPart')
            else
                v13 = _Character
            end
            local v14, v15, v16 = ipairs({ workspace.Enemies, workspace.Characters })
            local u17 = {}
            while true do
                local v18
                v16, v18 = v14(v15, v16)
                if v16 == nil then break end
                local v19, v20, v21 = ipairs(v18 and v18:GetChildren() or {})
                while true do
                    local v22
                    v21, v22 = v19(v20, v21)
                    if v21 == nil then break end
                    local _HumanoidRootPart = v22:FindFirstChild('HumanoidRootPart')
                    local _Humanoid         = v22:FindFirstChild('Humanoid')
                    if v22 ~= _Character and (_HumanoidRootPart and (_Humanoid and (_Humanoid.Health > 0 and (_HumanoidRootPart.Position - v13.Position).Magnitude <= 60))) then
                        local v25, v26, v27 = ipairs(v22:GetChildren())
                        while true do
                            local v28
                            v27, v28 = v25(v26, v27)
                            if v27 == nil then break end
                            if v28:IsA('BasePart') and (_HumanoidRootPart.Position - v13.Position).Magnitude <= 60 then
                                u17[#u17 + 1] = {v22, v28}
                            end
                        end
                    end
                end
            end
            local _Tool = _Character:FindFirstChildOfClass('Tool')
            if #u17 > 0 and (_Tool and (_Tool:GetAttribute('WeaponType') == 'Melee' or _Tool:GetAttribute('WeaponType') == 'Sword')) then
                pcall(function()
                    require(game.ReplicatedStorage.Modules.Net):RemoteEvent('RegisterHit', true)
                    game.ReplicatedStorage.Modules.Net['RE/RegisterAttack']:FireServer()
                    local _Head = u17[1][1]:FindFirstChild('Head')
                    if _Head then
                        game.ReplicatedStorage.Modules.Net['RE/RegisterHit']:FireServer(_Head, u17, {}, tostring(game.Players.LocalPlayer.UserId):sub(2, 4) .. tostring(coroutine.running()):sub(11, 15))
                        cloneref(u4):FireServer(string.gsub('RE/RegisterHit', '.', function(p31)
                            return string.char(bit32.bxor(string.byte(p31), math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1))
                        end), bit32.bxor(u5 + 909090, game.ReplicatedStorage.Modules.Net.seed:InvokeServer() * 2), _Head, u17)
                    end
                end)
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══              FRUIT SPAWN LOOPS                       ══
-- ══════════════════════════════════════════════════════════
-- Bypass Fruit
spawn(function()
    while wait(0.1) do
        if _G.Grabfruit then
            for _, v1089 in pairs(game.Workspace:GetChildren()) do
                if string.find(v1089.Name, "Fruit") then
                    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = v1089.Handle.CFrame
                end
            end
        end
    end
end)

-- Tween To Fruit Spawn
spawn(function()
    while wait(0.1) do
        if _G.TweenFruit then
            for _, v1086 in pairs(game.Workspace:GetChildren()) do
                if string.find(v1086.Name, "Fruit") then
                    TP1(v1086.Handle.CFrame)
                end
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══         BUS & FRUIT TIMER STATE                      ══
-- ══════════════════════════════════════════════════════════
local randomFruitEndTime  = nil   -- os.time() khi hết 2 giờ
local randomBoneEndTime   = nil   -- os.time() khi hết 1 giờ

local function formatCountdown(endTime)
    if not endTime then return "Chưa bắt đầu" end
    local remaining = endTime - os.time()
    if remaining <= 0 then return "⏰ Hết giờ!" end
    local h = math.floor(remaining / 3600)
    local m = math.floor((remaining % 3600) / 60)
    local s = remaining % 60
    return string.format("%02d:%02d:%02d", h, m, s)
end

-- ══════════════════════════════════════════════════════════
-- ══          FLUENT UI LIBRARY LOAD                      ══
-- ══════════════════════════════════════════════════════════
local Fluent      = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local Interface   = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

-- ══════════════════════════════════════════════════════════
-- ══                  MAIN WINDOW                         ══
-- ══════════════════════════════════════════════════════════
local Window = Fluent:CreateWindow({
    Title       = "Switch Hub - Premium",
    SubTitle    = "By - tbobiito",
    TabWidth    = 140,
    Theme       = "Dark",
    Acrylic     = true,
    Size        = UDim2.fromOffset(560, 340),
    MinimizeKey = Enum.KeyCode.LeftControl,
})

-- ══════════════════════════════════════════════════════════
-- ══            TOGGLE UI BUTTON (TOP LEFT)               ══
-- ══════════════════════════════════════════════════════════
-- Tạo nút tròn avatar nổi trên góc trái màn hình
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name            = "SwitchHubToggleGui"
ScreenGui.ResetOnSpawn    = false
ScreenGui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset  = true
ScreenGui.Parent          = game:GetService("CoreGui")

local ToggleBtn = Instance.new("ImageButton")
ToggleBtn.Name            = "ToggleBtn"
ToggleBtn.Size            = UDim2.fromOffset(52, 52)
ToggleBtn.Position        = UDim2.new(0, 14, 0, 14)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Image           = "rbxassetid://16060333448"
ToggleBtn.Parent          = ScreenGui

-- Bo tròn nút
local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(1, 0)
BtnCorner.Parent       = ToggleBtn

-- Viền trắng nét
local BtnStroke = Instance.new("UIStroke")
BtnStroke.Color     = Color3.fromRGB(255, 255, 255)
BtnStroke.Thickness = 2.5
BtnStroke.Parent    = ToggleBtn

-- Khóa vị trí: không thể kéo
ToggleBtn.Active = false

-- Trạng thái UI
local UIVisible = true

ToggleBtn.MouseButton1Click:Connect(function()
    UIVisible = not UIVisible
    if UIVisible then
        Window:Show()
    else
        Window:Hide()
    end
    -- Hiệu ứng nhấn nhẹ
    local tweenInfo = TweenInfo.new(0.08, Enum.EasingStyle.Quad)
    TweenService:Create(ToggleBtn, tweenInfo, { Size = UDim2.fromOffset(46, 46) }):Play()
    task.wait(0.08)
    TweenService:Create(ToggleBtn, tweenInfo, { Size = UDim2.fromOffset(52, 52) }):Play()
end)

-- ══════════════════════════════════════════════════════════
-- ══                    TABS                              ══
-- ══════════════════════════════════════════════════════════
local Tabs = {
    Main    = Window:AddTab({ Title = "Main",    Icon = "sword" }),
    Farm    = Window:AddTab({ Title = "Farm",    Icon = "skull" }),
    TusFruit= Window:AddTab({ Title = "Tus & Fruit", Icon = "cherry" }),
    Utility = Window:AddTab({ Title = "Utility", Icon = "shield" }),
    Settings= Window:AddTab({ Title = "Settings",Icon = "settings" }),
}

-- ══════════════════════════════════════════════════════════
-- ══              TAB: MAIN                               ══
-- ══════════════════════════════════════════════════════════
local MainTab = Tabs.Main

-- Selected Weapon Dropdown
MainTab:AddDropdown("SelectWeapon", {
    Title   = "Selected Weapon",
    Values  = { "Melee", "Sword", "Gun", "Blox Fruit" },
    Default = "Melee",
    Callback = function(v)
        _G.SelectWeapon = v
    end
})

-- Fast Attack Toggle
MainTab:AddToggle("FastAttack", {
    Title   = "Fast Attack",
    Default = false,
    Callback = function(v)
        _G.AutoAttack = v
    end
})

-- Auto Buso / Haki
MainTab:AddToggle("AutoBuso", {
    Title   = "Auto Buso (Haki)",
    Default = false,
    Callback = function(v)
        _G.AutoHaki = v
    end
})

-- Bring Mob
MainTab:AddToggle("BringMob", {
    Title   = "Bring Mob",
    Default = true,
    Callback = function(v)
        _G.BringMonster = v
    end
})

-- Fly Toggle
MainTab:AddToggle("FlyToggle", {
    Title   = "Fly (Tween Speed)",
    Default = false,
    Callback = function(v)
        if v then
            startFly()
        else
            stopFly()
        end
    end
})

-- Fly Speed Slider
MainTab:AddSlider("FlySpeed", {
    Title    = "Fly Speed",
    Default  = 350,
    Min      = 50,
    Max      = 1000,
    Rounding = 0,
    Callback = function(v)
        FlySpeed = v
    end
})

-- Auto Race V3
MainTab:AddToggle("AutoRaceV3", {
    Title   = "Auto Race V3",
    Default = false,
    Callback = function(v)
        _G.AutoRaceV3 = v
    end
})

-- Auto Race V4
MainTab:AddToggle("AutoRaceV4", {
    Title   = "Auto Race V4",
    Default = false,
    Callback = function(v)
        _G.AutoRaceV4 = v
    end
})

-- Auto Rejoin 30m
MainTab:AddToggle("AutoRejoin", {
    Title   = "Auto Rejoin (30m)",
    Default = false,
    Callback = function(v)
        _G.AutoRejoin30m = v
    end
})

-- Manual Rejoin Button
MainTab:AddButton({
    Title       = "Rejoin Now",
    Description = "Server hop ngay lập tức",
    Callback    = function()
        local newServer = GetNewServer()
        if newServer then
            TeleportService:TeleportToPlaceInstance(PlaceId, newServer, Plr)
        else
            TeleportService:Teleport(PlaceId, Plr)
        end
    end
})

-- ══════════════════════════════════════════════════════════
-- ══              TAB: FARM                               ══
-- ══════════════════════════════════════════════════════════
local FarmTab = Tabs.Farm

-- ── Hallow Scythe ──
FarmTab:AddSection("Hallow Scythe")

FarmTab:AddToggle("HallowScythe", {
    Title   = "Auto Hallow Scythe",
    Default = false,
    Callback = function(v)
        _G.Hallow = v
    end
})

-- ── Katakuri / Cake Island ──
FarmTab:AddSection("Katakuri / Cake Island")

FarmTab:AddToggle("FarmKatakuri", {
    Title   = "Farm Katakuri (Cake Prince)",
    Default = false,
    Callback = function(v)
        _G.FarmCake = v
    end
})

FarmTab:AddToggle("IgnoreKata", {
    Title   = "Ignore Katakuri Boss",
    Default = false,
    Callback = function(v)
        _G.IgnoreKata = v
    end
})

FarmTab:AddToggle("KillDoughKing", {
    Title   = "Kill Dough King (Kata V2)",
    Default = false,
    Callback = function(v)
        _G.Fullykatakuri = v
    end
})

-- ── Bone Island ──
FarmTab:AddSection("Bone Island (World 3)")

FarmTab:AddToggle("FarmBone", {
    Title   = "Auto Farm Bone",
    Default = false,
    Callback = function(v)
        _G.FarmBone = v
    end
})

FarmTab:AddToggle("TradeBone", {
    Title   = "Trade Bone (Pay Bone)",
    Default = false,
    Callback = function(v)
        _G.Rdbone = v
    end
})

-- ══════════════════════════════════════════════════════════
-- ══         TAB: TUS & FRUIT                             ══
-- ══════════════════════════════════════════════════════════
local TFTab = Tabs.TusFruit

-- ── Mob Counter (Katakuri) ──
TFTab:AddSection("Quái còn lại → Katakuri")

local MobCounterParagraph = TFTab:AddParagraph({
    Title = "Mob Counter",
    Content = "Đang đếm..."
})

-- Cập nhật số quái mỗi giây
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local kataEnemies = {"Cookie Crafter","Cake Guard","Baking Staff","Head Baker"}
            local count = 0
            for _, mob in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
                for _, name in ipairs(kataEnemies) do
                    if mob.Name == name then count = count + 1 break end
                end
            end
            MobCounterParagraph:Set({
                Title   = "Quái còn lại (Katakuri)",
                Content = "🗡 " .. count .. " mob (Cookie Crafter / Cake Guard / Baking Staff / Head Baker)"
            })
        end)
    end
end)

-- ── Fruit Timers ──
TFTab:AddSection("Timer Fruit & Bone")

local FruitTimerParagraph = TFTab:AddParagraph({
    Title   = "Random Fruit Timer (2h)",
    Content = "Chưa bắt đầu"
})

local BoneTimerParagraph = TFTab:AddParagraph({
    Title   = "Random Bone Timer (1h)",
    Content = "Chưa bắt đầu"
})

TFTab:AddButton({
    Title       = "Bắt đầu Random Fruit Timer (2h)",
    Description = "Bắt đầu đếm ngược 2 tiếng khi nhấn",
    Callback    = function()
        randomFruitEndTime = os.time() + 7200
        Fluent:Notify({ Title = "Fruit Timer", Content = "Đã bắt đầu đếm ngược 2 giờ!", Duration = 4 })
    end
})

TFTab:AddButton({
    Title       = "Bắt đầu Random Bone Timer (1h)",
    Description = "Bắt đầu đếm ngược 1 tiếng khi nhấn",
    Callback    = function()
        randomBoneEndTime = os.time() + 3600
        Fluent:Notify({ Title = "Bone Timer", Content = "Đã bắt đầu đếm ngược 1 giờ!", Duration = 4 })
    end
})

TFTab:AddButton({
    Title    = "Reset Timers",
    Callback = function()
        randomFruitEndTime = nil
        randomBoneEndTime  = nil
        Fluent:Notify({ Title = "Reset", Content = "Đã reset tất cả timer!", Duration = 3 })
    end
})

-- Cập nhật timer mỗi giây
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            FruitTimerParagraph:Set({
                Title   = "Random Fruit Timer (2h)",
                Content = "⏱ " .. formatCountdown(randomFruitEndTime)
            })
            BoneTimerParagraph:Set({
                Title   = "Random Bone Timer (1h)",
                Content = "⏱ " .. formatCountdown(randomBoneEndTime)
            })
        end)
    end
end)

-- ── Fruit Spawn ──
TFTab:AddSection("Fruit Spawn")

TFTab:AddToggle("BypassFruit", {
    Title       = "Bypass Fruit",
    Description = "Teleport thẳng vào quả Fruit spawn",
    Default     = false,
    Callback    = function(v)
        _G.Grabfruit = v
    end
})

TFTab:AddToggle("TweenToFruitSpawn", {
    Title       = "Tween To Fruit Spawn",
    Description = "Tween đến vị trí Fruit spawn",
    Default     = false,
    Callback    = function(v)
        _G.TweenFruit = v
    end
})

TFTab:AddToggle("AutoRandomFruit", {
    Title       = "Auto Random Fruit (Cousin NPC)",
    Default     = false,
    Callback    = function(v)
        _G.RandomAuto = v
    end
})

TFTab:AddToggle("AutoStoreFruit", {
    Title       = "Auto Store Fruit",
    Default     = false,
    Callback    = function(v)
        _G.AutoStoreFruit = v
    end
})

-- ══════════════════════════════════════════════════════════
-- ══              TAB: UTILITY                            ══
-- ══════════════════════════════════════════════════════════
local UtilTab = Tabs.Utility

UtilTab:AddSection("Anti Cheat / Protection")

UtilTab:AddParagraph({
    Title   = "Anti Kick",
    Content = "✅ Đã kích hoạt tự động — Hook namecall & Death/Respawn"
})

UtilTab:AddParagraph({
    Title   = "Admin Hop",
    Content = "✅ Tự động server-hop khi phát hiện Admin trong server"
})

UtilTab:AddSection("Thông tin nhân vật")

local InfoParagraph = UtilTab:AddParagraph({
    Title   = "Player Info",
    Content = "Đang tải..."
})

task.spawn(function()
    while task.wait(2) do
        pcall(function()
            local char = Plr.Character
            if char then
                local hum = char:FindFirstChild("Humanoid")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hum and hrp then
                    InfoParagraph:Set({
                        Title   = "Player Info",
                        Content = string.format(
                            "❤ HP: %.0f / %.0f\n📍 Pos: %.0f, %.0f, %.0f\n🌍 World: %s",
                            hum.Health, hum.MaxHealth,
                            hrp.Position.X, hrp.Position.Y, hrp.Position.Z,
                            World1 and "World 1" or World2 and "World 2" or World3 and "World 3" or "Unknown"
                        )
                    })
                end
            end
        end)
    end
end)

-- ══════════════════════════════════════════════════════════
-- ══              TAB: SETTINGS                           ══
-- ══════════════════════════════════════════════════════════
local SettingsTab = Tabs.Settings

Interface:SetLibrary(Fluent)
SaveManager:SetLibrary(Fluent)

Interface:BuildInterfaceSection(SettingsTab)
SaveManager:BuildConfigSection(SettingsTab)

-- Acrylic Toggle
SettingsTab:AddToggle("AcrylicToggle", {
    Title   = "Acrylic (Blur Background)",
    Default = true,
    Callback = function(v)
        Window:SetAcrylic(v)
    end
})

-- Theme Dropdown
SettingsTab:AddDropdown("ThemeSelect", {
    Title   = "UI Theme",
    Values  = { "Dark", "Light", "Darker", "Vynixu" },
    Default = "Dark",
    Callback = function(v)
        Fluent:SetTheme(v)
    end
})

-- ══════════════════════════════════════════════════════════
-- ══              SAVE MANAGER INIT                       ══
-- ══════════════════════════════════════════════════════════
SaveManager:SetFolder("SwitchHubPremium")
SaveManager:SetIgnoreIndexes({ "AcrylicToggle", "ThemeSelect" })

-- ══════════════════════════════════════════════════════════
-- ══              NOTIFY LOADED                           ══
-- ══════════════════════════════════════════════════════════
Fluent:Notify({
    Title    = "Switch Hub Premium",
    Content  = "✅ Script đã load thành công! By tbobiito",
    Duration = 5,
})

print("[SwitchHub] ✅ Load thành công!")
