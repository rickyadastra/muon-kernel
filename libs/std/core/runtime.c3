module std::core;

enum TypeKind : char {
	VOID,
	BOOL,
	SIGNED_INT,
	UNSIGNED_INT,
	FLOAT,
	TYPEID,
	FAULT,
	ANY,
	ENUM,
	CONST_ENUM,
	STRUCT,
	UNION,
	BITSTRUCT,
	FUNC,
	OPTIONAL,
	ARRAY,
	SLICE,
	VECTOR,
	DISTINCT,
	POINTER,
	INTERFACE,
}

faultdef TYPE_MISMATCH @builtin;

macro any.as_inner(&self) {
	return $$any_make(self.ptr, self.type.inner);
}

macro anycast(any v, $Type) @builtin {
	if (v.type != $Type) return TYPE_MISMATCH~;
	return ($Type*)v.ptr;
}

macro any_make(void* ptr, typeid type) @builtin {
	return $$any_make(ptr, type);
}

<*
 @param expr : "the expression to cast"
 @param $Type : "the type to cast to"

 @require $reflect(expr).size == $Type::size : "Cannot bitcast between types of different size."
 @ensure $Typeof(return) == $Type*
*>
macro bitcast(expr, $Type) @builtin {
	$if $Type::alignment <= $reflect(expr).alignment:
		return *($Type*)&expr;
	$else
		$Type x @noinit;
		$$memcpy(&x, &expr, $reflect(expr).size, false, $Type::alignment, $reflect(expr).alignment);
		return x;
	$endif
}
