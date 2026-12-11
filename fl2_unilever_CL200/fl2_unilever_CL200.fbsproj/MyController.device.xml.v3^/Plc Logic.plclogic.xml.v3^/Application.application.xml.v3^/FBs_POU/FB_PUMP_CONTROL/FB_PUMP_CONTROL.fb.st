__METADATA__
{
  "v3Meta": {
    "objectGuid": "8ab73c7b-56ef-433e-aa0e-db9858777a15",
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
FUNCTION_BLOCK FB_PUMP_CONTROL
VAR_INPUT
	xDrySensor		: BOOL;
	xWorkState		: BOOL;
	xCleanState		: BOOL;
	xDosingModeON	: BOOL;
	xPumpFlowNC		: BOOL;
	xPumpFlowWC		: BOOL;
	param			: PUMP_CONTROL_PARAM;
END_VAR
VAR_OUTPUT
	state			: PUMP_CONTROL_STATE;	
END_VAR
VAR
	xWork					: BOOL;	
	xPumpStartWork			: BOOL;
	xPumpRunClean			: BOOL;
	xCtrlDryState			: BOOL;
	
	R_TRIG_PumpStart		: R_TRIG;
	
	TON_Work_DrySens_ON		: TON;
	TON_Work_DrySens_OFF	: TON;
	TON_Clean_DrySens_ON	: TON;
	TON_Clean_DrySens_OFF	: TON;
	TON_Test_DrySens_ON		: TON;
	TON_Test_DrySens_OFF	: TON;
	
	timDrySensCleanON		: TIME;
	timDrySensCleanOFF		: TIME;
	timDrySensWorkON		: TIME;
	timDrySensWorkOFF		: TIME;
	
	TON_CtrlDryState		: TON;
	R_TRIG_CtrlDryState		: R_TRIG;
	R_TRIG_CtrlDryStateWork	: R_TRIG;
	TON_ClrCtrlEndOfLiquid	: TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
state.error:= state.errNoLiguid;

(* ###################################################################################################################### *)
IF param.pumpSafety THEN
	timDrySensCleanON	:= REAL_TO_TIME (param.tDrySensorCleanON * 1000);
	timDrySensCleanOFF	:= REAL_TO_TIME (param.tDrySensorCleanOFF * 1000);
	timDrySensWorkON	:= T#100MS;
	timDrySensWorkOFF	:= T#500MS;
ELSE
	timDrySensCleanON	:= REAL_TO_TIME (param.tDrySensorCleanON * 1000);
	timDrySensCleanOFF	:= REAL_TO_TIME (param.tDrySensorCleanOFF * 1000);
	IF param.pumpError THEN
		timDrySensWorkON	:= T#100MS;
		timDrySensWorkOFF	:= T#3S;
	ELSE
		timDrySensWorkON	:= REAL_TO_TIME (param.tDrySensorWorkON * 1000);
		timDrySensWorkOFF	:= REAL_TO_TIME (param.tDrySensorWorkOFF * 1000);
	END_IF
END_IF


(* ###################################################################################################################### *)
R_TRIG_PumpStart (CLK:= ((xWorkState AND xDosingModeON) OR xPumpFlowWC OR xPumpFlowNC) , Q=> xPumpStartWork);

(* ###################################################################################################################### *)
IF (NOT xWorkState) AND (NOT xPumpFlowWC) AND (NOT xPumpFlowNC)  THEN
	state.dryState			:= FALSE;
	state.dryStateCleanMode	:= FALSE;
END_IF

(* ###################################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* Suchobieg w pracy *)
TON_Work_DrySens_ON (IN:= xDrySensor OR NOT(xWorkState), PT:= timDrySensWorkON, Q=> , ET=> );
IF TON_Work_DrySens_ON.Q THEN
	state.dryStateWorkMode:= FALSE;
END_IF
TON_Work_DrySens_OFF (IN:= (NOT xDrySensor) AND xWorkState, PT:= timDrySensWorkOFF, Q=> , ET=> );
IF TON_Work_DrySens_OFF.Q THEN
	state.dryStateWorkMode:= TRUE;
END_IF

(* ###################################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* Suchobieg - mycie , pauza *)
xPumpRunClean:= xPumpFlowNC OR xPumpFlowWC;

TON_Clean_DrySens_ON (IN:= xDrySensor , PT:= timDrySensCleanON, Q=> , ET=> );
IF TON_Clean_DrySens_ON.Q THEN
	state.dryStateCleanMode:= FALSE;
END_IF
TON_Clean_DrySens_OFF (IN:= (NOT xDrySensor) AND xPumpRunClean, PT:= timDrySensCleanOFF, Q=> , ET=> );
IF TON_Clean_DrySens_OFF.Q THEN
	state.dryStateCleanMode:= TRUE;
END_IF

(* ###################################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* Kontrola suchobiegu  w myciu / odpowietrzaniu *)
IF xCleanState THEN
	IF param.pumpError OR param.pumpSafety THEN
		IF (xPumpFlowNC OR xPumpFlowWC) AND state.dryStateCleanMode AND (NOT state.errNoLiguid) THEN
			state.errNoLiguid:= TRUE;
		END_IF	
	END_IF	
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* Suchobieg w trybie cyklu próbnego *)
TON_Test_DrySens_ON (IN:= xDrySensor , PT:= timDrySensWorkON, Q=> , ET=> );
IF TON_Test_DrySens_ON.Q THEN
	state.dryState:= FALSE;
END_IF
TON_Test_DrySens_OFF (IN:= (NOT xDrySensor) AND (xPumpFlowNC OR xPumpFlowWC) AND (NOT xCleanState)  , PT:= timDrySensWorkOFF, Q=> , ET=> );
IF TON_Test_DrySens_OFF.Q THEN
	state.dryState:= TRUE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ######################################################################################################### *)
xCtrlDryState:= state.dryStateCleanMode AND (NOT xPumpStartWork) AND (NOT state.errNoLiguid) AND 
					((xWorkState AND xDosingModeON) OR xPumpFlowNC OR xPumpFlowWC);

(* ######################################################################################################### *)
TON_CtrlDryState (IN:= xCtrlDryState, PT:= T#1S , Q=> , ET=> );
IF TON_CtrlDryState.Q AND (NOT state.errNoLiguid) AND param.pumpError THEN
	IF param.pumpError OR param.pumpSafety THEN
		state.errNoLiguid:= TRUE;
	END_IF	
END_IF

(* ######################################################################################################### *)
IF (NOT param.pumpError) AND (NOT param.pumpSafety) THEN
	R_TRIG_CtrlDryState (CLK:= TON_CtrlDryState.Q , Q=> );
	IF R_TRIG_CtrlDryState.Q THEN
		state.endOfLiguid:= TRUE;
	END_IF
END_IF

(* ######################################################################################################### *)
IF param.pumpError OR param.pumpSafety THEN
	IF state.dryStateWorkMode AND xDosingModeON AND xWorkState AND (NOT state.errNoLiguid) THEN
		state.errNoLiguid:= TRUE;
	END_IF
ELSE
	R_TRIG_CtrlDryStateWork (CLK:= state.dryStateWorkMode AND xDosingModeON AND xWorkState, Q=> );
	IF R_TRIG_CtrlDryStateWork.Q THEN
		state.endOfLiguid:= TRUE;	
	END_IF
END_IF

(* ######################################################################################################### *)
(* Kasowanie okna Koniec plynu *)
TON_ClrCtrlEndOfLiquid (IN:= state.endOfLiguid AND (NOT xWorkState), PT:= T#5S, Q=> , ET=> );
IF TON_ClrCtrlEndOfLiquid.Q THEN
	state.endOfLiguid:= FALSE;
END_IF



(* ###################################################################################################################### *)
