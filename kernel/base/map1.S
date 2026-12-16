/* SPDX-License-Identifier: GPL-2.0-or-later */
/*
 * Copyright (C) 2023 bmax121. All Rights Reserved.
 */

.text
.align 2
.global _paging_init
.type _paging_init, %function
/*
 * Trampoline for the kernel's paging_init() hook.
 *
 * kptools redirects paging_init() to this symbol, so on entry x29/x30/sp
 * still hold the caller's (setup_arch's) context. Save the caller's
 * callee-saved state in a fixed layout and hand the pointer to the C body.
 * start() restores that context verbatim at the very end instead of
 * guessing the compiler's stack frame offsets, which change between GCC
 * versions and otherwise corrupt setup_arch's stack on return.
 *
 * uint64_t ctx[13]:
 *   0x00 x19  0x08 x20
 *   0x10 x21  0x18 x22
 *   0x20 x23  0x28 x24
 *   0x30 x25  0x38 x26
 *   0x40 x27  0x48 x28
 *   0x50 x29  0x58 x30
 *   0x60 caller sp
 */
_paging_init:
    sub sp, sp, #0x70
    stp x19, x20, [sp, #0x00]
    stp x21, x22, [sp, #0x10]
    stp x23, x24, [sp, #0x20]
    stp x25, x26, [sp, #0x30]
    stp x27, x28, [sp, #0x40]
    stp x29, x30, [sp, #0x50]
    add x1, sp, #0x70
    str x1, [sp, #0x60]
    mov x0, sp
    bl _paging_init_body
    // Only reached if start() bailed out before its non-returning tail
    // (e.g. unresolved kallsyms). Restore the caller context and return.
    mov x10, sp
    ldp x19, x20, [x10, #0x00]
    ldp x21, x22, [x10, #0x10]
    ldp x23, x24, [x10, #0x20]
    ldp x25, x26, [x10, #0x30]
    ldp x27, x28, [x10, #0x40]
    ldp x29, x30, [x10, #0x50]
    ldr x11, [x10, #0x60]
    mov sp, x11
    ret
.size _paging_init, .-_paging_init
