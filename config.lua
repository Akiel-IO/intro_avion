
-- Configuration file for taxi and welcome system
Config = {}

-- Framework Configuration
Config.Framework = "QBOX" -- Options: QBCore, QBOX, ESX

-- Notification System
Config.NotificationSystem = "ox" -- Options: qb, okok, ox, esx

-- Text UI System
Config.TextUISystem = "ox" -- Options: qb, ox, okok, esx

-- Fuel System
Config.FuelSystem = "ox_fuel" -- Options: LegacyFuel, ps-fuel, cdn-fuel, ox_fuel

-- Menu System
Config.MenuSystem = "ox" -- Options: qb, ox

-- Mail System
Config.MailSystem = "qb" -- Options: qb, qs, gks

-- Server Name and Logo for Welcome Message
Config.ServerName = "Digital Dudes"
Config.LogoUrl = "https://media.discordapp.net/attachments/1331891445367308320/1378767106904035368/D_300_x_300_px.png?ex=683dcc6e&is=683c7aee&hm=bdf2e456714d257131ca64f306ac6741ae993db246ac6f7e48778839641c88fe&=&format=webp&quality=lossless" -- External logo URL

-- Cutscene Settings
Config.IntroEnabled = true
Config.CutsceneName = "MP_INTRO_CONCAT"
Config.MusicEventStart = "FM_INTRO_START"
Config.MusicEventStop = "FM_INTRO_CUT_END"
Config.WeatherType = "EXTRASUNNY"

-- Player Models
Config.PlayerModels = {
    male = "mp_m_freemode_01",
    female = "mp_f_freemode_01"
}

-- Player Spawn Location
Config.PlayerSpawn = {
    location = vector4(-1038.15, -2740.59, 19.17, 335.99)
}

Config.TaxiStand = {
    pedModel = "a_m_m_business_01", -- Ped model
    location = vector4(-1031.18, -2735.98, 20.21, 112.72), -- Updated spawn coordinates near LSIA
    pedAnimation = "WORLD_HUMAN_STAND_IMPATIENT", -- Animation for the ped
    blipSprite = 198, -- Blip sprite for taxi stand
    blipColor = 5, -- Blip color
    interactDistance = 3.0, -- Interaction range
    interactControl = 38 -- Key to interact (default: E)
}

-- Taxi Settings
Config.Taxi = {
    plateText = "DIGITAL",
    spawnLocation = vector4(-1033.51, -2729.94, 20.09, 236.39),
    driverModel = "a_m_y_stlat_01",
    driverVoice = "A_M_M_EASTSA_02_LATINO_FULL_01",
    enterDistance = 3.0,
    enterControl = 38, -- E key
    
    types = {
        free = {
            label = "Free Taxi",
            model = "taxi",
            cost = 0,
            primaryColor = 0,
            secondaryColor = 0,
            blipSprite = 198,
            blipColor = 5,
            driverModel = "a_m_y_stlat_01"
        },
        premium = {
            label = "Premium Taxi",
            model = "superd",
            cost = 300,
            primaryColor = 88,
            secondaryColor = 88,
            blipSprite = 198,
            blipColor = 5,
            driverModel = "a_m_y_business_01"
        },
        luxury = {
            label = "Luxury Taxi",
            model = "schafter3",
            cost = 500,
            primaryColor = 64,
            secondaryColor = 64,
            blipSprite = 198,
            blipColor = 5,
            driverModel = "a_m_y_business_01"
        }
    },
    destinations = {
        {
            name = "Downtown",
            coords = vector4(-1087.01, -271.25, 37.32, 26.0),
            skipCoords = vector4(-1139.57, -292.01, 37.65, 285.18)
        },
        {
            name = "Airport",
            coords = vector4(-1044.91, -2750.2, 21.36, 240.05),
            skipCoords = vector4(-1023.45, -2725.67, 20.17, 240.05)
        },
        {
            name = "Beach",
            coords = vector4(-1498.62, -668.55, 28.03, 214.55),
            skipCoords = vector4(-1466.41, -724.54, 25.06, 39.14)
        },
        {
            name = "Vinewood",
            coords = vector4(295.73, 175.43, 104.06, 70.73),
            skipCoords = vector4(346.54, 153.01, 103.06, 72.28)
        },
        {
            name = "Sandy Shores",
            coords = vector4(1960.17, 3745.27, 32.34, 297.81),
            skipCoords = vector4(2025.41, 3762.58, 32.31, 120.47)
        }
    }
}

-- Notification Settings
Config.Notifications = {
    welcome = "Welcome to our taxi service!",
    cancelled = "Ride cancelled!",
    arrived = "Arrived at destination!",
    skipped = "Ride skipped!",
    taxiCalled = "Taxi dispatched!",
    chooseDestination = "Choose your destination"
}

-- Cutscene Plane Passengers
Config.PlanePassengers = {
    "MP_Plane_Passenger_1",
    "MP_Plane_Passenger_2",
    "MP_Plane_Passenger_3",
    "MP_Plane_Passenger_4",
    "MP_Plane_Passenger_5",
    "MP_Plane_Passenger_6",
    "MP_Plane_Passenger_7"
}

-- Ped Outfits for Cutscene
Config.PedOutfits = {
    [0] = {{0, 21}, {2, 9}, {3, 1}, {4, 9}, {6, 4}, {8, 15}, {11, 10}},
    [1] = {{0, 13}, {2, 5}, {3, 1}, {4, 10}, {6, 10}, {7, 11}, {8, 13}, {11, 10}},
    [2] = {{0, 15}, {2, 1}, {3, 1}, {4, 0}, {6, 1}, {8, 2}, {11, 6}},
    [3] = {{0, 14}, {2, 5}, {3, 3}, {4, 1}, {6, 11}, {8, 2}, {11, 3}},
    [4] = {{0, 18}, {2, 15}, {3, 15}, {4, 2}, {6, 4}, {7, 4}, {8, 3}, {11, 4}},
    [5] = {{0, 27}, {2, 7}, {3, 11}, {4, 4}, {6, 13}, {7, 5}, {8, 3}, {11, 2}},
    [6] = {{0, 16}, {2, 15}, {3, 3}, {4, 5}, {6, 2}, {8, 2}, {11, 3}}
}