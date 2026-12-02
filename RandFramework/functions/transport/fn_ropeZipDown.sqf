// Rope insertion: the "Zip down" action. The caller goes first, then the AI of their group that is in the
// helicopter, spread over the 4 ropes. Only one unit on a rope at a time: the next one on that rope starts
// 1 s after the one before has landed. Ropes are shared with other players zipping down at the same time.
params ["_vehicle", "_caller"];

if (_caller getVariable ["TRGM_ropeQueued", false]) exitWith {};
private _crewGroup = group driver _vehicle;
private _units = [_caller] + ((units group _caller) select {
	_x != _caller && {!isPlayer _x} && {alive _x} && {vehicle _x == _vehicle} && {group _x != _crewGroup} && {!(_x getVariable ["TRGM_ropeQueued", false])}
});
{ _x setVariable ["TRGM_ropeQueued", true, true]; } forEach _units;
diag_log format ["TRGM2 rope insertion: %1 zipping down with %2 AI", name _caller, count _units - 1];

private _queues = [[], [], [], []];
{ (_queues select (_forEachIndex mod 4)) pushBack _x; } forEach _units;

{
	if (count _x > 0) then {
		[_vehicle, _forEachIndex, _x] spawn {
			params ["_vehicle", "_rope", "_queue"];
			sleep (_rope * 0.5); //small stagger between the ropes
			private _var = format ["TRGM_ropeUser%1", _rope];
			{
				private _unit = _x;
				//wait for the rope to be free (someone else may be on it)
				waitUntil {
					sleep 0.2;
					!(_vehicle getVariable ["TRGM_ropesReady", false])
					|| {private _u = _vehicle getVariable [_var, objNull]; isNull _u || {!alive _u} || {_u getVariable ["TRGM_ropeLanded", false]}}
				};
				if (!(_vehicle getVariable ["TRGM_ropesReady", false]) || {!alive _unit} || {vehicle _unit != _vehicle}) then {
					_unit setVariable ["TRGM_ropeQueued", false, true];
				} else {
					_vehicle setVariable [_var, _unit, true];
					_unit setVariable ["TRGM_ropeLanded", false, true];
					[_unit, _vehicle, _rope] call TRGM_fnc_ropeDescend;
					private _t = time;
					waitUntil { sleep 0.2; _unit getVariable ["TRGM_ropeLanded", false] || {!alive _unit} || {time - _t > 70} };
					sleep 1;
					_vehicle setVariable [_var, objNull, true];
				};
			} forEach _queue;
		};
	};
} forEach _queues;
