repeat task.wait() until game:IsLoaded()

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local gameInfo = ReplicatedStorage:WaitForChild("GameInfo")
local timeValue = gameInfo:WaitForChild("TimeOfDay")

-- Guardar originales si no se han guardado
if not getgenv().ORIGINAL_LIGHTING then
    getgenv().ORIGINAL_LIGHTING = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        ExposureCompensation = Lighting.ExposureCompensation,
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
        GlobalShadows = Lighting.GlobalShadows,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient
    }
end

-- Toggle con getgenv()
getgenv().FULLBRIGHT_ACTIVE = not getgenv().FULLBRIGHT_ACTIVE

if not getgenv().FULLBRIGHT_ACTIVE then
    -- 🔴 Desactivar FullBright → restaurar según Day/Night
    print("FULLBRIGHT: OFF")

    if timeValue.Value == "Day" then
        Lighting.Brightness = 2.5
        Lighting.ClockTime = 13
        Lighting.ExposureCompensation = 0
        Lighting.FogEnd = 300
        Lighting.FogStart = 150
        Lighting.GlobalShadows = true
    else
        Lighting.Brightness = 0.34999990463256836
        Lighting.ClockTime = 0
        Lighting.ExposureCompensation = 0
        Lighting.FogEnd = 125
        Lighting.FogStart = 35
        Lighting.GlobalShadows = true
    end

    Lighting.Ambient = getgenv().ORIGINAL_LIGHTING.Ambient
    Lighting.OutdoorAmbient = getgenv().ORIGINAL_LIGHTING.OutdoorAmbient

    return
end

-- 🟢 Activar FullBright
print("FULLBRIGHT: ON")

local function applyFullBright()
    if not getgenv().FULLBRIGHT_ACTIVE then return end

    Lighting.Brightness = 3.5
    Lighting.ClockTime = 13
    Lighting.ExposureCompensation = 0
    Lighting.FogEnd = 300
    Lighting.FogStart = 150
    Lighting.GlobalShadows = false

    Lighting.Ambient = Color3.fromRGB(255, 255, 255)
    Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)

    -- Eliminar efectos oscuros
    for _, v in pairs(Lighting:GetChildren()) do
        if v:IsA("ColorCorrectionEffect") 
        or v:IsA("BloomEffect") 
        or v:IsA("BlurEffect") 
        or v:IsA("SunRaysEffect") 
        or v:IsA("DepthOfFieldEffect") then
            v:Destroy()
        end
    end
end

-- Aplicar FullBright cada segundo para que no vuelva la oscuridad
task.spawn(function()
    while getgenv().FULLBRIGHT_ACTIVE do
        task.wait(0.001)
        applyFullBright()
    end
end)
