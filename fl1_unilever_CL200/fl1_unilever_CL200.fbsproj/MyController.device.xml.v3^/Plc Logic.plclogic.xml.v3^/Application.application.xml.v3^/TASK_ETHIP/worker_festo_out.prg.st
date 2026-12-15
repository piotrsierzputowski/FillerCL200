__METADATA__
{
  "v3Meta": {
    "objectGuid": "e0dd8495-db18-43ad-93af-352056160c9c",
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
PROGRAM worker_festo_out
(*
	Purpose     : Maps centring, tray, tank valve and 32 nozzle outputs to Festo CPX output words.
	Called from : worker_flowmeter
*)
VAR
	wOutTestFesto:  WORD;
	
	xVavleTst01		: BOOL;
	xVavleTst02		: BOOL;
	xVavleTst03		: BOOL;
	xVavleTst04		: BOOL;
	xVavleTst05		: BOOL;
	xVavleTst06		: BOOL;
	xVavleTst07		: BOOL;
	xVavleTst08		: BOOL;
	xVavleTst09		: BOOL;
	xVavleTst10		: BOOL;
	xVavleTst11		: BOOL;
	xVavleTst12		: BOOL;
	xVavleTst13		: BOOL;
	xVavleTst14		: BOOL;
	xVavleTst15		: BOOL;
	xVavleTst16		: BOOL;
	
	xTestALL		: BOOL;
	xTestAllOpen	: BOOL;
	xTestAllClose	: BOOL;
	xTestAuto		: BOOL;
	
	distepAutoTst	: DINT:= 0;
	TON_Delay		: TON;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
FL_Out1.0:=		xOut_CentringDevice;					
FL_Out1.1:=		(NOT xOut_CentringDevice);
FL_Out1.2:=		xOut_Tray;		
FL_Out1.3:=		(NOT xOut_Tray);							
FL_Out1.4:=		xOut_Tray;						
FL_Out1.5:=		(NOT xOut_Tray);								
FL_Out1.6:=		FALSE;		
FL_Out1.7:=		FALSE;		
FL_Out1.8:=		FALSE;		
FL_Out1.9:=		FALSE;		
FL_Out1.10:=	FALSE;	
FL_Out1.11:=	FALSE;	
FL_Out1.12:=	FALSE;	
FL_Out1.13:=	FALSE;	
FL_Out1.14:=	FALSE;	
FL_Out1.15:=	FALSE;	

(* ############################################################################################################## *)

FL_Out2.8:=	xOut_A_MainInletValve;						 	//
FL_Out2.9:=	xOut_D_InletDrainValve;							 	//
FL_Out2.10:=xOut_F_TankDrainValve;						// 
FL_Out2.11:=xOut_H_SprayballValve;								// 
FL_Out2.12:=xOut_I_SprayballValve;								// 
FL_Out2.13:=xOut_T_CIP_Valve;									// 
FL_Out2.14:=xOut_N_ManifoldValve;								// 
FL_Out2.15:=xOut_O_Manifold_1_8_DrainValve;						// 
FL_Out3.0:=	xOut_P_Manifold_9_16_DrainValve;					// 
FL_Out3.1:=	xOut_R_Manifold_17_24_DrainValve;					// 
FL_Out3.2:=	xOut_S_Manifold_25_32_DrainValve;					// 
FL_Out3.3:=	xOut_J1_CollectorDrainValve;						// 
FL_Out3.4:=	xOut_J2_CollectorDrainValve;						// 
FL_Out3.5:=	xOut_NozzleSealingCleanValve;						// 
FL_Out3.6:=	TRUE;//horizontal brake								//
FL_Out3.7:=	xOut_X_RinsingValve;								// 	
FL_Out3.8:=	xOut_Y_RinsingValve;								// 	
FL_Out3.9:=	xOut_Z_RinsingValve;								// 		

(* ############################################################################################################## *)
(* ############################################################################################################## *)

FL_Out4.0 := xOut_Nozzle[1];
FL_Out4.1 := xOut_Nozzle[17];
FL_Out4.2 := xOut_Nozzle[2];
FL_Out4.3 := xOut_Nozzle[18];
(* ############################################################################################################## *)

FL_Out4.8 := xOut_Nozzle[3];
FL_Out4.9 := xOut_Nozzle[19];
FL_Out4.10 := xOut_Nozzle[4];
FL_Out4.11 := xOut_Nozzle[20];
(* ############################################################################################################## *)

FL_Out5.0 := xOut_Nozzle[5];
FL_Out5.1 := xOut_Nozzle[21];
FL_Out5.2 := xOut_Nozzle[6];
FL_Out5.3 := xOut_Nozzle[23];
(* ############################################################################################################## *)

FL_Out5.8 := xOut_Nozzle[22];
FL_Out5.9 := xOut_Nozzle[8];
FL_Out5.10 := xOut_Nozzle[24];
FL_Out5.11 := xOut_Nozzle[7];
(* ############################################################################################################## *)
//  JK  NOTE: SWAPPED 
FL_Out6.0 := xOut_Nozzle[9];
FL_Out6.1 := xOut_Nozzle[25];
FL_Out6.2 := xOut_Nozzle[10];
FL_Out6.3 := xOut_Nozzle[26];
(* ############################################################################################################## *)

FL_Out6.8 := xOut_Nozzle[28];
FL_Out6.9 := xOut_Nozzle[12];
FL_Out6.10 := xOut_Nozzle[27];
FL_Out6.11 := xOut_Nozzle[11];
(* ############################################################################################################## *)

FL_Out7.0 := xOut_Nozzle[30];
FL_Out7.1 := xOut_Nozzle[14];
FL_Out7.2 := xOut_Nozzle[29];
FL_Out7.3 := xOut_Nozzle[13];
(* ############################################################################################################## *)

FL_Out7.8 := xOut_Nozzle[32];
FL_Out7.9 := xOut_Nozzle[16];
FL_Out7.10 := xOut_Nozzle[31];
FL_Out7.11 := xOut_Nozzle[15];
