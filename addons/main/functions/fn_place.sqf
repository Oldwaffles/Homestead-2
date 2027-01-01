// Carry a see-through copy of a piece and put it down. Keys: Q/E turn, R/F height, T snapping, left mouse places, Backspace stops.
params ["_item"];
if (!isNull (missionNamespace getVariable ["HS_ghost", objNull])) exitWith {};
private _class = getText (configFile >> "CfgWeapons" >> _item >> "hs_places");
if (_class == "") exitWith {};
HS_ghosting = true;
HS_ghost = _class createVehicleLocal [0, 0, 0];
HS_ghosting = false;
HS_ghost setVariable ["hs_ghost", true];
HS_ghost enableSimulation false;
HS_ghost allowDamage false;
player disableCollisionWith HS_ghost;
HS_ghostItem = _item;
HS_ghostClass = _class;
HS_ghostTurn = 0;
HS_ghostFlip = false;
HS_ghostLift = 0;
HS_ghostWhy = "";
if (isNil "HS_snapOn") then { HS_snapOn = true };
HS_ghostSnapped = false;
HS_ghostSpot = [];
HS_ghostLook = 0;
HS_ghostNext = 0;
private _display = findDisplay 46;
private _text = _display ctrlCreate ["RscStructuredText", -1];
uiNamespace setVariable ["HS_ghostText", _text]; // controls may not be kept in the mission's own variables
_text ctrlSetPosition [safeZoneX + safeZoneW * 0.35, safeZoneY + safeZoneH * 0.8, safeZoneW * 0.3, safeZoneH * 0.11];
_text ctrlSetBackgroundColor [0.07, 0.06, 0.05, 0.7];
_text ctrlCommit 0;
HS_ghostKeys = _display displayAddEventHandler ["KeyDown", {
    params ["", "_key"];
    switch (_key) do {
        case 16: { if (HS_ghostSnapped) then { HS_ghostFlip = !HS_ghostFlip } else { HS_ghostTurn = HS_ghostTurn - 15 }; true };
        case 18: { if (HS_ghostSnapped) then { HS_ghostFlip = !HS_ghostFlip } else { HS_ghostTurn = HS_ghostTurn + 15 }; true };
        case 19: { HS_ghostLift = (HS_ghostLift + 0.1) min 3; true };
        case 33: { HS_ghostLift = (HS_ghostLift - 0.1) max -1.5; true };
        case 20: { HS_snapOn = !HS_snapOn; true };
        case 14: { HS_ghostStop = true; true };
        default { false };
    };
}];
HS_ghostStop = false;
HS_ghostPut = false;
HS_ghostAction = player addAction ["", { HS_ghostPut = true }, nil, 0, false, true, "DefaultAction", "!isNull HS_ghost"];
HS_ghostFrame = [{
    private _end = {
        [HS_ghostFrame] call CBA_fnc_removePerFrameHandler;
        deleteVehicle HS_ghost;
        HS_ghost = objNull;
        ctrlDelete (uiNamespace getVariable ["HS_ghostText", controlNull]);
        (findDisplay 46) displayRemoveEventHandler ["KeyDown", HS_ghostKeys];
        player removeAction HS_ghostAction;
    };
    if (HS_ghostStop || { !alive player } || { lifeState player == "INCAPACITATED" } || { !isNull objectParent player }) exitWith _end;
    private _cfg = configFile >> "CfgVehicles" >> HS_ghostClass;
    private _kind = getText (_cfg >> "hs_kind");
    private _reach = getNumber (_cfg >> "hs_reach");
    private _eye = eyePos player;
    private _far = _eye vectorAdd ((getCameraViewDirection player) vectorMultiply _reach);
    private _hit = lineIntersectsSurfaces [_eye, _far, player, HS_ghost, true, 1, "GEOM", "FIRE"];
    private _aim = if (_hit isEqualTo []) then { _far } else { _hit select 0 select 0 };
    private _dir = getDir player + HS_ghostTurn;
    HS_ghostSnapped = false;
    if (diag_tickTime > HS_ghostLook) then { // 20 times a second is plenty, and in a big base it is real work
        HS_ghostLook = diag_tickTime + 0.05;
        HS_ghostSpot = if (HS_snapOn && _kind != "deco") then { [HS_ghostClass, _aim, _dir, HS_ghostFlip, _eye] call HS_fnc_snap } else { [] };
    };
    private _spot = HS_ghostSpot;
    if (_spot isNotEqualTo []) then {
        HS_ghostSnapped = _kind != "fence";
        HS_ghost setDir (_spot select 1);
        HS_ghost setVectorUp [0, 0, 1];
        HS_ghost setPosWorld ((_spot select 0) vectorAdd [0, 0, [0, HS_ghostLift] select (_kind == "fence")]);
    } else {
        // down to whatever is under the aim point: a table, a floor or the ground
        private _down = lineIntersectsSurfaces [_aim vectorAdd [0, 0, 0.3], _aim vectorAdd [0, 0, -6], player, HS_ghost, true, 1, "GEOM", "FIRE"];
        private _z = if (_down isEqualTo []) then { getTerrainHeightASL _aim } else { _down select 0 select 0 select 2 };
        if (_kind == "fence") then { _z = getTerrainHeightASL _aim };
        if (_kind == "floor") then { // clear of the highest corner
            { _z = _z max (getTerrainHeightASL (_aim getPos [2.83, _dir + _x])) } forEach [45, 135, 225, 315];
            _z = _z + 0.12;
        };
        HS_ghost setDir _dir;
        HS_ghost setVectorUp [0, 0, 1];
        if (_kind == "deco" && { !(HS_ghost isKindOf "HS_Piece") }) then {
            HS_ghost setPosASL [_aim select 0, _aim select 1, _z + HS_ghostLift];
        } else {
            HS_ghost setPosWorld [_aim select 0, _aim select 1, _z + HS_ghostLift];
        };
    };
    if (diag_tickTime > HS_ghostNext) then {
        HS_ghostNext = diag_tickTime + 0.25;
        HS_ghostWhy = [getPosASL HS_ghost] call HS_fnc_buildCheck;
        private _left = ([] call HS_fnc_have) getOrDefault [HS_ghostItem, 0];
        if (_left < 1) then { HS_ghostStop = true };
        (uiNamespace getVariable ["HS_ghostText", controlNull]) ctrlSetStructuredText parseText format ["<t align='center' size='1.1'>%1 (%2 left)</t><br/><t align='center' color='%3'>%4</t><br/><t align='center' size='0.85'>Left mouse: place    Q / E: turn    R / F: height    T: snapping %5    Backspace: done</t>",
            getText (_cfg >> "displayName"), _left, ["#E07A5F", "#A7C97A"] select (HS_ghostWhy == ""), [HS_ghostWhy, ["Ready", "Snapped"] select (_spot isNotEqualTo [])] select (HS_ghostWhy == ""), ["off", "on"] select HS_snapOn];
        // the box grows to fit its text, whatever the screen and interface size
        private _box = uiNamespace getVariable ["HS_ghostText", controlNull];
        private _tall = (ctrlTextHeight _box) + 0.01;
        _box ctrlSetPosition [safeZoneX + safeZoneW * 0.35, safeZoneY + safeZoneH * 0.92 - _tall, safeZoneW * 0.3, _tall];
        _box ctrlCommit 0;
        private _tint = ["#(argb,8,8,3)color(1,0.25,0.15,0.6,co)", "#(argb,8,8,3)color(0.35,0.9,0.4,0.6,co)"] select (HS_ghostWhy == "");
        { HS_ghost setObjectTexture [_forEachIndex, _tint] } forEach getObjectTextures HS_ghost;
    };
    if (HS_ghostPut) then {
        HS_ghostPut = false;
        if (HS_ghostWhy != "") exitWith { [HS_ghostWhy] call CBA_fnc_notify };
        [[[HS_ghostItem, 1]], [HS_ghostClass, HS_ghostItem, getPosWorld HS_ghost, vectorDir HS_ghost, vectorUp HS_ghost], { ["HS_place", [player] + _this] call CBA_fnc_serverEvent }] call HS_fnc_pay;
        HS_ghostFlip = false;
        HS_ghostNext = diag_tickTime + 0.4;
        HS_ghostLook = 0;
    };
}, 0] call CBA_fnc_addPerFrameHandler;
