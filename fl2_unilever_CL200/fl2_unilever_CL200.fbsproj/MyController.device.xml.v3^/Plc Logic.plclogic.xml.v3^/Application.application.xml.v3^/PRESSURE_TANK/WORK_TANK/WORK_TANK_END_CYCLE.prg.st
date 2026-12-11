__METADATA__
{
  "v3Meta": {
    "objectGuid": "60db445a-2be2-4c0d-a95e-b0453e9137d5",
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
PROGRAM WORK_TANK_END_CYCLE
VAR
	R_TRIG_MinLevel: R_TRIG;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
xMBRun_TankVolumeMin_EndCycleMode:= R403057.0;
xMBStop_TankVolumeMin_EndCycleMode:= R403058.0;

(* ##################################################################################### *)
IF xMBRun_TankVolumeMin_EndCycleMode AND xTank_Zn_PRACA THEN
	xMBRun_TankVolumeMin_EndCycleMode:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= TRUE;
	iCnt_MaxToStopProd:= WORD_TO_INT (g_W_MaxCycleToStop);
	R403057:= R403057 AND ( 2#1111_1111_1111_1110);
ELSIF xMBRun_TankVolumeMin_EndCycleMode  AND (NOT xTank_Zn_PRACA) THEN
	xMBRun_TankVolumeMin_EndCycleMode:= FALSE;
	R403057:= R403057 AND ( 2#1111_1111_1111_1110);	
END_IF

IF xMBStop_TankVolumeMin_EndCycleMode THEN
	xMBStop_TankVolumeMin_EndCycleMode:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	R403058:= R403058 AND ( 2#1111_1111_1111_1110);
END_IF



(* ###################################################################################################################### *)
xMBStop_TankVolumeMin_LevelMin:= R403058.1;

(* ##################################################################################### *)
IF xMBStop_TankVolumeMin_LevelMin THEN
	xMBStop_TankVolumeMin_LevelMin:= FALSE;
	xMB_TankVolumeMin_LevelMin:= FALSE;
	R403058:= R403058 AND ( 2#1111_1111_1111_1101);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Old condition for stopping the filling machine.
IF xMB_TankVolumeMin_EndCycleMode AND (rVolumeMeasureBuffertank_L < rSetPointMIN_STOP_VolumeMeasureBuffertank) THEN
	(*xMB_TankVolumeMin_EndCycleMode:= FALSE;*)
	xTANK_Send_MFILL_TankMinLevel:= TRUE;
END_IF
*)
(* New condition - machine should stop even when operator did not shitch on finish tank mode *)
IF (rVolumeMeasureBuffertank_L  < rSetPointMIN_STOP_VolumeMeasureBuffertank) THEN
	xTANK_Send_MFILL_TankMinLevel:= TRUE;
END_IF	

IF (wMB_MaxDosingRepeatAfterTankEnd < 1) THEN// OR (wMB_MaxDosingRepeatAfterTankEnd > 10) THEN
	g_W_MaxCycleToStop:= 1;	
ELSE
	g_W_MaxCycleToStop:= wMB_MaxDosingRepeatAfterTankEnd;
END_IF
 

R_TRIG_MinLevel (CLK:= xTANK_Send_MFILL_TankMinLevel, Q=> );
IF R_TRIG_MinLevel.Q  THEN
	iCnt_MaxToStopProd:= WORD_TO_INT (g_W_MaxCycleToStop);
END_IF


IF (rVolumeMeasureBuffertank_L  > (rSetPointMIN_STOP_VolumeMeasureBuffertank + 25)) THEN	
	xTANK_Send_MFILL_TankMinLevel:= FALSE;
	
END_IF

IF (iCnt_MaxToStopProd < 1 AND machine.state.finishProduction AND xTANK_Send_MFILL_TankMinLevel) THEN
	machine.state.finishProduction:=FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

