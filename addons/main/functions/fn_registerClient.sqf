/*
 * Runs on the server: a client with the mod reports itself (from a3mcp_fnc_init), so requests for
 * that client go to a3mcp_fnc_remoteRun directly instead of through remoteExecCall "call".
 */
if (!isServer || {!isRemoteExecuted}) exitWith {};
if (isNil "a3mcp_modClients") then { a3mcp_modClients = [] };
a3mcp_modClients pushBackUnique remoteExecutedOwner;
