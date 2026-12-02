// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// Changes from the original: walks the Turrets config itself (BIS_fnc_allTurrets returns nothing for a
// class name), including turrets inside turrets; horns, smoke, flares and designators are matched by
// name (MiniCarHorn, TruckHorn3 ...) so a quad bike isn't "armed"; passenger/FFV seats have no
// weapons of their own so they never count, whatever isPersonTurret says (RHS puts the Stryker's
// remote weapon station on an isPersonTurret seat).
//
// true if a vehicle class has a real weapon. Door gunners and passenger seats don't count, so a
// transport helicopter with door guns is "unarmed" and an attack helicopter is "armed".
params [["_class", "", [""]]];
private _cfg = configFile >> "CfgVehicles" >> _class;
if !(isClass _cfg) exitWith { false };

private _notWeaponWords = ["horn","designator","flarelauncher","smokelauncher","fakeweapon","cmflare","searchlight"];
private _passengerSeats = ["copilot","co-pilot","crew chief","door gunner","passenger","left door gunner","right door gunner","left gunner","right gunner","passenger (left seat)","passenger (right seat)"];
private _fnc_hasWeapon = {
	(({ private _w = toLower _x; ({_x in _w} count _notWeaponWords) == 0 } count getArray (_this >> "weapons")) > 0)
};

if (_cfg call _fnc_hasWeapon) exitWith { true };
if (count (_cfg >> "Components" >> "TransportPylonsComponent" >> "Pylons") > 0) exitWith { true };

//breadth-first through Turrets >> X >> Turrets >> Y ...
private _armed = false;
private _queue = "true" configClasses (_cfg >> "Turrets");
while {count _queue > 0 && !_armed} do {
	private _t = _queue deleteAt 0;
	if (!((toLower getText (_t >> "gunnerName")) in _passengerSeats) && {_t call _fnc_hasWeapon}) then { _armed = true; };
	_queue append ("true" configClasses (_t >> "Turrets"));
};
_armed
