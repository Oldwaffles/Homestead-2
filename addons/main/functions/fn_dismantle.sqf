// "ask" on a player's machine, then the server takes it away and gives materials (or the kit, for furniture) back.
params ["_a", "_thing"];
private _empty = { getNumber (configOf _this >> "hs_store") == 0 || { (itemCargo _this + magazineCargo _this + weaponCargo _this + backpackCargo _this) isEqualTo [] } };
if (_a isEqualTo "ask") exitWith {
    if (!(_thing call _empty)) exitWith { ["Empty the crate first"] call CBA_fnc_notify };
    HS_busy = true;
    player playMoveNow "AinvPknlMstpSnonWnonDnon_medic_1";
    ["Taking it apart", 3, { alive player && { !isNull (_this select 0 select 0) } }, {
        HS_busy = false;
        player switchMove "";
        ["HS_dismantle", [player, _this select 0 select 0]] call CBA_fnc_serverEvent;
    }, { HS_busy = false; player switchMove "" }, [_thing]] call CBA_fnc_progressBar;
};
if (isNull _thing || { !(_thing in HS_pieces) } || { !(_thing call _empty) }) exitWith {};
if (_thing getVariable ["hs_locked", false] && { !(getPlayerUID _a in (_thing getVariable ["hs_users", []])) }) exitWith {};
private _cfg = configOf _thing;
private _kit = getText (_cfg >> "hs_kit");
private _back = [];
if (getText (_cfg >> "hs_kind") == "deco") then { _back pushBack [_kit, 1] } else {
    {
        private _n = floor ((_x select 1) * HS_cost * HS_refund);
        if (_n > 0) then { _back pushBack [_x select 0, _n] };
    } forEach getArray (configFile >> "CfgHomestead" >> "Recipes" >> _kit >> "needs");
};
if (_thing getVariable ["hs_locked", false]) then { _back pushBack ["HS_CodeLock", 1] };
for "_i" from 1 to floor (_thing getVariable ["hs_fuel", 0]) do { _back pushBack ["HS_Can_Full", 1] };
HS_pieces = HS_pieces - [_thing];
deleteVehicle _thing;
HS_dirty = true;
["HS_give", [_back, ""], _a] call CBA_fnc_targetEvent;
