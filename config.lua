Config = {}

-- เปิด/ปิด debug mode
Config.Debug = false

-- คำสั่งในเกม
Config.Commands = {
    Clone = "clone",      -- สร้างโคลน
    Clear = "cloneclear"  -- ลบโคลนทั้งหมด
}

-- ตั้งค่าเสียง
Config.Sound = {
    Volume = 0.5,           -- ความดัง (0.0 - 1.0)
    JutsuFile = "jutsu_aoszcap.mp3",
    CancelFile = "shadow-clone-cancelation-sound-effect.mp3",
    WaitTime = 1500         -- เวลารอเสียงจบ (ms)
}

-- ตั้งค่า particle effect
Config.Particle = {
    Asset = "scr_odd_fellows",
    Effect = "scr_river5_magician_smoke_loop",
    Scale = 0.5,            -- ขนาดควัน
    Color = {r = 1.0, g = 1.0, b = 1.0, a = 1.0},  -- สีขาว
    Duration = 1500         -- ระยะเวลาแสดง (ms)
}

-- ตั้งค่าท่าทางตอนใช้สกิล
Config.Animation = {
    Dict = nil,
    Name = "KIT_EMOTE_REACTION_BEGMERCY_1",
    Duration = 1500
}

-- ตั้งค่าโคลน
Config.Clone = {
    Count = 10,              -- จำนวนโคลน
    MinRadius = 2.2,         -- ระยะใกล้สุดจากผู้เล่น (เมตร)
    MaxRadius = 4.4,         -- ระยะไกลสุดจากผู้เล่น (เมตร)
    MinLifetime = 15000,     -- อายุขั้นต่ำ (ms)
    MaxLifetime = 30000,     -- อายุสูงสุด (ms)
    HealthThreshold = 0.3,   -- ลบเมื่อเลือดเหลือน้อยกว่า 30%
    CheckInterval = 500,     -- ความถี่เช็คเลือด (ms)
    TargetInterval = 500     -- ความถี่เช็คเป้าหมาย (ms)
}

-- ตั้งค่าการต่อสู้
Config.Combat = {
    Attributes = {
        [46] = true,  -- ไม่หนี
        [5] = true,   -- โจมตีใกล้
        [2] = true    -- ยิงอาวุธ
    },
    Ability = 2,      -- ความสามารถ (0-2)
    Flee = 0,         -- ไม่หนี
    TargetRadius = 50.0  -- รัศมีหาเป้าหมาย (เมตร)
}

-- ตั้งค่ากลุ่ม
Config.Group = {
    SeparationRange = -1,  -- ระยะห่างกลุ่ม (-1 = ไม่จำกัด)
    CanTeleport = true       -- อนุญาตให้เทเลพอร์ตตามผู้เล่น
}