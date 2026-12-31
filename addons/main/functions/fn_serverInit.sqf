// Server only.
HS_trees = [];      // positions of felled trees
HS_used = [];       // wrecks being salvaged: [wreck, times so far]
HS_wrecks = [];     // positions of the map's own wrecks that were salvaged until nothing was left
HS_cuts = [];       // trees being chopped: [tree, cuts so far, when]
HS_loaded = false;
HS_lastPower = time;
["HS_place", { _this call HS_fnc_placeRequest }] call CBA_fnc_addEventHandler;
["HS_consume", { _this call HS_fnc_consume }] call CBA_fnc_addEventHandler;
["HS_dismantle", { _this call HS_fnc_dismantle }] call CBA_fnc_addEventHandler;
["HS_lock", { _this call HS_fnc_lock }] call CBA_fnc_addEventHandler;
["HS_cut", { _this call HS_fnc_chop }] call CBA_fnc_addEventHandler;
["HS_set", { // generators and lamps
    params ["_thing", "_name", "_value"];
    if (isNull _thing || { !(_name in ["hs_on", "hs_fuel"]) }) exitWith {};
    if (_name == "hs_fuel") then { _value = ((_thing getVariable ["hs_fuel", 0]) + _value) min 4 };
    _thing setVariable [_name, _value, true];
    HS_dirty = true;
    call HS_fnc_powerTick;
}] call CBA_fnc_addEventHandler;
["HS_salvaged", {
    params ["_wreck", ["_who", objNull], ["_got", ""]];
    if (isNull _wreck) exitWith {};
    // counted here: things that belong to the map can't keep variables
    HS_used = HS_used select { !isNull (_x select 0) };
    private _i = HS_used findIf { (_x select 0) isEqualTo _wreck };
    if (_i < 0) then { _i = HS_used pushBack [_wreck, 0] };
    private _left = HS_wreckUses - 1 - (HS_used select _i select 1);
    HS_used set [_i, [_wreck, (HS_used select _i select 1) + 1]];
    if (!isNull _who) then { ["HS_lockReply", [_got + ([format [". %1 more to get here", _left], ". Nothing left of it"] select (_left < 1))], _who] call CBA_fnc_targetEvent };
    if (_left > 0) exitWith {};
    HS_used deleteAt _i;
    ["HS_debris", [getPosATL _wreck]] call CBA_fnc_globalEvent;
    if (_wreck in nearestTerrainObjects [_wreck, [], 3, false, true]) then { // part of the map: it can only be hidden
        private _at = getPosATL _wreck;
        HS_wrecks pushBackUnique [round ((_at select 0) * 10) / 10, round ((_at select 1) * 10) / 10];
        HS_dirty = true;
        _wreck hideObjectGlobal true;
    } else { deleteVehicle _wreck };
}] call CBA_fnc_addEventHandler;
["HS_broken", {
    params ["_piece"];
    private _at = getPosATL _piece;
    HS_pieces = HS_pieces - [_piece];
    deleteVehicle _piece;
    HS_dirty = true;
    ["HS_debris", [_at]] call CBA_fnc_globalEvent;
}] call CBA_fnc_addEventHandler;

[{ call HS_fnc_powerTick }, 5] call CBA_fnc_addPerFrameHandler;
[] spawn HS_fnc_load;
[{ if (HS_dirty && HS_loaded) then { call HS_fnc_save } }, 60] call CBA_fnc_addPerFrameHandler;
[{ if (HS_loaded) then { HS_dirty = true } }, 300] call CBA_fnc_addPerFrameHandler; // what is inside the crates changes unseen
addMissionEventHandler ["Ended", { if (HS_loaded) then { call HS_fnc_save } }];
addMissionEventHandler ["MPEnded", { if (HS_loaded) then { call HS_fnc_save } }];
addMissionEventHandler ["HandleDisconnect", { HS_dirty = true; false }];
