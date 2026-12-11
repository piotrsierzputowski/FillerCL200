__METADATA__
{
  "v3Meta": {
    "objectGuid": "2892ae2f-c2d5-4192-86de-0eb6d68ba9cb",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
FUNCTION_BLOCK FB_WATCHDOG
VAR_INPUT
	param		: WATCHDOG_PARAM;
END_VAR
VAR_OUTPUT
	state		: WATCHDOG_STATE;
END_VAR
VAR
	TON_timer	: TON;
	tim_timeout	: TIME;
	temp_bool	: BOOL;
	temp_cnt	: INT;
END_VAR
__IMPLEMENTATION__
tim_timeout:=REAL_TO_TIME(param.timeout);

(*********************************************************************************)
(*********************************************************************************)

IF param.watchdog_type = 1 THEN
		IF temp_bool = param.watchdog_bool THEN
			TON_timer(IN:=TRUE,PT:=tim_timeout);
		ELSE
			TON_timer(IN:=FALSE);
		END_IF
		temp_bool := param.watchdog_bool;
	
ELSIF param.watchdog_type = 2 THEN
		IF temp_cnt = param.watchdog_cnt THEN
			TON_timer(IN:=TRUE,PT:=tim_timeout);
		ELSE
			TON_timer(IN:=FALSE);
		END_IF
		temp_cnt := param.watchdog_cnt;
ELSE
	TON_timer(IN:=FALSE);
END_IF

(*********************************************************************************)
(*********************************************************************************)
IF TON_timer.Q THEN
	state.comm_ok:=FALSE;
	state.error:=TRUE;
ELSE
	state.comm_ok:=TRUE;
	state.error:=FALSE;
END_IF
