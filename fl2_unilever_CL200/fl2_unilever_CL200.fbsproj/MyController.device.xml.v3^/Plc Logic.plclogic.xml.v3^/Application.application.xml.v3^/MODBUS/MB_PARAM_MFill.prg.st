__METADATA__
{
  "v3Meta": {
    "objectGuid": "2ccb2fa4-878c-4bc2-8eda-09bdc075edbd",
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
PROGRAM MB_PARAM_MFill
VAR
	g_REAL_TrnOpakSpeed: REAL;
	g_REAL_TIME_CzasWON: REAL;

	g_REAL_TRN_SPEED_m_s: REAL;
	g_REAL_TIME_START_SEP_KONTR: REAL;
	g_TIME_START_SEP_BEZ_CZ_WY: TIME;
	g_REAL_Dluosc_Wyjazdu: REAL;
	g_REAL_TrnOpakSpeed_WyjazdOpak: REAL;
	g_REAL_TrnOpakSpeed_WyjazdOpak_m_s: REAL;
	g_REAL_TIME_CzasWyjazduOpakCyklEND: REAL;

	g_REAL_TIME_START_SEP_WY_NAL: REAL;
	g_TIME_START_SEP_NAL_BEZ_CZ_WY: TIME;

	rMax_Czas_Pracy_Pompy_Zewn: REAL;
	rMax_Czas_Poz_Wyl: REAL;
	rMax_Czas_Cyklu_Wyl: REAL;
	g_R_CzasKontrSuchobieguON: REAL;
	g_R_CzasKontrSuchobieguOFF: REAL;
END_VAR
__IMPLEMENTATION__
(* ###################################################################### *)
xMBPar_FillerON				:= wMBPar_Filler.0;
xMBPar_NozzleMode					:= wMBPar_Filler.1;
xMBPar_TrayMode					:= wMBPar_Filler.2;
xMBPar_ExtStart_EN				:= wMBPar_Filler.3;
xMBPar_CycleMode					:= wMBPar_Filler.4;
xMBPar_Pump						:= wMBPar_Filler.6;
xMBPar_ZamWyl					:= wMBPar_Filler.7;
xMBPar_PumpInit					:= wMBPar_Filler.8;

xMBParam_NozzleSynchro			:= wMBPar_Filler.10;
xMBPar_DosingON					:= wMBPar_Filler.11;
xMBPar_LeakErrON				:= wMBPar_Filler.14;	
xMBPar_LeakDetection			:= wMBPar_Filler.15;

(* ###################################################################### *)
xMB_Zakr_ON						:= wMBPar_Options1.0;
xMB_ExtPompa_ON					:= wMBPar_Options1.2;
xMB_Centrownik					:= wMBPar_Options1.7;
xMB_PompaStartStop				:= wMBPar_Options1.9;
xMB_TypPompy						:= wMBPar_Options1.11;
xMB_PrzelewCloseCycle			:= wMBPar_Options1.12;

(* ###################################################################### *)
xMBPar_MainZawClose_StartStop_ON	:= wMBPar_Options2.3;
xMBPar_KolektorPrawy				:= wMBPar_Options2.4;
xMBPar_DV1_ExtPump_ON			:= wMBPar_Options2.6;
xMBPar_DV2_ExtPump_ON			:= wMBPar_Options2.7;
		
xMBPar_VacumCleaner_ON			:= wMBPar_Options2.8;
xMBPar_PackageBlow_ON			:= wMBPar_Options2.9;

(* ###################################################################### *)
xMBPar_Odsysanie_ON				:= wMBPar_Options3.1;
xMBPar_KontrOpakPAX				:= wMBPar_Options3.2;
xMBPar_PumpCzPozMinMaxON		:= wMBPar_Options3.3;
xMBPar_ExtDevice_Enable			:= wMBPar_Options3.4;
xMBPar_PRZYGRZEWANIE_1_ON		:= wMBPar_Options3.8;
xMBPar_ZGRZEWANIE_1_ON			:= wMBPar_Options3.9;
xMBPar_Suchobieg_Err				:= wMBPar_Options3.10;
xMBPar_Suchobieg_Oddzielny		:= wMBPar_Options3.11;
xMBPar_OvrStopZakr				:= wMBPar_Options3.13;
xMBPar_KontrCentrClose			:= wMBPar_Options3.14;
xMBPar_Suchobieg_ON				:= wMBPar_Options3.15;

(* ###################################################################### *)
xMBPar_DosingDuringNozzleMove	:= wMBPar_Dosing.3;

xMBPar_DosingCorrectionTankLevel	:= wMBPar_Dosing.9;
xMBPar_DosingStopDuringRefill	:= wMBPar_Dosing.10;


(* ###################################################################### *)
xMB_CleanOnWork_ON				:= wMBPar_Verification.0;
xMB_OutCapVerification_ON		:= wMBPar_Verification.2;
xMB_PlatineVerification_ON		:= wMBPar_Verification.4;

(* ###################################################################### *)

xMBPar_PRZYGRZEWANIE_2_ON		:= wMBPar_Sealing2.0;
xMBPar_ZGRZEWANIE_2_ON			:= wMBPar_Sealing2.1;
	
(* ###################################################################### *)
xMBPar_NAK_WIECZK_1_ON			:= wMBPar_Caps.0;
xMBPar_WB_WIECZK_1_ON			:= wMBPar_Caps.1;

(* ###################################################################### *)

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)
rNozzle_PosMin					:= WORD_TO_REAL (wMB_NozzleMinPos);
rNozzle_PosPosr1				:= WORD_TO_REAL (wMB_NozzleMiddlePos1);
rNozzle_PosPosr2				:= WORD_TO_REAL (wMB_NozzleMiddlePos2);
rNozzle_PosMax					:= WORD_TO_REAL (wMB_NozzleMaxPos);
rNozzle_PosStartDosing			:= WORD_TO_REAL (wMB_PosNozzleStartDosing);
rNozzle_DelayCentr				:= WORD_TO_REAL (wMB_Op_WYL_CENTR_mm);
rNozzle_SpeedDown				:= WORD_TO_REAL (wMB_NozzleSpeed_Down);
rNozzle_SpeedDosingMain1		:= WORD_TO_REAL (wMB_NozzleSpeedMainDose1);
rNozzle_SpeedDosingMain2		:= WORD_TO_REAL (wMB_NozzleSpeedMainDose2);
rNozzle_SpeedUp					:= WORD_TO_REAL (wMB_NozzleSpeed_Up);

(* ###################################################################### *)
rACC_Up_Nozzle					:= WORD_TO_REAL(wMB_Nozzle_Acc_Up);
rDCC_Up_Nozzle					:= WORD_TO_REAL(wMB_Nozzle_Dcc_Up);
rACC_Down_Nozzle				:= WORD_TO_REAL(wMB_Nozzle_Acc_Down);
rDCC_Down_Nozzle				:= WORD_TO_REAL(wMB_Nozzle_Dcc_Down);

(* ###################################################################### *)

(* ###################################################################### *)
rACC_P							:= WORD_TO_REAL(wMB_ServoPush_Acc) * 100;
rDCC_P							:= WORD_TO_REAL(wMB_ServoPush_Dcc) * 100;

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)

g_TIME_CzasOczekiwaniaNaStartDoz	:= WORD_TO_TIME (wMB_OpStartuCykluSTM*10) + T#2S;

g_TIME_OpoznienieStartuCentr	 	:= WORD_TO_TIME (wMB_OpoznienieStartuCentr*10);

g_TIME_Czas_braku_Opk_Sep_WY_Nal 	:= WORD_TO_TIME (wMB_TimeNoPackageOutSep*10);
(* @@@ *)


rMax_Czas_Poz_Wyl:= WORD_TO_REAL (wMB_MaxTimeNozzleInit) * 100;
g_TIME_Max_Czas_Poz_Wyl:= REAL_TO_TIME (rMax_Czas_Poz_Wyl);

rMax_Czas_Cyklu_Wyl:= WORD_TO_REAL (wMB_MaxTimeNozzleCycle) * 100;
timMaxTimeNozzleCycle:= REAL_TO_TIME (rMax_Czas_Cyklu_Wyl);

g_TIME_Start_Sep_WE:= WORD_TO_TIME (wMB_SepWE_Start*10);

(* ###################################################################### *)
(* ###################################################################### *)
g_REAL_TrnOpakSpeed:= WORD_TO_REAL (wMB_TRN_Speed_SLOW );


(* ###################################################################### *)
(* ###################################################################### *)
(* Separator WE i WY *)
(* Wyliczenie czasu wysuniecia sepratora w zaleznosci od predkosci transportera *)
g_REAL_TRN_SPEED_m_s:= g_REAL_TrnOpakSpeed/60.0;
IF (g_REAL_TRN_SPEED_m_s>0) THEN
	g_REAL_TIME_START_SEP_KONTR:=  (WORD_TO_REAL(wMB_StartSepKontr)) / g_REAL_TRN_SPEED_m_s;
ELSE
	g_REAL_TIME_START_SEP_KONTR:=  (WORD_TO_REAL(wMB_StartSepKontr)) / 1;
END_IF
g_TIME_START_SEP_BEZ_CZ_WY:= REAL_TO_TIME (g_REAL_TIME_START_SEP_KONTR);

IF (g_TIME_START_SEP_BEZ_CZ_WY > g_TIME_CzasWyjsciaSepKontr) THEN
	g_TIME_StartSepKontr:= g_TIME_START_SEP_BEZ_CZ_WY-g_TIME_CzasWyjsciaSepKontr;
ELSE
	g_TIME_StartSepKontr:= T#0s;
END_IF

g_TIME_StopSepKontr:= WORD_TO_TIME (wMB_StopSepKontr*10);

(* ###################################################################### *)
(* ###################################################################### *)
(* Wyliczenie czasu wyjazdu opakowan *)
g_REAL_Dluosc_Wyjazdu:= 1700;
g_REAL_TrnOpakSpeed_WyjazdOpak:= WORD_TO_REAL (wMB_TRN_Speed_SLOW );
g_REAL_TrnOpakSpeed_WyjazdOpak_m_s:= g_REAL_TrnOpakSpeed_WyjazdOpak/600.0;
IF (g_REAL_TrnOpakSpeed_WyjazdOpak_m_s>0) THEN
	g_REAL_TIME_CzasWyjazduOpakCyklEND:=  (g_REAL_Dluosc_Wyjazdu)/ g_REAL_TrnOpakSpeed_WyjazdOpak_m_s;
ELSE
	g_REAL_TIME_CzasWyjazduOpakCyklEND:=  (g_REAL_Dluosc_Wyjazdu) / 1;
END_IF

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)

(* ###################################################################### *)
g_TIME_OpPodnWylewek:= WORD_TO_TIME (wMB_OpPodnWylewek*10);
g_TIME_OpPodnWylewekPrzedCyklem:= WORD_TO_TIME (wMB_OpPodnWylewekPrzedCyklem*10);


(* ###################################################################### *)
g_R_CzasKontrSuchobieguON:= WORD_TO_REAL (wMB_CzasKontrSuchobieguON) * 100;
g_TIME_CzasKontrSuchobieguON:= REAL_TO_TIME (g_R_CzasKontrSuchobieguON);
	
g_R_CzasKontrSuchobieguOFF:= WORD_TO_REAL (wMB_CzasKontrSuchobieguOFF) * 100;
g_TIME_CzasKontrSuchobieguOFF:= REAL_TO_TIME (g_R_CzasKontrSuchobieguOFF);

g_TIME_CzasCzPozMinON:= WORD_TO_TIME (wMB_CzasCzPozMinON*10);
g_TIME_CzasCzPozMinOFF:= WORD_TO_TIME (wMB_CzasCzPozMinOFF*10);
g_TIME_CzasCzPozMaxON:= WORD_TO_TIME (wMB_CzasCzPozMaxON*10);
g_TIME_CzasCzPozMaxOFF:= WORD_TO_TIME (wMB_CzasCzPozMaxOFF*10);

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)


(* ######################################################################################################### *)
(* ########################################################## *)

