__METADATA__
{
  "v3Meta": {
    "objectGuid": "ac20e73f-3372-48a3-96b8-5e02c5892b66",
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
PROGRAM worker_DosingOpcUA
(*
	Purpose     : Copies per-nozzle dosing statistics (dose, overfill, time, flow) for 32 nozzles to the OPC UA structure.
	Called from : POU_Medium
*)
VAR
	inx	: INT;
END_VAR
__IMPLEMENTATION__
FOR inx:= 1 TO 32 DO
	fillingStatistic[inx].rHmiDosingActValue:= fillerMachine.nozzleDosing[inx].state.rHmiDosingActValue;	
	fillingStatistic[inx].rDosingCalcValue:= fillerMachine.nozzleDosing[inx].state.rDosingCalcValue;
	fillingStatistic[inx].rDoseOverFill:= fillerMachine.nozzleDosing[inx].state.rDoseOverFill;
	fillingStatistic[inx].rActDosingTime:=  fillerMachine.nozzleDosing[inx].state.rActDosingTime;
	fillingStatistic[inx].rAvgFlowSpeed:= fillerMachine.nozzleDosing[inx].state.rAvgFlowSpeed;
END_FOR
