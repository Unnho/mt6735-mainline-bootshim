// SPDX-License-Identifier: MIT
/*
 * Simple "boot shim" to enable switching the boot CPU to aarch64 on MT6735
 * devices where this mechanism is not implemented in the stock bootloader.
 */

#define MTK_SIP_KERNEL_BOOT_AARCH32 0x82000200

.global _start
_start:
	ldr r0, =MTK_SIP_KERNEL_BOOT_AARCH32
	/*
	 * Address to start execution at after switching to aarch64.
	 * AARCH64_BASE defined in SConstruct.
	 */
	ldr r1, =AARCH64_BASE

	/*
	 * Issue a SMC and let TrustZone handle the rest from here.
	 * If this succeeds, the boot CPU will start executing in aarch64
	 * at the address loaded to r1 previously.
	 */
	smc #0
