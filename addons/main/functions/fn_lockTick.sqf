// Players' machines: shows a code lock on everything that has one. Red screen: locked. Green screen: open to all.
// Each machine makes its own copies from what the server says, so late joiners and loaded bases need nothing extra.
params ["_all"];
private _place = {
    params ["_thing", "_models"];
    private _cfg = configOf _thing;
    getArray (_cfg >> "hs_lockAt") params ["_x1", "_z1", "_front", ["_back", 0]];
    private _bone = getText (_cfg >> "hs_lockBone");
    private _hinge = getNumber (_cfg >> "hs_lockHinge");
    private _turn = 0;
    if (_bone != "") then { // how far the leaf has swung, from a point on it that moves along
        private _p = _thing selectionPosition [_bone, "Memory"];
        _turn = ((_p select 1) atan2 ((_p select 0) - _hinge)) - (0 atan2 (_x1 - _hinge));
    };
    {
        private _y1 = [_front, _back] select _forEachIndex;
        private _r = _x1 - _hinge;
        if (_bone == "") then { _hinge = 0; _r = _x1 };
        private _look = [[-(sin _turn), cos _turn, 0], [sin _turn, -(cos _turn), 0]] select _forEachIndex;
        _x setPosWorld (_thing modelToWorldWorld [_hinge + _r * cos _turn - _y1 * sin _turn, _r * sin _turn + _y1 * cos _turn, _z1]);
        _x setVectorDirAndUp [_thing vectorModelToWorld _look, _thing vectorModelToWorld [0, 0, 1]];
    } forEach _models;
};
if (_all) then { // now and then: which ones should be there?
    HS_lockable = HS_lockable select { !isNull _x };
    HS_locks = HS_locks select {
        _x params ["_thing", "_models", "_shut"];
        private _keep = !isNull _thing && { _thing getVariable ["hs_locked", false] } && { _shut isEqualTo !(_thing getVariable ["hs_free", false]) } && { _thing distance player < 160 };
        if (!_keep) then { { deleteVehicle _x } forEach _models };
        _keep
    };
    {
        private _thing = _x;
        if (_thing getVariable ["hs_locked", false] && { _thing distance player < 150 } && { HS_locks findIf { (_x select 0) isEqualTo _thing } < 0 }) then {
            private _shut = !(_thing getVariable ["hs_free", false]);
            private _model = ["hs\main\data\hs_lock_open.p3d", "hs\main\data\hs_lock_shut.p3d"] select _shut;
            private _models = [];
            for "_i" from 4 to count getArray (configOf _thing >> "hs_lockAt") + 1 do { _models pushBack createSimpleObject [_model, getPosWorld _thing, true] };
            [_thing, _models] call _place;
            HS_locks pushBack [_thing, _models, _shut, _thing animationSourcePhase "Door_1_source"];
        };
    } forEach HS_lockable;
};
{ // every frame: keep up with a door that swings
    _x params ["_thing", "_models", "", "_was"];
    private _now = _thing animationSourcePhase "Door_1_source";
    if (!isNull _thing && { _now isNotEqualTo _was }) then { [_thing, _models] call _place; _x set [3, _now] };
} forEach HS_locks;
