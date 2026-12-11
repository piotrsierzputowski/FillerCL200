__METADATA__
{
  "v3Meta": {
    "objectGuid": "ad1dc2cf-a1e7-4094-8542-3769494d5209",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* TM3DI16G_1 *)
xIn_KeyResetES12				:= iwModule_5_IW0.0;			//805
xIn_KeyUnlockCoverES12			:= iwModule_5_IW0.1;			//806
xIn_KeyResetES13				:= iwModule_5_IW0.2;			//807
xIn_KeyUnlockCoverES13			:= iwModule_5_IW0.3;			//808
xIn_KeyResetES14				:= iwModule_5_IW0.4;			//809
xIn_KeyUnlockCoverES14			:= iwModule_5_IW0.5;			//810
//xIn_MainValveConfirm1			:= iwModule_5_IW0.6;			//811
//xIn_MainValveConfirm2			:= iwModule_5_IW0.7;			//812
//xIn_Tank2ValveConfirm1			:= iwModule_5_IW0.8;			//813
//xIn_Tank2ValveConfirm2			:= iwModule_5_IW0.9;			//814
//xIn_Tank1ValveConfirm1			:= iwModule_5_IW0.10;			//815
//xIn_Tank1ValveConfirm2			:= iwModule_5_IW0.11;			//816
//xIn_MainAirPressure				:= iwModule_5_IW0.12;			//817
//xIn_Tank2AirPressure			:= iwModule_5_IW0.13;			//818
//xIn_Tank1AirPressure			:= iwModule_5_IW0.14;			//819

(* ################################################################################################################################ *)
(* TM3DQ16TK_1 *)
qwModule_6_QW0.0				:= xOut_ES12_ResetLamp;			//705
qwModule_6_QW0.1				:= xOut_ES12_UnlockLamp;		//706
qwModule_6_QW0.2				:= xOut_ES13_ResetLamp;			//707
qwModule_6_QW0.3				:= xOut_ES13_UnlockLamp;		//708
qwModule_6_QW0.4				:= xOut_ES14_ResetLamp;			//709
qwModule_6_QW0.5				:= xOut_ES14_UnlockLamp;		//710
//qwModule_6_QW0.6				:= 								//711
//qwModule_6_QW0.7				:= 								//712
qwModule_6_QW0.8				:= xOut_FL1_LampGreen;			//713
qwModule_6_QW0.9				:= xOut_FL1_LampWhite;			//714	
qwModule_6_QW0.10				:= xOut_FL1_LampRed;			//715
qwModule_6_QW0.11				:= xOut_FL1_LampBlue;			//716
qwModule_6_QW0.12				:= xOut_FL2_LampGreen;			//717
qwModule_6_QW0.13				:= xOut_FL2_LampWhite;			//718
qwModule_6_QW0.14				:= xOut_FL2_LampRed;			//719
qwModule_6_QW0.15				:= xOut_FL2_LampBlue;			//720

(* ################################################################################################################################ *)
//xOn_CentroOpenSensor1:=iwModule_5_IW0.8;
//xOn_CentroOpenSensor2:=iwModule_5_IW0.9;
//xOn_CentroOpenSensor3:=iwModule_5_IW0.10;
//xIn_CentrCloseSensor1:=iwModule_5_IW0.11;
//xIn_CentrCloseSensor2:=iwModule_5_IW0.12;
//xIn_CentrCloseSensor3:=iwModule_5_IW0.13;



(* ################################################################################################################################ *)
(* TM3AI4G_2 *)
iIn_PressureMeasureBuffertank				:= iiModule_9_IW0;		//
iIn_VolumeMeasureBuffertank					:= iiModule_9_IW1;		//
// 											:= iiModule_9_IW2;		//
// 											:= iiModule_9_IW3;		//
(* ################################################################################################################################ *)
(* TM3AQ4G *)
//qiModule_13_QW0				:= iOut_AdjValvePressureControlBuffertankNO;		//*)
qiModule_10_QW0				:= iAdjValvePressureControl;		//
//qiModule_10_QW0				:= 32767;


(* ################################################################################################################################ *)
(* TM3DI16G_1 *)
(*
//								:= iwModule_11_IW0.0;			//1805
//								:= iwModule_11_IW0.1;			//1806
//								:= iwModule_11_IW0.2;			//1807
//								:= iwModule_11_IW0.3;			//1808
xIn_H_SanitationSproeibolClose	:= iwModule_11_IW0.4;			//1809
xIn_H_SanitationSproeibolOpen	:= iwModule_11_IW0.5;			//1810
xIn_I_SprayballValveClose		:= iwModule_11_IW0.6;			//1811
xIn_I_SprayballValveOpen		:= iwModule_11_IW0.7;			//1812
//								:= iwModule_11_IW0.8;			//1813
//								:= iwModule_11_IW0.9;			//1814
//								:= iwModule_11_IW0.10;			//1815
//								:= iwModule_11_IW0.11;			//1816
//								:= iwModule_11_IW0.12;			//1817
//								:= iwModule_11_IW0.13;			//1818
xIn_MainValveAirPressureSensor	:= iwModule_11_IW0.14;			//1819
xIn_DrainValveAirPressureSensor	:= iwModule_11_IW0.15;			//1820
*)


(* ################################################################################################################################ *)
(* TM3DI16 *)
(*
qbTM5SDO12T_21.0		:= xOut_AirpressureFeedingWaterpump;	// 725
qbTM5SDO12T_21.1		:= xOut_AirpressureFeedingBuffertank;	// 726
//qbTM5SDO12T_21.2		:= ;									// 727
qbTM5SDO12T_21.3		:= xOut_SafetyReset;					// 728
qbTM5SDO12T_21.4		:= xOut_SafetyExReset;					// 729
qbTM5SDO12T_21.5		:= xOut_ExtEstop;						// 730
//qbTM5SDO12T_21.6		:= ;									// 731
//qbTM5SDO12T_21.7		:= ;									// 732

//qbTM5SDO12T_22.0		:= ;									// 733
//qbTM5SDO12T_22.1		:= ;									// 734
//qbTM5SDO12T_22.2		:= ;									// 735
qbTM5SDO12T_22.3		:= xOut_NozzleSealingCleanValve;		// 736 

(* ################################################################################################################################ *)
(* TM3DQ16T *)
//qbTM5SDO12T_31.0		:= ;									// 737
//qbTM5SDO12T_31.1		:= ;									// 738
//qbTM5SDO12T_31.2		:= ;									// 739
//qbTM5SDO12T_31.3		:= ;									// 740
//qbTM5SDO12T_31.4		:= ;									// 741
//qbTM5SDO12T_31.5		:= ;									// 742
//qbTM5SDO12T_31.6		:= ;									// 743
//qbTM5SDO12T_31.7		:= ;									// 744

//qbTM5SDO12T_32.0		:= ;									// 745
//qbTM5SDO12T_32.1		:= ;									// 746
//qbTM5SDO12T_32.2		:= ;									// 747
//qbTM5SDO12T_32.3		:= ;									// 748

*)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)



(* ################################################################################################################################ *)
(* TM3DI16G_1 *)
//								:= iwModule_11_IW0.0;			//1809
//								:= iwModule_11_IW0.1;			//1810
//								:= iwModule_11_IW0.2;			//1811
//								:= iwModule_11_IW0.3;			//1812
xIn_H_SprayballValveClose		:= iwModule_11_IW0.4;			//1813
xIn_H_SprayballValveOpen		:= iwModule_11_IW0.5;			//1814
xIn_I_SprayballValveClose		:= iwModule_11_IW0.6;			//1815
xIn_I_SprayballValveOpen		:= iwModule_11_IW0.7;			//1816
(*
//								:= iwModule_11_IW0.8;			//1817
//								:= iwModule_11_IW0.9;			//1818
//								:= iwModule_11_IW0.10;			//1819
//								:= iwModule_11_IW0.11;			//1820
//								:= iwModule_11_IW0.12;			//1821
//								:= iwModule_11_IW0.13;			//1822
xIn_MainValveAirPressureSensor	:= iwModule_11_IW0.14;			//1823
xIn_DrainValveAirPressureSensor	:= iwModule_11_IW0.15;			//1824


(* ################################################################################################################################ *)
(* TM3DQ16TK_1 *)*)

qwModule_12_QW0.0:=xOut_ExternalPump;
qwModule_12_QW0.1:=FALSE;
qwModule_12_QW0.2:=FALSE;
qwModule_12_QW0.3:=FALSE;
qwModule_12_QW0.4:=FALSE;
qwModule_12_QW0.5:=xOut_K_cleaningValve;
qwModule_12_QW0.6:=FALSE;
qwModule_12_QW0.7:=FALSE;
qwModule_12_QW0.8:=FALSE;
qwModule_12_QW0.9:=FALSE;
qwModule_12_QW0.10:=FALSE;
qwModule_12_QW0.11:=FALSE;
qwModule_12_QW0.12:=FALSE;
qwModule_12_QW0.13:=FALSE;
qwModule_12_QW0.14:=FALSE;
qwModule_12_QW0.15:=xOut_AirpressureFeedingBuffertank;

(*
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)

*)

