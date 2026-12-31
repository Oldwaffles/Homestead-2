// Server: code locks. The code itself stays on the server; players only see who has already entered it.
params ["_who", "_thing", "_what", "_code"];
if (isNull _thing) exitWith {};
private _uid = getPlayerUID _who;
private _say = { ["HS_lockReply", [_this], _who] call CBA_fnc_targetEvent };
private _shut = { if (getNumber (configOf _thing >> "hs_opens") > 0) then { _thing animateSource ["Door_1_source", 0] } };
private _users = _thing getVariable ["hs_users", []];
private _on = _thing getVariable ["hs_locked", false]; // is there a lock on it?
switch (_what) do {
    case "fit": {
        if (_on) exitWith { ["HS_give", [[["HS_CodeLock", 1]], "It already has a lock"], _who] call CBA_fnc_targetEvent };
        _thing setVariable ["hs_code", _code];
        _thing setVariable ["hs_users", [_uid], true];
        _thing setVariable ["hs_free", false, true];
        _thing setVariable ["hs_locked", true, true];
        call _shut;
        "Locked. It opens for you, and for anyone who enters the code" call _say;
    };
    case "enter": {
        if (_code != (_thing getVariable ["hs_code", ""])) exitWith { "Wrong code" call _say };
        _users pushBackUnique _uid;
        _thing setVariable ["hs_users", _users, true];
        "Right code. It opens for you from now on" call _say;
    };
    // the rest is only for those who know the code
    case "change": {
        if !(_on && { _uid in _users }) exitWith {};
        _thing setVariable ["hs_code", _code];
        _thing setVariable ["hs_users", [_uid], true];
        "New code set. Everyone else has to enter it again" call _say;
    };
    case "lock": {
        if !(_on && { _uid in _users }) exitWith {};
        _thing setVariable ["hs_free", false, true];
        call _shut;
        "Locked" call _say;
    };
    case "unlock": {
        if !(_on && { _uid in _users }) exitWith {};
        _thing setVariable ["hs_free", true, true];
        "Unlocked for everyone" call _say;
    };
    case "remove": {
        if !(_on && { _uid in _users }) exitWith {};
        _thing setVariable ["hs_locked", false, true];
        _thing setVariable ["hs_free", false, true];
        _thing setVariable ["hs_users", [], true];
        ["HS_give", [[["HS_CodeLock", 1]], "Code lock taken off"], _who] call CBA_fnc_targetEvent;
    };
};
HS_dirty = true;
