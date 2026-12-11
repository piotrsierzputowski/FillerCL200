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
//wMB_Plc_CycleDelay				:= R46102;
wMB_Plc_DosDelayCycle			:= R46102;

wMB_Plc_TotalDoseL				:= R46107;
wMB_Plc_TotalDoseH				:= R46108;

wMB_Plc_InitialDose				:= R46103;
wMB_Plc_MainDose				:= R46105;


wMB_Plc_NozzleCorr[1]			:= R46110;
wMB_Plc_NozzleCorr[2]			:= R46111;
wMB_Plc_NozzleCorr[3]			:= R46112;
wMB_Plc_NozzleCorr[4]			:= R46113;
wMB_Plc_NozzleCorr[5]			:= R46114;
wMB_Plc_NozzleCorr[6]			:= R46115;
wMB_Plc_NozzleCorr[7]			:= R46116;
wMB_Plc_NozzleCorr[8]			:= R46117;
wMB_Plc_NozzleCorr[9]			:= R46118;
wMB_Plc_NozzleCorr[10]			:= R46119;

wMB_Plc_NozzleCorr[11]			:= R46120;
wMB_Plc_NozzleCorr[12]			:= R46121;
wMB_Plc_NozzleCorr[13]			:= R46122;
wMB_Plc_NozzleCorr[14]			:= R46123;
wMB_Plc_NozzleCorr[15]			:= R46124;
wMB_Plc_NozzleCorr[16]			:= R46125;
wMB_Plc_NozzleCorr[17]			:= R46126;
wMB_Plc_NozzleCorr[18]			:= R46127;
wMB_Plc_NozzleCorr[19]			:= R46128;
wMB_Plc_NozzleCorr[20]			:= R46129;

wMB_Plc_NozzleCorr[21]			:= R46130;
wMB_Plc_NozzleCorr[22]			:= R46131;
wMB_Plc_NozzleCorr[23]			:= R46132;
wMB_Plc_NozzleCorr[24]			:= R46133;
wMB_Plc_NozzleCorr[25]			:= R46134;
wMB_Plc_NozzleCorr[26]			:= R46135;
wMB_Plc_NozzleCorr[27]			:= R46136;
wMB_Plc_NozzleCorr[28]			:= R46137;
wMB_Plc_NozzleCorr[29]			:= R46138;
wMB_Plc_NozzleCorr[30]			:= R46139;

wMB_Plc_NozzleCorr[31]			:= R46140;
wMB_Plc_NozzleCorr[32]			:= R46141;


wMB_Plc_DosDelayCalcCorrection	:= R46151;
wMB_Plc_DosMaxTimeCycle			:= R46153;
wMB_Plc_DosingCorrFactor		:= R46154;
wMB_Plc_DeficiencyDose			:= R46155;
wMB_Plc_NozzleNumberBefore		:= R46156;

wMB_Plc_TotalDoseMin_L			:= R46157;
wMB_Plc_TotalDoseMin_H			:= R46158;
wMB_Plc_TotalDoseMax_L			:= R46159;
wMB_Plc_TotalDoseMax_H			:= R46160;



xClrCorDosing					:= R46055.10;
R46055.10 := FALSE;

rTotalDose := wMB_Plc_TotalDoseL + wMB_Plc_TotalDoseH*16#FFFF;
FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
	rNozzleCorr[idxNozzle] := INT_TO_REAL(WORD_TO_INT(wMB_Plc_NozzleCorr[idxNozzle]));
END_FOR
//rInitialDose := WORD_TO_REAL(wMB_Plc_InitialDose)/10000;
//rMainDose := WORD_TO_REAL(wMB_Plc_MainDose)/10000;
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
(*machine.CorrectPositions.ClearCorrection();
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	machine.vBurkPos[inx].setPosition();	
END_FOR*)
distep_checkDoseChange:= 500;


500:
rOldTotalDose:= rTotalDose;
distep_checkDoseChange:= 0;



END_CASE

