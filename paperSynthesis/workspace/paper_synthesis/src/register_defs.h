#ifndef _REGISTER_DEFS_H_
#define _REGISTER_DEFS_H_

#include "xparameters.h"

// -- DEFINES --

#define IIC_BASE XPAR_AXI_IIC_0_BASEADDR
#define OV_ADDR  0x21                      // 7-bit

#define IIC_IISR   		0x020
#define IIC_SR     		0x104
#define IIC_TXFIFO 		0x108
#define IIC_RXFIFO 		0x10C
#define SR_BB      		0x04    // bus busy
#define SR_RXEMPTY 		0x40
#define SR_TXEMPTY 		0x80
#define ISR_TXERR  		0x02

#define CAM_BASE 		XPAR_CAMERA_CONTROLLER_0_S00_AXI_BASEADDR
#define CAM_THRESHOLD	0x000	// Byte offset to threshold register		(RW)
#define CAM_BRAM		0x400   // Byte offset to BRAM						(RW)
#define CAM_FRAME_C		0x004	// Byte offset to frame count				(R)
#define CAM_SYNC		0x008	// Byte offset to camera sync				(R)
#define CAM_CAPTURE		0x00C	// Byte offset to capture image				(RW)
#define CAM_CHANNEL		0x010	// Byte offset to channel select			(RW)
#define CAM_LVL_GUIDE	0x014	// Byte offset to level guide register		(RW)
#define CAM_OVERLAY		0x018	// Byte offset to overlay register			(RW)

#define OSC_BASE 		XPAR_OSCILLATOR_BANK_0_S00_AXI_BASEADDR
#define OSC_VOLUME		0x004	// Master volume, Q1.15: 0x8000 = 1.0 (reset), 0xFFFF = ~2.0	(RW)
#define OSC_WAVETABLE	0x2000	// Byte offset to wavetables				(W)
#define OSC_WAVE_SIZE	0x800	// # of bytes dedicated to each wavetable
#define OSC_ENV_A		0x020	// Byte offset to attack registers			(RW)
#define OSC_ENV_D		0x040	// Byte offset to decay registers			(RW)
#define OSC_ENV_S		0x060	// Byte offset to sustain registers			(RW)
#define OSC_ENV_R		0x080	// Byte offset to r registers				(RW)

#define NUM_COLS    	640		// VGA resolution
#define NUM_ROWS		480		//  ...


#endif // _REGISTER_DEFS_H_
