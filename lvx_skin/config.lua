Config = {}

-- ระยะกด E
Config.InteractRange = 2.0

-- ราคา
Config.FreeSkinPrice     = 0           -- โหมดฟรี (พื้นที่รีสกิน / บัตรรีสกิน)
Config.ClothesShopPrice  = 200         -- ราคา confirm ผ่านร้านเสื้อผ้า (บาท/ครั้ง)
Config.OutfitSavePrice   = 1000        -- ราคาเซฟชุดเข้าตู้ (บาท/ครั้ง)

-- โซนปรับสกินฟรี (ตัวอย่าง เอาไปแก้เองได้)
Config.FreeSkinZones = {
    {
        name   = 'FreeSkin_1',
        coords = vector3(440.41, -981.90, 30.69),
        radius = 4.0
    }
}

-- ร้านเสื้อผ้า (ตัวอย่าง)
Config.ClothesShops = {
    {
        name   = 'ClothesShop_1',
        coords = vector3(452.33, -981.63, 30.69)
    },
    {
        name   = 'ClothesShop_2',
        coords = vector3(-703.8, -152.3, 37.4)
    }
}

-- กล้องซูมตามหมวด
Config.CameraPresets = {
    skin = { zoomOffset = 0.7, camOffset = 0.7 },   -- ใบหน้าชัด ๆ
    head = { zoomOffset = 0.8, camOffset = 0.6 },   -- หมวก/ผม
    body = { zoomOffset = 1.1, camOffset = 0.2 },   -- เสื้อ
    legs = { zoomOffset = 1.2, camOffset = -0.2 },  -- กางเกง
    feet = { zoomOffset = 1.3, camOffset = -0.6 }   -- รองเท้า
}

-- แม็ปหมวด > component key ที่ใช้กับ skinchanger
Config.CategoryComponents = {
    -- จะใช้ชื่อหมวดจาก NUI: skin / head / body / legs / feet
    skin = {
        'mom',
        'dad',
        'face_md_weight',
        'skin_md_weight',
        'eye_color'
    },
    head = {
        'hair_1', 'hair_2',
        'beard_1', 'beard_2',
        'eyebrows_1', 'eyebrows_2'
    },
    body = {
        'tshirt_1', 'tshirt_2',
        'torso_1',  'torso_2',
        'arms'
    },
    legs = {
        'pants_1', 'pants_2'
    },
    feet = {
        'shoes_1', 'shoes_2'
    }
}
