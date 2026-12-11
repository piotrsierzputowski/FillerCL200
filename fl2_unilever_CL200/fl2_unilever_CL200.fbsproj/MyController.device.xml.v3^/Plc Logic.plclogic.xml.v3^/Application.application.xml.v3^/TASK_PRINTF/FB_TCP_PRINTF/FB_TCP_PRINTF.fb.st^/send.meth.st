__METADATA__
{
  "v3Meta": {
    "objectGuid": "cd424598-45ff-4976-956b-aac480173c1d",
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
METHOD send : BOOL
VAR_INPUT
	strIn		: STRING;
END_VAR
__IMPLEMENTATION__
host_dataStr:= strIn;
host_dataLen:= LEN(host_dataStr);
host_data:=  String_TO_ArrayOfByte(host_dataStr, TRUE);
host_data[host_dataLen+1]:= 16#A;
host_dataLen:= host_dataLen + 1;

host_tcp.Send(ADR(host_data), host_dataLen);




