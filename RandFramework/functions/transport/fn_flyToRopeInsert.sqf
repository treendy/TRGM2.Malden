// Rope insertion: fly the transport to the exact point picked on the map, hover above whatever is there
// (ground or a roof), hang 4 ropes, wait for the passengers to zip down, then fly back to base.
// Called from the map click (TRGM_fnc_selectLzOnMapClick) on the machine of the player who picked the point.
params ["_targetPos", "_vehicle"];

if (!alive _vehicle || {isNull driver _vehicle}) exitWith {};

// new transport order: cancels any earlier one (flyToLz / flyToBase / an earlier insertion)
deleteVehicle (_vehicle getVariable ["targetPad", objNull]);
deleteMarker (_vehicle getVariable ["lzMarker", ""]);
[_vehicle, "stop"] call TRGM_fnc_ropeHover;
private _missionNr = (_vehicle getVariable ["missionNr", 0]) + 1;
_vehicle setVariable ["missionNr", _missionNr, true];
private _thisMission = [_vehicle, _missionNr];
[_vehicle, 1] remoteExec ["setFuel", _vehicle];

// what is under the point (a roof or the ground), and the highest thing within 12 m for rotor clearance
private _fnc_surface = {
	params ["_p"];
	private _terrain = getTerrainHeightASL _p;
	private _hits = lineIntersectsSurfaces [[_p select 0, _p select 1, _terrain + 300], [_p select 0, _p select 1, _terrain - 1], _vehicle, objNull, true, 1, "GEOM", "NONE"];
	if (count _hits > 0) then { ((_hits select 0) select 0) select 2 } else { _terrain }
};
private _surfaceASL = [_targetPos] call _fnc_surface;
private _highest = _surfaceASL;
for "_a" from 0 to 315 step 45 do { _highest = _highest max ([_targetPos getPos [12, _a]] call _fnc_surface); };
private _hoverASL = (_surfaceASL + 18) max (_highest + 10);
private _hoverPos = [_targetPos select 0, _targetPos select 1, _hoverASL];
private _ropeLength = (_hoverASL - _surfaceASL) + 1;
diag_log format ["TRGM2 rope insertion: %1 to %2, surface %3 m ASL (terrain %4), hover %5 m above it", typeOf _vehicle, mapGridPosition _targetPos, round _surfaceASL, round getTerrainHeightASL _targetPos, round (_hoverASL - _surfaceASL)];

private _markerName = str _vehicle + "Rope" + str _missionNr;
private _marker = createMarker [_markerName, _targetPos];
_marker setMarkerType "hd_pickup";
_marker setMarkerColor "colorBLUFOR";
_marker setMarkerText format [localize "STR_TRGM2_transport_fnflyToRopeInsert_Marker", [_vehicle] call TRGM_fnc_getTransportName];
_vehicle setVariable ["lzMarker", _marker, true];

// fly there (the AI pilot does the flying until it is close)
private _group = group driver _vehicle;
{ deleteWaypoint _x; } forEach (waypoints _group);
private _wp = _group addWaypoint [_targetPos, 0];
_wp setWaypointType "MOVE";
_wp setWaypointSpeed "FULL";
_wp setWaypointBehaviour "CARELESS";
_wp setWaypointCombatMode "BLUE";
_wp setWaypointCompletionRadius 50;
_group setCurrentWaypoint _wp;

if ([_vehicle] call TRGM_fnc_helicopterIsFlying) then {
	[_vehicle, localize "STR_TRGM2_transport_fnflyToLz_Diverting"] call TRGM_fnc_commsPilotToVehicle;
} else {
	[format [localize "STR_TRGM2_transport_fnflyToLz_ClearTakeoff", [_vehicle] call TRGM_fnc_getTransportName, [position _vehicle, true] call TRGM_fnc_getLocationName]] call TRGM_fnc_commsHQ;
	[_vehicle, localize "STR_TRGM2_transport_fnflyToLz_OffWeGo"] call TRGM_fnc_commsPilotToVehicle;
};

waitUntil { sleep 1; !alive _vehicle || {!(_thisMission call TRGM_fnc_checkMissionIdActive)} || {_vehicle distance2D _hoverPos < 250} };
if (!alive _vehicle || {!(_thisMission call TRGM_fnc_checkMissionIdActive)}) exitWith { deleteMarker _marker; };

// close: the script holds the hover, the ropes go out when it is in place
{ deleteWaypoint _x; } forEach (waypoints _group);
[_vehicle, "start", _hoverPos, _missionNr, _ropeLength] call TRGM_fnc_ropeHover;
waitUntil { sleep 0.5; !alive _vehicle || {!(_thisMission call TRGM_fnc_checkMissionIdActive)} || {_vehicle getVariable ["TRGM_ropesReady", false]} };
if (!alive _vehicle || {!(_thisMission call TRGM_fnc_checkMissionIdActive)}) exitWith { deleteMarker _marker; };
[_vehicle, localize "STR_TRGM2_transport_fnflyToRopeInsert_RopesOut"] call TRGM_fnc_commsPilotToVehicle;

// everyone out (only the board crew left) and nobody still on a rope
waitUntil {
	sleep 1;
	!alive _vehicle || {!(_thisMission call TRGM_fnc_checkMissionIdActive)}
	|| {([_vehicle] call TRGM_fnc_isOnlyBoardCrewOnboard) && {({ private _u = _vehicle getVariable [format ["TRGM_ropeUser%1", _x], objNull]; !isNull _u && {alive _u} && {!(_u getVariable ["TRGM_ropeLanded", false])} } count [0,1,2,3]) == 0}}
};
deleteMarker _marker;
if (!alive _vehicle || {!(_thisMission call TRGM_fnc_checkMissionIdActive)}) exitWith {};
sleep 3;
[_vehicle, "stop"] call TRGM_fnc_ropeHover;
[_vehicle, _thisMission] spawn TRGM_fnc_flyToBase;
