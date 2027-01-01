// The scroll-wheel entries. They belong to the player and look at what is in front of them.
// Called every second: Antistasi takes all entries off a player who was knocked down, and a new body after death has none.
params ["_me"];
if (isNull _me || { !alive _me }) exitWith {};
private _ids = _me getVariable ["hs_actionIds", []]; // [id, text]
private _now = actionIDs _me;
private _there = { (_x select 0) in _now && { ((_me actionParams (_x select 0)) select 0) == (_x select 1) } };
if (_ids isNotEqualTo [] && { _ids findIf { !(call _there) } < 0 }) exitWith {};
{ if (call _there) then { _me removeAction (_x select 0) } } forEach _ids;
_ids = [];
private _add = {
    params ["_text", "_code", "_when", ["_first", 2], ["_show", true]];
    _ids pushBack [_me addAction [_text, _code, nil, _first, _show, true, "", "_this == player && { !HS_busy } && { " + _when + " }"], _text];
};
private _opens = "!isNull HS_look && { getNumber (configOf HS_look >> 'hs_opens') > 0 }";
["<t color='#E8B467'>Open workbench</t>", { ["open"] call HS_fnc_menu }, "getNumber (configOf HS_look >> 'hs_bench') > 0", 6] call _add;
_ids pushBack [_me addAction ["Swing", { [] call HS_fnc_swing }, nil, 0, false, false, "DefaultAction", "_this == player && { !HS_busy } && { isNull HS_ghost } && { currentWeapon player in ['HS_Axe', 'HS_Hammer'] }"], "Swing"]; // the fire button, unless it is busy placing something
["Open", { ["open", HS_look] call HS_fnc_code }, _opens + " && { HS_look animationSourcePhase 'Door_1_source' < 0.5 }", 6] call _add;
["Close", { ["open", HS_look] call HS_fnc_code }, _opens + " && { HS_look animationSourcePhase 'Door_1_source' >= 0.5 }", 6] call _add;
private _lockable = "!isNull HS_look && { getNumber (configOf HS_look >> 'hs_opens') + getNumber (configOf HS_look >> 'hs_store') > 0 }";
private _has = _lockable + " && { HS_look getVariable ['hs_locked', false] }";
private _knows = _has + " && { [HS_look, true] call HS_fnc_allowed }";
["<t color='#E8B467'>Fit code lock</t>", { ["fit", HS_look] call HS_fnc_code }, _lockable + " && { !(HS_look getVariable ['hs_locked', false]) } && { HS_lockClose }", 5] call _add;
["<t color='#E8B467'>Enter code</t>", { ["enter", HS_look] call HS_fnc_code }, _has + " && { !([HS_look, true] call HS_fnc_allowed) }", 5.5] call _add;
["<t color='#E07A5F'>Lock</t>", { ["lock", HS_look] call HS_fnc_code }, _knows + " && { HS_look getVariable ['hs_free', false] }", 5] call _add;
["<t color='#A7C97A'>Unlock for everyone</t>", { ["unlock", HS_look] call HS_fnc_code }, _knows + " && { !(HS_look getVariable ['hs_free', false]) }", 5] call _add;
["Change code", { ["change", HS_look] call HS_fnc_code }, _knows, 1.5, false] call _add;
["Take off code lock", { ["remove", HS_look] call HS_fnc_code }, _knows, 1.4, false] call _add;
private _gen = "getNumber (configOf HS_look >> 'hs_power') > 0";
["Start generator", { ["HS_set", [HS_look, "hs_on", true]] call CBA_fnc_serverEvent }, _gen + " && { !(HS_look getVariable ['hs_on', false]) } && { HS_look getVariable ['hs_fuel', 0] > 0 }", 5] call _add;
["<t color='#E07A5F'>No fuel: how to fill it</t>", { ["Make a fuel can at a workbench, fill it at a vehicle, then pour it in here"] call CBA_fnc_notify }, _gen + " && { HS_look getVariable ['hs_fuel', 0] <= 0 }", 4] call _add;
["Stop generator", { ["HS_set", [HS_look, "hs_on", false]] call CBA_fnc_serverEvent }, _gen + " && { HS_look getVariable ['hs_on', false] }", 5] call _add;
["Check fuel", { [format ["Fuel left: %1 hours", ((HS_look getVariable ["hs_fuel", 0]) * HS_canHours) toFixed 1]] call CBA_fnc_notify }, _gen, 2, false] call _add;
["Pour in fuel can", {
    if (HS_look getVariable ["hs_fuel", 0] > 3.05) exitWith { ["The generator is full"] call CBA_fnc_notify };
    player removeItem "HS_Can_Full";
    ["HS_Can_Empty", 1] call HS_fnc_give;
    ["HS_set", [HS_look, "hs_fuel", 1]] call CBA_fnc_serverEvent;
}, _gen + " && { 'HS_Can_Full' in items player }", 5] call _add;
["Fill fuel can", {
    private _from = HS_look;
    if (_from isKindOf "AllVehicles") then { [_from, 0 max (fuel _from - 0.15)] remoteExecCall ["setFuel", _from] };
    player removeItem "HS_Can_Empty";
    ["HS_Can_Full", 1] call HS_fnc_give;
}, "'HS_Can_Empty' in items player && { !isNull HS_look } && { (HS_look isKindOf 'LandVehicle' && { alive HS_look } && { fuel HS_look > 0.15 }) || { getFuelCargo HS_look > 0 } || { 'fuelstation' in toLower ((getModelInfo HS_look) select 0) } }", 5] call _add;
private _lamp = "getNumber (configOf HS_look >> 'hs_lamp') > 0";
["<t color='#E07A5F'>No power: why?</t>", { [format ["It needs a running generator within %1 m", HS_powerRange]] call CBA_fnc_notify }, "getNumber (configOf HS_look >> 'hs_lamp') == 1 && { !(HS_look getVariable ['hs_lit', false]) } && { HS_look getVariable ['hs_on', true] }", 5.5] call _add;
["Switch on", { ["HS_set", [HS_look, "hs_on", true]] call CBA_fnc_serverEvent; ["Switched on"] call CBA_fnc_notify }, _lamp + " && { !(HS_look getVariable ['hs_on', true]) }", 5] call _add;
["Switch off", { ["HS_set", [HS_look, "hs_on", false]] call CBA_fnc_serverEvent; ["Switched off"] call CBA_fnc_notify }, _lamp + " && { HS_look getVariable ['hs_on', true] }", 5] call _add;
["<t color='#E8B467'>Salvage scrap</t>", { [HS_look] call HS_fnc_salvage }, "!isNull HS_look && { [HS_look, true] call HS_fnc_salvage }", 5] call _add;
["<t color='#C98B6B'>Pick up</t>", { ["ask", HS_look] call HS_fnc_dismantle }, "getText (configOf HS_look >> 'hs_kind') == 'deco' && { [HS_look, true] call HS_fnc_allowed }", 1, false] call _add;
["<t color='#C98B6B'>Dismantle</t>", { ["ask", HS_look] call HS_fnc_dismantle }, "HS_look isKindOf 'HS_Piece' && { getText (configOf HS_look >> 'hs_kind') != 'deco' } && { [HS_look, true] call HS_fnc_allowed }", 1, false] call _add;
_me setVariable ["hs_actionIds", _ids];
private _old = _me getVariable ["hs_opened", -1];
if (_old >= 0) then { _me removeEventHandler ["InventoryOpened", _old] };
_me setVariable ["hs_opened", _me addEventHandler ["InventoryOpened", {
    params ["", "_box", "_second"];
    if ([_box, _second] findIf { !isNull _x && { !([_x] call HS_fnc_allowed) } } >= 0) exitWith {
        ["It is locked. Look at it and choose Enter Code"] call CBA_fnc_notify;
        // saying no below is not always enough, so shut it as well
        [{ !isNull findDisplay 602 }, { (findDisplay 602) closeDisplay 2 }, [], 3] call CBA_fnc_waitUntilAndExecute;
        true
    };
    false
}]];
