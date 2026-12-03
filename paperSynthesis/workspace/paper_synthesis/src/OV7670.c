#include "OV7670.h"
#include "xiic_l.h"
#include "xil_printf.h"
#include "sleep.h"

//#define COLOR_BAR_TEST

#define IIC_IISR   0x020
#define IIC_SR     0x104
#define IIC_TXFIFO 0x108
#define IIC_RXFIFO 0x10C
#define SR_BB      0x04   // bus busy
#define SR_RXEMPTY 0x40
#define SR_TXEMPTY 0x80
#define ISR_TXERR  0x02

// Transmit n bytes to the camera, polled, with timeout. Returns 1 on success.
int sccb_tx(const u8 *d, int n) {
    // wait for bus idle
    int t = 0;
    while ((Xil_In32(IIC_BASE + IIC_SR) & SR_BB) && t++ < 5000) usleep(10);
    if (t >= 5000) { XIic_DynInit(IIC_BASE); return 0; }

    Xil_Out32(IIC_BASE + IIC_IISR, Xil_In32(IIC_BASE + IIC_IISR)); // clear flags
    Xil_Out32(IIC_BASE + IIC_TXFIFO, 0x100 | (OV_ADDR << 1));      // start + addr + W
    for (int i = 0; i < n; i++)
        Xil_Out32(IIC_BASE + IIC_TXFIFO, d[i] | (i == n - 1 ? 0x200 : 0));

    for (t = 0; t < 5000; t++) {
        u32 sr  = Xil_In32(IIC_BASE + IIC_SR);
        u32 isr = Xil_In32(IIC_BASE + IIC_IISR);
        if (isr & ISR_TXERR) { XIic_DynInit(IIC_BASE); return 0; }   // NACK
        if ((sr & SR_TXEMPTY) && !(sr & SR_BB)) return 1;            // done
        usleep(10);
    }
    XIic_DynInit(IIC_BASE);   // timeout: reset the core
    return 0;
}

void rx_flush(void) {
    while (!(Xil_In32(IIC_BASE + IIC_SR) & SR_RXEMPTY))
        (void)Xil_In32(IIC_BASE + IIC_RXFIFO);
}

// Single-byte SCCB read with timeout. Returns 1 on success.
int ov_read_to(u8 reg, u8 *out) {
	rx_flush(); // Empty the receiving FIFO
	Xil_Out32(IIC_BASE + IIC_IISR, Xil_In32(IIC_BASE + IIC_IISR));	// clear interrupt flags
    if (!sccb_tx(&reg, 1)) return 0;
    usleep(100);
    Xil_Out32(IIC_BASE + IIC_TXFIFO, 0x100 | (OV_ADDR << 1) | 1); 	// start + addr + R
    Xil_Out32(IIC_BASE + IIC_TXFIFO, 0x200 | 1);                  	// stop after 1 byte

    for (int i = 0; i < 5000; i++) {
    	// Wait for up to 50ms for a byte on the bus
        if (!(Xil_In32(IIC_BASE + IIC_SR) & SR_RXEMPTY)) {
            *out = (u8)Xil_In32(IIC_BASE + IIC_RXFIFO);

            // Wait up to 50ms for bus to go idle
            for (int j = 0; j < 5000; j++) {
            	if (!(Xil_In32(IIC_BASE + IIC_SR) & SR_BB)) {return 1;} // Success
            	usleep(10);
            }
            XIic_DynInit(IIC_BASE);	// Bus is stuck busy, so give up
            return 0;
        }
        usleep(10);
    }
    XIic_DynInit(IIC_BASE);
    return 0;
}

// Single-byte SCCB write with retries. Returns 1 on success.
int ov_write(u8 reg, u8 val) {
    u8 buf[2] = {reg, val};
    for (int attempt = 0; attempt < 5; attempt++) {
        int ok = sccb_tx(buf, 2);
        usleep(1000);
        if (ok) return 1;
        xil_printf("  retry %d: reg 0x%02x\r\n", attempt + 1, reg);
    }
    return 0;
}

// Write a register, then read it back and compare under a mask.
// mask = 0x00 skips the readback.
static int cfg(const char *msg, u8 reg, u8 val, u8 mask) {
    xil_printf("%s [0x%02x <- 0x%02x]... ", msg, reg, val);
    if (!ov_write(reg, val)) { xil_printf("WRITE FAILED\r\n"); return 0; }
    if (mask) {
        u8 rb = 0;
        usleep(20000);
        if (!ov_read_to(reg, &rb))        { xil_printf("READBACK FAILED\r\n"); return 0; }
        if ((rb & mask) != (val & mask))  { xil_printf("MISMATCH (read 0x%02x)\r\n", rb); return 0; }
    }
    xil_printf("ok\r\n");
    return 1;
}

int OV7670_init(void) {
    int st = XIic_DynInit(IIC_BASE);
    xil_printf("IIC init: %d (0 = success)\r\n", st);

    cam_ctrl->phase_init = 0;
	cam_ctrl->swap_bytes = 1;

    cfg("COM7: soft reset, restores all registers to defaults", REG_COM7, COM7_RESET, 0x00);
    usleep(100000);

    u8 pid = 0, ver = 0;
    ov_read_to(REG_PID, &pid);
    ov_read_to(REG_VER, &ver);
    xil_printf("Product ID: %02x %02x (expect 76 73)\r\n", pid, ver);
    if (pid != 0x76 || ver != 0x73) return 0;

#ifdef COLOR_BAR_TEST
    cfg("COM7: RGB + color bar", REG_COM7, COM7_RGB | COM7_CBAR, 0x00);	// Skip readback (not settled immediately)
    usleep(20000);														// Wait 20ms
    u8 rb; ov_read_to(REG_COM7, &rb);									// Verify result
    xil_printf("COM7 readback: 0x%02x\r\n", rb);						//  ...
    cfg("COM15: RGB565, full range", REG_COM15, COM15_RGB565 | COM15_R00FF, 0xFF);
    cfg("CLKRC", REG_CLKRC, 0x01, 0xFF);

    static const u8 cm_rgb[6] = {0xB3, 0xB3, 0x00, 0x3D, 0xA7, 0xE4};
    for (int i = 0; i < 6; i++) {
    	cfg("CMATRIX", REG_CMATRIX_BASE + i, cm_rgb[i], 0x00);
    	usleep(20000);
    	ov_read_to(REG_CMATRIX_BASE + i, &rb);
    	xil_printf("...readback: 0x%02x\r\n", rb);
    }
    cfg("CMATRIX sign", REG_CMATRIX_SIGN, 0x9E, 0xFF);

    cfg("RGB444: off", REG_RGB444, 0x00, 0xFF);
    cfg("COM17: DSP color bar", REG_COM17, COM17_CBAR, 0xFF);
    cfg("COM8: disable AGC, AEC, and AWB", REG_COM8, COM8_FASTAEC | COM8_AECSTEP | COM8_BFILT, 0xFF);
    cfg("BLUE: somethin", REG_BLUE, 0x40, 0xFF);
    cfg("RED: somethin", REG_RED, 0x40, 0xFF);
    xil_printf("Color bars on, normal config skipped\r\n");
    return 1;
#endif

//    cfg("COM7:\tRGB output format", REG_COM7, COM7_RGB, 0xFF);
//    cfg("COM15:\tRGB565, output range 00-FF", REG_COM15, COM15_RGB565 | COM15_R00FF, 0xFF);
//    cfg("RGB444:\tDisable RGB444", REG_RGB444, 0x00, 0xFF);
//    cfg("CLKRC:\tclock prescaler (PCLK = XCLK / (1+1))", REG_CLKRC, 0x01, 0xFF);

//    cfg("TSLB:\tYUV byte order (verify empirically)", REG_TSLB, TSLB_YLAST, 0xFF);
//    cfg("COM13:\tgamma on, UV saturation auto adjust", REG_COM13, COM13_GAMMA | COM13_UVSAT, 0xFF);
//    cfg("COM3: enable byte swap", REG_COM3, COM3_SWAP, 0xFF);
//    cfg("AEW: setting upper limit to 0xA5" , REG_AEW, 0xA5, 0xFF);
//    cfg("AEB: setting lower limit to 0x90", REG_AEB, 0x90, 0xFF);
//	cfg("VPT: something something to 0xF6" , REG_VPT, 0xF6, 0xFF);
//    cfg("COM10: supress PCLK when HREF low", REG_COM10, COM10_PCLK_HB, 0xFF);

    ov_write(REG_COM7, COM7_RGB);   usleep(20000);   // absolute write, then settle
    ov_write(REG_CLKRC, 0x03);
    sleep(5);
    xil_printf("More stuff\r\n");
    ov_write(REG_COM10, 0x00);
    ov_write(REG_RGB444, 0x00);
    ov_write(REG_COM1, 0x00);
    ov_write(REG_COM15, COM15_RGB565 | COM15_R00FF);
//    ov_write(REG_COM9, 0x38);
//    ov_write(0x4F, 0xB3); ov_write(0x50, 0xB3); ov_write(0x51, 0x00);
//    ov_write(0x52, 0x3D); ov_write(0x53, 0xA7); ov_write(0x54, 0xE4);
//    ov_write(REG_CMATRIX_SIGN, 0x9E);
//    ov_write(REG_COM13, COM13_GAMMA | COM13_UVSAT);
    sleep(5);
    xil_printf("OV7670 configured.\r\n");
    return 1;
}
