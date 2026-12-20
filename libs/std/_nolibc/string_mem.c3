module std::nolibc;

alias CInt = int;

fn void* memcpy(void* dest, void* src, usz n) @cname("memcpy") @nostrip {
	for (usz i = 0; i < n; i++) ((char*)dest)[i] = ((char*)src)[i];
	return dest;
}

fn void* memmove(void* dest, void* src, usz n) @cname("memmove") @nostrip {
	return memcpy(dest, src, n) @inline;
}

fn void* memset(void* dest, CInt value, usz n) @cname("memset") @nostrip {
	for (usz i = 0; i < n; i++) ((char*)dest)[i] = (char)value;
	return dest;
}

fn CInt memcmp(void* buf1, void* buf2, usz count) @cname("memcmp") @nostrip {
	for (char* p = buf1, char* q = buf2; count > 0; count--, p++, q++) {
		if (*p != *q) return (*p - *q);
	}

	return 0;
}
