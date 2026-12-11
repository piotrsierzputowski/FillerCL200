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
	R46013 := REAL_TO_WORD(fillerMachine.nozzleDosing[1].state.rHmiDosingActValue*10);
	R46014 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[1].state.rHmiDosingActValue*10),16));
	R46025 := REAL_TO_WORD(fillerMachine.nozzleDosing[1].state.rDosingCalcValue*10);
	R46026 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[1].state.rDosingCalcValue*10),16));
	R46037 := REAL_TO_WORD(fillerMachine.nozzleDosing[1].state.rDoseOverFill*10);
	R46038 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[1].state.rDoseOverFill*10),16));
	
	//Nozzle 2
	R46015 := REAL_TO_WORD(fillerMachine.nozzleDosing[2].state.rHmiDosingActValue*10);
	R46016 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[2].state.rHmiDosingActValue*10),16));
	R46027 := REAL_TO_WORD(fillerMachine.nozzleDosing[2].state.rDosingCalcValue*10);
	R46028 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[2].state.rDosingCalcValue*10),16));
	R46039 := REAL_TO_WORD(fillerMachine.nozzleDosing[2].state.rDoseOverFill*10);
	R46040 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[2].state.rDoseOverFill*10),16));

	//Nozzle 3
	R46017 := REAL_TO_WORD(fillerMachine.nozzleDosing[3].state.rHmiDosingActValue*10);
	R46018 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[3].state.rHmiDosingActValue*10),16));
	R46029 := REAL_TO_WORD(fillerMachine.nozzleDosing[3].state.rDosingCalcValue*10);
	R46030 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[3].state.rDosingCalcValue*10),16));
	R46041 := REAL_TO_WORD(fillerMachine.nozzleDosing[3].state.rDoseOverFill*10);
	R46042 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[3].state.rDoseOverFill*10),16));
	
	//Nozzle 4
	R46019 := REAL_TO_WORD(fillerMachine.nozzleDosing[4].state.rHmiDosingActValue*10);
	R46020 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[4].state.rHmiDosingActValue*10),16));
	R46031 := REAL_TO_WORD(fillerMachine.nozzleDosing[4].state.rDosingCalcValue*10);
	R46032 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[4].state.rDosingCalcValue*10),16));
	R46043 := REAL_TO_WORD(fillerMachine.nozzleDosing[4].state.rDoseOverFill*10);
	R46044 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[4].state.rDoseOverFill*10),16));
	
	//Nozzle 5
	R46021 := REAL_TO_WORD(fillerMachine.nozzleDosing[5].state.rHmiDosingActValue*10);
	R46022 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[5].state.rHmiDosingActValue*10),16));
	R46033 := REAL_TO_WORD(fillerMachine.nozzleDosing[5].state.rDosingCalcValue*10);
	R46034 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[5].state.rDosingCalcValue*10),16));
	R46045 := REAL_TO_WORD(fillerMachine.nozzleDosing[5].state.rDoseOverFill*10);
	R46046 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[5].state.rDoseOverFill*10),16));

	//Nozzle 6
	R46023 := REAL_TO_WORD(fillerMachine.nozzleDosing[6].state.rHmiDosingActValue*10);
	R46024 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[6].state.rHmiDosingActValue*10),16));
	R46035 := REAL_TO_WORD(fillerMachine.nozzleDosing[6].state.rDosingCalcValue*10);
	R46036 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[6].state.rDosingCalcValue*10),16));
	R46047 := REAL_TO_WORD(fillerMachine.nozzleDosing[6].state.rDoseOverFill*10);
	R46048 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[6].state.rDoseOverFill*10),16));

	//Nozzle 7
	R46213 := REAL_TO_WORD(fillerMachine.nozzleDosing[7].state.rHmiDosingActValue*10);
	R46214 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[7].state.rHmiDosingActValue*10),16));
	R46225 := REAL_TO_WORD(fillerMachine.nozzleDosing[7].state.rDosingCalcValue*10);
	R46226 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[7].state.rDosingCalcValue*10),16));
	R46237 := REAL_TO_WORD(fillerMachine.nozzleDosing[7].state.rDoseOverFill*10);
	R46238 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[7].state.rDoseOverFill*10),16));
	
	//Nozzle 8
	R46215 := REAL_TO_WORD(fillerMachine.nozzleDosing[8].state.rHmiDosingActValue*10);
	R46216 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[8].state.rHmiDosingActValue*10),16));
	R46227 := REAL_TO_WORD(fillerMachine.nozzleDosing[8].state.rDosingCalcValue*10);
	R46228 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[8].state.rDosingCalcValue*10),16));
	R46239 := REAL_TO_WORD(fillerMachine.nozzleDosing[8].state.rDoseOverFill*10);
	R46240 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[8].state.rDoseOverFill*10),16));
	
	//Nozzle 9
	R46217 := REAL_TO_WORD(fillerMachine.nozzleDosing[9].state.rHmiDosingActValue*10);
	R46218 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[9].state.rHmiDosingActValue*10),16));
	R46229 := REAL_TO_WORD(fillerMachine.nozzleDosing[9].state.rDosingCalcValue*10);
	R46230 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[9].state.rDosingCalcValue*10),16));
	R46241 := REAL_TO_WORD(fillerMachine.nozzleDosing[9].state.rDoseOverFill*10);
	R46242 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[9].state.rDoseOverFill*10),16));
	
	//Nozzle 10
	R46219 := REAL_TO_WORD(fillerMachine.nozzleDosing[10].state.rHmiDosingActValue*10);
	R46220 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[10].state.rHmiDosingActValue*10),16));
	R46231 := REAL_TO_WORD(fillerMachine.nozzleDosing[10].state.rDosingCalcValue*10);
	R46232 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[10].state.rDosingCalcValue*10),16));
	R46243 := REAL_TO_WORD(fillerMachine.nozzleDosing[10].state.rDoseOverFill*10);
	R46244 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[10].state.rDoseOverFill*10),16));
	
	//Nozzle 11
	R46221 := REAL_TO_WORD(fillerMachine.nozzleDosing[11].state.rHmiDosingActValue*10);
	R46222 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[11].state.rHmiDosingActValue*10),16));
	R46233 := REAL_TO_WORD(fillerMachine.nozzleDosing[11].state.rDosingCalcValue*10);
	R46234 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[11].state.rDosingCalcValue*10),16));
	R46245 := REAL_TO_WORD(fillerMachine.nozzleDosing[11].state.rDoseOverFill*10);
	R46246 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[11].state.rDoseOverFill*10),16));
	
	//Nozzle 12
	R46223 := REAL_TO_WORD(fillerMachine.nozzleDosing[12].state.rHmiDosingActValue*10);
	R46224 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[12].state.rHmiDosingActValue*10),16));
	R46235 := REAL_TO_WORD(fillerMachine.nozzleDosing[12].state.rDosingCalcValue*10);
	R46236 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[12].state.rDosingCalcValue*10),16));
	R46247 := REAL_TO_WORD(fillerMachine.nozzleDosing[12].state.rDoseOverFill*10);
	R46248 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[12].state.rDoseOverFill*10),16));
	
	//Nozzle 13
	R46413 := REAL_TO_WORD(fillerMachine.nozzleDosing[13].state.rHmiDosingActValue*10);
	R46414 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[13].state.rHmiDosingActValue*10),16));
	R46425 := REAL_TO_WORD(fillerMachine.nozzleDosing[13].state.rDosingCalcValue*10);
	R46426 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[13].state.rDosingCalcValue*10),16));
	R46437 := REAL_TO_WORD(fillerMachine.nozzleDosing[13].state.rDoseOverFill*10);
	R46438 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[13].state.rDoseOverFill*10),16));
	
	//Nozzle 14
	R46415 := REAL_TO_WORD(fillerMachine.nozzleDosing[14].state.rHmiDosingActValue*10);
	R46416 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[14].state.rHmiDosingActValue*10),16));
	R46427 := REAL_TO_WORD(fillerMachine.nozzleDosing[14].state.rDosingCalcValue*10);
	R46428 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[14].state.rDosingCalcValue*10),16));
	R46439 := REAL_TO_WORD(fillerMachine.nozzleDosing[14].state.rDoseOverFill*10);
	R46440 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[14].state.rDoseOverFill*10),16));
	
	//Nozzle 15
	R46417 := REAL_TO_WORD(fillerMachine.nozzleDosing[15].state.rHmiDosingActValue*10);
	R46418 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[15].state.rHmiDosingActValue*10),16));
	R46429 := REAL_TO_WORD(fillerMachine.nozzleDosing[15].state.rDosingCalcValue*10);
	R46430 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[15].state.rDosingCalcValue*10),16));
	R46441 := REAL_TO_WORD(fillerMachine.nozzleDosing[15].state.rDoseOverFill*10);
	R46442 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[15].state.rDoseOverFill*10),16));

	//Nozzle 16
	R46419 := REAL_TO_WORD(fillerMachine.nozzleDosing[16].state.rHmiDosingActValue*10);
	R46420 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[16].state.rHmiDosingActValue*10),16));
	R46431 := REAL_TO_WORD(fillerMachine.nozzleDosing[16].state.rDosingCalcValue*10);
	R46432 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[16].state.rDosingCalcValue*10),16));
	R46443 := REAL_TO_WORD(fillerMachine.nozzleDosing[16].state.rDoseOverFill*10);
	R46444 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[16].state.rDoseOverFill*10),16));
	
	//Nozzle 17
	R46421 := REAL_TO_WORD(fillerMachine.nozzleDosing[17].state.rHmiDosingActValue*10);
	R46422 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[17].state.rHmiDosingActValue*10),16));
	R46433 := REAL_TO_WORD(fillerMachine.nozzleDosing[17].state.rDosingCalcValue*10);
	R46434 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[17].state.rDosingCalcValue*10),16));
	R46445 := REAL_TO_WORD(fillerMachine.nozzleDosing[17].state.rDoseOverFill*10);
	R46446 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[17].state.rDoseOverFill*10),16));

	//Nozzle 18
	R46423 := REAL_TO_WORD(fillerMachine.nozzleDosing[18].state.rHmiDosingActValue*10);
	R46424 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[18].state.rHmiDosingActValue*10),16));
	R46435 := REAL_TO_WORD(fillerMachine.nozzleDosing[18].state.rDosingCalcValue*10);
	R46436 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[18].state.rDosingCalcValue*10),16));
	R46447 := REAL_TO_WORD(fillerMachine.nozzleDosing[18].state.rDoseOverFill*10);
	R46448 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[18].state.rDoseOverFill*10),16));


	//Nozzle 19
	R46613 := REAL_TO_WORD(fillerMachine.nozzleDosing[19].state.rHmiDosingActValue*10);
	R46614 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[19].state.rHmiDosingActValue*10),16));
	R46625 := REAL_TO_WORD(fillerMachine.nozzleDosing[19].state.rDosingCalcValue*10);
	R46626 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[19].state.rDosingCalcValue*10),16));
	R46637 := REAL_TO_WORD(fillerMachine.nozzleDosing[19].state.rDoseOverFill*10);
	R46638 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[19].state.rDoseOverFill*10),16));
	
	//Nozzle 20
	R46615 := REAL_TO_WORD(fillerMachine.nozzleDosing[20].state.rHmiDosingActValue*10);
	R46616 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[20].state.rHmiDosingActValue*10),16));
	R46627 := REAL_TO_WORD(fillerMachine.nozzleDosing[20].state.rDosingCalcValue*10);
	R46628 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[20].state.rDosingCalcValue*10),16));
	R46639 := REAL_TO_WORD(fillerMachine.nozzleDosing[20].state.rDoseOverFill*10);
	R46440 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[20].state.rDoseOverFill*10),16));
	
	//Nozzle 21
	R46617 := REAL_TO_WORD(fillerMachine.nozzleDosing[21].state.rHmiDosingActValue*10);
	R46618 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[21].state.rHmiDosingActValue*10),16));
	R46629 := REAL_TO_WORD(fillerMachine.nozzleDosing[21].state.rDosingCalcValue*10);
	R46630 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[21].state.rDosingCalcValue*10),16));
	R46641 := REAL_TO_WORD(fillerMachine.nozzleDosing[21].state.rDoseOverFill*10);
	R46642 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[21].state.rDoseOverFill*10),16));

	//Nozzle 22
	R46619 := REAL_TO_WORD(fillerMachine.nozzleDosing[22].state.rHmiDosingActValue*10);
	R46620 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[22].state.rHmiDosingActValue*10),16));
	R46631 := REAL_TO_WORD(fillerMachine.nozzleDosing[22].state.rDosingCalcValue*10);
	R46632 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[22].state.rDosingCalcValue*10),16));
	R46643 := REAL_TO_WORD(fillerMachine.nozzleDosing[22].state.rDoseOverFill*10);
	R46644 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[22].state.rDoseOverFill*10),16));
	
	//Nozzle 23
	R46621 := REAL_TO_WORD(fillerMachine.nozzleDosing[23].state.rHmiDosingActValue*10);
	R46622 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[23].state.rHmiDosingActValue*10),16));
	R46633 := REAL_TO_WORD(fillerMachine.nozzleDosing[23].state.rDosingCalcValue*10);
	R46634 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[23].state.rDosingCalcValue*10),16));
	R46645 := REAL_TO_WORD(fillerMachine.nozzleDosing[23].state.rDoseOverFill*10);
	R46646 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[23].state.rDoseOverFill*10),16));

	//Nozzle 24
	R46623 := REAL_TO_WORD(fillerMachine.nozzleDosing[24].state.rHmiDosingActValue*10);
	R46624 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[24].state.rHmiDosingActValue*10),16));
	R46635 := REAL_TO_WORD(fillerMachine.nozzleDosing[24].state.rDosingCalcValue*10);
	R46636 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[24].state.rDosingCalcValue*10),16));
	R46647 := REAL_TO_WORD(fillerMachine.nozzleDosing[24].state.rDoseOverFill*10);
	R46648 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[24].state.rDoseOverFill*10),16));


	//Nozzle 25
	R46813 := REAL_TO_WORD(fillerMachine.nozzleDosing[25].state.rHmiDosingActValue*10);
	R46814 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[25].state.rHmiDosingActValue*10),16));
	R46825 := REAL_TO_WORD(fillerMachine.nozzleDosing[25].state.rDosingCalcValue*10);
	R46826 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[25].state.rDosingCalcValue*10),16));
	R46837 := REAL_TO_WORD(fillerMachine.nozzleDosing[25].state.rDoseOverFill*10);
	R46838 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[25].state.rDoseOverFill*10),16));
	
	//Nozzle 26
	R46815 := REAL_TO_WORD(fillerMachine.nozzleDosing[26].state.rHmiDosingActValue*10);
	R46816 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[26].state.rHmiDosingActValue*10),16));
	R46827 := REAL_TO_WORD(fillerMachine.nozzleDosing[26].state.rDosingCalcValue*10);
	R46828 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[26].state.rDosingCalcValue*10),16));
	R46839 := REAL_TO_WORD(fillerMachine.nozzleDosing[26].state.rDoseOverFill*10);
	R46840 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[26].state.rDoseOverFill*10),16));
	
	//Nozzle 27
	R46817 := REAL_TO_WORD(fillerMachine.nozzleDosing[27].state.rHmiDosingActValue*10);
	R46818 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[27].state.rHmiDosingActValue*10),16));
	R46829 := REAL_TO_WORD(fillerMachine.nozzleDosing[27].state.rDosingCalcValue*10);
	R46830 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[27].state.rDosingCalcValue*10),16));
	R46841 := REAL_TO_WORD(fillerMachine.nozzleDosing[27].state.rDoseOverFill*10);
	R46842 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[27].state.rDoseOverFill*10),16));

	//Nozzle 28
	R46819 := REAL_TO_WORD(fillerMachine.nozzleDosing[28].state.rHmiDosingActValue*10);
	R46820 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[28].state.rHmiDosingActValue*10),16));
	R46831 := REAL_TO_WORD(fillerMachine.nozzleDosing[28].state.rDosingCalcValue*10);
	R46832 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[28].state.rDosingCalcValue*10),16));
	R46843 := REAL_TO_WORD(fillerMachine.nozzleDosing[28].state.rDoseOverFill*10);
	R46844 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[28].state.rDoseOverFill*10),16));
	
	//Nozzle 29
	R46821 := REAL_TO_WORD(fillerMachine.nozzleDosing[29].state.rHmiDosingActValue*10);
	R46822 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[29].state.rHmiDosingActValue*10),16));
	R46833 := REAL_TO_WORD(fillerMachine.nozzleDosing[29].state.rDosingCalcValue*10);
	R46834 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[29].state.rDosingCalcValue*10),16));
	R46845 := REAL_TO_WORD(fillerMachine.nozzleDosing[29].state.rDoseOverFill*10);
	R46846 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[29].state.rDoseOverFill*10),16));

	//Nozzle 30
	R46823 := REAL_TO_WORD(fillerMachine.nozzleDosing[30].state.rHmiDosingActValue*10);
	R46824 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[30].state.rHmiDosingActValue*10),16));
	R46835 := REAL_TO_WORD(fillerMachine.nozzleDosing[30].state.rDosingCalcValue*10);
	R46836 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[30].state.rDosingCalcValue*10),16));
	R46847 := REAL_TO_WORD(fillerMachine.nozzleDosing[30].state.rDoseOverFill*10);
	R46848 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[30].state.rDoseOverFill*10),16));


	//Nozzle 31
	R47013 := REAL_TO_WORD(fillerMachine.nozzleDosing[31].state.rHmiDosingActValue*10);
	R47014 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[31].state.rHmiDosingActValue*10),16));
	R47025 := REAL_TO_WORD(fillerMachine.nozzleDosing[31].state.rDosingCalcValue*10);
	R47026 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[31].state.rDosingCalcValue*10),16));
	R47037 := REAL_TO_WORD(fillerMachine.nozzleDosing[31].state.rDoseOverFill*10);
	R47038 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[31].state.rDoseOverFill*10),16));
	
	//Nozzle 32
	R47015 := REAL_TO_WORD(fillerMachine.nozzleDosing[32].state.rHmiDosingActValue*10);
	R47016 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[32].state.rHmiDosingActValue*10),16));
	R47027 := REAL_TO_WORD(fillerMachine.nozzleDosing[32].state.rDosingCalcValue*10);
	R47028 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[32].state.rDosingCalcValue*10),16));
	R47039 := REAL_TO_WORD(fillerMachine.nozzleDosing[32].state.rDoseOverFill*10);
	R47040 := DINT_TO_WORD(SHR(REAL_TO_DINT(fillerMachine.nozzleDosing[32].state.rDoseOverFill*10),16));


	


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
