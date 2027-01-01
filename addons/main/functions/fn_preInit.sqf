// Settings and shared starting values, on every machine.
HS_tab = "Tools"; HS_pick = ""; HS_filling = false;
private _add = {
    params ["_name", "_type", "_title", "_tip", "_value", ["_group", "Building"]];
    ["HS_" + _name, _type, [_title, _tip], ["Homestead", _group], _value, 1] call CBA_fnc_addSetting;
};
["limit", "SLIDER", "Piece limit (0 = unlimited)", "The most Homestead objects the server allows. Very big bases cost performance.", [0, 5000, 0, 0]] call _add;
["enemyDistance", "SLIDER", "Distance from enemy bases (m)", "In Antistasi, nothing can be built closer than this to an enemy-held base. 0 switches the rule off.", [0, 1000, 150, 0]] call _add;
["refund", "SLIDER", "Materials back when dismantling", "Share of the materials you get back.", [0, 1, 0.5, 0, true]] call _add;
["saveBases", "CHECKBOX", "Save bases", "Keeps bases between restarts, separately for each Antistasi campaign.", true] call _add;
["storeRange", "SLIDER", "Crate range (m)", "Crafting and building also use what is in storage crates and unlocked vehicles this close to you.", [0, 100, 25, 0], "Crafting"] call _add;
["cost", "SLIDER", "Cost multiplier", "Multiplies the materials every recipe needs.", [0.25, 5, 1, 2], "Crafting"] call _add;
["treeLogs", "SLIDER", "Logs per tree", "", [1, 20, 3, 0], "Crafting"] call _add;
["treeHits", "SLIDER", "Axe swings per tree", "", [1, 20, 4, 0], "Crafting"] call _add;
["wreckUses", "SLIDER", "Times a wreck can be salvaged", "", [1, 20, 3, 0], "Crafting"] call _add;
["shop", "CHECKBOX", "Sell materials for Antistasi money", "Useful on maps with few trees.", true, "Crafting"] call _add;
["shopPrice", "SLIDER", "Shop price multiplier", "", [0.1, 10, 1, 1], "Crafting"] call _add;
["powerRange", "SLIDER", "Generator range (m)", "Lights this close to a running generator have power.", [10, 500, 60, 0], "Power"] call _add;
["canHours", "SLIDER", "Hours one fuel can lasts", "", [0.1, 24, 2, 1], "Power"] call _add;

// Lamps are kept on every machine, because switching a lamp only changes what that machine sees.
HS_lamps = [];
HS_lights = [];     // [lamp, its light] on this machine
if (isServer) then { HS_pieces = []; HS_dirty = false };
HS_busy = false;
HS_nextSwing = 0;
HS_swinging = { ((toLower gestureState _this) find "hs_swing") == 0 || { toLower gestureState _this in ["hs_hammer", "hs_hammerwalk"] } }; // is this person swinging an axe or a hammer?
HS_ghosting = false;
HS_ghost = objNull;
HS_lockable = [];   // everything a code lock fits on
HS_locks = [];      // [thing, its lock models, locked?, how far open] on this machine
if (hasInterface) then {
    HS_payments = createHashMap;
    ["Homestead", "HS_menu", ["Open the Homestead menu", "Craft parts and place them"], { ["open"] call HS_fnc_menu; true }, {}, [35, [true, false, false]]] call CBA_fnc_addKeybind; // Shift+H
};
