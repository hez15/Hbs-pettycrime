Config = {}

-- ============================================================
-- GENERAL SETTINGS
-- ============================================================

Config.Debug = false

Config.NightBonus = {
    enabled = true,
    startHour = 21,  -- 9 PM
    endHour = 5,     -- 5 AM
    alertReduction = 15,  -- reduce police alert chance by 15% at night
    lootBonus = true,     -- improved loot rolls at night
}

-- ============================================================
-- MAILBOX ROBBERY
-- ============================================================

Config.Mailbox = {
    enabled = true,
    requiredItem = 'lockpick',
    consumeOnFail = true,       -- lockpick consumed on skillcheck fail
    cooldown = 15 * 60,         -- 15 minutes in seconds
    policeAlertChance = 35,     -- percentage
    dispatchCode = '10-99',
    dispatchMessage = 'Suspicious Activity - Mailbox Tampering',

    models = {
        `prop_letterbox_01`,
        `prop_letterbox_02`,
        `prop_letterbox_03`,
        `prop_letterbox_04`,
        `prop_postbox_01a`,
    },

    skillcheck = {
        difficulty = {'easy', 'easy', 'medium'},
        input = {'w', 'a', 's', 'd'},
    },

    progressBar = {
        duration = 5000,
        label = 'Searching mailbox...',
        animation = {dict = 'anim@heists@prison_heiststation@cop_reactions', anim = 'cop_b_idle'},
    },

    lootTable = {
        {item = 'stolen_mail',    chance = 35, min = 1, max = 2},
        {item = 'stolen_check',   chance = 20, min = 1, max = 1},
        {item = 'stolen_jewelry', chance = 8,  min = 1, max = 1},
        {item = 'money',          chance = 25, min = 15, max = 75},
        {item = nil,              chance = 12},  -- nothing
    },
}

-- ============================================================
-- COPPER WIRE THEFT
-- ============================================================

Config.Copper = {
    enabled = true,
    requiredItem = 'wire_cutters',
    consumeItem = false,
    cooldown = 20 * 60,         -- 20 minutes
    policeAlertChance = 25,
    dispatchCode = '10-99',
    dispatchMessage = 'Suspicious Activity - Possible Copper Theft',

    models = {
        `prop_aircon_02`,
        `prop_aircon_03`,
        `prop_aircon_04`,
        `prop_elecbox_01`,
        `prop_elecbox_02`,
    },

    progressBar = {
        duration = 10000,
        label = 'Stripping copper wire...',
        animation = {dict = 'mini@repair', anim = 'fixing_a_player'},
    },

    reward = {
        item = 'copper_wire',
        min = 1,
        max = 3,
        nightBonusAmount = 1,  -- extra copper at night
    },
}

-- ============================================================
-- PORCH PIRATE (PACKAGE THEFT)
-- ============================================================

Config.Porch = {
    enabled = true,
    requiredItem = nil,         -- no tool needed
    cooldown = 30 * 60,         -- 30 minutes
    policeAlertChance = 40,
    dispatchCode = '10-99',
    dispatchMessage = 'Suspicious Activity - Package Theft Reported',

    propModel = `prop_cs_cardbox_01`,

    progressBar = {
        duration = 4000,
        label = 'Grabbing package...',
        animation = {dict = 'anim@heists@box_carry@', anim = 'idle'},
    },

    reward = {item = 'stolen_package', min = 1, max = 1},

    locations = {
        vec4(  -14.91,  -1438.54, 31.10, 0.0),
        vec4(  226.97,  -1702.48, 29.30, 0.0),
        vec4( -822.44,   176.58,  72.83, 0.0),
        vec4(  -36.74,  -1435.20, 31.13, 0.0),
        vec4(   27.14,  -1842.97, 24.56, 0.0),
        vec4( -279.12,  -938.70,  31.08, 0.0),
        vec4(  342.72,  -1792.00, 29.31, 0.0),
        vec4(  -52.88,  -1460.58, 32.06, 0.0),
        vec4(   60.29,  -1537.25, 29.30, 0.0),
        vec4( -584.53,  -1049.86, 22.34, 0.0),
    },
}

-- ============================================================
-- CATALYTIC CONVERTER THEFT
-- ============================================================

Config.Catalytic = {
    enabled = true,
    requiredItem = 'angle_grinder',
    consumeItem = false,
    cooldown = 45 * 60,         -- 45 minutes
    policeAlertChance = 50,     -- highest risk
    dispatchCode = '10-15',
    dispatchMessage = 'Noise Complaint - Possible Catalytic Converter Theft',

    progressBar = {
        duration = 18000,
        label = 'Cutting catalytic converter...',
        animation = {dict = 'mini@repair', anim = 'fixing_a_player'},
    },

    reward = {item = 'catalytic_converter', min = 1, max = 1},

    -- Zones where parked vehicles exist (sphere zones with vehicle spawns)
    locations = {
        {coords = vec3( 115.09, -1073.85, 29.19), heading = 70.0,  vehicleModel = 'emperor',   radius = 3.0},
        {coords = vec3( 267.68, -345.78,  44.74),  heading = 160.0, vehicleModel = 'primo',     radius = 3.0},
        {coords = vec3(-563.31, -674.80,  33.04),   heading = 270.0, vehicleModel = 'stanier',   radius = 3.0},
        {coords = vec3( 378.10, -1620.22, 29.29),  heading = 230.0, vehicleModel = 'washington', radius = 3.0},
        {coords = vec3(-1047.19, -2733.91, 13.76), heading = 330.0, vehicleModel = 'regina',    radius = 3.0},
    },
}

-- ============================================================
-- LAUNDROMAT COIN MACHINE
-- ============================================================

Config.Laundromat = {
    enabled = true,
    requiredItem = 'screwdriver',
    consumeItem = false,
    cooldown = 60 * 60,         -- 60 minutes
    policeAlertChance = 30,
    dispatchCode = '10-99',
    dispatchMessage = 'Break-in Reported - Laundromat',

    skillcheck = {
        difficulty = {'easy', 'medium', 'medium'},
        input = {'w', 'a', 's', 'd'},
    },

    progressBar = {
        duration = 7000,
        label = 'Emptying coins...',
        animation = {dict = 'mini@repair', anim = 'fixing_a_player'},
    },

    reward = {
        type = 'money',
        min = 50,
        max = 200,
    },

    locations = {
        vec4( 1136.30, -3198.24, -39.01, 180.0),
        vec4(  -26.29,  -1347.87, 29.49, 270.0),
        vec4(  316.48,  -1081.41, 29.44,  90.0),
    },
}

-- ============================================================
-- VENDING MACHINE BREAK-IN
-- ============================================================

Config.Vending = {
    enabled = true,
    requiredItem = 'screwdriver',
    consumeItem = false,
    cooldown = 25 * 60,         -- 25 minutes
    policeAlertChance = 30,
    dispatchCode = '10-99',
    dispatchMessage = 'Vandalism Reported - Vending Machine',

    models = {
        `prop_vend_soda_01`,
        `prop_vend_soda_02`,
        `prop_vend_coffe_01`,
        `prop_vend_water_01`,
    },

    skillcheck = {
        difficulty = {'easy', 'easy'},
        input = {'w', 'a', 's', 'd'},
    },

    progressBar = {
        duration = 6000,
        label = 'Prying open machine...',
        animation = {dict = 'mini@repair', anim = 'fixing_a_player'},
    },

    reward = {
        money = {min = 20, max = 80},
        sodaChance = 30,  -- % chance to also get a soda
        sodaItem = 'water_bottle',
    },
}

-- ============================================================
-- SHOPLIFTING
-- ============================================================

Config.Shoplift = {
    enabled = true,
    requiredItem = nil,             -- no tool needed
    cooldown = 10 * 60,             -- 10 minutes
    policeAlertChance = 35,
    dispatchCode = '10-99',
    dispatchMessage = 'Shoplifting Reported',

    models = {
        `prop_cs_shopping_bag`,
        `prop_food_bs_bag_01`,
        `prop_paper_bag_01`,
        `prop_cs_bs_cup`,
        `v_ret_ml_chips1`,
    },

    skillcheck = {
        difficulty = {'easy'},
        input = {'w', 'a', 's', 'd'},
    },

    progressBar = {
        duration = 3000,
        label = 'Pocketing item...',
        animation = {dict = 'mp_common', anim = 'givetake1_a'},
    },

    lootTable = {
        {item = 'stolen_snacks',  chance = 40, min = 1, max = 3},
        {item = 'stolen_smokes',  chance = 25, min = 1, max = 2},
        {item = 'stolen_drinks',  chance = 20, min = 1, max = 2},
        {item = nil,              chance = 15},  -- nothing
    },
}

-- ============================================================
-- TIP JAR THEFT
-- ============================================================

Config.TipJar = {
    enabled = true,
    requiredItem = nil,
    cooldown = 8 * 60,              -- 8 minutes
    policeAlertChance = 20,
    dispatchCode = '10-99',
    dispatchMessage = 'Petty Theft - Tip Jar Stolen',

    progressBar = {
        duration = 2500,
        label = 'Grabbing tip jar...',
        animation = {dict = 'anim@heists@prison_heiststation@cop_reactions', anim = 'cop_b_idle'},
    },

    reward = {
        type = 'money',
        min = 5,
        max = 25,
    },

    locations = {
        vec4(  128.81,  -1281.87, 29.27,  210.0),  -- Vanilla Unicorn bar
        vec4( -561.53,   286.72,  82.18,  175.0),  -- Bahama Mamas
        vec4( -557.78,   281.74,  82.18,   85.0),  -- Tequi-la-la
        vec4(  -628.17,  236.30,  81.88,  350.0),  -- Bean Machine
        vec4(  -1192.24, -894.28, 13.98,   30.0),  -- Burger Shot
        vec4(   544.34, -190.48,  54.48,  165.0),  -- Pizza This
    },
}

-- ============================================================
-- STREET THEFT (NEWSPAPER STANDS + PARKING METERS)
-- ============================================================

Config.StreetTheft = {
    enabled = true,

    newspaper = {
        enabled = true,
        requiredItem = nil,
        cooldown = 12 * 60,             -- 12 minutes
        policeAlertChance = 15,
        dispatchCode = '10-99',
        dispatchMessage = 'Petty Theft - Newspaper Stand',

        models = {
            `prop_news_disp_01a`,
            `prop_news_disp_02a`,
            `prop_news_disp_02b`,
            `prop_news_disp_02c`,
            `prop_news_disp_02d`,
            `prop_news_disp_02e`,
            `prop_news_disp_03a`,
            `prop_news_disp_03c`,
            `prop_news_disp_05a`,
            `prop_news_disp_06a`,
        },

        progressBar = {
            duration = 2000,
            label = 'Grabbing newspapers...',
            animation = {dict = 'anim@heists@prison_heiststation@cop_reactions', anim = 'cop_b_idle'},
        },

        reward = {item = 'stolen_newspapers', min = 1, max = 3},
    },

    parkingMeter = {
        enabled = true,
        requiredItem = 'screwdriver',
        consumeItem = false,
        cooldown = 20 * 60,             -- 20 minutes
        policeAlertChance = 30,
        dispatchCode = '10-99',
        dispatchMessage = 'Vandalism Reported - Parking Meter',

        models = {
            `prop_parknmeter_01`,
            `prop_parknmeter_02`,
        },

        skillcheck = {
            difficulty = {'easy'},
            input = {'w', 'a', 's', 'd'},
        },

        progressBar = {
            duration = 6000,
            label = 'Prying open meter...',
            animation = {dict = 'mini@repair', anim = 'fixing_a_player'},
        },

        reward = {
            type = 'money',
            min = 20,
            max = 60,
        },
    },
}

-- ============================================================
-- PICKPOCKETING NPCs
-- ============================================================

Config.Pickpocket = {
    enabled = true,
    requiredItem = nil,
    cooldown = 15 * 60,             -- 15 minutes
    policeAlertChance = 40,
    dispatchCode = '10-99',
    dispatchMessage = 'Pickpocket Reported',

    progressBar = {
        duration = 4000,
        label = 'Reaching into pocket...',
        animation = {dict = 'mp_common', anim = 'givetake1_a'},
    },

    lootTable = {
        {item = 'money',          chance = 35, min = 10, max = 50},
        {item = 'stolen_wallet',  chance = 25, min = 1,  max = 1},
        {item = 'stolen_phone',   chance = 15, min = 1,  max = 1},
        {item = nil,              chance = 25},  -- nothing
    },

    -- NPC reaction on skillcheck fail
    failReaction = {
        aggressiveChance = 50,  -- % chance NPC fights back (otherwise flees)
    },

    -- Zone-based locations with spawned NPCs
    locations = {
        {coords = vec4(-246.47, -264.18, 36.17, 205.0),  pedModel = 'a_m_y_business_02', label = 'Legion Square'},
        {coords = vec4( 195.17, -935.19, 30.69, 145.0),  pedModel = 'a_f_y_tourist_01',  label = 'Pillbox Hill'},
        {coords = vec4(-1044.87, -2739.88, 13.95, 330.0), pedModel = 'a_m_m_soucent_02', label = 'Airport'},
        {coords = vec4( -1222.08, -906.42, 12.33, 30.0), pedModel = 'a_f_y_hipster_02',  label = 'Del Perro Pier'},
        {coords = vec4( 307.81, -763.36, 29.27, 250.0),  pedModel = 'a_m_y_downtown_01', label = 'Mission Row'},
        {coords = vec4( -330.27, -10.71, 46.33, 160.0),  pedModel = 'a_m_y_genstreet_01', label = 'Burton'},
        {coords = vec4( 128.09, -1710.77, 29.29, 35.0),  pedModel = 'a_f_m_downtown_01', label = 'Davis'},
        {coords = vec4( -1384.59, -587.02, 30.22, 120.0), pedModel = 'a_m_y_beachvesp_01', label = 'Morningwood'},
    },
}

-- ============================================================
-- FENCE SYSTEM
-- ============================================================

Config.Fence = {
    enabled = true,

    -- Fence NPC (instant sell)
    npc = {
        enabled = true,
        model = 's_m_y_dealer_01',
        coords = vec4(166.53, -1319.22, 29.36, 240.0),
        blip = {
            enabled = true,
            sprite = 480,
            color = 1,
            scale = 0.6,
            label = 'Fence',
        },
        prices = {
            stolen_mail         = {min = 25,  max = 50},
            stolen_check        = {min = 75,  max = 150},
            stolen_jewelry      = {min = 200, max = 400},
            stolen_package      = {min = 50,  max = 125},
            copper_wire         = {min = 30,  max = 60},
            catalytic_converter = {min = 150, max = 350},
            stolen_snacks       = {min = 5,   max = 15},
            stolen_smokes       = {min = 10,  max = 25},
            stolen_drinks       = {min = 5,   max = 12},
            stolen_newspapers   = {min = 3,   max = 8},
            stolen_wallet       = {min = 30,  max = 75},
            stolen_phone        = {min = 50,  max = 150},
        },
    },

    -- Dead Drop (delayed, higher payout)
    deadDrop = {
        enabled = true,
        payoutMultiplier = 1.5,   -- 1.5x fence NPC price
        delayMin = 15 * 60,       -- 15 minutes minimum
        delayMax = 30 * 60,       -- 30 minutes maximum

        locations = {
            {coords = vec3(-586.69, -1063.20, 22.34), radius = 1.0, label = 'Suspicious Dumpster'},
            {coords = vec3( 176.91, -1316.39, 29.20), radius = 1.0, label = 'Trash Can'},
            {coords = vec3(-333.41, -1345.13, 31.22), radius = 1.0, label = 'Hidden Spot'},
            {coords = vec3(  70.29, -1921.69, 21.39), radius = 1.0, label = 'Abandoned Bin'},
        },

        blip = {
            enabled = true,
            sprite = 501,
            color = 5,
            scale = 0.5,
            label = 'Dead Drop',
        },
    },
}
