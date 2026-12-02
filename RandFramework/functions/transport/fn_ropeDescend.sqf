// Rope insertion: slide one unit down rope _ropeIdx of the helicopter onto whatever is below (ground or roof).
// Runs where the unit is local (sends itself there). Sets "TRGM_ropeLanded" on the unit when down.
params ["_unit", "_vehicle", "_ropeIdx"];

if (!local _unit) exitWith { _this remoteExec ["TRGM_fnc_ropeDescend", _unit]; };

_unit setVariable ["TRGM_ropeLanded", false, true];
private _point = ([_vehicle] call TRGM_fnc_ropePoints) select _ropeIdx;
private _damageAllowed = isDamageAllowed _unit;
_unit allowDamage false;

unassignVehicle _unit;
[_unit] orderGetIn false;
moveOut _unit;
private _t = time;
waitUntil { vehicle _unit == _unit || {time - _t > 3} };

//the unit hangs from a hidden helper that slides down the rope
private _top = AGLToASL (_vehicle modelToWorldVisual _point);
private _helper = "Land_HelipadEmpty_F" createVehicleLocal [0,0,0]; //no geometry, so the ground check below can't hit it
_helper hideObject true; //(simulation stays on: an attached unit doesn't follow a helper with simulation off)
_helper setPosASL (_top vectorAdd [0,0,-1.5]);
_unit attachTo [_helper, [0,0,0]];
_unit setDir (getDir _vehicle + ([90, -90] select ((_point select 0) > 0)));
[_unit, "LadderRifleStatic"] remoteExec ["switchMove", 0];

//height of the first real surface under a point (roof or ground), skipping the rope hanging right below the unit
private _fnc_below = {
	params ["_posASL"];
	private _hits = (lineIntersectsSurfaces [_posASL, _posASL vectorAdd [0,0,-150], _unit, _vehicle, true, 6, "GEOM", "NONE"]) select {
		private _obj = _x select 2;
		isNull _obj || {!("rope" in toLower typeOf _obj)}
	};
	if (count _hits > 0) then { ((_hits select 0) select 0) select 2 } else { getTerrainHeightASL _posASL }
};

private _speed = 5; //m/s
private _xy = [_top select 0, _top select 1];
private _z = (_top select 2) - 1.5;
private _last = time;
_t = time;
while { alive _unit } do {
	//follow the rope while the helicopter holds the hover; if it leaves, carry on straight down
	if (alive _vehicle && {_vehicle getVariable ["TRGM_ropeHover", false]}) then {
		private _ropeTop = AGLToASL (_vehicle modelToWorldVisual _point);
		_xy = [_ropeTop select 0, _ropeTop select 1];
	};
	_z = _z - _speed * (time - _last);
	_last = time;
	//what is under the unit's feet (roof or ground)
	private _feet = (getPosASL _unit) select 2;
	private _ground = [[_xy select 0, _xy select 1, _feet + 0.3]] call _fnc_below;
	if (_feet <= _ground + 0.1 || {time - _t > 60}) exitWith {
		diag_log format ["TRGM2 rope insertion: %1 down rope %2 in %3 s (feet %4, surface %5 m ASL)", name _unit, _ropeIdx, (time - _t) toFixed 1, _feet toFixed 1, _ground toFixed 1];
		detach _unit;
		_unit setPosASL [_xy select 0, _xy select 1, _ground];
		_unit setVelocity [0,0,0];
	};
	_helper setPosASL [_xy select 0, _xy select 1, _z];
	sleep 0.01;
};

deleteVehicle _helper;
[_unit, ""] remoteExec ["switchMove", 0];
if (!isPlayer _unit) then { _unit doFollow (leader _unit); };
_unit setVariable ["TRGM_ropeLanded", true, true];
_unit setVariable ["TRGM_ropeQueued", false, true];
sleep 2;
_unit allowDamage _damageAllowed;
