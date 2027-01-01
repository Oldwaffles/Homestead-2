// Every player's own machine.
if (!hasInterface) exitWith {};
["HS_paid", { // the server's answer about materials taken from crates
    params ["_id", "_ok"];
    private _job = HS_payments deleteAt _id;
    if (isNil "_job") exitWith {};
    _job params ["_own", "_args", "_done"];
    if (_ok) then { _args call _done } else {
        { [_x, _y] call HS_fnc_give } forEach _own;
        ["Someone else just used those materials"] call CBA_fnc_notify;
    };
}] call CBA_fnc_addEventHandler;
["HS_give", {
    params ["_things", ["_text", ""], ["_here", false]];
    private _where = [];
    { _where pushBackUnique ([_x select 0, _x select 1, _here] call HS_fnc_give) } forEach _things;
    if (_text == "" && { _things isNotEqualTo [] }) then { _text = "You got it back" };
    if (_text != "") then { [_text + (["", format [" (%1)", _where joinString ", "]] select (_where isNotEqualTo []))] call CBA_fnc_notify };
}] call CBA_fnc_addEventHandler;
["HS_swung", { // everyone sees and hears the swing
    params ["_who", ["_swing", "HS_Swing"]];
    if (isNull _who || { _who distance player > 200 }) exitWith {};
    _who playGesture _swing;
    [{ if (alive _this) then { playSound3D ["\hs\main\data\hs_swish.wav", _this, false, eyePos _this, 1.4, 0.9 + random 0.2, 25, 0, true] } }, _who, 0.42] call CBA_fnc_waitAndExecute;
}] call CBA_fnc_addEventHandler;
// whoever has the hammer in hand lets the left arm hang, and with either tool the trigger finger goes round the handle. Every machine sees to the people close to it, so nothing is sent.
[{
    {
        private _now = toLower gestureState _x;
        private _mine = ["", "HS_HammerHold", "HS_AxeHold"] select ((["HS_Hammer", "HS_Axe"] find currentWeapon _x) + 1);
        private _hold = _mine != "" && { alive _x } && { isNull objectParent _x } && { "sraswpst" in toLower animationState _x } && { !("slowwpst" in toLower animationState _x) } && { stance _x in ["STAND", "CROUCH"] } && { lifeState _x != "INCAPACITATED" }; // not while it is being drawn or held low
        if (_hold && { _now != toLower _mine } && { !(_x call HS_swinging) }) then { _x playGesture _mine };
        if (!_hold && { _now in ["hs_hammerhold", "hs_axehold"] }) then { _x playActionNow "GestureEmpty" };
    } forEach (allPlayers select { _x distance player < 150 });
}, 0.1] call CBA_fnc_addPerFrameHandler;
["HS_chipped", {
    params ["_at", "_back"];
    if (_at distance getPosASL player > 200) exitWith {};
    playSound3D [format ["A3\Sounds_F\weapons\hits\wood_%1.wss", 2 + floor random 7], objNull, false, _at, 4, 0.75 + random 0.1, 90, 0, true];
    for "_i" from 1 to 9 do {
        private _go = _back vectorMultiply (1 + random 1.8);
        drop [["\hs\main\data\hs_chip.p3d", 1, 0, 1], "", "SpaceObject", 1, 1.5 + random 1, ASLToAGL (_at vectorAdd (_back vectorMultiply 0.06)), _go vectorAdd [random 1.6 - 0.8, random 1.6 - 0.8, 0.8 + random 1.6], 4 + random 8, 12, 1, 0.05, [0.35 + random 0.6], [[1, 1, 1, 1]], [1], 0, 0, "", "", "", random 360, true, 0.2];
    };
}] call CBA_fnc_addEventHandler;
["HS_debris", {
    params ["_at"];
    private _dust = "#particlesource" createVehicleLocal _at;
    _dust setParticleClass "HouseDestrSmokeLongSmall";
    playSound3D ["A3\Sounds_F\weapons\hits\wood_6.wss", objNull, false, ATLToASL _at, 5, 0.7, 150, 0, true];
    [{ deleteVehicle _this }, _dust, 2] call CBA_fnc_waitAndExecute;
}] call CBA_fnc_addEventHandler;
["HS_lockReply", { params ["_text"]; [_text] call CBA_fnc_notify }] call CBA_fnc_addEventHandler;
[{ call HS_fnc_lampTick }, 1] call CBA_fnc_addPerFrameHandler;

[{ [true] call HS_fnc_lockTick }, 0.5] call CBA_fnc_addPerFrameHandler;
[{ if (HS_locks isNotEqualTo []) then { [false] call HS_fnc_lockTick } }, 0] call CBA_fnc_addPerFrameHandler;

HS_look = objNull;
HS_lockClose = false; // is there a code lock to fit, carried or in a crate close by?
[{
    HS_look = objNull;
    if (!alive player || { !isNull objectParent player } || HS_busy) exitWith {};
    private _eye = eyePos player;
    private _hit = lineIntersectsSurfaces [_eye, _eye vectorAdd ((getCameraViewDirection player) vectorMultiply 4), player, objNull, true, 1, "VIEW", "FIRE"];
    if (_hit isNotEqualTo []) then { HS_look = _hit select 0 select 2 };
    if (isNull HS_look && { !isNull cursorObject } && { cursorObject distance player < 6 }) then { HS_look = cursorObject };
    if (!isNull HS_look) then { // looking at a lock means the door it is on
        private _lock = HS_locks findIf { HS_look in (_x select 1) };
        if (_lock >= 0) then { HS_look = HS_locks select _lock select 0 };
        HS_lockClose = isArray (configOf HS_look >> "hs_lockAt") && { !(HS_look getVariable ["hs_locked", false]) } && { ([] call HS_fnc_have) getOrDefault ["HS_CodeLock", 0] > 0 };
    };
}, 0.2] call CBA_fnc_addPerFrameHandler;
["unit", { [_this select 0] call HS_fnc_actions }, true] call CBA_fnc_addPlayerEventHandler;
[{ [player] call HS_fnc_actions }, 1] call CBA_fnc_addPerFrameHandler;
