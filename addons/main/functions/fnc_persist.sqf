#include "..\script_component.hpp"
/*
 * Server only: keeps a per-campaign backup of contraband progress and restores it
 * after FUNC(initServer) has loaded, in case the saved values were lost.
 * Escrow is deliberately excluded to avoid duplicate refunds.
 */
if (!isServer || {!isClass (missionConfigFile >> "A3A")}) exitWith {};

[{
    [
        { !isNil {localNamespace getVariable QGVAR(state)} },
        {
            private _names = [QGVAR(state), QGVAR(market), QGVAR(stock), QGVAR(network), QGVAR(routeExposure)];
            private _key = "ctbfix2_" + str A3A_saveTarget;
            private _backup = profileNamespace getVariable [_key, []];

            if (count _backup == count _names) then {
                {
                    private _value = _backup # _forEachIndex;
                    if !(_value isEqualTo (localNamespace getVariable _x)) then {
                        localNamespace setVariable [_x, +_value];
                        [_x, +_value] call A3A_fnc_setStatVariable;
                        diag_log format ["[ctb persist] restored %1", _x];
                    };
                } forEach _names;
                missionNamespace setVariable [QGVAR(enabled), (_backup # 0) # STATE_ENABLED_INDEX, true];
            };

            [{
                params ["_args"];
                _args params ["_key", "_names"];
                private _current = _names apply {localNamespace getVariable _x};
                if !(_current isEqualTo (profileNamespace getVariable [_key, []])) then {
                    profileNamespace setVariable [_key, +_current];
                    saveProfileNamespace;
                };
            }, 5, [_key, _names]] call CBA_fnc_addPerFrameHandler;
        }
    ] call CBA_fnc_waitUntilAndExecute;
}] call A3A_fnc_onServerInitDone;
