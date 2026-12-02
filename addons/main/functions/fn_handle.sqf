/*
 * Runs one request from the MCP server.
 *
 * Request: {"code": "<sqf>", "args": <any, becomes _this>, "scheduled": false, "target": "local"}
 * target: "local" (this machine), "server", a client's owner id, or a player's name or UID.
 */
params ["_id", "_payload"];

private _req = fromJSON _payload;
if (isNil "_req" || {!(_req isEqualType createHashMap)}) exitWith {
    [_id, toJSON createHashMapFromArray [["ok", false], ["error", "the request is not a JSON object"]]] call a3mcp_fnc_reply;
};

private _code = _req getOrDefault ["code", ""];
private _args = _req getOrDefault ["args", []];
if (isNil "_args") then { _args = [] };
private _scheduled = _req getOrDefault ["scheduled", false];
private _owner = [_req getOrDefault ["target", "local"]] call a3mcp_fnc_target;

if (_owner isEqualType "") exitWith {
    [_id, toJSON createHashMapFromArray [["ok", false], ["error", _owner]]] call a3mcp_fnc_reply;
};

if (_owner >= 0) exitWith {
    a3mcp_remote set [_id, [_owner, diag_tickTime]];
    private _params = [_id, _code, _args, _scheduled, a3mcp_fnc_execute, clientOwner];
    if (!isNil "a3mcp_modClients" && {_owner in a3mcp_modClients}) then {
        // The client has the mod: call its function (allowed in this mod's CfgRemoteExec).
        _params remoteExecCall ["a3mcp_fnc_remoteRun", _owner];
    } else {
        // No mod there: send the code. A mission whose CfgRemoteExec whitelists must allow "call".
        [_params, a3mcp_fnc_remoteRun] remoteExecCall ["call", _owner];
    };
};

if (_scheduled) then {
    // Kept by id, so a3mcp_fnc_cancel can stop it when the client gives up waiting.
    a3mcp_scripts set [_id, [_id, _code, _args] spawn {
        params ["_id", "_code", "_args"];
        private _json = [_code, _args, false] call a3mcp_fnc_execute;
        a3mcp_scripts deleteAt _id;
        [_id, _json] call a3mcp_fnc_reply;
    }];
} else {
    [_id, [_code, _args, true] call a3mcp_fnc_execute] call a3mcp_fnc_reply;
};
