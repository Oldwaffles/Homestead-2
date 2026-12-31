// Players' machines, every second: shows the lights as the server says, and hums next to running generators.
HS_lamps = HS_lamps select { !isNull _x };
{ if (isNull (_x select 0)) then { deleteVehicle (_x select 1) } } forEach HS_lights;
HS_lights = HS_lights select { !isNull (_x select 0) };
{
    if (typeOf _x == "HS_Generator") then {
        if (_x getVariable ["hs_on", false] && { _x distance player < 70 } && { time > (_x getVariable ["hs_hum", 0]) }) then {
            _x setVariable ["hs_hum", time + 3.6];
            _x say3D ["HS_Hum", 70, 1];
        };
    } else {
        private _lit = _x getVariable ["hs_lit", false];
        if (_lit isNotEqualTo (_x getVariable ["hs_seen", 0]) || { time > (_x getVariable ["hs_again", 0]) }) then {
            _x setVariable ["hs_seen", _lit];
            _x setVariable ["hs_again", time + 15];
            _x switchLight (["OFF", "ON"] select _lit); // only makes the glass glow: lamps that stand still give no light of their own
            private _lamp = _x;
            private _light = (HS_lights select { (_x select 0) == _lamp }) param [0, [objNull, objNull]] select 1;
            if (!isNull _light && { (_light distance _lamp) > 2 }) then { deleteVehicle _light; HS_lights = HS_lights select { (_x select 0) != _lamp } }; // the lamp was moved
            if (_lit && { isNull _light }) then { HS_lights pushBack [_lamp, [_lamp] call HS_fnc_light] };
            if (!_lit && { !isNull _light }) then { deleteVehicle _light; HS_lights = HS_lights select { (_x select 0) != _lamp } };
        };
    };
} forEach HS_lamps;
