__METADATA__
{
  "v3Meta": {
    "objectGuid": "ecdf7469-4de9-4b26-b4c2-3baf977a7dd1",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD work_state
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
state.error:= state.err_AxisC OR state.err_AxisNozzle OR state.err_Tray OR state.err_Barier; 
				


(* ################################################################################################################# *)
state.actPosC:= movePos_C1.state.actPos;

state.actPosNozzle:= MovePos_Nozzle.state.actPos;

(* ################################################################################################################# *)
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Clean, 10, FALSE) AND 
	CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Clean, 10, FALSE)  THEN
	state.cleaningPosition:= TRUE;
ELSE
	state.cleaningPosition:= FALSE;	
END_IF
(* ################################################################################################################# *)
(* ################################################################################################################# *)
