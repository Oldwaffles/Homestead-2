// Films the hammer in slow motion against a wall: from the side, the front and through the player's own eyes. Single player only: time can't be slowed down online.
HS_log = { diag_log text ("HSTEST " + _this) };
waitUntil { sleep 0.2; !isNull player && { !isNull findDisplay 46 } && { !isNil "HS_loaded" } && { time > 3 } };
player allowDamage false; removeAllWeapons player; removeAllItems player; removeHeadgear player; removeBackpack player; removeVest player; player addBackpack "B_Kitbag_cbr"; clearAllItemsFromBackpack player;
setViewDistance 700; [[2035, 6, 24, 9, 0]] remoteExec ["setDate", 0]; 0 setOvercast 0.5; forceWeatherChange;
private _f = [];
for "_i" from 1 to 4000 do { private _c = [random worldSize, random worldSize, 0]; if (!surfaceIsWater _c && { (_c isFlatEmpty [12, -1, 0.06, 20, 0, false]) isNotEqualTo [] } && { !isOnRoad _c }) exitWith { _f = _c } };
private _p = AGLToASL [_f select 0, _f select 1, 0]; private _dir = 0;
private _wall = "HS_Wall" createVehicleLocal [0, 0, 0]; _wall setDir 180; _wall setPosWorld (_p vectorAdd [0, 0.95, 0.02]);
player setPosASL _p; player setDir _dir; player addWeapon "arifle_MX_F"; player addWeapon "HS_Hammer"; player selectWeapon "HS_Hammer"; sleep 4; player setPosASL _p; player setDir _dir; sleep 1;
showHUD false;
private _cam = "camera" camCreate [0, 0, 0]; showCinemaBorder false;
private _film = { params ["_swing", "_view", "_first", "_last"];
    private _long = -getNumber (configFile >> "CfgGesturesMale" >> "States" >> _swing >> "speed"); private _lands = getNumber (configFile >> "CfgGesturesMale" >> "States" >> _swing >> "hs_lands");
    player playGesture _swing; private _t = diag_tickTime; private _n = 0; private _hit = false; // not "time": at a high frame rate it stands still in slow motion
    _n = _first; while { _n <= _last } do { // in parts: the game drops pictures once 250 MB wait in its folder, or while they are being moved
        waitUntil { (diag_tickTime - _t) * 0.04 >= _n / 60 }; private _name = format ["%1_%2_%3.png", _swing, _view, 100 + _n]; screenshot _name; private _again = diag_tickTime + 0.06; waitUntil { diag_tickTime > _again }; screenshot _name; _n = _n + 1; // twice: one in twelve gets lost
        
    };
    (format ["%1 %2: %3 pictures, late by %4 s", _swing, _view, _n, (diag_tickTime - _t) * 0.04 - _n / 60]) call HS_log; player playActionNow "GestureEmpty"; private _w = diag_tickTime + 3; waitUntil { diag_tickTime > _w };
};
(format ["stance before filming: %1, gesture %2", animationState player, gestureState player]) call HS_log; setAccTime 0.04;
{ _x params ["_name", "_from", "_to"];
    _wall hideObject (_name == "front");
    if (_from isEqualTo []) then { _cam cameraEffect ["terminate", "back"] } else { _cam cameraEffect ["internal", "back"]; _cam camSetPos (player modelToWorld _from); _cam camSetTarget (player modelToWorld _to); _cam camSetFov 0.75; _cam camCommit 0 };
    private _w = diag_tickTime + 1; waitUntil { diag_tickTime > _w }; ["HS_Hammer", _name, 0, 54] call _film;
} forEach [["side", [1.9, 0.1, 1.55], [0, 0.35, 1.2]], ["front", [-0.9, 2.1, 1.6], [0.1, 0.1, 1.2]], ["eyes", [], []]];
setAccTime 1;
"finished" call HS_log;
