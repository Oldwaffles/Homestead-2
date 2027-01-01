// The axe, the trees, hauling, and a close look at the detailed models.
HS_log = { diag_log text ("HSTEST " + _this) };
HS_check = { params ["_name", "_ok", ["_detail", ""]]; (format ["%1  %2  %3", ["FAIL", "PASS"] select _ok, _name, _detail]) call HS_log };
waitUntil { sleep 0.2; !isNull player && { !isNull findDisplay 46 } && { !isNil "HS_loaded" } && { time > 3 } };
player allowDamage false; removeAllWeapons player; removeAllItems player; player addBackpack "B_AssaultPack_khk"; clearAllItemsFromBackpack player;
private _wait = { params ["_code", "_max"]; private _l = time + _max; waitUntil { sleep 0.05; (call _code) || { time > _l } }; call _code };
private _n = { params ["_item"]; { _x == _item } count items player };
private _shot = { screenshot (_this + ".png"); sleep 0.35 };
setViewDistance 1000;
HS_state = { (format ['state: %1 | at %2, spot %3 facing %4 | busy %5 ghost %6 next %7 time %8 | weapon %9 anim %10 gesture %11 | aims at %12 | dialog %13 life %14 vehicle %15', _this, getPosASL player, _p, _dir, HS_busy, HS_ghost, HS_nextSwing, time, currentWeapon player, animationState player, gestureState player, [eyePos player, getCameraViewDirection player, player] call HS_fnc_treeAt, dialog, lifeState player, vehicle player]) call HS_log };
// a tree and a spot from which the axe reaches it
private _find = compile preprocessFileLineNumbers '\hs_test\reach.sqf';
private _go = { params ["_p", "_dir"]; player setPosASL _p; player setDir _dir; player setVelocity [0, 0, 0] };
private _spot = [["TREE", "SMALL TREE"]] call _find;
["a tree within reach", _spot isNotEqualTo []] call HS_check;
_spot params ["_p", "_dir", "_tree"];
[_p, _dir] call _go; sleep 1.5;
["open"] call HS_fnc_menu; sleep 0.4; ["go"] call HS_fnc_menu;
"before crafting" call HS_state; sleep 3; "while crafting" call HS_state;
["the axe goes into the pistol slot", [{ handgunWeapon player == "HS_Axe" }, 18] call _wait] call HS_check;
closeDialog 1; if (handgunWeapon player == "") then { player addWeapon "HS_Axe" }; player selectWeapon "HS_Axe"; sleep 2; [_p, _dir] call _go; sleep 0.8;
["it is in the hands", currentWeapon player == "HS_Axe", animationState player] call HS_check;
{ private _a = player actionParams _x; if ("Swing" in (_a param [0, ""])) then { (format ["swing action: %1", _a]) call HS_log } } forEach actionIDs player;
["the fire button is taken over", { ((player actionParams _x) param [7, ""]) find "HS_Axe" >= 0 && { "DefaultAction" in ((player actionParams _x) param [6, ""]) } } count actionIDs player == 1] call HS_check;
"axe_ready_1st" call _shot;
player switchCamera "EXTERNAL"; sleep 0.5; "axe_ready_3rd" call _shot; player switchCamera "INTERNAL"; sleep 0.3;
// from the side
private _cam = "camera" camCreate [0, 0, 0]; showCinemaBorder false;
private _side = { params ["_x1", "_y1", "_z1"]; _cam cameraEffect ["internal", "back"]; _cam camSetPos (player modelToWorld [_x1, _y1, _z1]); _cam camSetTarget (player modelToWorld [0, 0.3, 1.4]); _cam camSetFov 0.7; _cam camCommit 0; sleep 0.4 };
private _pics = { params ["_name", "_times"]; { private _t0 = time; HS_nextSwing = 0; ["HS_swung", [player]] call CBA_fnc_globalEvent; waitUntil { time - _t0 >= _x }; screenshot format ["%1_%2.png", _name, round (_x * 100)]; sleep 1.4 } forEach _times };
["HS_swung", [player]] call CBA_fnc_globalEvent; sleep 0.3; ["the swing plays", player call HS_swinging, gestureState player] call HS_check; sleep 1;
[2.1, 0.6, 1.5] call _side; ["swing_side", [0.05, 0.34, 0.48, 0.58]] call _pics;
_cam cameraEffect ["terminate", "back"]; camDestroy _cam; sleep 0.3;
["swing_1st", [0.34, 0.46, 0.55]] call _pics;
[_p, _dir] call _go; sleep 0.5;
HS_chop = { private _was = HS_nextSwing; waitUntil { [] call HS_fnc_swing; HS_nextSwing != _was || { !alive player } }; sleep 0.95 }; // one swing, as soon as the last one is over
// on the move and crouching only the upper body swings, or the feet would slide
HS_walk = true; [{ if (!HS_walk) exitWith { [_this select 1] call CBA_fnc_removePerFrameHandler }; player playActionNow "WalkF" }] call CBA_fnc_addPerFrameHandler; sleep 1; // as if W is held
HS_nextSwing = 0; private _legs = animationState player; [] call HS_fnc_swing; sleep 0.3; HS_walk = false;
["walking: the legs keep walking", gestureState player == "HS_SwingWalk", format ["%1, legs %2", gestureState player, _legs]] call HS_check; sleep 1.5;
player playAction "PlayerCrouch"; sleep 1.5; HS_nextSwing = 0; [] call HS_fnc_swing; sleep 0.3;
["crouching: you stay crouched", gestureState player == "HS_SwingWalk" && { stance player == "CROUCH" }, format ["%1 %2", gestureState player, stance player]] call HS_check; sleep 1.5;
player playAction "PlayerStand"; sleep 1.5; [_p, _dir] call _go; sleep 0.5; HS_nextSwing = 0; [] call HS_fnc_swing; sleep 0.3;
["standing still: the whole body", gestureState player == "HS_Swing", gestureState player] call HS_check; sleep 1.5;
// many trees: stand by each, make sure the menu lets you craft there and one click lands
private _bad = []; private _good = 0;
for "_i" from 1 to 15 do {
    private _t = [["TREE", "SMALL TREE"]] call _find;
    if (_t isNotEqualTo []) then {
        _t params ["_p", "_dir", "_o"]; [_p, _dir] call _go; sleep 0.9;
        // look at the trunk itself, as a person does: the eyes are not exactly above the feet
        private _aimed = [_p vectorAdd [0, 0, 1.6], [sin _dir, cos _dir, 0], player] call HS_fnc_treeAt;
        if (_aimed isNotEqualTo []) then { private _to = (_aimed select 1) vectorDiff (eyePos player); player setDir ((_to select 0) atan2 (_to select 1)); sleep 0.3 };
        private _craft = ([configFile >> "CfgHomestead" >> "Recipes" >> "HS_Axe"] call HS_fnc_menuShow) == "";
        HS_landed = false; private _e = ["HS_chipped", { HS_landed = true }] call CBA_fnc_addEventHandler;
        call HS_chop; ["HS_chipped", _e] call CBA_fnc_removeEventHandler;
        // a leaning trunk or low bough that is only within reach well above or below the eyes: a person looks at it, the test player can only look straight ahead
        if (!HS_landed && { _aimed isNotEqualTo [] } && { abs (((_aimed select 1) select 2) - (eyePos player select 2)) > 0.3 }) then {
            HS_landed = ([eyePos player, vectorNormalized ((_aimed select 1) vectorDiff eyePos player), player] call HS_fnc_treeAt) isNotEqualTo []; (format ["%1 leans: looking at it finds it: %2", (getModelInfo _o) select 0, HS_landed]) call HS_log;
        };
        if (_craft && HS_landed) then { _good = _good + 1 } else { _bad pushBack ((getModelInfo _o) select 0); (format ["bad spot %1: craft %2, hit %3, trunk %4 m from the tree's place", (getModelInfo _o) select 0, _craft, HS_landed, _p distance2D _o]) call HS_log; "bad spot" call HS_state; (format ["  eye %1, looking %2, spot %3 facing %4, trunk met at %5, around %6", eyePos player, getCameraViewDirection player, _p, _dir, _aimed param [1, []], [-20, -10, 0, 10, 20] apply { private _a = getDir player + _x; count ([eyePos player, [sin _a, cos _a, 0], player] call HS_fnc_treeAt) }]) call HS_log };
    };
};
["many trees: one click lands on every one", _bad isEqualTo [], format ["%1 good, bad: %2", _good, _bad]] call HS_check;
[_p, _dir] call _go; sleep 0.5;
// click as fast as possible: every hit must have a swing you can see
private _was = HS_treeHits; HS_treeHits = 1000; HS_hits = []; private _hand = [];
private _eh = ["HS_chipped", { HS_hits pushBack time }] call CBA_fnc_addEventHandler;
private _rest = (player selectionPosition "righthand") select 0; private _until = time + 9;
"before the clicks" call HS_state; [{ "during the clicks" call HS_log; (format ["gesture %1 anim %2 aims %3", gestureState player, animationState player, [eyePos player, getCameraViewDirection player, player] call HS_fnc_treeAt]) call HS_log }, [], 0.4] call CBA_fnc_waitAndExecute;
while { time < _until } do { [] call HS_fnc_swing; _hand pushBack [time, abs (((player selectionPosition "righthand") select 0) - _rest)]; sleep 0.001 };
["HS_chipped", _eh] call CBA_fnc_removeEventHandler; sleep 1; HS_treeHits = _was; [[], { HS_cuts = [] }] remoteExec ["call", 2]; sleep 0.5;
private _seen = HS_hits apply { private _t = _x; private _h = 0; { if ((_x select 0) > _t - 0.6 && { (_x select 0) <= _t }) then { _h = _h max (_x select 1) } } forEach _hand; (round (_h * 100)) / 100 };
["spamming the button: every hit has its swing", count _seen > 4 && { selectMin _seen > 0.12 }, format ["%1 hits in 9 s, hand moved %2 m, %3 frames", count _seen, _seen, count _hand]] call HS_check;
// chop it
private _swings = 0;
while { damage _tree < 1 && _swings < 9 } do { call HS_chop; _swings = _swings + 1; if (_swings == 2) then { "chips" call _shot } };
["the tree falls after the set number of swings", _swings == HS_treeHits && { damage _tree == 1 }, str _swings] call HS_check;
sleep 0.6;
private _ground = { private _t = 0; { _t = _t + ({ _x == "HS_Log" } count itemCargo _x) } forEach (nearestObjects [player, ["GroundWeaponHolder"], 6]); _t };
["the logs are carried", (["HS_Log"] call _n) + (call _ground) == HS_treeLogs, format ["carried %1, on the ground %2", ["HS_Log"] call _n, call _ground]] call HS_check;
["HS_Log", 6, true] call HS_fnc_give; sleep 0.5;
["what does not fit lies on the ground", (["HS_Log"] call _n) + (call _ground) == HS_treeLogs + 6 && { (call _ground) > 0 }, format ["carried %1, on the ground %2", ["HS_Log"] call _n, call _ground]] call HS_check;
{ private _u = "B_Soldier_F" createVehicleLocal [0, 0, 0]; removeAllItems _u; removeAllWeapons _u; removeBackpack _u; _u addBackpack _x; clearAllItemsFromBackpack _u; private _k = 0; while { _u canAddItemToBackpack ["HS_Log", _k + 1] } do { _k = _k + 1 }; (format ["%1 holds %2 logs", _x, _k]) call HS_log; deleteVehicle _u } forEach ["B_AssaultPack_khk", "B_Kitbag_cbr", "B_Carryall_khk", "B_Bergen_mcamo_F"];
sleep 1.5; "felled" call _shot;
private _b = [["BUSH"]] call _find;
if (_b isNotEqualTo []) then {
    [_b select 0, _b select 1] call _go; sleep 1; "bush" call _shot; _swings = 0; private _o = _b select 2; private _kind = (getModelInfo _o) select 0;
    while { damage _o < 1 && _swings < 6 } do { call HS_chop; _swings = _swings + 1 };
    ["a tall bush can be chopped too", damage _o == 1, format ["%1 in %2", _kind, _swings]] call HS_check; "bush_gone" call _shot;
} else { "no bush in reach here" call HS_log };
["the felled tree disappears", [{ isObjectHidden _tree }, 9] call _wait] call HS_check; "tree_gone" call _shot;
// hauling, on open flat ground: a car made in a thicket can be a wreck at once
private _flat = []; for "_i" from 1 to 9000 do { private _c = [random worldSize, random worldSize, 0]; if (!surfaceIsWater _c && { (_c isFlatEmpty [8, -1, 0.06, 12, 0, false]) isNotEqualTo [] }) exitWith { _flat = _c } };
player setPosATL _flat; sleep 1;
private _car = createVehicle ["B_G_Offroad_01_F", player modelToWorld [0, -7, 0], [], 0, "NONE"]; clearItemCargoGlobal _car; clearWeaponCargoGlobal _car; clearMagazineCargoGlobal _car; clearBackpackCargoGlobal _car; sleep 1.5;
player setPosATL (_car modelToWorld [-2.2, 0, 0] vectorMultiply 1); player setPosATL [(getPosATL player) select 0, (getPosATL player) select 1, 0]; sleep 0.5;
private _total = (["HS_Log"] call _n) + (call _ground); { private _h = _x; _total = _total max _total } forEach [];
// the ordinary way: the inventory of the car
{ deleteVehicle _x } forEach (nearestObjects [player, ["GroundWeaponHolder"], 45]); // piles on the ground count too
_car addItemCargoGlobal ["HS_Log", 5]; sleep 0.5;
private _in = { _x == "HS_Log" } count itemCargo _car;
private _mine = ["HS_Log"] call _n; for "_i" from 1 to _mine do { player removeItem "HS_Log" };
["crafting counts the car", (([] call HS_fnc_have) getOrDefault ["HS_Log", 0]) == _in, format ["%1, car alive %2, damage %3, locked %4, %5 m away, holds %6", [] call HS_fnc_have, alive _car, damage _car, locked _car, player distance _car, _in]] call HS_check;
private _k = 0; while { _car canAdd ["HS_Log", _k + 1] && _k < 200 } do { _k = _k + 1 }; (format ["an offroad takes %1 more logs", _k]) call HS_log;
["show", "HS_Kit_Workbench"] call HS_fnc_menu; sleep 0.3; ["go"] call HS_fnc_menu;
["a workbench is made straight from the car", [{ (([] call HS_fnc_have) getOrDefault ["HS_Kit_Workbench", 0]) == 1 }, 15] call _wait && { ({ _x == "HS_Log" } count itemCargo _car) == _in - 3 }, str ([] call HS_fnc_have)] call HS_check;
closeDialog 1;
// placing with the axe in the hands
player selectWeapon "HS_Axe"; sleep 1.5;
private _live = { private _l = []; { private _a = player actionParams _x; if ("DefaultAction" in (_a param [6, ""]) && { player call compile (_a select 7) }) then { _l pushBack (_a select 0) } } forEach actionIDs player; _l };
["the click swings the axe", (call _live) isEqualTo ["Swing"], str (call _live)] call HS_check;
["HS_Kit_Workbench"] call HS_fnc_place; sleep 1;
["but places things while you carry one", currentWeapon player == "HS_Axe" && { (call _live) isEqualTo [""] }, str (call _live)] call HS_check;
HS_ghostPut = true;
["and the workbench stands", [{ (nearestObjects [player, ["HS_Workbench"], 10]) findIf { !(_x getVariable ["hs_ghost", false]) } >= 0 }, 4] call _wait] call HS_check; sleep 0.6;
["then it swings again", (call _live) isEqualTo ["Swing"], str (call _live)] call HS_check;
// the hammer: the left arm hangs, and a hammer held low comes up before it strikes
[] call {
    ["with the axe the trigger finger goes round the handle", [{ toLower gestureState player == "hs_axehold" }, 4] call _wait, gestureState player] call HS_check;
    player removeWeapon "HS_Axe"; player addWeapon "HS_Hammer"; player selectWeapon "HS_Hammer";
    ["with the hammer out the left arm hangs", [{ toLower gestureState player == "hs_hammerhold" }, 6] call _wait, format ["%1, %2", gestureState player, animationState player]] call HS_check;
    ["the click swings the hammer too", (call _live) isEqualTo ["Swing"], str (call _live)] call HS_check;
    [] call HS_fnc_swing; ["the hammer swings", [{ toLower gestureState player == "hs_hammer" }, 1] call _wait, gestureState player] call HS_check;
    ["and the arm hangs again afterwards", [{ toLower gestureState player == "hs_hammerhold" }, 3] call _wait, gestureState player] call HS_check;
    player action ["WeaponOnBack", player]; private _low = [{ "slowwpst" in toLower animationState player }, 4] call _wait; // clicked while it is still on its way down: that once froze the game
    ["(the hammer is held low)", _low, animationState player] call HS_check;
    [] call HS_fnc_swing; private _first = toLower gestureState player;
    ["a low hammer comes up first, then strikes", _first != "hs_hammer" && { [{ toLower gestureState player == "hs_hammer" }, 3] call _wait } && { "sraswpst" in toLower animationState player }, format ["%1, then %2, %3", _first, gestureState player, animationState player]] call HS_check;
    sleep 1.5; player action ["WeaponOnBack", player]; sleep 2.5; private _rest = toLower animationState player; [] call HS_fnc_swing;
    ["the same when it has been low for a while", "slowwpst" in _rest && { [{ toLower gestureState player == "hs_hammer" }, 2] call _wait }, format ["%1, then %2, %3", _rest, gestureState player, animationState player]] call HS_check;
    sleep 1.2; player removeWeapon "HS_Hammer"; sleep 0.5;
    ["without the hammer the arm is free", toLower gestureState player != "hs_hammerhold", gestureState player] call HS_check;
    player addWeapon "HS_Axe"; player selectWeapon "HS_Axe"; sleep 1;
};
// a close look at the models, in daylight on open ground
[[2035, 6, 24, 10, 0]] remoteExec ["setDate", 0];
private _f = []; for "_i" from 1 to 9000 do { private _c = [random worldSize, random worldSize, 0]; if (!surfaceIsWater _c && { (_c isFlatEmpty [8, -1, 0.06, 12, 0, false]) isNotEqualTo [] }) exitWith { _f = _c } };
player setPosATL (_f vectorAdd [0, -9, 0]); sleep 1;
private _z = getTerrainHeightASL _f;
private _show = { params ["_model", "_x1", "_y1", "_h", "_turn"]; private _o = createSimpleObject ["hs\main\data\" + _model + ".p3d", [(_f select 0) + _x1, (_f select 1) + _y1, _z + _h], true]; _o setDir _turn; _o };
["hs_workbench", 0, 0, 0, 0] call _show; ["hs_crate", 1.9, 0.1, 0, 350] call _show;
private _pad = [["hs_codelock", -0.35, 1.0], ["hs_nails", -0.05, 0.89], ["hs_parts", 0.42, 0.89]];
["hs_log", -1.9, -0.5, 0, 70] call _show; ["hs_planks", -1.6, 0.6, 0, 20] call _show; ["hs_kit", 3.4, 0, 0, 60] call _show; ["hs_can", 1.2, -0.4, 0, 20] call _show; ["hs_scrap", 0.4, -1.1, 0, 10] call _show; ["hs_parts", 0.95, -1.1, 0, 0] call _show; ["hs_nails", -0.1, -1.1, 0, 0] call _show; ["hs_codelock", -0.5, -1.05, 0, 0] call _show; ["hs_axe", -0.95, -0.9, 0.2, 90] call _show;
_cam = "camera" camCreate [0, 0, 0]; _cam cameraEffect ["internal", "back"]; showCinemaBorder false;
private _aim = { params ["_from", "_to", "_fov"]; _cam camSetPos ASLToAGL ([_f select 0, _f select 1, _z] vectorAdd _from); _cam camSetTarget ASLToAGL ([_f select 0, _f select 1, _z] vectorAdd _to); _cam camSetFov _fov; _cam camCommit 0; sleep 1.3 };
[[0.8, -4.4, 2.1], [0.5, 0, 0.7], 0.7] call _aim; "models_all" call _shot;
[[0.5, -2.4, 1.75], [0, 0.1, 1.1], 0.62] call _aim; "models_bench" call _shot;
[[0.1, -2.2, 0.75], [0.1, -1.0, 0.1], 0.5] call _aim; "models_small" call _shot;
[[-0.5, -1.5, 0.2], [-0.5, -1.0, 0.1], 0.5] call _aim; "models_lock" call _shot;
// code locks you can see
private _s = [(_f select 0) + 14, _f select 1, 0]; _s set [2, (getTerrainHeightASL _s) + 0.6];
{ _x params ["_c", "_o", ["_low", false]]; private _p = _s vectorAdd _o; if (_low) then { _p set [2, getTerrainHeightASL _p] }; ["HS_place", [player, _c, "HS_Kit_" + (_c select [3]), _p, [0, 1, 0], [0, 0, 1]]] call CBA_fnc_serverEvent } forEach [["HS_Foundation", [0, 0, 0]], ["HS_Doorway", [0, -2, 0]], ["HS_Door", [0, -2, 0]], ["HS_Crate", [1.4, -1, 0]], ["HS_Gate", [0, -9, 0], true]];
sleep 2.5; private _near = { (nearestObjects [ASLToAGL _s, [_this], 20]) param [0, objNull] };
private _door = "HS_Door" call _near; private _gate = "HS_Gate" call _near; private _box = "HS_Crate" call _near;
player setPosASL (_s vectorAdd [0.4, -3.4, -0.55]); player setDir 0; removeAllWeapons player; sleep 1;
private _can = { private _w = _this; actionIDs player findIf { private _a = player actionParams _x; _w in (_a select 0) && { player call compile (_a select 7) } } >= 0 };
["no lock options without a lock", !("Lock<" call _can) && { !("Unlock" call _can) } && { !("Fit code lock" call _can) }, str HS_look] call HS_check;
for "_i" from 1 to 9 do { player removeItem "HS_Log" }; player addItem "HS_CodeLock"; sleep 0.4;
["carrying a lock: you can fit it", "Fit code lock" call _can, str HS_look] call HS_check;
player removeItem "HS_CodeLock"; ["open", _door] call HS_fnc_code; sleep 1.5;
{ ["HS_lock", [player, _x, "fit", "4321"]] call CBA_fnc_serverEvent } forEach [_door, _gate, _box];
["the lock shows on the door, gate and crate", [{ HS_locks findIf { (_x select 0) isEqualTo _door } >= 0 && { count HS_locks == 3 } }, 4] call _wait, str (HS_locks apply { [typeOf (_x select 0), count (_x select 1)] })] call HS_check;
["fitting it shuts the door", [{ _door animationSourcePhase "Door_1_source" < 0.01 }, 3] call _wait] call HS_check; sleep 0.8;
["looking at it, you can unlock it", HS_look isEqualTo _door && { "Unlock for everyone" call _can } && { "Change code" call _can }, str HS_look] call HS_check;
private _view = { params ["_from", "_to", "_fov"]; _cam camSetPos ASLToAGL (_s vectorAdd _from); _cam camSetTarget ASLToAGL (_s vectorAdd _to); _cam camSetFov _fov; _cam camCommit 0; sleep 1.2 };
player setPosASL (_s vectorAdd [9, 6, -0.5]);
[[0.9, -4.6, 1.7], [0.1, -2, 1.25], 0.6] call _view; "lock_shut" call _shot;
[[0.5, -3.0, 1.5], [0.46, -2, 1.32], 0.35] call _view; "lock_close" call _shot;
[[0.4, 0.9, 1.7], [0.5, -2, 1.2], 0.75] call _view; "lock_inside" call _shot;
[[1.3, -13.5, 1.5], [0.4, -9, 0.9], 0.6] call _view; "lock_gate" call _shot;
["HS_lock", [player, _door, "unlock", ""]] call CBA_fnc_serverEvent; sleep 1.5; ["open", _door] call HS_fnc_code; sleep 1.6;
private _of = { private _t = _this; HS_locks select (HS_locks findIf { (_x select 0) isEqualTo _t }) };
private _off = (getPosWorld (((_door call _of) select 1) select 0)) vectorDistance (_door modelToWorldWorld (_door selectionPosition ["door", "Memory"]));
["the lock swings along with the door", _off < 0.12, format ["%1 m off, door moved to %2", _off, _door selectionPosition ["door", "Memory"]]] call HS_check;
[[0.9, -4.6, 1.7], [0.0, -2, 1.2], 0.75] call _view; "lock_open" call _shot;
[[1.3, -3.3, 1.9], [1.5, -1.3, 0.2], 0.6] call _view;
["HS_lock", [player, _door, "lock", ""]] call CBA_fnc_serverEvent;
["locking shuts it again", [{ _door animationSourcePhase "Door_1_source" < 0.01 && { !(_door getVariable ["hs_free", true]) } }, 4] call _wait] call HS_check;
_door setVariable ["hs_users", []];
["a stranger can only enter the code", !([_door] call HS_fnc_allowed) && { !([_door, true] call HS_fnc_allowed) }] call HS_check;
_door setVariable ["hs_free", true];
["or walk in when it is unlocked, but not lock it", [_door] call HS_fnc_allowed && { !([_door, true] call HS_fnc_allowed) }] call HS_check;
["HS_lock", [player, _gate, "remove", ""]] call CBA_fnc_serverEvent;
["taking it off makes it disappear", [{ HS_locks findIf { (_x select 0) isEqualTo _gate } < 0 }, 3] call _wait] call HS_check;
"finished" call HS_log;
