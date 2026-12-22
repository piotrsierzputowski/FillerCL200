__METADATA__
{
  "v3Meta": {
    "objectGuid": "9a12ece3-7c24-4dc6-84ab-e72c29a300b0",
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
// Digital twin: flow factor K of one nozzle [ml/s per SQRT(bar)] at a Burkert 8694 position [%], flow = K * SQRT(p).
// Valve Kv linear from 0 at twin_rBurkClosed to twin_rBurkKvs at 100 %, in series with hose, flowmeter and nozzle tube
FUNCTION TW_BurkertK : REAL
VAR_INPUT
	rPos	: REAL;		// actual position [%]
END_VAR
VAR
	rKv		: REAL;		// valve alone [ml/s per SQRT(bar)]
END_VAR
__IMPLEMENTATION__
IF NOT machine.config.burkertEn THEN		// no positioners: valve fully open
	rPos:= 100.0;
END_IF
rKv:= twin_rBurkKvs * 277.78 * (MIN(rPos, 100.0) - twin_rBurkClosed) / MAX(1.0, 100.0 - twin_rBurkClosed);	// 1 m3/h = 277.78 ml/s
IF rKv <= 0.0 OR twin_rNozKRest <= 0.0 THEN
	TW_BurkertK:= 0.0;
ELSE
	TW_BurkertK:= rKv * twin_rNozKRest / SQRT(rKv * rKv + twin_rNozKRest * twin_rNozKRest);
END_IF
