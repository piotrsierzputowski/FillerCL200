__METADATA__
{
  "v3Meta": {
    "objectGuid": "78e96e80-c6a1-4d73-b463-db50a7f441f6",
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
PROGRAM POU_Tank_Manual
(*
	Purpose     : Calls buffer tank manual, valve, e-stop control, level control and tank main work programs.
	Called from : POU_Main
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
MAN_BITS ();
MAN_TANK();			//WB11.07.18

MAN_WORK_TANK ();  //WB11.07.18

MAN_TANK_VALVES ();
(* ################################################################################################################################ *)

WORK_CTRL_ESTOP();		//WB11.07.18
WORK_CTRL_LEVEL();		//WB11.07.18

WORK_ALL_TANK ();
(* ################################################################################################################################ *)
