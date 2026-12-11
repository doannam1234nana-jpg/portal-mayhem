-- Load Rayfield UI Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LogService = game:GetService("LogService")
local LocalPlayer = Players.LocalPlayer

-- Nạp module EconomyClient
local NetworkFolder = ReplicatedStorage:WaitForChild("Network")
local EconomyClient = require(NetworkFolder:WaitForChild("EconomyClient"))

-- ==========================================
-- DỮ LIỆU 47 WORLD ĐÃ GHI LẠI CHÍNH XÁC
-- ==========================================
local SavedWorldsData = {
    ["Hiverra"]       = { CFrame = CFrame.new(-1875.00, 3.00, -24339.87),  Folders = {"Hiverra.HiveAmber"} },
    ["Mycelia"]       = { CFrame = CFrame.new(13125.02, 5.64, -13089.27),  Folders = {"Mycelia.Glowcaps"} },
    ["Ossuary"]       = { CFrame = CFrame.new(16872.62, 3.00, -16841.45),  Folders = {"Ossuary.AncientMarrow"} },
    ["Cryovale"]      = { CFrame = CFrame.new(15000.62, 3.00, 15033.58),   Folders = {"Cryovale.FrostCores"} },
    ["Verdantis"]     = { CFrame = CFrame.new(1874.98, 3.00, -24340.08),   Folders = {"Verdantis.SunbloomSeed"} },
    ["Magmora"]       = { CFrame = CFrame.new(-7499.03, 3.00, -14969.74),  Folders = {"Magmora.MagmaCores"} },
    ["Gleebus"]       = { CFrame = CFrame.new(7500.66, 3.00, 15031.48),    Folders = {"Gleebus.Gleerocks"} },
    ["Voltaris"]      = { CFrame = CFrame.new(-1.38, 3.00, -14967.45),     Folders = {"Voltaris.StormGlass"} },
    ["Colossa"]       = { CFrame = CFrame.new(16874.16, 3.40, -13090.86),  Folders = {"Colossa.GiantSugar"} },
    ["Mirrormere"]    = { CFrame = CFrame.new(16878.28, 3.00, -5594.25),   Folders = {"Mirrormere.Quicksilver"} },
    ["Inkwell"]       = { CFrame = CFrame.new(13125.06, 3.00, -16841.64),  Folders = {"Inkwell.InkDrop"} },
    ["Nimbara"]       = { CFrame = CFrame.new(13122.15, 3.00, -5592.46),   Folders = {"Nimbara.CloudWisp"} },
    ["Prismara"]      = { CFrame = CFrame.new(0.00, 3.00, 15032.79),       Folders = {"Prismara.PrismShards"} },
    ["Radiav"]        = { CFrame = CFrame.new(-15001.63, 3.00, -7464.02),  Folders = {"Radiav.PlasmaEssence"} },
    ["Chronaxis"]     = { CFrame = CFrame.new(-7497.83, 3.00, 15030.70),   Folders = {"Chronaxis.ChronoSand"} },
    ["Resonara"]      = { CFrame = CFrame.new(16874.50, 3.00, -9341.06),   Folders = {"Resonara.Bells", "Resonara.EchoCrystal", "Resonara.Forks"} },
    ["Nautilon"]      = { CFrame = CFrame.new(-15000.00, 3.90, -14965.67), Folders = {"Nautilon.AbyssPearls"} },
    ["Valeiet"]       = { CFrame = CFrame.new(-14999.81, 3.12, 7532.41),   Folders = {"Valeiet.TungstenCubes"} },
    ["Gravalis"]      = { CFrame = CFrame.new(-15003.77, 3.00, 15033.29),  Folders = {"Gravalis.Gravitite"} },
    ["Cronendburg"]   = { CFrame = CFrame.new(-14973.38, 4.06, 61.94),     Folders = {"Cronendburg.Cronendjuice"} },
    ["BlipzChitz"]    = { CFrame = CFrame.new(-16870.22, 3.40, -20594.31), Folders = {"BlipzChitz.PrizeTicket"} },
    ["Lanterna"]      = { CFrame = CFrame.new(1879.63, 5.04, -20592.85),   Folders = {"Lanterna.Wishflame"} },
    ["Mikroverse"]    = { CFrame = CFrame.new(13123.58, 3.00, -20599.89),  Folders = {"Mikroverse.GoobleCharge"} },
    ["Foopyland"]     = { CFrame = CFrame.new(14981.44, 3.00, 7565.82),    Folders = {"Foopyland.RainbowDew"} },
    ["Gearworld"]     = { CFrame = CFrame.new(9377.50, 3.20, -20590.74),   Folders = {"Gearworld.BrassCog"} },
    ["Bubblara"]      = { CFrame = CFrame.new(24496.48, 3.00, -24211.76),  Folders = {"Bubblara.BubblePearl"} },
    ["Foldara"]       = { CFrame = CFrame.new(20660.82, 3.00, -24322.22),  Folders = {"Foldara.OrigamiStar"} },
    ["PergePlanet"]   = { CFrame = CFrame.new(22472.83, 3.00, -68.63),     Folders = {"PergePlanet.HarvestWheat"} },
    ["DethWastes"]    = { CFrame = CFrame.new(5607.47, 3.00, -24437.21),   Folders = {"DethWastes.Isotope323"} },
    ["Alfabetrium"]   = { CFrame = CFrame.new(13125.24, 3.50, -9344.63),   Folders = {"Alfabetrium.GlyphShard"} },
    ["Zelvane"]       = { CFrame = CFrame.new(-20617.79, 3.00, -24359.16), Folders = {"Zelvane.DogTag"} },
    ["Dreemscape"]    = { CFrame = CFrame.new(-24376.31, 3.30, -20604.96), Folders = {"Dreemscape.DreamDust"} },
    ["KobPlanet"]     = { CFrame = CFrame.new(-5624.41, 3.00, -20591.38),  Folders = {"KobPlanet.CobKernel"} },
    ["Gazorpazorb"]   = { CFrame = CFrame.new(-5627.56, 3.00, -24340.23),  Folders = {"Gazorpazorb.Sunstone"} },
    ["DwarfTerrace"]  = { CFrame = CFrame.new(-13122.83, 2.88, -24369.20), Folders = {"DwarfTerrace.TinyTruffle"} },
    ["Kollektiva"]    = { CFrame = CFrame.new(-24409.34, 3.34, -24462.62), Folders = {"Kollektiva.SyncChip"} },
    ["ZygerionSim"]   = { CFrame = CFrame.new(16970.19, 3.40, -24499.30),  Folders = {"ZygerionSim.RenderCube"} },
    ["Synthara"]      = { CFrame = CFrame.new(16875.07, 3.14, -20599.18),  Folders = {"Synthara.NeonShard"} },
    ["Hallowmere"]    = { CFrame = CFrame.new(-20624.46, 3.24, -20597.31), Folders = {"Hallowmere.Ghostwick"} },
    ["ThroneWurld"]   = { CFrame = CFrame.new(-9376.32, 3.00, -20590.34),  Folders = {"ThroneWurld.Porcelain"} },
    ["PizzaWorld"]    = { CFrame = CFrame.new(9381.64, 3.20, -24348.68),   Folders = {"PizzaWorld.Pepperoni"} },
    ["KromulonArena"] = { CFrame = CFrame.new(13127.21, 3.00, -24342.07),  Folders = {"KromulonArena.EncoreNote"} },
    ["ByrdWorld"]     = { CFrame = CFrame.new(-9366.61, 3.40, -24348.53),  Folders = {"ByrdWorld.SkyPlume"} },
    ["FedPrison"]     = { CFrame = CFrame.new(-13123.81, 3.30, -20591.45), Folders = {"FedPrison.FedCredit"} },
    ["SkreamingSun"]  = { CFrame = CFrame.new(-16875.21, 3.00, -24342.96), Folders = {"SkreamingSun.SunTear"} },
    ["Dimension53C"]  = { CFrame = CFrame.new(15224.25, -117.00, -148.07), Folders = {"Dimension53C.MeggaSeed"} },
    ["Pluto"]         = { CFrame = CFrame.new(3.82, 3.00, 22493.71),       Folders = {"Pluto.Plutonium"} },
}

-- ==========================================
-- DANH SÁCH TOÀN BỘ ID NGUYÊN LIỆU BÁN ĐƯỢC
-- ==========================================
local SellableMaterialIDs = {
    "ScrapMetal", "HiveAmber", "SunbloomSeed", "Cronendjuice", "Gleerock",
    "Antivenom", "EchoCrystal", "DogTag", "CobKernel", "SyncChip",
    "GreatFork", "PlasmaEssence", "Pepperoni", "SunTear", "StormGlass",
    "Fork", "Counter", "Quicksilver", "SkyPlume", "InkDrop",
    "Ghostwick", "Sunstone", "MagmaCore", "Porcelain", "TinyTruffle",
    "DreamDust", "AbyssPearl", "BrassCog", "PrismShard", "EncoreNote",
    "FrostCore", "GiantSugar", "Glowcap", "RenderCube", "ShadeEmber",
    "GoobleCharge", "NeonShard", "Bell", "BubblePearl", "Gravitite",
    "AncientMarrow", "Wishflame", "PrizeTicket", "RainbowDew", "OrigamiStar",
    "CloudWisp", "Plutonium", "Hammer", "ChronoSand", "FedCredit",
    "Isotope323", "GlyphShard", "HarvestWheat", "TungstenCube", "MeggaSeed"
}

-- Cấu hình & Trạng thái
local WorldSpawnWait = 0.45     -- Thời gian đợi folder item tải sau khi TP tới tọa độ chuẩn
local IdleTimeoutAfterDone = 0.6 -- Sau khi nhặt hết mà không có thêm item mới trong 0.6s thì chuyển world tiếp theo ngay
local StepDelayPerItem = 0.04
local AutoFarmAllLoop = false
local LoopInterval = 5
local IsRunning = false
local SelectedWorld = "All Worlds"

local SelectedMaterial = "ScrapMetal"
local SellAmount = 1
local AutoSellAllLoop = false
local SavedPawnShopCFrame = nil

-- Hàm lấy Instance từ chuỗi đường dẫn (VD: "Hiverra.HiveAmber")
local function ResolveWorkspacePath(pathStr)
    local current = Workspace
    for part in string.gmatch(pathStr, "[^%.]+") do
        if part ~= "Workspace" and part ~= "workspace" then
            current = current:FindFirstChild(part)
            if not current then return nil end
        end
    end
    return current
end

local function GetInstanceCFrame(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then
        return inst.CFrame
    elseif inst:IsA("Model") then
        return inst:GetPivot()
    end
    local parentPart = inst:FindFirstAncestorWhichIsA("BasePart") or inst:FindFirstChildWhichIsA("BasePart", true)
    return parentPart and parentPart.CFrame or nil
end

local function SafeTeleport(rootPart, targetCFrame)
    if not rootPart or not targetCFrame then return end
    rootPart.AssemblyLinearVelocity = Vector3.zero
    rootPart.AssemblyAngularVelocity = Vector3.zero
    rootPart.CFrame = targetCFrame
end

-- ==========================================
-- COLLECT SIÊU NHANH & CHUẨN TRÊN 47 WORLD ĐÃ LƯU
-- ==========================================
local function CollectSavedWorlds(targetWorldName)
    if IsRunning then return 0, 0, "Đang chạy lượt thu thập trước đó!" end

    local character = LocalPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return 0, 0, "Không tìm thấy nhân vật!" end
    if not fireclickdetector then return 0, 0, "Executor không hỗ trợ fireclickdetector!" end

    local worldList = {}
    if targetWorldName == "All Worlds" then
        for wName, data in pairs(SavedWorldsData) do
            table.insert(worldList, { name = wName, data = data })
        end
        table.sort(worldList, function(a, b) return a.name < b.name end)
    elseif SavedWorldsData[targetWorldName] then
        table.insert(worldList, { name = targetWorldName, data = SavedWorldsData[targetWorldName] })
    else
        return 0, 0, "Không tìm thấy dữ liệu world: " .. tostring(targetWorldName)
    end

    IsRunning = true
    local originalCFrame = rootPart.CFrame
    local wasAnchored = rootPart.Anchored
    local totalClicked = 0
    local visitedWorlds = 0

    local ok, err = pcall(function()
        rootPart.Anchored = true

        for _, entry in ipairs(worldList) do
            if targetWorldName == "All Worlds" and not AutoFarmAllLoop and IsRunning == false then
                break
            end

            local wData = entry.data
            local landingCF = wData.CFrame

            -- 1. Ép tải stream vùng tọa độ chuẩn của world
            pcall(function()
                LocalPlayer:RequestStreamAroundAsync(landingCF.Position, 2)
            end)

            -- 2. TP thẳng tới tọa độ đã lưu
            SafeTeleport(rootPart, landingCF)
            task.wait(WorldSpawnWait)

            -- 3. Quét đúng các folder chứa item của world này cho tới khi sạch bóng
            local clickedSet = {}
            local lastCollectTime = os.clock()

            while (os.clock() - lastCollectTime) < IdleTimeoutAfterDone do
                local foundNew = false

                for _, folderPath in ipairs(wData.Folders) do
                    local folderObj = ResolveWorkspacePath(folderPath)
                    if folderObj then
                        for _, desc in ipairs(folderObj:GetDescendants()) do
                            if desc:IsA("ClickDetector") and desc.Parent and not clickedSet[desc] then
                                clickedSet[desc] = true
                                foundNew = true
                                lastCollectTime = os.clock()

                                local itemCF = GetInstanceCFrame(desc.Parent)
                                if itemCF and (rootPart.Position - itemCF.Position).Magnitude > 22 then
                                    SafeTeleport(rootPart, itemCF * CFrame.new(0, 3, 0))
                                    task.wait(StepDelayPerItem)
                                end

                                fireclickdetector(desc)
                                totalClicked = totalClicked + 1
                            end
                        end
                    end
                end

                task.wait(foundNew and 0.04 or 0.1)
            end

            visitedWorlds = visitedWorlds + 1
        end
    end)

    if rootPart and rootPart.Parent then
        SafeTeleport(rootPart, originalCFrame)
        rootPart.Anchored = wasAnchored
    end

    IsRunning = false
    if not ok then return 0, 0, tostring(err) end
    return totalClicked, visitedWorlds, nil
end

-- ==========================================
-- SELL ALL CHUẨN XÁC 100% TỪ ATTRIBUTES + DANH SÁCH ID
-- ==========================================
local function FindPawnShopCFrame()
    if SavedPawnShopCFrame then return SavedPawnShopCFrame end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if string.find(string.lower(obj.Name), "pawn") then
            local cf = GetInstanceCFrame(obj)
            if cf then return cf * CFrame.new(0, 3, 0) end
        end
    end
    return nil
end

-- Đọc số lượng chính xác từ Attributes của LocalPlayer (nơi game lưu toàn bộ số lượng vật phẩm của bạn)
local function GetExactInventoryToSell()
    local toSell = {} -- { [ID] = amount }
    local attrs = LocalPlayer:GetAttributes()

    -- 1. Lấy chính xác số lượng của tất cả vật phẩm nằm trong danh sách SellableMaterialIDs
    for _, itemID in ipairs(SellableMaterialIDs) do
        local val = attrs[itemID]
        if type(val) == "number" and val > 0 then
            toSell[itemID] = math.floor(val)
        end
    end

    -- 2. Quét thêm trong bộ nhớ Lua (getgc) phòng trường hợp có vật phẩm mới chưa nằm trong danh sách trên
    if getgc then
        pcall(function()
            for _, obj in ipairs(getgc(true)) do
                if type(obj) == "table" and type(obj.ScrapMetal) == "number" then
                    for k, v in pairs(obj) do
                        if type(k) == "string" and type(v) == "number" and v > 0 and v < 100000 then
                            if k ~= "Kills" and k ~= "IQ" and k ~= "DailyStreak" and k ~= "DailyLast" and k ~= "Money" and k ~= "Cash" and k ~= "Gems" then
                                if not toSell[k] or v > toSell[k] then
                                    toSell[k] = math.floor(v)
                                end
                            end
                        end
                    end
                end
            end
        end)
    end

    return toSell
end

local function SellAllAtPawnShop()
    if IsRunning then return false, "Đang chạy tác vụ khác, vui lòng đợi!" end

    local rootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return false, "Không tìm thấy nhân vật!" end

    local pawnCF = FindPawnShopCFrame()
    if not pawnCF then return false, "Hãy đứng tại quầy Pawn Shop và bấm 'Lưu Vị Trí' trước!" end

    local toSell = GetExactInventoryToSell()
    local totalTypes = 0
    for _ in pairs(toSell) do totalTypes = totalTypes + 1 end

    if totalTypes == 0 then
        return true, "Kho đồ của bạn hiện đang trống, không có nguyên liệu nào để bán!"
    end

    IsRunning = true
    local origCF = rootPart.CFrame
    local wasAnchored = rootPart.Anchored
    local soldTypes = 0
    local totalUnitsSold = 0

    pcall(function()
        rootPart.Anchored = true
        pcall(function()
            LocalPlayer:RequestStreamAroundAsync(pawnCF.Position, 2)
        end)

        SafeTeleport(rootPart, pawnCF)
        task.wait(0.35)

        for itemID, amount in pairs(toSell) do
            -- Nếu số lượng vượt quá 255 (giới hạn 1 byte uint8 của gói tin Cheeto), chia thành các lần bán <= 250
            local remaining = amount
            local soldThisItem = false

            while remaining > 0 do
                local batch = math.min(remaining, 250)
                local ok, res = pcall(function()
                    return EconomyClient.SellMaterial.Invoke(itemID, batch)
                end)

                if ok and res then
                    soldThisItem = true
                    totalUnitsSold = totalUnitsSold + batch
                    remaining = remaining - batch
                    task.wait(0.04)
                else
                    break
                end
            end

            if soldThisItem then
                soldTypes = soldTypes + 1
            end
        end

        task.wait(0.15)
    end)

    if rootPart and rootPart.Parent then
        SafeTeleport(rootPart, origCF)
        rootPart.Anchored = wasAnchored
    end

    IsRunning = false
    return true, string.format("Đã bán sạch %d loại (%d vật phẩm) tại Pawn Shop!", soldTypes, totalUnitsSold)
end

-- ==========================================
-- KHỞI TẠO GIAO DIỆN RAYFIELD
-- ==========================================
local Window = Rayfield:CreateWindow({
    Name = "Portal Mayhem - 47 Worlds Hub",
    Icon = 0,
    LoadingTitle = "Portal Mayhem Auto Hub",
    LoadingSubtitle = "47 Worlds Mapped + Exact Auto Sell",
    Theme = "Default",
    ConfigurationSaving = { Enabled = false }
})

-- ==========================================
-- TAB 1: AUTO COLLECT (47 WORLDS)
-- ==========================================
local FarmTab = Window:CreateTab("Auto Collect", 4483362458)
FarmTab:CreateSection("Thu Thập 47 World Đã Lập Bản Đồ")

local worldOptions = {"All Worlds"}
for wName, _ in pairs(SavedWorldsData) do
    table.insert(worldOptions, wName)
end
table.sort(worldOptions, function(a, b)
    if a == "All Worlds" then return true end
    if b == "All Worlds" then return false end
    return a < b
end)

FarmTab:CreateDropdown({
    Name = "Chọn World",
    Options = worldOptions,
    CurrentOption = {"All Worlds"},
    MultipleOptions = false,
    Flag = "WorldDropdown",
    Callback = function(Options) SelectedWorld = Options[1] end,
})

FarmTab:CreateButton({
    Name = "Thu Thập Ngay (All 47 Worlds / World Đã Chọn)",
    Callback = function()
        task.spawn(function()
            local count, worlds, err = CollectSavedWorlds(SelectedWorld)
            Rayfield:Notify({
                Title = err and "Lỗi" or "Hoàn Tất",
                Content = err or ("Đã nhặt " .. count .. " vật phẩm qua " .. worlds .. " world và quay về!"),
                Duration = 4,
                Image = 4483362458
            })
        end)
    end,
})

FarmTab:CreateToggle({
    Name = "Auto Loop Thu Thập Liên Tục",
    CurrentValue = false,
    Flag = "AutoLoopAllToggle",
    Callback = function(Value)
        AutoFarmAllLoop = Value
        task.spawn(function()
            while AutoFarmAllLoop do
                CollectSavedWorlds(SelectedWorld)
                task.wait(LoopInterval)
            end
        end)
    end,
})

FarmTab:CreateSection("Tinh Chỉnh Tốc Độ Farm")

FarmTab:CreateSlider({
    Name = "Thời Gian Chờ Spawn Khi Tới World (Giây)",
    Range = {0.2, 2.0},
    Increment = 0.05,
    Suffix = "s",
    CurrentValue = 0.45,
    Flag = "SpawnWaitSlider",
    Callback = function(Value) WorldSpawnWait = Value end,
})

FarmTab:CreateSlider({
    Name = "Thời Gian Đợi Thêm Sau Khi Sạch Đồ (Giây)",
    Range = {0.2, 3.0},
    Increment = 0.1,
    Suffix = "s",
    CurrentValue = 0.6,
    Flag = "IdleDoneSlider",
    Callback = function(Value) IdleTimeoutAfterDone = Value end,
})

FarmTab:CreateSlider({
    Name = "Nghỉ Giữa Các Vòng Loop (Giây)",
    Range = {1, 60},
    Increment = 1,
    Suffix = "s",
    CurrentValue = 5,
    Flag = "LoopDelaySlider",
    Callback = function(Value) LoopInterval = Value end,
})

-- ==========================================
-- TAB 2: PAWN SHOP (AUTO SELL CHUẨN XÁC)
-- ==========================================
local EcoTab = Window:CreateTab("Pawn Shop", 4483362458)
EcoTab:CreateSection("Cài Đặt Quầy Pawn Shop")

EcoTab:CreateButton({
    Name = "Lưu Vị Trí Quầy Pawn Shop Hiện Tại",
    Callback = function()
        local rootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            SavedPawnShopCFrame = rootPart.CFrame
            Rayfield:Notify({
                Title = "Đã Lưu",
                Content = "Đã ghi nhớ tọa độ quầy Pawn Shop!",
                Duration = 3,
                Image = 4483362458
            })
        end
    end,
})

EcoTab:CreateSection("Bán Tất Cả Nguyên Liệu")

EcoTab:CreateButton({
    Name = "Sell All Items (Bán Sạch 100% Kho Đồ)",
    Callback = function()
        task.spawn(function()
            local ok, msg = SellAllAtPawnShop()
            Rayfield:Notify({
                Title = ok and "Hoàn Tất" or "Lỗi",
                Content = msg,
                Duration = 4,
                Image = 4483362458
            })
        end)
    end,
})

EcoTab:CreateToggle({
    Name = "Auto Loop Sell All (Mỗi 15s)",
    CurrentValue = false,
    Flag = "AutoSellAllToggle",
    Callback = function(Value)
        AutoSellAllLoop = Value
        task.spawn(function()
            while AutoSellAllLoop do
                SellAllAtPawnShop()
                task.wait(15)
            end
        end)
    end,
})

EcoTab:CreateSection("Bán Lẻ Từng Món")

EcoTab:CreateInput({
    Name = "Tên Vật Phẩm (ID)",
    CurrentValue = "ScrapMetal",
    PlaceholderText = "Ví dụ: ScrapMetal, Gleerock...",
    RemoveTextAfterFocusLost = false,
    Flag = "MatInput",
    Callback = function(Text) SelectedMaterial = Text end,
})

EcoTab:CreateSlider({
    Name = "Số Lượng Bán",
    Range = {1, 250},
    Increment = 1,
    Suffix = " cái",
    CurrentValue = 1,
    Flag = "SellAmtSlider",
    Callback = function(Value) SellAmount = Value end,
})

EcoTab:CreateButton({
    Name = "Bán Món Đã Chọn (1 Lần)",
    Callback = function()
        task.spawn(function()
            local rootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local pawnCF = FindPawnShopCFrame()
            if not rootPart or not pawnCF then return end

            local origCF = rootPart.CFrame
            local wasAnchored = rootPart.Anchored
            rootPart.Anchored = true
            SafeTeleport(rootPart, pawnCF)
            task.wait(0.35)

            local ok, res1, res2 = pcall(function()
                return EconomyClient.SellMaterial.Invoke(SelectedMaterial, SellAmount)
            end)

            SafeTeleport(rootPart, origCF)
            rootPart.Anchored = wasAnchored

            Rayfield:Notify({
                Title = (ok and res1) and "Thành Công" or "Thất Bại",
                Content = (ok and res1) and ("Đã bán " .. SellAmount .. "x " .. SelectedMaterial) or tostring(res2 or "Không đủ đồ!"),
                Duration = 3,
                Image = 4483362458
            })
        end)
    end,
})

-- ==========================================
-- TAB 3: DEBUG & CONSOLE
-- ==========================================
local DebugTab = Window:CreateTab("Debug Console", 4483362458)
DebugTab:CreateSection("Kiểm Tra Kho Đồ & Sao Chép Console")

DebugTab:CreateButton({
    Name = "Xem & Copy Số Lượng Đồ Đang Có Trong Kho",
    Callback = function()
        local inv = GetExactInventoryToSell()
        local lines = {"=== KHO ĐỒ HIỆN TẠI CỦA BẠN ==="}
        local count = 0
        for id, amt in pairs(inv) do
            table.insert(lines, string.format("%s: %d", id, amt))
            count = count + 1
        end
        local out = table.concat(lines, "\n")
        print(out)
        if setclipboard then setclipboard(out) end
        Rayfield:Notify({
            Title = "Đã Kiểm Tra Kho Đồ",
            Content = "Đang có " .. count .. " loại nguyên liệu (đã copy vào Clipboard & F9).",
            Duration = 4,
            Image = 4483362458
        })
    end,
})

DebugTab:CreateButton({
    Name = "Copy Toàn Bộ Console (F9)",
    Callback = function()
        local history = LogService:GetLogHistory()
        local lines = {"=== ROBLOX CONSOLE LOG ==="}
        for _, entry in ipairs(history) do
            table.insert(lines, string.format("[%s] %s", tostring(entry.messageType), entry.message or ""))
        end
        local result = table.concat(lines, "\n")
        if setclipboard then
            setclipboard(result)
            Rayfield:Notify({
                Title = "Đã Copy Console",
                Content = "Đã sao chép " .. (#lines - 1) .. " dòng log!",
                Duration = 3,
                Image = 4483362458
            })
        end
    end,
})

DebugTab:CreateButton({
    Name = "Đóng / Xóa Menu",
    Callback = function()
        AutoFarmAllLoop = false
        AutoSellAllLoop = false
        Rayfield:Destroy()
    end,
})