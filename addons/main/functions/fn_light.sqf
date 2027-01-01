// Makes the light for a lamp, on this machine only. Returns it, and the bright spot you see by day.
// It stands free in the world: the game draws no light from a lamp that is frozen in place, nor from a light attached to one.
params ["_lamp"];
if (getNumber (configOf _lamp >> "hs_lamp") == 2) exitWith { // a lantern: soft and warm, all round
    private _light = "#lightpoint" createVehicleLocal [0, 0, 0];
    _light setLightColor [1, 0.72, 0.4];
    _light setLightAmbient [0.5, 0.34, 0.18];
    _light setLightIntensity 260;
    _light setLightAttenuation [0, 0, 0, 1.6, 7, 11];
    _light setLightDayLight true;
    _light setPosASL (_lamp modelToWorldWorld [0, 0, 0.12]);
    private _glow = createSimpleObject ["Sign_Sphere10cm_F", [0, 0, 0], true]; // light alone can't be seen in the sun
    _glow setObjectTexture [0, "#(argb,8,8,3)color(1,0.5,0.05,0.75,ca)"];
    (0 boundingBoxReal _lamp) params ["_low", "_high"];
    _glow setPosASL (_lamp modelToWorldWorld [((_low select 0) + (_high select 0)) / 2, ((_low select 1) + (_high select 1)) / 2, 0.065]);
    _glow setObjectScale 1.15; // round the glass
    [_light, _glow]
};
// a floodlight: from its glass, the way the glass points
private _cfg = ("true" configClasses (configOf _lamp >> "Reflectors")) param [0, configNull];
private _from = _lamp selectionPosition [getText (_cfg >> "position"), "Memory"];
private _to = _lamp selectionPosition [getText (_cfg >> "direction"), "Memory"];
if (_from isEqualTo [0, 0, 0] || { _from isEqualTo _to }) then { _from = [0, -0.23, 1]; _to = [0, -1.2, 0.9] };
private _light = "#lightreflector" createVehicleLocal [0, 0, 0];
_light setLightColor [1, 0.95, 0.85];
_light setLightAmbient [0.12, 0.11, 0.1];
_light setLightIntensity 5000;
_light setLightConePars [130, 70, 2];
_light setLightAttenuation [0, 0, 0, 0.6, 50, 70];
_light setLightDayLight true;
private _way = _lamp vectorModelToWorld (_from vectorFromTo _to);
_light setPosASL ((_lamp modelToWorldWorld _from) vectorAdd (_way vectorMultiply 0.1));
_light setVectorDirAndUp [_way, (_way vectorCrossProduct [0, 0, 1]) vectorCrossProduct _way];
[_light, objNull]
