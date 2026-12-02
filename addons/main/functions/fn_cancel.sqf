/*
 * Stops requests the MCP client cancelled after it stopped waiting (its timeout).
 *
 * A scheduled script is terminated. A request sent to another machine is no longer waited for
 * (the other machine still runs it). Unscheduled code cannot be stopped: it runs in one frame
 * and is already done when the cancel arrives.
 */
private _ids = ("arma3_mcp" callExtension ["cancelled", []]) select 0;
if (_ids == "") exitWith {};
{
    private _id = _x;
    private _script = a3mcp_scripts getOrDefault [_id, scriptNull];
    if (!isNull _script) then {
        terminate _script;
        diag_log format ["[arma3_mcp] request %1 cancelled by the client: script stopped", _id];
    };
    a3mcp_scripts deleteAt _id;
    a3mcp_remote deleteAt _id;
    // Ends the request in the extension; the client no longer waits for this answer.
    [_id, toJSON createHashMapFromArray [["ok", false], ["error", "cancelled by the client"]]] call a3mcp_fnc_reply;
} forEach (_ids splitString ",");
