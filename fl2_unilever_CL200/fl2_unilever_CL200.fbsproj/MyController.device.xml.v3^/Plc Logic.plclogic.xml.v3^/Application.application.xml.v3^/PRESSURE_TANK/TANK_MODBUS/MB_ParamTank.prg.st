__METADATA__
{
  "v3Meta": {
    "objectGuid": "1ed2b874-7d2d-4d00-a238-8ae4b71ef286",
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
PROGRAM MB_ParamTank
VAR
	(*wMB_SetPointMIN_VolumeMeasureBuffertank: WORD;
	wMB_SetPointMAX_VolumeMeasureBuffertank: WORD;*)
END_VAR
__IMPLEMENTATION__
;
(* ###################################################################################################################### *)
rSetPointMIN_VolumeMeasureBuffertank		:= WORD_TO_REAL (wMB_SetPointMIN_VolumeMeasureBuffertank)/10;
rSetPointMAX_VolumeMeasureBuffertank		:= WORD_TO_REAL (wMB_SetPointMAX_VolumeMeasureBuffertank)/10;
rSetPointMAX_CLEAN_VolumeMeasureBuffertank	:= WORD_TO_REAL (wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank)/10;
rSetPointMIN_STOP_VolumeMeasureBuffertank	:= WORD_TO_REAL (wMB_SetPointMIN_STOP_VolumeMeasureBuffertank)/10;
rSetPointHighMAX_VolumeMeasureBuffertank	:= WORD_TO_REAL (wMB_SetPointHighMAX_VolumeMeasureBuffertank)/10;


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
rSetPointPressureMeasureBuffertank:= WORD_TO_REAL (wMB_SetPointPressureMeasureBuffertank);
rMB_PressureTolerance:= WORD_TO_REAL (wMB_PressureTolerance);

rEmptyingSetPointPressureMeasureBuffertank	:= WORD_TO_REAL (wMB_EmptyingPointPressureMeasureBuffertank);
rCleanSetPointPressureMeasureBuffertank		:= WORD_TO_REAL (wMB_CleanSetPointPressureMeasureBuffertank);
rBlowinggSetPointPressureMeasureBuffertank	:= WORD_TO_REAL (wMB_BlowingPointPressureMeasureBuffertank);


rVolumeMeasureBuffertank_Hist_High:= WORD_TO_REAL (wMB_PressureMeasureBuffertank_Hist_High);
rVolumeMeasureBuffertank_Hist_Low:= WORD_TO_REAL (wMB_PressureMeasureBuffertank_Hist_Low);


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
//iTankZeroLevel:= 23;
iTankZeroLevel:= 10;
(* 0 - 100 % *)
(*wMB_AdjValvePressureControlBuffertank*)
iMax_AdjValvePressureControlBuffertank:= 32767;//15000;// 32000;//11000;//30000;
iMin_AdjValvePressureControlBuffertank:= 0;// 4000;
//iOffset_AdjValvePressureControlBuffertank:= 5000;
iOffset_AdjValvePressureControlBuffertank:= 7500;//22500;//7500;
//i50_AdjValvePressureControlBuffertank:= 25000;
i50_AdjValvePressureControlBuffertank:= 32767;//15000;
IF (wMB_AdjValvePressureControlBuffertank > 100) THEN
	iSetPointProcent_AdjValvePressureControlBuffertank:= WORD_TO_INT (100);
ELSE
	iSetPointProcent_AdjValvePressureControlBuffertank:= WORD_TO_INT (wMB_AdjValvePressureControlBuffertank);
END_IF 

rSetPoint_AdjValvePressureControlBuffertank:= 
	(((iMax_AdjValvePressureControlBuffertank - iMin_AdjValvePressureControlBuffertank) * 
		iSetPointProcent_AdjValvePressureControlBuffertank) / 100 )+ iMin_AdjValvePressureControlBuffertank;
(* HMI *)
iSetPintHMI_AdjValvePressureControlBuffertank:= REAL_TO_INT (rSetPoint_AdjValvePressureControlBuffertank);
(* PLC *)
iSetPintPLC_AdjValvePressureControlBuffertank:= REAL_TO_INT (rSetPointPLC_AdjValvePressureControlBuffertank);




(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

