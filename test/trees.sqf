// Server alone: which kinds of tree and bush stand on the map, and can each be aimed at from an axe's reach?
HS_log = { diag_log text ("HSTEST " + _this) };
HS_check = { params ["_name", "_ok", ["_detail", ""]]; (format ["%1  %2  %3", ["FAIL", "PASS"] select _ok, _name, _detail]) call HS_log };
sleep 2;
waitUntil { sleep 0.2; !isNil "HS_loaded" };
// walk a grid round each one and look four ways: is there a spot from which the axe finds it?
private _kinds = createHashMap;
private _spots = 0; private _tries = 0; private _lost = [];
while { _spots < 60 } do {
    private _c = [random worldSize, random worldSize, 0];
    _tries = _tries + 1; if (_tries > 5000) exitWith { "ran out of places" call HS_log };
    if (!surfaceIsWater _c) then {
        _spots = _spots + 1;
        {
            private _type = _x;
            {
                private _m = toLower ((getModelInfo _x) select 0);
                private _k = _kinds getOrDefault [_m, [_type, 0, 0, 0, 0], true];
                _k set [1, (_k select 1) + 1];
                if (_k select 2 < 4) then {
                    _k set [2, (_k select 2) + 1];
                    private _o = _x; private _g = getPosASL _o; private _got = [];
                    private _s = [round ((_g select 0) * 10) / 10, round ((_g select 1) * 10) / 10]; // is it found again from the place that gets saved?
                    if !(_o in nearestTerrainObjects [_s, ["TREE", "SMALL TREE", "BUSH"], 0.6, false, true]) then { _lost pushBackUnique _m };
                    for "_i" from -7 to 7 step 0.7 do { for "_j" from -7 to 7 step 0.7 do { if (_got isEqualTo []) then {
                        private _eye = _g vectorAdd [_i, _j, 0]; _eye set [2, (getTerrainHeightASL _eye) + 1.6];
                        { if (_got isEqualTo []) then { private _h = [_eye, _x] call HS_fnc_treeAt; if (_h isNotEqualTo [] && { (_h select 0) isEqualTo _o || { (_h select 0) distance _o < 0.05 && { getModelInfo (_h select 0) isEqualTo getModelInfo _o } } }) then { _got = _h } } } forEach [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0.9, 0, -0.44], [-0.9, 0, -0.44], [0, 0.9, -0.44], [0, -0.9, -0.44]];
                    } } };
                    if (_got isEqualTo []) then { // why not? what do lines from all round, at four heights, meet?
                        private _seen = [];
                        { private _z = _x; { private _lod = _x; private _n = 0; private _other = 0;
                            for "_a" from 0 to 350 step 10 do { for "_r" from 0 to 12 step 1.5 do {
                                private _to = _g vectorAdd [_r * sin _a, _r * cos _a, 0]; _to set [2, (getTerrainHeightASL _to) + _z];
                                private _from = _to vectorAdd [1.6 * cos _a, -1.6 * sin _a, 0];
                                { if ((_x select 2) isEqualTo _o) then { _n = _n + 1 } else { _other = _other + 1 } } forEach (lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 4, _lod, "NONE"]);
                            } };
                            _seen pushBack [_z, _lod, _n, _other];
                        } forEach ["VIEW", "FIRE", "GEOM"] } forEach [0.5, 1, 1.6, 2.5];
                        (format ["missed %1 at %2: box %3, damage %4, hidden %5, up %6, listed %7, above ground %8, slope %9, meets [height, kind, it, others] %10", _m, _g, 0 boundingBoxReal _o, damage _o, isObjectHidden _o, vectorUp _o,
                            _o in nearestTerrainObjects [_o, ["TREE", "SMALL TREE", "BUSH"], 2, false, true], (getPosATL _o) select 2, acos ((surfaceNormal _g) select 2), _seen]) call HS_log;
                        for "_a" from 0 to 315 step 45 do { // standing 1.3 m away and looking at it: what is hit instead?
                            private _e = _g vectorAdd [1.3 * sin _a, 1.3 * cos _a, 0]; _e set [2, (getTerrainHeightASL _e) + 1.6];
                            private _dirTo = _e vectorFromTo [_g select 0, _g select 1, _e select 2];
                            (format ["  from %1: takes %2, meets %3", _a, ([_e, _dirTo] call HS_fnc_treeAt) apply { if (_x isEqualType objNull) then { [(getModelInfo _x) select 0, _x isEqualTo _o, _x distance2D _o] } else { _x } },
                                (lineIntersectsSurfaces [_e, _e vectorAdd (_dirTo vectorMultiply 3.2), objNull, objNull, true, 4, "GEOM", "NONE"]) apply { [(getModelInfo (_x select 2)) select 0, (_x select 2) isEqualTo _o, (_x select 0) distance _e] }]) call HS_log;
                        };
                    };
                    if (_got isNotEqualTo []) then { _k set [3, (_k select 3) + 1]; _k set [4, _got select 2] };
                };
            } forEach (nearestTerrainObjects [_c, [_type], 250, false, true]);
        } forEach ["TREE", "SMALL TREE", "BUSH"];
        sleep 0.01;
    };
};
{ _y params ["_type", "_n", "_tried", "_can", "_logs"];
  private _skip = _type == "BUSH" && { "arundo" in _x || "thistle" in _x };
  [format ["%1 can be chopped", _x], _can == _tried || _skip, format ["%1 of %2, %3 logs, %4 seen%5", _can, _tried, _logs, _n, ["", " (left out on purpose)"] select _skip]] call HS_check } forEach _kinds;
["felled trees are found again after a restart", _lost isEqualTo [], str _lost] call HS_check;
"finished" call HS_log;