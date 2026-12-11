__METADATA__
{
  "v3Meta": {
    "objectGuid": "f985ed85-e38f-4b5a-a774-107db4206bb8",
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
METHOD handleTrigger
VAR_INPUT
END_VAR
__IMPLEMENTATION__
cameraTriggerPeriod	:= LREAL_TO_TIME(param.triggerPeriod);

THIS^.triggerTON (IN:= xCameraTriggerActive , PT:= cameraTriggerPeriod, Q=> triggerON , ET=> );

IF triggerON AND state.connected THEN	
	delayedTrigger := FALSE;				
	THIS^.triggerTON (IN:= FALSE, Q=> ,ET=>);
	camTrigger(val := TRUE);
END_IF	

THIS^.triggerTOFF (IN:= state.outTrigger , PT:= T#10MS, Q=> triggerOFF , ET=> );
IF triggerOFF THEN					
	THIS^.triggerTOFF (IN:= FALSE, Q=> , ET=>);						
	camTrigger(val := FALSE);	
END_IF
