// One swing of the axe. What it hits is decided when the blade lands, by where you look then.
if (HS_busy || { !isNull HS_ghost } || { time < HS_nextSwing } || { !alive player } || { currentWeapon player != "HS_Axe" } || { !isNull objectParent player }) exitWith {};
if (toLower gestureState player == "hs_swing") exitWith {}; // the last one is still going
HS_nextSwing = time + 0.8;
["HS_swung", [player]] call CBA_fnc_globalEvent;
[{
    // no swing to be seen, no hit
    if (!alive player || { currentWeapon player != "HS_Axe" } || { toLower gestureState player != "hs_swing" }) exitWith {};
    private _hit = [eyePos player, getCameraViewDirection player, player] call HS_fnc_treeAt;
    if (_hit isEqualTo []) exitWith {};
    ["HS_chipped", [_hit select 1, (_hit select 1) vectorFromTo (eyePos player)]] call CBA_fnc_globalEvent;
    addCamShake [1.6, 0.25, 18];
    ["HS_cut", [player, _hit select 0, _hit select 2, _hit select 3]] call CBA_fnc_serverEvent;
}, [], 0.4] call CBA_fnc_waitAndExecute;
