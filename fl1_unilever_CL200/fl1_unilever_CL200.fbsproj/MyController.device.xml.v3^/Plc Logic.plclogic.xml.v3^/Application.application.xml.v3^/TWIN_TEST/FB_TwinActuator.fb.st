__METADATA__
{
  "v3Meta": {
    "objectGuid": "73044b63-fd74-4644-a250-38f18cc29a90",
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
// Digital twin: end-position feedback of one actuator (valve, cylinder) from its command.
// xActive = command TRUE reached after tTravel, xIdle = command FALSE reached after tTravel; none while moving.
FUNCTION_BLOCK FB_TwinActuator
VAR_INPUT
	xCmd			: BOOL;
	tTravel			: TIME;
	xNoFbActive		: BOOL;		// fault: the active end (e.g. valve open) never confirms
	xNoFbIdle		: BOOL;		// fault: the idle end (e.g. valve closed) never confirms
END_VAR
VAR_OUTPUT
	xActive			: BOOL;
	xIdle			: BOOL;
END_VAR
VAR
	tonActive		: TON;
	tonIdle			: TON;
END_VAR
__IMPLEMENTATION__
tonActive(IN:= xCmd, PT:= tTravel);
tonIdle(IN:= NOT xCmd, PT:= tTravel);
xActive:= tonActive.Q AND (NOT xNoFbActive);
xIdle:= tonIdle.Q AND (NOT xNoFbIdle);
