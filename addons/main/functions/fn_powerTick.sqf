// Server: burns fuel and decides which lights have power.
private _hours = (time - HS_lastPower) / 3600;
HS_lastPower = time;
private _running = [];
{
    if (_x getVariable ["hs_on", false]) then {
        private _fuel = 0 max ((_x getVariable ["hs_fuel", 0]) - _hours / HS_canHours);
        _x setVariable ["hs_fuel", _fuel, round (_fuel * 50) != round ((_x getVariable ["hs_told", -1]) * 50)];
        if (round (_fuel * 50) != round ((_x getVariable ["hs_told", -1]) * 50)) then { _x setVariable ["hs_told", _fuel] };
        if (_fuel <= 0) then { _x setVariable ["hs_on", false, true]; HS_dirty = true } else { _running pushBack _x };
    };
} forEach (HS_pieces select { !isNull _x && { typeOf _x == "HS_Generator" } });
{
    private _lamp = _x;
    private _lit = (_lamp getVariable ["hs_on", true]) && { getNumber (configOf _lamp >> "hs_lamp") == 2 || { _running findIf { _x distance _lamp <= HS_powerRange } >= 0 } };
    if (_lit isNotEqualTo (_lamp getVariable ["hs_lit", 0])) then { _lamp setVariable ["hs_lit", _lit, true] };
} forEach (HS_pieces select { !isNull _x && { getNumber (configOf _x >> "hs_lamp") > 0 } });
