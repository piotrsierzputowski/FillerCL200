__METADATA__
{
  "v3Meta": {
    "objectGuid": "17838bf3-84fc-48a2-a064-ea6b02b6b6ea",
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
PROGRAM POU_Tank_Slow
(*
	Purpose     : Slow task for the pressure tank: calls tank Modbus parameter, refresh, state/alarm programs, tank alarms and timers.
	Called from : POU_Slow
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
MB_ParamTank();		//WB11.07.18
MB_REFRESH_Tank();		//WB11.07.18
MB_StateAlarmTank();		//WB11.07.18
MB_StateRefreshTank();		//WB11.07.18
MB_StateTank();			//WB11.07.18
worker_twinAlarmMask (xTank:= TRUE);	// digital twin: alarm mask (inactive unless twin_xAlarmMask)
ALARMS_TANK ();		//WB11.07.18

CALC_TMR ();
(* ################################################################################################################################ *)

