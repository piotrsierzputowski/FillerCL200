__METADATA__
{
  "v3Meta": {
    "objectGuid": "8f64800e-cb3c-497e-a4e5-12bae5f4b2bb",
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
FUNCTION_BLOCK FB_Stacklight
VAR_INPUT
	state : DINT;
	starved : BOOL;
	blocked : BOOL;
	lowMaterial : BOOL;
END_VAR
VAR_OUTPUT
	lightZone1 	: COLOR_LIGHT;
	lightZone2 	: COLOR_LIGHT;
	horn 		: BOOL;
	startBtn 	: BOOL;
END_VAR
VAR
	zone1 : FB_Blink;
	zone2 : FB_Blink;
	horn_0  : FB_Horn;
	startBtn_0 : FB_StartBtn;
END_VAR
__IMPLEMENTATION__
horn_0(trigger:=(state=mpPACKML_STATE_STARTING) OR (state=mpPACKML_STATE_UNHOLDING) OR (state=mpPACKML_STATE_UNSUSPENDING),repeatNum:=3);	
startBtn_0(trigger:=(state=mpPACKML_STATE_IDLE));	
horn := horn_0.out;
startBtn := startBtn_0.out;

CASE state OF 
	
	mpPACKML_STATE_ABORTING:
	
		zone1(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=TRUE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=TRUE);
		END_IF
		
	mpPACKML_STATE_CLEARING:
	
		zone1(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=TRUE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=TRUE);
		END_IF
		
	mpPACKML_STATE_ABORTED:
	
		zone1(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=TRUE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=TRUE);
		END_IF
		
	mpPACKML_STATE_COMPLETE:
	
		zone1(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=FALSE);
		END_IF
		
	mpPACKML_STATE_STOPPED:
	
		zone1(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=FALSE);
		END_IF
		
	mpPACKML_STATE_STOPPING:
	
		zone1(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=FALSE);
		END_IF
		
	mpPACKML_STATE_RESETTING:
	
		zone1(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=TRUE,green:=FALSE,blue:=FALSE,blink:=FALSE);
		END_IF
		
	mpPACKML_STATE_IDLE:
	
		zone1(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=TRUE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=TRUE);
		END_IF
		
	mpPACKML_STATE_STARTING:
	
		zone1(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		END_IF
		
	mpPACKML_STATE_EXECUTE:
	
		zone1(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		END_IF
		
	mpPACKML_STATE_COMPLETING:
	
		zone1(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		END_IF
		
	mpPACKML_STATE_HOLDING:
	
		zone1(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=FALSE);
		zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=FALSE);
		
	mpPACKML_STATE_HELD:
	
		zone1(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=FALSE);
		zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=FALSE);
		
	mpPACKML_STATE_UNHOLDING:
	
		zone1(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		END_IF
		
	mpPACKML_STATE_SUSPENDING:
	
		IF starved THEN
			zone1(white:=FALSE,red:=TRUE,green:=TRUE,blue:=FALSE,blink:=TRUE);
		END_IF
		IF blocked AND NOT starved THEN
			zone1(white:=FALSE,red:=TRUE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		END_IF
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2 := zone1;
		END_IF
		
	mpPACKML_STATE_SUSPENDED:
	
		IF starved THEN
			zone1(white:=FALSE,red:=TRUE,green:=TRUE,blue:=FALSE,blink:=TRUE);
		END_IF
		IF blocked AND NOT starved THEN
			zone1(white:=FALSE,red:=TRUE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		END_IF
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2 := zone1;
		END_IF
		
	mpPACKML_STATE_UNSUSPENDING:
	
		zone1(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		IF lowMaterial THEN
			zone2(white:=FALSE,red:=FALSE,green:=FALSE,blue:=TRUE,blink:=TRUE);
		ELSE
			zone2(white:=FALSE,red:=FALSE,green:=TRUE,blue:=FALSE,blink:=FALSE);
		END_IF

END_CASE

lightZone1.white := zone1.out.white;
lightZone1.red:= zone1.out.red;
lightZone1.green := zone1.out.green;
lightZone1.blue := zone1.out.blue;
lightZone2.white := zone2.out.white;
lightZone2.red := zone2.out.red;
lightZone2.green := zone2.out.green;
lightZone2.blue := zone2.out.blue;
