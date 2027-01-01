// One swing of the axe or the hammer. What it hits is decided when it lands, by where you look then.
if (HS_busy || { !isNull HS_ghost } || { time < HS_nextSwing } || { !alive player } || { !(currentWeapon player in ["HS_Axe", "HS_Hammer"]) } || { !isNull objectParent player }) exitWith {};
if (player call HS_swinging) exitWith {}; // the last one is still going
// the whole body swings when you stand still; on the move the legs keep walking
private _tool = currentWeapon player;
if (_tool == "HS_Hammer" && { "slowwpst" in toLower animationState player }) exitWith { // held low: up first, or the whole body (and the view) would jump into the blow
    player action ["WeaponInHand", player];
    // on the way up the name holds both "slowwpst" and "sraswpst": wait until the first is gone, or this would call itself for ever
    [{ !("slowwpst" in toLower animationState player) }, { [] call HS_fnc_swing }, [], 2.5] call CBA_fnc_waitUntilAndExecute;
};
private _swing = ([["HS_HammerWalk", "HS_Hammer"], ["HS_SwingWalk", "HS_Swing"]] select (_tool == "HS_Axe")) select (stance player == "STAND" && { "mstp" in toLower animationState player });
private _cfg = configFile >> "CfgGesturesMale" >> "States" >> _swing;
HS_nextSwing = time - getNumber (_cfg >> "speed");
["HS_swung", [player, _swing]] call CBA_fnc_globalEvent;
[{
    // no swing to be seen, no hit
    params ["_tool"];
    if (!alive player || { currentWeapon player != _tool } || { !(player call HS_swinging) }) exitWith {};
    if (_tool == "HS_Hammer") exitWith {}; // frames come next
    private _hit = [eyePos player, getCameraViewDirection player, player] call HS_fnc_treeAt;
    if (_hit isEqualTo []) exitWith {};
    ["HS_chipped", [_hit select 1, (_hit select 1) vectorFromTo (eyePos player)]] call CBA_fnc_globalEvent;
    addCamShake [1.6, 0.25, 18];
    ["HS_cut", [player, _hit select 0, _hit select 2, _hit select 3]] call CBA_fnc_serverEvent;
}, [_tool], getNumber (_cfg >> "hs_lands")] call CBA_fnc_waitAndExecute;
