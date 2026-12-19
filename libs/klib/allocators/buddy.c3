module klib::allocators::buddy;

import std::core::allocators;

const usz MAX_ORDER = 13; // 8192B block
const usz MIN_ORDER = 4;  // 16B block, minimum to accomodate BuddyBlockHeader
const float FREE_THRESHOLD = 0.25f;
const usz SYS_BLOCK_SIZE = 0x1000;
const usz SYS_REQUEST_BLOCKS = allocators::@order_size(MAX_ORDER) / SYS_BLOCK_SIZE; 

alias AllocPageFn = fn uptr?(usz pages, bool clear = false);
alias FreePageFn = fn void?(uptr ptr, usz pages);

struct BuddyBlockHeader {
    BuddyBlockHeader* next;
    ulong size;
}

struct BuddyAllocator (Allocator) {
    AllocPageFn allocFn;
    FreePageFn freeFn;

    BuddyBlockHeader*[MAX_ORDER - MIN_ORDER + 1] freelist;
    usz totalMemory;
    usz usedMemory;
}

fn BuddyAllocator? init(AllocPageFn allocFn, FreePageFn freeFn) {
    return {
        .allocFn = allocFn,
        .freeFn = freeFn,
        .totalMemory = 0,
        .usedMemory = 0,
    };
}

<*
    @require i <= MAX_ORDER - MIN_ORDER
    @require block.next == null
*>
fn void BuddyAllocator.freelist_add(&self, usz i, BuddyBlockHeader* block) {
    block.next = self.freelist[i];
    self.freelist[i] = block;
}

<*
    @require i <= MAX_ORDER - MIN_ORDER
    @ensure return.next == null
*>
fn BuddyBlockHeader* BuddyAllocator.freelist_remove(&self, usz i) {
    BuddyBlockHeader* block = self.freelist[i];
    self.freelist[i] = block.next;
    block.next = null;
    return block;
}

fn BuddyBlockHeader*[2] split(BuddyBlockHeader* block, usz order) { 
    BuddyBlockHeader* first = block;
    BuddyBlockHeader* second = (BuddyBlockHeader*)((uptr)block+(allocators::@order_size(order)/2));

    first.size = second.size = allocators::@order_size(order-1);
    first.next = second.next = null;

    return { first, second };
}

fn BuddyBlockHeader*? BuddyAllocator.get_from_parent_block(&self, usz idx) {
    BuddyBlockHeader*[2] splits;

    if (idx >= self.freelist.len) {      // get a new block from alloc
        if (try block = self.allocFn(SYS_REQUEST_BLOCKS)) {
            self.totalMemory += allocators::@order_size(MAX_ORDER);

            BuddyBlockHeader* bblock = (BuddyBlockHeader*)block;
            bblock.size = allocators::@order_size(MAX_ORDER);

            return bblock;
        } else {
            return allocators::OUT_OF_MEMORY~;
        }

    } else if (self.freelist[idx] != null) {
        splits = split(self.freelist_remove(idx), idx+MIN_ORDER);
    } else {
        splits = split(self.get_from_parent_block(idx+1), idx+MIN_ORDER)!;
    }

    self.freelist_add(idx-1ul, splits[1]);
    return splits[0];
}

fn void*? BuddyAllocator.acquire(&self, usz size) @dynamic {
    if (size > allocators::@order_size(MAX_ORDER) - BuddyBlockHeader::size) return allocators::INVALID_ALLOC_SIZE~;

    usz order = $$max(allocators::@order_of(size+BuddyBlockHeader::size), MIN_ORDER);
    usz idx = order - MIN_ORDER;

    BuddyBlockHeader* block;

    if (self.freelist[idx] != null) {
        block = self.freelist_remove(idx);
    } else {
        // find a bigger block to split
        block = self.get_from_parent_block(idx+1)!;
    }

    $$memset((char*)block, (char)0, allocators::@order_size(order), false, (usz)1);

    block.size = allocators::@order_size(order);
    self.usedMemory += allocators::@order_size(order);

    return (void*)((char*)block + BuddyBlockHeader::size);
}

fn void? BuddyAllocator.release(&self, void* ptr) @dynamic {
    if (ptr == null) return allocators::INVALID_FREE~;

    BuddyBlockHeader* header = (BuddyBlockHeader*)(ptr - BuddyBlockHeader::size);

    usz order = allocators::@order_of(header.size);
    usz size = header.size;
    usz idx = order - MIN_ORDER;

    self.usedMemory -= size;

    while (order < MAX_ORDER) {
        BuddyBlockHeader* buddy = (BuddyBlockHeader*)((uptr)header ^ size);

        BuddyBlockHeader* prev = null;
        BuddyBlockHeader* iterator = self.freelist[idx];
        while (iterator != null && iterator != buddy) {
            prev = iterator;
            iterator = iterator.next;
        }

        if (iterator == buddy) {
            if (prev != null) {     // not the first element
                prev.next = iterator.next;
            } else {                // the first element in the list
                self.freelist[idx] = iterator.next;
            }

            if (buddy < header) header = buddy;
            
            order++;
            idx++;
            size <<= 1;
            header.size = size;
        } else {
            break;
        }
    }

    float usage = (float)self.usedMemory / self.totalMemory;

    if (order == MAX_ORDER && usage < FREE_THRESHOLD) {
        self.freeFn((uptr)header, SYS_REQUEST_BLOCKS)!;
    } else {
        header.next = null;
        self.freelist_add(idx, header);
    }
}
