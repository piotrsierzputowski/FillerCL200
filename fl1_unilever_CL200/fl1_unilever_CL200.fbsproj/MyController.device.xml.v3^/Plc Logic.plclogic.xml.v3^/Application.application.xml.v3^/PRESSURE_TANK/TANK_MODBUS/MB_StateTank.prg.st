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
VAR
	g_W_Act_TankLevelNoScaling: WORD;
	rActTemp: REAL;
	TON_rActTemp: TON;
	R_Trig_TempErr: R_TRIG;
	
	
	iMinAnalogInputValue			: INT;		//:= 20;
	iChangeShapeAnalogInputValue	: INT;		//:= 15780
	iMainTankLiquidLevel			: INT;
	rMainTankLiquidLvlLiter			: REAL;
	rACoefficientQuadraticFunLow	: REAL;		//:= 0.0000005795226;
	rBCoefficientQuadraticFunLow	: REAL;		//:= 0.00275471;
	rCCoefficientQuadraticFunLow	: REAL;		//:= 5.1;
	rACoefficientQuadraticFunHigh	: REAL;		//:= -0.0000000160833;
	rBCoefficientQuadraticFunHigh	: REAL;		//:= 0.004816532;
	rCCoefficientQuadraticFunHigh	: REAL;		//:= -9;
	rMainTankLiquidLvl				: REAL;		// %
	rMAIN_TANK_CAPACITY_LITER		: REAL;		//:= 
	
END_VAR
__IMPLEMENTATION__
(* ######################################################################################### *)
(* ######################################################################################### *)
(* ######################################################################################### *)
IF (iIn_PressureMeasureBuffertank>0) THEN
	rPressureMeasureBuffertank_mA:= INT_TO_REAL (iIn_PressureMeasureBuffertank);
ELSE
	rPressureMeasureBuffertank_mA:= 0;	
END_IF

rPressureMeasureBuffertank_Bar:= rPressureMeasureBuffertank_mA/32767*1000;//0.02 * rPressureMeasureBuffertank_mA;
wPressureMeasureBuffertank_Bar:= REAL_TO_WORD (rPressureMeasureBuffertank_Bar);
wMB_PressureMeasureBuffertank:=  wPressureMeasureBuffertank_Bar;

(* ######################################################################################### *)	
rActTemp:= ((0.0032 * iiIn_TemperatureMeasureBuffertank) - 7.982);	
TON_rActTemp(IN:=rActTemp>=50, PT:=T#5S,  Q=>, ET=>);// Sprawdzanie temperatury zbiornika 
R_Trig_TempErr(CLK:= TON_rActTemp.Q, Q=> );

IF R_Trig_TempErr.Q THEN
	xTank_MBErr_TempOvr:= TRUE;
END_IF
IF xTank_MBErr_TempOvr THEN
	TON_rActTemp(IN:=FALSE, PT:=T#5S,  Q=>, ET=>);// Sprawdzanie temperatury zbiornika 	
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
	levelAnalogSignal:=iOut_VolumeMeasureBuffertank,
	lowLevelValue:=WORD_TO_REAL(wMB_SetPointMIN_VolumeMeasureBuffertank)/10,
	highLevelValue:=WORD_TO_REAL(wMB_SetPointMAX_VolumeMeasureBuffertank)/10,
	//linearization_a:=0.01100928788250430000,
	//linearization_a:= 0.004,
	linearization_a:= 0.0187,
	//linearization_b:=5.1988183444
	//linearization_b:= 17.795
	linearization_b:= - 13.664);


// y = 0,0048x + 0,972
//y = 0,0071x + 55,525			// HG
// y = 0,0042x + 17,795			// Dursol
// y = 0,004x + 0,1512			// Provendi 
//y = 0,0039x - 3,0816			// Provendi
//y = 0,0163x + 20  
//y = 0,0187x - 13,664			// Henkel  3792


rVolumeMeasureBuffertank_L:= fillerMachine.analogLevelSensor.levelValue;
wMB_analogValueVolumeMeasure:=  INT_TO_WORD (iOut_VolumeMeasureBuffertank);
wVolumeMeasureBuffertank_L:= REAL_TO_WORD (rVolumeMeasureBuffertank_L*10);
wMB_VolumeMeasureBuffertank:= wVolumeMeasureBuffertank_L;
g_W_Act_TankLevelNoScaling:= INT_TO_WORD (iIn_VolumeMeasureBuffertank);


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(*
iMinAnalogInputValue			:= 20;
iChangeShapeAnalogInputValue	:= 15780;
rACoefficientQuadraticFunLow	:= 0.0000005795226;
rBCoefficientQuadraticFunLow	:= 0.00275471;
rCCoefficientQuadraticFunLow	:= 5.1;
rACoefficientQuadraticFunHigh	:= -0.0000000160833;
rBCoefficientQuadraticFunHigh	:= 0.004816532;
rCCoefficientQuadraticFunHigh	:= -9;
//rMainTankLiquidLvl				: REAL;		// %
rMAIN_TANK_CAPACITY_LITER		:= 100; 


iMainTankLiquidLevel:= iOut_VolumeMeasureBuffertank;

IF iMainTankLiquidLevel < iMinAnalogInputValue THEN
	rMainTankLiquidLvlLiter := 0;
ELSIF iMainTankLiquidLevel < iChangeShapeAnalogInputValue THEN
	//Quadratic function y=ax^2+bx+c
	rMainTankLiquidLvlLiter := (rACoefficientQuadraticFunLow * iMainTankLiquidLevel * iMainTankLiquidLevel) + 
	(rBCoefficientQuadraticFunLow * iMainTankLiquidLevel) +	rCCoefficientQuadraticFunLow;
ELSE
	//Quadratic function y=ax^2+bx+c
	rMainTankLiquidLvlLiter:= (rACoefficientQuadraticFunHigh * iMainTankLiquidLevel * iMainTankLiquidLevel) + 
	(rBCoefficientQuadraticFunHigh * iMainTankLiquidLevel) + rCCoefficientQuadraticFunHigh;
END_IF;
//Convert to percent
rMainTankLiquidLvl := REAL_TO_USINT((rMainTankLiquidLvlLiter/rMAIN_TANK_CAPACITY_LITER)*100);


rVolumeMeasureBuffertank_L:= rMainTankLiquidLvlLiter;
wMB_analogValueVolumeMeasure:=  INT_TO_WORD (iOut_VolumeMeasureBuffertank);
wVolumeMeasureBuffertank_L:= REAL_TO_WORD (rVolumeMeasureBuffertank_L*10);
wMB_VolumeMeasureBuffertank:= wVolumeMeasureBuffertank_L;
g_W_Act_TankLevelNoScaling:= INT_TO_WORD (iIn_VolumeMeasureBuffertank);
*)


(* ######################################################################################### *)
(*y = -3E-05x2 + 0,5374x - 8E-12*)
iOut_VolumeMeasureBuffertank:= iIn_VolumeMeasureBuffertank;




(* ######################################################################################### *)
(* ######################################################################################### *)
xMB_AirpressureFeedingWaterpump:= xOut_AirpressureFeedingWaterpump;
xMB_AirpressureFeedingBuffertank:= xOut_AirpressureFeedingBuffertank;

(* ######################################################################################### *)
(* ######################################################################################### *)
(*xMB_SafetyValve:= g_b_InA_SafetyValve_AL25A001;*)


(* ######################################################################################### *)
xMB_HIGH_MAX_LEVEL:= xIn_HIGH_MAX_LEVEL;

(* ######################################################################################### *)

(* ######################################################################################### *)

(* ######################################################################################### *)


(* ######################################################################################### *)
(* ######################################################################################### *)
(* ######################################################################################### *)
(* ######################################################################################### *)

