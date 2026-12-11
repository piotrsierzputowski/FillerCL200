__METADATA__
{
  "v3Meta": {
    "objectGuid": "805e1a67-9a4e-4ec5-8105-cb2f156563e9",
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

VAR
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
state.error:= state.err_AxisC OR state.err_AxisNozzle OR state.err_CentrClose OR state.err_Tray OR state.err_Barier OR 
				state.err_DosingModule OR state.err_DosingCycle OR state.err_DryState;
  
state.err_DosingModule	:= dosingModule.state.err_DosingModule;
state.err_DosingCycle	:= dosingModule.state.err_DosingCycle;
state.err_DryState		:= dosingModule.state.err_DryState;

(* ################################################################################################################# *)
state.actPosC:= movePos_C1.state.actPos;

state.actPosNozzle:= MovePos_Nozzle.state.actPos;

//state.tankLevel:= tankBuffer.state.tankLowLevel;
state.tankLevel:= tankPressureLevel.state.tankLowLevel;
(* ################################################################################################################# *)
(* ################################################################################################################# *)
state.dosingTime:= dosingModule.state.actDosingTime;


(* ################################################################################################################# *)
