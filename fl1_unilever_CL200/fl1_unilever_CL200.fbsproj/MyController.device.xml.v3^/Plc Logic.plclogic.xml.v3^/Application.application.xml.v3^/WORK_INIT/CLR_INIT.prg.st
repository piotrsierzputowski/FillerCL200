__METADATA__
{
  "v3Meta": {
    "objectGuid": "0ccb2ae8-a967-44ea-aa9b-08acdd523df3",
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
PROGRAM CLR_INIT
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################## *)
(* ############################################################################################################################## *)
xMBStop_Init			:= FALSE;
xMBRun_Init				:= FALSE;

xMBStop_INIT			:= FALSE;
xMB_INIT_Start			:= FALSE;
xMB_INIT_Stop			:= FALSE;
xMBRun_INIT				:= FALSE;


xMBStop_Odp				:= FALSE;
xMB_Odp_Stop			:= FALSE;
xMB_Odp_Start			:= FALSE;

machine.state.initializationStatus:= FALSE;
//machine.center.fastStop ();
machine.state.manualMode:= FALSE;

xMB_NozzleColision			:= FALSE;
(* ############################################################################################################################## *)
(* ############################################################################################################################## *)




