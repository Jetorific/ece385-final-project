// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
// Date        : Wed Dec  9 22:04:27 2026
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
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA ADDR" *) input [9:0]addra;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DIN" *) input [8:0]dina;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB CLK" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTB, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE OTHER, READ_LATENCY 1" *) input clkb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB EN" *) input enb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB ADDR" *) input [9:0]addrb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DOUT" *) output [8:0]doutb;

  wire [9:0]addra;
  wire [9:0]addrb;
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
  wire [9:0]NLW_U0_rdaddrecc_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_bid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_bresp_UNCONNECTED;
  wire [9:0]NLW_U0_s_axi_rdaddrecc_UNCONNECTED;
  wire [8:0]NLW_U0_s_axi_rdata_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_rid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_rresp_UNCONNECTED;

  (* C_ADDRA_WIDTH = "10" *) 
  (* C_ADDRB_WIDTH = "10" *) 
  (* C_ALGORITHM = "1" *) 
  (* C_AXI_ID_WIDTH = "4" *) 
  (* C_AXI_SLAVE_TYPE = "0" *) 
  (* C_AXI_TYPE = "1" *) 
  (* C_BYTE_SIZE = "9" *) 
  (* C_COMMON_CLK = "0" *) 
  (* C_COUNT_18K_BRAM = "1" *) 
  (* C_COUNT_36K_BRAM = "0" *) 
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
  (* C_EST_POWER_SUMMARY = "Estimated Power for IP     :     2.4349 mW" *) 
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
  (* C_READ_DEPTH_A = "640" *) 
  (* C_READ_DEPTH_B = "640" *) 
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
  (* C_WRITE_DEPTH_A = "640" *) 
  (* C_WRITE_DEPTH_B = "640" *) 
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
        .rdaddrecc(NLW_U0_rdaddrecc_UNCONNECTED[9:0]),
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
        .s_axi_rdaddrecc(NLW_U0_s_axi_rdaddrecc_UNCONNECTED[9:0]),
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
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 20224)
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
