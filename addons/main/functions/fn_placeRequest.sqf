// Server: puts the piece down for good, or gives the kit back.
params ["_who", "_class", "_item", "_at", "_dir", "_up"];
private _why = "";
if (getText (configFile >> "CfgVehicles" >> _class >> "hs_kit") != _item || { _item == "" }) then { _why = "That can't be built" };
HS_pieces = HS_pieces select { !isNull _x };
if (_why == "" && { HS_limit > 0 } && { count HS_pieces >= HS_limit }) then { _why = "The server's piece limit is reached" };
if (_why == "") then { _why = [_at] call HS_fnc_buildCheck };
if (_why != "") exitWith { ["HS_give", [[[_item, 1]], _why], _who] call CBA_fnc_targetEvent; objNull };
private _new = createVehicle [_class, ASLToATL _at, [], 0, "CAN_COLLIDE"];
_new setVectorDirAndUp [_dir, _up];
_new setPosWorld _at;
if (getText (configOf _new >> "hs_kind") == "deco" && { getNumber (configOf _new >> "hs_store") == 0 }) then { _new enableSimulationGlobal false }; // not crates: nothing can be taken out of a frozen one
if (_class == "HS_Generator") then { _new setVariable ["hs_fuel", 0, true] };
["HS_placed", [_new, _who]] call CBA_fnc_globalEvent;
call HS_fnc_powerTick;
_new
