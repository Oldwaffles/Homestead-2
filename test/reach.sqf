// The trunk, not the tip of a branch: it has to be met from several eye heights, because the axe in the hands lowers the view.
// Given kinds of tree: [where to stand, which way to look, the tree], or [].
private _look = {
    params ["_types", ["_mid", []], ["_far", 0]]; // near _mid, or anywhere on the map
     private _spot = []; private _tries = 0;
    while { _spot isEqualTo [] && { _tries < 400 } } do { _tries = _tries + 1; private _c = if (_mid isEqualTo []) then { [random worldSize, random worldSize, 0] } else { _mid getPos [_far * sqrt random 1, random 360] }; if (!surfaceIsWater _c) then {
    {
        private _o = _x; private _g = getPosASL _o;
        if (_spot isEqualTo [] && { !isOnRoad _g }) then { for "_i" from -4 to 4 do { for "_j" from -4 to 4 do { if (_spot isEqualTo []) then {
            private _p = _g vectorAdd [_i, _j, 0]; _p set [2, getTerrainHeightASL _p];
            { private _h = [_p vectorAdd [0, 0, 1.7], _x] call HS_fnc_treeAt; if (_spot isEqualTo [] && { _h isNotEqualTo [] } && { (_h select 0) isEqualTo _o } && { ((_h select 1) distance2D _p) > 0.9 } && { ((_h select 1) distance2D _p) < 1.7 }
                && { private _way = _x; [1.45, 1.55, 1.62] findIf { private _k = [_p vectorAdd [0, 0, _x], _way] call HS_fnc_treeAt; _k isEqualTo [] || { !((_k select 0) isEqualTo _o) } } < 0 }) then { _spot = [_p, (_x select 0) atan2 (_x select 1), _o] } } forEach [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0]];
        } } } };
        if (_spot isNotEqualTo []) exitWith {};
    } forEach (nearestTerrainObjects [_c, _types, [200, 40] select (_far > 0), true] select [0, 30]);
    } };
    _spot
};
_this call _look
