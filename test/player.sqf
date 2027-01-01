// A real player on a private server: chopping, the menu, placing, and pictures.
HS_log = { diag_log text ("HSTEST " + _this) };
HS_check = { params ["_name", "_ok", ["_detail", ""]]; (format ["%1  %2  %3", ["FAIL", "PASS"] select _ok, _name, _detail]) call HS_log };
waitUntil { sleep 0.2; !isNull player && { alive player } && { !isNull findDisplay 46 } && { !isNil "HS_loaded" } && { time > 2 } };
player allowDamage false;
removeAllWeapons player;
removeAllItems player;
player addBackpack "B_Carryall_khk";
clearAllItemsFromBackpack player;
private _wait = { params ["_code", "_max"]; private _l = time + _max; waitUntil { sleep 0.1; (call _code) || { time > _l } }; call _code };
private _n = { params ["_item"]; { _x == _item } count items player };
private _shot = { screenshot (_this + ".png"); sleep 0.6 };
setViewDistance 1200;

// a flat place to build, and a tree
private _f = [];
for "_i" from 1 to 20000 do {
    private _c = [random worldSize, random worldSize, 0];
    if (!surfaceIsWater _c && { "grass" in toLower surfaceType _c || { "soil" in toLower surfaceType _c } || { "dry" in toLower surfaceType _c } } && { (_c isFlatEmpty [14, -1, 0.09, 25, 0, false]) isNotEqualTo [] }) exitWith { _f = _c };
};
private _spot = [["TREE", "SMALL TREE"]] call compile preprocessFileLineNumbers '\hs_test\reach.sqf';
_spot params ["_by", "_way", "_tree"];
player setPosASL _by; player setDir _way;
sleep 2;

// the crude axe comes from the menu
["open"] call HS_fnc_menu;
sleep 0.5;
["the menu opens", !isNull findDisplay 86100] call HS_check;
["go"] call HS_fnc_menu;
["you can make an axe by a tree", [{ handgunWeapon player == "HS_Axe" }, 18] call _wait] call HS_check;
closeDialog 1;
sleep 1;
player selectWeapon "HS_Axe"; sleep 2; player setPosASL _by; player setDir _way; sleep 0.5;
HS_chop = { private _was = HS_nextSwing; waitUntil { [] call HS_fnc_swing; HS_nextSwing != _was || { !alive player } }; sleep 0.95 }; // one swing, as soon as the last one is over
for "_i" from 1 to HS_treeHits do { call HS_chop };
["chopping gives logs", [{ (["HS_Log"] call _n) >= 3 }, 4] call _wait, str (["HS_Log"] call _n)] call HS_check;
["and the tree is felled", damage _tree == 1] call HS_check;
sleep 1;

// workbench: craft, carry, place
player setPosATL _f; player setDir 0;
sleep 1;
private _craft = {
    params ["_what", ["_five", false]];
    closeDialog 1; sleep 0.3; ["show", _what] call HS_fnc_menu; sleep 0.2;
    [["go", "go5"] select _five] call HS_fnc_menu;
};
["HS_Kit_Workbench"] call _craft;
["a workbench kit is made from 3 logs", [{ (["HS_Kit_Workbench"] call _n) == 1 }, 15] call _wait && { (["HS_Log"] call _n) == 0 }] call HS_check;
closeDialog 1;
["HS_Kit_Workbench"] call HS_fnc_place;
sleep 1;
["the preview shows", !isNull HS_ghost && { HS_ghostWhy == "" }, HS_ghostWhy] call HS_check;
"ghost_bench" call _shot;
HS_ghostPut = true;
["the workbench is placed", [{ (nearestObjects [player, ["HS_Workbench"], 10]) findIf { !(_x getVariable ["hs_ghost", false]) } >= 0 }, 4] call _wait] call HS_check;
["the preview goes away when the kits are used up", [{ isNull HS_ghost }, 3] call _wait] call HS_check;
private _bench = (nearestObjects [player, ["HS_Workbench"], 10]) select 0;

// a crate with materials: crafting from it
private _boxAt = AGLToASL (player modelToWorld [2.5, 1, 0]); _boxAt set [2, getTerrainHeightASL _boxAt];
["HS_place", [player, "HS_Crate", "HS_Kit_Crate", _boxAt, [0, 1, 0], [0, 0, 1]]] call CBA_fnc_serverEvent;
["a crate is placed", [{ (player nearEntities ["HS_Crate", 10]) isNotEqualTo [] }, 4] call _wait] call HS_check;
private _box = (player nearEntities ["HS_Crate", 10]) select 0;
{ _box addItemCargoGlobal _x } forEach [["HS_Plank", 60], ["HS_Nails", 30], ["HS_Scrap", 20], ["HS_Parts", 6]];
sleep 1;
["materials in the crate are counted", (([] call HS_fnc_have) getOrDefault ["HS_Plank", 0]) == 60, str ([] call HS_fnc_have)] call HS_check;
["HS_Kit_Foundation"] call _craft;
["crafting uses the crate", [{ (["HS_Kit_Foundation"] call _n) == 1 }, 10] call _wait && { [{ (([] call HS_fnc_have) getOrDefault ["HS_Plank", 0]) == 56 }, 3] call _wait }, str ([] call HS_fnc_have)] call HS_check;
sleep 0.5;
["open"] call HS_fnc_menu; sleep 0.3; closeDialog 1;

closeDialog 1;
["HS_Kit_Wall", true] call _craft;
["five at once", [{ (([] call HS_fnc_have) getOrDefault ["HS_Kit_Wall", 0]) == 5 }, 20] call _wait, str ([] call HS_fnc_have)] call HS_check;
closeDialog 1;
sleep 0.5;

// placing by looking: foundation, then a wall that clicks on
private _site = _f getPos [12, 0];
player setPosATL _site; player setDir 0;
sleep 0.5;
["HS_Kit_Foundation"] call HS_fnc_place;
sleep 0.8; "ghost_floor" call _shot;
HS_ghostPut = true;
[{ isNull HS_ghost }, 3] call _wait;
private _base = objNull;
[{ _base = ((nearestObjects [player, ["HS_Foundation"], 15]) select { !(_x getVariable ["hs_ghost", false]) }) param [0, objNull]; !isNull _base }, 4] call _wait;
["the foundation is placed", !isNull _base] call HS_check;
player setPosASL (_base modelToWorldWorld [0, -4.5, -0.2]); player setDir getDir _base;
sleep 0.4;
["HS_Kit_Wall"] call HS_fnc_place;
sleep 0.8;
["a wall clicks onto the floor while you carry it", HS_ghostSnapped] call HS_check;
["the building hints fit in their box", ctrlTextHeight (uiNamespace getVariable "HS_ghostText") <= (ctrlPosition (uiNamespace getVariable "HS_ghostText")) select 3, str [ctrlTextHeight (uiNamespace getVariable "HS_ghostText"), (ctrlPosition (uiNamespace getVariable "HS_ghostText")) select 3]] call HS_check; "ghost_wall" call _shot;
HS_ghostPut = true;
sleep 1.2;
private _wall = ((nearestObjects [_base, ["HS_Wall"], 4]) select { !(_x getVariable ["hs_ghost", false]) }) param [0, objNull];
["and stays there", !isNull _wall && { abs (((_base worldToModel ASLToAGL getPosWorld _wall) select 0)) in [0, 2] || { ((_base worldToModel ASLToAGL getPosWorld _wall) distance [0, 0, 0]) < 2.05 } }, if (isNull _wall) then { "" } else { str (_base worldToModel ASLToAGL getPosWorld _wall) }] call HS_check;
["more kits: keep going", !isNull HS_ghost] call HS_check;
HS_ghostStop = true; sleep 0.5;
if (!isNull _wall) then { ["HS_dismantle", [player, _wall]] call CBA_fnc_serverEvent };
sleep 1;

// the rest of the scene
private _put = {
    params ["_class", "_off", "_dir"];
    private _d = getDir _base + _dir;
    private _at = _base modelToWorldWorld _off;
    if (count _this > 3) then { _at set [2, getTerrainHeightASL _at] };
    ["HS_place", [player, _class, "HS_Kit_" + (_class select [3]), _at, [sin _d, cos _d, 0], [0, 0, 1]]] call CBA_fnc_serverEvent;
};
{ _x call _put } forEach [
    ["HS_Foundation", [4, 0, 0], 0], ["HS_Doorway", [0, -2, 0], 180], ["HS_Door", [0, -2, 0], 180], ["HS_Wall", [4, -2, 0], 180], ["HS_Wall", [6, 0, 0], 90], ["HS_Wall", [4, 2, 0], 0], ["HS_Wall", [0, 2, 0], 0], ["HS_Wall", [-2, 0, 0], 270],
    ["HS_Roof", [0, 0, 3.2], 0], ["HS_Roof", [4, 0, 3.2], 0],
    ["HS_Table", [3.2, 1.2, 0], 0], ["HS_Chair", [3.2, 0.2, 0], 180], ["HS_Lantern", [3.0, 1.2, 0.82], 0], ["HS_Crate", [5.3, 1.2, 0], 0], ["HS_Workbench", [0, 1.4, 0], 0],
    ["HS_Generator", [7.5, -1, 0], 0, 1], ["HS_Floodlight", [-4, -5, 0], 40, 1],
    ["HS_Gate", [0, -13, 0], 180, 1], ["HS_Palisade", [5.9, -13, 0], 180, 1], ["HS_Palisade", [9.9, -13, 0], 180, 1], ["HS_Palisade", [-5.9, -13, 0], 180, 1], ["HS_Palisade", [-7.9, -11, 0], 270, 1], ["HS_Palisade", [-7.9, -7, 0], 270, 1]
];
sleep 3;
private _find = { (nearestObjects [_base, [_this], 25]) param [0, objNull] };
private _door = "HS_Door" call _find;
private _gen = "HS_Generator" call _find;
private _lamp = "HS_Floodlight" call _find;
["the scene stands", ("HS_Roof" call _find) isNotEqualTo objNull && { !isNull _door } && { !isNull _gen }] call HS_check;
player setPosASL (_base modelToWorldWorld [1.2, -4.6, -0.3]); player setDir (getDir _base + 10);
// meanwhile the player runs at things: nothing, the game's own wall, our wall, our shut door
private _runAt = {
    params ["_what"];
    private _spot = _base modelToWorldWorld [22, 0, 0]; _spot set [2, getTerrainHeightASL _spot];
    private _made = [];
    { private _w = _x createVehicleLocal [0, 0, 0]; _w setDir getDir _base; if (_x select [0, 3] == "HS_") then { _w setPosWorld _spot } else { _w setPosATL ASLToATL _spot }; _made pushBack _w } forEach _what;
    private _dir = getDir _base;
    private _from = _spot getPos [1.6, _dir + 180];
    player setPosATL [_from select 0, _from select 1, 0]; player setDir _dir;
    sleep 0.3;
    private _eh = player addEventHandler ["AnimDone", { player playMoveNow "AmovPercMrunSnonWnonDf" }];
    player switchMove "AmovPercMrunSnonWnonDf"; player playMoveNow "AmovPercMrunSnonWnonDf";
    sleep 3;
    player removeEventHandler ["AnimDone", _eh]; player switchMove "";
    { deleteVehicle _x } forEach _made;
    private _v = (getPosASL player) vectorDiff _spot;
    (_v select 0) * sin _dir + (_v select 1) * cos _dir
};
private _free = [[]] call _runAt;
private _game = [["Land_Mil_WallBig_4m_F"]] call _runAt;
private _wood = [["HS_Wall"]] call _runAt;
private _shut = [["HS_Doorway", "HS_Door"]] call _runAt;
["walls and shut doors stop a running player", _free > 1 && _wood < 0 && _shut < 0, format ["nothing there: %1 m, the game's wall: %2, our wall: %3, our door: %4 (0 is the wall)", _free toFixed 1, _game toFixed 1, _wood toFixed 1, _shut toFixed 1]] call HS_check;
player setPosASL (_base modelToWorldWorld [1.2, -4.6, -0.3]); player setDir (getDir _base + 10);
[[2035, 6, 24, 9, 0]] remoteExec ["setDate", 0]; sleep 1;
private _cam = "camera" camCreate [0, 0, 0];
_cam cameraEffect ["internal", "back"]; showCinemaBorder false; cameraEffectEnableHUD false;
private _aim = { params ["_from", "_to", ["_fov", 0.75]]; _cam camSetPos ASLToAGL (_base modelToWorldWorld _from); _cam camSetTarget ASLToAGL (_base modelToWorldWorld _to); _cam camSetFov _fov; _cam camSetFocus [-1, -1]; _cam camCommit 0; sleep 1.2 };
[[-9, -21, 6], [1.5, -5, 0.8]] call _aim; "base_day" call _shot;
[[-3.5, -8.5, 2.2], [2, 0, 1.4]] call _aim; "hut_front" call _shot;
["open", _door] call HS_fnc_code;
["the door opens", [{ _door animationSourcePhase "Door_1_source" > 0.95 }, 3] call _wait] call HS_check;
["open", "HS_Gate" call _find] call HS_fnc_code; sleep 2.2;
[[0, -21, 2.4], [1, -4, 1.2]] call _aim; "gate_open" call _shot;
[[-1.6, -1.6, 2.2], [4.5, 1.2, 0.6], 0.95] call _aim; "inside" call _shot;
["HS_set", [_gen, "hs_fuel", 1]] call CBA_fnc_serverEvent;
[[2035, 6, 24, 1, 0]] remoteExec ["setDate", 0]; sleep 1;
{ _x switchLight "OFF" } forEach nearestObjects [_base, ["Lamps_base_F", "PowerLines_base_F", "Land_LampAirport_F"], 900]; // only our own lights
[[-9, -19, 5], [1.5, -4, 0.8]] call _aim; sleep 1; "night_off" call _shot;
["HS_set", [_gen, "hs_on", true]] call CBA_fnc_serverEvent;
["the generator lights the floodlight here too", [{ _lamp getVariable ["hs_seen", false] }, 4] call _wait] call HS_check;
sleep 1.5; "night_on" call _shot; (format ["lights here: %1", HS_lights apply { [typeOf (_x select 0), typeOf (_x select 1), (_x select 0) worldToModel (ASLToAGL getPosASL (_x select 1))] }]) call HS_log; [[-13, -9, 3], [2, -4, 0.8]] call _aim; "night_side" call _shot;
[[-1.6, -1.6, 2.2], [4.5, 1.2, 0.6], 0.95] call _aim; "night_inside" call _shot;
_cam cameraEffect ["terminate", "back"]; camDestroy _cam;

// code lock
player addItem "HS_CodeLock";
HS_codeFor = ["fit", _door];
["HS_lock", [player, _door, "fit", "4321"]] call CBA_fnc_serverEvent;
["the lock goes on and knows its owner", [{ _door getVariable ["hs_locked", false] }, 3] call _wait && { [_door] call HS_fnc_allowed }] call HS_check;
_door setVariable ["hs_users", []];
["a stranger is kept out", !([_door] call HS_fnc_allowed)] call HS_check;
["HS_lock", [player, _door, "enter", "0000"]] call CBA_fnc_serverEvent; sleep 0.7;
["a wrong code does nothing", !([_door] call HS_fnc_allowed)] call HS_check;
["HS_lock", [player, _door, "enter", "4321"]] call CBA_fnc_serverEvent;
["the right code lets you in", [{ [_door] call HS_fnc_allowed }, 3] call _wait] call HS_check;
["the scroll entries are there", { "HS_look" in ((player actionParams _x) select 7) } count actionIDs player > 12] call HS_check;
[[2035, 6, 24, 9, 0]] remoteExec ["setDate", 0];
player setPosASL (_base modelToWorldWorld [-1, 7, -0.3]); player setDir (getDir _base); sleep 1.5;
{
    HS_tab = _x; ["open"] call HS_fnc_menu; sleep 0.4;
    [format ["menu opened on '%1': no tab button has the focus", _x], !isNull findDisplay 86100 && { ctrlIDC focusedCtrl findDisplay 86100 == 86103 }, str ctrlIDC focusedCtrl findDisplay 86100] call HS_check;
    closeDialog 2; sleep 0.3;
} forEach ["Place", "Building"];
// the tile menu: everything can be found, and the mouse-free ways work
[] call {
    private _lost = ("true" configClasses (configFile >> "CfgHomestead" >> "Recipes")) select { !(["show", configName _x] call HS_fnc_menu) };
    ["every recipe is in a tab of the menu", _lost isEqualTo [], str (_lost apply { configName _x })] call HS_check;
    private _d = findDisplay 86100; private _l = _d displayCtrl 86103;
    ["show", "HS_Kit_Foundation"] call HS_fnc_menu; sleep 0.3;
    private _tiles = _d getVariable ["hs_tiles", []];
    ["a tile for every piece in the tab", count _tiles == lbSize _l && { count _tiles >= 6 }, str count _tiles] call HS_check;
    private _wide = _tiles select { ctrlTextWidth (_x select 2) > (ctrlPosition (_x select 2) select 2) };
    ["the names fit on the tiles", _wide isEqualTo [], str (_wide apply { ctrlText (_x select 2) })] call HS_check;
    private _a = lbCurSel _l; ["key", 205] call HS_fnc_menu; private _b = lbCurSel _l; ["key", 208] call HS_fnc_menu; private _c = lbCurSel _l;
    ["arrow keys move between tiles", [_a, _b, _c] isEqualTo [0, 1, 5], str [_a, _b, _c]] call HS_check;
    ["only the chosen tile has a frame", { ctrlShown (_x select 4) } count _tiles == 1 && { ctrlShown (_tiles select _c select 4) }] call HS_check;
    private _tab = HS_tab; ["key", 18] call HS_fnc_menu; private _next = HS_tab; ["key", 16] call HS_fnc_menu;
    ["Q and E change tab", [_tab, _next, HS_tab] isEqualTo ["Building", "Defence", "Building"], str [_tab, _next, HS_tab]] call HS_check;
    private _tall = [];
    { ["show", configName _x] call HS_fnc_menu; private _b = _d getVariable ['hs_bottom', 9]; if (_b > 0.725) then { _tall pushBack [configName _x, _b] } } forEach ("true" configClasses (configFile >> "CfgHomestead" >> "Recipes"));
    ["what a thing needs fits beside it", _tall isEqualTo [], str _tall] call HS_check;
    closeDialog 2; sleep 0.3;
};
// menus are not in screenshots, so show them on a billboard
private _board = "UserTexture10m_F" createVehicleLocal [0, 0, 0];
private _up = (getPosASL player) vectorAdd [0, 0, 120]; // high up, so nothing can stand in the way
_board setPosASL _up; _board setDir 0;
private _eyeCam = "camera" camCreate [0, 0, 0]; _eyeCam cameraEffect ["internal", "back"]; showCinemaBorder false;
_eyeCam camSetPos ASLToAGL (_up vectorAdd [0, -11, 0]); _eyeCam camSetTarget ASLToAGL _up; _eyeCam camSetFov 0.75; _eyeCam camCommit 0;
_board setObjectTexture [0, "#(rgb,2048,2048,1)uiEx(display:HS_Menu,uniqueName:hs_pic,texType:co)"];
sleep 1.5;
{
    HS_tab = _x;
    private _d = findDisplay "hs_pic";
    uiNamespace setVariable ["HS_menu", _d];
    [] call HS_fnc_menuFill;
    
    [] call HS_fnc_menuShow;
    displayUpdate _d;
    sleep 1; ("menu_" + _x) call _shot;
} forEach ["Building", "Place"];
HS_tab = "Tools";
uiNamespace setVariable ["HS_menu", displayNull];
_board setObjectTexture [0, "#(rgb,2048,2048,1)uiEx(display:HS_CodeMenu,uniqueName:hs_pic2,texType:co)"];
sleep 1.5; private _d2 = findDisplay "hs_pic2"; (_d2 displayCtrl 86201) ctrlSetText "  Choose a 4-digit code"; displayUpdate _d2; sleep 1; displayUpdate _d2; sleep 1; (format ["code menu drawn: %1", !isNull _d2]) call HS_log; "menu_code" call _shot;
_eyeCam cameraEffect ["terminate", "back"]; camDestroy _eyeCam;
deleteVehicle _board;
"finished" call HS_log;
