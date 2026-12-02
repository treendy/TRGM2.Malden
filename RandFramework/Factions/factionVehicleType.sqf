// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// Changes from the original: sorted by vehicle family (isKindOf) and config values first, then the
// editor category, instead of the category text alone; adds support trucks and UAVs.
//
// Returns one of: unarmedcars, armedcars, trucks, ammotrucks, fueltrucks, repairtrucks, medicaltrucks,
// apcs, tanks, artillery, antiair, staticaa, turrets, mortars, unarmedhelos, armedhelos, planes, uavs, boats, ""
// ("" = leave it out: ground drones, targets, submarines and the like)
params [["_class", "", [""]]];
private _cfg = configFile >> "CfgVehicles" >> _class;
if !(isClass _cfg) exitWith { "" };

private _lc = toLower _class;
private _disp = toLower getText (_cfg >> "displayName");
private _cat = toLower (getTextRaw (configFile >> "CfgEditorSubcategories" >> getText (_cfg >> "editorSubcategory") >> "displayName"));
if (getText (_cfg >> "vehicleClass") == "Training" || {({_x in _lc || {_x in _disp}} count ["designator","sam_system","target"]) > 0}) exitWith { "" };

private _isAA = (({_x in _cat} count ["_aa","anti-air","antiair","air defence","air defense"]) > 0)
	|| {({_x in _lc} count ["_aa","zsu","tunguska","shilka","gepard","2k22","strela","stinger","avenger","cheetah","tigris"]) > 0};
private _isArty = getNumber (_cfg >> "artilleryScanner") == 1 || {"artillery" in _cat};
private _armed = [_class] call TRGM_Faction_fnc_IsArmed;
private _seats = getNumber (_cfg >> "transportSoldier");

call {
	if (getNumber (_cfg >> "isUav") == 1) exitWith { ["", "uavs"] select (_class isKindOf "Air") };
	if (_class isKindOf "StaticMortar") exitWith { "mortars" };
	if (_class isKindOf "StaticWeapon") exitWith {
		//a field gun set up for direct fire (e.g. D-30 AT) is not artillery
		if (_isArty && {!("at" in (_lc splitString "_"))}) exitWith { "artillery" };
		if (_isAA) exitWith { "staticaa" };
		"turrets"
	};
	if (_class isKindOf "Ship") exitWith { ["boats", ""] select ("submersible" in _cat || {_class isKindOf "SDV_01_base_F"}) };
	if (_class isKindOf "Plane") exitWith { "planes" };
	if (_class isKindOf "Helicopter") exitWith { ["unarmedhelos", "armedhelos"] select _armed };
	if (_class isKindOf "Tank") exitWith {
		if (_isArty) exitWith { "artillery" };
		if (_isAA) exitWith { "antiair" };
		if (!_armed) exitWith {
			if (getNumber (_cfg >> "transportAmmo") > 0) exitWith { "ammotrucks" };
			if (getNumber (_cfg >> "attendant") == 1) exitWith { "medicaltrucks" };
			if (getNumber (_cfg >> "transportRepair") > 0) exitWith { "repairtrucks" };
			"trucks" //unarmed tracked carrier (e.g. M113 supply): transport, not a fighting APC
		};
		//editor category first: mod tanks often have rider seats, so seats alone would call them APCs
		if ("tank" in _cat) exitWith { "tanks" };
		if ("apc" in _cat || {"ifv" in _cat}) exitWith { "apcs" };
		if (_seats >= 4) exitWith { "apcs" };
		"tanks"
	};
	if (_class isKindOf "Car" || {_class isKindOf "Motorcycle"}) exitWith {
		if (_isArty) exitWith { "artillery" };
		if (_isAA && _armed) exitWith { "antiair" };
		if (_armed) exitWith { ["armedcars", "apcs"] select (_class isKindOf "Wheeled_APC_F" || {"apc" in _cat} || {"ifv" in _cat}) };
		if (getNumber (_cfg >> "transportAmmo") > 0) exitWith { "ammotrucks" };
		if (getNumber (_cfg >> "transportFuel") > 0) exitWith { "fueltrucks" };
		if (getNumber (_cfg >> "transportRepair") > 0) exitWith { "repairtrucks" };
		if (getNumber (_cfg >> "attendant") == 1) exitWith { "medicaltrucks" };
		if (_class isKindOf "Truck_F" || {_seats >= 8} || {"truck" in _cat}) exitWith { "trucks" };
		"unarmedcars"
	};
	""
};
