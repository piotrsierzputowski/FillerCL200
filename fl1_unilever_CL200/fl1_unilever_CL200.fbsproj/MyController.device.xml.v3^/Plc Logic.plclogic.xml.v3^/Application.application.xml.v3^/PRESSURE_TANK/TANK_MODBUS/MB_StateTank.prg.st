__METADATA__
{
  "v3Meta": {
    "objectGuid": "98106145-9cfe-4d79-bcfb-ec3a47888226",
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
PROGRAM MB_StateTank
(*
	Purpose     : Scales buffer tank pressure, temperature and analog level for HMI, raises over-temperature alarm and publishes level-switch states.
	Called from : POU_Tank_Slow
*)
VAR
	g_W_Act_TankLevelNoScaling: WORD;
	rActTemp: REAL;
	TON_rActTemp: TON;
	R_Trig_TempErr: R_TRIG;
	
	
	iMinAnalogInputValue			: INT;
	iChangeShapeAnalogInputValue	: INT;
	iMainTankLiquidLevel			: INT;
	rMainTankLiquidLvlLiter			: REAL;
	rACoefficientQuadraticFunLow	: REAL;
	rBCoefficientQuadraticFunLow	: REAL;
	rCCoefficientQuadraticFunLow	: REAL;
	rACoefficientQuadraticFunHigh	: REAL;
	rBCoefficientQuadraticFunHigh	: REAL;
	rCCoefficientQuadraticFunHigh	: REAL;
	rMainTankLiquidLvl				: REAL;		// %
	rMAIN_TANK_CAPACITY_LITER		: REAL;
	
END_VAR
__IMPLEMENTATION__
(* ######################################################################################### *)
(* ######################################################################################### *)
(* ######################################################################################### *)
IF (machine.io.in.PressureMeasureBuffertank>0) THEN
	rPressureMeasureBuffertank_mA:= INT_TO_REAL (machine.io.in.PressureMeasureBuffertank);
ELSE
	rPressureMeasureBuffertank_mA:= 0;	
END_IF

rPressureMeasureBuffertank_Bar:= rPressureMeasureBuffertank_mA/32767*1000;
wPressureMeasureBuffertank_Bar:= REAL_TO_WORD (rPressureMeasureBuffertank_Bar);
wMB_PressureMeasureBuffertank:=  wPressureMeasureBuffertank_Bar;

(* ######################################################################################### *)	
rActTemp:= ((0.0032 * machine.io.in.TemperatureMeasureBuffertank) - 7.982);	
TON_rActTemp(IN:=rActTemp>=50, PT:=T#5S,  Q=>, ET=>);// Tank temperature check 
R_Trig_TempErr(CLK:= TON_rActTemp.Q, Q=> );

IF R_Trig_TempErr.Q THEN
	xTank_MBErr_TempOvr:= TRUE;
END_IF
IF xTank_MBErr_TempOvr THEN
	TON_rActTemp(IN:=FALSE, PT:=T#5S,  Q=>, ET=>);// Tank temperature check 	
END_IF

wTemperatureMeasureBuffertank := REAL_TO_WORD(rActTemp*10);
wMB_TemperatureMeasureBuffertank := wTemperatureMeasureBuffertank;

(* ######################################################################################### *)
(* ######################################################################################### *)
(* ######################################################################################### *)
(*  y = 0,0048x - 124,18  *)
(*  y = 0,0048x - 31,363  *)
(*  y = 0,0036x + 17,364  *)
(* ############################################################################################################## *)
(*Analog Level Sensor*)

fillerMachine.analogLevelSensor(
	levelAnalogSignal:=machine.io.out.VolumeMeasureBuffertank,
	lowLevelValue:=WORD_TO_REAL(wMB_SetPointMIN_VolumeMeasureBuffertank)/10,
	highLevelValue:=WORD_TO_REAL(wMB_SetPointMAX_VolumeMeasureBuffertank)/10,
	linearization_a:= 0.0187,
	linearization_b:= - 13.664);


// y = 0,0048x + 0,972
//y = 0,0071x + 55,525			// HG
// y = 0,0042x + 17,795			// Dursol
// y = 0,004x + 0,1512			// Provendi 
//y = 0,0039x - 3,0816			// Provendi
//y = 0,0163x + 20  
//y = 0,0187x - 13,664			// Henkel  3792


rVolumeMeasureBuffertank_L:= fillerMachine.analogLevelSensor.levelValue;
wMB_analogValueVolumeMeasure:=  INT_TO_WORD (machine.io.out.VolumeMeasureBuffertank);
wVolumeMeasureBuffertank_L:= REAL_TO_WORD (rVolumeMeasureBuffertank_L*10);
wMB_VolumeMeasureBuffertank:= wVolumeMeasureBuffertank_L;
g_W_Act_TankLevelNoScaling:= INT_TO_WORD (machine.io.in.VolumeMeasureBuffertank);


(* ############################################################################################################## *)
(* ############################################################################################################## *)


(* ######################################################################################### *)
(*y = -3E-05x2 + 0,5374x - 8E-12*)
machine.io.out.VolumeMeasureBuffertank:= machine.io.in.VolumeMeasureBuffertank;




(* ######################################################################################### *)
(* ######################################################################################### *)
xMB_AirpressureFeedingWaterpump:= machine.io.out.AirpressureFeedingWaterpump;
xMB_U_V5_AirpressureFeedingBuffertank:= machine.io.out.U_V5_AirpressureFeedingBuffertank;

(* ######################################################################################### *)
(* ######################################################################################### *)


(* ######################################################################################### *)
xMB_HIGH_MAX_LEVEL:= machine.io.in.HIGH_MAX_LEVEL;

(* ######################################################################################### *)

(* ######################################################################################### *)

(* ######################################################################################### *)


(* ######################################################################################### *)
(* ######################################################################################### *)
(* ######################################################################################### *)
(* ######################################################################################### *)

