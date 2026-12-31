// Why something can't be built at this spot (ASL). "" means it can. Runs on players' machines and again on the server.
params ["_at"];
private _why = "";
if (surfaceIsWater _at && { (_at select 2) < 0.5 }) then { _why = "Not under water" };
if (HS_enemyDistance > 0 && { !isNil "serverInitDone" } && { !isNil "sidesX" } && { !isNil "teamPlayer" }) then {
    private _bases = [];
    { _bases append (missionNamespace getVariable [_x, []]) } forEach ["airportsX", "milbases", "outposts", "seaports", "factories", "resourcesX"];
    if (_bases findIf { sidesX getVariable [_x, sideUnknown] != teamPlayer && { ((getMarkerPos _x) distance2D _at) - (selectMax getMarkerSize _x) < HS_enemyDistance } } >= 0) then { _why = "Too close to an enemy base" };
};
_why
