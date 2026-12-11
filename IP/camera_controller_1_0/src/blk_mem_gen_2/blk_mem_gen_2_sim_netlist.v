// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
// Date        : Fri Dec 11 02:05:38 2026
// Host        : DESKTOP-PJ8AA1C running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               x:/Xilinx/VivadoProjects/final-project/IP/camera_controller_1_0/src/blk_mem_gen_2/blk_mem_gen_2_sim_netlist.v
// Design      : blk_mem_gen_2
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7s50csga324-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "blk_mem_gen_2,blk_mem_gen_v8_4_5,{}" *) (* downgradeipidentifiedwarnings = "yes" *) (* x_core_info = "blk_mem_gen_v8_4_5,Vivado 2022.2" *) 
(* NotValidForBitStream *)
module blk_mem_gen_2
   (clka,
    ena,
    wea,
    addra,
    dina,
    clkb,
    enb,
    addrb,
    doutb);
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA CLK" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTA, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE OTHER, READ_LATENCY 1" *) input clka;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA EN" *) input ena;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA WE" *) input [0:0]wea;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA ADDR" *) input [11:0]addra;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DIN" *) input [8:0]dina;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB CLK" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTB, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE OTHER, READ_LATENCY 1" *) input clkb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB EN" *) input enb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB ADDR" *) input [11:0]addrb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DOUT" *) output [8:0]doutb;

  wire [11:0]addra;
  wire [11:0]addrb;
  wire clka;
  wire clkb;
  wire [8:0]dina;
  wire [8:0]doutb;
  wire ena;
  wire enb;
  wire [0:0]wea;
  wire NLW_U0_dbiterr_UNCONNECTED;
  wire NLW_U0_rsta_busy_UNCONNECTED;
  wire NLW_U0_rstb_busy_UNCONNECTED;
  wire NLW_U0_s_axi_arready_UNCONNECTED;
  wire NLW_U0_s_axi_awready_UNCONNECTED;
  wire NLW_U0_s_axi_bvalid_UNCONNECTED;
  wire NLW_U0_s_axi_dbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_rlast_UNCONNECTED;
  wire NLW_U0_s_axi_rvalid_UNCONNECTED;
  wire NLW_U0_s_axi_sbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_wready_UNCONNECTED;
  wire NLW_U0_sbiterr_UNCONNECTED;
  wire [8:0]NLW_U0_douta_UNCONNECTED;
  wire [11:0]NLW_U0_rdaddrecc_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_bid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_bresp_UNCONNECTED;
  wire [11:0]NLW_U0_s_axi_rdaddrecc_UNCONNECTED;
  wire [8:0]NLW_U0_s_axi_rdata_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_rid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_rresp_UNCONNECTED;

  (* C_ADDRA_WIDTH = "12" *) 
  (* C_ADDRB_WIDTH = "12" *) 
  (* C_ALGORITHM = "1" *) 
  (* C_AXI_ID_WIDTH = "4" *) 
  (* C_AXI_SLAVE_TYPE = "0" *) 
  (* C_AXI_TYPE = "1" *) 
  (* C_BYTE_SIZE = "9" *) 
  (* C_COMMON_CLK = "0" *) 
  (* C_COUNT_18K_BRAM = "0" *) 
  (* C_COUNT_36K_BRAM = "1" *) 
  (* C_CTRL_ECC_ALGO = "NONE" *) 
  (* C_DEFAULT_DATA = "0" *) 
  (* C_DISABLE_WARN_BHV_COLL = "0" *) 
  (* C_DISABLE_WARN_BHV_RANGE = "0" *) 
  (* C_ELABORATION_DIR = "./" *) 
  (* C_ENABLE_32BIT_ADDRESS = "0" *) 
  (* C_EN_DEEPSLEEP_PIN = "0" *) 
  (* C_EN_ECC_PIPE = "0" *) 
  (* C_EN_RDADDRA_CHG = "0" *) 
  (* C_EN_RDADDRB_CHG = "0" *) 
  (* C_EN_SAFETY_CKT = "0" *) 
  (* C_EN_SHUTDOWN_PIN = "0" *) 
  (* C_EN_SLEEP_PIN = "0" *) 
  (* C_EST_POWER_SUMMARY = "Estimated Power for IP     :     4.589149 mW" *) 
  (* C_FAMILY = "spartan7" *) 
  (* C_HAS_AXI_ID = "0" *) 
  (* C_HAS_ENA = "1" *) 
  (* C_HAS_ENB = "1" *) 
  (* C_HAS_INJECTERR = "0" *) 
  (* C_HAS_MEM_OUTPUT_REGS_A = "0" *) 
  (* C_HAS_MEM_OUTPUT_REGS_B = "0" *) 
  (* C_HAS_MUX_OUTPUT_REGS_A = "0" *) 
  (* C_HAS_MUX_OUTPUT_REGS_B = "0" *) 
  (* C_HAS_REGCEA = "0" *) 
  (* C_HAS_REGCEB = "0" *) 
  (* C_HAS_RSTA = "0" *) 
  (* C_HAS_RSTB = "0" *) 
  (* C_HAS_SOFTECC_INPUT_REGS_A = "0" *) 
  (* C_HAS_SOFTECC_OUTPUT_REGS_B = "0" *) 
  (* C_INITA_VAL = "0" *) 
  (* C_INITB_VAL = "0" *) 
  (* C_INIT_FILE = "blk_mem_gen_2.mem" *) 
  (* C_INIT_FILE_NAME = "no_coe_file_loaded" *) 
  (* C_INTERFACE_TYPE = "0" *) 
  (* C_LOAD_INIT_FILE = "0" *) 
  (* C_MEM_TYPE = "1" *) 
  (* C_MUX_PIPELINE_STAGES = "0" *) 
  (* C_PRIM_TYPE = "1" *) 
  (* C_READ_DEPTH_A = "2560" *) 
  (* C_READ_DEPTH_B = "2560" *) 
  (* C_READ_LATENCY_A = "1" *) 
  (* C_READ_LATENCY_B = "1" *) 
  (* C_READ_WIDTH_A = "9" *) 
  (* C_READ_WIDTH_B = "9" *) 
  (* C_RSTRAM_A = "0" *) 
  (* C_RSTRAM_B = "0" *) 
  (* C_RST_PRIORITY_A = "CE" *) 
  (* C_RST_PRIORITY_B = "CE" *) 
  (* C_SIM_COLLISION_CHECK = "ALL" *) 
  (* C_USE_BRAM_BLOCK = "0" *) 
  (* C_USE_BYTE_WEA = "0" *) 
  (* C_USE_BYTE_WEB = "0" *) 
  (* C_USE_DEFAULT_DATA = "0" *) 
  (* C_USE_ECC = "0" *) 
  (* C_USE_SOFTECC = "0" *) 
  (* C_USE_URAM = "0" *) 
  (* C_WEA_WIDTH = "1" *) 
  (* C_WEB_WIDTH = "1" *) 
  (* C_WRITE_DEPTH_A = "2560" *) 
  (* C_WRITE_DEPTH_B = "2560" *) 
  (* C_WRITE_MODE_A = "NO_CHANGE" *) 
  (* C_WRITE_MODE_B = "WRITE_FIRST" *) 
  (* C_WRITE_WIDTH_A = "9" *) 
  (* C_WRITE_WIDTH_B = "9" *) 
  (* C_XDEVICEFAMILY = "spartan7" *) 
  (* downgradeipidentifiedwarnings = "yes" *) 
  (* is_du_within_envelope = "true" *) 
  blk_mem_gen_2_blk_mem_gen_v8_4_5 U0
       (.addra(addra),
        .addrb(addrb),
        .clka(clka),
        .clkb(clkb),
        .dbiterr(NLW_U0_dbiterr_UNCONNECTED),
        .deepsleep(1'b0),
        .dina(dina),
        .dinb({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .douta(NLW_U0_douta_UNCONNECTED[8:0]),
        .doutb(doutb),
        .eccpipece(1'b0),
        .ena(ena),
        .enb(enb),
        .injectdbiterr(1'b0),
        .injectsbiterr(1'b0),
        .rdaddrecc(NLW_U0_rdaddrecc_UNCONNECTED[11:0]),
        .regcea(1'b0),
        .regceb(1'b0),
        .rsta(1'b0),
        .rsta_busy(NLW_U0_rsta_busy_UNCONNECTED),
        .rstb(1'b0),
        .rstb_busy(NLW_U0_rstb_busy_UNCONNECTED),
        .s_aclk(1'b0),
        .s_aresetn(1'b0),
        .s_axi_araddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arburst({1'b0,1'b0}),
        .s_axi_arid({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arready(NLW_U0_s_axi_arready_UNCONNECTED),
        .s_axi_arsize({1'b0,1'b0,1'b0}),
        .s_axi_arvalid(1'b0),
        .s_axi_awaddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awburst({1'b0,1'b0}),
        .s_axi_awid({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awready(NLW_U0_s_axi_awready_UNCONNECTED),
        .s_axi_awsize({1'b0,1'b0,1'b0}),
        .s_axi_awvalid(1'b0),
        .s_axi_bid(NLW_U0_s_axi_bid_UNCONNECTED[3:0]),
        .s_axi_bready(1'b0),
        .s_axi_bresp(NLW_U0_s_axi_bresp_UNCONNECTED[1:0]),
        .s_axi_bvalid(NLW_U0_s_axi_bvalid_UNCONNECTED),
        .s_axi_dbiterr(NLW_U0_s_axi_dbiterr_UNCONNECTED),
        .s_axi_injectdbiterr(1'b0),
        .s_axi_injectsbiterr(1'b0),
        .s_axi_rdaddrecc(NLW_U0_s_axi_rdaddrecc_UNCONNECTED[11:0]),
        .s_axi_rdata(NLW_U0_s_axi_rdata_UNCONNECTED[8:0]),
        .s_axi_rid(NLW_U0_s_axi_rid_UNCONNECTED[3:0]),
        .s_axi_rlast(NLW_U0_s_axi_rlast_UNCONNECTED),
        .s_axi_rready(1'b0),
        .s_axi_rresp(NLW_U0_s_axi_rresp_UNCONNECTED[1:0]),
        .s_axi_rvalid(NLW_U0_s_axi_rvalid_UNCONNECTED),
        .s_axi_sbiterr(NLW_U0_s_axi_sbiterr_UNCONNECTED),
        .s_axi_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_wlast(1'b0),
        .s_axi_wready(NLW_U0_s_axi_wready_UNCONNECTED),
        .s_axi_wstrb(1'b0),
        .s_axi_wvalid(1'b0),
        .sbiterr(NLW_U0_sbiterr_UNCONNECTED),
        .shutdown(1'b0),
        .sleep(1'b0),
        .wea(wea),
        .web(1'b0));
endmodule
`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "XILINX"
`pragma protect encrypt_agent_info = "Xilinx Encryption Tool 2022.2"
`pragma protect key_keyowner="Synopsys", key_keyname="SNPS-VCS-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
VHPlDkoDlWlBfBMvPBmGYmaek3s9hXXhjF28kllYPnaNm3TSnzzpXHWHc8Ye9/2L2yiQfJ1hTWou
Ia/zeQ8h9/dtr6QB5YkyW4wlb/LbMgXb+DGIXPSllNl0IMsRQIcQDbcQm1bO/nlhb+2pjxiuaQrl
DbvxoDwPs7z3LunRxsg=

`pragma protect key_keyowner="Aldec", key_keyname="ALDEC15_001", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
lmIhoX8hXuc7tNV1sXY1K2/gXL7Y7Hq73qQF7+x03UWWTRd3uhGmVQtOMVbhIW+66UkWUHiD26zL
fzqGor8bgSNGpSFyS11k4TwLQT4OfAMGO8C9Qmmh4+VENBnpS9TW+wHzCv8oUwht7xYtYRZvOvYK
F3fMppz2sBkUd1lciw98ZE/UmNkhqBuMfIYF43j45DEJ55PBhOZNg91Ls4v3qBHyBAaYPFFoMry3
d5Fw1PZyFQSEOSSpwgyds2aN0g6oIwl7zm0LJrM9VDAOxBUE50hk+oHr4jj8J8UhHQJnlEHm1Idm
rvxKygNKRvfSpa90NYxZJFYgqnrMYg+19+9aZA==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VELOCE-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
VkyCjO2onoeZWEoYQ/4ue7X5mkHyTYVW9xjdoTsGS4GdP/Q64VaCZL/jr6R8DVDXPMnH7tRMrDpo
jpYBnyzSgOkfgqM+96ioC2fDyAaG4gYgGLmrBR6qK3/mxXwAZZX+GJ9R/eWXkc9h8xN+gsSSX6/M
jIQCgeT6q7PB4dWT6KY=

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VERIF-SIM-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Iub91V+TnhVlZCSLu6iKmFjix71y6/l83OPTs8uewWvkE7WcqYxEKi9fonXEkzAtWzuKwEUqnOlN
VBsNJqPUdKcd22q523mrdt89mpdosWD+hvZdO7ELhJniY5u9h49FFkubpN2JiUTcIcKEYxVNlds4
wyvaYUqbPVH5v2ooJwDdimS4GVn9HerCOgPwfshvQDNlMTxLcYju4v8BHMc5Rub9Q/ihvpQU74v2
ouZ9XIwA+C6pBLwvaqS8jE7HXOokgqJilaX/W/t+KEgiFry/txRTMU9WMD7tCN7lcfjCydmS3Lq+
3u6Hsr0S8BwNjcaDpZDnBTygUJd4JSqREnk33w==

`pragma protect key_keyowner="Real Intent", key_keyname="RI-RSA-KEY-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
U46EWFmKmpZGaWfyL+dokyQtJtaOYsa7HCW/+fdtw9/yHKTWFpmqKBZngBj5rPkNhtTDDCJkqsYj
tUXg1j4tgIBaCQn9B0q/aG+B3gPLrudp9hLL25mVbsfiTzdekiV2hJMmhuMoavKKPJHC6zyW7kZi
80er82OQy8h+Df/fe6TRjH9xEt3/b80tRKUMbxkLfnnkAyyf1KfOhB6/uyI4mwXuQR+DsAbzybKR
YtXpOiW72tGrXTFlzcwbHamWZefqsilVpBw6V5dh33vYKGx50xwWpj76maAkpQrOpB7zufeldJe4
W1UOEN84AZdRTLkVSxamWo/wp8nP9fiGS/ItRw==

`pragma protect key_keyowner="Xilinx", key_keyname="xilinxt_2021_07", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
qczgIJYpE/SzErzK7eWJBGcDFEzDLm8cKbwJbPXuM6YnJxx44W+E60R3war7K2QGFAkOoCDUtDC7
SghJGF32btaDLzeKm0tQ669sBtQmMIaBrlt7I9QBkNM8zN9GL92qxNC9o3UVWMOYy5BmH8nUPgcE
O6lRubeltlrTuDe7UJQ2nEPHcXjpUJJ8dxktyW+LovBy1OxW8g4GRAsmEJsoOEg0HuDdWcc4IshJ
PvwPJ7LblELAKsdkSt65y9VaklaEm7MlH4ImlgIa74TgRmutLUbWxM1QYhGE5rAzFhGU5i3RJOdx
L3N7GGGvLMW2z9NSHbIFX+/eNII9fNJ9nZbgLA==

`pragma protect key_keyowner="Metrics Technologies Inc.", key_keyname="DSim", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Ti1NUgDv8YPk90APMwfu/mRr38QYwAxZfv0T6zQ89YS55t2EquEGVqrEafYX6rTydLOw8le1Oucv
f2oERpSSSTih/ScZneSZmuPE/Zh2BU1Ajv0j+/+0uEWXU+5lLPbDJjnapTmJXih1MYPf0SHpZZmE
BKj2IEBI9MPZlh6bxpa5BWJnyPdAvHf+UNaMXU9+pmbtrzUVebql4mFJu45Z3+ehmFY4FBW3zXMF
44C4TlHACLwL3vHVMCVfeKhgdVDbpE+/IFhTStz7mZ9h9RKGanQcs6YDVM1R+2RKA1QT1fX4FiQc
1V+FGmrm1ujxmFGXwpfNKByVlfCY0oWhRJCYYQ==

`pragma protect key_keyowner="Atrenta", key_keyname="ATR-SG-RSA-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=384)
`pragma protect key_block
HuEXFK0NXt09xU2yxxjng1OLsT+ZEM4EhqBgpr9D2ljw2vDaMBrqEsRQTc2B9soDq3ewDduHJXBd
OGYxkPnoN6LhjULtB2nTgjcH6NxA4puZ1ZNcndDndVBo8rTW5W1OqHq6InAG0CqPpTIkuqz3ECPl
EysI++MCDfH6tIzlekxJFIJ1McJsTq5rFuLzMMcrmkBxgcayDpOcCFuzZzCczxmt/cCCIKmDybwT
OQXmOcLJoYLP4sFu6R9c6xO8i6p++crv2N3eIxZHKbek9xBBZqQM9EYuEtsbkqAs9XZpa16i5njR
BDFxTKcP6r7JgFALJE89AZhBbate5JXWp0v4ECZD18aEL17CipwcWPutNMdG1apzSPP5y59n7rMG
yxBPz1gKHc3Emkl4WcO0hjICxqmO6dMXoY8JvBSf6ry2l0sH9Ihr3Bq5WWmlhPHnoaNr5jl//vNe
KfToWtn97eoVSt1LnmXXnSpdigbHr0UIg8AdkpdkuNRaWdVicDdgSo49

`pragma protect key_keyowner="Cadence Design Systems.", key_keyname="CDS_RSA_KEY_VER_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
mokwst2bn6UxD6V9UdIgCIG1QQ/d0FiJqYGOTI2eHPV6YElaLjnJ8DnQmZnGS95o3x93FDOoa58C
RwYsX1fVoVtXkj1LuZq0k7q9vEe4T8xMjpkeYtIHY9k0Xhy1Lq/xRlfzGAf9fvf9e+f4r7aR/Sb/
uCZxxugG5niTwLENY1n3NthYL0jvo8Fmdw4Qg0nTCGWlVCws+09K0g9/lx6I9EcuHHemcHO3fOZG
lMc4NaPNozKwnyDMoWUkwiVxyFEPFaQLNYqzjvR+CqrWfhFLo96JWhL+eaDoNuZoBVYQtNH5ZwBL
BoO27Pw10lgcReGlZBz3BLO7T4ddynCx0+eSnw==

`pragma protect key_keyowner="Synplicity", key_keyname="SYNP15_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
PiP7AjOQqqouyQMoBQqgWIDhUSViq94rIvGiIJ/UKMDspM/yXw1caE8AhWHTjYckC4yLpPAz5P6s
1Z6flzDPrzVwg4e59X2cc4IMCHhedna0rDO804njcc6amRDTeLsMLTkWfvomB4xwszm2AgT+PRnB
WHd09ZUDVFjiBXT+Oa9AicgGJHrX3w823yBPuAa704kje/SzgtiDpcTU1eLmLhLW7LpEd9KIHd9s
ER7Uk9Orws0Kq9PMTqMX4hMn5K5mFakOeOURiEbUjdv5RiIJ2g/PlQXSItM8fHsBTQa6fOaJwQTI
vHwK3a8ZBHpfT1YH+n7wNiNUZwD4SFXm1QVx4g==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-PREC-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Ul5ZfTHJwMctaNhYRortUZizYMPYRef7uYqPSuMkxsArnxI/cjGh+KRMwzV86hyp/6TXSJIjm5ec
2wX2UONdPN+DOJ84jYC4JbgJQrPnTj7ioD8uLX/WlyPcQzyF5keqFgj5eR5s13FskVWCuAWf5m9w
mhFEKFjVXDAr7gVgAJh/hL8P6Psrnf+LGfiM8JhnDepsHEYykGlpD3fzru2BGgqHWqPqFMcnyVGl
vysaIXiJz/eYKvO8RGcgd3DJAM/wPm9A0m/DWcmSnczOgTjoqkHcBg2H5uJMLvufzmjImi6LYEqq
v04ESDEN31cSUzqUYcayvMFOnI/WNsWbFIa5+Q==

`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 27360)
`pragma protect data_block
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
`pragma protect end_protected
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;
    parameter GRES_WIDTH = 10000;
    parameter GRES_START = 10000;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    wire GRESTORE;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;
    reg GRESTORE_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;
    assign (strong1, weak0) GRESTORE = GRESTORE_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

    initial begin 
	GRESTORE_int = 1'b0;
	#(GRES_START);
	GRESTORE_int = 1'b1;
	#(GRES_WIDTH);
	GRESTORE_int = 1'b0;
    end

endmodule
`endif
