#include "OV7670.h"
#include "stdio.h"
#include "xil_types.h"
#include "xiic_l.h"
#include "xparameters.h"
#include "sleep.h"

#define COLOR_BAR_TEST

u8 ov_read(u8 reg) {
    u8 v;
    XIic_Send(IIC_BASE, OV_ADDR, &reg, 1, XIIC_STOP);   // SCCB needs a stop here
    XIic_Recv(IIC_BASE, OV_ADDR, &v, 1, XIIC_STOP);
    return v;
}

static int ov_write_chk(u8 reg, u8 val) {
    u8 buf[2] = {reg, val};
    int n = XIic_Send(IIC_BASE, OV_ADDR, buf, 2, XIIC_STOP);
    if (n != 2) xil_printf("SCCB write 0x%02x failed (%d)\r\n", reg, n);
    return n == 2;
}

int OV7670_init(void) {
    xil_printf("Resetting registers...\r\n");
    ov_write_chk(REG_COM7, COM7_RESET);
    usleep(100000);

    u8 pid = ov_read(REG_PID), ver = ov_read(REG_VER);
    xil_printf("ID: %02x %02x (expect 76 73)\r\n", pid, ver);
    if (pid != 0x76 || ver != 0x73) return 0;

#ifdef COLOR_BAR_TEST
    ov_write_chk(REG_COM7, COM7_YUV | 0x02);
    ov_write_chk(REG_COM17, COM17_CBAR);
    sleep(3);
    ov_write_chk(REG_COM17, 0x00);
#endif

    ov_write_chk(REG_COM7, COM7_YUV);
    ov_write_chk(REG_CLKRC, 0x01);
    ov_write_chk(REG_TSLB, TSLB_YLAST);   // may need verification/testing
    ov_write_chk(REG_COM13, COM13_GAMMA | COM13_UVSAT);
    ov_write_chk(REG_COM15, COM15_R00FF);
    return 1;
}
