__METADATA__
{
  "v3Meta": {
    "objectGuid": "1cb99365-04b1-4756-a44a-355d00616afc",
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
METHOD PRIVATE SetCurrentStateSimplePackML
VAR_INPUT
END_VAR
__IMPLEMENTATION__
// 0 - undefined state
// 1 
IF packMLStatus.StateRequested = PackML.ET_States.Clearing 		THEN packMLStatus.StateCurrent := PackML.ET_States.Clearing; 		END_IF
// 2
IF packMLStatus.StateRequested = PackML.ET_States.Stopped 		THEN packMLStatus.StateCurrent := PackML.ET_States.Stopped; 		END_IF
// 3
IF packMLStatus.StateRequested = PackML.ET_States.Starting 		THEN packMLStatus.StateCurrent := PackML.ET_States.Starting; 		END_IF
// 4
IF packMLStatus.StateRequested = PackML.ET_States.Idle 			THEN packMLStatus.StateCurrent := PackML.ET_States.Idle; 			END_IF
// 5
IF packMLStatus.StateRequested = PackML.ET_States.Suspended 	THEN packMLStatus.StateCurrent := PackML.ET_States.Suspended; 		END_IF
// 6
IF packMLStatus.StateRequested = PackML.ET_States.Execute 		THEN packMLStatus.StateCurrent := PackML.ET_States.Execute; 		END_IF
// 7
IF packMLStatus.StateRequested = PackML.ET_States.Stopping 		THEN packMLStatus.StateCurrent := PackML.ET_States.Stopping; 		END_IF
// 8
IF packMLStatus.StateRequested = PackML.ET_States.Aborting 		THEN packMLStatus.StateCurrent := PackML.ET_States.Aborting; 		END_IF
// 9
IF packMLStatus.StateRequested = PackML.ET_States.Aborted 		THEN packMLStatus.StateCurrent := PackML.ET_States.Aborted; 		END_IF
// 10
IF packMLStatus.StateRequested = PackML.ET_States.Holding 		THEN packMLStatus.StateCurrent := PackML.ET_States.Holding; 		END_IF
// 11
IF packMLStatus.StateRequested = PackML.ET_States.Held 			THEN packMLStatus.StateCurrent := PackML.ET_States.Held; 			END_IF
// 12
IF packMLStatus.StateRequested = PackML.ET_States.UnHolding 	THEN packMLStatus.StateCurrent := PackML.ET_States.UnHolding; 		END_IF
// 13
IF packMLStatus.StateRequested = PackML.ET_States.Suspending 	THEN packMLStatus.StateCurrent := PackML.ET_States.Suspending; 		END_IF
// 14
IF packMLStatus.StateRequested = PackML.ET_States.UnSuspending 	THEN packMLStatus.StateCurrent := PackML.ET_States.UnSuspending; 	END_IF
// 15
IF packMLStatus.StateRequested = PackML.ET_States.Resetting 	THEN packMLStatus.StateCurrent := PackML.ET_States.Resetting; 		END_IF
// 16
IF packMLStatus.StateRequested = PackML.ET_States.Completing 	THEN packMLStatus.StateCurrent := PackML.ET_States.Completing; 		END_IF
// 17
IF packMLStatus.StateRequested = PackML.ET_States.Complete 		THEN packMLStatus.StateCurrent := PackML.ET_States.Complete; 		END_IF
