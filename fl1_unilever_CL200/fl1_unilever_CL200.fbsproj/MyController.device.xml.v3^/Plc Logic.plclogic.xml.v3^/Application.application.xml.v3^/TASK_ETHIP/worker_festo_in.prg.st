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
(*
	Purpose     : Maps Festo CPX inputs to centring, drip tray, nozzle presence/barrier and tank/manifold valve open/close sensors (bypass if Festo disabled).
	Called from : worker_festo_io
*)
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
IF NOT twin_xSimInputs THEN	// digital twin: inputs from worker_twinFestoIn instead of the Festo CPX
(* ################################################################################################################################ *)
machine.io.in.CentrOpenSensor1:=FL_Center1.0 OR (NOT machine.config.festoEn);
machine.io.in.CentrOpenSensor2:=FL_Center1.1 OR (NOT machine.config.festoEn);
machine.io.in.CentrOpenSensor3:=FL_Center1.2 OR (NOT machine.config.festoEn);

xIn_CentrCl1:= FL_Center1.3;
xIn_CentrCl2:= FL_Center1.4;
xIn_CentrCl3:= FL_Center1.5;
xIn_CentrCl4:= FL_Center1.6;
xIn_CentrCl5:= FL_Center1.7;

machine.io.in.CentrOpenSensor		:= machine.io.in.CentrOpenSensor1 AND machine.io.in.CentrOpenSensor2 AND machine.io.in.CentrOpenSensor3;	
machine.io.in.CentrCloseSensor	:=  xIn_CentrCloseOK_380A3_C1 AND xIn_CentrCloseOK_380A3_C2 AND xIn_CentrCloseOK_380A3_C3 AND xIn_CentrCloseOK_380A3_C4;


xIn_CentrCloseOK_380A3_C2:= FL_Center1.9 OR (NOT machine.config.festoEn);//2		380A3 - X1	  CENTTROWNIK 2 
xIn_CentrCloseOK_380A3_C1:= FL_Center1.10 OR (NOT machine.config.festoEn);//2		380A3 - X2    CENTTROWNIK 1 
xIn_CentrCloseOK_380A3_C3:= FL_Center1.11 OR (NOT machine.config.festoEn);//2		380A3 - X3    CENTTROWNIK 3
xIn_CentrCloseOK_380A3_C4:= FL_Center1.12 OR (NOT machine.config.festoEn);//2      380A3 - X4		CENTTROWNIK 4

(* ################################################################################################################################ *)

machine.io.in.TrayOpen1:= FL_Center1.3 OR (NOT machine.config.festoEn);
machine.io.in.TrayOpen2:= FL_Center1.4 OR (NOT machine.config.festoEn);
machine.io.in.TrayOpen3:= FL_Center1.5 OR (NOT machine.config.festoEn);
machine.io.in.TrayOpen4:= FL_Center1.6 OR (NOT machine.config.festoEn);
machine.io.in.TrayOpen5:= FL_Center1.7 OR (NOT machine.config.festoEn);
machine.io.in.TrayOpen6:= FL_Center1.8 OR (NOT machine.config.festoEn);
IF machine.param.fl1_production THEN
	machine.io.in.TrayInSens:= (machine.io.in.TrayOpen1 AND machine.io.in.TrayOpen2 AND machine.io.in.TrayOpen3 AND machine.io.in.TrayOpen4 AND machine.io.in.TrayOpen5 AND machine.io.in.TrayOpen6) OR (NOT machine.config.trayCheckEn);
ELSE
	machine.io.in.TrayInSens:= TRUE;	
END_IF





(* ############################################################################################################## *)
machine.io.in.NozzlePresent[1]:= FL_BeamIn1.8 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[2]:= FL_BeamIn1.10 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[3]:= FL_BeamIn2.0 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[4]:= FL_BeamIn2.2 OR (NOT machine.config.festoEn);

machine.io.in.NozzlePresent[5]:= FL_BeamIn2.8 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[6]:= FL_BeamIn2.10 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[7]:= FL_BeamIn3.3 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[8]:= FL_BeamIn3.1 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
machine.io.in.NozzlePresent[9]:= FL_BeamIn3.8 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[10]:= FL_BeamIn3.10 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[11]:= FL_BeamIn4.3 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[12]:= FL_BeamIn4.1 OR (NOT machine.config.festoEn);

machine.io.in.NozzlePresent[13]:= FL_BeamIn4.11 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[14]:= FL_BeamIn4.9 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[15]:= FL_BeamIn5.3 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[16]:= FL_BeamIn5.1 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
machine.io.in.NozzlePresent[17]:= FL_BeamIn1.9 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[18]:= FL_BeamIn1.11 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[19]:= FL_BeamIn2.1 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[20]:= FL_BeamIn2.3 OR (NOT machine.config.festoEn);

machine.io.in.NozzlePresent[21]:= FL_BeamIn2.9 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[22]:= FL_BeamIn2.11 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[23]:= FL_BeamIn3.2 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[24]:= FL_BeamIn3.0 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
machine.io.in.NozzlePresent[25]:= FL_BeamIn3.9 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[26]:= FL_BeamIn3.11 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[27]:= FL_BeamIn4.2 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[28]:= FL_BeamIn4.0 OR (NOT machine.config.festoEn);

machine.io.in.NozzlePresent[29]:= FL_BeamIn4.10 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[30]:= FL_BeamIn4.8 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[31]:= FL_BeamIn5.2 OR (NOT machine.config.festoEn);
machine.io.in.NozzlePresent[32]:= FL_BeamIn5.0 OR (NOT machine.config.festoEn);


(* ############################################################################################################## *)
machine.io.in.NozzleBarrier:= 	(machine.io.in.NozzlePresent[1] AND
					machine.io.in.NozzlePresent[2] AND
					machine.io.in.NozzlePresent[3] AND
					machine.io.in.NozzlePresent[4] AND
					machine.io.in.NozzlePresent[5] AND
					machine.io.in.NozzlePresent[6] AND
					machine.io.in.NozzlePresent[7] AND
					machine.io.in.NozzlePresent[8] AND
					machine.io.in.NozzlePresent[9] AND
					machine.io.in.NozzlePresent[10] AND
					machine.io.in.NozzlePresent[11] AND
					machine.io.in.NozzlePresent[12] AND
					machine.io.in.NozzlePresent[13] AND
					machine.io.in.NozzlePresent[14] AND
					machine.io.in.NozzlePresent[15] AND
					machine.io.in.NozzlePresent[16] AND
					machine.io.in.NozzlePresent[17] AND
					machine.io.in.NozzlePresent[18] AND
					machine.io.in.NozzlePresent[19] AND
					machine.io.in.NozzlePresent[20] AND
					machine.io.in.NozzlePresent[21] AND
					machine.io.in.NozzlePresent[22] AND
					machine.io.in.NozzlePresent[23] AND
					machine.io.in.NozzlePresent[24] AND
					machine.io.in.NozzlePresent[25] AND
					machine.io.in.NozzlePresent[26] AND
					machine.io.in.NozzlePresent[27] AND
					machine.io.in.NozzlePresent[28] AND
					machine.io.in.NozzlePresent[29] AND
					machine.io.in.NozzlePresent[30] AND
					machine.io.in.NozzlePresent[31] AND
					machine.io.in.NozzlePresent[32]) OR (NOT machine.config.nozzleBarrierEn);
					
					

machine.io.in.NozzleBarrierAll:= (machine.io.in.NozzleBarrier1 AND machine.io.in.NozzleBarrier2 AND machine.io.in.NozzleBarrier3 AND machine.io.in.NozzleBarrier4) OR (NOT machine.config.nozzleBarrierEn);

					
(* ############################################################################################################## *)					
machine.io.in.A_MainInletValveClose					:= FL_Center2.4 OR (NOT machine.config.festoEn);			
machine.io.in.D_InletDrainValveClose					:= FL_Center2.6 OR (NOT machine.config.festoEn);		 
machine.io.in.F_TankDrainValveClose					:= TRUE;
machine.io.in.T_CIP_ValveClose						:= FL_BeamIn1.2 OR (NOT machine.config.festoEn);
machine.io.in.Y_Rinse_ValveClose						:= FL_BeamIn1.4 OR (NOT machine.config.festoEn);
machine.io.in.Z_Rinse_ValveClose						:= FL_BeamIn1.6 OR (NOT machine.config.festoEn);
machine.io.in.N_ManifoldValveClose					:= FL_BeamIn1.0 OR (NOT machine.config.festoEn);
machine.io.in.O_Manifold_1_8_DrainValveClose			:= FL_Center2.8 OR (NOT machine.config.festoEn);
machine.io.in.P_Manifold_9_16_DrainValveClose			:= FL_Center2.10 OR (NOT machine.config.festoEn);
machine.io.in.R_Manifold_17_24_DrainValveClose		:= FL_Center2.12 OR (NOT machine.config.festoEn);
machine.io.in.S_Manifold_25_32_DrainValveClose		:= FL_Center2.14 OR (NOT machine.config.festoEn);
machine.io.in.J1_CollectorDrainValveClose				:= FL_Center2.0 OR (NOT machine.config.festoEn);		
machine.io.in.J2_CollectorDrainValveClose				:= FL_Center2.2 OR (NOT machine.config.festoEn);
machine.io.in.J_CleaningManifoldValveClose			:= TRUE;


machine.io.in.A_MainInletValveOpen					:= FL_Center2.5 OR (NOT machine.config.festoEn);			
machine.io.in.D_InletDrainValveOpen					:= FL_Center2.7 OR (NOT machine.config.festoEn);				 
machine.io.in.F_TankDrainValveOpen					:= TRUE;
machine.io.in.T_CIP_ValveOpen							:= FL_BeamIn1.3 OR (NOT machine.config.festoEn);
machine.io.in.Y_Rinse_ValveOpen						:= FL_BeamIn1.5 OR (NOT machine.config.festoEn);
machine.io.in.Z_Rinse_ValveOpen						:= FL_BeamIn1.7 OR (NOT machine.config.festoEn);
machine.io.in.N_ManifoldValveOpen						:= FL_BeamIn1.1 OR (NOT machine.config.festoEn);
machine.io.in.O_Manifold_1_8_DrainValveOpen			:= FL_Center2.9 OR (NOT machine.config.festoEn);
machine.io.in.P_Manifold_9_16_DrainValveOpen			:= FL_Center2.11 OR (NOT machine.config.festoEn);
machine.io.in.R_Manifold_17_24_DrainValveOpen			:= FL_Center2.13 OR (NOT machine.config.festoEn);
machine.io.in.S_Manifold_25_32_DrainValveOpen			:= FL_Center2.15 OR (NOT machine.config.festoEn);
machine.io.in.J1_CollectorDrainValveOpen				:= FL_Center2.1 OR (NOT machine.config.festoEn);	
machine.io.in.J2_CollectorDrainValveOpen				:= FL_Center2.3 OR (NOT machine.config.festoEn);
machine.io.in.J_CleaningManifoldValveOpen				:= TRUE;
					
(* ############################################################################################################## *)
ELSE
	worker_twinFestoIn ();
END_IF
