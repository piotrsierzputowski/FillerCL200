__METADATA__
{
  "v3Meta": {
    "objectGuid": "43cc80ca-63e3-4783-b7cb-9ec5311fc750",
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
//Nozzle statistics
	//Nozzle 1
	wMBDos_N01_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[1].state.rHmiDosingActValue*10);
	wMBDos_N01_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[1].state.rHmiDosingActValue*10),16));
	wMBDos_N01_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[1].state.rDosingCalcValue*10);
	wMBDos_N01_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[1].state.rDosingCalcValue*10),16));
	wMBDos_N01_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[1].state.rDoseOverFill*10);
	wMBDos_N01_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[1].state.rDoseOverFill*10),16));
	
	//Nozzle 2
	wMBDos_N02_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[2].state.rHmiDosingActValue*10);
	wMBDos_N02_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[2].state.rHmiDosingActValue*10),16));
	wMBDos_N02_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[2].state.rDosingCalcValue*10);
	wMBDos_N02_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[2].state.rDosingCalcValue*10),16));
	wMBDos_N02_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[2].state.rDoseOverFill*10);
	wMBDos_N02_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[2].state.rDoseOverFill*10),16));

	//Nozzle 3
	wMBDos_N03_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[3].state.rHmiDosingActValue*10);
	wMBDos_N03_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[3].state.rHmiDosingActValue*10),16));
	wMBDos_N03_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[3].state.rDosingCalcValue*10);
	wMBDos_N03_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[3].state.rDosingCalcValue*10),16));
	wMBDos_N03_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[3].state.rDoseOverFill*10);
	wMBDos_N03_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[3].state.rDoseOverFill*10),16));
	
	//Nozzle 4
	wMBDos_N04_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[4].state.rHmiDosingActValue*10);
	wMBDos_N04_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[4].state.rHmiDosingActValue*10),16));
	wMBDos_N04_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[4].state.rDosingCalcValue*10);
	wMBDos_N04_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[4].state.rDosingCalcValue*10),16));
	wMBDos_N04_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[4].state.rDoseOverFill*10);
	wMBDos_N04_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[4].state.rDoseOverFill*10),16));
	
	//Nozzle 5
	wMBDos_N05_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[5].state.rHmiDosingActValue*10);
	wMBDos_N05_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[5].state.rHmiDosingActValue*10),16));
	wMBDos_N05_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[5].state.rDosingCalcValue*10);
	wMBDos_N05_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[5].state.rDosingCalcValue*10),16));
	wMBDos_N05_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[5].state.rDoseOverFill*10);
	wMBDos_N05_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[5].state.rDoseOverFill*10),16));

	//Nozzle 6
	wMBDos_N06_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[6].state.rHmiDosingActValue*10);
	wMBDos_N06_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[6].state.rHmiDosingActValue*10),16));
	wMBDos_N06_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[6].state.rDosingCalcValue*10);
	wMBDos_N06_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[6].state.rDosingCalcValue*10),16));
	wMBDos_N06_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[6].state.rDoseOverFill*10);
	wMBDos_N06_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[6].state.rDoseOverFill*10),16));

	//Nozzle 7
	wMBDos_N07_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[7].state.rHmiDosingActValue*10);
	wMBDos_N07_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[7].state.rHmiDosingActValue*10),16));
	wMBDos_N07_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[7].state.rDosingCalcValue*10);
	wMBDos_N07_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[7].state.rDosingCalcValue*10),16));
	wMBDos_N07_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[7].state.rDoseOverFill*10);
	wMBDos_N07_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[7].state.rDoseOverFill*10),16));
	
	//Nozzle 8
	wMBDos_N08_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[8].state.rHmiDosingActValue*10);
	wMBDos_N08_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[8].state.rHmiDosingActValue*10),16));
	wMBDos_N08_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[8].state.rDosingCalcValue*10);
	wMBDos_N08_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[8].state.rDosingCalcValue*10),16));
	wMBDos_N08_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[8].state.rDoseOverFill*10);
	wMBDos_N08_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[8].state.rDoseOverFill*10),16));
	
	//Nozzle 9
	wMBDos_N09_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[9].state.rHmiDosingActValue*10);
	wMBDos_N09_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[9].state.rHmiDosingActValue*10),16));
	wMBDos_N09_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[9].state.rDosingCalcValue*10);
	wMBDos_N09_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[9].state.rDosingCalcValue*10),16));
	wMBDos_N09_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[9].state.rDoseOverFill*10);
	wMBDos_N09_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[9].state.rDoseOverFill*10),16));
	
	//Nozzle 10
	wMBDos_N10_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[10].state.rHmiDosingActValue*10);
	wMBDos_N10_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[10].state.rHmiDosingActValue*10),16));
	wMBDos_N10_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[10].state.rDosingCalcValue*10);
	wMBDos_N10_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[10].state.rDosingCalcValue*10),16));
	wMBDos_N10_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[10].state.rDoseOverFill*10);
	wMBDos_N10_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[10].state.rDoseOverFill*10),16));
	
	//Nozzle 11
	wMBDos_N11_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[11].state.rHmiDosingActValue*10);
	wMBDos_N11_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[11].state.rHmiDosingActValue*10),16));
	wMBDos_N11_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[11].state.rDosingCalcValue*10);
	wMBDos_N11_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[11].state.rDosingCalcValue*10),16));
	wMBDos_N11_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[11].state.rDoseOverFill*10);
	wMBDos_N11_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[11].state.rDoseOverFill*10),16));
	
	//Nozzle 12
	wMBDos_N12_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[12].state.rHmiDosingActValue*10);
	wMBDos_N12_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[12].state.rHmiDosingActValue*10),16));
	wMBDos_N12_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[12].state.rDosingCalcValue*10);
	wMBDos_N12_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[12].state.rDosingCalcValue*10),16));
	wMBDos_N12_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[12].state.rDoseOverFill*10);
	wMBDos_N12_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[12].state.rDoseOverFill*10),16));
	
	//Nozzle 13
	wMBDos_N13_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[13].state.rHmiDosingActValue*10);
	wMBDos_N13_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[13].state.rHmiDosingActValue*10),16));
	wMBDos_N13_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[13].state.rDosingCalcValue*10);
	wMBDos_N13_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[13].state.rDosingCalcValue*10),16));
	wMBDos_N13_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[13].state.rDoseOverFill*10);
	wMBDos_N13_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[13].state.rDoseOverFill*10),16));
	
	//Nozzle 14
	wMBDos_N14_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[14].state.rHmiDosingActValue*10);
	wMBDos_N14_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[14].state.rHmiDosingActValue*10),16));
	wMBDos_N14_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[14].state.rDosingCalcValue*10);
	wMBDos_N14_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[14].state.rDosingCalcValue*10),16));
	wMBDos_N14_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[14].state.rDoseOverFill*10);
	wMBDos_N14_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[14].state.rDoseOverFill*10),16));
	
	//Nozzle 15
	wMBDos_N15_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[15].state.rHmiDosingActValue*10);
	wMBDos_N15_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[15].state.rHmiDosingActValue*10),16));
	wMBDos_N15_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[15].state.rDosingCalcValue*10);
	wMBDos_N15_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[15].state.rDosingCalcValue*10),16));
	wMBDos_N15_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[15].state.rDoseOverFill*10);
	wMBDos_N15_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[15].state.rDoseOverFill*10),16));

	//Nozzle 16
	wMBDos_N16_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[16].state.rHmiDosingActValue*10);
	wMBDos_N16_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[16].state.rHmiDosingActValue*10),16));
	wMBDos_N16_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[16].state.rDosingCalcValue*10);
	wMBDos_N16_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[16].state.rDosingCalcValue*10),16));
	wMBDos_N16_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[16].state.rDoseOverFill*10);
	wMBDos_N16_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[16].state.rDoseOverFill*10),16));
	
	//Nozzle 17
	wMBDos_N17_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[17].state.rHmiDosingActValue*10);
	wMBDos_N17_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[17].state.rHmiDosingActValue*10),16));
	wMBDos_N17_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[17].state.rDosingCalcValue*10);
	wMBDos_N17_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[17].state.rDosingCalcValue*10),16));
	wMBDos_N17_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[17].state.rDoseOverFill*10);
	wMBDos_N17_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[17].state.rDoseOverFill*10),16));

	//Nozzle 18
	wMBDos_N18_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[18].state.rHmiDosingActValue*10);
	wMBDos_N18_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[18].state.rHmiDosingActValue*10),16));
	wMBDos_N18_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[18].state.rDosingCalcValue*10);
	wMBDos_N18_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[18].state.rDosingCalcValue*10),16));
	wMBDos_N18_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[18].state.rDoseOverFill*10);
	wMBDos_N18_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[18].state.rDoseOverFill*10),16));


	//Nozzle 19
	wMBDos_N19_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[19].state.rHmiDosingActValue*10);
	wMBDos_N19_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[19].state.rHmiDosingActValue*10),16));
	wMBDos_N19_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[19].state.rDosingCalcValue*10);
	wMBDos_N19_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[19].state.rDosingCalcValue*10),16));
	wMBDos_N19_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[19].state.rDoseOverFill*10);
	wMBDos_N19_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[19].state.rDoseOverFill*10),16));
	
	//Nozzle 20
	wMBDos_N20_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[20].state.rHmiDosingActValue*10);
	wMBDos_N20_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[20].state.rHmiDosingActValue*10),16));
	wMBDos_N20_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[20].state.rDosingCalcValue*10);
	wMBDos_N20_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[20].state.rDosingCalcValue*10),16));
	wMBDos_N20_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[20].state.rDoseOverFill*10);
	wMBDos_N14_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[20].state.rDoseOverFill*10),16));
	
	//Nozzle 21
	wMBDos_N21_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[21].state.rHmiDosingActValue*10);
	wMBDos_N21_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[21].state.rHmiDosingActValue*10),16));
	wMBDos_N21_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[21].state.rDosingCalcValue*10);
	wMBDos_N21_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[21].state.rDosingCalcValue*10),16));
	wMBDos_N21_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[21].state.rDoseOverFill*10);
	wMBDos_N21_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[21].state.rDoseOverFill*10),16));

	//Nozzle 22
	wMBDos_N22_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[22].state.rHmiDosingActValue*10);
	wMBDos_N22_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[22].state.rHmiDosingActValue*10),16));
	wMBDos_N22_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[22].state.rDosingCalcValue*10);
	wMBDos_N22_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[22].state.rDosingCalcValue*10),16));
	wMBDos_N22_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[22].state.rDoseOverFill*10);
	wMBDos_N22_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[22].state.rDoseOverFill*10),16));
	
	//Nozzle 23
	wMBDos_N23_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[23].state.rHmiDosingActValue*10);
	wMBDos_N23_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[23].state.rHmiDosingActValue*10),16));
	wMBDos_N23_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[23].state.rDosingCalcValue*10);
	wMBDos_N23_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[23].state.rDosingCalcValue*10),16));
	wMBDos_N23_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[23].state.rDoseOverFill*10);
	wMBDos_N23_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[23].state.rDoseOverFill*10),16));

	//Nozzle 24
	wMBDos_N24_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[24].state.rHmiDosingActValue*10);
	wMBDos_N24_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[24].state.rHmiDosingActValue*10),16));
	wMBDos_N24_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[24].state.rDosingCalcValue*10);
	wMBDos_N24_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[24].state.rDosingCalcValue*10),16));
	wMBDos_N24_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[24].state.rDoseOverFill*10);
	wMBDos_N24_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[24].state.rDoseOverFill*10),16));


	//Nozzle 25
	wMBDos_N25_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[25].state.rHmiDosingActValue*10);
	wMBDos_N25_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[25].state.rHmiDosingActValue*10),16));
	wMBDos_N25_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[25].state.rDosingCalcValue*10);
	wMBDos_N25_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[25].state.rDosingCalcValue*10),16));
	wMBDos_N25_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[25].state.rDoseOverFill*10);
	wMBDos_N25_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[25].state.rDoseOverFill*10),16));
	
	//Nozzle 26
	wMBDos_N26_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[26].state.rHmiDosingActValue*10);
	wMBDos_N26_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[26].state.rHmiDosingActValue*10),16));
	wMBDos_N26_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[26].state.rDosingCalcValue*10);
	wMBDos_N26_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[26].state.rDosingCalcValue*10),16));
	wMBDos_N26_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[26].state.rDoseOverFill*10);
	wMBDos_N26_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[26].state.rDoseOverFill*10),16));
	
	//Nozzle 27
	wMBDos_N27_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[27].state.rHmiDosingActValue*10);
	wMBDos_N27_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[27].state.rHmiDosingActValue*10),16));
	wMBDos_N27_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[27].state.rDosingCalcValue*10);
	wMBDos_N27_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[27].state.rDosingCalcValue*10),16));
	wMBDos_N27_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[27].state.rDoseOverFill*10);
	wMBDos_N27_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[27].state.rDoseOverFill*10),16));

	//Nozzle 28
	wMBDos_N28_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[28].state.rHmiDosingActValue*10);
	wMBDos_N28_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[28].state.rHmiDosingActValue*10),16));
	wMBDos_N28_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[28].state.rDosingCalcValue*10);
	wMBDos_N28_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[28].state.rDosingCalcValue*10),16));
	wMBDos_N28_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[28].state.rDoseOverFill*10);
	wMBDos_N28_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[28].state.rDoseOverFill*10),16));
	
	//Nozzle 29
	wMBDos_N29_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[29].state.rHmiDosingActValue*10);
	wMBDos_N29_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[29].state.rHmiDosingActValue*10),16));
	wMBDos_N29_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[29].state.rDosingCalcValue*10);
	wMBDos_N29_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[29].state.rDosingCalcValue*10),16));
	wMBDos_N29_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[29].state.rDoseOverFill*10);
	wMBDos_N29_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[29].state.rDoseOverFill*10),16));

	//Nozzle 30
	wMBDos_N30_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[30].state.rHmiDosingActValue*10);
	wMBDos_N30_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[30].state.rHmiDosingActValue*10),16));
	wMBDos_N30_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[30].state.rDosingCalcValue*10);
	wMBDos_N30_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[30].state.rDosingCalcValue*10),16));
	wMBDos_N30_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[30].state.rDoseOverFill*10);
	wMBDos_N30_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[30].state.rDoseOverFill*10),16));


	//Nozzle 31
	wMBDos_N31_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[31].state.rHmiDosingActValue*10);
	wMBDos_N31_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[31].state.rHmiDosingActValue*10),16));
	wMBDos_N31_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[31].state.rDosingCalcValue*10);
	wMBDos_N31_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[31].state.rDosingCalcValue*10),16));
	wMBDos_N31_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[31].state.rDoseOverFill*10);
	wMBDos_N31_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[31].state.rDoseOverFill*10),16));
	
	//Nozzle 32
	wMBDos_N32_ActDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[32].state.rHmiDosingActValue*10);
	wMBDos_N32_ActDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[32].state.rHmiDosingActValue*10),16));
	wMBDos_N32_CalcDose_L := REAL_TO_WORD(fillerMachine.nozzleDosing[32].state.rDosingCalcValue*10);
	wMBDos_N32_CalcDose_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[32].state.rDosingCalcValue*10),16));
	wMBDos_N32_OverFill_L := REAL_TO_WORD(fillerMachine.nozzleDosing[32].state.rDoseOverFill*10);
	wMBDos_N32_OverFill_H := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[32].state.rDoseOverFill*10),16));


	


	wMB_AvgFlowNozzle1:= REAL_TO_WORD(fillerMachine.nozzleDosing[1].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle2:= REAL_TO_WORD(fillerMachine.nozzleDosing[2].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle3:= REAL_TO_WORD(fillerMachine.nozzleDosing[3].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle4:= REAL_TO_WORD(fillerMachine.nozzleDosing[4].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle5:= REAL_TO_WORD(fillerMachine.nozzleDosing[5].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle6:= REAL_TO_WORD(fillerMachine.nozzleDosing[6].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle7:= REAL_TO_WORD(fillerMachine.nozzleDosing[7].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle8:= REAL_TO_WORD(fillerMachine.nozzleDosing[8].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle9	:= REAL_TO_WORD(fillerMachine.nozzleDosing[9].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle10	:= REAL_TO_WORD(fillerMachine.nozzleDosing[10].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle11	:= REAL_TO_WORD(fillerMachine.nozzleDosing[11].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle12	:= REAL_TO_WORD(fillerMachine.nozzleDosing[12].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle13	:= REAL_TO_WORD(fillerMachine.nozzleDosing[13].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle14	:= REAL_TO_WORD(fillerMachine.nozzleDosing[14].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle15	:= REAL_TO_WORD(fillerMachine.nozzleDosing[15].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle16	:= REAL_TO_WORD(fillerMachine.nozzleDosing[16].state.rAvgFlowSpeed*10);

	wMB_AvgFlowNozzle17	:= REAL_TO_WORD(fillerMachine.nozzleDosing[17].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle18	:= REAL_TO_WORD(fillerMachine.nozzleDosing[18].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle19	:= REAL_TO_WORD(fillerMachine.nozzleDosing[19].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle20	:= REAL_TO_WORD(fillerMachine.nozzleDosing[20].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle21	:= REAL_TO_WORD(fillerMachine.nozzleDosing[21].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle22	:= REAL_TO_WORD(fillerMachine.nozzleDosing[22].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle23	:= REAL_TO_WORD(fillerMachine.nozzleDosing[23].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle24	:= REAL_TO_WORD(fillerMachine.nozzleDosing[24].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle25	:= REAL_TO_WORD(fillerMachine.nozzleDosing[25].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle26	:= REAL_TO_WORD(fillerMachine.nozzleDosing[26].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle27	:= REAL_TO_WORD(fillerMachine.nozzleDosing[27].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle28	:= REAL_TO_WORD(fillerMachine.nozzleDosing[28].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle29	:= REAL_TO_WORD(fillerMachine.nozzleDosing[29].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle30	:= REAL_TO_WORD(fillerMachine.nozzleDosing[30].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle31	:= REAL_TO_WORD(fillerMachine.nozzleDosing[31].state.rAvgFlowSpeed*10);
	wMB_AvgFlowNozzle32	:= REAL_TO_WORD(fillerMachine.nozzleDosing[32].state.rAvgFlowSpeed*10);
