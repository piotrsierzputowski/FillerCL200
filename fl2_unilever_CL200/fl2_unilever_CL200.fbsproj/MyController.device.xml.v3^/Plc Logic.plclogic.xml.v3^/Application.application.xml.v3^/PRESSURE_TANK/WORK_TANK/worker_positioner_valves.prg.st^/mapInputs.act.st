__METADATA__
{
  "v3Meta": {
    "objectGuid": "b6c1d0a2-3f4e-4a51-9d27-18e4f0c6a107",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// HMI setpoint, Festo CPX I/O and IO-Link port (PQI) of each Burkert valve -> vBurkPos[n] inputs
// one line per valve: the I/O variables are created by the FL_CPX_1 I/O mapping (FIL-24: map them to arrays)
aiSetpoint[1]:= wMB_Burkert1Setpoint;	machine.vBurkPos[1].PQI_Input:= PQI_burkert_2_1;	machine.vBurkPos[1].port:= 4;	machine.vBurkPos[1].actPosition1:= IwNozzle1Burkert_pos1;	machine.vBurkPos[1].actPosition2:= IwNozzle1Burkert_pos2;	machine.vBurkPos[1].statusWord:= IwNozzle1Burkert_status;
aiSetpoint[2]:= wMB_Burkert2Setpoint;	machine.vBurkPos[2].PQI_Input:= PQI_burkert_2_1;	machine.vBurkPos[2].port:= 3;	machine.vBurkPos[2].actPosition1:= IwNozzle2Burkert_pos1;	machine.vBurkPos[2].actPosition2:= IwNozzle2Burkert_pos2;	machine.vBurkPos[2].statusWord:= IwNozzle2Burkert_status;
aiSetpoint[3]:= wMB_Burkert3Setpoint;	machine.vBurkPos[3].PQI_Input:= PQI_burkert_4_3;	machine.vBurkPos[3].port:= 2;	machine.vBurkPos[3].actPosition1:= IwNozzle3Burkert_pos1;	machine.vBurkPos[3].actPosition2:= IwNozzle3Burkert_pos2;	machine.vBurkPos[3].statusWord:= IwNozzle3Burkert_status;
aiSetpoint[4]:= wMB_Burkert4Setpoint;	machine.vBurkPos[4].PQI_Input:= PQI_burkert_4_3;	machine.vBurkPos[4].port:= 1;	machine.vBurkPos[4].actPosition1:= IwNozzle4Burkert_pos1;	machine.vBurkPos[4].actPosition2:= IwNozzle4Burkert_pos2;	machine.vBurkPos[4].statusWord:= IwNozzle4Burkert_status;
aiSetpoint[5]:= wMB_Burkert5Setpoint;	machine.vBurkPos[5].PQI_Input:= PQI_burkert_5_6;	machine.vBurkPos[5].port:= 1;	machine.vBurkPos[5].actPosition1:= IwNozzle5Burkert_pos1;	machine.vBurkPos[5].actPosition2:= IwNozzle5Burkert_pos2;	machine.vBurkPos[5].statusWord:= IwNozzle5Burkert_status;
aiSetpoint[6]:= wMB_Burkert6Setpoint;	machine.vBurkPos[6].PQI_Input:= PQI_burkert_5_6;	machine.vBurkPos[6].port:= 2;	machine.vBurkPos[6].actPosition1:= IwNozzle6Burkert_pos1;	machine.vBurkPos[6].actPosition2:= IwNozzle6Burkert_pos2;	machine.vBurkPos[6].statusWord:= IwNozzle6Burkert_status;
aiSetpoint[7]:= wMB_Burkert7Setpoint;	machine.vBurkPos[7].PQI_Input:= PQI_burkert_7_8;	machine.vBurkPos[7].port:= 3;	machine.vBurkPos[7].actPosition1:= IwNozzle7Burkert_pos1;	machine.vBurkPos[7].actPosition2:= IwNozzle7Burkert_pos2;	machine.vBurkPos[7].statusWord:= IwNozzle7Burkert_status;
aiSetpoint[8]:= wMB_Burkert8Setpoint;	machine.vBurkPos[8].PQI_Input:= PQI_burkert_7_8;	machine.vBurkPos[8].port:= 4;	machine.vBurkPos[8].actPosition1:= IwNozzle8Burkert_pos1;	machine.vBurkPos[8].actPosition2:= IwNozzle8Burkert_pos2;	machine.vBurkPos[8].statusWord:= IwNozzle8Burkert_status;
aiSetpoint[9]:= wMB_Burkert9Setpoint;	machine.vBurkPos[9].PQI_Input:= PQI_burkert_10_9;	machine.vBurkPos[9].port:= 4;	machine.vBurkPos[9].actPosition1:= IwNozzle9Burkert_pos1;	machine.vBurkPos[9].actPosition2:= IwNozzle9Burkert_pos2;	machine.vBurkPos[9].statusWord:= IwNozzle9Burkert_status;
aiSetpoint[10]:= wMB_Burkert10Setpoint;	machine.vBurkPos[10].PQI_Input:= PQI_burkert_10_9;	machine.vBurkPos[10].port:= 3;	machine.vBurkPos[10].actPosition1:= IwNozzle10Burkert_pos1;	machine.vBurkPos[10].actPosition2:= IwNozzle10Burkert_pos2;	machine.vBurkPos[10].statusWord:= IwNozzle10Burkert_status;
aiSetpoint[11]:= wMB_Burkert11Setpoint;	machine.vBurkPos[11].PQI_Input:= PQI_burkert_12_11;	machine.vBurkPos[11].port:= 2;	machine.vBurkPos[11].actPosition1:= IwNozzle11Burkert_pos1;	machine.vBurkPos[11].actPosition2:= IwNozzle11Burkert_pos2;	machine.vBurkPos[11].statusWord:= IwNozzle11Burkert_status;
aiSetpoint[12]:= wMB_Burkert12Setpoint;	machine.vBurkPos[12].PQI_Input:= PQI_burkert_12_11;	machine.vBurkPos[12].port:= 1;	machine.vBurkPos[12].actPosition1:= IwNozzle12Burkert_pos1;	machine.vBurkPos[12].actPosition2:= IwNozzle12Burkert_pos2;	machine.vBurkPos[12].statusWord:= IwNozzle12Burkert_status;
aiSetpoint[13]:= wMB_Burkert13Setpoint;	machine.vBurkPos[13].PQI_Input:= PQI_burkert_13_14;	machine.vBurkPos[13].port:= 1;	machine.vBurkPos[13].actPosition1:= IwNozzle13Burkert_pos1;	machine.vBurkPos[13].actPosition2:= IwNozzle13Burkert_pos2;	machine.vBurkPos[13].statusWord:= IwNozzle13Burkert_status;
aiSetpoint[14]:= wMB_Burkert14Setpoint;	machine.vBurkPos[14].PQI_Input:= PQI_burkert_13_14;	machine.vBurkPos[14].port:= 2;	machine.vBurkPos[14].actPosition1:= IwNozzle14Burkert_pos1;	machine.vBurkPos[14].actPosition2:= IwNozzle14Burkert_pos2;	machine.vBurkPos[14].statusWord:= IwNozzle14Burkert_status;
aiSetpoint[15]:= wMB_Burkert15Setpoint;	machine.vBurkPos[15].PQI_Input:= PQI_burkert_15_16;	machine.vBurkPos[15].port:= 3;	machine.vBurkPos[15].actPosition1:= IwNozzle15Burkert_pos1;	machine.vBurkPos[15].actPosition2:= IwNozzle15Burkert_pos2;	machine.vBurkPos[15].statusWord:= IwNozzle15Burkert_status;
aiSetpoint[16]:= wMB_Burkert16Setpoint;	machine.vBurkPos[16].PQI_Input:= PQI_burkert_15_16;	machine.vBurkPos[16].port:= 4;	machine.vBurkPos[16].actPosition1:= IwNozzle16Burkert_pos1;	machine.vBurkPos[16].actPosition2:= IwNozzle16Burkert_pos2;	machine.vBurkPos[16].statusWord:= IwNozzle16Burkert_status;
aiSetpoint[17]:= wMB_Burkert17Setpoint;	machine.vBurkPos[17].PQI_Input:= PQI_burkert_18_17;	machine.vBurkPos[17].port:= 4;	machine.vBurkPos[17].actPosition1:= IwNozzle17Burkert_pos1;	machine.vBurkPos[17].actPosition2:= IwNozzle17Burkert_pos2;	machine.vBurkPos[17].statusWord:= IwNozzle17Burkert_status;
aiSetpoint[18]:= wMB_Burkert18Setpoint;	machine.vBurkPos[18].PQI_Input:= PQI_burkert_18_17;	machine.vBurkPos[18].port:= 3;	machine.vBurkPos[18].actPosition1:= IwNozzle18Burkert_pos1;	machine.vBurkPos[18].actPosition2:= IwNozzle18Burkert_pos2;	machine.vBurkPos[18].statusWord:= IwNozzle18Burkert_status;
aiSetpoint[19]:= wMB_Burkert19Setpoint;	machine.vBurkPos[19].PQI_Input:= PQI_burkert_20_19;	machine.vBurkPos[19].port:= 2;	machine.vBurkPos[19].actPosition1:= IwNozzle19Burkert_pos1;	machine.vBurkPos[19].actPosition2:= IwNozzle19Burkert_pos2;	machine.vBurkPos[19].statusWord:= IwNozzle19Burkert_status;
aiSetpoint[20]:= wMB_Burkert20Setpoint;	machine.vBurkPos[20].PQI_Input:= PQI_burkert_20_19;	machine.vBurkPos[20].port:= 1;	machine.vBurkPos[20].actPosition1:= IwNozzle20Burkert_pos1;	machine.vBurkPos[20].actPosition2:= IwNozzle20Burkert_pos2;	machine.vBurkPos[20].statusWord:= IwNozzle20Burkert_status;
aiSetpoint[21]:= wMB_Burkert21Setpoint;	machine.vBurkPos[21].PQI_Input:= PQI_burkert_21_22;	machine.vBurkPos[21].port:= 1;	machine.vBurkPos[21].actPosition1:= IwNozzle21Burkert_pos1;	machine.vBurkPos[21].actPosition2:= IwNozzle21Burkert_pos2;	machine.vBurkPos[21].statusWord:= IwNozzle21Burkert_status;
aiSetpoint[22]:= wMB_Burkert22Setpoint;	machine.vBurkPos[22].PQI_Input:= PQI_burkert_21_22;	machine.vBurkPos[22].port:= 2;	machine.vBurkPos[22].actPosition1:= IwNozzle22Burkert_pos1;	machine.vBurkPos[22].actPosition2:= IwNozzle22Burkert_pos2;	machine.vBurkPos[22].statusWord:= IwNozzle22Burkert_status;
aiSetpoint[23]:= wMB_Burkert23Setpoint;	machine.vBurkPos[23].PQI_Input:= PQI_burkert_23_24;	machine.vBurkPos[23].port:= 3;	machine.vBurkPos[23].actPosition1:= IwNozzle23Burkert_pos1;	machine.vBurkPos[23].actPosition2:= IwNozzle23Burkert_pos2;	machine.vBurkPos[23].statusWord:= IwNozzle23Burkert_status;
aiSetpoint[24]:= wMB_Burkert24Setpoint;	machine.vBurkPos[24].PQI_Input:= PQI_burkert_23_24;	machine.vBurkPos[24].port:= 4;	machine.vBurkPos[24].actPosition1:= IwNozzle24Burkert_pos1;	machine.vBurkPos[24].actPosition2:= IwNozzle24Burkert_pos2;	machine.vBurkPos[24].statusWord:= IwNozzle24Burkert_status;
aiSetpoint[25]:= wMB_Burkert25Setpoint;	machine.vBurkPos[25].PQI_Input:= PQI_burkert_26_25;	machine.vBurkPos[25].port:= 4;	machine.vBurkPos[25].actPosition1:= IwNozzle25Burkert_pos1;	machine.vBurkPos[25].actPosition2:= IwNozzle25Burkert_pos2;	machine.vBurkPos[25].statusWord:= IwNozzle25Burkert_status;
aiSetpoint[26]:= wMB_Burkert26Setpoint;	machine.vBurkPos[26].PQI_Input:= PQI_burkert_26_25;	machine.vBurkPos[26].port:= 3;	machine.vBurkPos[26].actPosition1:= IwNozzle26Burkert_pos1;	machine.vBurkPos[26].actPosition2:= IwNozzle26Burkert_pos2;	machine.vBurkPos[26].statusWord:= IwNozzle26Burkert_status;
aiSetpoint[27]:= wMB_Burkert27Setpoint;	machine.vBurkPos[27].PQI_Input:= PQI_burkert_28_27;	machine.vBurkPos[27].port:= 2;	machine.vBurkPos[27].actPosition1:= IwNozzle27Burkert_pos1;	machine.vBurkPos[27].actPosition2:= IwNozzle27Burkert_pos2;	machine.vBurkPos[27].statusWord:= IwNozzle27Burkert_status;
aiSetpoint[28]:= wMB_Burkert28Setpoint;	machine.vBurkPos[28].PQI_Input:= PQI_burkert_28_27;	machine.vBurkPos[28].port:= 1;	machine.vBurkPos[28].actPosition1:= IwNozzle28Burkert_pos1;	machine.vBurkPos[28].actPosition2:= IwNozzle28Burkert_pos2;	machine.vBurkPos[28].statusWord:= IwNozzle28Burkert_status;
aiSetpoint[29]:= wMB_Burkert29Setpoint;	machine.vBurkPos[29].PQI_Input:= PQI_burkert_29_30;	machine.vBurkPos[29].port:= 1;	machine.vBurkPos[29].actPosition1:= IwNozzle29Burkert_pos1;	machine.vBurkPos[29].actPosition2:= IwNozzle29Burkert_pos2;	machine.vBurkPos[29].statusWord:= IwNozzle29Burkert_status;
aiSetpoint[30]:= wMB_Burkert30Setpoint;	machine.vBurkPos[30].PQI_Input:= PQI_burkert_29_30;	machine.vBurkPos[30].port:= 2;	machine.vBurkPos[30].actPosition1:= IwNozzle30Burkert_pos1;	machine.vBurkPos[30].actPosition2:= IwNozzle30Burkert_pos2;	machine.vBurkPos[30].statusWord:= IwNozzle30Burkert_status;
aiSetpoint[31]:= wMB_Burkert31Setpoint;	machine.vBurkPos[31].PQI_Input:= PQI_burkert_31_32;	machine.vBurkPos[31].port:= 3;	machine.vBurkPos[31].actPosition1:= IwNozzle31Burkert_pos1;	machine.vBurkPos[31].actPosition2:= IwNozzle31Burkert_pos2;	machine.vBurkPos[31].statusWord:= IwNozzle31Burkert_status;
aiSetpoint[32]:= wMB_Burkert32Setpoint;	machine.vBurkPos[32].PQI_Input:= PQI_burkert_31_32;	machine.vBurkPos[32].port:= 4;	machine.vBurkPos[32].actPosition1:= IwNozzle32Burkert_pos1;	machine.vBurkPos[32].actPosition2:= IwNozzle32Burkert_pos2;	machine.vBurkPos[32].statusWord:= IwNozzle32Burkert_status;

// digital twin (twin_xSimInputs): no Festo CPX / IO-Link in the simulator, each positioner reports the position it
// was commanded in the previous cycle, status "normal, position controlling", IO-Link device available
IF twin_xSimInputs THEN
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		machine.vBurkPos[inx].actPosition1:= machine.vBurkPos[inx].outputPosition1;
		machine.vBurkPos[inx].actPosition2:= machine.vBurkPos[inx].outputPosition2;
		machine.vBurkPos[inx].statusWord:= 16#0400;	// NAMUR 0 = normal, state code 1 = position controlling (bits 10..15)
		machine.vBurkPos[inx].PQI_Input:= 16#2020;
	END_FOR
END_IF
