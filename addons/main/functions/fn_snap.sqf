// Finds where a piece would click onto its neighbours.
// class, aim point (ASL), wanted direction, turned round?, eye (ASL) -> [position (world), direction], or [] if nothing is close.
// With an eye, the spot nearest to the line of sight wins, and the nearer of two in line. Without one, the spot nearest to the aim point.
params ["_class", "_aim", "_wanted", "_turned", ["_eye", []]];
private _cfg = configFile >> "CfgVehicles" >> _class;
private _kind = getText (_cfg >> "hs_kind");
private _near = (nearestObjects [ASLToAGL _aim, ["HS_Piece"], 14]) select { !(_x getVariable ["hs_ghost", false]) };
private _turn = { // a point in a piece's own directions -> world directions
    params ["_v", "_dir"];
    _v params ["_x1", "_y1", "_z1"];
    [_x1 * cos _dir + _y1 * sin _dir, _y1 * cos _dir - _x1 * sin _dir, _z1]
};
private _best = [];
private _bestAt = 99;
private _sight = if (_eye isEqualTo []) then { [0, 0, 0] } else { _aim vectorDiff _eye };
private _long = vectorMagnitude _sight;
// what each neighbour is and where it stands, looked up once: every possible spot is held against these
private _kinds = _near apply { getText (configOf _x >> "hs_kind") };
private _places = _near apply { getPosWorld _x };
private _floors = [];
private _walls = [];
private _same = [];
{
    private _there = _places select _forEachIndex;
    if (_x == "floor") then { _floors pushBack _there };
    if (_x == "wall") then { _walls pushBack _there };
    if (_x == _kind) then { _same pushBack _there };
} forEach _kinds;
private _alone = { // how badly a spot is held up: a wall wants a floor or a wall under it, a roof wants walls all round
    params ["_at"];
    if (_kind == "wall") exitWith {
        private _held = _floors findIf { private _p = _x; abs ((_p select 2) - (_at select 2)) < 0.3 && { abs ((_p distance2D _at) - 2) < 0.3 } } >= 0
            || { _walls findIf { private _p = _x; abs ((_at select 2) - (_p select 2) - 3.2) < 0.3 && { _p distance2D _at < 0.3 } } >= 0 };
        [1.2, 0] select _held
    };
    if (_kind == "floor" && { _class != "HS_Foundation" }) exitWith {
        0.5 * (4 - (4 min ({ private _p = _x; abs ((_at select 2) - (_p select 2) - 3.2) < 0.3 && { abs ((_p distance2D _at) - 2) < 0.3 } } count _walls)))
    };
    0
};
private _try = {
    params ["_at", "_dir", "_high"];
    private _mid = _at vectorAdd [0, 0, _high];
    private _d = _mid vectorDistance _aim;
    private _far = 0;
    private _most = 3.2;
    if (_long > 0.1 && { _kind != "fence" }) then {
        _far = ((_mid vectorDiff _eye) vectorDotProduct _sight) / _long;
        if (_far < ([0.2, -1] select (_kind == "floor"))) exitWith { _d = 99 }; // behind you
        _far = (_far max 0) min _long;
        _d = _mid vectorDistance (_eye vectorAdd (_sight vectorMultiply (_far / _long)));
        if (_kind != "floor") then { _most = 2.4 };
    };
    if (_d > _most) exitWith {};
    _d = _d + 0.15 * _far;
    if (_d >= _bestAt) exitWith {}; // already worse, whatever holds it up
    _d = _d + ([_at] call _alone);
    if (_d < _bestAt && { _same findIf { _x vectorDistance _at < 0.6 } < 0 }) then { _bestAt = _d; _best = [_at, _dir] };
};
if (_kind == "fence") exitWith {
    private _half = getNumber (_cfg >> "hs_half");
    {
        if (_kinds select _forEachIndex == "fence") then {
            private _dir = getDir _x;
            private _their = getNumber (configOf _x >> "hs_half");
            private _yaw = _dir + 15 * round ((((_wanted - _dir + 3780) % 360) - 180) / 15); // any angle, in steps of 15 degrees

            private _piece = _x;
            {
                private _end = (getPosWorld _piece) vectorAdd ([[_x * _their, 0, 0], _dir] call _turn);
                {
                    private _at = _end vectorAdd ([[_x * _half, 0, 0], _yaw] call _turn);
                    _at set [2, getTerrainHeightASL _at];
                    [_at, _yaw, 1.2] call _try;
                } forEach [-1, 1];
            } forEach [-1, 1];
        };
    } forEach _near;
    _best
};
private _flip = [0, 180] select _turned;
{
    private _base = getPosWorld _x;
    private _dir = getDir _x;
    private _their = _kinds select _forEachIndex;
    private _spots = switch (_kind + "-" + _their) do {
        case "floor-floor": { [[[0, 4, 0], 0], [[0, -4, 0], 0], [[4, 0, 0], 0], [[-4, 0, 0], 0]] };
        case "floor-wall": { if (_class == "HS_Foundation") exitWith { [] }; if (_class == "HS_Roof") then { [[[0, 2, 3.2], 0], [[0, -2, 3.2], 0]] } else { [[[0, 2, 3.2], 0], [[0, -2, 3.2], 0], [[0, 2, 0], 0], [[0, -2, 0], 0]] } };
        case "wall-floor": { [[[0, 2, 0], 0], [[2, 0, 0], 90], [[0, -2, 0], 180], [[-2, 0, 0], 270]] };
        case "wall-wall": { [[[4, 0, 0], 0], [[-4, 0, 0], 0], [[0, 0, 3.2], 0], [[2, 2, 0], 90], [[2, -2, 0], 90], [[-2, 2, 0], 270], [[-2, -2, 0], 270]] };
        case "door-wall": { if (typeOf _x == "HS_Doorway") then { [[[0, 0, 0], 0]] } else { [] } };
        default { [] };
    };
    {
        _x params ["_off", "_yaw"];
        [_base vectorAdd ([_off, _dir] call _turn), _dir + _yaw + ([_flip, 0] select (_kind == "floor")), createHashMapFromArray [["wall", 1.5], ["door", 1.1]] getOrDefault [_kind, 0]] call _try;
    } forEach _spots;
} forEach _near;
_best
