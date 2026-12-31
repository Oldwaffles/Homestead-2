// Everything close by whose contents a player may use: our crates, vehicles that are not locked, and piles on the ground (what doesn't fit in a pack lands there).
params ["_who", ["_range", HS_storeRange]];
if (_range <= 0) exitWith { [] };
private _uid = getPlayerUID _who;
(nearestObjects [_who, ["GroundWeaponHolder"], _range]) + ((_who nearEntities [["HS_Crate", "LandVehicle", "Ship", "Air"], _range]) select {
    if (_x isKindOf "HS_Crate") then { !(_x getVariable ["hs_locked", false]) || { _x getVariable ["hs_free", false] } || { _uid in (_x getVariable ["hs_users", []]) } } else { alive _x && { locked _x < 2 } && { maxLoad _x > 0 } }
})
