__METADATA__
{
  "v3Meta": {
    "objectGuid": "f02e9ea2-4f65-4f00-8cd0-e29a2e104d28",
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
PROGRAM worker_line_config
(*
	Purpose     : Sets line configuration: simulation flags, IP addresses of line PLCs/HMI, valve modes, motor names and CPX settings.
	Called from : worker_machine
*)
VAR
END_VAR
__IMPLEMENTATION__
worker_line_config.simulation_config();

