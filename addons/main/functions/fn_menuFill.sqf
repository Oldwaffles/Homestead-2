// Makes the tabs (from CfgHomestead >> Tabs) and the tiles of the open tab, keeping the chosen thing.
private _display = uiNamespace getVariable ["HS_menu", displayNull];
if (isNull _display) exitWith {};
private _list = _display displayCtrl 86103;
private _have = [] call HS_fnc_have;
private _shop = HS_shop && { !isNil "serverInitDone" } && { !isNil "A3A_fnc_resourcesPlayer" };
private _tabs = ("true" configClasses (configFile >> "CfgHomestead" >> "Tabs")) select { configName _x != "Shop" || _shop };
if (_tabs findIf { configName _x == HS_tab } < 0) then { HS_tab = configName (_tabs select 0) };
private _kits = ("getText (_x >> 'hs_places') != ''" configClasses (configFile >> "CfgWeapons")) select { configName _x in _have };
// measured from a control of the dialog itself, so that everything made here keeps in line with it
(ctrlPosition (_display displayCtrl 86120)) params ["_sx", "_sy", "_sw", "_sh"];
_sw = _sw / 0.386; _sh = _sh / 0.52; _sx = _sx - 0.230625 * _sw; _sy = _sy - 0.2144 * _sh;
private _gx = { _sx + _sw * _this }; private _gy = { _sy + _sh * _this };

// the tabs are made once
if (isNil { _display getVariable "hs_tabs" }) then {
    private _high = 0.0789 min (0.71 / count _tabs); private _i = -1;
    _display setVariable ["hs_tabs", _tabs apply {
        _i = _i + 1; private _y = 0.1456 + _high * _i;
        private _make = { params ["_class", "_px", "_py", "_pw", "_ph"]; private _c = _display ctrlCreate [_class, -1]; _c ctrlSetPosition [_px call _gx, _py call _gy, _sw * _pw, _sh * _ph]; _c ctrlCommit 0; _c };
        private _back = ["RscText", 0.15625, _y, 0.06, _high] call _make;
        private _mark = ["RscText", 0.15625, _y, 0.0019, _high] call _make;
        private _icon = ["RscPictureKeepAspect", 0.15625, _y + _high * 0.15, 0.06, _high * 0.42] call _make;
        _icon ctrlSetText getText (_x >> "icon");
        private _name = ["HS_Mid", 0.15625, _y + _high * 0.6, 0.06, _high * 0.3] call _make;
        _name ctrlSetText getText (_x >> "title"); _name ctrlSetFontHeight (_sh * 0.017);
        private _badge = ["HS_Badge", 0.19875, _y + _high * 0.085, 0.01375, 0.0222] call _make;
        private _hit = ["HS_Hit", 0.15625, _y, 0.06, _high] call _make;
        _hit setVariable ["hs_tab", configName _x];
        _hit ctrlAddEventHandler ["ButtonClick", { HS_tab = (_this select 0) getVariable "hs_tab"; call HS_fnc_menuFill }];
        [configName _x, _back, _mark, _icon, _name, _badge]
    }];
};
{
    _x params ["_id", "_back", "_mark", "_icon", "_name", "_badge"];
    private _on = _id == HS_tab; private _ink = [[0.64, 0.66, 0.68, 1], [0.89, 0.647, 0.29, 1]] select _on;
    _back ctrlSetBackgroundColor [0.141, 0.129, 0.11, [0, 1] select _on];
    _mark ctrlSetBackgroundColor [0.89, 0.647, 0.29, [0, 1] select _on];
    _icon ctrlSetTextColor _ink; _name ctrlSetTextColor _ink;
    private _n = 0; if (_id == "Place") then { { _n = _n + (_have get configName _x) } forEach _kits };
    _badge ctrlShow (_n > 0); _badge ctrlSetText str _n;
} forEach (_display getVariable "hs_tabs");

// what is in this tab: [item, its name in the list, can it be made, bought or placed]
private _rows = switch (HS_tab) do {
    case "Place": { _kits apply { [configName _x, configName _x, true] } };
    case "Shop": { ("true" configClasses (configFile >> "CfgHomestead" >> "Shop")) apply { [configName _x, "shop:" + configName _x, player getVariable ["moneyX", 0] >= getNumber (_x >> "price") * HS_shopPrice] } };
    default {
        (format ["getText (_x >> 'group') == '%1'", HS_tab] configClasses (configFile >> "CfgHomestead" >> "Recipes")) apply {
            [configName _x, configName _x, (getArray (_x >> "needs")) findIf { (_have getOrDefault [_x select 0, 0]) < ceil ((_x select 1) * HS_cost) } < 0]
        }
    };
};
(_display displayCtrl 86111) ctrlSetText getText (configFile >> "CfgHomestead" >> "Tabs" >> HS_tab >> "title");
(_display displayCtrl 86113) ctrlSetText (["", "Nothing to place yet. Craft a kit first."] select (_rows isEqualTo []));

// the strip with the wood
private _wood = HS_tab in ["Building", "Defence", "Furniture"];
{ (_display displayCtrl _x) ctrlShow _wood } forEach [86130, 86131, 86132, 86133, 86134, 86135, 86136];
if (_wood) then {
    private _all = _have getOrDefault ["HS_Plank", 0]; private _own = ([true] call HS_fnc_have) getOrDefault ["HS_Plank", 0]; private _near = _all - _own;
    (_display displayCtrl 86132) ctrlSetText format [["%1 planks", "%1 plank"] select (_all == 1), _all];
    (_display displayCtrl 86136) ctrlSetText format ["Crates and vehicles %1   ·   On you %2", _near, _own];
    private _long = 0.355; private _a = _long * _near / (_all max 1); private _gap = [0, 0.002] select (_near > 0 && _own > 0);
    (_display displayCtrl 86133) ctrlShow (_all == 0);
    { _x params ["_idc", "_from", "_w"]; private _c = _display displayCtrl _idc; _c ctrlShow (_w > 0); _c ctrlSetPosition [(0.240625 + _from) call _gx, 0.7911 call _gy, _sw * (_w max 0), _sh * 0.0078]; _c ctrlCommit 0 } forEach [[86134, 0, _a], [86135, _a + _gap, [0, _long - _a - _gap] select (_own > 0)]];
};

{ ctrlDelete _x } forEach flatten (_display getVariable ["hs_tiles", []]);
private _group = _display displayCtrl 86120;
HS_filling = true; private _i = -1;
lbClear _list;
_display setVariable ["hs_tiles", _rows apply {
    _x params ["_item", "_data", "_ok"];
    private _cfg = configFile >> "CfgWeapons" >> _item;
    _list lbSetData [_list lbAdd getText (_cfg >> "displayName"), _data];
    _i = _i + 1; private _x0 = _sw * 0.0954 * (_i mod 4); private _y0 = _sh * 0.1611 * floor (_i / 4);
    private _w = _sw * 0.0891; private _h = _sh * 0.15;
    private _make = { params ["_class", "_px", "_py", "_pw", "_ph"]; private _c = _display ctrlCreate [_class, -1, _group]; _c ctrlSetPosition [_x0 + _w * _px, _y0 + _h * _py, _w * _pw, _h * _ph]; _c ctrlCommit 0; _c };
    private _back = ["RscText", 0, 0, 1, 1] call _make;
    private _pic = ["RscPictureKeepAspect", 0.056, 0.06, 0.888, 0.65] call _make;
    _pic ctrlSetText getText (_cfg >> "picture"); _pic ctrlSetTextColor [1, 1, 1, [0.38, 1] select _ok];
    private _name = ["HS_Mid", 0, 0.77, 1, 0.19] call _make;
    _name ctrlSetText (_item call HS_fnc_menuName); _name ctrlSetTextColor ([[0.48, 0.5, 0.52, 1], [0.93, 0.91, 0.88, 1]] select _ok);
    private _n = _have getOrDefault [_item, 0];
    private _badge = ["HS_Badge", 0.79, 0.045, 0.17, 0.15] call _make;
    _badge ctrlSetText str _n; _badge ctrlShow (_n > 0 && HS_tab != "Shop");
    private _frame = ["RscFrame", 0, 0, 1, 1] call _make; _frame ctrlSetTextColor [0.89, 0.647, 0.29, 1];
    private _hit = ["HS_Hit", 0, 0, 1, 1] call _make;
    _hit setVariable ["hs_row", _i];
    _hit ctrlAddEventHandler ["ButtonClick", { private _l = (ctrlParent (_this select 0)) displayCtrl 86103; _l lbSetCurSel ((_this select 0) getVariable "hs_row"); ctrlSetFocus _l }];
    _hit ctrlAddEventHandler ["MouseButtonDblClick", { [{ [["go", "place"] select (HS_tab == "Place")] call HS_fnc_menu }] call CBA_fnc_execNextFrame }]; // later: it may remove this very tile
    [_back, _pic, _name, _badge, _frame, _hit]
}];
private _row = _rows findIf { (_x select 1) == HS_pick };
if (_rows isNotEqualTo []) then { _list lbSetCurSel (_row max 0) };
HS_filling = false;
call HS_fnc_menuShow;
ctrlSetFocus _list; // a button with the focus would look pressed
