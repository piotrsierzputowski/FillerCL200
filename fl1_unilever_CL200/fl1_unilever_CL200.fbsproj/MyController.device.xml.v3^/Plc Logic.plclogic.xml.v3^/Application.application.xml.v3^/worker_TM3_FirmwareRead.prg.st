__METADATA__
{
  "v3Meta": {
    "objectGuid": "d476ca04-4e74-4042-8b1c-b428068f1fda",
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
PROGRAM worker_TM3_FirmwareRead
(*
	Purpose     : Reads firmware versions of the TM3 I/O expansion modules for diagnostics.
	Called from : worker_station
*)
VAR
	fw0 : UINT;
	fw1 : UINT;
	fw2 : UINT;
	fw3 : UINT;
	fw4 : UINT;
	fw5 : UINT;
	fw6 : UINT;
	fw7 : UINT;
	fw8 : UINT;
	fw9 : UINT;
	
END_VAR
__IMPLEMENTATION__
fw0 := TM3_GetModuleFWVersion(0);	//Module_1
fw1 := TM3_GetModuleFWVersion(1);	//Module_2
fw2 := TM3_GetModuleFWVersion(2);	//Module_3
fw3 := TM3_GetModuleFWVersion(3);	//Module_4
fw4 := TM3_GetModuleFWVersion(4);	//Module_5
fw5 := TM3_GetModuleFWVersion(5);	//Module_6
fw6 := TM3_GetModuleFWVersion(6);	//Module_9
fw7 := TM3_GetModuleFWVersion(7);	//Module_10
fw8 := TM3_GetModuleFWVersion(8);	//Module_11
fw9 := TM3_GetModuleFWVersion(9);	//Module_12
