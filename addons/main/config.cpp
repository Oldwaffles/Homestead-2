#define DATA(x) \hs\main\data\x
#define QDATA(x) QUOTE_(DATA(x))
#define QUOTE_(x) #x
// names are glued together in macros of their own: the game leaves ## in the text when it is used inside another macro's brackets
#define CA(x) \hs\main\data\x##_ca.paa
#define KITNAME(x) HS_Kit_##x
#define THINGNAME(x) HS_##x

class CfgPatches
{
    class HS_Main
    {
        name = "Homestead";
        author = "Matt";
        requiredVersion = 2.14;
        requiredAddons[] = {"A3_Data_F_AoW_Loadorder", "cba_main", "cba_jr", "cba_settings", "cba_keybinding", "cba_xeh"};
        units[] = {"HS_Foundation", "HS_Floor", "HS_Wall", "HS_Doorway", "HS_Door", "HS_Roof", "HS_Palisade", "HS_Gate", "HS_Workbench", "HS_Crate", "HS_Generator", "HS_Floodlight", "HS_Lantern", "HS_Table", "HS_Chair"};
        weapons[] = {"HS_Axe", "HS_Hammer", "HS_Log", "HS_Plank", "HS_Nails", "HS_Scrap", "HS_Parts", "HS_Can_Empty", "HS_Can_Full", "HS_CodeLock",
            "HS_Kit_Foundation", "HS_Kit_Floor", "HS_Kit_Roof", "HS_Kit_Wall", "HS_Kit_Doorway", "HS_Kit_Door", "HS_Kit_Palisade", "HS_Kit_Gate", "HS_Kit_Workbench", "HS_Kit_Crate", "HS_Kit_Generator", "HS_Kit_Floodlight", "HS_Kit_Lantern", "HS_Kit_Table", "HS_Kit_Chair"};
    };
};

class CfgFunctions
{
    class HS
    {
        class main
        {
            file = "\hs\main\functions";
            class preInit {};
            class serverInit {};
            class clientInit {};
            class actions {};
            class allowed {};
            class buildCheck {};
            class boxes {};
            class chop {};
            class code {};
            class consume {};
            class dismantle {};
            class give {};
            class have {};
            class lampTick {};
            class light {};
            class lockTick {};
            class load {};
            class lock {};
            class menu {};
            class menuFill {};
            class menuName {};
            class menuShow {};
            class pay {};
            class place {};
            class placeRequest {};
            class powerTick {};
            class register {};
            class salvage {};
            class save {};
            class snap {};
            class store {};
            class swing {};
            class treeAt {};
            class unstore {};
        };
    };
};

class Extended_PreInit_EventHandlers
{
    class HS_Main { init = "call HS_fnc_preInit"; };
};
class Extended_PostInit_EventHandlers
{
    class HS_Main
    {
        serverInit = "call HS_fnc_serverInit";
        clientInit = "call HS_fnc_clientInit";
    };
};
#define REG(c) class c { class HS_Main { init = "(_this select 0) call HS_fnc_register"; }; }
class Extended_Init_EventHandlers
{
    REG(HS_Piece);
    REG(HS_Crate);
    REG(HS_Generator);
    REG(HS_Floodlight);
    REG(HS_Lantern);
    REG(HS_Table);
    REG(HS_Chair);
};
class Extended_Killed_EventHandlers
{
    class HS_Piece { class HS_Main { killed = "if (isServer) then { ['HS_broken', [_this select 0]] call CBA_fnc_localEvent }"; }; };
};

class CfgEditorCategories { class HS_Cat { displayName = "Homestead"; }; };
class CfgEditorSubcategories
{
    class HS_Build { displayName = "Building pieces"; };
    class HS_Deco { displayName = "Furniture and stations"; };
};

class CfgGesturesMale
{
    class BlendAnims
    {
        HS_finger[] = {"RightHandIndex1", 1, "RightHandIndex2", 1, "RightHandIndex3", 1}; // the trigger finger: round the handle
        HS_leftArm[] = {"RightHandIndex1", 1, "RightHandIndex2", 1, "RightHandIndex3", 1, "LeftShoulder", 1, "LeftArm", 1, "LeftArmRoll", 1, "LeftForeArm", 1, "LeftForeArmRoll", 1, "LeftHand", 1, "LeftHandThumb1", 1, "LeftHandThumb2", 1, "LeftHandThumb3", 1, "LeftHandIndex1", 1, "LeftHandIndex2", 1, "LeftHandIndex3", 1, "LeftHandMiddle1", 1, "LeftHandMiddle2", 1, "LeftHandMiddle3", 1, "LeftHandRing1", 1, "LeftHandRing2", 1, "LeftHandRing3", 1, "LeftHandPinky1", 1, "LeftHandPinky2", 1, "LeftHandPinky3", 1, "LeftHandRing", 1};
    };
    class Default;
    class States
    {
        class HS_Swing: Default // the whole body: when you stand still
        {
            file = "\hs\main\data\hs_swing.rtm";
            speed = -1.30; looped = 0; mask = "BodyFullReal";
            rightHandIKCurve[] = {0}; leftHandIKCurve[] = {0};
            disableWeapons = 1; enableOptics = 0; canPullTrigger = 0; showHandGun = 1;
            hs_lands = 0.62; // seconds until the edge is in the wood
        };
        class HS_SwingWalk: HS_Swing // above the hips only: when you walk or crouch
        {
            file = "\hs\main\data\hs_swing_walk.rtm";
            mask = "handsWeapon";
        };
        class HS_Hammer: HS_Swing // one blow on a nail
        {
            file = "\hs\main\data\hs_hammer.rtm";
            speed = -0.90; hs_lands = 0.43;
        };
        class HS_HammerWalk: HS_Hammer
        {
            file = "\hs\main\data\hs_hammer_walk.rtm";
            mask = "handsWeapon";
        };
        class HS_HammerHold: HS_Hammer // the left arm hangs for as long as the hammer is in the hand
        {
            file = "\hs\main\data\hs_hammer_hold.rtm";
            speed = -1; looped = 1; mask = "HS_leftArm"; hs_lands = 0; disableWeapons = 0; enableOptics = 1;
        };
        class HS_AxeHold: HS_HammerHold // only the finger: both hands are on the axe already
        {
            mask = "HS_finger";
        };
    };
};

class CfgSounds
{
    sounds[] = {};
    class HS_DoorOpen { name = ""; sound[] = {"A3\Sounds_F\structures\doors\OldWoodDoors\OldWoodDoorsSqueak_2.wss", 1.2, 1, 40}; titles[] = {}; };
    class HS_Hum { name = ""; sound[] = {"\hs\main\data\hs_hum.wav", 1.2, 1, 70}; titles[] = {}; };
    class HS_DoorClose { name = ""; sound[] = {"A3\Sounds_F\structures\doors\OldWoodDoors\OldWoodDoorsSlam.wss", 1.2, 1, 50}; titles[] = {}; };
};

// Everything that can be put down. hs_kind decides how it snaps, hs_half is half its length, hs_kit is the item it comes from.
class CBA_Extended_EventHandlers_base;
// without this, buildings and small props never tell the mod that they exist
// one repaintable slot per material, in this order everywhere. Without the default textures the game draws nothing.
#define SURFACES hiddenSelections[] = {"t_wood1", "t_wood2", "t_bark", "t_felt", "t_iron"}; hiddenSelectionsTextures[] = {"hs\main\data\wood1_co.paa", "hs\main\data\wood2_co.paa", "hs\main\data\bark_co.paa", "hs\main\data\felt_co.paa", "hs\main\data\iron_co.paa"};
#define REPORTS class EventHandlers { class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers_base {}; };
// hs_lockAt: where a code lock sits: x, height, y in front and (for doors) y behind. hs_lockBone is the part that swings, round x = hs_lockHinge.
class CfgVehicles
{
    class House_F;
    class HS_Piece: House_F
    {
        scope = 0;
        scopeCurator = 0;
        author = "Matt";
        editorCategory = "HS_Cat";
        editorSubcategory = "HS_Build";
        vehicleClass = "Structures";
        mapSize = 4;
        icon = "iconObject_1x1";
        cost = 100;
        armor = 250;
        destrType = "DestructBuilding";
        class DestructionEffects {};
        REPORTS
        SURFACES
        hs_kind = "";
        hs_half = 2;
        hs_reach = 6;
        hs_kit = "";
    };
#define PIECE(cls, title, mdl, kind) class HS_##cls: HS_Piece { scope = 2; scopeCurator = 2; displayName = title; model = QDATA(mdl.p3d); editorPreview = QUOTE_(CA(mdl)); hs_kind = kind; hs_kit = QUOTE_(KITNAME(cls));
    PIECE(Foundation,"Wooden Foundation",hs_foundation,"floor") };
    PIECE(Floor,"Wooden Floor",hs_floor,"floor") };
    PIECE(Roof,"Flat Roof",hs_roof,"floor") };
    PIECE(Wall,"Wooden Wall",hs_wall,"wall") };
    PIECE(Doorway,"Wooden Doorway",hs_doorway,"wall") };
    PIECE(Door,"Wooden Door",hs_door,"door")
        hs_opens = 1; armor = 150;
        hs_lockAt[] = {0.46, 1.22, -0.02, 0.06}; hs_lockBone = "door"; hs_lockHinge = -0.6;
        class AnimationSources { class Door_1_source { source = "user"; initPhase = 0; animPeriod = 0.9; sound = ""; }; };
    };
    PIECE(Palisade,"Perimeter Wall",hs_palisade,"fence") armor = 350; };
    PIECE(Gate,"Double Truck Gate",hs_gate,"fence")
        hs_lockAt[] = {0.25, 1.3, -0.08, 0.09}; hs_lockBone = "leaf_r"; hs_lockHinge = 3.75;
        hs_opens = 1; hs_half = 3.9; hs_reach = 9; mapSize = 8; armor = 350;
        class AnimationSources { class Door_1_source { source = "user"; initPhase = 0; animPeriod = 2; sound = ""; }; };
    };
    PIECE(Workbench,"Workbench",hs_workbench,"deco") editorSubcategory = "HS_Deco"; hs_reach = 4; hs_bench = 1; mapSize = 2; armor = 150; };

    class ReammoBox_F;
    class HS_Crate: ReammoBox_F
    {
        scope = 2; scopeCurator = 2; author = "Matt";
        displayName = "Storage Crate";
        editorCategory = "HS_Cat"; editorSubcategory = "HS_Deco";
        model = QDATA(hs_crate.p3d); editorPreview = QDATA(hs_crate_ca.paa);
        SURFACES
        maximumLoad = 6000;
        transportMaxMagazines = 1000; transportMaxWeapons = 200; transportMaxBackpacks = 100;
        armor = 400;
        destrType = "DestructNo";
        class TransportItems {}; class TransportMagazines {}; class TransportWeapons {}; class TransportBackpacks {};
        hs_kind = "deco"; hs_kit = "HS_Kit_Crate"; hs_reach = 4; hs_store = 1; hs_lockAt[] = {0.19, 0.19, -0.394};
        REPORTS
    };
    // the game's own objects, used where they are
#define DECO(cls, parent, title) class parent; class HS_##cls: parent { scope = 2; scopeCurator = 2; displayName = title; editorCategory = "HS_Cat"; editorSubcategory = "HS_Deco"; hs_kind = "deco"; hs_kit = QUOTE_(KITNAME(cls)); hs_reach = 4; REPORTS
    DECO(Generator,Land_Portable_generator_F,"Generator") hs_power = 1; };
    DECO(Floodlight,Land_PortableLight_single_F,"Floodlight") hs_lamp = 1; };
    DECO(Lantern,Land_Camping_Light_F,"Lantern") hs_lamp = 2; };
    DECO(Table,Land_CampingTable_F,"Table") };
    DECO(Chair,Land_CampingChair_V2_F,"Chair") };
};

class Mode_SemiAuto;
class CfgWeapons
{
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
#define THING(cls, title, what, pic, mdl, weight) class HS_##cls: CBA_MiscItem { scope = 2; author = "Matt"; displayName = title; descriptionShort = what; picture = pic; model = mdl; class ItemInfo: CBA_MiscItem_ItemInfo { mass = weight; }; };
#define ICON(x) QUOTE_(CA(x))
    // the axe lives in the pistol slot and never fires: a click swings it (fn_swing)
    class Pistol_Base_F;
    class HS_Axe: Pistol_Base_F
    {
        scope = 2; author = "Matt"; baseWeapon = "HS_Axe";
        displayName = "Stone Axe"; descriptionShort = "Hold it, look at a tree trunk and click to chop";
        picture = ICON(hs_axe_x); model = QDATA(hs_axe.p3d);
        magazines[] = {}; magazineWell[] = {}; muzzles[] = {"this"}; modes[] = {"Single"};
        class Single: Mode_SemiAuto { displayName = ""; sounds[] = {}; reloadTime = 1; minRange = 0; midRange = 0; maxRange = 0; aiRateOfFire = 999; aiRateOfFireDistance = 1; };
        drySound[] = {"", 1, 1}; reloadMagazineSound[] = {"", 1, 1}; reloadAction = "";
        memoryPointCamera = "eye"; opticsZoomMin = 0.5; opticsZoomInit = 0.75; opticsZoomMax = 1.1; inertia = 0.3; dexterity = 1.7;
        class WeaponSlotsInfo { mass = 20; };
    };
    class HS_Hammer: HS_Axe // in the same slot; picking a piece to build takes it in hand
    {
        baseWeapon = "HS_Hammer";
        displayName = "Claw Hammer"; descriptionShort = "Hold it, look at a frame and click to board it up";
        picture = ICON(hs_hammer_x); model = QDATA(hs_hammer.p3d);
        class WeaponSlotsInfo { mass = 12; };
    };
    THING(Log,"Log","A workbench saws one log into two planks",ICON(hs_log),QDATA(hs_log.p3d),80)
    THING(Plank,"Plank","Used to build almost everything",ICON(hs_planks),QDATA(hs_planks.p3d),25)
    THING(Nails,"Nails","Made from scrap metal at a workbench",ICON(hs_nails),QDATA(hs_nails.p3d),1)
    THING(Scrap,"Scrap Metal","Salvaged from wrecks",ICON(hs_scrap),QDATA(hs_scrap.p3d),15)
    THING(Parts,"Electrical Parts","Sometimes found when salvaging wrecks",ICON(hs_parts),QDATA(hs_parts.p3d),5)
    THING(Can_Empty,"Fuel Can (empty)","Fill it at a vehicle or fuel pump",ICON(hs_can),QDATA(hs_can.p3d),15)
    THING(Can_Full,"Fuel Can (full)","Pour it into a generator",ICON(hs_can),QDATA(hs_can.p3d),80)
    THING(CodeLock,"Code Lock","Look at a door, gate or crate and choose Fit Code Lock",ICON(hs_codelock),QDATA(hs_codelock.p3d),8)
#define KIT(cls, title, pic, weight) class HS_Kit_##cls: CBA_MiscItem { scope = 2; author = "Matt"; displayName = title; descriptionShort = "Open the Homestead menu to place it"; picture = pic; model = QDATA(hs_kit.p3d); hs_places = QUOTE_(THINGNAME(cls)); class ItemInfo: CBA_MiscItem_ItemInfo { mass = weight; }; };
    KIT(Foundation,"Foundation Kit",ICON(hs_foundation),80)
    KIT(Floor,"Floor Kit",ICON(hs_floor),80)
    KIT(Roof,"Roof Kit",ICON(hs_roof),80)
    KIT(Wall,"Wall Kit",ICON(hs_wall),60)
    KIT(Doorway,"Doorway Kit",ICON(hs_doorway),60)
    KIT(Door,"Door Kit",ICON(hs_door),25)
    KIT(Palisade,"Perimeter Wall Kit",ICON(hs_palisade),90)
    KIT(Gate,"Truck Gate Kit",ICON(hs_gate),160)
    KIT(Workbench,"Workbench Kit",ICON(hs_workbench),90)
    KIT(Crate,"Storage Crate Kit",ICON(hs_crate),70)
    KIT(Generator,"Generator Kit",ICON(hs_generator),120)
    KIT(Floodlight,"Floodlight Kit",ICON(hs_floodlight),60)
    KIT(Lantern,"Lantern Kit",ICON(hs_lantern),8)
    KIT(Table,"Table Kit",ICON(hs_table),40)
    KIT(Chair,"Chair Kit",ICON(hs_chair),20)
};

// needs[] = {{item, amount}, ...}; bench = 1 needs a workbench nearby, 0 can be made anywhere, 2 needs a tree or bush nearby
class CfgHomestead
{
    class Recipes
    {
#define MAKE(item, n, b, group_) class item { count = n; bench = b; group = group_;
        MAKE(HS_Axe,1,2,"Tools") needs[] = {}; seconds = 12; note = "Sharp stone and a branch. Stand by a tree or bush."; };
        MAKE(HS_Kit_Workbench,1,0,"Tools") needs[] = {{"HS_Log", 3}}; seconds = 10; };
        MAKE(HS_Plank,2,1,"Materials") needs[] = {{"HS_Log", 1}}; seconds = 2; };
        MAKE(HS_Nails,4,1,"Materials") needs[] = {{"HS_Scrap", 1}}; seconds = 2; };
        MAKE(HS_Kit_Foundation,1,1,"Building") needs[] = {{"HS_Plank", 4}}; seconds = 3; };
        MAKE(HS_Kit_Wall,1,1,"Building") needs[] = {{"HS_Plank", 3}}; seconds = 3; };
        MAKE(HS_Kit_Doorway,1,1,"Building") needs[] = {{"HS_Plank", 3}}; seconds = 3; };
        MAKE(HS_Kit_Door,1,1,"Building") needs[] = {{"HS_Plank", 1}, {"HS_Nails", 1}}; seconds = 3; };
        MAKE(HS_Kit_Floor,1,1,"Building") needs[] = {{"HS_Plank", 4}}; seconds = 3; };
        MAKE(HS_Kit_Roof,1,1,"Building") needs[] = {{"HS_Plank", 4}}; seconds = 3; };
        MAKE(HS_Kit_Palisade,1,1,"Defence") needs[] = {{"HS_Plank", 5}, {"HS_Nails", 2}}; seconds = 4; };
        MAKE(HS_Kit_Gate,1,1,"Defence") needs[] = {{"HS_Plank", 12}, {"HS_Nails", 6}}; seconds = 8; };
        MAKE(HS_CodeLock,1,1,"Defence") needs[] = {{"HS_Scrap", 2}, {"HS_Parts", 1}}; seconds = 4; note = "Look at a door, gate or crate and choose Fit code lock."; };
        MAKE(HS_Kit_Crate,1,1,"Furniture") needs[] = {{"HS_Plank", 4}, {"HS_Nails", 2}}; seconds = 4; };
        MAKE(HS_Kit_Table,1,1,"Furniture") needs[] = {{"HS_Plank", 2}, {"HS_Nails", 1}}; seconds = 3; };
        MAKE(HS_Kit_Chair,1,1,"Furniture") needs[] = {{"HS_Plank", 1}, {"HS_Nails", 1}}; seconds = 3; };
        MAKE(HS_Kit_Generator,1,1,"Power") needs[] = {{"HS_Scrap", 6}, {"HS_Parts", 2}}; seconds = 8; note = "Runs on fuel cans. Powers the floodlights around it."; };
        MAKE(HS_Kit_Floodlight,1,1,"Power") needs[] = {{"HS_Scrap", 2}, {"HS_Parts", 1}}; seconds = 5; note = "Needs a running generator close by."; };
        MAKE(HS_Kit_Lantern,1,1,"Power") needs[] = {{"HS_Scrap", 1}}; seconds = 3; note = "Needs no generator."; };
        MAKE(HS_Can_Empty,1,1,"Power") needs[] = {{"HS_Scrap", 2}}; seconds = 4; note = "Fill it at a vehicle, then pour it into a generator."; };
    };

    // The menu's tabs, top to bottom. A recipe's group is the name of its tab.
    class Tabs
    {
        class Place { title = "Carried"; icon = QDATA(hs_tab_place_ca.paa); };
        class Tools { title = "Tools"; icon = QDATA(hs_tab_tools_ca.paa); };
        class Materials { title = "Materials"; icon = QDATA(hs_tab_materials_ca.paa); };
        class Building { title = "Building"; icon = QDATA(hs_tab_building_ca.paa); };
        class Defence { title = "Defence"; icon = QDATA(hs_tab_defence_ca.paa); };
        class Furniture { title = "Furniture"; icon = QDATA(hs_tab_furniture_ca.paa); };
        class Power { title = "Power"; icon = QDATA(hs_tab_power_ca.paa); };
        class Shop { title = "Shop"; icon = QDATA(hs_tab_shop_ca.paa); };
    };
    // bought with Antistasi money at a workbench
    class Shop
    {
        class HS_Plank { count = 10; price = 300; };
        class HS_Scrap { count = 5; price = 300; };
    };
};

#include "ui.hpp"
