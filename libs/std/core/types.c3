module std::core::types;

import std::core;

macro bool is_int($Type) @const => $Type.kindof == TypeKind.SIGNED_INT.ordinal || $Type.kindof == TypeKind.UNSIGNED_INT.ordinal;

module std::core::values;

import std::core;

macro bool @is_int(#value) @const => types::is_int($Typeof(#value));

macro promote_int(x) {
	$if @is_int(x):
		return (double)x;
	$else
		return x;
	$endif
}
