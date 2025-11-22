local ESX = exports['es_extended']:getSharedObject()

local isMenuOpen   = false
local isShopMode   = false  -- false = free / true = shop
local currentSkin  = nil
local lastSkin     = nil
local skinCam      = nil
local currentCat   = 'body'
local inputThread  = nil

-- ===== Utils: กล้อง =====

local function DestroySkinCam()
    if skinCam and DoesCamExist(skinCam) then
        RenderScriptCams(false, true, 500, true, true)
        DestroyCam(skinCam, false)
        skinCam = nil
    end
end

local function UpdateSkinCam(category)
    if not isMenuOpen then return end

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)

    local preset = Config.CameraPresets[category] or Config.CameraPresets.body
    local zoom   = preset.zoomOffset or 1.0
    local offset = preset.camOffset or 0.2

    local camPos = coords + (forward * zoom) + vector3(0.0, 0.0, offset)

    if not skinCam or not DoesCamExist(skinCam) then
        skinCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    end

    SetCamCoord(skinCam, camPos.x, camPos.y, camPos.z)
    PointCamAtCoord(skinCam, coords.x, coords.y, coords.z + offset)
    SetCamActive(skinCam, true)
    RenderScriptCams(true, true, 500, true, true)
end

-- ===== Utils: Skin =====

local function LoadCurrentSkin()
    TriggerEvent('skinchanger:getSkin', function(skin)
        currentSkin = skin
        lastSkin = {}
        for k,v in pairs(skin) do
            lastSkin[k] = v
        end
    end)
end

local function ApplySkin()
    if not currentSkin then return end
    if currentSkin.face_md_weight and currentSkin.face_md_weight > 1.0 then
        currentSkin.face_md_weight = (currentSkin.face_md_weight / 100.0) + 0.0
    end
    if currentSkin.skin_md_weight and currentSkin.skin_md_weight > 1.0 then
        currentSkin.skin_md_weight = (currentSkin.skin_md_weight / 100.0) + 0.0
    end
    TriggerEvent('skinchanger:loadSkin', currentSkin)
end

local function ResetSkin()
    if not lastSkin then return end
    currentSkin = {}
    for k,v in pairs(lastSkin) do
        currentSkin[k] = v
    end
    TriggerEvent('skinchanger:loadSkin', currentSkin)
end

-- ===== Add-on limits =====
-- Hotfix: ถ้าได้แค่ default (<=1) จะไม่ส่ง limit ออกไป

local function GetComponentLimits(ped)
    local map = {
        tshirt_1 = 8,
        torso_1  = 11,
        arms     = 3,
        pants_1  = 4,
        shoes_1  = 6,
        hair_1   = 2
    }

    local limits = {}

    for key, compId in pairs(map) do
        local drawCount = GetNumberOfPedDrawableVariations(ped, compId)
        if not drawCount or drawCount <= 1 then
            goto continue
        end

        limits[key] = {
            drawable = drawCount - 1,
            textures = {}
        }

        for drawable = 0, drawCount - 1 do
            local texCount = GetNumberOfPedTextureVariations(ped, compId, drawable)
            limits[key].textures[drawable] = math.max(texCount - 1, 0)
        end

        ::continue::
    end

    return limits
end

-- ===== RMB hold หมุนตัวละคร โดยไม่ปิด UI =====

local function StartInputThread()
    if inputThread then return end

    inputThread = CreateThread(function()
        local ped = PlayerPedId()
        FreezeEntityPosition(ped, true)

        while isMenuOpen do
            DisableAllControlActions(0)

            EnableControlAction(0, 1, true)
            EnableControlAction(0, 2, true)
            EnableControlAction(0, 200, true)
            EnableControlAction(0, 25, true)

            if IsDisabledControlPressed(0, 25) then
                local heading = GetEntityHeading(ped)
                local mouseX = GetDisabledControlNormal(0, 1)
                if math.abs(mouseX) > 0.001 then
                    SetEntityHeading(ped, heading - mouseX * 8.0)
                end
            end

            Wait(0)
        end

        FreezeEntityPosition(ped, false)
        inputThread = nil
    end)
end

-- ===== Open / Close =====

local function OpenSkinMenu(isFree)
    if isMenuOpen then return end

    isMenuOpen  = true
    isShopMode  = not isFree
    currentCat  = isFree and 'skin' or 'body'

    LoadCurrentSkin()
    UpdateSkinCam(currentCat)

    local ped = PlayerPedId()
    local limits = GetComponentLimits(ped)

    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)

    SendNUIMessage({
        action  = 'open',
        payload = {
            mode         = isFree and 'skin' or 'clothes',
            freeMode     = isFree,
            confirmPrice = isFree and Config.FreeSkinPrice or Config.ClothesShopPrice,
            savePrice    = Config.OutfitSavePrice,
            wardrobe     = {},
            limits       = limits
        }
    })

    StartInputThread()
end

local function CloseSkinMenu()
    if not isMenuOpen then return end
    isMenuOpen = false

    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)

    SendNUIMessage({ action = 'close' })

    DestroySkinCam()
end

RegisterNetEvent('lvx_skin:openFree', function()
    OpenSkinMenu(true)
end)

RegisterNetEvent('lvx_skin:openShop', function()
    OpenSkinMenu(false)
end)

-- ===== NUI callbacks =====

RegisterNUICallback('close', function(_, cb)
    CloseSkinMenu()
    cb({})
end)

RegisterNUICallback('confirm', function(_, cb)
    if currentSkin then
        TriggerServerEvent('lvx_skin:saveSkin', currentSkin, isShopMode)
    end
    CloseSkinMenu()
    cb({})
end)

RegisterNUICallback('reset', function(_, cb)
    ResetSkin()
    cb({})
end)

RegisterNUICallback('changeCategory', function(data, cb)
    local cat = data.category or 'body'
    currentCat = cat
    UpdateSkinCam(cat)
    cb({})
end)

RegisterNUICallback('updateSlider', function(data, cb)
    if not currentSkin then LoadCurrentSkin() end

    local id    = data.sliderId
    local value = tonumber(data.value) or 0
    if not id then cb({}); return end

    if id == 'face_md_weight' or id == 'skin_md_weight' then
        currentSkin[id] = value / 100.0
    else
        currentSkin[id] = value
    end

    ApplySkin()
    cb({})
end)

-- Preset หน้า
RegisterNUICallback("selectPreset", function(data, cb)
    if not currentSkin then LoadCurrentSkin() end
    if type(data) ~= "table" then cb({}); return end

    currentSkin.mom = tonumber(data.mom) or 0
    currentSkin.dad = tonumber(data.dad) or 0
    currentSkin.face_md_weight = tonumber(data.faceW) or 0.5
    currentSkin.skin_md_weight = tonumber(data.skinW) or 0.5
    currentSkin.eye_color = tonumber(data.eye) or 0

    ApplySkin()
    cb({})
end)

RegisterNUICallback('saveOutfit', function(data, cb)
    local name = tostring(data.name or ''):sub(1,20)
    if name == '' then
        cb({ ok = false, reason = 'empty_name' })
        return
    end
    if not currentSkin then LoadCurrentSkin() end
    TriggerServerEvent('lvx_skin:saveOutfit', name, currentSkin)
    cb({ ok = true })
end)

RegisterNUICallback('useOutfit', function(data, cb)
    local outfitId = data.id
    if not outfitId then cb({}); return end
    TriggerServerEvent('lvx_skin:requestOutfit', outfitId)
    cb({})
end)

RegisterNetEvent('lvx_skin:applyOutfit', function(skin)
    if type(skin) ~= 'table' then return end
    currentSkin = skin
    ApplySkin()
end)

-- ===== Zones loop =====
-- delay 1200ms ก่อนเปิดเมนู

CreateThread(function()
    while true do
        local sleep = 1000

        if ESX and not isMenuOpen then
            local ped    = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local inFree = false
            local inShop = false

            for _, zone in ipairs(Config.FreeSkinZones) do
                if #(coords - zone.coords) <= (zone.radius or 3.0) then
                    inFree = true
                    break
                end
            end

            if not inFree then
                for _, shop in ipairs(Config.ClothesShops) do
                    if #(coords - shop.coords) <= Config.InteractRange then
                        inShop = true
                        break
                    end
                end
            end

            if inFree or inShop then
                sleep = 0

                if inFree then
                    ESX.ShowHelpNotification('กด ~INPUT_CONTEXT~ เพื่อปรับสกินฟรี')
                elseif inShop then
                    ESX.ShowHelpNotification('กด ~INPUT_CONTEXT~ เพื่อใช้ ~b~ร้านเสื้อผ้า')
                end

                if IsControlJustReleased(0, 38) then
                    CreateThread(function()
                        Wait(1200)
                        if inFree then OpenSkinMenu(true) else OpenSkinMenu(false) end
                    end)
                end
            end
        end

        Wait(sleep)
    end
end)
