// Scrap from wrecks. With a second argument: only answers whether this can be salvaged.
params ["_wreck", ["_ask", false]];
private _model = toLower ((getModelInfo _wreck) select 0);
private _can = ("wreck" in _model || { _wreck isKindOf "AllVehicles" && { !(_wreck isKindOf "CAManBase") } && { !alive _wreck } }) && { !isObjectHidden _wreck };
if (_ask) exitWith { _can };
if (!_can || HS_busy) exitWith {};
HS_busy = true;
player playMoveNow "AinvPknlMstpSnonWnonDnon_medic_1";
["Salvaging", 8, { alive player && { player distance (_this select 0 select 0) < 15 } }, {
    HS_busy = false;
    player switchMove "";
    private _n = 3 + floor random 3;
    ["HS_Scrap", _n] call HS_fnc_give;
    private _more = "";
    if (random 1 < 0.45) then { ["HS_Parts", 1] call HS_fnc_give; _more = " and electrical parts" };
    ["HS_salvaged", [_this select 0 select 0, player, format ["+%1 scrap%2", _n, _more]]] call CBA_fnc_serverEvent; // the server counts, and takes an empty wreck away
}, { HS_busy = false; player switchMove "" }, [_wreck]] call CBA_fnc_progressBar;
