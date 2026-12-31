// Everything of ours this player can use right now: carried, plus storage crates and unlocked vehicles close by. Returns a hash map item -> amount.
params [["_carriedOnly", false]];
private _have = createHashMap;
{ if ((_x select [0, 3]) == "HS_") then { _have set [_x, (_have getOrDefault [_x, 0]) + 1] } } forEach items player;
if (!_carriedOnly && HS_storeRange > 0) then {
    {
        (getItemCargo _x) params ["_names", "_amounts"];
        { if ((_x select [0, 3]) == "HS_") then { _have set [_x, (_have getOrDefault [_x, 0]) + (_amounts select _forEachIndex)] } } forEach _names;
    } forEach ([player] call HS_fnc_boxes);
};
_have
