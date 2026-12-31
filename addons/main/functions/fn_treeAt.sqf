// What an axe would hit, looking from _eye along _dir: [the tree or bush, where, logs it gives, swings it takes], or [] for nothing.
// It follows the line of sight, because many trees stand far from the point the map gives for them.
params ["_eye", "_dir", ["_me", objNull]];
private _found = [];
{
    // straight ahead first, then a little to each side: a thin trunk should not need a sniper's aim
    _x params ["_side", "_up"];
    private _d = vectorNormalized [(_dir select 0) * cos _side - (_dir select 1) * sin _side, (_dir select 0) * sin _side + (_dir select 1) * cos _side, (_dir select 2) + _up];
    private _far = _eye vectorAdd (_d vectorMultiply 3.2);
    private _all = (lineIntersectsSurfaces [_eye, _far, _me, objNull, true, 4, "VIEW", "FIRE"]) + (lineIntersectsSurfaces [_eye, _far, _me, objNull, true, 4, "GEOM", "NONE"]);
    // nearest first, or a tree behind the trunk in front of you could be the one that is cut
    private _order = [];
    { _order pushBack [(_x select 0) vectorDistance _eye, _forEachIndex] } forEach _all;
    _order sort true;
    {
        (_all select (_x select 1)) params ["_at", "", "_thing"];
        if (!isNull _thing && { damage _thing < 1 } && { !isObjectHidden _thing }) then {
            if (_thing in nearestTerrainObjects [_thing, ["TREE", "SMALL TREE"], 2, false, true]) exitWith { _found = [_thing, _at, HS_treeLogs, HS_treeHits] };
            if (_thing in nearestTerrainObjects [_thing, ["BUSH"], 2, false, true]) then {
                // tall bushes are worth a log; reeds and thistles are not
                (0 boundingBoxReal _thing) params ["_lo", "_hi"];
                if ((_hi select 2) - (_lo select 2) > 2.2 && { !("arundo" in toLower ((getModelInfo _thing) select 0)) }) then { _found = [_thing, _at, 1, ceil (HS_treeHits / 2)] };
            };
        };
        if (_found isNotEqualTo []) exitWith {};
    } forEach _order;
    if (_found isNotEqualTo []) exitWith {};
} forEach [[0, 0], [-5, 0], [5, 0], [0, -0.25], [0, 0.25], [-10, 0], [10, 0], [-16, 0], [16, 0]];
_found
