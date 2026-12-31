// Server: takes materials out of the crates and vehicles near a player, all or nothing, and tells them.
params ["_who", "_needs", "_id"];
private _boxes = [_who, HS_storeRange + 5] call HS_fnc_boxes;
private _count = {
    params ["_box", "_item"];
    (getItemCargo _box) params ["_names", "_amounts"];
    private _total = 0;
    { if (_x == _item) then { _total = _total + (_amounts select _forEachIndex) } } forEach _names;
    _total
};
private _ok = _needs findIf {
    _x params ["_item", "_n"];
    private _sum = 0;
    { _sum = _sum + ([_x, _item] call _count) } forEach _boxes;
    _sum < _n
} < 0;
if (_ok) then {
    {
        _x params ["_item", "_n"];
        {
            private _take = _n min ([_x, _item] call _count);
            if (_take > 0) then { _x addItemCargoGlobal [_item, -_take]; _n = _n - _take };
            if (_n <= 0) exitWith {};
        } forEach _boxes;
    } forEach _needs;
    HS_dirty = true;
};
["HS_paid", [_id, _ok], _who] call CBA_fnc_targetEvent;
