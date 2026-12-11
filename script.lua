-- Load Rayfield UI Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- Nạp module EconomyClient
local NetworkFolder = ReplicatedStorage:WaitForChild("Network")
local EconomyClient = require(NetworkFolder:WaitForChild("EconomyClient"))

-- Cấu hình & Trạng thái Farm
local WaitPerWorld = 0.75      -- Thời gian đợi world tải & spawn item (tăng lên 0.75s cho ổn định)
local StepDelayPerItem = 0.06  -- Độ trễ nhỏ khi lướt qua từng item để server nhận khoảng cách click
local AutoFarmAllLoop = false
local LoopInterval = 5
local IsRunning = false
local SelectedWorld = "All Worlds"

-- Cấu hình & Trạng thái Pawn Shop
local SelectedMaterial = "ScrapMetal"
local SellAmount = 1
local AutoSellLoop = false
local AutoSellAllLoop = false
local SavedPawnShopCFrame = nil

-- Danh sách các thư mục hệ thống / không phải hành tinh
local NonWorldFolders = {
    Camera = true, Terrain = true, Portals = true, ShipPortals = true,
    Cruisers = true, Decoys = true, DestructionDebris = true,
    DimensionFolk = true, DimensionItems = true, FrozenCubes = true,
    Homes = true, Meeksies = true, NewItems = true, PlasmaBombs = true,
    PortalSevered = true, PrimeDimensions = true, PrimeShells = true,
    TimeStops = true, WoundCuts = true, TutorialMarker = true,
    BlenderBits = true, BounceShrooms = true, CryovaleSnow = true,
    GravalisDust = true, MagmoraAir = true, MagmoraEmbers = true,
    VoltarisRain = true
}

local function IsPlayerCharacter(instance)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and instance:IsDescendantOf(plr.Character) then
            return true
        end
    end
    return false
end

local function GetAllWorldFolders()
    local worlds = {}
    for _, child in ipairs(Workspace:GetChildren()) do
        if (child:IsA("Folder") or child:IsA("Model"))
            and not NonWorldFolders[child.Name]
            and not string.find(child.Name, "Fx")
            and not Players:FindFirstChild(child.Name) then
            table.insert(worlds, child)
        end
    end
    table.sort(worlds, function(a, b) return a.Name < b.Name end)
    return worlds
end

-- Lấy CFrame của một Instance bất kỳ (BasePart hoặc Model)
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

-- Tìm tọa độ đáp xuống của một World (ưu tiên vùng chứa tài nguyên nếu có, sau đó tới Spawn/Part)
local function GetWorldLandingCFrame(worldObj)
    -- Ưu tiên tìm các folder con hay chứa tài nguyên (Shards, Rocks, Essence, Ore, Crystal...)
    for _, child in ipairs(worldObj:GetChildren()) do
        local lower = string.lower(child.Name)
        if string.find(lower, "shard") or string.find(lower, "rock") or string.find(lower, "essence") or string.find(lower, "ore") then
            local cf = GetInstanceCFrame(child)
            if cf then return cf * CFrame.new(0, 5, 0) end
        end
    end

    local spawnPoint = worldObj:FindFirstChild("Spawn", true)
        or worldObj:FindFirstChild("SpawnLocation", true)
        or worldObj:FindFirstChild("Portal", true)
        or worldObj:FindFirstChild("Center", true)

    if spawnPoint then
        local cf = GetInstanceCFrame(spawnPoint)
        if cf then return cf * CFrame.new(0, 5, 0) end
    end

    local anyPart = worldObj:FindFirstChildWhichIsA("BasePart", true)
    if anyPart then
        return anyPart.CFrame * CFrame.new(0, 6, 0)
    end

    if worldObj:IsA("Model") then
        return worldObj:GetPivot() * CFrame.new(0, 6, 0)
    end

    return nil
end

-- Hàm TP ổn định: Giữ nhân vật cố định vị trí bằng Anchored tạm thời trong lúc load & nhặt
local function SafeTeleport(rootPart, targetCFrame)
    if not rootPart or not targetCFrame then return end
    rootPart.AssemblyLinearVelocity = Vector3.zero
    rootPart.AssemblyAngularVelocity = Vector3.zero
    rootPart.CFrame = targetCFrame
end

-- Hàm thu thập ổn định: TP -> Ép Stream -> Đợi Spawn -> Lướt sát từng Item & Click -> Về
local function CollectWorlds(targetWorldName)
    if IsRunning then return 0, 0, "Đang chạy lượt thu thập trước đó!" end

    local character = LocalPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return 0, 0, "Không tìm thấy nhân vật!" end
    if not fireclickdetector then return 0, 0, "Executor không hỗ trợ fireclickdetector!" end

    local allWorlds = GetAllWorldFolders()
    if #allWorlds == 0 then
        return 0, 0, "Không tìm thấy world nào trong Workspace!"
    end

    IsRunning = true
    local originalCFrame = rootPart.CFrame
    local wasAnchored = rootPart.Anchored
    local totalClicked = 0
    local visitedWorlds = 0

    local ok, err = pcall(function()
        -- Neo nhân vật tạm thời để không bị rơi xuyên map khi đang tải world mới
        rootPart.Anchored = true

        for _, worldObj in ipairs(allWorlds) do
            if targetWorldName == "All Worlds" or targetWorldName == worldObj.Name then
                local landingCF = GetWorldLandingCFrame(worldObj)

                if landingCF then
                    -- 1. Ép client tải stream vùng world trước khi TP
                    pcall(function()
                        LocalPlayer:RequestStreamAroundAsync(landingCF.Position, 2)
                    end)

                    -- 2. Đưa nhân vật tới world và đợi item spawn
                    SafeTeleport(rootPart, landingCF)
                    task.wait(WaitPerWorld)

                    -- 3. Thu thập danh sách tất cả ClickDetector vừa hiện ra trong world này
                    local clickDetectors = {}
                    for _, desc in ipairs(worldObj:GetDescendants()) do
                        if desc:IsA("ClickDetector") and desc.Parent and not IsPlayerCharacter(desc) then
                            table.insert(clickDetectors, desc)
                        end
                    end

                    -- 4. Lướt sát tới từng item có ClickDetector để vượt mọi giới hạn khoảng cách (MaxActivationDistance)
                    for _, cd in ipairs(clickDetectors) do
                        if cd and cd.Parent then
                            local itemCF = GetInstanceCFrame(cd.Parent)
                            if itemCF then
                                -- Chỉ dịch chuyển nếu đang cách item hơn 20 studs để tối ưu tốc độ
                                if (rootPart.Position - itemCF.Position).Magnitude > 20 then
                                    SafeTeleport(rootPart, itemCF * CFrame.new(0, 3, 0))
                                    task.wait(StepDelayPerItem)
                                end
                            end
                            fireclickdetector(cd)
                            totalClicked = totalClicked + 1
                        end
                    end

                    visitedWorlds = visitedWorlds + 1
                    task.wait(0.08)
                end
            end
        end
    end)

    -- Trả nhân vật về đúng vị trí cũ và mở khóa Anchored
    if rootPart and rootPart.Parent then
        SafeTeleport(rootPart, originalCFrame)
        rootPart.Anchored = wasAnchored
    end

    IsRunning = false
    if not ok then return 0, 0, tostring(err) end
    return totalClicked, visitedWorlds, nil
end

-- ==========================================
-- HỆ THỐNG QUÉT & SELL ALL ITEMS TUẦN TỰ (KHÔNG SÓT MÓN)
-- ==========================================
local function GetAllOwnedMaterials()
    local materials = {}

    -- 1. Quét Attributes của LocalPlayer
    for attrName, attrVal in pairs(LocalPlayer:GetAttributes()) do
        if type(attrVal) == "number" and attrVal > 0 then
            if attrName ~= "Money" and attrName ~= "Cash" and attrName ~= "Gems" and attrName ~= "Level" and attrName ~= "XP" then
                materials[attrName] = math.floor(attrVal)
            end
        end
    end

    -- 2. Quét các thư mục dữ liệu trong LocalPlayer
    for _, folderName in ipairs({"Materials", "Inventory", "Items", "Resources", "Data", "Stats"}) do
        local folder = LocalPlayer:FindFirstChild(folderName)
        if folder then
            for _, valObj in ipairs(folder:GetDescendants()) do
                if (valObj:IsA("IntValue") or valObj:IsA("NumberValue")) and valObj.Value > 0 then
                    materials[valObj.Name] = math.floor(valObj.Value)
                end
            end
        end
    end

    -- 3. Quét tên gốc tài nguyên từ các world & danh sách mặc định
    local knownNames = {
        ScrapMetal = true,
        Gleerock = true,
        GlyphShard = true,
        PrismShard = true,
        PlasmaEssence = true
    }

    for _, worldObj in ipairs(GetAllWorldFolders()) do
        for _, desc in ipairs(worldObj:GetDescendants()) do
            if desc:IsA("ClickDetector") and desc.Parent then
                local baseName = string.gsub(desc.Parent.Name, "%d+$", "")
                if baseName ~= "" then
                    knownNames[baseName] = true
                end
            end
        end
    end

    -- 4. Đọc số lượng chính xác từ PlayerGui (nếu UI kho đồ / PawnShop đang lưu)
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if playerGui then
        for _, guiObj in ipairs(playerGui:GetDescendants()) do
            if guiObj:IsA("Frame") or guiObj:IsA("ImageButton") or guiObj:IsA("TextButton") then
                if knownNames[guiObj.Name] and not materials[guiObj.Name] then
                    for _, lbl in ipairs(guiObj:GetDescendants()) do
                        if lbl:IsA("TextLabel") then
                            local num = tonumber(string.match(lbl.Text, "x?(%d+)"))
                            if num and num > 0 then
                                materials[guiObj.Name] = num
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    for itemName, _ in pairs(knownNames) do
        if not materials[itemName] then
            materials[itemName] = 9999
        end
    end

    return materials
end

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

-- Hàm Sell All tuần tự: Chờ bán xong từng món rồi mới quay về (tránh sót đồ)
local function SellAllAtPawnShop()
    if IsRunning then return false, "Đang chạy tác vụ khác, vui lòng đợi!" end

    local rootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return false, "Không tìm thấy nhân vật!" end

    local pawnCF = FindPawnShopCFrame()
    if not pawnCF then return false, "Hãy đứng tại quầy Pawn Shop và bấm 'Lưu Vị Trí' trước!" end

    local materials = GetAllOwnedMaterials()
    IsRunning = true
    local origCF = rootPart.CFrame
    local wasAnchored = rootPart.Anchored
    local soldTypes = 0

    pcall(function()
        rootPart.Anchored = true
        pcall(function()
            LocalPlayer:RequestStreamAroundAsync(pawnCF.Position, 2)
        end)

        -- 1. TP tới quầy Pawn Shop và đợi server xác nhận vị trí
        SafeTeleport(rootPart, pawnCF)
        task.wait(0.45)

        -- 2. Gọi tuần tự từng lệnh Invoke (chờ phản hồi xong mới sang món tiếp theo, không dùng task.spawn để tránh sót & vượt RateLimit)
        for itemName, amount in pairs(materials) do
            -- Nếu nhân vật vô tình bị đẩy ra xa quầy thì kéo lại ngay
            if (rootPart.Position - pawnCF.Position).Magnitude > 10 then
                SafeTeleport(rootPart, pawnCF)
                task.wait(0.15)
            end

            local ok, res1 = pcall(function()
                return EconomyClient.SellMaterial.Invoke(itemName, amount)
            end)

            if ok and res1 then
                soldTypes = soldTypes + 1
            end

            task.wait(0.08) -- Nhịp nghỉ an toàn giữa các lần bán
        end

        task.wait(0.2)
    end)

    -- 3. Chỉ quay về vị trí cũ SAU KHI đã bán xong toàn bộ danh sách
    if rootPart and rootPart.Parent then
        SafeTeleport(rootPart, origCF)
        rootPart.Anchored = wasAnchored
    end

    IsRunning = false
    return true, "Đã bán xong " .. soldTypes .. " loại vật phẩm tại Pawn Shop!"
end

-- ==========================================
-- KHỞI TẠO GIAO DIỆN RAYFIELD
-- ==========================================
local Window = Rayfield:CreateWindow({
    Name = "Multi-World Auto Collector",
    Icon = 0,
    LoadingTitle = "Universal World Collector",
    LoadingSubtitle = "Stable TP & Sequential Sell All",
    Theme = "Default",
    ConfigurationSaving = { Enabled = false }
})

-- TAB 1: THU THẬP TẤT CẢ WORLD
local FarmTab = Window:CreateTab("Auto Collect", 4483362458)
FarmTab:CreateSection("Chọn World & Thu Thập")

local worldOptions = {"All Worlds"}
for _, w in ipairs(GetAllWorldFolders()) do
    table.insert(worldOptions, w.Name)
end

FarmTab:CreateDropdown({
    Name = "Chọn World",
    Options = worldOptions,
    CurrentOption = {"All Worlds"},
    MultipleOptions = false,
    Flag = "WorldDropdown",
    Callback = function(Options) SelectedWorld = Options[1] end,
})

FarmTab:CreateButton({
    Name = "Thu Thập Ngay (TP Ổn Định -> Nhặt Hết -> Về)",
    Callback = function()
        task.spawn(function()
            local count, worlds, err = CollectWorlds(SelectedWorld)
            Rayfield:Notify({
                Title = err and "Lỗi" or "Hoàn Tất",
                Content = err or ("Đã nhặt " .. count .. " vật phẩm tại " .. worlds .. " world và quay về!"),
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
                CollectWorlds(SelectedWorld)
                task.wait(LoopInterval)
            end
        end)
    end,
})

FarmTab:CreateSection("Tinh Chỉnh Độ Ổn Định")

FarmTab:CreateSlider({
    Name = "Thời Gian Chờ Load Mỗi World (Giây)",
    Range = {0.3, 3.0},
    Increment = 0.05,
    Suffix = "s",
    CurrentValue = 0.75,
    Flag = "WaitWorldSlider",
    Callback = function(Value) WaitPerWorld = Value end,
})

FarmTab:CreateSlider({
    Name = "Độ Trễ Lướt Qua Từng Item (Giây)",
    Range = {0.02, 0.3},
    Increment = 0.01,
    Suffix = "s",
    CurrentValue = 0.06,
    Flag = "ItemStepSlider",
    Callback = function(Value) StepDelayPerItem = Value end,
})

FarmTab:CreateSlider({
    Name = "Nghỉ Giữa Các Vòng Loop (Giây)",
    Range = {1, 30},
    Increment = 1,
    Suffix = "s",
    CurrentValue = 5,
    Flag = "LoopDelaySlider",
    Callback = function(Value) LoopInterval = Value end,
})

-- TAB 2: PAWN SHOP AUTO SELL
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

EcoTab:CreateSection("Bán Tất Cả (Sell All Items)")

EcoTab:CreateButton({
    Name = "Sell All Items (Bán Tuần Tự Không Sót)",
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
    Name = "Auto Loop Sell All Items",
    CurrentValue = false,
    Flag = "AutoSellAllToggle",
    Callback = function(Value)
        AutoSellAllLoop = Value
        task.spawn(function()
            while AutoSellAllLoop do
                SellAllAtPawnShop()
                task.wait(10)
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
    Range = {1, 200},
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
            task.wait(0.4)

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

EcoTab:CreateButton({
    Name = "Đóng / Xóa Menu",
    Callback = function()
        AutoFarmAllLoop = false
        AutoSellLoop = false
        AutoSellAllLoop = false
        Rayfield:Destroy()
    end,
})