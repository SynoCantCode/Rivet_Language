// what each RISC-V word means, shown when you hover over it in a .s file
// each entry: [how it is written, what it does]
// covers RV32 I M F D, the common pseudo instructions, the registers and the assembler words

const instructions = {
    // math between two registers
    add: ["add rd, rs1, rs2", "ADD: rd = rs1 + rs2"],
    sub: ["sub rd, rs1, rs2", "SUBtract: rd = rs1 - rs2"],
    and: ["and rd, rs1, rs2", "AND: rd = the bits on in both rs1 and rs2"],
    or: ["or rd, rs1, rs2", "OR: rd = the bits on in rs1 or rs2"],
    xor: ["xor rd, rs1, rs2", "eXclusive OR: rd = the bits on in exactly one of rs1 and rs2"],
    sll: ["sll rd, rs1, rs2", "Shift Left Logical: rd = rs1 moved left by rs2 bits (zeros come in)"],
    srl: ["srl rd, rs1, rs2", "Shift Right Logical: rd = rs1 moved right by rs2 bits (zeros come in, for unsigned)"],
    sra: ["sra rd, rs1, rs2", "Shift Right Arithmetic: rd = rs1 moved right by rs2 bits (the sign bit is copied in, for signed)"],
    slt: ["slt rd, rs1, rs2", "Set Less Than: rd = 1 if rs1 < rs2 (signed) else 0"],
    sltu: ["sltu rd, rs1, rs2", "Set Less Than Unsigned: rd = 1 if rs1 < rs2 (unsigned) else 0"],

    // math with a number written in the instruction
    addi: ["addi rd, rs1, imm", "ADD Immediate: rd = rs1 + imm (imm is -2048 to 2047)"],
    andi: ["andi rd, rs1, imm", "AND Immediate: rd = rs1 AND imm"],
    ori: ["ori rd, rs1, imm", "OR Immediate: rd = rs1 OR imm"],
    xori: ["xori rd, rs1, imm", "XOR Immediate: rd = rs1 XOR imm"],
    slli: ["slli rd, rs1, n", "Shift Left Logical Immediate: rd = rs1 moved left n bits"],
    srli: ["srli rd, rs1, n", "Shift Right Logical Immediate: rd = rs1 moved right n bits (zeros come in)"],
    srai: ["srai rd, rs1, n", "Shift Right Arithmetic Immediate: rd = rs1 moved right n bits (sign bit copied in)"],
    slti: ["slti rd, rs1, imm", "Set Less Than Immediate: rd = 1 if rs1 < imm (signed) else 0"],
    sltiu: ["sltiu rd, rs1, imm", "Set Less Than Immediate Unsigned: rd = 1 if rs1 < imm (unsigned) else 0"],
    lui: ["lui rd, imm", "Load Upper Immediate: rd = imm moved to the top 20 bits, bottom 12 bits are 0"],
    auipc: ["auipc rd, imm", "Add Upper Immediate to PC: rd = this instruction's address + (imm in the top 20 bits)"],

    // loads: memory into a register
    lb: ["lb rd, offset(rs1)", "Load Byte: rd = the 1 byte at rs1 + offset, sign extended"],
    lbu: ["lbu rd, offset(rs1)", "Load Byte Unsigned: rd = the 1 byte at rs1 + offset, top bits zero"],
    lh: ["lh rd, offset(rs1)", "Load Half: rd = the 2 bytes at rs1 + offset, sign extended"],
    lhu: ["lhu rd, offset(rs1)", "Load Half Unsigned: rd = the 2 bytes at rs1 + offset, top bits zero"],
    lw: ["lw rd, offset(rs1)", "Load Word: rd = the 4 bytes at rs1 + offset"],

    // stores: a register into memory
    sb: ["sb rs2, offset(rs1)", "Store Byte: the low 1 byte of rs2 goes to rs1 + offset"],
    sh: ["sh rs2, offset(rs1)", "Store Half: the low 2 bytes of rs2 go to rs1 + offset"],
    sw: ["sw rs2, offset(rs1)", "Store Word: all 4 bytes of rs2 go to rs1 + offset"],

    // branches: jump to a label if the test is true
    beq: ["beq rs1, rs2, label", "Branch if EQual: go to label if rs1 == rs2"],
    bne: ["bne rs1, rs2, label", "Branch if Not Equal: go to label if rs1 != rs2"],
    blt: ["blt rs1, rs2, label", "Branch if Less Than: go to label if rs1 < rs2 (signed)"],
    bge: ["bge rs1, rs2, label", "Branch if Greater or Equal: go to label if rs1 >= rs2 (signed)"],
    bltu: ["bltu rs1, rs2, label", "Branch if Less Than Unsigned: go to label if rs1 < rs2 (unsigned)"],
    bgeu: ["bgeu rs1, rs2, label", "Branch if Greater or Equal Unsigned: go to label if rs1 >= rs2 (unsigned)"],

    // jumps
    jal: ["jal rd, label", "Jump And Link: rd = the next instruction's address, then go to label"],
    jalr: ["jalr rd, offset(rs1)", "Jump And Link Register: rd = the next instruction's address, then go to rs1 + offset"],

    // multiply and divide (M)
    mul: ["mul rd, rs1, rs2", "MULtiply: rd = the low 32 bits of rs1 * rs2"],
    mulh: ["mulh rd, rs1, rs2", "MULtiply High: rd = the top 32 bits of rs1 * rs2 (both signed)"],
    mulhu: ["mulhu rd, rs1, rs2", "MULtiply High Unsigned: rd = the top 32 bits of rs1 * rs2 (both unsigned)"],
    mulhsu: ["mulhsu rd, rs1, rs2", "MULtiply High Signed Unsigned: top 32 bits of rs1 (signed) * rs2 (unsigned)"],
    div: ["div rd, rs1, rs2", "DIVide: rd = rs1 / rs2 (signed, rounds toward zero)"],
    divu: ["divu rd, rs1, rs2", "DIVide Unsigned: rd = rs1 / rs2 (unsigned)"],
    rem: ["rem rd, rs1, rs2", "REMainder: rd = what is left over from rs1 / rs2 (signed)"],
    remu: ["remu rd, rs1, rs2", "REMainder Unsigned: rd = what is left over from rs1 / rs2 (unsigned)"],

    // system
    ecall: ["ecall", "Environment CALL: ask the system (the OS) to do something"],
    ebreak: ["ebreak", "Environment BREAK: stop here for the debugger"],
    fence: ["fence", "FENCE: finish the memory reads and writes before this one before starting the ones after"],
    csrrw: ["csrrw rd, csr, rs1", "CSR Read and Write: rd = the csr, then csr = rs1"],
    csrrs: ["csrrs rd, csr, rs1", "CSR Read and Set: rd = the csr, then turn on the csr bits that are on in rs1"],
    csrrc: ["csrrc rd, csr, rs1", "CSR Read and Clear: rd = the csr, then turn off the csr bits that are on in rs1"],
    csrr: ["csrr rd, csr", "CSR Read (pseudo): rd = the control register csr"],
    csrw: ["csrw csr, rs1", "CSR Write (pseudo): csr = rs1"],
    csrs: ["csrs csr, rs1", "CSR Set (pseudo): turn on the csr bits that are on in rs1"],
    csrc: ["csrc csr, rs1", "CSR Clear (pseudo): turn off the csr bits that are on in rs1"],
    mret: ["mret", "Machine RETurn: go back from an interrupt or trap to where it happened"],
    wfi: ["wfi", "Wait For Interrupt: sleep until an interrupt comes"],

    // pseudo instructions: the assembler turns these into real ones
    li: ["li rd, number", "Load Immediate (pseudo): rd = any 32 bit number (becomes lui + addi if big)"],
    la: ["la rd, label", "Load Address (pseudo): rd = the address of label"],
    mv: ["mv rd, rs", "MoVe (pseudo): rd = rs (really addi rd, rs, 0)"],
    not: ["not rd, rs", "NOT (pseudo): rd = rs with every bit flipped (really xori rd, rs, -1)"],
    neg: ["neg rd, rs", "NEGate (pseudo): rd = 0 - rs"],
    nop: ["nop", "No OPeration (pseudo): does nothing (really addi x0, x0, 0)"],
    j: ["j label", "Jump (pseudo): go to label (really jal x0, label)"],
    jr: ["jr rs", "Jump Register (pseudo): go to the address in rs"],
    call: ["call label", "CALL (pseudo): ra = the next instruction's address, then go to label"],
    tail: ["tail label", "TAIL call (pseudo): go to label without changing ra, so its ret goes back to your caller"],
    ret: ["ret", "RETurn (pseudo): go back to the address in ra (really jalr x0, 0(ra))"],
    beqz: ["beqz rs, label", "Branch if EQual to Zero (pseudo): go to label if rs == 0"],
    bnez: ["bnez rs, label", "Branch if Not Equal to Zero (pseudo): go to label if rs != 0"],
    bltz: ["bltz rs, label", "Branch if Less Than Zero (pseudo): go to label if rs < 0"],
    bgez: ["bgez rs, label", "Branch if Greater or Equal to Zero (pseudo): go to label if rs >= 0"],
    blez: ["blez rs, label", "Branch if Less or Equal to Zero (pseudo): go to label if rs <= 0"],
    bgtz: ["bgtz rs, label", "Branch if Greater Than Zero (pseudo): go to label if rs > 0"],
    bgt: ["bgt rs1, rs2, label", "Branch if Greater Than (pseudo): go to label if rs1 > rs2 (signed)"],
    ble: ["ble rs1, rs2, label", "Branch if Less or Equal (pseudo): go to label if rs1 <= rs2 (signed)"],
    bgtu: ["bgtu rs1, rs2, label", "Branch if Greater Than Unsigned (pseudo): go to label if rs1 > rs2 (unsigned)"],
    bleu: ["bleu rs1, rs2, label", "Branch if Less or Equal Unsigned (pseudo): go to label if rs1 <= rs2 (unsigned)"],
    seqz: ["seqz rd, rs", "Set if EQual to Zero (pseudo): rd = 1 if rs == 0 else 0"],
    snez: ["snez rd, rs", "Set if Not Equal to Zero (pseudo): rd = 1 if rs != 0 else 0"],
    sltz: ["sltz rd, rs", "Set if Less Than Zero (pseudo): rd = 1 if rs < 0 else 0"],
    sgtz: ["sgtz rd, rs", "Set if Greater Than Zero (pseudo): rd = 1 if rs > 0 else 0"],

    // floats (F) and doubles (D): .s is the float version, .d is the double version
    flw: ["flw fd, offset(rs1)", "Float Load Word: fd = the 4 byte float at rs1 + offset"],
    fsw: ["fsw fs2, offset(rs1)", "Float Store Word: the float in fs2 goes to rs1 + offset"],
    fld: ["fld fd, offset(rs1)", "Float Load Double: fd = the 8 byte double at rs1 + offset"],
    fsd: ["fsd fs2, offset(rs1)", "Float Store Double: the double in fs2 goes to rs1 + offset"],
    "fadd.s": ["fadd.s fd, fs1, fs2", "Float ADD: fd = fs1 + fs2"],
    "fsub.s": ["fsub.s fd, fs1, fs2", "Float SUBtract: fd = fs1 - fs2"],
    "fmul.s": ["fmul.s fd, fs1, fs2", "Float MULtiply: fd = fs1 * fs2"],
    "fdiv.s": ["fdiv.s fd, fs1, fs2", "Float DIVide: fd = fs1 / fs2"],
    "fsqrt.s": ["fsqrt.s fd, fs1", "Float SQuare RooT: fd = the square root of fs1"],
    "fmin.s": ["fmin.s fd, fs1, fs2", "Float MINimum: fd = the smaller of fs1 and fs2"],
    "fmax.s": ["fmax.s fd, fs1, fs2", "Float MAXimum: fd = the bigger of fs1 and fs2"],
    "fmadd.s": ["fmadd.s fd, fs1, fs2, fs3", "Float Multiply ADD: fd = fs1 * fs2 + fs3 in one step"],
    "fmsub.s": ["fmsub.s fd, fs1, fs2, fs3", "Float Multiply SUBtract: fd = fs1 * fs2 - fs3 in one step"],
    "fneg.s": ["fneg.s fd, fs", "Float NEGate (pseudo): fd = -fs"],
    "fabs.s": ["fabs.s fd, fs", "Float ABSolute (pseudo): fd = fs without its minus sign"],
    "fmv.s": ["fmv.s fd, fs", "Float MoVe (pseudo): fd = fs"],
    "feq.s": ["feq.s rd, fs1, fs2", "Float EQual: rd = 1 if fs1 == fs2 else 0 (answer in a whole number register)"],
    "flt.s": ["flt.s rd, fs1, fs2", "Float Less Than: rd = 1 if fs1 < fs2 else 0"],
    "fle.s": ["fle.s rd, fs1, fs2", "Float Less or Equal: rd = 1 if fs1 <= fs2 else 0"],
    "fcvt.w.s": ["fcvt.w.s rd, fs, rtz", "Float ConVerT Word from Single: rd = fs as a whole number (rtz = drop the decimals)"],
    "fcvt.wu.s": ["fcvt.wu.s rd, fs, rtz", "Float ConVerT Word Unsigned from Single: rd = fs as an unsigned whole number"],
    "fcvt.s.w": ["fcvt.s.w fd, rs", "Float ConVerT Single from Word: fd = the whole number rs as a float"],
    "fcvt.s.wu": ["fcvt.s.wu fd, rs", "Float ConVerT Single from Word Unsigned: fd = the unsigned number rs as a float"],
    "fmv.x.w": ["fmv.x.w rd, fs", "Float MoVe to X from Word: rd = the raw bits of the float fs (no converting)"],
    "fmv.w.x": ["fmv.w.x fd, rs", "Float MoVe to Word from X: fd = the raw bits of rs (no converting)"],
    "fadd.d": ["fadd.d fd, fs1, fs2", "Float ADD Double: fd = fs1 + fs2"],
    "fsub.d": ["fsub.d fd, fs1, fs2", "Float SUBtract Double: fd = fs1 - fs2"],
    "fmul.d": ["fmul.d fd, fs1, fs2", "Float MULtiply Double: fd = fs1 * fs2"],
    "fdiv.d": ["fdiv.d fd, fs1, fs2", "Float DIVide Double: fd = fs1 / fs2"],
    "fsqrt.d": ["fsqrt.d fd, fs1", "Float SQuare RooT Double: fd = the square root of fs1"],
    "fneg.d": ["fneg.d fd, fs", "Float NEGate Double (pseudo): fd = -fs"],
    "fabs.d": ["fabs.d fd, fs", "Float ABSolute Double (pseudo): fd = fs without its minus sign"],
    "fmv.d": ["fmv.d fd, fs", "Float MoVe Double (pseudo): fd = fs"],
    "feq.d": ["feq.d rd, fs1, fs2", "Float EQual Double: rd = 1 if fs1 == fs2 else 0"],
    "flt.d": ["flt.d rd, fs1, fs2", "Float Less Than Double: rd = 1 if fs1 < fs2 else 0"],
    "fle.d": ["fle.d rd, fs1, fs2", "Float Less or Equal Double: rd = 1 if fs1 <= fs2 else 0"],
    "fcvt.w.d": ["fcvt.w.d rd, fs, rtz", "Float ConVerT Word from Double: rd = fs as a whole number (rtz = drop the decimals)"],
    "fcvt.d.w": ["fcvt.d.w fd, rs", "Float ConVerT Double from Word: fd = the whole number rs as a double"],
    "fcvt.s.d": ["fcvt.s.d fd, fs", "Float ConVerT Single from Double: fd = the double fs as a float"],
    "fcvt.d.s": ["fcvt.d.s fd, fs", "Float ConVerT Double from Single: fd = the float fs as a double"],
};

// the 32 whole number registers by their x number and their job name
const registers = {
    zero: ["x0", "always 0, writes to it are thrown away"],
    ra: ["x1", "Return Address: where ret goes back to. Leave as found (save it if you call something)"],
    sp: ["x2", "Stack Pointer: the bottom of the stack. Leave as found"],
    gp: ["x3", "Global Pointer: leave alone"],
    tp: ["x4", "Thread Pointer: leave alone"],
};
for (let i = 0; i <= 2; i++) registers["t" + i] = ["x" + (5 + i), "Temporary " + i + ": free to change"];
for (let i = 3; i <= 6; i++) registers["t" + i] = ["x" + (25 + i), "Temporary " + i + ": free to change"];
registers.s0 = ["x8", "Saved 0: leave as found (save and put back if you use it)"];
registers.s1 = ["x9", "Saved 1: leave as found (save and put back if you use it)"];
for (let i = 2; i <= 11; i++) registers["s" + i] = ["x" + (16 + i), "Saved " + i + ": leave as found (save and put back if you use it)"];
registers.a0 = ["x10", "Argument 0: the first input, and the answer going back. Free to change"];
registers.a1 = ["x11", "Argument 1: the second input (and the top half of a long answer). Free to change"];
for (let i = 2; i <= 7; i++) registers["a" + i] = ["x" + (10 + i), "Argument " + i + ": input number " + (i + 1) + ". Free to change"];
// the x names point at the same registers
for (const name of Object.keys(registers)) {
    const x = registers[name][0];
    if (!registers[x]) registers[x] = [name, registers[name][1]];
}
registers.fp = ["x8", "Frame Pointer: another name for s0. Leave as found"];

// the 32 float registers
for (let i = 0; i <= 7; i++) registers["ft" + i] = ["f" + i, "Float Temporary " + i + ": free to change"];
registers.fs0 = ["f8", "Float Saved 0: leave as found"];
registers.fs1 = ["f9", "Float Saved 1: leave as found"];
registers.fa0 = ["f10", "Float Argument 0: the first float input, and a float answer going back. Free to change"];
for (let i = 1; i <= 7; i++) registers["fa" + i] = ["f" + (10 + i), "Float Argument " + i + ": float input number " + (i + 1) + ". Free to change"];
for (let i = 2; i <= 11; i++) registers["fs" + i] = ["f" + (16 + i), "Float Saved " + i + ": leave as found"];
for (let i = 8; i <= 11; i++) registers["ft" + i] = ["f" + (20 + i), "Float Temporary " + i + ": free to change"];
// the f names point at the same float registers
for (const name of Object.keys(registers)) {
    const f = registers[name][0];
    if (f.startsWith("f") && !registers[f]) registers[f] = [name, registers[name][1]];
}

// the assembler's own words that start with a dot
const directives = {
    ".text": "the code part: instructions go here",
    ".data": "the part for variables that start with a value",
    ".rodata": "Read Only data: numbers and text that never change",
    ".bss": "the part for variables that start at zero (takes no room in the file)",
    ".section": "put what follows into the named part",
    ".globl": "GLOBaL: let other files see this label (the linker connects them)",
    ".global": "same as .globl: let other files see this label",
    ".word": "put 4 byte numbers here",
    ".half": "put 2 byte numbers here",
    ".byte": "put 1 byte numbers here",
    ".float": "put a 4 byte float here",
    ".double": "put an 8 byte double here",
    ".ascii": "put this text here, with no zero at the end",
    ".asciz": "put this text here, with a zero byte at the end",
    ".string": "same as .asciz: text with a zero byte at the end",
    ".align": "move forward until the address is a multiple of 2 to the power of n",
    ".balign": "move forward until the address is a multiple of n bytes",
    ".space": "leave n bytes of room here",
    ".zero": "put n zero bytes here",
    ".equ": "give a name to a number: .equ NAME, value",
    ".set": "give a name to a number: .set NAME, value",
};

module.exports = { instructions, registers, directives };
