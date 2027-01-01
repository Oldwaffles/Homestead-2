// Opens the menu, and does what its buttons and keys say. ["show", item] opens it at that thing ("shop:" + item for the shop) and tells whether it is there.
params ["_do", ["_arg", ""]];
if (_do == "show") exitWith {
    HS_tab = if ((_arg select [0, 5]) == "shop:") then { "Shop" } else { getText (configFile >> "CfgHomestead" >> "Recipes" >> _arg >> "group") };
    HS_pick = _arg;
    if (isNull (uiNamespace getVariable ["HS_menu", displayNull])) then { ["open"] call HS_fnc_menu } else { call HS_fnc_menuFill };
    !isNull (uiNamespace getVariable ["HS_menu", displayNull]) && { HS_pick == _arg }
};
if (_do == "open") exitWith {
    if (!alive player || HS_busy || { !isNull objectParent player } || { !isNull (uiNamespace getVariable ["HS_menu", displayNull]) }) exitWith {};
    if (createDialog "HS_Menu") then { call HS_fnc_menuFill };
};
private _display = uiNamespace getVariable ["HS_menu", displayNull];
if (isNull _display) exitWith {};
private _list = _display displayCtrl 86103;
if (_do == "key") exitWith { // arrows move between tiles, Q and E between tabs, Enter does the next step
    private _step = switch (_arg) do { case 203: { -1 }; case 205: { 1 }; case 200: { -4 }; case 208: { 4 }; default { 0 } };
    if (_step != 0) exitWith {
        private _to = lbCurSel _list + _step;
        if (_to >= 0 && { _to < lbSize _list }) then { _list lbSetCurSel _to };
        true
    };
    if (_arg in [16, 18]) exitWith {
        private _tabs = (_display getVariable "hs_tabs") apply { _x select 0 };
        HS_tab = _tabs select (((_tabs find HS_tab) + ([-1, 1] select (_arg == 18)) + count _tabs) mod count _tabs);
        call HS_fnc_menuFill;
        true
    };
    if (_arg in [28, 156]) exitWith { [["go", "place"] select (ctrlShown (_display displayCtrl 86108) && ctrlEnabled (_display displayCtrl 86108))] call HS_fnc_menu; true };
    false
};
private _row = lbCurSel _list;
if (_row < 0) exitWith {};
private _pick = _list lbData _row;
private _times = [1, 5] select (_do == "go5");
if (_do == "place") exitWith {
    if (getText (configFile >> "CfgWeapons" >> _pick >> "hs_places") == "" || { (([] call HS_fnc_have) getOrDefault [_pick, 0]) < 1 }) exitWith {};
    closeDialog 1;
    [_pick] call HS_fnc_place;
};
if ((_pick select [0, 5]) == "shop:") exitWith {
    private _cfg = configFile >> "CfgHomestead" >> "Shop" >> (_pick select [5]);
    private _price = round (getNumber (_cfg >> "price") * HS_shopPrice) * _times;
    if (player getVariable ["moneyX", 0] < _price) exitWith { ["You can't afford that"] call CBA_fnc_notify };
    [-_price] call A3A_fnc_resourcesPlayer;
    private _where = [configName _cfg, getNumber (_cfg >> "count") * _times] call HS_fnc_give;
    [format ["+%1 %2 (%3)", getNumber (_cfg >> "count") * _times, getText (configFile >> "CfgWeapons" >> configName _cfg >> "displayName"), _where]] call CBA_fnc_notify;
    call HS_fnc_menuFill;
};
private _cfg = configFile >> "CfgHomestead" >> "Recipes" >> _pick;
private _where = [_cfg] call HS_fnc_menuShow;
if (_where != "") exitWith { [_where] call CBA_fnc_notify };
private _needs = (getArray (_cfg >> "needs")) apply { [_x select 0, ceil ((_x select 1) * HS_cost) * _times] };
private _have = [] call HS_fnc_have;
if (_needs findIf { (_have getOrDefault [_x select 0, 0]) < (_x select 1) } >= 0) exitWith { ["You don't have the materials"] call CBA_fnc_notify }; // a double click gets past the greyed button
closeDialog 1;
HS_busy = true;
player playMoveNow "AinvPknlMstpSnonWnonDnon_medic_1";
["Making " + getText (configFile >> "CfgWeapons" >> _pick >> "displayName"), getNumber (_cfg >> "seconds") * _times, { alive player }, {
    (_this select 0) params ["_cfg", "_needs", "_times"];
    HS_busy = false;
    player switchMove "";
    private _ok = [_needs, [_cfg, _times], {
        params ["_cfg", "_times"];
        private _where = [configName _cfg, getNumber (_cfg >> "count") * _times] call HS_fnc_give;
        [format ["+%1 %2 (%3)", getNumber (_cfg >> "count") * _times, getText (configFile >> "CfgWeapons" >> configName _cfg >> "displayName"), _where]] call CBA_fnc_notify;
        ["open"] call HS_fnc_menu;
    }] call HS_fnc_pay;
    if (!_ok) then { ["You don't have the materials any more"] call CBA_fnc_notify };
}, { HS_busy = false; player switchMove "" }, [_cfg, _needs, _times]] call CBA_fnc_progressBar;
