// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// true if a vehicle class has a real weapon. Door gunners and passenger seats don't count, so a
// transport helicopter with door guns is "unarmed" and an attack helicopter is "armed".
params [["_class", "", [""]]];
private _cfg = configFile >> "CfgVehicles" >> _class;
if !(isClass _cfg) exitWith { false };

private _nonWeapons = ["truckhorn","truckhorn2","truckhorn3","sportcarhorn","carhorn","bikehorn","laserdesignator_mounted","cmflarelauncher","cmflarelauncher_triples","laserdesignator_pilotcamera","smokelauncher","fakeweapon"];
private _passengerSeats = ["copilot","co-pilot","crew chief","door gunner","passenger","left door gunner","right door gunner","left gunner","right gunner","passenger (left seat)","passenger (right seat)"];

if (count ((getArray (_cfg >> "weapons") apply {toLower _x}) - _nonWeapons) > 0) exitWith { true };
if (count (_cfg >> "Components" >> "TransportPylonsComponent" >> "Pylons") > 0) exitWith { true };

private _armed = false;
{
	private _tCfg = [_class, _x] call BIS_fnc_turretConfig;
	private _gunner = toLower getText (_tCfg >> "gunnerName");
	if (!(_gunner in _passengerSeats) && {count ((getArray (_tCfg >> "weapons") apply {toLower _x}) - _nonWeapons) > 0}) exitWith { _armed = true; };
} forEach ([_class, false] call BIS_fnc_allTurrets);
_armed
