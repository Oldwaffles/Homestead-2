// Takes menu pictures of the game's own things (-Parts single -Script cutout): each once before black and once before gray, so that tools\cutout.ps1 can cut them out cleanly.
HS_log = { diag_log text ("HSTEST " + _this) };
waitUntil { sleep 0.2; !isNull player && { !isNull findDisplay 46 } && { time > 3 } };
player allowDamage false; setDate [2035, 6, 24, 10, 0]; 0 setOvercast 0.3; forceWeatherChange; setViewDistance 500; showHUD false;
private _up = (getPosASL player) vectorAdd [0, 0, 150];
private _board = "UserTexture10m_F" createVehicleLocal [0, 0, 0]; _board setPosASL (_up vectorAdd [0, 6, 0]); _board setDir 0;
private _cam = "camera" camCreate [0, 0, 0]; _cam cameraEffect ["internal", "back"]; showCinemaBorder false; setApertureNew [42, 42, 42, 1];
{
    _x params ["_class", "_turn"];
    private _o = createSimpleObject [_class, _up, true]; _o setDir _turn; _o setPosWorld _up; sleep 0.5;
    (boundingBoxReal _o) params ["_a", "_b"]; private _mid = _o modelToWorldWorld ((_a vectorAdd _b) vectorMultiply 0.5); private _size = (_a distance _b) max 0.3;
    _cam camSetPos ASLToAGL (_mid vectorAdd ([-0.25, -0.93, 0.38] vectorMultiply (_size * 3.2))); _cam camSetTarget ASLToAGL _mid; _cam camSetFov 0.36; _cam camCommit 0;
    private _far = vectorNormalized (_mid vectorDiff (_mid vectorAdd [-0.25, -0.93, 0.38])); _board setPosASL (_mid vectorAdd (_far vectorMultiply 4)); _board setVectorDirAndUp [_far vectorMultiply 1, [0, 0, 1] vectorDiff (_far vectorMultiply (_far select 2))];
    { _board setObjectTexture [0, format ["#(rgb,8,8,3)color(%1,%1,%1,1)", _forEachIndex * 0.5]]; sleep 1.2; screenshot format ["cut_%1_%2.png", _class, _forEachIndex]; sleep 0.6 } forEach [0, 1];
    (format ["%1 size %2", _class, _size]) call HS_log; deleteVehicle _o;
} forEach [["Land_CampingTable_F", 20], ["Land_CampingChair_V2_F", 150], ["Land_Camping_Light_F", 0], ["Land_PortableLight_single_F", 160], ["Land_Portable_generator_F", 30]];
"finished" call HS_log;