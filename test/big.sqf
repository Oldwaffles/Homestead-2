// A huge base: 60 huts of 10 pieces, every door and crate locked. How fast are loading, saving, the server and the player's game?
HS_log = { diag_log text ("HSTEST " + _this) };
HS_check = { params ["_name", "_ok", ["_detail", ""]]; (format ["%1  %2  %3", ["FAIL", "PASS"] select _ok, _name, _detail]) call HS_log };
HS_rate = { private _f = diag_frameNo; private _t = diag_tickTime; uiSleep _this; round ((diag_frameNo - _f) / (diag_tickTime - _t)) };
HS_cost_ = { params ["_code", "_n"]; private _t = diag_tickTime; for "_i" from 1 to _n do { call _code }; ((diag_tickTime - _t) * 1000 / _n) toFixed 3 }; // milliseconds a time
if (isServer) then {
    waitUntil { sleep 0.2; !isNil "HS_loaded" && { HS_loaded } };
    private _mid = [];
    for "_i" from 1 to 20000 do { private _c = [random worldSize, random worldSize, 0]; if (!surfaceIsWater _c && { (_c isFlatEmpty [5, -1, 0.1, 60, 0, false]) isNotEqualTo [] }) exitWith { _mid = _c } };
    if (_mid isEqualTo []) exitWith { ["a field for the big base", false] call HS_check };
    HS_bigMid = _mid; publicVariable "HS_bigMid";
    HS_bigGo = false;
    waitUntil { sleep 0.2; HS_bigGo };
    private _bare = 5 call HS_rate;
    private _all = [];
    for "_h" from 0 to 59 do {
        private _p = _mid vectorAdd [((_h mod 10) - 4.5) * 9, (floor (_h / 10) - 2.5) * 11, 0]; private _z = 0;
        { _z = _z max getTerrainHeightASL (_p vectorAdd _x) } forEach [[2, 2, 0], [-2, 2, 0], [2, -2, 0], [-2, -2, 0]]; _p set [2, _z + 0.15];
        private _put = { params ["_class", "_off", "_dir", ["_more", []]]; _all pushBack [_class, _p vectorAdd _off, [sin _dir, cos _dir, 0], [0, 0, 1], _more] };
        private _lock = [["hs_locked", true], ["hs_users", ["x"]], ["hs_code", "1234"]];
        ["HS_Foundation", [0, 0, 0], 0] call _put; ["HS_Wall", [2, 0, 0], 90] call _put; ["HS_Wall", [0, 2, 0], 0] call _put; ["HS_Wall", [-2, 0, 0], 270] call _put;
        ["HS_Doorway", [0, -2, 0], 180] call _put; ["HS_Door", [0, -2, 0], 180, _lock] call _put; ["HS_Roof", [0, 0, 3.2], 0] call _put;
        ["HS_Crate", [1.2, 1.2, 0.45], 0, _lock] call _put; ["HS_Lantern", [-1.3, 1.3, 0.15], 0] call _put; ["HS_Chair", [-1, 0, 0.5], 0] call _put;
    };
    private _name = HS_saveName;
    profileNamespace setVariable [_name, [1, _all, [], []]];
    HS_loaded = false; private _t = diag_tickTime; [] call HS_fnc_load; private _took = diag_tickTime - _t - 3;
    { if (_x isKindOf "HS_Crate") then { _x addItemCargoGlobal ["HS_Plank", 20]; _x addItemCargoGlobal ["HS_Nails", 40]; _x addWeaponCargoGlobal ["arifle_MX_F", 3]; _x addMagazineCargoGlobal ["30Rnd_65x39_caseless_mag", 12] } } forEach HS_pieces;
    ["600 pieces load", count HS_pieces == 600, format ["%1 in about %2 s", count HS_pieces, _took toFixed 1]] call HS_check;
    HS_bigReady = true; publicVariable "HS_bigReady";
    sleep 3; private _full = 5 call HS_rate;
    ["the server keeps its speed", _full > 0.9 * _bare, format ["%1 frames per second bare, %2 with the base", _bare, _full]] call HS_check;
    private _ms = []; for "_i" from 1 to 5 do { sleep 0.3; isNil { private _t = diag_tickTime; call HS_fnc_save; _ms pushBack ((diag_tickTime - _t) * 1000) } };
    ["saving is not felt", selectMax _ms < 60, format ["longest stop %1 ms, all %2", (selectMax _ms) toFixed 0, _ms apply { round _x }]] call HS_check;
    (format ["power check %1 ms, once in 5 s", [{ call HS_fnc_powerTick }, 20] call HS_cost_]) call HS_log;
    (format ["asking whether a spot can be built on %1 ms", [{ [getPosASL (HS_pieces select 0)] call HS_fnc_buildCheck }, 50] call HS_cost_]) call HS_log;
    waitUntil { sleep 0.3; !isNil "HS_bigSeen" };
    call HS_fnc_save; private _was = count HS_pieces; { deleteVehicle _x } forEach HS_pieces; HS_pieces = []; sleep 1;
    HS_loaded = false; _t = diag_tickTime; [] call HS_fnc_load; _took = diag_tickTime - _t - 3;
    private _crate = (HS_pieces select { _x isKindOf "HS_Crate" }) param [59, objNull];
    ["saved, wiped and loaded: all back", count HS_pieces == _was && { count weaponCargo _crate == 3 } && { _crate getVariable ["hs_locked", false] }, format ["%1 of %2 in %3 s, last crate holds %4", count HS_pieces, _was, _took toFixed 1, getItemCargo _crate]] call HS_check;
    "finished" call HS_log; HS_bigDone = true; publicVariable "HS_bigDone";
};
if (hasInterface) then {
    waitUntil { sleep 0.2; !isNull player && { !isNull findDisplay 46 } && { !isNil "HS_bigMid" } };
    sleep 3; player allowDamage false; player setPosATL (HS_bigMid vectorAdd [0, -34, 0]); player setDir 0; sleep 5;
    private _bare = 5 call HS_rate;
    missionNamespace setVariable ["HS_bigGo", true, 2];
    waitUntil { sleep 0.3; !isNil "HS_bigReady" }; sleep 6;
    private _out = 5 call HS_rate; screenshot "big_out.png"; sleep 0.5;
    player setPosATL (HS_bigMid vectorAdd [0, -5.5, 0]); sleep 4;
    private _in = 5 call HS_rate; screenshot "big_in.png"; sleep 0.5;
    (format ["player's frames per second: bare field %1, looking over the base %2, in the middle of it %3", _bare, _out, _in]) call HS_log;
    (format ["lock displays %1 of %2 lockable, lights %3 of %4 lamps", count HS_locks, count HS_lockable, count HS_lights, count HS_lamps]) call HS_log;
    { _x params ["_what", "_code", "_n"]; (format ["%1: %2 ms", _what, [_code, _n] call HS_cost_]) call HS_log } forEach [
        ["locks, every frame", { [false] call HS_fnc_lockTick }, 100], ["locks, twice a second", { [true] call HS_fnc_lockTick }, 20], ["lamps, once a second", { call HS_fnc_lampTick }, 20],
        ["counting materials nearby", { [] call HS_fnc_have }, 10], ["where a wall would snap, every frame while carrying", { ["HS_Wall", (eyePos player) vectorAdd [0, 4, 0], 0, false, eyePos player] call HS_fnc_snap }, 20]];
    missionNamespace setVariable ["HS_bigSeen", true, 2];
    waitUntil { sleep 0.3; !isNil "HS_bigDone" }; "finished" call HS_log;
};
