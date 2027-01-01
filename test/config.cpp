// Test-only addon. Not part of the mod.
class CfgPatches
{
    class HS_Test { requiredVersion = 2.14; requiredAddons[] = {"HS_Main"}; units[] = {}; weapons[] = {}; };
};
class Extended_PostInit_EventHandlers
{
    class HS_Test
    {
        serverInit = "if (isClass (configFile >> 'HS_Part_big')) then { [] execVM '\hs_test\big.sqf' }; if (isClass (configFile >> 'HS_Part_campaign')) then { [] execVM '\hs_test\campaign.sqf' }; if (isClass (configFile >> 'HS_Part_world')) then { [] execVM '\hs_test\world.sqf' }; if (isClass (configFile >> 'HS_Part_trees')) then { [] execVM '\hs_test\trees.sqf' }; if (isClass (configFile >> 'HS_Part_ai')) then { [] execVM '\hs_test\ai.sqf' }; if (isClass (configFile >> 'HS_Part_antistasi')) then { [] execVM '\hs_test\antistasi.sqf' }";
        clientInit = "if (hasInterface && { !isServer } && { isClass (configFile >> 'HS_Part_big') }) then { [] execVM '\hs_test\big.sqf' }; if (hasInterface && { isClass (configFile >> 'HS_Part_campaign') }) then { [] execVM '\hs_test\campaign.sqf' }; if (hasInterface && { isClass (configFile >> 'HS_Part_player') || { isClass (configFile >> 'HS_Part_single') } }) then { [] execVM (if (isText (configFile >> 'HS_script')) then { '\hs_test\' + getText (configFile >> 'HS_script') + '.sqf' } else { if (isClass (configFile >> 'HS_Quick')) then { '\hs_test\quick.sqf' } else { '\hs_test\player.sqf' } }) }";
    };
};
class CfgMissions
{
    class MPMissions
    {
        class HS_Test { briefingName = "Homestead test"; directory = "hs_test\HS_Test.Stratis"; };
    };
};

class HS_TestSheet { idd = -1; class controlsBackground {}; class controls {}; };
