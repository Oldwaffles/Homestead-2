// Doors, gates and code locks, from the player's side.
params ["_do", ["_thing", objNull]];
if (_do == "open") exitWith {
    if (!([_thing] call HS_fnc_allowed)) exitWith { ["enter", _thing] call HS_fnc_code };
    private _shut = _thing animationSourcePhase "Door_1_source" < 0.5;
    _thing animateSource ["Door_1_source", [0, 1] select _shut];
    [_thing, [["HS_DoorClose", "HS_DoorOpen"] select _shut, 50]] remoteExec ["say3D", [0, -2] select isDedicated];
};
if (_do in ["remove", "lock", "unlock"]) exitWith { ["HS_lock", [player, _thing, _do, ""]] call CBA_fnc_serverEvent };
if (_do in ["fit", "enter", "change"]) exitWith {
    HS_codeFor = [_do, _thing];
    if (createDialog "HS_CodeMenu") then {
        ((findDisplay 86200) displayCtrl 86201) ctrlSetText (["  Enter the 4-digit code", "  Choose a 4-digit code"] select (_do != "enter"));
        ctrlSetFocus ((findDisplay 86200) displayCtrl 86202);
    };
};
// the OK button
private _code = ctrlText ((findDisplay 86200) displayCtrl 86202);
if (count _code != 4 || { (toArray _code) findIf { _x < 48 || _x > 57 } >= 0 }) exitWith { ["Use four digits"] call CBA_fnc_notify };
closeDialog 1;
HS_codeFor params ["_what", "_target"];
private _send = { ["HS_lock", _this] call CBA_fnc_serverEvent };
private _args = [player, _target, _what, _code];
if (_what != "fit") exitWith { _args call _send };
if (!([[["HS_CodeLock", 1]], _args, _send] call HS_fnc_pay)) then { ["You have no code lock"] call CBA_fnc_notify };
