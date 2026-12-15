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
UACounter_Fl1:= GVL_UAData_Fl1.UACounter_Fl1 + 1;

UABit1_Fl1:= FALSE;
UABit2_Fl1:=(NOT GVL_UAData_Fl1.UABit2_Fl1);


UAVersion_Fl1:= WSTRING_TO_STRING (__POOL.GetTextProperty2("Project")^);
UAName_Fl1:= 'Filler 1 - L12';

projectVer:= __POOL.GetVersion ();

UAVerMajor_Fl1		:= projectVer.uiMajor;
UAVerMinor_Fl1		:= projectVer.uiMinor;
UAVerServicePack_Fl1:= projectVer.uiServicePack;
UAVerPatch_Fl1		:= projectVer.uiPatch;






