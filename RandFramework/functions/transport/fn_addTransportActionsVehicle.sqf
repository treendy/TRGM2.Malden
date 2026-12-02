params ["_vehicle"];

if (!isServer) exitWith {};


/********************* Add Vehicle Actions ****************/
_actionAdapter = {
	params ["_target", "_caller", "_ID", "_arguments"];
	[_target] spawn TRGM_fnc_selectLZ;
};
_ropeAdapter = {
	params ["_target", "_caller", "_ID", "_arguments"];
	[_target, false, true] spawn TRGM_fnc_selectLZ;
};
_zipAdapter = {
	params ["_target", "_caller", "_ID", "_arguments"];
	[_target, _caller] spawn TRGM_fnc_ropeZipDown;
};

// add in vehicle Actions
_actions = [

	// Select Destination when in chopper on ground
	[
		localize "STR_TRGM2_transport_fnaddTransportAction_SelectDest",
		_actionAdapter,
		nil,
		-20, //priority
		false,
		true,
		"",
		"_this in (crew _target) && !([_target] call TRGM_fnc_helicopterIsFlying)",
		-1,
		false,
		""
	],

	// Select Destination when in chopper and flying
	[
		localize "STR_TRGM2_transport_fnaddTransportAction_DivertLZ",
		_actionAdapter,
		nil,
		-20, //priority
		false,
		true,
		"",
		"_this in (crew _target) && ([_target] call TRGM_fnc_helicopterIsFlying)",
		-1,
		false,
		""
	],

	// Rope insertion: pick an exact point (a roof works too), it hovers there and drops 4 ropes
	[
		localize "STR_TRGM2_transport_fnaddTransportAction_RopeInsert",
		_ropeAdapter,
		nil,
		-21, //priority
		false,
		true,
		"",
		"_this in (crew _target) && {!(_target getVariable ['TRGM_ropeHover', false])}",
		-1,
		false,
		""
	],

	// Zip down the ropes: the caller, then the AI of their group in the helicopter
	[
		localize "STR_TRGM2_transport_fnaddTransportAction_ZipDown",
		_zipAdapter,
		nil,
		10, //priority
		true,
		true,
		"",
		"(_target getVariable ['TRGM_ropesReady', false]) && {_this in (crew _target)} && {group _this != group driver _target} && {!(_this getVariable ['TRGM_ropeQueued', false])}",
		-1,
		false,
		""
	]
];


// add actions on vehicle
{
	//[_vehicle, _x] remoteExec ["addAction",[0, -2] select isMultiplayer,true];
	[_vehicle, _x] remoteExec ["addAction",0,true];
	// TODO: ACE alternative
}	foreach _actions;