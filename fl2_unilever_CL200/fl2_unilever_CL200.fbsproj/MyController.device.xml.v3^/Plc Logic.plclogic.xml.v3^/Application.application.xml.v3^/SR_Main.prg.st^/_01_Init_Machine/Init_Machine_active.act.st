__METADATA__
{
  "v3Meta": {
    "objectGuid": "8c7f58d7-9889-4efd-8b55-3f04ef6e314e",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
//g_xSercos3SimulatedMode;

// Inicjalizajca komunikacji napedow Sercos3
IF NOT xInitSercos3Done AND NOT g_xSercos3SimulatedMode THEN
	Init_Sercos3();
END_IF



IF  xInitSercos3Done OR g_xSercos3SimulatedMode THEN
	xMachineInitDone := TRUE;
END_IF



