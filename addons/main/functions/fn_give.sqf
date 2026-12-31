// Gives this player something. What does not fit goes into a crate close by, or on the ground. Freshly cut logs always land where you stand.
params ["_item", ["_n", 1], ["_here", false]];
private _gun = getNumber (configFile >> "CfgWeapons" >> _item >> "type") == 2;
if (_gun && { handgunWeapon player == "" }) then { player addWeapon _item; player selectWeapon _item; _n = _n - 1 };
private _left = 0;
for "_i" from 1 to _n do { if (player canAdd _item) then { player addItem _item } else { _left = _left + 1 } };
if (_left == 0) exitWith {};
private _boxes = if (_here) then { [] } else { ([player] call HS_fnc_boxes) select { _x isKindOf "HS_Crate" && { _x canAdd [_item, _left] } } };
private _pile = if (_boxes isNotEqualTo []) then { _boxes select 0 } else {
    private _piles = nearestObjects [player, ["GroundWeaponHolder"], 2.5];
    if (_piles isNotEqualTo []) exitWith { _piles select 0 };
    private _new = createVehicle ["GroundWeaponHolder", player modelToWorld [0, 0.8, 0], [], 0, "CAN_COLLIDE"];
    _new setPosASL ((getPosASL player) vectorAdd ((vectorDir player) vectorMultiply 0.8));
    _new
};
if (_gun) then { _pile addWeaponCargoGlobal [_item, _left] } else { _pile addItemCargoGlobal [_item, _left] };
