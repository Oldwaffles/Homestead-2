// Server alone: can AI soldiers get in from outside? One soldier 14 m in front of each base, ordered to its middle.
HS_log = { diag_log text ("HSTEST " + _this) };
waitUntil { sleep 0.2; HS_loaded };
private _f = [];
for "_i" from 1 to 30000 do {
    private _c = [random worldSize, random worldSize, 0];
    if (!surfaceIsWater _c && { (_c isFlatEmpty [45, -1, 0.06, 60, 0, false]) isNotEqualTo [] }) exitWith { _f = _c };
};
if (_f isEqualTo []) exitWith { "no room" call HS_log; "finished" call HS_log };
private _yard = { // 16 x 16 m of 4 m walls; the front has a gap for the gate
    params ["_class", "_gap"];
    private _l = [];
    { _l append [[_class, [_x, 8, 0], 0], [_class, [8, _x, 0], 90], [_class, [-8, _x, 0], 270]]; if (!_gap || { abs _x > 4 }) then { _l pushBack [_class, [_x, -8, 0], 180] } } forEach [-6, -2, 2, 6];
    _l
};
private _hut = [["HS_Foundation", [0, 0, 0], 0], ["HS_Roof", [0, 0, 3.2], 0], ["HS_Wall", [0, 2, 0], 0], ["HS_Wall", [2, 0, 0], 90], ["HS_Wall", [-2, 0, 0], 270]];
private _pens = [];
{
    _x params ["_name", "_list", "_up", ["_open", false]];
    private _c = [(_f select 0) - 45 + 30 * (_forEachIndex % 4), (_f select 1) - 20 + 45 * floor (_forEachIndex / 4)];
    _c pushBack ((getTerrainHeightASL _c) + _up);
    {
        _x params ["_class", "_off", "_dir"];
        private _o = createVehicle [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _o setDir _dir;
        private _at = _c vectorAdd _off;
        if (_up == 0) then { _at set [2, getTerrainHeightASL _at] };
        if (_class select [0, 3] == "HS_") then { _o setPosWorld _at } else { _o setPosASL _at };
        if (_open && { _class in ["HS_Door", "HS_Gate"] }) then { _o animateSource ["Door_1_source", 1, true] };
    } forEach _list;
    private _u = (createGroup east) createUnit ["O_Soldier_F", [0, 0, 0], [], 0, "NONE"];
    _u setPosATL [_c select 0, (_c select 1) - 16, 0];
    _pens pushBack [_name, _u, _c, [], [2.1, 7.9] select (_up == 0)];
} forEach [
    ["hut, shut door", _hut + [["HS_Doorway", [0, -2, 0], 180], ["HS_Door", [0, -2, 0], 180]], 0.35],
    ["hut, open door", _hut + [["HS_Doorway", [0, -2, 0], 180], ["HS_Door", [0, -2, 0], 180]], 0.35, true],
    ["hut, all walls", _hut + [["HS_Wall", [0, -2, 0], 180]], 0.35],
    ["yard, all walls", ["HS_Palisade", false] call _yard, 0],
    ["yard, shut gate", (["HS_Palisade", true] call _yard) + [["HS_Gate", [0, -8, 0], 180]], 0],
    ["yard, open gate", (["HS_Palisade", true] call _yard) + [["HS_Gate", [0, -8, 0], 180]], 0, true],
    ["yard, the game's own walls", ["Land_Mil_WallBig_4m_F", false] call _yard, 0],
    ["yard, the game's own walls with a gap", ["Land_Mil_WallBig_4m_F", true] call _yard, 0]
];
sleep 3;
{ (_x select 1) doMove (ASLToATL (_x select 2)) } forEach _pens;
for "_i" from 1 to 40 do {
    sleep 1;
    { _x params ["", "_u", "_c", "_way"]; private _v = (getPosASL _u) vectorDiff _c; _way pushBack format ["%1,%2", round (_v select 0), round (_v select 1)] } forEach _pens;
};
{
    _x params ["_name", "_u", "_c", "_way", "_half"];
    private _v = (getPosASL _u) vectorDiff _c;
    (format ["%1: %2   way: %3", _name, ["kept out", "got IN"] select (abs (_v select 0) < _half && abs (_v select 1) < _half), (_way arrayIntersect _way) joinString " "]) call HS_log;
} forEach _pens;
{ deleteVehicle _x } forEach HS_pieces;
HS_loaded = false;
"finished" call HS_log;