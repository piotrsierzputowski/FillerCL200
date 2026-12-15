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
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
xIn_NozzlePresent[1]:= FL_BeamIn2.0 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[2]:= FL_BeamIn2.2 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[3]:= FL_BeamIn2.8 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[4]:= FL_BeamIn2.10 OR (NOT machine.config.festoEn);

xIn_NozzlePresent[5]:= FL_BeamIn3.0 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[6]:= FL_BeamIn3.2 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[7]:= FL_BeamIn3.11 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[8]:= FL_BeamIn3.9 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
xIn_NozzlePresent[9]:= FL_BeamIn4.0 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[10]:= FL_BeamIn4.2 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[11]:= FL_BeamIn4.11 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[12]:= FL_BeamIn4.9 OR (NOT machine.config.festoEn);

xIn_NozzlePresent[13]:= FL_BeamIn5.3 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[14]:= FL_BeamIn5.1 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[15]:= FL_BeamIn5.11 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[16]:= FL_BeamIn5.9 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
xIn_NozzlePresent[17]:= FL_BeamIn2.1 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[18]:= FL_BeamIn2.3 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[19]:= FL_BeamIn2.9 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[20]:= FL_BeamIn2.11 OR (NOT machine.config.festoEn);

xIn_NozzlePresent[21]:= FL_BeamIn3.1 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[22]:= FL_BeamIn3.3 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[23]:= FL_BeamIn3.10 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[24]:= FL_BeamIn3.8 OR (NOT machine.config.festoEn);

(* ############################################################################################################## *)
xIn_NozzlePresent[25]:= FL_BeamIn4.1 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[26]:= FL_BeamIn4.3 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[27]:= FL_BeamIn4.10 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[28]:= FL_BeamIn4.8 OR (NOT machine.config.festoEn);

xIn_NozzlePresent[29]:= FL_BeamIn5.2 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[30]:= FL_BeamIn5.0 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[31]:= FL_BeamIn5.10 OR (NOT machine.config.festoEn);
xIn_NozzlePresent[32]:= FL_BeamIn5.8 OR (NOT machine.config.festoEn);


(* ############################################################################################################## *)
xIn_NozzleBarrier:= 	(xIn_NozzlePresent[1] AND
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
					xIn_NozzlePresent[32]) OR (NOT machine.config.nozzleBarrierEn);
					
(* ############################################################################################################## *)					
xIn_A_MainInletValveClose					:= FL_Valves.4 OR (NOT machine.config.festoEn);			
xIn_D_InletDrainValveClose					:= FL_Valves.6 OR (NOT machine.config.festoEn);		 
xIn_F_TankDrainValveClose					:= TRUE;
xIn_T_CIP_ValveClose						:= FL_BeamIn1.2 OR (NOT machine.config.festoEn);
xIn_N_ManifoldValveClose					:= FL_BeamIn1.0 OR (NOT machine.config.festoEn);
xIn_Y_Rinse_ValveClose						:= FL_BeamIn1.4 OR (NOT machine.config.festoEn);
xIn_Z_Rinse_ValveClose						:= FL_BeamIn1.6 OR (NOT machine.config.festoEn);
xIn_X_Rinse_ValveClose						:= FL_BeamIn1.8 OR (NOT machine.config.festoEn);
xIn_O_Manifold_1_8_DrainValveClose			:= FL_Valves.8 OR (NOT machine.config.festoEn);
xIn_P_Manifold_9_16_DrainValveClose			:= FL_Valves.10 OR (NOT machine.config.festoEn);
xIn_R_Manifold_17_24_DrainValveClose		:= FL_Valves.12 OR (NOT machine.config.festoEn);
xIn_S_Manifold_25_32_DrainValveClose		:= FL_Valves.14 OR (NOT machine.config.festoEn);
xIn_J1_CollectorDrainValveClose				:= FL_Valves.0 OR (NOT machine.config.festoEn);		
xIn_J2_CollectorDrainValveClose				:= FL_Valves.2 OR (NOT machine.config.festoEn);
xIn_J_CleaningManifoldValveClose			:= TRUE;


xIn_A_MainInletValveOpen					:= FL_Valves.5 OR (NOT machine.config.festoEn);			
xIn_D_InletDrainValveOpen					:= FL_Valves.7 OR (NOT machine.config.festoEn);				 
xIn_F_TankDrainValveOpen					:= TRUE;
xIn_T_CIP_ValveOpen							:= FL_BeamIn1.3 OR (NOT machine.config.festoEn);
xIn_N_ManifoldValveOpen						:= FL_BeamIn1.1 OR (NOT machine.config.festoEn);
xIn_Y_Rinse_ValveOpen						:= FL_BeamIn1.5 OR (NOT machine.config.festoEn);
xIn_Z_Rinse_ValveOpen						:= FL_BeamIn1.7 OR (NOT machine.config.festoEn);
xIn_X_Rinse_ValveOpen						:= FL_BeamIn1.9 OR (NOT machine.config.festoEn);
xIn_O_Manifold_1_8_DrainValveOpen			:= FL_Valves.9 OR (NOT machine.config.festoEn);
xIn_P_Manifold_9_16_DrainValveOpen			:= FL_Valves.11 OR (NOT machine.config.festoEn);
xIn_R_Manifold_17_24_DrainValveOpen			:= FL_Valves.13 OR (NOT machine.config.festoEn);
xIn_S_Manifold_25_32_DrainValveOpen			:= FL_Valves.15 OR (NOT machine.config.festoEn);
xIn_J1_CollectorDrainValveOpen				:= FL_Valves.1 OR (NOT machine.config.festoEn);	
xIn_J2_CollectorDrainValveOpen				:= FL_Valves.3 OR (NOT machine.config.festoEn);
xIn_J_CleaningManifoldValveOpen				:= TRUE;
