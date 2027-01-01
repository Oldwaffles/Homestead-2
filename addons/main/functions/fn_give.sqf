// Gives this player something and returns in words where it went. What does not fit goes into a crate close by, or on the ground. Freshly cut logs always land where you stand.
params ["_item", ["_n", 1], ["_here", false]];
private _held = { [uniformItems player, vestItems player, backpackItems player] apply { private _l = _x; { _x == _item } count _l } };
private _before = call _held;
private _where = [];
private _gun = getNumber (configFile >> "CfgWeapons" >> _item >> "type") == 2;
if (_gun && { handgunWeapon player == "" }) then { player addWeapon _item; player selectWeapon _item; _n = _n - 1; _where pushBack "in your hands" };
private _left = 0;
for "_i" from 1 to _n do { if (player canAdd _item) then { player addItem _item } else { _left = _left + 1 } };
private _after = call _held;
{ if ((_after select _forEachIndex) > (_before select _forEachIndex)) then { _where pushBack _x } } forEach ["in your uniform", "in your vest", "in your backpack"];
if (_left == 0) exitWith { _where joinString ", " };
private _boxes = if (_here) then { [] } else { ([player] call HS_fnc_boxes) select { _x isKindOf "HS_Crate" && { _x canAdd [_item, _left] } } };
private _pile = if (_boxes isNotEqualTo []) then { _boxes select 0 } else {
    private _piles = nearestObjects [player, ["GroundWeaponHolder"], 2.5];
    if (_piles isNotEqualTo []) exitWith { _piles select 0 };
    private _new = createVehicle ["GroundWeaponHolder", player modelToWorld [0, 0.8, 0], [], 0, "CAN_COLLIDE"];
    _new setPosASL ((getPosASL player) vectorAdd ((vectorDir player) vectorMultiply 0.8));
    _new
};
if (_gun) then { _pile addWeaponCargoGlobal [_item, _left] } else { _pile addItemCargoGlobal [_item, _left] };
_where pushBack (["on the ground", "in the storage crate"] select (_pile isKindOf "HS_Crate"));
_where joinString ", "
