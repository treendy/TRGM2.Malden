// Rope insertion: hold the helicopter still over a point and hang 4 ropes from it.
// Must run where the helicopter is local (the server for the AI transport), so it sends itself there.
//   [_vehicle, "start", _hoverPosASL, _missionNr, _ropeLength] call TRGM_fnc_ropeHover;
//   [_vehicle, "stop"] call TRGM_fnc_ropeHover;    (removes the ropes, lets the pilot fly again)
// The hold stops by itself when the transport gets a new order (missionNr changes) or the pilot is gone.
params ["_vehicle", ["_mode", "start"], ["_hoverPosASL", [0,0,0]], ["_missionNr", -1], ["_ropeLength", 20]];

if (!local _vehicle) exitWith { _this remoteExec ["TRGM_fnc_ropeHover", _vehicle]; };

private _fnc_removeRopes = {
	params ["_vehicle"];
	_vehicle setVariable ["TRGM_ropesReady", false, true];
	{ ropeDestroy _x; } forEach (_vehicle getVariable ["TRGM_ropes", []]);
	_vehicle setVariable ["TRGM_ropes", [], true];
};

if (_mode == "stop") exitWith {
	_vehicle setVariable ["TRGM_ropeHover", false, true];
	[_vehicle] call _fnc_removeRopes;
};

[_vehicle] call _fnc_removeRopes;
_vehicle setVariable ["TRGM_ropeHover", true, true];
//the pilot aims for the same point, otherwise it holds where it was and pulls against the script
(driver _vehicle) doMove (ASLToAGL _hoverPosASL);
_vehicle flyInHeight (((_hoverPosASL select 2) - getTerrainHeightASL _hoverPosASL) max 10);
{ _vehicle setVariable [format ["TRGM_ropeUser%1", _x], objNull, true]; } forEach [0,1,2,3];

//every frame: steer the velocity towards the hover point (slower the closer it gets) and keep it level,
//the AI pilot alone drifts 5-10 m and would put the ropes off a roof
addMissionEventHandler ["EachFrame", {
	_thisArgs params ["_vehicle", "_missionNr", "_target", "_dir", "_fnc_removeRopes"];
	if (!alive _vehicle || {isNull driver _vehicle} || {!(_vehicle getVariable ["TRGM_ropeHover", false])} || {(_vehicle getVariable ["missionNr", -1]) != _missionNr}) exitWith {
		removeMissionEventHandler ["EachFrame", _thisEventHandler];
		_vehicle setVariable ["TRGM_ropeHover", false, true];
		[_vehicle] call _fnc_removeRopes;
	};
	private _diff = _target vectorDiff (getPosASL _vehicle);
	private _flat = [_diff select 0, _diff select 1, 0];
	private _flatDist = vectorMagnitude _flat;
	private _want = if (_flatDist > 0.05) then { (vectorNormalized _flat) vectorMultiply ((_flatDist * 0.35) min 14) } else { [0,0,0] };
	_want set [2, (((_diff select 2) * 0.6) max -4) min 4];
	//far out: blend into the pilot's own flying; in the last 60 m: the script sets the speed outright
	private _vel = velocity _vehicle;
	private _blend = [(diag_deltaTime * 3) min 1, 1] select (vectorMagnitude _diff < 60);
	//level it out when close (setVectorDirAndUp stops the helicopter, so the speed is set after it)
	if (vectorMagnitude _diff < 40) then { _vehicle setVectorDirAndUp [[sin _dir, cos _dir, 0], [0,0,1]]; };
	_vehicle setVelocity (_vel vectorAdd ((_want vectorDiff _vel) vectorMultiply _blend));
}, [_vehicle, _missionNr, _hoverPosASL, getDir _vehicle, _fnc_removeRopes]];

//ropes go out once it is in place (or after 90 s, so a blocked approach doesn't hang the insertion)
private _t = time;
waitUntil {
	sleep 0.5;
	!(_vehicle getVariable ["TRGM_ropeHover", false])
	|| {((getPosASL _vehicle) vectorDistance _hoverPosASL < 3) && {vectorMagnitude (velocity _vehicle) < 1.5}}
	|| {time - _t > 90}
};
if !(_vehicle getVariable ["TRGM_ropeHover", false]) exitWith {};

private _ropes = ([_vehicle] call TRGM_fnc_ropePoints) apply { ropeCreate [_vehicle, _x, _ropeLength] };
_vehicle setVariable ["TRGM_ropes", _ropes, true];
_vehicle setVariable ["TRGM_ropesReady", true, true];
diag_log format ["TRGM2 rope insertion: %1 ropes out (%2 m) at %3, %4 m off the point after %5 s", count _ropes, round _ropeLength, mapGridPosition _vehicle, round ((getPosASL _vehicle) vectorDistance _hoverPosASL), round (time - _t)];
