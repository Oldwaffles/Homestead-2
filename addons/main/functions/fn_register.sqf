// Runs on every machine whenever one of our objects appears, whoever made it: a player, Zeus or the saved base.
if (HS_ghosting) exitWith { _this setVariable ["hs_ghost", true] };
if (getNumber (configOf _this >> "hs_lamp") > 0) then { HS_lamps pushBackUnique _this };
if (getNumber (configOf _this >> "hs_power") > 0) then { HS_lamps pushBackUnique _this };
if (hasInterface && { isArray (configOf _this >> "hs_lockAt") }) then { HS_lockable pushBackUnique _this };
if (isServer) then { HS_pieces pushBackUnique _this; HS_dirty = true };
