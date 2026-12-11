__METADATA__
{
  "v3Meta": {
    "objectGuid": "92dcd419-7395-46d1-a405-8d0aded6c95e",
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
FUNCTION_BLOCK LIQ_LEVEL_SENS
VAR_INPUT
	levelAnalogSignal	: INT;	
	lowLevelValue		:REAL;
	highLevelValue		:REAL;
	linearization_a		:REAL;
	linearization_b		: REAL;
END_VAR
VAR_OUTPUT
	levelValue		:REAL;
	xLevelLow		:BOOL;
	xLevelHigh		:BOOL;
END_VAR
VAR
	TON_HighLevel : TON;
	TON_LowLevel : TON;	
	TOF_HighLevel : TOF;
	TOF_LowLevel : TOF;	
END_VAR
__IMPLEMENTATION__
levelValue:= INT_TO_REAL (levelAnalogSignal);
IF (levelAnalogSignal > 50) THEN
	//rVolumeMeasureBuffertank_L:= (0.0036 * rVolumeMeasureBuffertank_mA + 17.364)*10;
	levelValue:= INT_TO_REAL(levelAnalogSignal)/32767*100;//(linearization_a * levelAnalogSignal + linearization_b);
ELSE
	levelValue:= 0;
END_IF

//TON_HighLevel(IN:=levelValue > highLevelValue,pt:=T#500MS);
//TOF_HighLevel(IN:=levelValue > highLevelValue,pt:=T#500MS);

//TON_LowLevel(IN:=levelValue > lowLevelValue,pt:=T#500MS);
//TOF_LowLevel(IN:=levelValue > lowLevelValue,pt:=T#500MS);

xLevelLow:= levelValue > lowLevelValue;
xLevelHigh:= levelValue > highLevelValue;
