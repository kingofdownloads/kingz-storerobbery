Config = {}
Config.Debug = true

-- System Settings
Config.TargetSystem = "qb-target" -- Options: "qb-target", "ox_target"
Config.NotificationSystem = "qb" -- Options: "qb", "ox_lib"
Config.ProgressBarSystem = "qb" -- Options: "qb", "ox_lib"
Config.DoorLockSystem = "qb" -- Options: "qb", "ox_doorlock"

-- Police Settings
Config.RequiredPolice = 2
Config.CallPoliceChance = 80 -- % chance to alert police
Config.PoliceDispatchType = "ps-dispatch" -- Options: "ps-dispatch", "cd_dispatch", "default"

-- Cooldown Settings
Config.StoreCooldown = 30 * 60 -- 30 minutes
Config.RegisterCooldown = 5 * 60 -- 5 minutes
Config.SafeCooldown = 15 * 60 -- 15 minutes

-- Heat System Settings
Config.HeatDecayTime = 300000 -- 5 minutes
Config.HeatDecayAmount = 10
Config.HeatIncreaseRegister = 5
Config.HeatIncreaseSafe = 15
Config.HeatIncreaseLiquor = 20

-- Skill System Integration
Config.UseSkillSystem = true
Config.Skills = {
    Lockpicking = {
        Name = "lockpicking",
        XPSuccess = 50,
        XPFail = 5,
        LevelEffects = {
            -- Level thresholds for difficulty reduction
            Easy = 0,
            Medium = 20,
            Hard = 40,
            Expert = 60
        }
    },
    Hacking = {
        Name = "hacking",
        XPSuccess = 75,
        XPFail = 10,
        LevelEffects = {
            -- Level thresholds for difficulty reduction
            Easy = 0,
            Medium = 25,
            Hard = 50,
            Expert = 75
        }
    },
    Robbery = {
        Name = "robbery",
        XPSuccess = 40,
        XPFail = 5,
        LevelEffects = {
            -- Level thresholds for loot bonuses
            NoBonus = 0,
            SmallBonus = 20,
            MediumBonus = 40,
            LargeBonus = 60
        }
    },
    Stealth = {
        Name = "stealth",
        XPSuccess = 30,
        XPFail = 5
    }
}

-- Minigame Settings
Config.Minigames = {
    Register = {
        Type = "skillbar", -- Options: "lockpick", "skillbar", "circle"
        Difficulty = "medium",
        Rounds = 3,
        Time = 20000
    },
    Safe = {
        Type = "memorygame", -- Options: "memorygame", "safehack", "varHack"
        Difficulty = "medium",
        GridSize = 4,
        Time = 30000
    },
    BackDoor = {
        Type = "lockpick", -- Options: "lockpick", "skillbar"
        Difficulty = "medium",
        Pins = 5,
        Time = 20000
    },
    LiquorSafe = {
        Type = "wirecut", -- Options: "wirecut", "safehack"
        Difficulty = "hard",
        Wires = 6,
        Time = 30000
    }
}

-- Loot Settings
Config.Loot = {
    Register = {
        DirtyMoney = {
            Min = 100,
            Max = 300,
            BonusPerLevel = 5 -- Extra money per skill level
        },
        Items = {
            {
                Name = "rolex",
                Chance = 10, -- % chance
                Amount = {Min = 1, Max = 2}
            },
            {
                Name = "liquorkey",
                Chance = 5, -- % chance
                Amount = {Min = 1, Max = 1}
            },
            {
                Name = "plastic",
                Chance = 20, -- % chance
                Amount = {Min = 1, Max = 3}
            }
        }
    },
    Safe = {
        DirtyMoney = {
            Min = 500,
            Max = 1500,
            BonusPerLevel = 15 -- Extra money per skill level
        },
        Items = {
            {
                Name = "goldbar",
                Chance = 5, -- % chance
                Amount = {Min = 1, Max = 2}
            },
            {
                Name = "liquorkey",
                Chance = 15, -- % chance
                Amount = {Min = 1, Max = 1}
            },
            {
                Name = "cryptostick",
                Chance = 10, -- % chance
                Amount = {Min = 1, Max = 1}
            }
        }
    },
    LiquorSafe = {
        DirtyMoney = {
            Min = 1000,
            Max = 2500,
            BonusPerLevel = 25 -- Extra money per skill level
        },
        Items = {
            {
                Name = "goldbar",
                Chance = 10, -- % chance
                Amount = {Min = 1, Max = 3}
            },
            {
                Name = "diamond",
                Chance = 5, -- % chance
                Amount = {Min = 1, Max = 2}
            },
            {
                Name = "usb_red",
                Chance = 15, -- % chance
                Amount = {Min = 1, Max = 1}
            }
        }
    },
    OwnerStash = {
        DirtyMoney = {
            Min = 2000,
            Max = 5000,
            BonusPerLevel = 50 -- Extra money per skill level
        },
        Items = {
            {
                Name = "goldbar",
                Chance = 20, -- % chance
                Amount = {Min = 2, Max = 4}
            },
            {
                Name = "diamond",
                Chance = 15, -- % chance
                Amount = {Min = 1, Max = 3}
            },
            {
                Name = "usb_blue",
                Chance = 25, -- % chance
                Amount = {Min = 1, Max = 1}
            }
        }
    }
}

-- Security Patrol Settings
Config.SecurityPatrols = {
    enabled = true,
    patrolDensity = {
        low = 1,
        medium = 2,
        high = 3
    },
    patrolTypes = {
        "security_guard", -- Regular security, less dangerous
        "armed_guard",    -- Armed security, more dangerous
        "police_patrol"   -- Off-duty police, most dangerous
    },
    models = {
        "s_m_m_security_01",
        "s_m_m_armoured_01",
        "s_m_y_ranger_01"
    },
    weapons = {
        security_guard = "WEAPON_NIGHTSTICK",
        armed_guard = "WEAPON_PISTOL",
        police_patrol = "WEAPON_COMBATPISTOL"
    },
    -- Time between patrol position updates (ms)
    updateInterval = 1000,
    -- Distance at which guards detect players
    detectionRange = 10.0,
    -- Chance for guard to detect player per check (%)
    detectionChance = {
        base = 50,
        perStealthLevel = -2 -- -2% per stealth level
    }
}

-- Store Clerk Settings
Config.ClerkSettings = {
    models = {
        "s_m_y_shop_mask",
        "s_m_m_linecook",
        "s_f_y_shop_mid",
        "mp_m_shopkeep_01"
    },
    behaviors = {
        "brave",      -- Might fight back
        "cowardly",   -- Will comply easily
        "sneaky",     -- Will try to trigger silent alarm
        "talkative"   -- Will try to stall
    },
    intimidationThreshold = {
        brave = 70,      -- % intimidation needed
        cowardly = 30,   -- % intimidation needed
        sneaky = 50,     -- % intimidation needed
        talkative = 40   -- % intimidation needed
    },
    weapons = {
        "WEAPON_BAT",
        "WEAPON_PISTOL"
    },
    weaponChance = 30 -- % chance clerk has weapon
}

-- Store Locations
Config.Stores = {
    -- Regular Stores
    ["247_1"] = {
        label = "24/7 Supermarket (Innocence Blvd)",
        type = "convenience",
        securityLevel = "medium",
        openingHours = {open = 6, close = 22},
        registers = {
            {coords = vector3(24.44, -1347.33, 29.5), robbed = false},
            {coords = vector3(24.45, -1344.92, 29.5), robbed = false}
        },
        safe = {
            coords = vector3(28.26, -1339.13, 29.5),
            robbed = false,
            type = "electronic"
        },
        ownerStash = {
            coords = vector3(26.31, -1345.37, 29.5),
            hidden = true,
            lootTable = "premium"
        },
        backdoor = {
            coords = vector3(29.73, -1349.22, 29.5),
            heading = 270.0
        },
        clerkPosition = vector4(24.18, -1347.67, 29.5, 180.0)
    },
    ["247_2"] = {
        label = "24/7 Supermarket (Clinton Ave)",
        type = "convenience",
        securityLevel = "low",
        openingHours = {open = 6, close = 22},
        registers = {
            {coords = vector3(373.14, 328.62, 103.57), robbed = false},
            {coords = vector3(372.57, 326.42, 103.57), robbed = false}
        },
        safe = {
            coords = vector3(378.17, 333.44, 103.57),
            robbed = false,
            type = "mechanical"
        },
        ownerStash = {
            coords = vector3(375.23, 324.98, 103.57),
            hidden = true,
            lootTable = "standard"
        },
        backdoor = {
            coords = vector3(374.43, 323.39, 103.57),
            heading = 345.0
        },
        clerkPosition = vector4(372.57, 328.62, 103.57, 270.0)
    },
    -- Liquor Stores
    ["liquor_1"] = {
        label = "Rob's Liquor (San Andreas Ave)",
        type = "liquor",
        securityLevel = "medium",
        openingHours = {open = 8, close = 20},
        registers = {
            {coords = vector3(-1486.26, -378.0, 40.16), robbed = false}
        },
        safe = {
            coords = vector3(-1482.69, -380.91, 40.16),
            robbed = false,
            type = "thermal",
            requiredItem = "liquorkey"
        },
        ownerStash = {
            coords = vector3(-1481.99, -376.42, 40.16),
            hidden = true,
            lootTable = "premium"
        },
        backdoor = {
            coords = vector3(-1482.55, -375.96, 40.16),
            heading = 130.0
        },
        clerkPosition = vector4(-1486.26, -377.0, 40.16, 45.0)
    },
    ["liquor_2"] = {
        label = "Rob's Liquor (Prosperity St)",
        type = "liquor",
        securityLevel = "high",
        openingHours = {open = 8, close = 20},
        registers = {
            {coords = vector3(-1221.99, -908.32, 12.33), robbed = false}
        },
        safe = {
            coords = vector3(-1220.85, -915.96, 12.33),
            robbed = false,
            type = "thermal",
            requiredItem = "liquorkey"
        },
        ownerStash = {
            coords = vector3(-1218.75, -912.8, 12.33),
            hidden = true,
            lootTable = "premium"
        },
        backdoor = {
            coords = vector3(-1224.59, -911.89, 12.33),
            heading = 33.0
        },
        clerkPosition = vector4(-1221.99, -907.32, 12.33, 30.0)
    }
}

-- Store-specific patrol routes
Config.PatrolRoutes = {
    -- 24/7 Innocence Blvd
    ["247_1"] = {
        {vector3(24.44, -1347.33, 29.5), vector3(28.26, -1339.13, 29.5), vector3(29.73, -1349.22, 29.5)},
        {vector3(24.45, -1344.92, 29.5), vector3(30.12, -1345.87, 29.5), vector3(26.31, -1345.37, 29.5)}
    },
    -- 24/7 Clinton Ave
    ["247_2"] = {
        {vector3(373.14, 328.62, 103.57), vector3(378.17, 333.44, 103.57), vector3(374.43, 323.39, 103.57)},
        {vector3(372.57, 326.42, 103.57), vector3(377.87, 327.65, 103.57), vector3(375.23, 324.98, 103.57)}
    },
    -- Rob's Liquor San Andreas Ave
    ["liquor_1"] = {
        {vector3(-1486.26, -378.0, 40.16), vector3(-1482.69, -380.91, 40.16), vector3(-1482.55, -375.96, 40.16)}
    },
    -- Rob's Liquor Prosperity St
    ["liquor_2"] = {
        {vector3(-1221.99, -908.32, 12.33), vector3(-1220.85, -915.96, 12.33), vector3(-1224.59, -911.89, 12.33)}
    }
}

-- Intel Types
Config.IntelTypes = {
    "security_info",    -- Reveals security level of stores
    "delivery_schedule", -- Reveals when cash deliveries happen
    "stash_location",    -- Reveals location of hidden stashes
    "police_patrol",     -- Shows police patrol routes
    "safe_combination"   -- Gives partial safe combination
}
