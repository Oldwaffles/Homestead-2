// Server: an axe landed on a tree. Cuts add up, whoever makes them; the last one fells it and gives the logs.
params ["_who", "_tree", "_logs", "_needs"];
if (isNull _tree || { damage _tree >= 1 } || { isObjectHidden _tree }) exitWith {};
HS_cuts = HS_cuts select { time - (_x select 2) < 300 };
private _i = HS_cuts findIf { (_x select 0) isEqualTo _tree };
if (_i < 0) then { _i = HS_cuts pushBack [_tree, 0, time] };
private _n = (HS_cuts select _i select 1) + 1;
if (_n < _needs) exitWith { HS_cuts set [_i, [_tree, _n, time]] };
HS_cuts deleteAt _i;
private _at = getPosATL _tree;
_tree setDamage 1;
[{ if (!isNull _this) then { _this hideObjectGlobal true } }, _tree, 6] call CBA_fnc_waitAndExecute; // it falls, lies there a moment, then it is gone. Some kinds never fall.
HS_trees pushBack [round ((_at select 0) * 10) / 10, round ((_at select 1) * 10) / 10];
HS_dirty = true;
if (!isNull _who) then { ["HS_give", [[["HS_Log", _logs]], format ["+%1 %2", _logs, ["logs", "log"] select (_logs == 1)], true], _who] call CBA_fnc_targetEvent };
