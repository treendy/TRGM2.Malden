// Crew a vehicle, then put the crew on the side we want.
// createVehicleCrew takes the crew's side from the vehicle's own config, so with an auto-detected
// faction a CSAT chopper at a BLUFOR base (or a NATO AA tank used by the enemy) got crew on the
// wrong side - hostile to its own base, or friendly to the players.
// Use: [_vehicle, west] call TRGM_fnc_createVehicleCrewSide;   returns the crew's group
params ["_vehicle", ["_side", west]];
if (isNull _vehicle) exitWith { grpNull };
createVehicleCrew _vehicle;
private _crew = crew _vehicle;
if (count _crew == 0) exitWith { grpNull };
private _oldGroup = group (_crew select 0);
if (side _oldGroup == _side) exitWith { _oldGroup };
private _group = createGroup [_side, true];
_crew joinSilent _group;
if (count units _oldGroup == 0) then { deleteGroup _oldGroup; };
_group
