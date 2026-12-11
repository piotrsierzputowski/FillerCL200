__METADATA__
{
  "v3Meta": {
    "objectGuid": "e6750af0-c7d4-49d4-8780-96b070b5e0f9",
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
PROGRAM worker_opcua_server
VAR
	i : DINT;
	
END_VAR
__IMPLEMENTATION__
Supervisor_To_BottleSorter();
BottleSorter_To_Supervisor();

Supervisor_To_Filler1();
Filler1_To_Supervisor();

Supervisor_To_CapSorter();
CapSorter_To_Supervisor();

Supervisor_To_Outfeed();
Outfeed_To_Supervisor();

Supervisor_To_Multicarrier();
Multicarrier_To_Supervisor();



