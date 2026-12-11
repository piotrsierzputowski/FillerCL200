__METADATA__
{
  "v3Meta": {
    "objectGuid": "8a1634ca-49cd-4ed8-bd55-b303b8968d1b",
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
FUNCTION_BLOCK FB_SPRAY
VAR_INPUT
	enable						: BOOL;
	pusher						: BOOL;
	cageConveyor				: BOOL;
	fillerConveyor				: BOOL;
	capperConveyor				: BOOL;
	xAlarm						: BOOL;
	param						: SPRAY_PARAM;
END_VAR
VAR_IN_OUT
	fillerPlateSpray			: FB_ACTUATOR;
	cageConveyorSpray			: FB_ACTUATOR;
	fillerConveyorSpray			: FB_ACTUATOR;
	capperConveyorSpray			: FB_ACTUATOR;
END_VAR
VAR_OUTPUT
	state						: SPRAY_STATE;	
END_VAR
VAR
	xActiveSpray				: BOOL;
	distep_FillerPlate			: DINT:= 0;
	distep_CageConveyor			: DINT:= 0;
	distep_FillerConveyor		: DINT:= 0;
	distep_CapperConveyor		: DINT:= 0;
	
	timDelayStartVenting		: TIME;
	rStartVentingLevel			: REAL;
	TON_DelayStartVenting		: TON;
	
	timDelayFillerConveyorSpray	: TIME;
	timDelayCapperConveyorSpray	: TIME;
	
	TON_DelayFillerSpray		: TON;
	TON_DelayCapperSpray		: TON;
	
	iPushCounter				: INT;
	iCageMoveCounter			: INT;
	
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timDelayFillerConveyorSpray		:= REAL_TO_TIME (param.delayFillerConveyorSpray * 1000);
timDelayCapperConveyorSpray		:= REAL_TO_TIME (param.delayCapperConveyorSpray * 1000);

(* ################################################################################################################################ *)
IF (NOT enable) OR xAlarm THEN
	deactivate ();
END_IF

(* ################################################################################################################################ *)
sprayFillerPlate ();
sprayCageConveyor ();
sprayFllerConveyor ();
sprayCapperConveyor ();

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
