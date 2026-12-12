# Schedule I multiplayer modpack - matching config installer
# Writes the host's MelonPreferences.cfg and ScheduleUnderground.cfg into your UserData folder.
# Your old files are backed up first (.bak-<time>). Mods must already be installed through the collection.
# Usage:  irm <link to this file> | iex

$ErrorActionPreference = 'Stop'

# 1. Find the game: every drive, common Steam folders, and Steam's own library list
$roots = New-Object System.Collections.Generic.List[string]
foreach ($d in (Get-PSDrive -PSProvider FileSystem)) {
    foreach ($p in 'SteamLibrary', 'Steam', 'Program Files (x86)\Steam', 'Program Files\Steam', 'Games\SteamLibrary', 'Games\Steam') {
        $roots.Add((Join-Path $d.Root $p))
    }
}
try {
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam').SteamPath -replace '/', '\'
    $roots.Add($steam)
    $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
    if (Test-Path $vdf) {
        Select-String -Path $vdf -Pattern '"path"\s+"([^"]+)"' | ForEach-Object {
            $roots.Add($_.Matches[0].Groups[1].Value -replace '\\\\', '\')
        }
    }
} catch { }

$game = $roots | ForEach-Object { Join-Path $_ 'steamapps\common\Schedule I' } |
    Where-Object { Test-Path (Join-Path $_ 'Schedule I.exe') } | Select-Object -First 1
if (-not $game) {
    Write-Host 'Could not find Schedule I automatically.' -ForegroundColor Yellow
    $game = (Read-Host 'Paste your Schedule I folder path (the one containing Schedule I.exe)').Trim('"')
    if (-not (Test-Path (Join-Path $game 'Schedule I.exe'))) { throw "Schedule I.exe not found in $game" }
}
if (Get-Process -Name 'Schedule I' -ErrorAction SilentlyContinue) { throw 'Close Schedule I first.' }
if (-not (Test-Path (Join-Path $game 'MelonLoader'))) {
    Write-Host 'Warning: MelonLoader folder not found. Install the collection through Vortex and launch the game once first.' -ForegroundColor Yellow
}

# 2. The config files
$files = [ordered]@{}

$files['MelonPreferences.cfg'] = @'
ProductManager = { CoopAllowRename = true, CoopAllowDesign = true, UnlockRecipesInApp = true }
FrozenEt3X = { Language = "auto" }
GrandTheftAutomobile = { CopSightRange = 40.0, CopCarsWanted = true }
[SerenaFlats_Story]
storymode = true

[eMployee_Look]
AccentColor = "Indigo"
ClassicColors = false
Language = "EN"

[TheLedger]
Enabled = true
DebugLog = false

[PhoneScroll]
Enabled = true
ScrollSpeed = 30.0
DebugLog = false

[S1API]
EnableMugshotLoadingScreen = true
EnableMugshotCache = true
EnableUnityNullReferenceTraceLogging = false
EnableVerboseLogging = false

[BackpackPlus]
01_OpenKey = "B"
02_GamepadSelect = true
03_Language = "English"
04_WearOnPurchase = true
05_ClassicView = false
06_OpenWithStorage = true
07_BuyIntoBackpack = true
09_OverflowIntoBackpack = true
08_FilterApplyToSiblings = true
10_Slots = 112
11_Price = 500
12_Rank = "Hoodlum"
13_Theme = "Graphite"
14_AccentColor = "Orange"
15_WindowSize = "Medium"
16_ColumnsMain = 10
17_ColumnsDocked = 5
18_MoveDocked = true
20_TabDeals = true
21_DealOffers = true
21_CounterofferStock = true
21_DealPlanner = true
22_TabToday = true
23_ContextButton = true
25_TabStorage = true
25_StorageStations = true
25_StorageProduction = true
24_DealerRestock = true
26_SafeSetSave = true
27_TopUpHotbar = true
28_TopUpKey = "None"
29_StationFill = true
99_DebugLog = false
98_MigratedFromStashPack = true
19_ScrollSpeed = 100
30_FilterFill = false
31_FilterMulti = false
32_Rename = false
33_NameOnLook = false
34_AutoSort = true
35_ShowArrivals = true
38_ShiftTargetButton = false
37_ShiftToBackpack = false
36_SortMode = 0

[ChemicalPlant]
Enabled = true
DebugMode = false
KeepHireListOnScreen = true
DevRescueNet = false
WidescreenHiringFix = false

[EcstasyMod]
EcstasyBasePrice_v2 = 300.0
EcstasyAddictiveness = 0.3499999940395355
EcstasyMixValueBonus = 1.149999976158142
EcstasyBaseEffects = "Glowing,AntiGravity,Energizing"
UnitsPerCook = 10
CookTimeMinutes = 300
RequireEcstasyLab = false
ServerHasEcstasyMod = true
CustomIcons = true
IconBadge = false
CustomModels = true
HandModelRotation = "0,90,270"
PackagedPillModels = true
PackagedPillScale = 1.0
PackagingTablePillScale = 1.0
GameRenderedIcons = true
OwnProductCategory = true
CustomBenchLook = true
BenchLightIntensity = 1.2000000476837158
ListHotkey = "F9"
AutoListOnDiscover = false
NeonPetalsPrice_v2 = 50.0
VelvetBloomPrice_v2 = 100.0
MidnightBloomPrice_v2 = 200.0
PrismSolventPrice_v2 = 50.0
EuphoriaCatalystPrice_v2 = 50.0
LabPrice_v2 = 2000.0
PulseDustPrice = 25.0
NeonEssencePrice = 30.0
PulseDustEffect = "Shrinking"
NeonEssenceEffect = "Zombifying"
EcstasyLineage = ""

[HanksWarehouse]
Enabled = true
DebugLog = false

[ManorUnderground]
Enabled = true
DebugLog = false

[MapExpansions]
CaptureCycles = 1

["ModManager&PhoneApp_General"]
EnableNotification = true
SkipLaunchAnimation = false
EnableDebugMode = false
HideIncompatibleMods = false

[ProductManager_Look]
Language = "EN"
AccentColor = "Teal"
ClassicColors = false
StartTab = "start"
Hotkey = "F9"
ShowBaseProducts = true
ShowArchived = false
ShowIntermediates = false
OnlyUnlockedIngredients = true
PriceStep = 1
DefaultSort = "name"
DebugLog = false
Animations = true

[AngelDustLab]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
SupplierStash = "BehindMedicalPractice"
Visions = true
HandsOn = true

[WoodStudiosOrders]
OrderAnyListed = true

[DmtLab]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
SupplierStash = "BehindBank"
HandsOn = true

[EdiblesKitchen]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
SupplierStash = "BehindAutoShop"
HandsOn = true

[LsdLab]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
WorkerMessages = true
SupplierStash = "BrownApartmentBlock"
Art = "sun"
HandsOn = true

[PillPress]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
SupplierStash = "BehindCrimsonCanary"
Stamp = "crown"
HandsOn = true

[PreRollShop]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
SupplierStash = "BehindThompsonConstruction"
HandsOn = true

[TobaccoBarn]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
WorkerMessages = true
SupplierStash = "BehindCasino"
HandsOn = true

[Personnel_01_Main]
LoadExamplePack = false
EnableAutoRegister = true
VaultUrl = ""

[PoppyLab]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
SupplierStash = "GreyDocksBuilding"
HandsOn = true

[Sideload_01_Main]
DevTools = false
DevToolsPort = 9333
DevToolsAutoOpen = true
DevToolsFrontend = ""
DevToolsFetchFrontend = true
AutoOpenAppInDebug = true
AppKeys = true
LogPageBuilds = false

[VapeLab]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
SupplierStash = "BehindTopTattoo"
HandsOn = true

["Weapons Plus_1Feel"]
Preset = 0
RecoilStrengthPct = 100
WeaponSwayPct = 100
ViewmodelRefFov = 100
DimMuzzleFlash = true
RealMagazineReload = true
ViewmodelFov = 0

["Weapons Plus_2Controls"]
FireModeKey = "G"
FireModeHint = true
SuppressorKey = "N"
WeaponLightKey = "L"
AttachmentHints = true
FixStuckAimAfterAltTab = true
FireModeKeyMigratedG = true
LeftClickRaises = true

["Weapons Plus_3Hud"]
AdsReticle = false
HitTick = false

["Weapons Plus_4Sound"]
ShellSounds = true
LowAmmoClick = false

["Weapons Plus_9Advanced"]
DebugLog = false

["Weapons Plus_5Explosives"]
Enabled = true

["Weapons Plus_5Workshop"]
SkinUnlockPrice = 500
PartRankLock = true

[eMployee]
AutoPayLocations = ""
NoBedLockerRequired = false
CapacityOverrides = ""
GlobalPaused = false
PausedLocations = ""
WorkSchedule = "5|4|1"
SpeedOverrides = ""
PackagerSpeed = 1.0
PackagerWalkSpeed = 1.0
CleanerSpeed = 1.0
CleanerWalkSpeed = 1.0
BotanistSpeed = 1.0
BotanistWalkSpeed = 1.0
ChemistSpeed = 1.0
ChemistWalkSpeed = 1.0
ShowRV = false
ShowMotelRoom = true
ShowSewerOffice = true
ShowChemicalPlant = false
UndergroundWaitSpots = true
DebugLog = false
PayFromBank = false
BotanistPriorityOrder = "Drying,MushroomSpawn,AddSoil,Additive,Sowing,Watering,Harvest,MushroomMist,MushroomHarvest"
ChemistPriorityOrder = "ChemistryStation,LabOven,Cauldron,MixingStation"
WatchdogEnabled = true
WatchdogThresholdSec = 30
AutoResetMaxRetries = 3
GhostMode = false
WorkPrioritiesEnabled = false
GlobalSlotsPerTrip = 1
WorkerSlotsPerTrip = ""
CapacityCustomEnabled = false
MaxBotanistAssigns = 8
MaxChemistStations = 4
MaxCleanerBins = 6
MaxPackagerStations = 3
MaxPackagerRoutes = 5
CapacityMigrationDone = true
MaxStationsPerWorker = 5
MaxRoutesPerPackager = 5
HiredEmployees = ""
PlantsAlwaysGrow = false

[DooDesch]
Language = "auto"

[HomeBrew]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TimeMultiplier = 1.0
WorkersWalk = true
WorkerMessages = true
SupplierStash = "BehindFireStation"
HandsOn = true

[Polyfill]
Enabled = true
DryRun = false
HelpHarmonyFind = true
ShareFindings = true
ShareFindingsAnswered = true
ShareFindingsAsked = 1
DisabledFixes = ""
ShareInstallation = "b6d9c67d8f7f44c199082a9ee4867b08"

[InstantDeliveryMod]
Enabled = true
ModeOptions = "Instant, Divide, Multiply, Disabled"
Mode = "Instant"
InstantArrivalSeconds = 5
DivideBy = 4.0
MultiplyBy = 2.0
VerboseLogging = false

[PelicanKey]
Enabled = true
EmployeeCapacity = 30
TreeColour = "#ED61A3"
BudColour = "#FFB8D1"
PlantBudColoursSwapped = true
WindmillLightColour = "#FF00A1"
IslandLampColour = "#FFDB99"

[Backpack]
ToggleKey = "B"

[DealerOS]
Language = "auto"
TranslateGameNames = false
UiScale = 0.0
SearchBudgetMs = 6
MaxResults = 25
GuideAlwaysVisible = false
StationPanel = true
PhoneSize = 0.0
ProductQuality = 2
MenuPosition = ""
GuidePosition = ""
StationPanelPosition = ""
LastTab = 7
UseXUnityTranslations = true
ColorEditors = ""
MeetupGuests = true
MeetupWait = 60

[NocterisMods]
CheckForUpdates = true
IgnoredVersions = ""

[DealerPlus]
Enabled = true
DebugLog = false
MaxCustomersPerDealer = 10
HideVanillaDealersIcon = true
RemoteCashCollect = true
RemoteInventoryEdit = true
ClassicColors = false
DealerXpBonus = true
TextLowStock = true
TextIdleDealer = true
TextIdleHours = 12
TextBigCash = true
TextBigCashAmount = 10000
TextCashRun = true
DeadDropPinsMap = true
DeadDropPinsCompass = true
DeadDropPinsMapAll = true
DeadDropPinsCompassAll = false
Language = "EN"

[GrowLightColors]
Language = "auto"
Enabled = true
AllLights = true
PhoneApp = true
Range = 4.0
Rainbow = true
RainbowSpeed = 6.0
DiscoBpm = 120.0
Editors = ""
OpenSections = "rooms,placed,others,grow,homes,businesses"

[NetEye]
Enabled = true
DebugLog = false
FeedWidth = 640
FeedHeight = 480
FeedFps = 15
PanStepDeg = 5.0
TiltStepDeg = 5.0
SnapshotIntervalSec = 300
LandscapeMode = true
LandscapeScale = 1.600000023841858
DashboardColumns = 3
VanillaPlacement = true
AnimateWatchedNpcs = true

[Reflash_01_Main]
ReplaceVanillaApps = false
Companion = true
CompanionPort = 6180
Relay = false
RelayUrl = "wss://relay.doodesch.de/"

[CeilingLEDs]
MaximumNearbyRoomLights = 4
StripGlow = 2.5

[RVRepairVan_01_Main]
Enabled = true
RepairPrice = 1500
QuestMode = "Questline"
BasePriceNoReferral = 50000
BasePriceWithReferral = 10000
MinSampleDiscount = 100
MaxSampleDiscount = 500
UpgradesEnabled = true
PriceGutInterior = 2500
PriceWorkshopFloor = 7500
PriceCrewQuarters = 15000
PriceLoadingDock = 25000
PriceEngine = 10000
CrewSize = 3
BuildGridExtraTiles = 200
InstantRepair = false
RepairTakesADay = false
BatteryBreakdowns = true
PriceInteriorBed = 450
PriceInteriorKitchen = 400
PriceInteriorUpperCabinets = 300
PriceInteriorLowerCabinets = 350
PriceInteriorBedroomWall = 250
PriceInteriorCabWall = 250
PriceInteriorBedsideTable = 150
PriceInteriorDecor = 350

["Schedule I 24/7_01_Workers"]
EmployeesAtEndOfDay = true
BotanistWateringAfter4AM = true

["Schedule I 24/7_02_Plants"]
PlantGrowthAtEndOfDay = true
ProtectWaterDuringFrozenGrowth = true

["Schedule I 24/7_03_Laundering"]
LaunderingProgressAfter4AM = true
AutoLaunderBusinessCap = 0.0
MinimumCashReserve = 0.0
EnableAutoLaunderTransactions = false

["Schedule I 24/7_04_Advanced"]
SecondsPerPlantMinute = 60.0
AfterHoursGrowthMultiplier = 1.0499999523162842
NormalizedGrowthPerMinute = 0.009999999776482582
RealSecondsPerGameMinute = 1.0
Diagnostics = false

[SmartChemist]
Enabled = true
SupplyRackNameContains = ""
MaxPerTrip = 20
CheckIntervalSeconds = 2.0
FillProductSlot = false
RequireSupplyRack = true
MinPerTrip = 5
FillMixingStations = true
FillChemistryStations = true
FillCauldrons = true
FillLabOvens = false
Debug = false

[WarehousePlus]
AlwaysOpen = false
OpenTime = 1800
CloseTime = 600
RequiredRank = "Hoodlum"
RequiredTier = 5

[Chassis]
BaseInterior = true
SpeedUnit = "kmh"
SpeedSteering = true
StartInFirstPerson = false
HeadFollowsView = true
HandReachesForSwitches = true
Reflections = 1
MirrorShowsOwnCar = false
Mirrors = 2
GloveboxOwnStorage = true
IndicatorLeftKey = "LeftArrow"
IndicatorLeftButton = ""
IndicatorRightKey = "RightArrow"
IndicatorRightButton = ""
FirstPersonKey = "V"
FirstPersonButton = ""
IgnitionKey = "I"
IgnitionButton = ""

[MarcosBodyshop]
Price_paint_factory = 100
Price_paint_metallic = 250
Price_paint_matte = 250
Price_paint_chrome = 375
Price_xenon = 375
Price_neon = 375
Price_neon_sides = 125
Price_horn = 150
Price_tint = 250
Price_rims = 250
Price_smoke = 125
Price_engine_1 = 625
Price_engine_2 = 1575
Price_engine_3 = 3125
Price_brakes_1 = 625
Price_brakes_2 = 1575
Price_brakes_3 = 3125
Price_transmission_1 = 625
Price_transmission_2 = 1575
Price_transmission_3 = 3125
Price_suspension_1 = 625
Price_suspension_2 = 1250
Price_suspension_3 = 2200
Price_suspension_4 = 3125
Price_turbo = 4700
Price_tyres_drift = 950
Price_bodyshop_tyres_grip = 950
Price_bodyshop_steering_1 = 950
Price_bodyshop_steering_2 = 2200
Price_bodyshop_weight_1 = 1250
Price_bodyshop_weight_2 = 3125
Price_bodyshop_nitro = 6250
Price_bodyshop_trunk_1 = 1250
Price_bodyshop_trunk_2 = 2500
Price_bodyshop_trunk_3 = 4375
NitroKey = "LeftControl"
NitroBoost = 1.5
NitroSeconds = 8.0
NitroRechargeSeconds = 90.0

[SerenaFlats_Travel]
travel_takes_time = true
travel_default = 60
travel_onfoot = 90
travel_shitbox = 60
travel_veeper = 55
travel_dinkler = 50
travel_bruiser = 50
travel_hotbox = 50
travel_hounddog = 45
travel_cheetah = 40
travel_rv = 20

[BodyArmor]
Enabled = true
LightArmorPrice = 5000.0
MediumArmorPrice = 10000.0
AssaultArmorPrice = 20000.0
HeavyArmorPrice = 30000.0
LightArmorHP = 50.0
MediumArmorHP = 100.0
AssaultArmorHP = 175.0
HeavyArmorHP = 250.0
DamageAbsorptionPercent = 100.0
SellAtArmsDealer = true
HideShirtUnderArmor = false
HudPosition = "BottomCenter"
HudOpacityPercent = 90.0
SoundVolumePercent = 100.0
ShowHudOnlyWhenDamaged = false

["Messages+_1General"]
01_Language = "Auto"

["Messages+_2Appearance"]
29_Design = "Modern"
30_DarkMode = false
31_AccentColor = "#36B1FF"
32_BubbleOwnColor = "default"
33_BubbleContactColor = "default"
34_CompactView = false
35_FontSize = 100

["Messages+_3Tabs"]
40_TabCustomers = true
41_TabDealers = true
42_TabSuppliers = true
43_TabOther = true
44_TabUnread = true
45_TabOffers = true
46_TabArchive = true
47_TabMarked = true

["Messages+_4Features"]
50_Search = true
51_Pins = true
52_Archive = true
53_Mute = true
54_History = true
55_DealsButton = true
56_MarkAllButton = true
57_ColorTags = true
58_SortOrder = "Newest"

["Messages+_5TimeArchive"]
10_Timestamps = "Auto"
20_AutoArchiveDeals = false
21_AutoArchiveHours = 24

["Messages+_9Advanced"]
99_DebugLog = false

[CityCats]
VolumeMeow = 1.0
VolumeHiss = 1.0
VolumePurr = 1.0
VolumeHmm = 1.0
DumpsterDefenderHelp = true
ShowCollar = true
ShowFP = false
ShowCatIds = false
AllowClientsModifySharedCats = false
KeyPet = "E"
KeyFollow = "F"
KeyReturnHome = "R"
KeyChangeName = "N"

[CityCatsSpawn]
Cat00 = true
Cat01 = true
Cat02 = true
Cat03 = true
Cat04 = true
Cat05 = true
Cat06 = true
Cat07 = true
Cat08 = true
Cat09 = true
Cat10 = true
Cat11 = true
Cat12 = true
Cat13 = true
Cat14 = true
Cat15 = true
Cat16 = true
Cat17 = true
Cat18 = true
Cat19 = true
Cat20 = true
Cat21 = true
Cat22 = true
Cat23 = true
Cat24 = true
Cat25 = true
Cat26 = true
Cat27 = true
Cat28 = true
Cat29 = true
Cat30 = true
Cat31 = true
Cat32 = true
Cat33 = true
Cat34 = true
Cat35 = true

[QuickInventoryQoL]
Enabled = true
ShowButtons = true
TakeAllKey = "R"
SortKey = "Backslash"
OverflowToSchedule1PlusBackpack = true
MaxCashPerSlot = 10000.0

[BrandIt]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
BonusMultiplier = 1.0
FanTexts = true

[BlowDart]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0
TripLength = 1.0
ProductEffects = true
SwitchDoseKey = "R"
AttachmentsKey = "G"
AttachmentsKeyMoved = true
SwitchDoseButton = "dpad/right"
AttachmentsButton = "dpad/up"

[Arsenal]
DevKeys = false
UseKey = "E"
PriceMultiplier = 1.0

[ArsenalController]
InteractButton = "buttonWest"
WorkbenchButton = "buttonNorth"

[RevLaunderingManager]
DailyLimit = 25000
Goal = 500000
AutoEnabled = false
BankTarget = true
GameDay = 11
SpentToday = 0

[CustomLoadingScreens]
Enabled = true
IncludeVanillaImages = false
EnableCustomMessages = true

[MemoryLeakFix]
InvasiveMemoryCleaning = false

[Mules]
VerboseLogging = false
CarrySlots = 8
WalkSpeedMultiplier = 1.25
LoyaltySpeedScale = 0.33000001311302185
LoyaltyPaidDelta = 0.10000000149011612
LoyaltyUnpaidDelta = -0.20000000298023224
FishNetTickRate = 30
DifficultyMode = "Balanced"
MultiplayerGuard = true
TextsEnabled = true
HoneymoonTrips = 30

[MyPhone]
Enabled = true
Debug = false
Clock12h = false
Language = "EN"

[ParkingSpots]
Enabled = true
ReturnOnSleep = true
ReturnOnLoad = true
SetHomeKey = "F11"
CallHomeKey = "F8"
SpotRange = 25.0
ValetFee = 100.0

[SimpleLabels_01_General]
"Show input" = true
"Auto focus input" = true

[SimpleLabels_02_Clipboard]
"Show routes" = true
"Show stations" = true
"Show stations output" = true

[SimpleLabels_03_ColorPicker]
"Auto-detect Colors from Stored Items" = false
"Color 1" = "#4C73A6"
"Color 2" = "#669959"
"Color 3" = "#B28C4C"
"Color 4" = "#A66666"
"Color 5" = "#665999"
"Color 6" = "#8C9999"
"Color 7" = "#4CA68C"
"Color 8" = "#CCB280"
"Color 9" = "#FFFFFF"

[SimpleLabels_04_ColorPicker]
"Color 1" = "#D9D94C"
"Color 2" = "#4CB24C"
"Color 3" = "#CC6633"
"Color 4" = "#994C99"
"Color 5" = "#4C80B2"
"Color 6" = "#BFBFBF"
"Color 7" = "#334066"
"Color 8" = "#804C33"
"Color 9" = "#000000"

[SimpleLabels_05_Label]
"Default size (1 - 30)" = 1
"Default color" = "#FFFFFF"

[SimpleLabels_06_Font]
"Default color" = "#000000"

[SimpleLabels_07_Debug]
"Show console debug" = false

[BodyArmor_01_General]
01_Enabled = true
02_SellAtArmsDealer = true
03_DamageAbsorptionPercent = 100.0
04_HeavyAutoEquipHelmet = true
05_HideShirtUnderArmor = false

[BodyArmor_02_Prices]
01_LightArmorPrice = 5000.0
02_MediumArmorPrice = 10000.0
03_AssaultArmorPrice = 20000.0
04_HeavyArmorPrice = 30000.0

[BodyArmor_03_Health]
01_LightArmorHP = 50.0
02_MediumArmorHP = 100.0
03_AssaultArmorHP = 175.0
04_HeavyArmorHP = 250.0

[BodyArmor_04_HudAudio]
01_HudPosition = "BottomCenter"
02_HudOpacityPercent = 90.0
03_ShowHudOnlyWhenDamaged = false
04_SoundVolumePercent = 100.0

[Minimap]
Enabled = true
Corner = "BottomRight"
Shape = "Round"
Size = 220
NorthUp = false
ShowNpcs = false
Opacity = 0.8999999761581421
Zoom = 1.0
ToggleKey = "N"
ZoomInKey = "Equals"
ZoomOutKey = "Minus"
Shown = true
PinKey = "P"
BigMapKey = "L"
ShowPins = true
ShowDealers = true
ShowCustomers = true
ShowPlayers = true
ShowQuests = true
ShowFriendPins = true
ShareMyPins = false
ShowOffHint = true

[Based]
IdleAnimations = true
StaffChatter = "normal"

["MiniMap Plus_1Look"]
Enabled = true
Shape = 0
SizePercent = 165
OffsetX = 10
OffsetY = 7
OpacityPercent = 100
Corner = 0
CompassRing = true
Theme = 0
Language = "AUTO"

["MiniMap Plus_2Motion"]
RotateMap = true
VehicleAxis = true
ViewRange = 70
SpeedZoom = true
SpeedZoomPercent = 60
SmoothnessPercent = 100

["MiniMap Plus_3Keys"]
ZoomIn = "PageUp"
ZoomOut = "PageDown"
Peek = "End"
Toggle = "Home"
MapReplacesPhone = true

["MiniMap Plus_9Advanced"]
DebugLog = false
TipsShown = true
MoveHintShown = true
PositionCustom = true

["MiniMap Plus_6Colors"]
Properties = ""
Businesses = ""
Quests = ""
DeadDrops = ""
Suppliers = ""
Camp = ""
Police = ""
Dealers = ""
PotentialCustomers = ""
Waypoints = ""

["MiniMap Plus_4Layers"]
Properties = true
CoopPlayers = true
Vehicles = true
Deals = 2
DealerDeals = false
Quests = 1
LockedCustomers = 2
CustomerStatus = false
Dealers = true
RecruitableDealers = true
Suppliers = true
DeadDrops = 2
GroupCamp = true
Police = 0
Deliveries = true
CartelOrder = true
CartelInfluence = true
Pins = true
PlaceNames = 1
EdgeMarkers = true
Clustering = true

["MiniMap Plus_5Hud"]
InfoLine = true
Clock24h = false
InfoWeather = true
InfoRegion = true
HealthDisplay = 1
WantedEffect = true
LastSeenMarker = false
CurfewDisplay = true
CurfewRing = true
Messages = true
MessageSize = 100
InfoSize = 100

["MiniMap Plus_7Navigation"]
NavigateWaypoints = true
AutoNavDeals = false
AutoNavMinutes = 120
MaxRoutes = 3
CheckpointWarning = true
NavCard = true
ArriveEnd = true
EscapeRoute = true
EscapeFromLevel = 2
NavCardSize = 100

[SmartStorage]
Enabled = true
DefaultStorageAccess = true
EnableBotanist = true
EnableChemist = true
RecipeAwareChemistry = true
AutoFilterChemistrySlots = true
ChemistryRequirePositiveFilter = true
ChemistryFilterRefreshSeconds = 1.0
EnablePackager = true
PackagingProductAutoFillMode = "FilteredOnly"
BrickPressProductAutoFillMode = "FilteredOnly"
PreferVanillaSupply = true
ChainAwareMixers = true
AutoFillLabOvens = true
LabOvenCookableOnly = true
AllowDeliveryVehicleAccess = true
PreferDeliveryVehicles = true
EnableChainMover = true
ChainMoveDelaySeconds = 3.0
SearchIntervalSeconds = 0.75
Language = "auto"
DebugLogging = false
'@

$files['ScheduleUnderground.cfg'] = @'
[CashPayments]
Enabled = true

[Health]
Enabled = true
BandagesEnabled = true
AdrenalineEnabled = true
SmartwatchEnabled = true
KnockoutEnabled = true
ShowHealthBar = true
HpTextSize = 16
WatchHpPosition = "Overlay"
WatchViewMode = "Hold"
WatchTimeFormat = "24h"
'@

# 3. Back up and write (UTF-8, no BOM, LF line endings, same as MelonLoader)
$userData = Join-Path $game 'UserData'
New-Item -ItemType Directory -Path $userData -Force | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$utf8 = New-Object System.Text.UTF8Encoding($false)
foreach ($name in $files.Keys) {
    $path = Join-Path $userData $name
    if (Test-Path $path) { Copy-Item $path "$path.bak-$stamp" }
    $text = ($files[$name] -replace "`r`n", "`n") + "`n"
    [IO.File]::WriteAllText($path, $text, $utf8)
    Write-Host "Wrote $path"
}
Write-Host ''
Write-Host "Done. Old files were saved as *.bak-$stamp in $userData" -ForegroundColor Green
Write-Host 'Start the game once so MelonLoader fills in any missing settings.'
