// Server: waits until we know which campaign this is, then puts the saved base back.
private _start = time;
private _antistasi = false;
waitUntil {
    sleep 0.5;
    _antistasi = "antistasi" in toLower missionName || { !isNil "A3A_backgroundInitDone" } || { !isNil "A3A_startupState" };
    if (_antistasi) then { !isNil "serverInitDone" } else { time - _start > 3 }
};
private _old = "";
private _id = if (_antistasi && { !isNil "A3A_saveTarget" }) then {
    if (count A3A_saveTarget > 3) then { _old = format ["HS_base_%1_%2", worldName, A3A_saveTarget select 3] }; // Antistasi just renamed an old save
    A3A_saveTarget select 1
} else { missionName };
HS_saveName = format ["HS_base_%1_%2", worldName, _id];
private _data = profileNamespace getVariable [HS_saveName, []];
if (_data isEqualTo [] && { _old != "" }) then { _data = profileNamespace getVariable [_old, []] };
if (HS_saveBases && { _data isNotEqualTo [] }) then {
    _data params ["", "_all", "_trees", ["_wrecks", []]];
    HS_trees = +_trees;
    HS_wrecks = +_wrecks;
    { { if ("wreck" in toLower ((getModelInfo _x) select 0)) then { _x hideObjectGlobal true } } forEach (nearestTerrainObjects [_x, [], 0.6, false, true]) } forEach HS_wrecks;
    { { hideObjectGlobal _x } forEach (nearestTerrainObjects [_x, ["TREE", "SMALL TREE", "BUSH"], 0.6, false, true]) } forEach HS_trees;
    {
        _x params ["_class", "_at", "_dir", "_up", "_more"];
        if (isClass (configFile >> "CfgVehicles" >> _class)) then {
            private _new = createVehicle [_class, ASLToATL _at, [], 0, "CAN_COLLIDE"];
            _new setVectorDirAndUp [_dir, _up];
            _new setPosWorld _at;
            if (getText (configOf _new >> "hs_kind") == "deco" && { getNumber (configOf _new >> "hs_store") == 0 }) then { _new enableSimulationGlobal false }; // not crates: nothing can be taken out of a frozen one
            {
                _x params ["_name", "_value"];
                switch (_name) do {
                    case "cargo": { [_new, _value] call HS_fnc_unstore };
                    case "damage": { _new setDamage _value };
                    case "open": { if (_value) then { _new animateSource ["Door_1_source", 1, true] } };
                    case "hs_code": { _new setVariable [_name, _value] };
                    default { _new setVariable [_name, _value, true] };
                };
            } forEach _more;
        };
        if (_forEachIndex % 25 == 24) then { sleep 0.02 };
    } forEach _all;
};
HS_loaded = true;
publicVariable "HS_loaded";
call HS_fnc_powerTick;
diag_log text format ["Homestead: base '%1' ready with %2 pieces", HS_saveName, count HS_pieces];
