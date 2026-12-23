__METADATA__
{
  "v3Meta": {
    "objectGuid": "476be2a5-c0d7-4cfd-91e0-95fecde9076a",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
wMB_Plc_DosDelayCycle			:= wMBDos_DosDelayCycle;

wMB_Plc_TotalDoseL				:= wMBDos_TotalDoseL;
wMB_Plc_TotalDoseH				:= wMBDos_TotalDoseH;

wMB_Plc_InitialDose				:= wMBDos_InitialDose;
wMB_Plc_MainDose				:= wMBDos_MainDose;


wMB_Plc_NozzleCorr[1]			:= wMBDos_NozzleCorr01;
wMB_Plc_NozzleCorr[2]			:= wMBDos_NozzleCorr02;
wMB_Plc_NozzleCorr[3]			:= wMBDos_NozzleCorr03;
wMB_Plc_NozzleCorr[4]			:= wMBDos_NozzleCorr04;
wMB_Plc_NozzleCorr[5]			:= wMBDos_NozzleCorr05;
wMB_Plc_NozzleCorr[6]			:= wMBDos_NozzleCorr06;
wMB_Plc_NozzleCorr[7]			:= wMBDos_NozzleCorr07;
wMB_Plc_NozzleCorr[8]			:= wMBDos_NozzleCorr08;
wMB_Plc_NozzleCorr[9]			:= wMBDos_NozzleCorr09;
wMB_Plc_NozzleCorr[10]			:= wMBDos_NozzleCorr10;

wMB_Plc_NozzleCorr[11]			:= wMBDos_NozzleCorr11;
wMB_Plc_NozzleCorr[12]			:= wMBDos_NozzleCorr12;
wMB_Plc_NozzleCorr[13]			:= wMBDos_NozzleCorr13;
wMB_Plc_NozzleCorr[14]			:= wMBDos_NozzleCorr14;
wMB_Plc_NozzleCorr[15]			:= wMBDos_NozzleCorr15;
wMB_Plc_NozzleCorr[16]			:= wMBDos_NozzleCorr16;
wMB_Plc_NozzleCorr[17]			:= wMBDos_NozzleCorr17;
wMB_Plc_NozzleCorr[18]			:= wMBDos_NozzleCorr18;
wMB_Plc_NozzleCorr[19]			:= wMBDos_NozzleCorr19;
wMB_Plc_NozzleCorr[20]			:= wMBDos_NozzleCorr20;

wMB_Plc_NozzleCorr[21]			:= wMBDos_NozzleCorr21;
wMB_Plc_NozzleCorr[22]			:= wMBDos_NozzleCorr22;
wMB_Plc_NozzleCorr[23]			:= wMBDos_NozzleCorr23;
wMB_Plc_NozzleCorr[24]			:= wMBDos_NozzleCorr24;
wMB_Plc_NozzleCorr[25]			:= wMBDos_NozzleCorr25;
wMB_Plc_NozzleCorr[26]			:= wMBDos_NozzleCorr26;
wMB_Plc_NozzleCorr[27]			:= wMBDos_NozzleCorr27;
wMB_Plc_NozzleCorr[28]			:= wMBDos_NozzleCorr28;
wMB_Plc_NozzleCorr[29]			:= wMBDos_NozzleCorr29;
wMB_Plc_NozzleCorr[30]			:= wMBDos_NozzleCorr30;

wMB_Plc_NozzleCorr[31]			:= wMBDos_NozzleCorr31;
wMB_Plc_NozzleCorr[32]			:= wMBDos_NozzleCorr32;


wMB_Plc_DosDelayCalcCorrection	:= wMBDos_DosDelayCalcCorr;
wMB_Plc_DosMaxTimeCycle			:= wMBDos_DosMaxTimeCycle;
wMB_Plc_DosingCorrFactor		:= wMBDos_DosingCorrFactor;
wMB_Plc_DeficiencyDose			:= wMBDos_DeficiencyDose;
wMB_Plc_NozzleNumberBefore		:= wMBDos_NozzleNumberBefore;

wMB_Plc_TotalDoseMin_L			:= wMBDos_TotalDoseMin_L;
wMB_Plc_TotalDoseMin_H			:= wMBDos_TotalDoseMin_H;
wMB_Plc_TotalDoseMax_L			:= wMBDos_TotalDoseMax_L;
wMB_Plc_TotalDoseMax_H			:= wMBDos_TotalDoseMax_H;



xClrCorDosing					:= wMBDos_Cmd.10;
wMBDos_Cmd.10 := FALSE;

rTotalDose := UDINT_TO_REAL(WORD_TO_UDINT(wMB_Plc_TotalDoseL) + WORD_TO_UDINT(wMB_Plc_TotalDoseH) * UDINT#65536);
FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
	rNozzleCorr[idxNozzle] := INT_TO_REAL(WORD_TO_INT(wMB_Plc_NozzleCorr[idxNozzle]));
END_FOR
rInitialDose := WORD_TO_REAL(wMB_Plc_InitialDose)/rTotalDose;
rMainDose := WORD_TO_REAL(wMB_Plc_MainDose)/rTotalDose;

rDosDelayCalcCorrection := WORD_TO_REAL(wMB_Plc_DosDelayCalcCorrection)/1000;
rDosingCorrFactor := WORD_TO_REAL(wMB_Plc_DosingCorrFactor)/10;
rDosDelayCycle := WORD_TO_REAL(wMB_Plc_DosDelayCycle)/1000;
rDosMaxTimeCycle := WORD_TO_REAL(wMB_Plc_DosMaxTimeCycle)/100;




CASE distep_checkDoseChange  OF
	
0:
IF (ABS(rTotalDose - rOldTotalDose) > 500) THEN
	distep_checkDoseChange:= 10;	
ELSE
	distep_checkDoseChange:= 500;
END_IF

10:
FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzleDosing[idxNozzle].drive.clr_correction();
END_FOR
distep_checkDoseChange:= 500;


500:
rOldTotalDose:= rTotalDose;
distep_checkDoseChange:= 0;



END_CASE

