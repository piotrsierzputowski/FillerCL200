__METADATA__
{
  "v3Meta": {
    "objectGuid": "b6c1d0a2-3f4e-4a51-9d27-18e4f0c6a108",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// vBurkPos[n] outputs -> Festo CPX outputs, HMI actual position, alarm (one line per valve)
QwNozzle1Burkert_SetPos1:= machine.vBurkPos[1].outputPosition1;	QwNozzle1Burkert_SetPos2:= machine.vBurkPos[1].outputPosition2;	wMB_Burkert1ActPos:= REAL_TO_WORD(machine.vBurkPos[1].state.actPosition*10);	IF axErrBurkert[1] THEN xMBErr_Nozzle01_Burkert:= TRUE; END_IF
QwNozzle2Burkert_SetPos1:= machine.vBurkPos[2].outputPosition1;	QwNozzle2Burkert_SetPos2:= machine.vBurkPos[2].outputPosition2;	wMB_Burkert2ActPos:= REAL_TO_WORD(machine.vBurkPos[2].state.actPosition*10);	IF axErrBurkert[2] THEN xMBErr_Nozzle02_Burkert:= TRUE; END_IF
QwNozzle3Burkert_SetPos1:= machine.vBurkPos[3].outputPosition1;	QwNozzle3Burkert_SetPos2:= machine.vBurkPos[3].outputPosition2;	wMB_Burkert3ActPos:= REAL_TO_WORD(machine.vBurkPos[3].state.actPosition*10);	IF axErrBurkert[3] THEN xMBErr_Nozzle03_Burkert:= TRUE; END_IF
QwNozzle4Burkert_SetPos1:= machine.vBurkPos[4].outputPosition1;	QwNozzle4Burkert_SetPos2:= machine.vBurkPos[4].outputPosition2;	wMB_Burkert4ActPos:= REAL_TO_WORD(machine.vBurkPos[4].state.actPosition*10);	IF axErrBurkert[4] THEN xMBErr_Nozzle04_Burkert:= TRUE; END_IF
QwNozzle5Burkert_SetPos1:= machine.vBurkPos[5].outputPosition1;	QwNozzle5Burkert_SetPos2:= machine.vBurkPos[5].outputPosition2;	wMB_Burkert5ActPos:= REAL_TO_WORD(machine.vBurkPos[5].state.actPosition*10);	IF axErrBurkert[5] THEN xMBErr_Nozzle05_Burkert:= TRUE; END_IF
QwNozzle6Burkert_SetPos1:= machine.vBurkPos[6].outputPosition1;	QwNozzle6Burkert_SetPos2:= machine.vBurkPos[6].outputPosition2;	wMB_Burkert6ActPos:= REAL_TO_WORD(machine.vBurkPos[6].state.actPosition*10);	IF axErrBurkert[6] THEN xMBErr_Nozzle06_Burkert:= TRUE; END_IF
QwNozzle7Burkert_SetPos1:= machine.vBurkPos[7].outputPosition1;	QwNozzle7Burkert_SetPos2:= machine.vBurkPos[7].outputPosition2;	wMB_Burkert7ActPos:= REAL_TO_WORD(machine.vBurkPos[7].state.actPosition*10);	IF axErrBurkert[7] THEN xMBErr_Nozzle07_Burkert:= TRUE; END_IF
QwNozzle8Burkert_SetPos1:= machine.vBurkPos[8].outputPosition1;	QwNozzle8Burkert_SetPos2:= machine.vBurkPos[8].outputPosition2;	wMB_Burkert8ActPos:= REAL_TO_WORD(machine.vBurkPos[8].state.actPosition*10);	IF axErrBurkert[8] THEN xMBErr_Nozzle08_Burkert:= TRUE; END_IF
QwNozzle9Burkert_SetPos1:= machine.vBurkPos[9].outputPosition1;	QwNozzle9Burkert_SetPos2:= machine.vBurkPos[9].outputPosition2;	wMB_Burkert9ActPos:= REAL_TO_WORD(machine.vBurkPos[9].state.actPosition*10);	IF axErrBurkert[9] THEN xMBErr_Nozzle09_Burkert:= TRUE; END_IF
QwNozzle10Burkert_SetPos1:= machine.vBurkPos[10].outputPosition1;	QwNozzle10Burkert_SetPos2:= machine.vBurkPos[10].outputPosition2;	wMB_Burkert10ActPos:= REAL_TO_WORD(machine.vBurkPos[10].state.actPosition*10);	IF axErrBurkert[10] THEN xMBErr_Nozzle10_Burkert:= TRUE; END_IF
QwNozzle11Burkert_SetPos1:= machine.vBurkPos[11].outputPosition1;	QwNozzle11Burkert_SetPos2:= machine.vBurkPos[11].outputPosition2;	wMB_Burkert11ActPos:= REAL_TO_WORD(machine.vBurkPos[11].state.actPosition*10);	IF axErrBurkert[11] THEN xMBErr_Nozzle11_Burkert:= TRUE; END_IF
QwNozzle12Burkert_SetPos1:= machine.vBurkPos[12].outputPosition1;	QwNozzle12Burkert_SetPos2:= machine.vBurkPos[12].outputPosition2;	wMB_Burkert12ActPos:= REAL_TO_WORD(machine.vBurkPos[12].state.actPosition*10);	IF axErrBurkert[12] THEN xMBErr_Nozzle12_Burkert:= TRUE; END_IF
QwNozzle13Burkert_SetPos1:= machine.vBurkPos[13].outputPosition1;	QwNozzle13Burkert_SetPos2:= machine.vBurkPos[13].outputPosition2;	wMB_Burkert13ActPos:= REAL_TO_WORD(machine.vBurkPos[13].state.actPosition*10);	IF axErrBurkert[13] THEN xMBErr_Nozzle13_Burkert:= TRUE; END_IF
QwNozzle14Burkert_SetPos1:= machine.vBurkPos[14].outputPosition1;	QwNozzle14Burkert_SetPos2:= machine.vBurkPos[14].outputPosition2;	wMB_Burkert14ActPos:= REAL_TO_WORD(machine.vBurkPos[14].state.actPosition*10);	IF axErrBurkert[14] THEN xMBErr_Nozzle14_Burkert:= TRUE; END_IF
QwNozzle15Burkert_SetPos1:= machine.vBurkPos[15].outputPosition1;	QwNozzle15Burkert_SetPos2:= machine.vBurkPos[15].outputPosition2;	wMB_Burkert15ActPos:= REAL_TO_WORD(machine.vBurkPos[15].state.actPosition*10);	IF axErrBurkert[15] THEN xMBErr_Nozzle15_Burkert:= TRUE; END_IF
QwNozzle16Burkert_SetPos1:= machine.vBurkPos[16].outputPosition1;	QwNozzle16Burkert_SetPos2:= machine.vBurkPos[16].outputPosition2;	wMB_Burkert16ActPos:= REAL_TO_WORD(machine.vBurkPos[16].state.actPosition*10);	IF axErrBurkert[16] THEN xMBErr_Nozzle16_Burkert:= TRUE; END_IF
QwNozzle17Burkert_SetPos1:= machine.vBurkPos[17].outputPosition1;	QwNozzle17Burkert_SetPos2:= machine.vBurkPos[17].outputPosition2;	wMB_Burkert17ActPos:= REAL_TO_WORD(machine.vBurkPos[17].state.actPosition*10);	IF axErrBurkert[17] THEN xMBErr_Nozzle17_Burkert:= TRUE; END_IF
QwNozzle18Burkert_SetPos1:= machine.vBurkPos[18].outputPosition1;	QwNozzle18Burkert_SetPos2:= machine.vBurkPos[18].outputPosition2;	wMB_Burkert18ActPos:= REAL_TO_WORD(machine.vBurkPos[18].state.actPosition*10);	IF axErrBurkert[18] THEN xMBErr_Nozzle18_Burkert:= TRUE; END_IF
QwNozzle19Burkert_SetPos1:= machine.vBurkPos[19].outputPosition1;	QwNozzle19Burkert_SetPos2:= machine.vBurkPos[19].outputPosition2;	wMB_Burkert19ActPos:= REAL_TO_WORD(machine.vBurkPos[19].state.actPosition*10);	IF axErrBurkert[19] THEN xMBErr_Nozzle19_Burkert:= TRUE; END_IF
QwNozzle20Burkert_SetPos1:= machine.vBurkPos[20].outputPosition1;	QwNozzle20Burkert_SetPos2:= machine.vBurkPos[20].outputPosition2;	wMB_Burkert20ActPos:= REAL_TO_WORD(machine.vBurkPos[20].state.actPosition*10);	IF axErrBurkert[20] THEN xMBErr_Nozzle20_Burkert:= TRUE; END_IF
QwNozzle21Burkert_SetPos1:= machine.vBurkPos[21].outputPosition1;	QwNozzle21Burkert_SetPos2:= machine.vBurkPos[21].outputPosition2;	wMB_Burkert21ActPos:= REAL_TO_WORD(machine.vBurkPos[21].state.actPosition*10);	IF axErrBurkert[21] THEN xMBErr_Nozzle21_Burkert:= TRUE; END_IF
QwNozzle22Burkert_SetPos1:= machine.vBurkPos[22].outputPosition1;	QwNozzle22Burkert_SetPos2:= machine.vBurkPos[22].outputPosition2;	wMB_Burkert22ActPos:= REAL_TO_WORD(machine.vBurkPos[22].state.actPosition*10);	IF axErrBurkert[22] THEN xMBErr_Nozzle22_Burkert:= TRUE; END_IF
QwNozzle23Burkert_SetPos1:= machine.vBurkPos[23].outputPosition1;	QwNozzle23Burkert_SetPos2:= machine.vBurkPos[23].outputPosition2;	wMB_Burkert23ActPos:= REAL_TO_WORD(machine.vBurkPos[23].state.actPosition*10);	IF axErrBurkert[23] THEN xMBErr_Nozzle23_Burkert:= TRUE; END_IF
QwNozzle24Burkert_SetPos1:= machine.vBurkPos[24].outputPosition1;	QwNozzle24Burkert_SetPos2:= machine.vBurkPos[24].outputPosition2;	wMB_Burkert24ActPos:= REAL_TO_WORD(machine.vBurkPos[24].state.actPosition*10);	IF axErrBurkert[24] THEN xMBErr_Nozzle24_Burkert:= TRUE; END_IF
QwNozzle25Burkert_SetPos1:= machine.vBurkPos[25].outputPosition1;	QwNozzle25Burkert_SetPos2:= machine.vBurkPos[25].outputPosition2;	wMB_Burkert25ActPos:= REAL_TO_WORD(machine.vBurkPos[25].state.actPosition*10);	IF axErrBurkert[25] THEN xMBErr_Nozzle25_Burkert:= TRUE; END_IF
QwNozzle26Burkert_SetPos1:= machine.vBurkPos[26].outputPosition1;	QwNozzle26Burkert_SetPos2:= machine.vBurkPos[26].outputPosition2;	wMB_Burkert26ActPos:= REAL_TO_WORD(machine.vBurkPos[26].state.actPosition*10);	IF axErrBurkert[26] THEN xMBErr_Nozzle26_Burkert:= TRUE; END_IF
QwNozzle27Burkert_SetPos1:= machine.vBurkPos[27].outputPosition1;	QwNozzle27Burkert_SetPos2:= machine.vBurkPos[27].outputPosition2;	wMB_Burkert27ActPos:= REAL_TO_WORD(machine.vBurkPos[27].state.actPosition*10);	IF axErrBurkert[27] THEN xMBErr_Nozzle27_Burkert:= TRUE; END_IF
QwNozzle28Burkert_SetPos1:= machine.vBurkPos[28].outputPosition1;	QwNozzle28Burkert_SetPos2:= machine.vBurkPos[28].outputPosition2;	wMB_Burkert28ActPos:= REAL_TO_WORD(machine.vBurkPos[28].state.actPosition*10);	IF axErrBurkert[28] THEN xMBErr_Nozzle28_Burkert:= TRUE; END_IF
QwNozzle29Burkert_SetPos1:= machine.vBurkPos[29].outputPosition1;	QwNozzle29Burkert_SetPos2:= machine.vBurkPos[29].outputPosition2;	wMB_Burkert29ActPos:= REAL_TO_WORD(machine.vBurkPos[29].state.actPosition*10);	IF axErrBurkert[29] THEN xMBErr_Nozzle29_Burkert:= TRUE; END_IF
QwNozzle30Burkert_SetPos1:= machine.vBurkPos[30].outputPosition1;	QwNozzle30Burkert_SetPos2:= machine.vBurkPos[30].outputPosition2;	wMB_Burkert30ActPos:= REAL_TO_WORD(machine.vBurkPos[30].state.actPosition*10);	IF axErrBurkert[30] THEN xMBErr_Nozzle30_Burkert:= TRUE; END_IF
QwNozzle31Burkert_SetPos1:= machine.vBurkPos[31].outputPosition1;	QwNozzle31Burkert_SetPos2:= machine.vBurkPos[31].outputPosition2;	wMB_Burkert31ActPos:= REAL_TO_WORD(machine.vBurkPos[31].state.actPosition*10);	IF axErrBurkert[31] THEN xMBErr_Nozzle31_Burkert:= TRUE; END_IF
QwNozzle32Burkert_SetPos1:= machine.vBurkPos[32].outputPosition1;	QwNozzle32Burkert_SetPos2:= machine.vBurkPos[32].outputPosition2;	wMB_Burkert32ActPos:= REAL_TO_WORD(machine.vBurkPos[32].state.actPosition*10);	IF axErrBurkert[32] THEN xMBErr_Nozzle32_Burkert:= TRUE; END_IF
