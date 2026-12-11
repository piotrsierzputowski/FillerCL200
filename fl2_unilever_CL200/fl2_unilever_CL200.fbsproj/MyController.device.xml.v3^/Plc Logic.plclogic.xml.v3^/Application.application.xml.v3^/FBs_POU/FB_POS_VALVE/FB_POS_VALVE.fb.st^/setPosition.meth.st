__METADATA__
{
  "v3Meta": {
    "objectGuid": "caa50310-fff2-4a24-8a5b-39ca29300926",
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
METHOD setPosition : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF state.deviceAvailable THEN
	IF sw.Error OR sw.Maintenance_required THEN
		state.error:=TRUE;
	ELSE
		IF active THEN
			IF param.workPosition > 100.0 THEN
				setPosTemp.rRealValue :=100.0;
			ELSIF param.workPosition <13.0 THEN
				setPosTemp.rRealValue :=13.0;
			ELSE
				setPosTemp.rRealValue:=param.workPosition;
			END_IF
		ELSE
			IF param.workPosition > 100.0 THEN
				setPosTemp.rRealValue :=100.0;
			ELSIF param.workPosition <0.0 THEN
				setPosTemp.rRealValue :=0.0;
			ELSE
				setPosTemp.rRealValue:=param.workPosition;
			END_IF
		END_IF
			
		xStartDosing:=FALSE;
		xSetPosition:=TRUE;
		xCloseValve:=FALSE;
		xClosingValve:= FALSE;
		xOpenValve:=FALSE;
		checking_On:=TRUE;	
	END_IF
ELSE
	state.commErr:=TRUE;	
END_IF
