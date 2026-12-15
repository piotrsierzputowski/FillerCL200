__METADATA__
{
  "v3Meta": {
    "objectGuid": "cb6bb163-e421-423d-aaf4-90098b4c1fb4",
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
FUNCTION_BLOCK FB_TANK
VAR_INPUT
	xLowLevelSensor	: BOOL;
	xDownSensor		: BOOL;
	xUpSensor		: BOOL;
	xOvrSensor		: BOOL;
	xValveOpenSens	: BOOL;
	xValveCloseSens	: BOOL;
	xError			: BOOL;
	param			: TANK_PARAM;
END_VAR
VAR_OUTPUT
	state			: TANK_STATE;	
END_VAR
VAR
	utilTankUpSensor	: FB_SENS_FILTER;
	utilTankDownSensor	: FB_SENS_FILTER;
	utilTankOvrSensor	: FB_SENS_FILTER;	
	utilTankLowSensor	: FB_SENS_FILTER;
	
	xTankRunPause	: BOOL;
	xTankRunAuto	: BOOL;
	xTankStartMan	: BOOL;
	
	xOutPump		: BOOL;
	
	pumpWithValve	: FB_PUMP_WITH_VALVE;
	
	distep_Auto		: DINT:= 0;
	distep_TimeWork : DINT:= 0;
	
	TON_PumpOn			: TON;
	timeMaxWorkPump		: TIME;
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
sensor_filter ();

manWork ();
autoWork ();

pumpTimeWork ();

(* ################################################################################################################################ *)

(* ################################################################################################################################ *)
pumpWithValve(
	xValveClose:= xValveCloseSens, 
	xValveOpen:= xValveOpenSens, 
	xPump:= xOutPump, 
	outValve=> state.outValvePump, 
	outPump=> state.outPump, 
	outErr=> state.errOpenValve);

(* ################################################################################################################################ *)
IF xOutPump AND (state.xUpLevel OR state.xOvrLevel) THEN
	xOutPump:= FALSE;	
END_IF 

(* ################################################################################################################################ *)
IF xOutPump AND xError THEN
	xOutPump:= FALSE;
	xTankRunPause	:= FALSE;
	xTankRunAuto	:= FALSE;
	xTankStartMan	:= FALSE;
END_IF

state.tankRunPause:=xTankRunPause;
state.tankRunWork :=xTankRunAuto;
(* ################################################################################################################################ *)
