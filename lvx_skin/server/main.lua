local ESX = exports['es_extended']:getSharedObject()

-- เซฟสกินหลัก (เรียกตอนกด Confirm)
RegisterNetEvent('lvx_skin:saveSkin', function(skin, isShopMode)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    if type(skin) ~= 'table' then return end

    -- TODO: ถ้าเป็น shopMode เช็คเงิน / หักเงินที่นี่

    -- ใช้ skinchanger ช่วยเซฟลง DB ตามมาตรฐาน ESX
    TriggerEvent('skinchanger:save', src, skin)

    print(('[lvx_skin] %s saved skin (shopMode = %s)'):format(
        xPlayer.identifier, tostring(isShopMode)
    ))
end)

-- ====== ระบบตู้เสื้อผ้า (โครง) ======

-- โครง table:
-- outfits(id, identifier, name, skin LONGTEXT, created_at)

MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS lvx_outfits (
            id          INT AUTO_INCREMENT PRIMARY KEY,
            identifier  VARCHAR(60) NOT NULL,
            name        VARCHAR(50) NOT NULL,
            skin        LONGTEXT    NOT NULL,
            created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

RegisterNetEvent('lvx_skin:saveOutfit', function(name, skin)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    if type(skin) ~= 'table' then return end

    -- TODO: หักเงินเซฟชุดถ้าต้องการ

    local skinJson = json.encode(skin)

    MySQL.insert('INSERT INTO lvx_outfits (identifier, name, skin) VALUES (?, ?, ?)', {
        xPlayer.identifier,
        name,
        skinJson
    }, function(insertId)
        print(('[lvx_skin] %s saved outfit #%s (%s)'):format(
            xPlayer.identifier, tostring(insertId or '?'), name
        ))
    end)
end)

RegisterNetEvent('lvx_skin:requestOutfit', function(outfitId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local idNum = tonumber(outfitId)
    if not idNum then return end

    MySQL.single('SELECT skin FROM lvx_outfits WHERE id = ? AND identifier = ?', {
        idNum,
        xPlayer.identifier
    }, function(row)
        if not row then return end

        local skin = json.decode(row.skin or '{}')
        if type(skin) ~= 'table' then return end

        TriggerClientEvent('lvx_skin:applyOutfit', src, skin)
    end)
end)
