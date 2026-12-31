// Server: writes the base to the server's profile, under the name of this campaign.
if (!HS_saveBases || { !HS_loaded }) exitWith {};
HS_dirty = false;
HS_pieces = HS_pieces select { !isNull _x && { alive _x } };
private _all = HS_pieces apply {
    private _more = [];
    private _thing = _x;
    { private _v = _thing getVariable _x; if (!isNil "_v") then { _more pushBack [_x, _v] } } forEach ["hs_on", "hs_fuel", "hs_locked", "hs_free", "hs_users", "hs_code"];
    if (getNumber (configOf _x >> "hs_opens") > 0) then { _more pushBack ["open", _x animationSourcePhase "Door_1_source" > 0.5] };
    if (getNumber (configOf _x >> "hs_store") > 0) then { _more pushBack ["cargo", [_x] call HS_fnc_store] };
    if (damage _x > 0) then { _more pushBack ["damage", damage _x] };
    [typeOf _x, getPosWorld _x, vectorDir _x, vectorUp _x, _more]
};
profileNamespace setVariable [HS_saveName, [1, _all, HS_trees, HS_wrecks]];
saveProfileNamespace;
diag_log text format ["Homestead: saved %1 pieces and %2 felled trees", count _all, count HS_trees];
