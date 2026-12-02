// Mission start-up progress ("Mission Core: ...", "Mission Setup: ...", "Loading Events : ...").
// Always written to the log with the seconds since the set-up started on this machine, so slow steps
// can be found in the RPT; shown in chat only in debug mode (it used to fill the chat at every start).
//   ["Mission Setup: 4"] call TRGM_fnc_loadingStep;        //this machine
//   ["Mission Setup: 4", true] call TRGM_fnc_loadingStep;  //chat on every machine (debug mode only)
params ["_text", ["_everyone", false]];
if (isNil "TRGM_LoadStart") then { TRGM_LoadStart = diag_tickTime; };
diag_log format ["TRGM2 loading %1 s: %2", (diag_tickTime - TRGM_LoadStart) toFixed 1, _text];
if (missionNamespace getVariable ["bDebugMode", false]) then {
	if (_everyone) then { [_text] remoteExec ["systemChat", 0]; } else { systemChat _text; };
};
