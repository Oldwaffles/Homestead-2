// Writes down everything inside a crate, one level deep (so a full backpack keeps its contents).
params ["_box", ["_deeper", true]];
private _inside = if (_deeper) then { everyContainer _box } else { [] };
private _bags = _inside apply { [_x select 0, [_x select 1, false] call HS_fnc_store] };
private _bagNames = _bags apply { toLower (_x select 0) };
private _items = createHashMap;
{ if !(toLower _x in _bagNames) then { _items set [_x, (_items getOrDefault [_x, 0]) + 1] } } forEach itemCargo _box;
[[keys _items, values _items], magazinesAmmoCargo _box, weaponsItemsCargo _box, _bags]
