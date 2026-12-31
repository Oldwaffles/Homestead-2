// The right-hand side of the menu. Given a recipe it returns why it can't be made here ("" if it can).
params [["_cfg", configNull]];
private _bench = { getNumber (configOf _x >> "hs_bench") > 0 };
private _place = {
    switch (getNumber (_this >> "bench")) do {
        case 1: { ["", "Stand next to a workbench"] select ((nearestObjects [player, ["HS_Workbench"], 6]) isEqualTo []) };
        case 2: { ["", "Stand next to a tree or bush"] select ((nearestTerrainObjects [player, ["TREE", "SMALL TREE", "BUSH"], 12, false, true]) isEqualTo []) };
        default { "" };
    }
};
if (_cfg isEqualType configNull && { !isNull _cfg }) exitWith { _cfg call _place };
private _display = uiNamespace getVariable ["HS_menu", displayNull];
if (isNull _display) exitWith { "" };
private _list = _display displayCtrl 86103;
private _info = _display displayCtrl 86105;
private _go = _display displayCtrl 86106;
private _go5 = _display displayCtrl 86107;
private _row = lbCurSel _list;
private _build = HS_tab == "build";
_go ctrlSetText (["Craft", "Place"] select _build);
_go5 ctrlShow !_build;
(_display displayCtrl 86110) ctrlSetText (["No workbench nearby  ", "Workbench in reach  "] select ((nearestObjects [player, ["HS_Workbench"], 6]) isNotEqualTo []));
if (_row < 0) exitWith {
    (_display displayCtrl 86104) ctrlSetText "";
    _info ctrlSetStructuredText parseText (["", "Nothing to place yet.<br/><br/>Craft a kit at a workbench first."] select _build);
    _go ctrlEnable false;
    _go5 ctrlEnable false;
    ""
};
private _pick = _list lbData _row;
private _shop = (_pick select [0, 5]) == "shop:";
private _item = if (_shop) then { _pick select [5] } else { _pick };
private _itemCfg = configFile >> "CfgWeapons" >> _item;
(_display displayCtrl 86104) ctrlSetText getText (_itemCfg >> "picture");
private _text = format ["<t size='1.25' font='RobotoCondensedBold'>%1</t><br/>", getText (_itemCfg >> "displayName")];
if (_shop) exitWith {
    private _price = round (getNumber (configFile >> "CfgHomestead" >> "Shop" >> _item >> "price") * HS_shopPrice);
    _info ctrlSetStructuredText parseText (_text + format ["Price: $%1<br/>You have: $%2", _price, player getVariable ["moneyX", 0]]);
    _go ctrlSetText "Buy"; _go5 ctrlSetText "Buy 5";
    _go ctrlEnable (player getVariable ["moneyX", 0] >= _price);
    _go5 ctrlEnable (player getVariable ["moneyX", 0] >= _price * 5);
    ""
};
_go5 ctrlSetText "Craft 5";
if (_build) exitWith {
    _info ctrlSetStructuredText parseText (_text + "Pieces snap to each other as you build.<br/>Kits in crates close by are used too.");
    _go ctrlEnable true;
    ""
};
_cfg = configFile >> "CfgHomestead" >> "Recipes" >> _pick;
private _have = [] call HS_fnc_have;
private _most = 5;
{
    _x params ["_need", "_n"];
    _n = ceil (_n * HS_cost);
    private _got = _have getOrDefault [_need, 0];
    _most = _most min floor (_got / _n);
    _text = _text + format ["<t color='%1'>%2: %3 / %4</t><br/>", ["#E07A5F", "#A7C97A"] select (_got >= _n), getText (configFile >> "CfgWeapons" >> _need >> "displayName"), _got, _n];
} forEach getArray (_cfg >> "needs");
if (getNumber (_cfg >> "count") > 1) then { _text = _text + format ["Makes %1<br/>", getNumber (_cfg >> "count")] };
if (getText (_cfg >> "note") != "") then { _text = _text + "<br/>" + getText (_cfg >> "note") + "<br/>" };
private _where = _cfg call _place;
if (_where != "") then { _text = _text + "<br/><t color='#E8B467'>" + _where + "</t>" };
_info ctrlSetStructuredText parseText _text;
_go ctrlEnable (_most >= 1 && _where == "");
_go5 ctrlEnable (_most >= 5 && _where == "");
_where
