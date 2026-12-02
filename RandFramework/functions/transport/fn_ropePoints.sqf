// Rope insertion: the 4 rope points (model space) on a helicopter, left/right side, front/back of the cabin.
// Uses ACE's fast-rope points when ACE is loaded and the helicopter has them, otherwise points beside the cabin.
params ["_vehicle"];

private _ace = getArray (configOf _vehicle >> "ace_fastroping_ropeOrigins");
if (count _ace > 0 && {(_ace select 0) isEqualType []}) exitWith {
	private _points = +_ace;
	while {count _points < 4} do { _points pushBack (_points select (count _points - 1)); };
	_points select [0, 4]
};

//boundingBoxReal includes the rotor, so only the height of the fuselage floor is taken from the model
[[-1.35, 1.0, -0.8], [1.35, 1.0, -0.8], [-1.35, -0.6, -0.8], [1.35, -0.6, -0.8]]
