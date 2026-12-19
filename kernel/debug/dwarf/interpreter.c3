module muon::debug::dwarf;

import muon::log, klib::encoding::leb128;

faultdef UNKNOWN_INSTRUCTION, UNKNOWN_CFA_REG;

fn void? FrameState.execute(&state, char[] instrs, ulong stopAt = 0) {
	char* cur = instrs.ptr;

	while LOOP: (cur < instrs.ptr + instrs.len) {
		if (stopAt != 0 && state.curPc > stopAt) break LOOP;

		char* p = cur;
		OpCode op = (OpCode)*cur++;

		switch OUTER: {
			case op == Op.NOP.code:
				log::trace("Executed NOP (%x) @ %x", (char)op, p);

			case op.high == Op.OFFSET.code.high:
				ulong reg = (ulong)op.low;
				ulong off = leb128::read_uleb128(&cur);
				log::trace("Executed OFFSET (%x) @ %x, reg=%d, off=%d", (char)op, p, reg, off);
				state.regOffset[reg] = (long)off * EXPECTED_DATA_ALIGN;
				state.savedMask |= (1ul << reg);

			case op.high == Op.ADVANCE_LOC.code.high:
				char delta = op.low;
				log::trace("Executed ADVANCE_LOC (%x) @ %x, delta=%d", (char)op, p, delta);
				state.curPc += (uptr)delta * EXPECTED_CODE_ALIGN;

			case op == Op.DEF_CFA.code:
				ulong reg = leb128::read_uleb128(&cur);
				ulong off = leb128::read_uleb128(&cur);
				log::trace("Executed DEF_CFA (%x) @ %x, reg=%d, off=%d", (char)op, p, reg, off);
				state.cfaReg = reg;
				state.cfaOffset = (long)off;

			case op == Op.DEF_CFA_OFFSET.code:
				ulong off = leb128::read_uleb128(&cur);
				log::trace("Executed DEF_CFA_OFFSET (%x) @ %x, off=%d", (char)op, p, off);
				state.cfaOffset = (long)off;

			case op == Op.ADVANCE_LOC1.code:
				char delta = (char)*cur++;
				log::trace("Executed ADVANCE_LOC1 (%x) @ %x, delta=%d", (char)op, p, delta);
				state.curPc += (uptr)delta * EXPECTED_CODE_ALIGN;

			case op == Op.ADVANCE_LOC2.code:
				char l = *cur++;
				char h = *cur++;
				ushort delta = ((ushort)h << 8) | l;
				log::trace("Executed ADVANCE_LOC2 (%x) @ %x, delta=%d", (char)op, p, delta);
				state.curPc += (uptr)delta * EXPECTED_CODE_ALIGN;

			default:
				log::trace("Unknown op '%x' @ %x", (char)op, p);
				return UNKNOWN_INSTRUCTION~;
		}
	}
}

fn void? FrameState.update_to_next_frame(&state, uptr* pc, uptr* sp) {
	uptr cfa;
	
	switch {
		case state.cfaReg == REGISTER_PC: cfa = *pc;
		case state.cfaReg == REGISTER_SP: cfa = *sp;
		default: return UNKNOWN_CFA_REG~;
	}

	cfa = (uptr)((iptr)cfa + (iptr)state.cfaOffset);
	*sp = cfa;
	*pc = *(uptr*)((iptr)cfa + (iptr)state.regOffset[REGISTER_PC]);
}
