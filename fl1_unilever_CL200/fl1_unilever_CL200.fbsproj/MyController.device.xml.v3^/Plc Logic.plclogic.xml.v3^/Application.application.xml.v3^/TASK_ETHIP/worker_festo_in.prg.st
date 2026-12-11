__METADATA__
{
  "v3Meta": {
    "objectGuid": "ff83ad7c-93f6-4672-9d96-1dc811f04039",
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
PROGRAM worker_festo_in
VAR
	xIn_CentrCloseOK_380A3_B21		: BOOL;
	xIn_CentrCloseOK_380A3_B22		: BOOL;
	xIn_CentrCloseOK_380A3_B31		: BOOL;
	xIn_CentrCloseOK_380A3_B32		: BOOL;
	xIn_CentrCloseOK_380A3_B41		: BOOL;
	xIn_CentrCloseOK_380A3_B42		: BOOL;
	xIn_CentrCloseOK_380A3_B51		: BOOL;
	xIn_CentrCloseOK_380A3_B52		: BOOL;
	
	
	xIn_CentrCloseOK_380A3_C1		: BOOL;
	xIn_CentrCloseOK_380A3_C2		: BOOL;
	xIn_CentrCloseOK_380A3_C3		: BOOL;
	xIn_CentrCloseOK_380A3_C4		: BOOL;
	
	
	xIn_CentrCl1		: BOOL;
	xIn_CentrCl2		: BOOL;
	xIn_CentrCl3		: BOOL;
	xIn_CentrCl4		: BOOL;
	xIn_CentrCl5		: BOOL;
	
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
xOn_CentroOpenSensor1:=FL_Center1.0 OR (NOT machine.config.festoEn);
xOn_CentroOpenSensor2:=FL_Center1.1 OR (NOT machine.config.festoEn);
xOn_CentroOpenSensor3:=FL_Center1.2 OR (NOT machine.config.festoEn);

xIn_CentrCl1:= FL_Center1.3;
xIn_CentrCl2:= FL_Center1.4;
xIn_CentrCl3:= FL_Center1.5;
xIn_CentrCl4:= FL_Center1.6;
xIn_CentrCl5:= FL_Center1.7;

xIn_CentrOpenSensor		:= xOn_CentroOpenSensor1 AND xOn_CentroOpenSensor2 AND xOn_CentroOpenSensor3;	
//xIn_CentrCloseSensor	:= (NOT xIn_CentrOpenSensor); ///xIn_CentrCloseSensor1 AND xIn_CentrCloseSensor2 AND xIn_CentrCloseSensor3;
xIn_CentrCloseSensor	:=  xIn_CentrCloseOK_380A3_C1 AND xIn_CentrCloseOK_380A3_C2 AND xIn_CentrCloseOK_380A3_C3 AND xIn_CentrCloseOK_380A3_C4;


//xIn_CentrCloseOK_380A3_B21:= FL_Center1.8 OR (NOT machine.config.festoEn);//2
xIn_CentrCloseOK_380A3_C2:= FL_Center1.9 OR (NOT machine.config.festoEn);//2		380A3 - X1	  CENTTROWNIK 2 
xIn_CentrCloseOK_380A3_C1:= FL_Center1.10 OR (NOT machine.config.festoEn);//2		380A3 - X2    CENTTROWNIK 1 
xIn_CentrCloseOK_380A3_C3:= FL_Center1.11 OR (NOT machine.config.festoEn);//2		380A3 - X3    CENTTROWNIK 3
xIn_CentrCloseOK_380A3_C4:= FL_Center1.12 OR (NOT machine.config.festoEn);//2      380A3 - X4		CENTTROWNIK 4
//xIn_CentrCloseOK_380A3_B42:= FL_Center1.13 OR (NOT machine.config.festoEn);//2
//xIn_CentrCloseOK_380A3_B51:= FL_Center1.14 OR (NOT machine.config.festoEn);//2
//xIn_CentrCloseOK_380A3_B52:= FL_Center1.15 OR (NOT machine.config.festoEn);//2

(* ################################################################################################################################ *)

xIn_TrayOpen1:= FL_Center1.3 OR (NOT machine.config.festoEn);
xIn_TrayOpen2:= FL_Center1.4 OR (NOT machine.config.festoEn);
xIn_TrayOpen3:= FL_Center1.5 OR (NOT machine.config.festoEn);
xIn_TrayOpen4:= FL_Center1.6 OR (NOT machine.config.festoEn);
xIn_TrayOpen5:= FL_Center1.7 OR (NOT machine.config.festoEn);
xIn_TrayOpen6:= FL_Center1.8 OR (NOT machine.config.festoEn);
IF machine.param.fl1_production THEN
	xIn_TrayInSens:= (xIn_TrayOpen1 AND xIn_TrayOpen2 AND xIn_TrayOpen3 AND xIn_TrayOpen4 AND xIn_TrayOpen5 AND xIn_TrayOpen6) OR (NOT machine.config.trayCheckEn);
ELSE
	xIn_TrayInSens:= TRUE;	
END_IF





(* ############################################################################################################## *)
xIn_NozzlePresent[1]:= FL_BeamIn1.8 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[2]:= FL_BeamIn1.10 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[3]:= FL_BeamIn2.0 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[4]:= FL_BeamIn2.2 OR (NOT machine.config.festoEn);

xIn_NozzlePresent[5]:= FL_BeamIn2.8 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[6]:= FL_BeamIn2.10 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[7]:= FL_BeamIn3.3 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[8]:= FL_BeamIn3.1 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
xIn_NozzlePresent[9]:= FL_BeamIn3.8 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[10]:= FL_BeamIn3.10 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[11]:= FL_BeamIn4.3 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[12]:= FL_BeamIn4.1 OR (NOT machine.config.festoEn);

xIn_NozzlePresent[13]:= FL_BeamIn4.11 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[14]:= FL_BeamIn4.9 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[15]:= FL_BeamIn5.3 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[16]:= FL_BeamIn5.1 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
xIn_NozzlePresent[17]:= FL_BeamIn1.9 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[18]:= FL_BeamIn1.11 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[19]:= FL_BeamIn2.1 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[20]:= FL_BeamIn2.3 OR (NOT machine.config.festoEn);

xIn_NozzlePresent[21]:= FL_BeamIn2.9 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[22]:= FL_BeamIn2.11 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[23]:= FL_BeamIn3.2 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[24]:= FL_BeamIn3.0 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
xIn_NozzlePresent[25]:= FL_BeamIn3.9 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[26]:= FL_BeamIn3.11 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[27]:= FL_BeamIn4.2 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[28]:= FL_BeamIn4.0 OR (NOT machine.config.festoEn);

xIn_NozzlePresent[29]:= FL_BeamIn4.10 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[30]:= FL_BeamIn4.8 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[31]:= FL_BeamIn5.2 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[32]:= FL_BeamIn5.0 OR (NOT machine.config.festoEn);


(* ############################################################################################################## *)
xIn_NozzleBarier:= 	(xIn_NozzlePresent[1] AND
					xIn_NozzlePresent[2] AND
					xIn_NozzlePresent[3] AND
					xIn_NozzlePresent[4] AND
					xIn_NozzlePresent[5] AND
					xIn_NozzlePresent[6] AND
					xIn_NozzlePresent[7] AND
					xIn_NozzlePresent[8] AND
					xIn_NozzlePresent[9] AND
					xIn_NozzlePresent[10] AND
					xIn_NozzlePresent[11] AND
					xIn_NozzlePresent[12] AND
					xIn_NozzlePresent[13] AND
					xIn_NozzlePresent[14] AND
					xIn_NozzlePresent[15] AND
					xIn_NozzlePresent[16] AND
					xIn_NozzlePresent[17] AND
					xIn_NozzlePresent[18] AND
					xIn_NozzlePresent[19] AND
					xIn_NozzlePresent[20] AND
					xIn_NozzlePresent[21] AND
					xIn_NozzlePresent[22] AND
					xIn_NozzlePresent[23] AND
					xIn_NozzlePresent[24] AND
					xIn_NozzlePresent[25] AND
					xIn_NozzlePresent[26] AND
					xIn_NozzlePresent[27] AND
					xIn_NozzlePresent[28] AND
					xIn_NozzlePresent[29] AND
					xIn_NozzlePresent[30] AND
					xIn_NozzlePresent[31] AND
					xIn_NozzlePresent[32]) OR (NOT machine.config.nozzleBarierEn);
					
					

xIn_NozzleBarierAll:= (xIn_NozzleBarier1 AND xIn_NozzleBarier2 AND xIn_NozzleBarier3 AND xIn_NozzleBarier4) OR (NOT machine.config.nozzleBarierEn);

					
(* ############################################################################################################## *)					
xIn_A_MainInletValveClose					:= FL_Center2.4 OR (NOT machine.config.festoEn);			
xIn_D_InletDrainValveClose					:= FL_Center2.6 OR (NOT machine.config.festoEn);		 
xIn_F_TankDrainValveClose					:= TRUE;
xIn_T_CIP_ValveClose						:= FL_BeamIn1.2 OR (NOT machine.config.festoEn);
xIn_Y_Rinse_ValveClose						:= FL_BeamIn1.4 OR (NOT machine.config.festoEn);
xIn_Z_Rinse_ValveClose						:= FL_BeamIn1.6 OR (NOT machine.config.festoEn);
xIn_N_ManifoldValveClose					:= FL_BeamIn1.0 OR (NOT machine.config.festoEn);
xIn_O_Manifold_1_8_DrainValveClose			:= FL_Center2.8 OR (NOT machine.config.festoEn);
xIn_P_Manifold_9_16_DrainValveClose			:= FL_Center2.10 OR (NOT machine.config.festoEn);
xIn_R_Manifold_17_24_DrainValveClose		:= FL_Center2.12 OR (NOT machine.config.festoEn);
xIn_S_Manifold_25_32_DrainValveClose		:= FL_Center2.14 OR (NOT machine.config.festoEn);
xIn_J1_CollectorDrainValveClose				:= FL_Center2.0 OR (NOT machine.config.festoEn);		
xIn_J2_CollectorDrainValveClose				:= FL_Center2.2 OR (NOT machine.config.festoEn);
xIn_J_CleaningManifoldValveClose			:= TRUE;


xIn_A_MainInletValveOpen					:= FL_Center2.5 OR (NOT machine.config.festoEn);			
xIn_D_InletDrainValveOpen					:= FL_Center2.7 OR (NOT machine.config.festoEn);				 
xIn_F_TankDrainValveOpen					:= TRUE;
xIn_T_CIP_ValveOpen							:= FL_BeamIn1.3 OR (NOT machine.config.festoEn);
xIn_Y_Rinse_ValveOpen						:= FL_BeamIn1.5 OR (NOT machine.config.festoEn);
xIn_Z_Rinse_ValveOpen						:= FL_BeamIn1.7 OR (NOT machine.config.festoEn);
xIn_N_ManifoldValveOpen						:= FL_BeamIn1.1 OR (NOT machine.config.festoEn);
xIn_O_Manifold_1_8_DrainValveOpen			:= FL_Center2.9 OR (NOT machine.config.festoEn);
xIn_P_Manifold_9_16_DrainValveOpen			:= FL_Center2.11 OR (NOT machine.config.festoEn);
xIn_R_Manifold_17_24_DrainValveOpen			:= FL_Center2.13 OR (NOT machine.config.festoEn);
xIn_S_Manifold_25_32_DrainValveOpen			:= FL_Center2.15 OR (NOT machine.config.festoEn);
xIn_J1_CollectorDrainValveOpen				:= FL_Center2.1 OR (NOT machine.config.festoEn);	
xIn_J2_CollectorDrainValveOpen				:= FL_Center2.3 OR (NOT machine.config.festoEn);
xIn_J_CleaningManifoldValveOpen				:= TRUE;
					
(* ############################################################################################################## *)
