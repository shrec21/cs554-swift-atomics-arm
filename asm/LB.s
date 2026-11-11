	.section	__TEXT,__text,regular,pure_instructions
	.build_version macos, 15, 0	sdk_version 26, 2
	.private_extern	_$s2LB7thread1ySi15Synchronization6AtomicVySiG_AFtF
	.globl	_$s2LB7thread1ySi15Synchronization6AtomicVySiG_AFtF
	.p2align	2
_$s2LB7thread1ySi15Synchronization6AtomicVySiG_AFtF:
	ldr	x0, [x0]
	mov	w8, #1
	str	x8, [x1]
	ret

	.private_extern	_$s2LB7thread2ySi15Synchronization6AtomicVySiG_AFtF
	.globl	_$s2LB7thread2ySi15Synchronization6AtomicVySiG_AFtF
	.p2align	2
_$s2LB7thread2ySi15Synchronization6AtomicVySiG_AFtF:
	ldr	x8, [x1]
	mov	w9, #1
	str	x9, [x0]
	mov	x0, x8
	ret

	.private_extern	__swift_FORCE_LOAD_$_swift_Builtin_float_$_LB
	.section	__DATA,__const
	.globl	__swift_FORCE_LOAD_$_swift_Builtin_float_$_LB
	.weak_definition	__swift_FORCE_LOAD_$_swift_Builtin_float_$_LB
	.p2align	3, 0x0
__swift_FORCE_LOAD_$_swift_Builtin_float_$_LB:
	.quad	__swift_FORCE_LOAD_$_swift_Builtin_float

	.private_extern	___swift_reflection_version
	.section	__TEXT,__const
	.globl	___swift_reflection_version
	.weak_definition	___swift_reflection_version
	.p2align	1, 0x0
___swift_reflection_version:
	.short	3

	.no_dead_strip	___swift_reflection_version
	.no_dead_strip	__swift_FORCE_LOAD_$_swift_Builtin_float_$_LB
	.linker_option "-lswiftSynchronization"
	.linker_option "-lswiftCore"
	.linker_option "-lswiftDarwin"
	.linker_option "-lswift_DarwinFoundation2"
	.linker_option "-lswift_DarwinFoundation1"
	.linker_option "-lswift_DarwinFoundation3"
	.linker_option "-lswift_Builtin_float"
	.linker_option "-lswift_Concurrency"
	.linker_option "-lswift_StringProcessing"
	.linker_option "-lobjc"
	.section	__DATA,__objc_imageinfo,regular,no_dead_strip
L_OBJC_IMAGE_INFO:
	.long	0
	.long	100796224

	.weak_reference __swift_FORCE_LOAD_$_swift_Builtin_float
.subsections_via_symbols
