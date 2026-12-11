__METADATA__
{
  "v3Meta": {
    "objectGuid": "066a4ea1-5998-4c50-918f-b59c3cda4646",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD setAllProductsNotOk : BOOL
VAR_INPUT
	udiNumberOfProducts : UDINT;
END_VAR

VAR
	i: UDINT;
END_VAR
__IMPLEMENTATION__
FOR i := 1 TO udiNumberOfProducts DO
	stationDataInterface.StationOut.ProductOk[i]:=  EN_ProductOk.NOT_OK;
END_FOR
