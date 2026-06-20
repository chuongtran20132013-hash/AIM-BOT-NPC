local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Luxury Hub | Aimbot FOV Center",
   LoadingTitle = "Luxury Hub",
   LoadingSubtitle = "By @Chuong_Luxury",
   ConfigurationSaving = { Enabled = false }
})

local Tab = Window:CreateTab("Aimbot", 4483362456)

local isAimbot = false
local targetNameFilter = ""
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

-- ==========================================
-- VẼ VÒNG TRÒN FOV TRÊN MÀN HÌNH
-- ==========================================
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Color = Color3.fromRGB(255, 0, 0) -- Màu đỏ
FOVCircle.Thickness = 1.5
FOVCircle.Transparency = 1
FOVCircle.NumSides = 64
FOVCircle.Radius = 150 
FOVCircle.Filled = false

-- ==========================================
-- HÀM TÌM ĐỊCH TRONG VÒNG TRÒN FOV (TÂM MÀN HÌNH)
-- ==========================================
local function GetEnemyInFOV()
    local nearestHead = nil
    local shortestDistance = FOVCircle.Radius 
    
    -- LẤY TỌA ĐỘ CHÍNH GIỮA MÀN HÌNH (TÂM SÚNG)
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("Head") and obj.Humanoid.Health > 0 then
            
            local isPlayer = false
            for _, player in pairs(Players:GetPlayers()) do
                if player.Character == obj then isPlayer = true break end
            end

            if not isPlayer then
                local npcNameUpper = string.upper(obj.Name)

                -- Bỏ qua quân mình
                if not string.find(npcNameUpper, "CHUONG_LUXURY") then
                    
                    local isTarget = true
                    
                    if targetNameFilter ~= "" and not string.find(npcNameUpper, targetNameFilter) then
                        isTarget = false
                    end
                    
                    if isTarget then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(obj.Head.Position)
                        
                        if onScreen then
                            -- Tính khoảng cách từ TÂM MÀN HÌNH đến đầu NPC
                            local distanceToCenter = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                            
                            if distanceToCenter < shortestDistance then
                                shortestDistance = distanceToCenter
                                nearestHead = obj.Head
                            end
                        end
                    end
                end
            end
            
        end
    end
    
    return nearestHead
end

-- ==========================================
-- GIAO DIỆN MENU
-- ==========================================
Tab:CreateToggle({
   Name = "Bật Auto Aim Đầu Địch",
   CurrentValue = false,
   Callback = function(Value)
      isAimbot = Value
   end
})

Tab:CreateToggle({
   Name = "Hiển Thị Vòng Tròn FOV",
   CurrentValue = false,
   Callback = function(Value)
      FOVCircle.Visible = Value
   end
})

Tab:CreateSlider({
   Name = "Kích Thước Vòng Tròn (FOV)",
   Range = {50, 500},
   Increment = 10,
   Suffix = "px",
   CurrentValue = 150,
   Flag = "FOVSlider",
   Callback = function(Value)
      FOVCircle.Radius = Value
   end,
})

Tab:CreateInput({
   Name = "Lọc Tên Địch",
   PlaceholderText = "VD: Sniper, Zombie...",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
      targetNameFilter = string.upper(Text) 
   end,
})

-- ==========================================
-- VÒNG LẶP CẬP NHẬT FOV & KHÓA CAMERA
-- ==========================================
RunService.RenderStepped:Connect(function()
    -- Cố định vòng tròn FOV ở chính giữa màn hình (Tâm súng)
    if FOVCircle.Visible then
        FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    end

    if isAimbot then
        local targetHead = GetEnemyInFOV()
        if targetHead then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetHead.Position)
        end
    end
end)

Rayfield:LoadConfiguration()
