module muon::proc::stack;

import muon, muon::sync, muon::mem;
import arch::mem, arch::mem::paging @public;

import std::collections;

const usz BITMAP_PAGES = 2;
const usz BITMAP_SIZE = BITMAP_PAGES * paging::PAGE_SIZE * char::size; // 65536 kernel stacks
const usz GUARD_PAGES = 4;
const usz DEFAULT_KERNEL_PAGES = 8;

struct Stack {
	uptr base;
	uptr top;
}

fn usz Stack.get_size(&self) @operator(len) => (usz)(self.top-self.base);

IrqSpinlock stackLock @local;
// stores the current state of kernel stacks, together with guard pages
BitMap bitmap @local;
uptr kstacksBase @local;

<*
	@require stackLock.is_acquired()
*>
macro @mark(usz from, usz len = 1) @private {
	for (usz i = 0; i < len; i++) bitmap.set(from+i);
}

<*
	@require stackLock.is_acquired()
*>
macro @unmark(usz from, usz len = 1) @private {
	for (usz i = 0; i < len; i++) bitmap.clear(from+i);
}

fn void? init(usz reserveInitPages) {
	void* ptr = (void*) mem::alloc_pages(BITMAP_PAGES)!;
	bitmap = bitmap::init(ptr, BITMAP_SIZE);

	kstacksBase = paging::@path_addr(KnownPagingPath.KERNEL_STACKS.path);

	// Reserve stack pages (without alloc) for the init task
	if (reserveInitPages > 0) {
		stackLock.@guarded() {
			@mark(0, reserveInitPages);
		};
	}
}

fn Stack? alloc_kernel(usz pages) {
	uptr pbase = (uptr) pmm::alloc(pages)!;
	usz len = pages * paging::PAGE_SIZE;
	uptr vbase;

	// Each kernel stack maps 4 guard pages + stack pages
	stackLock.@guarded() {
		usz n = GUARD_PAGES + pages;
		usz i = bitmap.find_free_series(n)!;
		@mark(i, n);
		log::debug("first 64: %b", bitmap.data[0]);
		
		// Compute the base of the new stack: KSTACK_BASE + i to reach the start of our
		// newly allocated region, + GUARD_PAGES to skip to the actual base of stack
		vbase = kstacksBase + ((i + GUARD_PAGES) * paging::PAGE_SIZE);
	};

	// Map the stack
	vmm::map(pbase, vbase, len)!;

	return { vbase, vbase + len };
}

fn void? free_kernel(Stack stack) {
	log::warn("should free stack @ %x:%x", stack.base, stack.top);
	usz i = ((stack.base - kstacksBase) / paging::PAGE_SIZE) - GUARD_PAGES;
	usz len = (stack.get_size() / paging::PAGE_SIZE) + GUARD_PAGES;

	// Unmap the stack
	uptr pbase;
	vmm::unmap(stack.base, stack.get_size(), paddr: &pbase)!;

	stackLock.@guarded() {
		@unmark(i, len);
	};

	pmm::free((PhysAddr)pbase)!;
}
