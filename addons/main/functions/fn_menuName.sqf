// The short name for the menu: a wall is a wall, not a "Wall Kit".
private _name = getText (configFile >> "CfgWeapons" >> _this >> "displayName");
if (getText (configFile >> "CfgWeapons" >> _this >> "hs_places") != "" && { _name select [count _name - 4] == " Kit" }) then { _name select [0, count _name - 4] } else { _name }
