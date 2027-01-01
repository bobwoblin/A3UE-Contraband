#include "script_component.hpp"

ADDON = false;
GVAR(commanderMenu) = nil;

#include "XEH_PREP.hpp"

[] call FUNC(init);

[] call FUNC(persist);

ADDON = true;
