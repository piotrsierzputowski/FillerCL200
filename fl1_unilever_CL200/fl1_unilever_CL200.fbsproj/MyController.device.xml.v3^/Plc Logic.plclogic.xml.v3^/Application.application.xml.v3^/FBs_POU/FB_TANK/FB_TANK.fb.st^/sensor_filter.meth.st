__METADATA__
{
  "v3Meta": {
    "objectGuid": "05e0f56b-20a8-4480-81c9-908942e39aae",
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
METHOD sensor_filter
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
state.tankLowLevel:= state.xLowLevel;
state.tankEmpty:= (NOT state.xLowLevel) AND (NOT state.xDownLevel) AND (NOT state.xUpLevel) AND (NOT state.xOvrLevel);

(* ################################################################################################################################ *)
IF (param.timSensUpON=0) AND (param.timSensUpOFF=0) THEN
	utilTankUpSensor(
		xSens:= xUpSensor, 
		xWtimOn:= 5, 
		xWtimOff:= 5, 
		xWFactor:= 10, 
		out=> state.xUpLevel);	
ELSE
	utilTankUpSensor(
		xSens:= xUpSensor, 
		xWtimOn:= param.timSensUpON, 
		xWtimOff:= param.timSensUpOFF, 
		xWFactor:= 10, 
		out=> state.xUpLevel);	
END_IF

	
(* ################################################################################################################################ *)
IF (param.timSensDownON=0) AND (param.timSensDownOFF=0) THEN
	utilTankDownSensor(
		xSens:= xDownSensor, 
		xWtimOn:= 5, 
		xWtimOff:= 5, 
		xWFactor:= 10, 
		out=> state.xDownLevel);	
ELSE
	utilTankDownSensor(
		xSens:= xDownSensor, 
		xWtimOn:= param.timSensDownON, 
		xWtimOff:= param.timSensDownOFF, 
		xWFactor:= 10, 
		out=> state.xDownLevel);	
END_IF

	

(* ################################################################################################################################ *)
IF (param.timSensOvrON=0) AND (param.timSensOvrOFF=0) THEN
	utilTankOvrSensor(
		xSens:= (NOT xOvrSensor), 
		xWtimOn:= 1, 
		xWtimOff:= 1, 
		xWFactor:= 10, 
		out=> state.xOvrLevel);	
ELSE
	utilTankOvrSensor(
		xSens:= (NOT xOvrSensor), 
		xWtimOn:= param.timSensOvrON, 
		xWtimOff:= param.timSensOvrOFF, 
		xWFactor:= 10, 
		out=> state.xOvrLevel);	
END_IF
	
	
(* ################################################################################################################################ *)
IF (param.timSensLowON=0) AND (param.timSensLowOFF=0) THEN
	utilTankLowSensor(
		xSens:= xLowLevelSensor, 
		xWtimOn:= 1, 
		xWtimOff:= 1, 
		xWFactor:= 10, 
		out=> state.xLowLevel);	
ELSE
	utilTankLowSensor(
		xSens:= xLowLevelSensor, 
		xWtimOn:= param.timSensLowON, 
		xWtimOff:= param.timSensLowOFF, 
		xWFactor:= 10, 
		out=> state.xLowLevel);	
END_IF	
	
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
