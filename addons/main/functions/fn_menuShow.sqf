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
if (isNull _display || { HS_filling }) exitWith { "" };
private _list = _display displayCtrl 86103;
private _info = _display displayCtrl 86105;
private _go = _display displayCtrl 86106;
private _go5 = _display displayCtrl 86107;
private _put = _display displayCtrl 86108;
private _row = lbCurSel _list;
private _near = (nearestObjects [player, ["HS_Workbench"], 6]) isNotEqualTo [];
(_display displayCtrl 86110) ctrlSetStructuredText parseText format ["<t align='right' color='#8F9499'><t color='%1' size='1.3'>•</t> %2</t>", ["#E0735A", "#9CC678"] select _near, ["No workbench nearby", "Workbench in reach"] select _near];
{
    private _on = _forEachIndex == _row;
    (_x select 0) ctrlSetBackgroundColor ([[0.165, 0.18, 0.196, 1], [0.227, 0.2, 0.145, 1]] select _on);
    (_x select 4) ctrlShow _on;
} forEach (_display getVariable ["hs_tiles", []]);
{ _x ctrlShow (_row >= 0) } forEach [_go, _go5, _put, _info, _display displayCtrl 86104, _display displayCtrl 86112];
{ ctrlDelete _x } forEach (_display getVariable ["hs_lines", []]); _display setVariable ["hs_lines", []];
private _note = _display displayCtrl 86114; _note ctrlSetStructuredText parseText "";
if (_row < 0) exitWith { "" };
private _pick = _list lbData _row;
HS_pick = _pick;
private _shop = (_pick select [0, 5]) == "shop:";
private _item = if (_shop) then { _pick select [5] } else { _pick };
private _itemCfg = configFile >> "CfgWeapons" >> _item;
private _have = [] call HS_fnc_have;
private _made = []; _display setVariable ["hs_lines", _made];
// measured from a control of the dialog itself, like the tiles
(ctrlPosition (_display displayCtrl 86120)) params ["_sx", "_sy", "_sw", "_sh"];
_sw = _sw / 0.386; _sh = _sh / 0.52; _sx = _sx - 0.230625 * _sw; _sy = _sy - 0.2144 * _sh;
private _y = 0;
private _line = { // one row: picture, name, amount on the right, a thin line under it
    params ["_of", "_name", "_right", "_ink"];
    private _make = { params ["_class", "_px", "_py", "_pw", "_ph"]; private _c = _display ctrlCreate [_class, -1]; _c ctrlSetPosition [_sx + _sw * _px, _y + _sh * _py, _sw * _pw, _sh * _ph]; _c ctrlCommit 0; _made pushBack _c; _c };
    (["RscPictureKeepAspect", 0.635, 0.0044, 0.02375, 0.0378] call _make) ctrlSetText getText (configFile >> "CfgWeapons" >> _of >> "picture");
    (["HS_Row", 0.66, 0.0083, 0.11, 0.03] call _make) ctrlSetText _name;
    private _c = ["HS_RowRight", 0.7306, 0.0083, 0.1022, 0.03] call _make; _c ctrlSetText _right; _c ctrlSetTextColor _ink;
    ["HS_Line", 0.635, 0.0461, 0.1931, 0.0011] call _make;
    _y = _y + _sh * 0.0467;
};
private _buttons = { // can it be made once, five times, and how many kits wait to be placed (-1: nothing to place)
    params ["_one", "_five", "_kits"];
    _go ctrlEnable _one; _go5 ctrlEnable _five;
    private _main = [0.89, 0.647, 0.29, 1]; private _plain = [0.149, 0.161, 0.173, 1];
    _put ctrlShow (_kits >= 0); _put ctrlEnable (_kits > 0);
    _put ctrlSetText (["Place", format ["Place  (%1)", _kits]] select (_kits > 0));
    { // the next step is the bright one
        _x params ["_c", "_bright"];
        _c ctrlSetBackgroundColor ([_plain, _main] select _bright);
        _c ctrlSetTextColor ([[0.925, 0.91, 0.882, 1], [0.09, 0.075, 0.043, 1]] select _bright);
    } forEach [[_put, _kits > 0], [_go, _kits <= 0 && _one]];
};
(_display displayCtrl 86104) ctrlSetText getText (_itemCfg >> "picture");
(_display displayCtrl 86112) ctrlSetText (_item call HS_fnc_menuName);
if (_shop) exitWith {
    private _cfg = configFile >> "CfgHomestead" >> "Shop" >> _item;
    private _price = round (getNumber (_cfg >> "price") * HS_shopPrice);
    private _money = player getVariable ["moneyX", 0];
    _info ctrlSetStructuredText parseText format ["<t color='#8F9499'>%1 in a pack</t><br/><br/>Price<t align='right'>$%2</t><br/>You have<t align='right' color='%4'>$%3</t>", getNumber (_cfg >> "count"), _price, _money, ["#E0735A", "#9CC678"] select (_money >= _price)];
    _go ctrlSetText "Buy";
    [_money >= _price, _money >= _price * 5, -1] call _buttons;
    ""
};
_go ctrlSetText "Craft";
_cfg = configFile >> "CfgHomestead" >> "Recipes" >> _pick;
private _places = getText (_itemCfg >> "hs_places");
private _hint = switch (true) do {
    case (getText (_cfg >> "note") != ""): { getText (_cfg >> "note") };
    case (_places == ""): { getText (_itemCfg >> "descriptionShort") };
    case (getText (configFile >> "CfgVehicles" >> _places >> "hs_kind") == "deco"): { "Put it down anywhere" };
    case (getText (configFile >> "CfgVehicles" >> _places >> "hs_kind") == "fence"): { "Lines up with the one next to it" };
    default { "Snaps to the pieces around it" };
};
_info ctrlSetStructuredText parseText format ["<t color='#8F9499'>%1</t>", _hint];
_y = (ctrlPosition _info select 1) + ((ctrlTextHeight _info + _sh * 0.008) max (_sh * 0.0398));
private _red = [0.878, 0.451, 0.353, 1]; private _green = [0.612, 0.776, 0.47, 1]; private _gold = [0.89, 0.647, 0.29, 1];
private _most = 999;
{
    _x params ["_need", "_n"];
    _n = ceil (_n * HS_cost);
    private _got = _have getOrDefault [_need, 0];
    _most = _most min floor (_got / _n);
    [_need, (_need call HS_fnc_menuName) + (["", "s"] select (_need in ["HS_Plank", "HS_Log"])), format ["%1 / %2", _got, _n], [_red, _green] select (_got >= _n)] call _line;
} forEach getArray (_cfg >> "needs");
if (getNumber (_cfg >> "count") > 1) then { [_item, "Makes", str getNumber (_cfg >> "count"), _gold] call _line };
if (_places != "" && { _most > 0 } && { _most < 999 }) then {
    private _word = toLower (_item call HS_fnc_menuName);
    if (_most != 1) then { _word = _word + (["s", "es"] select ((_word select [count _word - 2]) in ["ch", "sh", "ss"])) };
    [_item, "Enough for", format ["%1 %2", _most, _word], _gold] call _line;
};
private _where = _cfg call _place;
if (_where != "") then { _note ctrlSetStructuredText parseText ("<t color='#E3A54A'>" + _where + " to craft this</t>") };
(ctrlPosition _note) params ["_nx", "", "_nw"]; _note ctrlSetPosition [_nx, _y + _sh * 0.012, _nw, _sh * 0.085]; _note ctrlCommit 0;
_display setVariable ["hs_bottom", (_y + _sh * 0.012 + ctrlTextHeight _note - _sy) / _sh]; // how far down it goes, for the tests
[_most >= 1 && _where == "", _most >= 5 && _where == "", [_have getOrDefault [_item, 0], -1] select (_places == "")] call _buttons;
_where
