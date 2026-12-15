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
FL_Out1.0:=		machine.io.out.CentringDevice;					
FL_Out1.1:=		(NOT machine.io.out.CentringDevice);
FL_Out1.2:=		machine.io.out.Tray;		
FL_Out1.3:=		(NOT machine.io.out.Tray);							
FL_Out1.4:=		machine.io.out.Tray;						
FL_Out1.5:=		(NOT machine.io.out.Tray);								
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

FL_Out2.8:=	machine.io.out.A_MainInletValve;						 	//
FL_Out2.9:=	machine.io.out.D_InletDrainValve;							 	//
FL_Out2.10:=machine.io.out.F_TankDrainValve;						// 
FL_Out2.11:=machine.io.out.H_SprayballValve;								// 
FL_Out2.12:=machine.io.out.I_SprayballValve;								// 
FL_Out2.13:=machine.io.out.T_CIP_Valve;									// 
FL_Out2.14:=machine.io.out.N_ManifoldValve;								// 
FL_Out2.15:=machine.io.out.O_Manifold_1_8_DrainValve;						// 
FL_Out3.0:=	machine.io.out.P_Manifold_9_16_DrainValve;					// 
FL_Out3.1:=	machine.io.out.R_Manifold_17_24_DrainValve;					// 
FL_Out3.2:=	machine.io.out.S_Manifold_25_32_DrainValve;					// 
FL_Out3.3:=	machine.io.out.J1_CollectorDrainValve;						// 
FL_Out3.4:=	machine.io.out.J2_CollectorDrainValve;						// 
FL_Out3.5:=	machine.io.out.NozzleSealingCleanValve;						// 
FL_Out3.6:=	TRUE;//horizontal brake								//
FL_Out3.7:=	machine.io.out.X_RinsingValve;								// 	
FL_Out3.8:=	machine.io.out.Y_RinsingValve;								// 	
FL_Out3.9:=	machine.io.out.Z_RinsingValve;								// 		

(* ############################################################################################################## *)
(* ############################################################################################################## *)

FL_Out4.0 := machine.io.out.Nozzle[1];
FL_Out4.1 := machine.io.out.Nozzle[17];
FL_Out4.2 := machine.io.out.Nozzle[2];
FL_Out4.3 := machine.io.out.Nozzle[18];
(* ############################################################################################################## *)

FL_Out4.8 := machine.io.out.Nozzle[3];
FL_Out4.9 := machine.io.out.Nozzle[19];
FL_Out4.10 := machine.io.out.Nozzle[4];
FL_Out4.11 := machine.io.out.Nozzle[20];
(* ############################################################################################################## *)

FL_Out5.0 := machine.io.out.Nozzle[5];
FL_Out5.1 := machine.io.out.Nozzle[21];
FL_Out5.2 := machine.io.out.Nozzle[6];
FL_Out5.3 := machine.io.out.Nozzle[23];
(* ############################################################################################################## *)

FL_Out5.8 := machine.io.out.Nozzle[22];
FL_Out5.9 := machine.io.out.Nozzle[8];
FL_Out5.10 := machine.io.out.Nozzle[24];
FL_Out5.11 := machine.io.out.Nozzle[7];
(* ############################################################################################################## *)
//  JK  NOTE: SWAPPED 
FL_Out6.0 := machine.io.out.Nozzle[9];
FL_Out6.1 := machine.io.out.Nozzle[25];
FL_Out6.2 := machine.io.out.Nozzle[10];
FL_Out6.3 := machine.io.out.Nozzle[26];
(* ############################################################################################################## *)

FL_Out6.8 := machine.io.out.Nozzle[28];
FL_Out6.9 := machine.io.out.Nozzle[12];
FL_Out6.10 := machine.io.out.Nozzle[27];
FL_Out6.11 := machine.io.out.Nozzle[11];
(* ############################################################################################################## *)

FL_Out7.0 := machine.io.out.Nozzle[30];
FL_Out7.1 := machine.io.out.Nozzle[14];
FL_Out7.2 := machine.io.out.Nozzle[29];
FL_Out7.3 := machine.io.out.Nozzle[13];
(* ############################################################################################################## *)

FL_Out7.8 := machine.io.out.Nozzle[32];
FL_Out7.9 := machine.io.out.Nozzle[16];
FL_Out7.10 := machine.io.out.Nozzle[31];
FL_Out7.11 := machine.io.out.Nozzle[15];
