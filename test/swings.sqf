// Films every swing in slow motion, from the side and through the player's own eyes. Single player only: time can't be slowed down online.
HS_log = { diag_log text ("HSTEST " + _this) };
waitUntil { sleep 0.2; !isNull player && { !isNull findDisplay 46 } && { !isNil "HS_loaded" } && { time > 3 } };
player allowDamage false; removeAllWeapons player; removeAllItems player; removeHeadgear player; removeBackpack player; removeVest player; player addBackpack "B_Kitbag_cbr"; clearAllItemsFromBackpack player;
setViewDistance 700; [[2035, 6, 24, 9, 0]] remoteExec ["setDate", 0]; 0 setOvercast 0.5; forceWeatherChange;
private _spot = []; // a tree with a bare trunk, so that the blow can be seen
for "_i" from 1 to 25 do { private _s = [["TREE"]] call compile preprocessFileLineNumbers '\hs_test\reach.sqf'; if (_s isNotEqualTo []) then { private _m = (getModelInfo (_s select 2)) select 0; private _bare = ["pinus", "betula", "quercus", "popul", "frax", "fagus", "larix"] findIf { _x in _m } >= 0; if (_spot isEqualTo [] || _bare) then { _spot = _s; _m call HS_log } }; if (!isNil "HS_bare") exitWith {} };
_spot params ["_p", "_dir", "_tree"];
player setPosASL _p; player setDir _dir; player addWeapon "arifle_MX_F"; player addWeapon "HS_Axe"; player selectWeapon "HS_Axe"; sleep 4; player setPosASL _p; player setDir _dir; sleep 1;
showHUD false;
private _at = [eyePos player, getCameraViewDirection player, player] call HS_fnc_treeAt; if (_at isNotEqualTo []) then { _p = _p vectorAdd ([sin _dir, cos _dir, 0] vectorMultiply ((((_at select 1) distance2D _p) - 1.12) max 0)); _p set [2, getTerrainHeightASL _p]; player setPosASL _p }; sleep 1; // close enough for the blade to meet the bark
private _cam = "camera" camCreate [0, 0, 0]; showCinemaBorder false;
private _film = { params ["_swing", "_view", "_first", "_last"];
    private _long = -getNumber (configFile >> "CfgGesturesMale" >> "States" >> _swing >> "speed"); private _lands = getNumber (configFile >> "CfgGesturesMale" >> "States" >> _swing >> "hs_lands");
    player playGesture _swing; private _t = diag_tickTime; private _n = 0; private _hit = false; // not "time": at a high frame rate it stands still in slow motion
    _n = _first; while { _n <= _last } do { // in parts: the game drops pictures once 250 MB wait in its folder, or while they are being moved
        waitUntil { (diag_tickTime - _t) * 0.05 >= _n / 60 }; private _name = format ["%1_%2_%3.png", _swing, _view, 100 + _n]; screenshot _name; private _again = diag_tickTime + 0.06; waitUntil { diag_tickTime > _again }; screenshot _name; _n = _n + 1; // twice: one in twelve gets lost
        if (!_hit && { _last / 60 >= _lands } && { _n / 60 >= _lands }) then { _hit = true; private _h = [eyePos player, getCameraViewDirection player, player] call HS_fnc_treeAt; if (_h isNotEqualTo []) then { ["HS_chipped", [_h select 1, (_h select 1) vectorFromTo (eyePos player)]] call CBA_fnc_localEvent; addCamShake [1.6, 0.25, 18] } };
    };
    (format ["%1 %2: %3 pictures, late by %4 s", _swing, _view, _n, (diag_tickTime - _t) * 0.05 - _n / 60]) call HS_log; player playActionNow "GestureEmpty"; private _w = diag_tickTime + 3; waitUntil { diag_tickTime > _w };
};
setAccTime 0.05;
{ _x params ["_swing", "_name", "_from", "_to"];
    { _x hideObject (_name == "front") } forEach (nearestTerrainObjects [player, [], 7, false]); // from the front the tree would hide the person
    if (_from isEqualTo []) then { _cam cameraEffect ["terminate", "back"] } else { _cam cameraEffect ["internal", "back"]; _cam camSetPos (player modelToWorld _from); _cam camSetTarget (player modelToWorld _to); _cam camSetFov 0.75; _cam camCommit 0 };
    private _w = diag_tickTime + 1; waitUntil { diag_tickTime > _w }; [_swing, _name, 0, 41] call _film; [_swing, _name, 42, 85] call _film;
} forEach [["HS_Swing", "side", [2.1, 0.9, 1.5], [0, 0.35, 1.0]], ["HS_Swing", "front", [1.1, 2.1, 1.6], [0.1, 0.25, 1.1]], ["HS_Swing", "eyes", [], []]];
setAccTime 1;
"finished" call HS_log;
