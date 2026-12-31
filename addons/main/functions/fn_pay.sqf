// Takes materials: first from the player, the rest from crates close by (the server does that part). Then runs the code.
params ["_needs", "_args", "_done"];
private _have = [] call HS_fnc_have;
if (_needs findIf { (_have getOrDefault [_x select 0, 0]) < (_x select 1) } >= 0) exitWith { false };
private _own = [true] call HS_fnc_have;
private _taken = createHashMap;
private _rest = [];
{
    _x params ["_item", "_n"];
    private _mine = _n min (_own getOrDefault [_item, 0]);
    for "_i" from 1 to _mine do { player removeItem _item };
    if (_mine > 0) then { _taken set [_item, _mine] };
    if (_n > _mine) then { _rest pushBack [_item, _n - _mine] };
} forEach _needs;
if (_rest isEqualTo []) then { _args call _done } else {
    HS_payId = (missionNamespace getVariable ["HS_payId", 0]) + 1;
    HS_payments set [HS_payId, [_taken, _args, _done]];
    ["HS_consume", [player, _rest, HS_payId]] call CBA_fnc_serverEvent;
};
true
