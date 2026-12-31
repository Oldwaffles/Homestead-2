// Fills the list for the open tab, keeping the chosen row.
private _display = uiNamespace getVariable ["HS_menu", displayNull];
if (isNull _display) exitWith {};
private _list = _display displayCtrl 86103;
private _old = _list lbData lbCurSel _list;
lbClear _list;
private _have = [] call HS_fnc_have;
private _put = {
    params ["_text", "_item", "_data", "_ok"];
    private _i = _list lbAdd _text;
    _list lbSetPicture [_i, getText (configFile >> "CfgWeapons" >> _item >> "picture")];
    _list lbSetData [_i, _data];
    _list lbSetColor [_i, [[0.62, 0.6, 0.57, 1], [1, 1, 1, 1]] select _ok];
    if (_data == _old) then { _list lbSetCurSel _i };
};
if (HS_tab == "build") then {
    {
        private _n = _have getOrDefault [configName _x, 0];
        if (_n > 0) then { [format ["%1  (%2)", getText (_x >> "displayName"), _n], configName _x, configName _x, true] call _put };
    } forEach ("getText (_x >> 'hs_places') != ''" configClasses (configFile >> "CfgWeapons"));
} else {
    {
        private _ok = (getArray (_x >> "needs")) findIf { (_have getOrDefault [_x select 0, 0]) < ceil ((_x select 1) * HS_cost) } < 0;
        [format ["%1", getText (configFile >> "CfgWeapons" >> configName _x >> "displayName")], configName _x, configName _x, _ok] call _put;
    } forEach ("true" configClasses (configFile >> "CfgHomestead" >> "Recipes"));
    if (HS_shop && { !isNil "serverInitDone" } && { !isNil "A3A_fnc_resourcesPlayer" }) then {
        { [format ["Buy %1 x%2", getText (configFile >> "CfgWeapons" >> configName _x >> "displayName"), getNumber (_x >> "count")], configName _x, "shop:" + configName _x, player getVariable ["moneyX", 0] >= getNumber (_x >> "price") * HS_shopPrice] call _put } forEach ("true" configClasses (configFile >> "CfgHomestead" >> "Shop"));
    };
};
if (lbCurSel _list < 0 && { lbSize _list > 0 }) then { _list lbSetCurSel 0 };
(_display displayCtrl 86101) ctrlSetBackgroundColor ([[0.2, 0.17, 0.14, 0.95], [0.42, 0.29, 0.16, 1]] select (HS_tab == "craft"));
(_display displayCtrl 86102) ctrlSetBackgroundColor ([[0.2, 0.17, 0.14, 0.95], [0.42, 0.29, 0.16, 1]] select (HS_tab == "build"));
call HS_fnc_menuShow;
