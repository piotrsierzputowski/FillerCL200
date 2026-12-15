__METADATA__
{
  "v3Meta": {
    "objectGuid": "b7d7deb9-c0c9-4f9b-8275-da13c6341e8a",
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
PROGRAM worker_UAData
(*
	Purpose     : Publishes filler identity, project version and heartbeat counter/bit for OPC UA.
	Called from : POU_Slow
*)
VAR
END_VAR
__IMPLEMENTATION__
UACounter_Fl2:= GVL_UAData_Fl2.UACounter_Fl2 + 1;

UABit1_Fl2:= FALSE;
UABit2_Fl2:=(NOT GVL_UAData_Fl2.UABit2_Fl2);


UAVersion_Fl2:= WSTRING_TO_STRING (__POOL.GetTextProperty2("Project")^);
UAName_Fl2:= 'Filler 2 - L12';

projectVer:= __POOL.GetVersion ();

UAVerMajor_Fl2		:= projectVer.uiMajor;
UAVerMinor_Fl2		:= projectVer.uiMinor;
UAVerServicePack_Fl2:= projectVer.uiServicePack;
UAVerPatch_Fl2		:= projectVer.uiPatch;






