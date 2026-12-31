// Puts everything back into a crate.
params ["_box", "_what"];
_what params ["_items", "_mags", "_guns", "_bags"];
clearItemCargoGlobal _box; clearMagazineCargoGlobal _box; clearWeaponCargoGlobal _box; clearBackpackCargoGlobal _box;
_items params ["_names", "_counts"];
{ _box addItemCargoGlobal [_x, _counts select _forEachIndex] } forEach _names;
{ _box addMagazineAmmoCargo [_x select 0, 1, _x select 1] } forEach _mags;
{ _box addWeaponWithAttachmentsCargoGlobal [_x, 1] } forEach _guns;
{
    _x params ["_name", "_in"];
    private _before = everyContainer _box apply { _x select 1 };
    if (getNumber (configFile >> "CfgVehicles" >> _name >> "isbackpack") == 1) then { _box addBackpackCargoGlobal [_name, 1] } else { _box addItemCargoGlobal [_name, 1] };
    private _new = (everyContainer _box apply { _x select 1 }) - _before;
    if (_new isNotEqualTo []) then { [_new select 0, _in] call HS_fnc_unstore };
} forEach _bags;
