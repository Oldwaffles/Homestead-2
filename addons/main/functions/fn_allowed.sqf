// May this player use this thing? Things without a lock, and unlocked ones, are for everyone.
// With true as second argument: does this player know the code (or is there no lock at all)?
params ["_thing", ["_knows", false]];
!(_thing getVariable ["hs_locked", false]) || { !_knows && { _thing getVariable ["hs_free", false] } } || { getPlayerUID player in (_thing getVariable ["hs_users", []]) }
