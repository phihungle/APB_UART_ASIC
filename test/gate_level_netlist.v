module tt_um_hust_apb_uart (clk,
    ena,
    rst_n,
    VPWR,
    VGND,
    ui_in,
    uio_in,
    uio_oe,
    uio_out,
    uo_out);
 input clk;
 input ena;
 input rst_n;
 inout VPWR;
 inout VGND;
 input [7:0] ui_in;
 input [7:0] uio_in;
 output [7:0] uio_oe;
 output [7:0] uio_out;
 output [7:0] uo_out;

 wire _n0016_;
 wire _n0017_;
 wire _n0018_;
 wire _n0019_;
 wire _n0020_;
 wire _n0021_;
 wire _n0022_;
 wire _n0023_;
 wire _n0024_;
 wire _n0025_;
 wire _n0026_;
 wire _n0027_;
 wire _n0028_;
 wire _n0029_;
 wire _n0030_;
 wire _n0031_;
 wire _n0032_;
 wire _n0033_;
 wire _n0034_;
 wire _n0035_;
 wire _n0036_;
 wire _n0037_;
 wire _n0038_;
 wire _n0039_;
 wire _n0040_;
 wire _n0041_;
 wire _n0042_;
 wire _n0043_;
 wire _n0044_;
 wire _n0045_;
 wire _n0046_;
 wire _n0047_;
 wire _n0048_;
 wire _n0049_;
 wire _n0050_;
 wire _n0051_;
 wire _n0052_;
 wire _n0053_;
 wire _n0054_;
 wire _n0055_;
 wire _n0056_;
 wire _n0057_;
 wire _n0058_;
 wire _n0059_;
 wire _n0060_;
 wire _n0061_;
 wire _n0062_;
 wire _n0063_;
 wire _n0064_;
 wire _n0065_;
 wire _n0066_;
 wire _n0067_;
 wire _n0068_;
 wire _n0069_;
 wire _n0070_;
 wire _n0071_;
 wire _n0072_;
 wire _n0073_;
 wire _n0074_;
 wire _n0075_;
 wire _n0076_;
 wire _n0077_;
 wire _n0078_;
 wire _n0079_;
 wire _n0080_;
 wire _n0081_;
 wire _n0082_;
 wire _n0083_;
 wire _n0084_;
 wire _n0085_;
 wire _n0086_;
 wire _n0087_;
 wire _n0088_;
 wire _n0089_;
 wire _n0090_;
 wire _n0091_;
 wire _n0092_;
 wire _n0093_;
 wire _n0094_;
 wire _n0095_;
 wire _n0096_;
 wire _n0097_;
 wire _n0098_;
 wire _n0099_;
 wire _n0100_;
 wire _n0101_;
 wire _n0102_;
 wire _n0103_;
 wire _n0104_;
 wire _n0105_;
 wire _n0106_;
 wire _n0107_;
 wire _n0108_;
 wire _n0109_;
 wire _n0110_;
 wire _n0111_;
 wire _n0112_;
 wire _n0113_;
 wire _n0114_;
 wire _n0115_;
 wire _n0116_;
 wire _n0117_;
 wire _n0118_;
 wire _n0119_;
 wire _n0120_;
 wire _n0121_;
 wire _n0122_;
 wire _n0123_;
 wire _n0124_;
 wire _n0125_;
 wire _n0126_;
 wire _n0127_;
 wire _n0128_;
 wire _n0129_;
 wire _n0130_;
 wire _n0131_;
 wire _n0132_;
 wire _n0133_;
 wire _n0134_;
 wire _n0135_;
 wire _n0136_;
 wire _n0137_;
 wire _n0138_;
 wire _n0139_;
 wire _n0140_;
 wire _n0141_;
 wire _n0142_;
 wire _n0143_;
 wire _n0144_;
 wire _n0145_;
 wire _n0146_;
 wire _n0147_;
 wire _n0148_;
 wire _n0149_;
 wire _n0150_;
 wire _n0151_;
 wire _n0152_;
 wire _n0153_;
 wire _n0154_;
 wire _n0155_;
 wire _n0156_;
 wire _n0157_;
 wire _n0158_;
 wire _n0159_;
 wire _n0160_;
 wire _n0161_;
 wire _n0162_;
 wire _n0163_;
 wire _n0164_;
 wire _n0165_;
 wire _n0166_;
 wire _n0167_;
 wire _n0168_;
 wire _n0169_;
 wire _n0170_;
 wire _n0171_;
 wire _n0172_;
 wire _n0173_;
 wire _n0174_;
 wire _n0175_;
 wire _n0176_;
 wire _n0177_;
 wire _n0178_;
 wire _n0179_;
 wire _n0180_;
 wire _n0181_;
 wire _n0182_;
 wire _n0183_;
 wire _n0184_;
 wire _n0185_;
 wire _n0186_;
 wire _n0187_;
 wire _n0188_;
 wire _n0189_;
 wire _n0190_;
 wire _n0191_;
 wire _n0192_;
 wire _n0193_;
 wire _n0194_;
 wire _n0195_;
 wire _n0196_;
 wire _n0197_;
 wire _n0198_;
 wire _n0199_;
 wire _n0200_;
 wire _n0201_;
 wire _n0202_;
 wire _n0203_;
 wire _n0204_;
 wire _n0205_;
 wire _n0206_;
 wire _n0207_;
 wire _n0208_;
 wire _n0209_;
 wire _n0210_;
 wire _n0211_;
 wire _n0212_;
 wire _n0213_;
 wire _n0214_;
 wire _n0215_;
 wire _n0216_;
 wire _n0217_;
 wire _n0218_;
 wire _n0219_;
 wire _n0220_;
 wire _n0221_;
 wire _n0222_;
 wire _n0223_;
 wire _n0224_;
 wire _n0225_;
 wire _n0226_;
 wire _n0227_;
 wire _n0228_;
 wire _n0229_;
 wire _n0230_;
 wire _n0231_;
 wire _n0232_;
 wire _n0233_;
 wire _n0234_;
 wire _n0235_;
 wire _n0236_;
 wire _n0237_;
 wire _n0238_;
 wire _n0239_;
 wire _n0240_;
 wire _n0241_;
 wire _n0242_;
 wire _n0243_;
 wire _n0244_;
 wire _n0245_;
 wire _n0246_;
 wire _n0247_;
 wire _n0248_;
 wire _n0249_;
 wire _n0250_;
 wire _n0251_;
 wire _n0252_;
 wire _n0253_;
 wire _n0254_;
 wire _n0255_;
 wire _n0256_;
 wire _n0257_;
 wire _n0258_;
 wire _n0259_;
 wire _n0260_;
 wire _n0261_;
 wire _n0262_;
 wire _n0263_;
 wire _n0264_;
 wire _n0265_;
 wire _n0266_;
 wire _n0267_;
 wire _n0268_;
 wire _n0269_;
 wire _n0270_;
 wire _n0271_;
 wire _n0272_;
 wire _n0273_;
 wire _n0274_;
 wire _n0275_;
 wire _n0276_;
 wire _n0277_;
 wire _n0278_;
 wire _n0279_;
 wire _n0280_;
 wire _n0281_;
 wire _n0282_;
 wire _n0283_;
 wire _n0284_;
 wire _n0285_;
 wire _n0286_;
 wire _n0287_;
 wire _n0288_;
 wire _n0289_;
 wire _n0290_;
 wire _n0291_;
 wire _n0292_;
 wire _n0293_;
 wire _n0294_;
 wire _n0295_;
 wire _n0296_;
 wire _n0297_;
 wire _n0298_;
 wire _n0299_;
 wire _n0300_;
 wire _n0301_;
 wire _n0302_;
 wire _n0303_;
 wire _n0304_;
 wire _n0305_;
 wire _n0306_;
 wire _n0307_;
 wire _n0308_;
 wire _n0309_;
 wire _n0310_;
 wire _n0311_;
 wire _n0312_;
 wire _n0313_;
 wire _n0314_;
 wire _n0315_;
 wire _n0316_;
 wire _n0317_;
 wire _n0318_;
 wire _n0319_;
 wire _n0320_;
 wire _n0321_;
 wire _n0322_;
 wire _n0323_;
 wire _n0324_;
 wire _n0325_;
 wire _n0326_;
 wire _n0327_;
 wire _n0328_;
 wire _n0329_;
 wire _n0330_;
 wire _n0331_;
 wire _n0332_;
 wire _n0333_;
 wire _n0334_;
 wire _n0335_;
 wire _n0336_;
 wire _n0337_;
 wire _n0338_;
 wire _n0339_;
 wire _n0340_;
 wire _n0341_;
 wire _n0342_;
 wire _n0343_;
 wire _n0344_;
 wire _n0345_;
 wire _n0346_;
 wire _n0347_;
 wire _n0348_;
 wire _n0349_;
 wire _n0350_;
 wire _n0351_;
 wire _n0352_;
 wire _n0353_;
 wire _n0354_;
 wire _n0355_;
 wire _n0356_;
 wire _n0357_;
 wire _n0358_;
 wire _n0359_;
 wire _n0360_;
 wire _n0361_;
 wire _n0362_;
 wire _n0363_;
 wire _n0364_;
 wire _n0365_;
 wire _n0366_;
 wire _n0367_;
 wire _n0368_;
 wire _n0369_;
 wire _n0370_;
 wire _n0371_;
 wire _n0372_;
 wire _n0373_;
 wire _n0374_;
 wire _n0375_;
 wire _n0376_;
 wire _n0377_;
 wire _n0378_;
 wire _n0379_;
 wire _n0380_;
 wire _n0381_;
 wire _n0382_;
 wire _n0383_;
 wire _n0384_;
 wire _n0385_;
 wire _n0386_;
 wire _n0387_;
 wire _n0388_;
 wire _n0389_;
 wire _n0390_;
 wire _n0391_;
 wire _n0392_;
 wire _n0393_;
 wire _n0394_;
 wire _n0395_;
 wire _n0396_;
 wire _n0397_;
 wire _n0398_;
 wire _n0399_;
 wire _n0400_;
 wire _n0401_;
 wire _n0402_;
 wire _n0403_;
 wire _n0404_;
 wire _n0405_;
 wire _n0406_;
 wire _n0407_;
 wire _n0408_;
 wire _n0409_;
 wire _n0410_;
 wire _n0411_;
 wire _n0412_;
 wire _n0413_;
 wire _n0414_;
 wire _n0415_;
 wire _n0416_;
 wire _n0417_;
 wire _n0418_;
 wire _n0419_;
 wire _n0420_;
 wire _n0421_;
 wire _n0422_;
 wire _n0423_;
 wire _n0424_;
 wire _n0425_;
 wire _n0426_;
 wire _n0427_;
 wire _n0428_;
 wire _n0429_;
 wire _n0430_;
 wire _n0431_;
 wire _n0432_;
 wire _n0433_;
 wire _n0434_;
 wire _n0435_;
 wire _n0436_;
 wire _n0437_;
 wire _n0438_;
 wire _n0439_;
 wire _n0440_;
 wire _n0441_;
 wire _n0442_;
 wire _n0443_;
 wire _n0444_;
 wire _n0445_;
 wire _n0446_;
 wire _n0447_;
 wire _n0448_;
 wire _n0449_;
 wire _n0450_;
 wire _n0451_;
 wire _n0452_;
 wire _n0453_;
 wire _n0454_;
 wire _n0455_;
 wire _n0456_;
 wire _n0457_;
 wire _n0458_;
 wire _n0459_;
 wire _n0460_;
 wire _n0461_;
 wire _n0462_;
 wire _n0463_;
 wire _n0464_;
 wire _n0465_;
 wire _n0466_;
 wire _n0467_;
 wire _n0468_;
 wire _n0469_;
 wire _n0470_;
 wire _n0471_;
 wire _n0472_;
 wire _n0473_;
 wire _n0474_;
 wire _n0475_;
 wire _n0476_;
 wire _n0477_;
 wire _n0478_;
 wire _n0479_;
 wire _n0480_;
 wire _n0481_;
 wire _n0482_;
 wire _n0483_;
 wire _n0484_;
 wire _n0485_;
 wire _n0486_;
 wire _n0487_;
 wire _n0488_;
 wire _n0489_;
 wire _n0490_;
 wire _n0491_;
 wire _n0492_;
 wire _n0493_;
 wire _n0494_;
 wire _n0495_;
 wire _n0496_;
 wire _n0497_;
 wire _n0498_;
 wire _n0499_;
 wire _n0500_;
 wire _n0501_;
 wire _n0502_;
 wire _n0503_;
 wire _n0504_;
 wire _n0505_;
 wire _n0506_;
 wire _n0507_;
 wire _n0508_;
 wire _n0509_;
 wire _n0510_;
 wire _n0511_;
 wire _n0512_;
 wire _n0513_;
 wire _n0514_;
 wire _n0515_;
 wire _n0516_;
 wire _n0517_;
 wire _n0518_;
 wire _n0519_;
 wire _n0520_;
 wire _n0521_;
 wire _n0522_;
 wire _n0523_;
 wire _n0524_;
 wire _n0525_;
 wire _n0526_;
 wire _n0527_;
 wire _n0528_;
 wire _n0529_;
 wire _n0530_;
 wire _n0531_;
 wire _n0532_;
 wire _n0533_;
 wire _n0534_;
 wire _n0535_;
 wire _n0536_;
 wire _n0537_;
 wire _n0538_;
 wire _n0539_;
 wire _n0540_;
 wire _n0541_;
 wire _n0542_;
 wire _n0543_;
 wire _n0544_;
 wire _n0545_;
 wire _n0546_;
 wire _n0547_;
 wire _n0548_;
 wire _n0549_;
 wire _n0550_;
 wire _n0551_;
 wire _n0552_;
 wire _n0553_;
 wire _n0554_;
 wire _n0555_;
 wire _n0556_;
 wire _n0557_;
 wire _n0558_;
 wire _n0559_;
 wire _n0560_;
 wire _n0561_;
 wire _n0562_;
 wire _n0563_;
 wire _n0564_;
 wire _n0565_;
 wire _n0566_;
 wire _n0567_;
 wire _n0568_;
 wire _n0569_;
 wire _n0570_;
 wire _n0571_;
 wire _n0572_;
 wire _n0573_;
 wire _n0574_;
 wire _n0575_;
 wire _n0576_;
 wire _n0577_;
 wire _n0578_;
 wire _n0579_;
 wire _n0580_;
 wire _n0581_;
 wire _n0582_;
 wire _n0583_;
 wire _n0584_;
 wire _n0585_;
 wire _n0586_;
 wire _n0587_;
 wire _n0588_;
 wire _n0589_;
 wire _n0590_;
 wire _n0591_;
 wire _n0592_;
 wire _n0593_;
 wire _n0594_;
 wire _n0595_;
 wire _n0596_;
 wire _n0597_;
 wire _n0598_;
 wire _n0599_;
 wire _n0600_;
 wire _n0601_;
 wire _n0602_;
 wire _n0603_;
 wire _n0604_;
 wire _n0605_;
 wire _n0606_;
 wire _n0607_;
 wire _n0608_;
 wire _n0609_;
 wire _n0610_;
 wire _n0611_;
 wire _n0612_;
 wire _n0613_;
 wire _n0614_;
 wire _n0615_;
 wire _n0616_;
 wire _n0617_;
 wire _n0618_;
 wire _n0619_;
 wire _n0620_;
 wire _n0621_;
 wire _n0622_;
 wire _n0623_;
 wire _n0624_;
 wire _n0625_;
 wire _n0626_;
 wire _n0627_;
 wire _n0628_;
 wire _n0629_;
 wire _n0630_;
 wire _n0631_;
 wire _n0632_;
 wire _n0633_;
 wire _n0634_;
 wire _n0635_;
 wire _n0636_;
 wire _n0637_;
 wire _n0638_;
 wire _n0639_;
 wire _n0640_;
 wire _n0641_;
 wire _n0642_;
 wire _n0643_;
 wire _n0644_;
 wire _n0645_;
 wire _n0646_;
 wire _n0647_;
 wire _n0648_;
 wire _n0649_;
 wire _n0650_;
 wire _n0651_;
 wire _n0652_;
 wire _n0653_;
 wire _n0654_;
 wire _n0655_;
 wire _n0656_;
 wire _n0657_;
 wire _n0658_;
 wire _n0659_;
 wire _n0660_;
 wire _n0661_;
 wire _n0662_;
 wire _n0663_;
 wire _n0664_;
 wire _n0665_;
 wire _n0666_;
 wire _n0667_;
 wire _n0668_;
 wire _n0669_;
 wire _n0670_;
 wire _n0671_;
 wire _n0672_;
 wire _n0673_;
 wire _n0674_;
 wire _n0675_;
 wire dft_hf_0_b0;
 wire dft_hf_0_b1;
 wire dft_hf_0_b2;
 wire dft_hf_0_b3;
 wire dft_hf_0_b4;
 wire dft_hf_1_b0;
 wire dft_hf_1_b1;
 wire dft_hf_1_b2;
 wire dft_hf_1_b3;
 wire dft_hf_1_b4;
 wire dft_hf_1_b5;
 wire dft_hf_2_b0;
 wire dft_hf_2_b1;
 wire dft_hf_2_b2;
 wire dft_hf_2_b3;
 wire dft_hf_2_b4;
 wire dft_icg_gclk_00;
 wire dft_icg_gclk_01;
 wire dft_icg_gclk_02;
 wire dft_icg_gclk_03;
 wire dft_icg_gclk_04;
 wire dft_icg_gclk_05;
 wire dft_icg_gclk_06;
 wire dft_icg_gclk_07;
 wire dft_icg_sce_c0;
 wire dft_icg_sce_c1;
 wire dft_loc_icg_en;
 wire dft_lockup_q_00;
 wire dft_lockup_q_01;
 wire dft_lockup_q_02;
 wire dft_lockup_q_03;
 wire dft_lockup_q_04;
 wire dft_lockup_q_05;
 wire dft_lockup_q_06;
 wire dft_lockup_q_07;
 wire dft_obs_x_00;
 wire dft_obs_x_01;
 wire dft_obs_x_02;
 wire dft_obs_x_03;
 wire dft_obs_x_04;
 wire dft_obs_x_05;
 wire dft_obs_x_06;
 wire dft_rst_n_l1_0;
 wire dft_rst_n_l1_1;
 wire dft_rst_n_l1_2;
 wire dft_rst_n_leaf_00;
 wire dft_rst_n_leaf_01;
 wire dft_rst_n_leaf_02;
 wire dft_rst_n_leaf_03;
 wire dft_rst_n_leaf_04;
 wire dft_rst_n_leaf_05;
 wire dft_rst_n_leaf_06;
 wire dft_rst_n_leaf_07;
 wire dft_rst_n_leaf_08;
 wire dft_rst_n_leaf_09;
 wire dft_rst_n_leaf_10;
 wire dft_rst_n_leaf_11;
 wire dft_rst_n_leaf_12;
 wire dft_rst_n_leaf_13;
 wire dft_rst_n_leaf_14;
 wire dft_rst_n_leaf_15;
 wire dft_rst_n_leaf_16;
 wire dft_rst_n_leaf_17;
 wire dft_rst_n_leaf_18;
 wire dft_rst_n_leaf_19;
 wire dft_rst_n_root;
 wire dft_scan_shift_en;
 wire dft_sce_l1_0;
 wire dft_sce_l1_1;
 wire dft_sce_l1_2;
 wire dft_sce_leaf_00;
 wire dft_sce_leaf_01;
 wire dft_sce_leaf_02;
 wire dft_sce_leaf_03;
 wire dft_sce_leaf_04;
 wire dft_sce_leaf_05;
 wire dft_sce_leaf_06;
 wire dft_sce_leaf_07;
 wire dft_sce_leaf_08;
 wire dft_sce_leaf_09;
 wire dft_sce_leaf_10;
 wire dft_sce_leaf_11;
 wire dft_sce_leaf_12;
 wire dft_sce_leaf_13;
 wire dft_sce_leaf_14;
 wire dft_sce_leaf_15;
 wire dft_sce_leaf_16;
 wire dft_sce_leaf_17;
 wire dft_sce_leaf_18;
 wire dft_so_mux_out;
 wire dft_uo_raw_1;
 wire \u_apb_regs.baud_reg[0] ;
 wire \u_apb_regs.baud_reg[10] ;
 wire \u_apb_regs.baud_reg[11] ;
 wire \u_apb_regs.baud_reg[12] ;
 wire \u_apb_regs.baud_reg[13] ;
 wire \u_apb_regs.baud_reg[14] ;
 wire \u_apb_regs.baud_reg[15] ;
 wire \u_apb_regs.baud_reg[1] ;
 wire \u_apb_regs.baud_reg[2] ;
 wire \u_apb_regs.baud_reg[3] ;
 wire \u_apb_regs.baud_reg[4] ;
 wire \u_apb_regs.baud_reg[5] ;
 wire \u_apb_regs.baud_reg[6] ;
 wire \u_apb_regs.baud_reg[7] ;
 wire \u_apb_regs.baud_reg[8] ;
 wire \u_apb_regs.baud_reg[9] ;
 wire \u_apb_regs.cfg_reg[0] ;
 wire \u_apb_regs.cfg_reg[1] ;
 wire \u_apb_regs.cfg_reg[2] ;
 wire \u_apb_regs.cfg_reg[3] ;
 wire \u_apb_regs.cfg_reg[4] ;
 wire \u_apb_regs.cfg_reg[5] ;
 wire \u_apb_regs.cfg_reg[6] ;
 wire \u_apb_regs.frame_err_reg ;
 wire \u_apb_regs.ier_reg[0] ;
 wire \u_apb_regs.ier_reg[1] ;
 wire \u_apb_regs.ier_reg[2] ;
 wire \u_apb_regs.irq ;
 wire \u_apb_regs.overrun_reg ;
 wire \u_apb_regs.parity_err_reg ;
 wire \u_apb_regs.rx_done_reg ;
 wire \u_apb_regs.rxdata_reg[0] ;
 wire \u_apb_regs.rxdata_reg[1] ;
 wire \u_apb_regs.rxdata_reg[2] ;
 wire \u_apb_regs.rxdata_reg[3] ;
 wire \u_apb_regs.rxdata_reg[4] ;
 wire \u_apb_regs.rxdata_reg[5] ;
 wire \u_apb_regs.rxdata_reg[6] ;
 wire \u_apb_regs.rxdata_reg[7] ;
 wire \u_apb_regs.txdata_reg[0] ;
 wire \u_apb_regs.txdata_reg[1] ;
 wire \u_apb_regs.txdata_reg[2] ;
 wire \u_apb_regs.txdata_reg[3] ;
 wire \u_apb_regs.txdata_reg[4] ;
 wire \u_apb_regs.txdata_reg[5] ;
 wire \u_apb_regs.txdata_reg[6] ;
 wire \u_apb_regs.txdata_reg[7] ;
 wire \u_baud_gen.acc[0] ;
 wire \u_baud_gen.acc[1] ;
 wire \u_baud_gen.acc[2] ;
 wire \u_baud_gen.acc[3] ;
 wire \u_baud_gen.cnt[0] ;
 wire \u_baud_gen.cnt[10] ;
 wire \u_baud_gen.cnt[11] ;
 wire \u_baud_gen.cnt[1] ;
 wire \u_baud_gen.cnt[2] ;
 wire \u_baud_gen.cnt[3] ;
 wire \u_baud_gen.cnt[4] ;
 wire \u_baud_gen.cnt[5] ;
 wire \u_baud_gen.cnt[6] ;
 wire \u_baud_gen.cnt[7] ;
 wire \u_baud_gen.cnt[8] ;
 wire \u_baud_gen.cnt[9] ;
 wire \u_baud_gen.tick ;
 wire \u_spi2apb.addr_idx_reg[0] ;
 wire \u_spi2apb.addr_idx_reg[1] ;
 wire \u_spi2apb.addr_idx_reg[2] ;
 wire \u_spi2apb.addr_idx_reg[3] ;
 wire \u_spi2apb.bit_cnt[0] ;
 wire \u_spi2apb.bit_cnt[1] ;
 wire \u_spi2apb.bit_cnt[2] ;
 wire \u_spi2apb.bit_cnt[3] ;
 wire \u_spi2apb.bit_cnt[4] ;
 wire \u_spi2apb.bit_cnt[5] ;
 wire \u_spi2apb.cmd_err_reg ;
 wire \u_spi2apb.data_sr[0] ;
 wire \u_spi2apb.data_sr[10] ;
 wire \u_spi2apb.data_sr[11] ;
 wire \u_spi2apb.data_sr[12] ;
 wire \u_spi2apb.data_sr[13] ;
 wire \u_spi2apb.data_sr[14] ;
 wire \u_spi2apb.data_sr[15] ;
 wire \u_spi2apb.data_sr[16] ;
 wire \u_spi2apb.data_sr[17] ;
 wire \u_spi2apb.data_sr[18] ;
 wire \u_spi2apb.data_sr[19] ;
 wire \u_spi2apb.data_sr[1] ;
 wire \u_spi2apb.data_sr[20] ;
 wire \u_spi2apb.data_sr[21] ;
 wire \u_spi2apb.data_sr[22] ;
 wire \u_spi2apb.data_sr[23] ;
 wire \u_spi2apb.data_sr[24] ;
 wire \u_spi2apb.data_sr[25] ;
 wire \u_spi2apb.data_sr[26] ;
 wire \u_spi2apb.data_sr[27] ;
 wire \u_spi2apb.data_sr[28] ;
 wire \u_spi2apb.data_sr[29] ;
 wire \u_spi2apb.data_sr[2] ;
 wire \u_spi2apb.data_sr[30] ;
 wire \u_spi2apb.data_sr[31] ;
 wire \u_spi2apb.data_sr[3] ;
 wire \u_spi2apb.data_sr[4] ;
 wire \u_spi2apb.data_sr[5] ;
 wire \u_spi2apb.data_sr[6] ;
 wire \u_spi2apb.data_sr[7] ;
 wire \u_spi2apb.data_sr[8] ;
 wire \u_spi2apb.data_sr[9] ;
 wire \u_spi2apb.miso_q ;
 wire \u_spi2apb.penable ;
 wire \u_spi2apb.psel ;
 wire \u_spi2apb.pslverr_lat ;
 wire \u_spi2apb.pwrite ;
 wire \u_spi2apb.rw_reg ;
 wire \u_spi2apb.sclk_prev ;
 wire \u_spi2apb.u_sync_cs.meta_q ;
 wire \u_spi2apb.u_sync_cs.sync_out ;
 wire \u_spi2apb.u_sync_mosi.meta_q ;
 wire \u_spi2apb.u_sync_mosi.sync_out ;
 wire \u_spi2apb.u_sync_sclk.meta_q ;
 wire \u_spi2apb.u_sync_sclk.sync_out ;
 wire \u_sync_cts.meta_q ;
 wire \u_sync_cts.sync_out ;
 wire \u_sync_rx.meta_q ;
 wire \u_sync_rx.sync_out ;
 wire \u_uart_rx.bit_index[0] ;
 wire \u_uart_rx.bit_index[1] ;
 wire \u_uart_rx.bit_index[2] ;
 wire \u_uart_rx.data_work[0] ;
 wire \u_uart_rx.data_work[1] ;
 wire \u_uart_rx.data_work[2] ;
 wire \u_uart_rx.data_work[3] ;
 wire \u_uart_rx.data_work[4] ;
 wire \u_uart_rx.data_work[5] ;
 wire \u_uart_rx.data_work[6] ;
 wire \u_uart_rx.data_work[7] ;
 wire \u_uart_rx.frame_err ;
 wire \u_uart_rx.frame_err_work ;
 wire \u_uart_rx.last_bit[0] ;
 wire \u_uart_rx.last_bit[1] ;
 wire \u_uart_rx.parity_acc ;
 wire \u_uart_rx.parity_en_q ;
 wire \u_uart_rx.parity_err ;
 wire \u_uart_rx.parity_err_work ;
 wire \u_uart_rx.parity_type_q ;
 wire \u_uart_rx.rts_n_rst ;
 wire \u_uart_rx.rx_data[0] ;
 wire \u_uart_rx.rx_data[1] ;
 wire \u_uart_rx.rx_data[2] ;
 wire \u_uart_rx.rx_data[3] ;
 wire \u_uart_rx.rx_data[4] ;
 wire \u_uart_rx.rx_data[5] ;
 wire \u_uart_rx.rx_data[6] ;
 wire \u_uart_rx.rx_data[7] ;
 wire \u_uart_rx.rx_prev ;
 wire \u_uart_rx.rx_valid ;
 wire \u_uart_rx.sample_d1 ;
 wire \u_uart_rx.sample_d2 ;
 wire \u_uart_rx.second_stop ;
 wire \u_uart_rx.state[0] ;
 wire \u_uart_rx.state[1] ;
 wire \u_uart_rx.state[2] ;
 wire \u_uart_rx.stop_two_q ;
 wire \u_uart_rx.tick_count[0] ;
 wire \u_uart_rx.tick_count[1] ;
 wire \u_uart_rx.tick_count[2] ;
 wire \u_uart_rx.tick_count[3] ;
 wire \u_uart_tx.bit_idx[0] ;
 wire \u_uart_tx.bit_idx[1] ;
 wire \u_uart_tx.bit_idx[2] ;
 wire \u_uart_tx.last_idx[0] ;
 wire \u_uart_tx.last_idx[1] ;
 wire \u_uart_tx.par_en_r ;
 wire \u_uart_tx.parity_bit ;
 wire \u_uart_tx.shreg[0] ;
 wire \u_uart_tx.shreg[1] ;
 wire \u_uart_tx.shreg[2] ;
 wire \u_uart_tx.shreg[3] ;
 wire \u_uart_tx.shreg[4] ;
 wire \u_uart_tx.shreg[5] ;
 wire \u_uart_tx.shreg[6] ;
 wire \u_uart_tx.shreg[7] ;
 wire \u_uart_tx.state[0] ;
 wire \u_uart_tx.state[1] ;
 wire \u_uart_tx.state[2] ;
 wire \u_uart_tx.stop2_r ;
 wire \u_uart_tx.tick_cnt[0] ;
 wire \u_uart_tx.tick_cnt[1] ;
 wire \u_uart_tx.tick_cnt[2] ;
 wire \u_uart_tx.tick_cnt[3] ;
 wire \u_uart_tx.tx ;
 wire \u_uart_tx.tx_done ;
 wire net1;
 wire net2;
 wire net3;
 wire net4;
 wire net5;
 wire net6;
 wire net7;
 wire net8;
 wire net9;
 wire net77;
 wire net78;
 wire net79;
 wire net80;
 wire net81;
 wire net82;
 wire net83;
 wire net84;
 wire net85;
 wire net86;
 wire net87;
 wire net88;
 wire net89;
 wire net90;
 wire net91;
 wire clk_regs;
 wire net62;
 wire net46;
 wire net63;
 wire net61;
 wire net60;
 wire net59;
 wire net58;
 wire net10;
 wire net11;
 wire net12;
 wire net13;
 wire net14;
 wire net15;
 wire net16;
 wire net17;
 wire net18;
 wire net19;
 wire net20;
 wire net21;
 wire net22;
 wire net23;
 wire net24;
 wire net25;
 wire net26;
 wire net27;
 wire net28;
 wire net29;
 wire net30;
 wire net31;
 wire net32;
 wire net33;
 wire net34;
 wire net35;
 wire net36;
 wire net37;
 wire net38;
 wire net39;
 wire net40;
 wire net41;
 wire net42;
 wire net43;
 wire net44;
 wire net45;
 wire net47;
 wire net48;
 wire net49;
 wire net50;
 wire net51;
 wire net52;
 wire net53;
 wire net54;
 wire net55;
 wire net56;
 wire net57;
 wire net64;
 wire net65;
 wire net66;
 wire net67;
 wire net68;
 wire net69;
 wire net70;
 wire net71;
 wire net72;
 wire net73;
 wire net74;
 wire net75;
 wire net76;
 wire net;
 wire clknet_0_clk;
 wire clknet_1_0__leaf_clk;
 wire clknet_1_1__leaf_clk;
 wire clknet_0_clk_regs;
 wire clknet_1_0__leaf_clk_regs;
 wire clknet_1_1__leaf_clk_regs;
 wire clknet_0_dft_icg_gclk_07;
 wire clknet_1_0__leaf_dft_icg_gclk_07;
 wire clknet_1_1__leaf_dft_icg_gclk_07;
 wire clknet_0_dft_icg_gclk_06;
 wire clknet_1_0__leaf_dft_icg_gclk_06;
 wire clknet_1_1__leaf_dft_icg_gclk_06;
 wire clknet_0_dft_icg_gclk_05;
 wire clknet_2_0__leaf_dft_icg_gclk_05;
 wire clknet_2_1__leaf_dft_icg_gclk_05;
 wire clknet_2_2__leaf_dft_icg_gclk_05;
 wire clknet_2_3__leaf_dft_icg_gclk_05;
 wire clknet_0_dft_icg_gclk_04;
 wire clknet_2_0__leaf_dft_icg_gclk_04;
 wire clknet_2_1__leaf_dft_icg_gclk_04;
 wire clknet_2_2__leaf_dft_icg_gclk_04;
 wire clknet_2_3__leaf_dft_icg_gclk_04;
 wire clknet_0_dft_icg_gclk_03;
 wire clknet_2_0__leaf_dft_icg_gclk_03;
 wire clknet_2_1__leaf_dft_icg_gclk_03;
 wire clknet_2_2__leaf_dft_icg_gclk_03;
 wire clknet_2_3__leaf_dft_icg_gclk_03;
 wire clknet_0_dft_icg_gclk_02;
 wire clknet_1_0__leaf_dft_icg_gclk_02;
 wire clknet_1_1__leaf_dft_icg_gclk_02;
 wire clknet_0_dft_icg_gclk_01;
 wire clknet_1_0__leaf_dft_icg_gclk_01;
 wire clknet_1_1__leaf_dft_icg_gclk_01;
 wire clknet_0_dft_icg_gclk_00;
 wire clknet_2_0__leaf_dft_icg_gclk_00;
 wire clknet_2_1__leaf_dft_icg_gclk_00;
 wire clknet_2_2__leaf_dft_icg_gclk_00;
 wire clknet_2_3__leaf_dft_icg_gclk_00;
 wire delaynet_0_clk;
 wire delaynet_1_clk;
 wire delaynet_2_clk;
 wire net92;
 wire net93;
 wire net94;
 wire net95;
 wire net96;
 wire net97;
 wire net98;
 wire net99;
 wire net100;
 wire net101;
 wire net102;
 wire net103;
 wire net104;
 wire net105;
 wire net106;
 wire net107;
 wire net108;
 wire net109;
 wire net110;
 wire net111;
 wire net112;
 wire net113;
 wire net114;
 wire net115;
 wire net116;
 wire net117;
 wire net118;
 wire net119;
 wire net120;
 wire net121;
 wire net122;
 wire net123;
 wire net124;
 wire net125;
 wire net126;
 wire net127;
 wire net128;
 wire net129;
 wire net130;
 wire net131;
 wire net132;
 wire net133;
 wire net134;
 wire net135;
 wire net136;
 wire net137;
 wire net138;
 wire net139;
 wire net140;
 wire net141;
 wire net142;
 wire net143;
 wire net144;
 wire net145;
 wire net146;
 wire net147;
 wire net148;
 wire net149;
 wire net150;
 wire net151;
 wire net152;
 wire net153;
 wire net154;
 wire net155;
 wire net156;
 wire net157;
 wire net158;
 wire net159;
 wire net160;
 wire net161;
 wire net162;
 wire net163;
 wire net164;
 wire net165;
 wire net166;
 wire net167;
 wire net168;
 wire net169;
 wire net170;
 wire net171;
 wire net172;
 wire net173;
 wire net174;
 wire net175;
 wire net176;
 wire net177;
 wire net178;

 sky130_fd_sc_hd__diode_2 ANTENNA_1 (.DIODE(\u_spi2apb.pslverr_lat ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_0_101 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_0_106 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_0_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_153 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_0_165 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_181 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_0_193 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_209 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_0_221 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_237 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_0_249 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_253 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_265 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_0_27 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_0_277 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_293 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_0_305 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_321 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_0_333 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_0_41 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_0_53 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_0_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_0_62 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_0_67 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_0_75 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_0_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_0_93 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_10_107 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_139 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_145 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_157 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_162 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_174 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_10_179 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_183 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_10_188 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_201 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_233 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_10_241 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_245 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_10_256 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_10_287 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_293 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_297 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_10_302 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_10_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_10_332 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_10_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_10_97 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_11_125 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_11_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_11_158 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_11_19 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_11_219 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_11_223 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_11_230 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_11_242 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_11_276 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_11_286 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_11_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_11_306 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_11_312 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_11_326 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_11_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_11_51 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_11_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_12_122 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_12_126 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_12_148 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_12_17 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_12_182 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_12_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_12_201 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_12_215 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_12_250 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_12_253 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_12_261 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_12_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_12_307 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_12_330 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_12_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_12_41 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_12_65 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_12_70 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_12_76 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_12_93 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_13_106 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_13_166 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_13_173 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_13_187 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_13_215 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_13_255 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_13_263 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_13_270 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_13_278 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_13_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_13_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_13_314 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_13_328 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_13_38 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_13_50 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_13_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_13_7 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_13_71 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_13_76 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_13_82 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_13_87 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_14_100 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_14_123 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_131 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_139 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_147 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_156 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_14_186 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_14_194 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_14_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_14_209 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_14_21 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_14_232 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_14_240 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_14_253 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_261 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_14_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_303 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_14_34 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_14_38 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_14_51 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_15_103 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_111 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_15_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_118 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_15_123 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_129 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_15_161 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_167 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_15_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_15_182 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_15_221 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_254 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_15_263 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_267 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_15_273 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_279 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_15_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_285 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_15_290 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_15_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_301 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_15_307 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_15_36 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_15_62 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_15_83 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_15_91 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_16_138 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_16_151 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_16_155 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_16_19 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_16_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_16_226 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_16_257 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_16_27 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_16_272 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_16_280 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_16_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_16_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_16_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_16_35 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_16_66 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_16_7 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_16_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_17_103 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_17_107 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_17_111 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_17_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_17_119 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_17_124 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_17_153 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_17_166 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_17_172 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_17_179 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_17_185 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_17_190 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_17_200 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_17_214 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_17_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_17_254 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_17_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_17_292 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_17_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_17_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_17_65 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_17_79 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_17_91 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_18_124 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_139 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_18_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_157 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_18_164 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_17 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_18_184 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_18_193 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_18_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_235 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_18_24 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_18_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_18_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_51 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_18_77 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_83 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_9 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_18_98 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_108 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_19_122 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_19_130 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_167 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_19_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_19_181 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_19_191 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_203 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_19_211 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_223 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_19_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_233 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_19_241 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_250 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_19_258 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_19_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_19_298 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_19_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_30 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_19_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_73 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_19_78 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_1_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_1_144 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_1_150 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_1_162 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_181 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_193 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_205 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_1_217 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_1_223 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_237 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_249 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_261 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_27 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_1_273 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_1_279 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_1_293 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_1_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_1_301 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_1_328 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_1_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_1_39 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_1_47 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_1_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_1_66 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_1_98 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_20_134 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_20_144 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_148 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_20_152 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_174 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_181 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_188 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_20_205 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_211 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_20_240 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_20_247 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_251 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_20_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_20_45 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_20_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_20_65 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_72 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_20_77 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_20_83 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_20_92 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_111 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_21_116 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_124 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_21_149 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_21_175 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_179 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_21_183 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_191 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_21_220 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_21_277 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_21_288 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_292 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_21_33 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_21_331 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_44 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_21_53 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_61 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_21_69 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_21_83 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_87 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_21_92 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_21_98 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_22_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_22_144 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_22_150 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_22_158 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_22_190 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_22_234 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_22_240 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_22_250 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_22_303 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_22_307 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_22_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_22_54 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_22_72 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_22_82 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_11 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_23_138 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_23_152 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_156 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_163 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_167 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_23_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_23_196 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_23_208 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_212 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_23_243 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_23_270 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_23_275 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_279 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_295 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_23_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_23_300 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_23_312 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_23_321 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_23_333 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_23_48 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_23_67 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_23_73 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_23_81 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_24_108 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_24_120 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_24_126 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_24_134 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_24_144 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_24_166 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_24_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_24_280 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_24_286 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_24_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_24_292 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_24_305 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_24_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_24_37 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_24_44 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_24_56 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_24_64 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_24_81 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_24_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_24_91 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_24_96 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_25_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_25_148 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_25_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_25_152 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_25_159 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_25_167 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_25_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_25_182 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_25_187 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_25_204 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_25_212 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_25_221 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_25_237 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_25_25 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_25_251 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_25_263 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_25_269 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_25_277 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_25_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_25_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_25_330 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_25_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_25_63 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_25_71 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_25_79 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_25_83 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_26_105 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_109 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_139 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_26_150 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_154 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_26_168 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_172 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_26_19 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_26_194 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_26_201 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_212 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_26_218 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_26_228 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_232 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_26_256 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_260 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_26_264 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_27 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_297 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_26_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_303 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_26_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_26_39 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_26_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_27_11 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_27_120 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_27_151 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_27_163 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_27_179 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_27_215 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_27_229 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_27_241 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_27_246 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_27_258 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_27_262 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_27_271 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_27_279 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_27_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_27_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_27_331 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_27_42 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_27_46 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_27_54 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_27_63 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_27_80 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_27_86 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_135 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_28_148 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_152 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_181 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_192 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_28_200 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_208 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_28_241 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_28_250 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_28_253 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_28_262 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_28_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_28_293 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_307 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_33 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_28_79 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_28_83 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_28_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_28_99 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_106 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_29_110 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_29_116 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_120 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_29_133 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_137 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_29_156 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_160 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_29_164 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_29_172 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_178 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_29_208 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_29_220 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_29_23 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_234 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_29_240 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_29_276 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_29_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_29_292 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_29_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_29_328 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_29_50 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_29_7 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_29_78 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_29_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_29_98 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_2_129 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_2_135 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_2_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_2_170 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_2_182 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_2_194 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_2_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_2_230 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_2_234 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_2_242 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_2_250 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_2_253 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_2_259 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_2_27 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_2_285 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_2_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_2_293 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_2_299 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_2_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_2_307 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_2_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_2_321 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_2_333 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_2_41 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_2_79 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_2_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_2_94 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_30_130 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_30_136 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_30_147 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_30_156 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_30_185 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_30_222 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_30_237 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_30_253 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_30_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_30_294 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_30_302 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_30_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_30_35 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_30_71 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_30_79 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_30_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_30_90 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_30_96 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_31_102 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_31_110 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_31_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_31_125 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_31_133 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_31_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_31_173 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_31_213 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_31_217 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_31_254 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_31_262 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_31_268 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_31_272 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_31_289 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_31_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_31_302 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_31_306 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_31_41 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_31_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_31_87 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_31_98 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_32_104 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_32_136 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_32_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_32_146 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_32_151 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_32_155 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_32_176 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_32_188 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_32_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_32_215 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_32_243 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_32_251 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_32_264 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_32_275 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_32_294 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_32_303 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_32_312 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_32_327 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_32_54 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_32_71 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_32_79 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_32_90 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_33_110 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_33_165 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_33_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_33_213 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_33_220 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_33_271 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_33_275 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_33_28 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_33_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_33_290 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_33_298 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_33_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_33_308 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_33_312 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_33_328 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_33_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_33_43 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_33_50 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_33_68 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_33_76 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_33_9 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_33_92 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_34_105 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_34_131 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_34_139 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_34_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_34_181 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_34_195 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_34_206 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_34_232 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_34_244 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_34_265 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_34_271 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_34_328 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_34_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_34_54 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_34_78 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_34_88 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_34_93 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_35_109 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_35_11 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_35_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_35_125 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_35_137 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_35_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_35_190 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_35_196 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_35_22 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_35_222 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_35_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_35_242 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_35_275 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_35_28 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_35_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_35_306 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_35_40 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_35_48 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_35_52 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_35_60 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_35_67 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_35_75 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_35_84 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_35_90 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_35_95 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_36_121 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_36_154 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_36_187 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_36_221 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_36_233 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_36_250 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_36_285 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_36_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_36_326 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_36_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_36_38 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_36_65 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_36_74 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_36_80 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_37_102 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_37_110 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_37_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_37_161 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_37_181 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_37_223 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_37_229 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_37_237 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_37_272 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_37_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_37_54 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_37_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_37_95 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_100 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_106 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_38_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_38_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_38_203 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_25 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_38_278 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_38_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_38_323 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_38_40 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_48 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_38_54 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_38_66 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_70 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_76 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_38_82 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_88 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_38_94 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_3_105 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_3_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_3_121 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_3_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_3_167 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_3_181 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_3_193 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_3_203 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_3_211 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_3_221 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_3_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_3_27 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_3_287 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_3_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_3_313 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_3_325 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_3_333 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_3_55 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_3_83 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_3_89 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_3_94 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_3_98 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_4_104 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_4_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_4_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_4_180 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_4_188 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_4_241 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_4_253 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_4_266 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_4_27 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_4_299 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_4_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_4_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_4_58 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_4_66 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_4_89 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_5_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_5_140 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_5_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_5_167 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_5_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_5_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_5_204 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_5_208 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_5_219 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_5_223 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_5_233 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_5_285 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_5_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_5_304 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_5_330 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_5_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_5_41 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_5_51 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_5_68 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_6_112 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_6_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_158 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_170 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_6_221 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_6_250 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_6_257 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_6_268 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_6_280 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_6_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_290 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_6_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_6_300 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_304 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_33 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_6_44 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_51 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_6_60 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_6_67 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_6_80 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_6_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_7_100 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_7_138 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_7_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_7_169 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_7_176 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_7_184 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_7_199 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_7_225 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_7_238 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_7_251 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_7_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_7_285 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_7_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_7_311 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_7_325 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_7_333 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_7_47 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_7_67 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_8_102 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_8_11 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_8_141 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_8_186 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_8_192 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_8_197 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_8_206 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_8_213 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_8_226 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_8_245 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_8_26 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_8_269 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_8_277 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_8_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_8_291 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_8_297 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_8_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_8_302 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_8_307 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_8_309 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_8_329 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_8_66 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_8_82 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_8_88 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_9_103 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_111 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_9_113 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_119 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_9_137 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_219 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_232 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_9_24 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_9_245 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_251 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_9_257 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_274 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_2 FILLER_9_281 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_9_290 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_4 FILLER_9_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_9_30 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_6 FILLER_9_310 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_8 FILLER_9_326 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_334 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 FILLER_9_38 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_55 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_12 FILLER_9_61 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_7 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__fill_1 FILLER_9_73 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_0_Left_39 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_0_Right_0 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_10_Left_49 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_10_Right_10 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_11_Left_50 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_11_Right_11 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_12_Left_51 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_12_Right_12 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_13_Left_52 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_13_Right_13 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_14_Left_53 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_14_Right_14 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_15_Left_54 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_15_Right_15 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_16_Left_55 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_16_Right_16 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_17_Left_56 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_17_Right_17 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_18_Left_57 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_18_Right_18 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_19_Left_58 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_19_Right_19 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_1_Left_40 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_1_Right_1 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_20_Left_59 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_20_Right_20 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_21_Left_60 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_21_Right_21 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_22_Left_61 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_22_Right_22 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_23_Left_62 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_23_Right_23 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_24_Left_63 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_24_Right_24 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_25_Left_64 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_25_Right_25 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_26_Left_65 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_26_Right_26 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_27_Left_66 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_27_Right_27 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_28_Left_67 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_28_Right_28 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_29_Left_68 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_29_Right_29 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_2_Left_41 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_2_Right_2 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_30_Left_69 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_30_Right_30 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_31_Left_70 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_31_Right_31 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_32_Left_71 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_32_Right_32 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_33_Left_72 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_33_Right_33 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_34_Left_73 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_34_Right_34 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_35_Left_74 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_35_Right_35 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_36_Left_75 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_36_Right_36 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_37_Left_76 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_37_Right_37 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_38_Left_77 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_38_Right_38 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_3_Left_42 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_3_Right_3 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_4_Left_43 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_4_Right_4 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_5_Left_44 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_5_Right_5 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_6_Left_45 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_6_Right_6 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_7_Left_46 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_7_Right_7 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_8_Left_47 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_8_Right_8 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_9_Left_48 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_9_Right_9 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_78 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_79 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_80 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_81 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_82 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_83 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_84 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_85 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_86 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_87 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_88 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_138 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_139 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_140 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_141 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_142 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_143 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_144 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_145 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_146 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_147 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_148 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_149 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_150 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_151 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_152 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_153 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_154 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_155 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_156 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_157 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_158 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_159 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_160 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_161 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_162 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_163 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_164 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_165 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_166 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_167 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_168 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_169 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_170 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_171 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_172 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_173 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_174 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_175 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_176 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_17_177 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_17_178 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_17_179 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_17_180 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_17_181 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_182 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_183 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_184 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_185 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_186 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_187 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_19_188 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_19_189 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_19_190 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_19_191 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_19_192 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_89 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_90 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_91 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_92 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_93 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_193 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_194 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_195 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_196 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_197 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_198 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_21_199 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_21_200 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_21_201 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_21_202 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_21_203 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_204 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_205 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_206 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_207 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_208 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_209 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_23_210 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_23_211 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_23_212 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_23_213 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_23_214 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_24_215 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_24_216 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_24_217 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_24_218 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_24_219 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_24_220 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_25_221 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_25_222 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_25_223 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_25_224 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_25_225 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_26_226 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_26_227 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_26_228 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_26_229 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_26_230 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_26_231 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_27_232 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_27_233 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_27_234 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_27_235 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_27_236 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_28_237 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_28_238 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_28_239 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_28_240 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_28_241 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_28_242 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_29_243 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_29_244 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_29_245 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_29_246 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_29_247 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_94 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_95 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_96 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_97 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_98 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_99 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_30_248 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_30_249 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_30_250 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_30_251 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_30_252 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_30_253 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_31_254 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_31_255 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_31_256 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_31_257 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_31_258 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_32_259 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_32_260 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_32_261 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_32_262 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_32_263 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_32_264 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_33_265 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_33_266 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_33_267 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_33_268 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_33_269 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_34_270 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_34_271 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_34_272 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_34_273 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_34_274 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_34_275 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_35_276 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_35_277 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_35_278 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_35_279 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_35_280 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_36_281 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_36_282 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_36_283 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_36_284 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_36_285 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_36_286 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_37_287 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_37_288 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_37_289 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_37_290 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_37_291 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_292 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_293 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_294 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_295 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_296 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_297 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_298 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_299 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_300 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_301 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_38_302 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_100 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_101 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_102 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_103 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_104 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_105 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_106 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_107 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_108 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_109 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_110 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_111 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_112 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_113 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_114 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_115 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_116 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_117 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_118 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_119 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_120 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_121 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_122 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_123 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_124 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_125 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_126 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_127 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_128 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_129 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_130 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_131 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_132 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_133 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_134 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_135 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_136 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_137 (.VGND(VGND),
    .VPWR(VPWR));
 sky130_fd_sc_hd__inv_1 _comb_0000_ (.A(\u_uart_rx.state[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0016_));
 sky130_fd_sc_hd__inv_1 _comb_0001_ (.A(\u_baud_gen.cnt[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0017_));
 sky130_fd_sc_hd__inv_1 _comb_0002_ (.A(\u_uart_tx.shreg[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0018_));
 sky130_fd_sc_hd__a21o_1 _comb_0003_ (.A1(\u_baud_gen.cnt[8] ),
    .A2(_n0019_),
    .B1(\u_baud_gen.cnt[9] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0020_));
 sky130_fd_sc_hd__nand2_1 _comb_0004_ (.A(_n0021_),
    .B(_n0020_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0022_));
 sky130_fd_sc_hd__a31oi_1 _comb_0005_ (.A1(\u_apb_regs.baud_reg[8] ),
    .A2(\u_apb_regs.baud_reg[7] ),
    .A3(_n0023_),
    .B1(\u_apb_regs.baud_reg[9] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0024_));
 sky130_fd_sc_hd__nor2_1 _comb_0006_ (.A(_n0025_),
    .B(_n0024_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0026_));
 sky130_fd_sc_hd__o22ai_1 _comb_0007_ (.A1(_n0027_),
    .A2(_n0028_),
    .B1(_n0022_),
    .B2(_n0026_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0029_));
 sky130_fd_sc_hd__a21oi_1 _comb_0008_ (.A1(_n0030_),
    .A2(_n0031_),
    .B1(_n0029_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0032_));
 sky130_fd_sc_hd__nand2_1 _comb_0009_ (.A(_n0022_),
    .B(_n0026_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0033_));
 sky130_fd_sc_hd__nor2_1 _comb_0010_ (.A(net175),
    .B(_n0035_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0036_));
 sky130_fd_sc_hd__o221ai_1 _comb_0011_ (.A1(_n0037_),
    .A2(_n0038_),
    .B1(net175),
    .B2(_n0035_),
    .C1(_n0033_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0039_));
 sky130_fd_sc_hd__nor3b_1 _comb_0012_ (.A(_n0032_),
    .B(_n0039_),
    .C_N(_n0040_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0041_));
 sky130_fd_sc_hd__inv_1 _comb_0013_ (.A(net71),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0042_));
 sky130_fd_sc_hd__nand2_1 _comb_0014_ (.A(_n0043_),
    .B(_n0044_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0045_));
 sky130_fd_sc_hd__o21ai_1 _comb_0015_ (.A1(_n0040_),
    .A2(_n0036_),
    .B1(_n0045_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0046_));
 sky130_fd_sc_hd__o22a_1 _comb_0016_ (.A1(_n0043_),
    .A2(_n0044_),
    .B1(_n0041_),
    .B2(_n0046_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0047_));
 sky130_fd_sc_hd__nand2_1 _comb_0017_ (.A(\u_uart_rx.state[1] ),
    .B(_n0048_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0049_));
 sky130_fd_sc_hd__nor2_1 _comb_0018_ (.A(\u_uart_rx.state[2] ),
    .B(_n0050_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0051_));
 sky130_fd_sc_hd__and3_1 _comb_0019_ (.A(\u_uart_rx.state[2] ),
    .B(_n0016_),
    .C(_n0050_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0052_));
 sky130_fd_sc_hd__nor3_1 _comb_0020_ (.A(\u_uart_rx.rx_valid ),
    .B(_n0051_),
    .C(_n0052_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0053_));
 sky130_fd_sc_hd__and2_1 _comb_0021_ (.A(\u_uart_tx.tx_done ),
    .B(_n0053_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0054_));
 sky130_fd_sc_hd__a32oi_2 _comb_0022_ (.A1(\u_sync_rx.sync_out ),
    .A2(_n0048_),
    .A3(_n0054_),
    .B1(\u_uart_tx.tx_done ),
    .B2(net74),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0055_));
 sky130_fd_sc_hd__or3b_1 _comb_0023_ (.A(dft_hf_0_b4),
    .B(_n0047_),
    .C_N(net38),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0057_));
 sky130_fd_sc_hd__inv_1 _comb_0024_ (.A(\u_uart_tx.shreg[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0058_));
 sky130_fd_sc_hd__nor2_1 _comb_0025_ (.A(_n0059_),
    .B(_n0057_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0060_));
 sky130_fd_sc_hd__nand2_1 _comb_0026_ (.A(\u_spi2apb.data_sr[4] ),
    .B(dft_hf_1_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0062_));
 sky130_fd_sc_hd__inv_1 _comb_0027_ (.A(_n0062_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0063_));
 sky130_fd_sc_hd__nand2b_1 _comb_0028_ (.A_N(\u_spi2apb.data_sr[15] ),
    .B(dft_hf_1_b5),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0064_));
 sky130_fd_sc_hd__nor2_1 _comb_0029_ (.A(_n0065_),
    .B(_n0057_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0066_));
 sky130_fd_sc_hd__nor2_1 _comb_0030_ (.A(_n0067_),
    .B(_n0057_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0068_));
 sky130_fd_sc_hd__nand2b_1 _comb_0031_ (.A_N(\u_spi2apb.sclk_prev ),
    .B(\u_spi2apb.u_sync_sclk.sync_out ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0069_));
 sky130_fd_sc_hd__nor2_1 _comb_0032_ (.A(\u_spi2apb.u_sync_cs.sync_out ),
    .B(_n0069_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0070_));
 sky130_fd_sc_hd__or2_1 _comb_0033_ (.A(\u_spi2apb.u_sync_cs.sync_out ),
    .B(_n0069_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0071_));
 sky130_fd_sc_hd__nand2_1 _comb_0034_ (.A(\u_spi2apb.bit_cnt[5] ),
    .B(\u_spi2apb.bit_cnt[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0072_));
 sky130_fd_sc_hd__nor2_1 _comb_0035_ (.A(\u_spi2apb.addr_idx_reg[2] ),
    .B(\u_spi2apb.addr_idx_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0073_));
 sky130_fd_sc_hd__a31oi_1 _comb_0036_ (.A1(\u_spi2apb.bit_cnt[5] ),
    .A2(\u_spi2apb.bit_cnt[4] ),
    .A3(\u_spi2apb.bit_cnt[3] ),
    .B1(_n0071_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0074_));
 sky130_fd_sc_hd__nor2_1 _comb_0037_ (.A(\u_spi2apb.u_sync_cs.sync_out ),
    .B(net45),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0075_));
 sky130_fd_sc_hd__and3_1 _comb_0038_ (.A(\u_spi2apb.bit_cnt[1] ),
    .B(\u_spi2apb.bit_cnt[2] ),
    .C(\u_spi2apb.bit_cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0076_));
 sky130_fd_sc_hd__nand2_1 _comb_0039_ (.A(\u_spi2apb.bit_cnt[3] ),
    .B(_n0076_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0077_));
 sky130_fd_sc_hd__nand3_1 _comb_0040_ (.A(\u_spi2apb.bit_cnt[4] ),
    .B(\u_spi2apb.bit_cnt[3] ),
    .C(_n0076_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0078_));
 sky130_fd_sc_hd__a21o_1 _comb_0041_ (.A1(_n0074_),
    .A2(_n0078_),
    .B1(net40),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0079_));
 sky130_fd_sc_hd__nor2_1 _comb_0042_ (.A(_n0071_),
    .B(_n0077_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0080_));
 sky130_fd_sc_hd__o21a_1 _comb_0043_ (.A1(\u_spi2apb.bit_cnt[4] ),
    .A2(_n0080_),
    .B1(_n0079_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0081_));
 sky130_fd_sc_hd__nor2_1 _comb_0044_ (.A(\u_spi2apb.bit_cnt[5] ),
    .B(\u_spi2apb.bit_cnt[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0082_));
 sky130_fd_sc_hd__nor3_1 _comb_0045_ (.A(\u_spi2apb.bit_cnt[5] ),
    .B(\u_spi2apb.bit_cnt[4] ),
    .C(\u_spi2apb.bit_cnt[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0083_));
 sky130_fd_sc_hd__and4_1 _comb_0046_ (.A(\u_spi2apb.addr_idx_reg[0] ),
    .B(\u_spi2apb.pwrite ),
    .C(\u_spi2apb.addr_idx_reg[1] ),
    .D(_n0073_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0084_));
 sky130_fd_sc_hd__and3_1 _comb_0047_ (.A(_n0070_),
    .B(_n0076_),
    .C(_n0083_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0085_));
 sky130_fd_sc_hd__nand4b_1 _comb_0048_ (.A_N(\u_spi2apb.bit_cnt[3] ),
    .B(_n0070_),
    .C(_n0076_),
    .D(_n0082_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0086_));
 sky130_fd_sc_hd__nor2_2 _comb_0049_ (.A(_n0087_),
    .B(_n0085_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0088_));
 sky130_fd_sc_hd__and2_1 _comb_0050_ (.A(net129),
    .B(dft_hf_2_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0089_));
 sky130_fd_sc_hd__and2_1 _comb_0051_ (.A(\u_uart_rx.data_work[4] ),
    .B(dft_hf_1_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0090_));
 sky130_fd_sc_hd__nor3_1 _comb_0052_ (.A(net74),
    .B(dft_hf_0_b2),
    .C(_n0091_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0092_));
 sky130_fd_sc_hd__or3_1 _comb_0053_ (.A(net74),
    .B(dft_hf_0_b2),
    .C(_n0091_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0093_));
 sky130_fd_sc_hd__nand2_1 _comb_0054_ (.A(_n0094_),
    .B(_n0092_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0095_));
 sky130_fd_sc_hd__nand2_1 _comb_0055_ (.A(\u_uart_rx.tick_count[3] ),
    .B(_n0096_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0097_));
 sky130_fd_sc_hd__nand2_1 _comb_0056_ (.A(_n0098_),
    .B(\u_uart_rx.stop_two_q ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0099_));
 sky130_fd_sc_hd__and2_1 _comb_0057_ (.A(\u_spi2apb.psel ),
    .B(\u_spi2apb.penable ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0087_));
 sky130_fd_sc_hd__nand4_1 _comb_0058_ (.A(\u_uart_rx.tick_count[3] ),
    .B(_n0096_),
    .C(_n0052_),
    .D(_n0099_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0100_));
 sky130_fd_sc_hd__nor2_1 _comb_0059_ (.A(_n0095_),
    .B(_n0100_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0101_));
 sky130_fd_sc_hd__nand2b_1 _comb_0060_ (.A_N(\u_spi2apb.data_sr[12] ),
    .B(dft_hf_1_b5),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0102_));
 sky130_fd_sc_hd__and2_1 _comb_0061_ (.A(\u_spi2apb.data_sr[10] ),
    .B(dft_hf_1_b5),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0103_));
 sky130_fd_sc_hd__mux2_1 _comb_0062_ (.A0(\u_spi2apb.addr_idx_reg[2] ),
    .A1(\u_spi2apb.data_sr[1] ),
    .S(net44),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0104_));
 sky130_fd_sc_hd__nor3b_1 _comb_0063_ (.A(\u_uart_tx.state[2] ),
    .B(\u_uart_tx.state[1] ),
    .C_N(net176),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0105_));
 sky130_fd_sc_hd__nand2b_1 _comb_0064_ (.A_N(\u_sync_cts.sync_out ),
    .B(net75),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0106_));
 sky130_fd_sc_hd__nor2b_1 _comb_0065_ (.A(\u_uart_tx.state[1] ),
    .B_N(\u_uart_tx.state[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0107_));
 sky130_fd_sc_hd__nor2_1 _comb_0066_ (.A(net73),
    .B(\u_uart_tx.state[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0108_));
 sky130_fd_sc_hd__nor2_1 _comb_0067_ (.A(\u_uart_tx.state[2] ),
    .B(_n0108_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0109_));
 sky130_fd_sc_hd__nand2_1 _comb_0068_ (.A(\u_spi2apb.psel ),
    .B(\u_spi2apb.penable ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0110_));
 sky130_fd_sc_hd__o21ai_1 _comb_0069_ (.A1(_n0107_),
    .A2(_n0109_),
    .B1(net75),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0111_));
 sky130_fd_sc_hd__a21oi_1 _comb_0070_ (.A1(net70),
    .A2(_n0106_),
    .B1(_n0111_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0112_));
 sky130_fd_sc_hd__nor2_1 _comb_0071_ (.A(dft_hf_0_b1),
    .B(_n0112_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0113_));
 sky130_fd_sc_hd__nor3_1 _comb_0072_ (.A(\u_uart_tx.state[2] ),
    .B(net176),
    .C(\u_uart_tx.state[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0114_));
 sky130_fd_sc_hd__nand2_1 _comb_0073_ (.A(dft_hf_1_b1),
    .B(net67),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0115_));
 sky130_fd_sc_hd__nand2b_1 _comb_0074_ (.A_N(\u_spi2apb.addr_idx_reg[3] ),
    .B(\u_spi2apb.addr_idx_reg[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0116_));
 sky130_fd_sc_hd__nand2b_1 _comb_0075_ (.A_N(\u_spi2apb.addr_idx_reg[1] ),
    .B(\u_spi2apb.addr_idx_reg[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0117_));
 sky130_fd_sc_hd__nor2_2 _comb_0076_ (.A(_n0116_),
    .B(_n0117_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0118_));
 sky130_fd_sc_hd__nand2b_1 _comb_0077_ (.A_N(\u_spi2apb.addr_idx_reg[0] ),
    .B(\u_spi2apb.addr_idx_reg[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0119_));
 sky130_fd_sc_hd__nor3_2 _comb_0078_ (.A(\u_spi2apb.addr_idx_reg[2] ),
    .B(\u_spi2apb.addr_idx_reg[3] ),
    .C(_n0119_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0120_));
 sky130_fd_sc_hd__nand4_1 _comb_0079_ (.A(\u_spi2apb.pwrite ),
    .B(\u_spi2apb.data_sr[8] ),
    .C(_n0084_),
    .D(_n0087_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0061_));
 sky130_fd_sc_hd__inv_1 _comb_0080_ (.A(net55),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0121_));
 sky130_fd_sc_hd__nor2_1 _comb_0081_ (.A(_n0118_),
    .B(_n0120_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0122_));
 sky130_fd_sc_hd__nor3_1 _comb_0082_ (.A(\u_spi2apb.addr_idx_reg[2] ),
    .B(\u_spi2apb.addr_idx_reg[3] ),
    .C(_n0117_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0123_));
 sky130_fd_sc_hd__nor3_2 _comb_0083_ (.A(\u_spi2apb.addr_idx_reg[0] ),
    .B(\u_spi2apb.addr_idx_reg[1] ),
    .C(_n0116_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0124_));
 sky130_fd_sc_hd__nor2_1 _comb_0084_ (.A(net54),
    .B(_n0124_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0125_));
 sky130_fd_sc_hd__o21ai_1 _comb_0085_ (.A1(_n0054_),
    .A2(_n0122_),
    .B1(_n0125_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0126_));
 sky130_fd_sc_hd__nor3b_2 _comb_0086_ (.A(\u_spi2apb.addr_idx_reg[0] ),
    .B(\u_spi2apb.addr_idx_reg[1] ),
    .C_N(_n0073_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0127_));
 sky130_fd_sc_hd__inv_1 _comb_0087_ (.A(net50),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0128_));
 sky130_fd_sc_hd__nand2_1 _comb_0088_ (.A(\u_spi2apb.pwrite ),
    .B(_n0127_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0129_));
 sky130_fd_sc_hd__nand3b_1 _comb_0089_ (.A_N(\u_spi2apb.data_sr[8] ),
    .B(_n0084_),
    .C(\u_spi2apb.data_sr[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0130_));
 sky130_fd_sc_hd__inv_2 _comb_0090_ (.A(dft_hf_1_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0056_));
 sky130_fd_sc_hd__a21oi_1 _comb_0091_ (.A1(_n0129_),
    .A2(_n0130_),
    .B1(\u_uart_tx.tx_done ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0131_));
 sky130_fd_sc_hd__or4_1 _comb_0092_ (.A(\u_spi2apb.data_sr[0] ),
    .B(\u_spi2apb.data_sr[10] ),
    .C(\u_spi2apb.data_sr[6] ),
    .D(\u_spi2apb.data_sr[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0132_));
 sky130_fd_sc_hd__nand2b_1 _comb_0093_ (.A_N(\u_spi2apb.data_sr[2] ),
    .B(\u_spi2apb.pwrite ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0133_));
 sky130_fd_sc_hd__nor2_1 _comb_0094_ (.A(\u_spi2apb.data_sr[8] ),
    .B(\u_spi2apb.data_sr[9] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0134_));
 sky130_fd_sc_hd__nor2_1 _comb_0095_ (.A(\u_spi2apb.data_sr[11] ),
    .B(\u_spi2apb.data_sr[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0135_));
 sky130_fd_sc_hd__nor3_1 _comb_0096_ (.A(\u_spi2apb.data_sr[4] ),
    .B(\u_spi2apb.data_sr[3] ),
    .C(\u_spi2apb.data_sr[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0136_));
 sky130_fd_sc_hd__nand3_1 _comb_0097_ (.A(_n0134_),
    .B(_n0135_),
    .C(_n0136_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0137_));
 sky130_fd_sc_hd__or4_1 _comb_0098_ (.A(_n0117_),
    .B(_n0132_),
    .C(_n0133_),
    .D(_n0137_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0138_));
 sky130_fd_sc_hd__a21oi_1 _comb_0099_ (.A1(\u_spi2apb.addr_idx_reg[0] ),
    .A2(\u_spi2apb.addr_idx_reg[1] ),
    .B1(\u_spi2apb.addr_idx_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0139_));
 sky130_fd_sc_hd__a21oi_1 _comb_0100_ (.A1(_n0138_),
    .A2(_n0139_),
    .B1(_n0073_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0140_));
 sky130_fd_sc_hd__nand2b_1 _comb_0101_ (.A_N(net76),
    .B(\u_uart_rx.rx_prev ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0141_));
 sky130_fd_sc_hd__a211oi_1 _comb_0102_ (.A1(\u_spi2apb.pwrite ),
    .A2(_n0126_),
    .B1(_n0131_),
    .C1(_n0140_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0142_));
 sky130_fd_sc_hd__nand3_1 _comb_0103_ (.A(\u_spi2apb.pwrite ),
    .B(_n0087_),
    .C(net36),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0143_));
 sky130_fd_sc_hd__nor3_1 _comb_0104_ (.A(\u_apb_regs.cfg_reg[5] ),
    .B(_n0130_),
    .C(net33),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0144_));
 sky130_fd_sc_hd__nor2_1 _comb_0105_ (.A(_n0115_),
    .B(net25),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0145_));
 sky130_fd_sc_hd__and2_1 _comb_0106_ (.A(\u_uart_tx.tick_cnt[1] ),
    .B(\u_uart_tx.tick_cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0146_));
 sky130_fd_sc_hd__nand2_1 _comb_0107_ (.A(\u_uart_tx.tick_cnt[1] ),
    .B(\u_uart_tx.tick_cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0147_));
 sky130_fd_sc_hd__nand2_1 _comb_0108_ (.A(\u_uart_tx.tick_cnt[2] ),
    .B(_n0146_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0148_));
 sky130_fd_sc_hd__nand4_1 _comb_0109_ (.A(\u_uart_tx.tick_cnt[2] ),
    .B(\u_uart_tx.tick_cnt[3] ),
    .C(net75),
    .D(_n0146_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0149_));
 sky130_fd_sc_hd__nand2_1 _comb_0110_ (.A(net176),
    .B(_n0107_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0150_));
 sky130_fd_sc_hd__nor2_1 _comb_0111_ (.A(dft_hf_0_b1),
    .B(_n0150_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0151_));
 sky130_fd_sc_hd__inv_1 _comb_0112_ (.A(\u_spi2apb.data_sr[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0152_));
 sky130_fd_sc_hd__nor2_1 _comb_0113_ (.A(\u_uart_rx.state[2] ),
    .B(\u_uart_rx.state[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0048_));
 sky130_fd_sc_hd__a21oi_1 _comb_0114_ (.A1(net49),
    .A2(_n0151_),
    .B1(_n0145_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0153_));
 sky130_fd_sc_hd__nand2_1 _comb_0115_ (.A(dft_hf_1_b0),
    .B(_n0109_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0154_));
 sky130_fd_sc_hd__nand2b_1 _comb_0116_ (.A_N(\u_uart_tx.stop2_r ),
    .B(net176),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0155_));
 sky130_fd_sc_hd__nand3b_1 _comb_0117_ (.A_N(\u_uart_tx.state[0] ),
    .B(dft_hf_1_b0),
    .C(_n0107_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0156_));
 sky130_fd_sc_hd__nand3_1 _comb_0118_ (.A(dft_hf_1_b0),
    .B(_n0107_),
    .C(_n0155_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0157_));
 sky130_fd_sc_hd__nand3_1 _comb_0119_ (.A(_n0153_),
    .B(_n0154_),
    .C(_n0157_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0158_));
 sky130_fd_sc_hd__a21oi_1 _comb_0120_ (.A1(_n0105_),
    .A2(_n0106_),
    .B1(_n0114_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0159_));
 sky130_fd_sc_hd__nand2_1 _comb_0121_ (.A(_n0150_),
    .B(_n0159_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0160_));
 sky130_fd_sc_hd__nor2b_1 _comb_0122_ (.A(\u_uart_tx.state[2] ),
    .B_N(\u_uart_tx.state[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0161_));
 sky130_fd_sc_hd__nand2b_1 _comb_0123_ (.A_N(\u_uart_tx.state[2] ),
    .B(\u_uart_tx.state[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0162_));
 sky130_fd_sc_hd__nor3_1 _comb_0124_ (.A(\u_uart_rx.state[2] ),
    .B(\u_uart_rx.state[0] ),
    .C(\u_uart_rx.state[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0163_));
 sky130_fd_sc_hd__nor2_2 _comb_0125_ (.A(dft_hf_0_b1),
    .B(_n0162_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0164_));
 sky130_fd_sc_hd__o21ai_1 _comb_0126_ (.A1(dft_hf_0_b1),
    .A2(_n0162_),
    .B1(_n0156_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0165_));
 sky130_fd_sc_hd__a22oi_1 _comb_0127_ (.A1(dft_hf_1_b0),
    .A2(_n0160_),
    .B1(_n0165_),
    .B2(net49),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0166_));
 sky130_fd_sc_hd__a31oi_1 _comb_0128_ (.A1(_n0153_),
    .A2(_n0154_),
    .A3(_n0157_),
    .B1(_n0166_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0167_));
 sky130_fd_sc_hd__nand2_1 _comb_0129_ (.A(_n0113_),
    .B(_n0167_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0168_));
 sky130_fd_sc_hd__nor2_1 _comb_0130_ (.A(_n0116_),
    .B(_n0119_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0169_));
 sky130_fd_sc_hd__nor3_2 _comb_0131_ (.A(_n0116_),
    .B(_n0119_),
    .C(net33),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0170_));
 sky130_fd_sc_hd__nand2_1 _comb_0132_ (.A(\u_spi2apb.data_sr[0] ),
    .B(dft_hf_1_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0171_));
 sky130_fd_sc_hd__nand2_1 _comb_0133_ (.A(net24),
    .B(_n0171_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0172_));
 sky130_fd_sc_hd__o21ai_1 _comb_0134_ (.A1(\u_apb_regs.ier_reg[0] ),
    .A2(net24),
    .B1(_n0172_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0173_));
 sky130_fd_sc_hd__nor3_1 _comb_0135_ (.A(\u_uart_rx.state[2] ),
    .B(_n0016_),
    .C(\u_uart_rx.state[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0174_));
 sky130_fd_sc_hd__nor2_1 _comb_0136_ (.A(dft_hf_0_b4),
    .B(_n0173_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0175_));
 sky130_fd_sc_hd__and2_1 _comb_0137_ (.A(net158),
    .B(dft_hf_2_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0176_));
 sky130_fd_sc_hd__a21oi_1 _comb_0138_ (.A1(\u_spi2apb.bit_cnt[1] ),
    .A2(\u_spi2apb.bit_cnt[0] ),
    .B1(\u_spi2apb.bit_cnt[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0177_));
 sky130_fd_sc_hd__nor2_1 _comb_0139_ (.A(_n0076_),
    .B(_n0177_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0178_));
 sky130_fd_sc_hd__a22o_1 _comb_0140_ (.A1(\u_spi2apb.bit_cnt[2] ),
    .A2(_n0075_),
    .B1(_n0178_),
    .B2(net45),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0179_));
 sky130_fd_sc_hd__mux2_1 _comb_0141_ (.A0(\u_spi2apb.addr_idx_reg[0] ),
    .A1(net98),
    .S(net44),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0180_));
 sky130_fd_sc_hd__nor2_1 _comb_0142_ (.A(\u_baud_gen.cnt[0] ),
    .B(net10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0181_));
 sky130_fd_sc_hd__maj3_1 _comb_0143_ (.A(net76),
    .B(\u_uart_rx.sample_d2 ),
    .C(\u_uart_rx.sample_d1 ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0182_));
 sky130_fd_sc_hd__a21oi_1 _comb_0144_ (.A1(_n0183_),
    .A2(_n0182_),
    .B1(dft_hf_0_b0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0184_));
 sky130_fd_sc_hd__nor2_1 _comb_0145_ (.A(_n0185_),
    .B(_n0057_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0186_));
 sky130_fd_sc_hd__or3_1 _comb_0146_ (.A(\u_uart_rx.state[2] ),
    .B(_n0016_),
    .C(\u_uart_rx.state[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0187_));
 sky130_fd_sc_hd__nor2_1 _comb_0147_ (.A(_n0027_),
    .B(net10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0188_));
 sky130_fd_sc_hd__o21a_1 _comb_0148_ (.A1(_n0189_),
    .A2(_n0047_),
    .B1(net38),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0190_));
 sky130_fd_sc_hd__nor2_1 _comb_0149_ (.A(dft_hf_0_b4),
    .B(_n0190_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0191_));
 sky130_fd_sc_hd__nor2_1 _comb_0150_ (.A(net76),
    .B(_n0187_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0192_));
 sky130_fd_sc_hd__nor2_1 _comb_0151_ (.A(\u_uart_rx.tick_count[3] ),
    .B(_n0193_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0194_));
 sky130_fd_sc_hd__nand2b_1 _comb_0152_ (.A_N(net74),
    .B(net75),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0195_));
 sky130_fd_sc_hd__nor3_1 _comb_0153_ (.A(net76),
    .B(_n0187_),
    .C(_n0195_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0196_));
 sky130_fd_sc_hd__a21oi_1 _comb_0154_ (.A1(_n0194_),
    .A2(_n0196_),
    .B1(dft_hf_0_b0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0197_));
 sky130_fd_sc_hd__nor2_1 _comb_0155_ (.A(dft_hf_0_b0),
    .B(net31),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0198_));
 sky130_fd_sc_hd__a22o_1 _comb_0156_ (.A1(\u_uart_rx.last_bit[0] ),
    .A2(net31),
    .B1(_n0198_),
    .B2(\u_apb_regs.cfg_reg[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0199_));
 sky130_fd_sc_hd__nand2_1 _comb_0157_ (.A(net76),
    .B(_n0174_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0200_));
 sky130_fd_sc_hd__nor2_1 _comb_0158_ (.A(_n0115_),
    .B(_n0158_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0201_));
 sky130_fd_sc_hd__nor2_1 _comb_0159_ (.A(dft_hf_0_b1),
    .B(net12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0202_));
 sky130_fd_sc_hd__a22o_1 _comb_0160_ (.A1(\u_apb_regs.cfg_reg[0] ),
    .A2(net12),
    .B1(_n0202_),
    .B2(\u_uart_tx.last_idx[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0203_));
 sky130_fd_sc_hd__nor2_1 _comb_0161_ (.A(_n0204_),
    .B(net27),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0206_));
 sky130_fd_sc_hd__nor2_1 _comb_0162_ (.A(_n0096_),
    .B(_n0093_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0207_));
 sky130_fd_sc_hd__o22a_1 _comb_0163_ (.A1(\u_uart_rx.tick_count[2] ),
    .A2(_n0206_),
    .B1(_n0207_),
    .B2(net27),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0208_));
 sky130_fd_sc_hd__nor2_1 _comb_0164_ (.A(dft_hf_0_b2),
    .B(_n0174_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0209_));
 sky130_fd_sc_hd__nand2_1 _comb_0165_ (.A(dft_hf_1_b1),
    .B(_n0187_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0210_));
 sky130_fd_sc_hd__nor2_1 _comb_0166_ (.A(_n0187_),
    .B(_n0194_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0211_));
 sky130_fd_sc_hd__nand2_1 _comb_0167_ (.A(_n0187_),
    .B(_n0097_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0212_));
 sky130_fd_sc_hd__nand2_1 _comb_0168_ (.A(\u_uart_rx.tick_count[0] ),
    .B(\u_uart_rx.tick_count[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0204_));
 sky130_fd_sc_hd__nand2_1 _comb_0169_ (.A(_n0200_),
    .B(_n0212_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0213_));
 sky130_fd_sc_hd__nor3_1 _comb_0170_ (.A(_n0195_),
    .B(_n0211_),
    .C(_n0213_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0214_));
 sky130_fd_sc_hd__or2_1 _comb_0171_ (.A(dft_hf_0_b0),
    .B(_n0214_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0215_));
 sky130_fd_sc_hd__xnor2_1 _comb_0172_ (.A(net72),
    .B(\u_uart_rx.last_bit[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0216_));
 sky130_fd_sc_hd__xnor2_1 _comb_0173_ (.A(\u_uart_rx.bit_index[1] ),
    .B(\u_uart_rx.last_bit[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0217_));
 sky130_fd_sc_hd__a31oi_1 _comb_0174_ (.A1(net71),
    .A2(_n0216_),
    .A3(_n0217_),
    .B1(_n0049_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0218_));
 sky130_fd_sc_hd__o21ai_1 _comb_0175_ (.A1(net174),
    .A2(_n0218_),
    .B1(_n0215_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0219_));
 sky130_fd_sc_hd__nand3_1 _comb_0176_ (.A(_n0209_),
    .B(_n0215_),
    .C(_n0218_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0220_));
 sky130_fd_sc_hd__nand2_1 _comb_0177_ (.A(net72),
    .B(_n0219_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0221_));
 sky130_fd_sc_hd__o21ai_1 _comb_0178_ (.A1(net72),
    .A2(_n0220_),
    .B1(_n0221_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0222_));
 sky130_fd_sc_hd__and3_1 _comb_0179_ (.A(\u_uart_rx.tick_count[0] ),
    .B(\u_uart_rx.tick_count[1] ),
    .C(\u_uart_rx.tick_count[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0096_));
 sky130_fd_sc_hd__nand2_1 _comb_0180_ (.A(_n0049_),
    .B(_n0209_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0223_));
 sky130_fd_sc_hd__nand2_1 _comb_0181_ (.A(_n0215_),
    .B(_n0223_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0224_));
 sky130_fd_sc_hd__nor2_1 _comb_0182_ (.A(net177),
    .B(\u_uart_rx.bit_index[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0225_));
 sky130_fd_sc_hd__nand2_1 _comb_0183_ (.A(net177),
    .B(\u_uart_rx.bit_index[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0226_));
 sky130_fd_sc_hd__nand2b_1 _comb_0184_ (.A_N(_n0225_),
    .B(_n0226_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0227_));
 sky130_fd_sc_hd__nor2b_1 _comb_0185_ (.A(\u_uart_rx.bit_index[1] ),
    .B_N(net177),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0228_));
 sky130_fd_sc_hd__a21oi_1 _comb_0186_ (.A1(_n0042_),
    .A2(_n0228_),
    .B1(net174),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0229_));
 sky130_fd_sc_hd__o21ai_1 _comb_0187_ (.A1(net19),
    .A2(_n0229_),
    .B1(\u_uart_rx.data_work[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0230_));
 sky130_fd_sc_hd__nand2_1 _comb_0188_ (.A(_n0182_),
    .B(_n0228_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0231_));
 sky130_fd_sc_hd__nand2_1 _comb_0189_ (.A(_n0042_),
    .B(net64),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0232_));
 sky130_fd_sc_hd__nand3_1 _comb_0190_ (.A(\u_uart_rx.tick_count[0] ),
    .B(\u_uart_rx.tick_count[1] ),
    .C(\u_uart_rx.tick_count[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0193_));
 sky130_fd_sc_hd__xnor2_1 _comb_0191_ (.A(net178),
    .B(net64),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0233_));
 sky130_fd_sc_hd__nor2_1 _comb_0192_ (.A(net174),
    .B(net19),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0234_));
 sky130_fd_sc_hd__nand2_1 _comb_0193_ (.A(_n0233_),
    .B(_n0234_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0235_));
 sky130_fd_sc_hd__o21ai_1 _comb_0194_ (.A1(_n0231_),
    .A2(_n0235_),
    .B1(_n0230_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0236_));
 sky130_fd_sc_hd__xor2_1 _comb_0195_ (.A(\u_uart_tx.bit_idx[0] ),
    .B(\u_uart_tx.last_idx[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0237_));
 sky130_fd_sc_hd__xor2_1 _comb_0196_ (.A(\u_uart_tx.bit_idx[1] ),
    .B(\u_uart_tx.last_idx[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0238_));
 sky130_fd_sc_hd__nor3_2 _comb_0197_ (.A(_n0239_),
    .B(_n0237_),
    .C(_n0238_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0240_));
 sky130_fd_sc_hd__and3_1 _comb_0198_ (.A(net176),
    .B(dft_hf_1_b0),
    .C(_n0161_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0241_));
 sky130_fd_sc_hd__nand2_1 _comb_0199_ (.A(\u_uart_tx.state[0] ),
    .B(_n0164_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0242_));
 sky130_fd_sc_hd__nor2_1 _comb_0200_ (.A(net48),
    .B(_n0242_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0243_));
 sky130_fd_sc_hd__nand3b_1 _comb_0201_ (.A_N(\u_uart_rx.tick_count[3] ),
    .B(_n0193_),
    .C(\u_uart_rx.rx_prev ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0244_));
 sky130_fd_sc_hd__nor2_1 _comb_0202_ (.A(dft_hf_0_b1),
    .B(_n0161_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0245_));
 sky130_fd_sc_hd__nand2_1 _comb_0203_ (.A(dft_hf_1_b0),
    .B(_n0162_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0246_));
 sky130_fd_sc_hd__a221oi_2 _comb_0204_ (.A1(net49),
    .A2(_n0164_),
    .B1(net48),
    .B2(_n0241_),
    .C1(_n0245_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0247_));
 sky130_fd_sc_hd__nor3_1 _comb_0205_ (.A(_n0149_),
    .B(net48),
    .C(_n0242_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0248_));
 sky130_fd_sc_hd__nor2_1 _comb_0206_ (.A(\u_uart_tx.bit_idx[0] ),
    .B(net18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0249_));
 sky130_fd_sc_hd__a21oi_1 _comb_0207_ (.A1(\u_uart_tx.bit_idx[0] ),
    .A2(net22),
    .B1(_n0249_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0250_));
 sky130_fd_sc_hd__nand2_1 _comb_0208_ (.A(\u_uart_tx.bit_idx[1] ),
    .B(\u_uart_tx.bit_idx[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0251_));
 sky130_fd_sc_hd__nand2_1 _comb_0209_ (.A(_n0241_),
    .B(_n0251_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0252_));
 sky130_fd_sc_hd__a21oi_1 _comb_0210_ (.A1(\u_uart_tx.bit_idx[0] ),
    .A2(_n0248_),
    .B1(\u_uart_tx.bit_idx[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0253_));
 sky130_fd_sc_hd__a21oi_1 _comb_0211_ (.A1(net22),
    .A2(_n0252_),
    .B1(_n0253_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0254_));
 sky130_fd_sc_hd__o21bai_1 _comb_0212_ (.A1(_n0200_),
    .A2(_n0244_),
    .B1_N(net65),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0091_));
 sky130_fd_sc_hd__o22ai_1 _comb_0213_ (.A1(_n0115_),
    .A2(net25),
    .B1(_n0247_),
    .B2(net67),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0255_));
 sky130_fd_sc_hd__a221oi_1 _comb_0214_ (.A1(\u_uart_tx.shreg[1] ),
    .A2(net32),
    .B1(_n0245_),
    .B2(\u_apb_regs.txdata_reg[0] ),
    .C1(net16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0256_));
 sky130_fd_sc_hd__a21oi_1 _comb_0215_ (.A1(_n0018_),
    .A2(net17),
    .B1(_n0256_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0257_));
 sky130_fd_sc_hd__a22oi_1 _comb_0216_ (.A1(\u_uart_tx.shreg[5] ),
    .A2(net32),
    .B1(net30),
    .B2(\u_apb_regs.txdata_reg[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0258_));
 sky130_fd_sc_hd__nand2_1 _comb_0217_ (.A(\u_uart_tx.shreg[4] ),
    .B(net16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0259_));
 sky130_fd_sc_hd__o21ai_1 _comb_0218_ (.A1(net16),
    .A2(_n0258_),
    .B1(_n0259_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0260_));
 sky130_fd_sc_hd__nand2_1 _comb_0219_ (.A(\u_uart_tx.shreg[6] ),
    .B(net32),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0261_));
 sky130_fd_sc_hd__o21ai_1 _comb_0220_ (.A1(\u_apb_regs.cfg_reg[0] ),
    .A2(\u_apb_regs.cfg_reg[1] ),
    .B1(\u_apb_regs.txdata_reg[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0262_));
 sky130_fd_sc_hd__o21ai_1 _comb_0221_ (.A1(_n0246_),
    .A2(_n0262_),
    .B1(_n0261_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0263_));
 sky130_fd_sc_hd__mux2_1 _comb_0222_ (.A0(_n0263_),
    .A1(\u_uart_tx.shreg[5] ),
    .S(net169),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0264_));
 sky130_fd_sc_hd__inv_1 _comb_0223_ (.A(\u_uart_rx.state[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0050_));
 sky130_fd_sc_hd__nor2_1 _comb_0224_ (.A(net75),
    .B(_n0091_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0265_));
 sky130_fd_sc_hd__a32oi_1 _comb_0225_ (.A1(\u_apb_regs.cfg_reg[1] ),
    .A2(\u_apb_regs.txdata_reg[6] ),
    .A3(net30),
    .B1(net32),
    .B2(\u_uart_tx.shreg[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0266_));
 sky130_fd_sc_hd__nand2_1 _comb_0226_ (.A(\u_uart_tx.shreg[6] ),
    .B(net169),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0267_));
 sky130_fd_sc_hd__o21ai_1 _comb_0227_ (.A1(net169),
    .A2(_n0266_),
    .B1(_n0267_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0268_));
 sky130_fd_sc_hd__o41a_1 _comb_0228_ (.A1(\u_apb_regs.baud_reg[15] ),
    .A2(\u_apb_regs.baud_reg[13] ),
    .A3(\u_apb_regs.baud_reg[14] ),
    .A4(\u_apb_regs.baud_reg[12] ),
    .B1(net38),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0269_));
 sky130_fd_sc_hd__and2_1 _comb_0229_ (.A(_n0047_),
    .B(_n0269_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0270_));
 sky130_fd_sc_hd__a31oi_1 _comb_0230_ (.A1(\u_apb_regs.baud_reg[12] ),
    .A2(_n0047_),
    .A3(net38),
    .B1(\u_baud_gen.acc[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0271_));
 sky130_fd_sc_hd__a211oi_1 _comb_0231_ (.A1(_n0272_),
    .A2(_n0270_),
    .B1(_n0271_),
    .C1(dft_hf_0_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0273_));
 sky130_fd_sc_hd__nor2_1 _comb_0232_ (.A(_n0128_),
    .B(net33),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0274_));
 sky130_fd_sc_hd__nor2_1 _comb_0233_ (.A(dft_hf_0_b3),
    .B(_n0274_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0275_));
 sky130_fd_sc_hd__nand2_1 _comb_0234_ (.A(\u_apb_regs.txdata_reg[2] ),
    .B(net170),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0276_));
 sky130_fd_sc_hd__a21oi_1 _comb_0235_ (.A1(_n0141_),
    .A2(net65),
    .B1(_n0265_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0094_));
 sky130_fd_sc_hd__nand2_1 _comb_0236_ (.A(\u_spi2apb.data_sr[2] ),
    .B(dft_hf_1_b1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0277_));
 sky130_fd_sc_hd__o21ai_1 _comb_0237_ (.A1(net170),
    .A2(_n0277_),
    .B1(_n0276_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0278_));
 sky130_fd_sc_hd__a22o_1 _comb_0238_ (.A1(\u_spi2apb.data_sr[3] ),
    .A2(_n0274_),
    .B1(net15),
    .B2(\u_apb_regs.txdata_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0279_));
 sky130_fd_sc_hd__nor2_1 _comb_0239_ (.A(\u_spi2apb.pwrite ),
    .B(_n0110_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0280_));
 sky130_fd_sc_hd__nand2_1 _comb_0240_ (.A(net54),
    .B(net47),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0281_));
 sky130_fd_sc_hd__a21boi_1 _comb_0241_ (.A1(\u_apb_regs.rx_done_reg ),
    .A2(_n0281_),
    .B1_N(\u_uart_rx.rx_valid ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0282_));
 sky130_fd_sc_hd__nor2_1 _comb_0242_ (.A(dft_hf_0_b3),
    .B(net39),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0283_));
 sky130_fd_sc_hd__and2_1 _comb_0243_ (.A(dft_hf_1_b3),
    .B(net39),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0284_));
 sky130_fd_sc_hd__a22o_1 _comb_0244_ (.A1(\u_apb_regs.rxdata_reg[3] ),
    .A2(net173),
    .B1(_n0284_),
    .B2(net117),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0285_));
 sky130_fd_sc_hd__a22o_1 _comb_0245_ (.A1(\u_apb_regs.rxdata_reg[4] ),
    .A2(_n0283_),
    .B1(_n0284_),
    .B2(net105),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0286_));
 sky130_fd_sc_hd__nor3_2 _comb_0246_ (.A(net74),
    .B(dft_hf_0_b2),
    .C(_n0094_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0205_));
 sky130_fd_sc_hd__nor2_1 _comb_0247_ (.A(_n0121_),
    .B(net33),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0287_));
 sky130_fd_sc_hd__nor2_1 _comb_0248_ (.A(dft_hf_0_b3),
    .B(_n0287_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0288_));
 sky130_fd_sc_hd__nand2_1 _comb_0249_ (.A(\u_apb_regs.cfg_reg[0] ),
    .B(net171),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0289_));
 sky130_fd_sc_hd__o21ai_1 _comb_0250_ (.A1(_n0171_),
    .A2(net171),
    .B1(_n0289_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0290_));
 sky130_fd_sc_hd__nand2_1 _comb_0251_ (.A(\u_spi2apb.data_sr[1] ),
    .B(dft_hf_1_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0291_));
 sky130_fd_sc_hd__inv_1 _comb_0252_ (.A(_n0291_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0292_));
 sky130_fd_sc_hd__nand2_1 _comb_0253_ (.A(\u_apb_regs.cfg_reg[1] ),
    .B(net171),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0293_));
 sky130_fd_sc_hd__o21ai_1 _comb_0254_ (.A1(net171),
    .A2(_n0291_),
    .B1(_n0293_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0294_));
 sky130_fd_sc_hd__nand2_1 _comb_0255_ (.A(\u_apb_regs.cfg_reg[2] ),
    .B(net171),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0295_));
 sky130_fd_sc_hd__o21ai_1 _comb_0256_ (.A1(_n0277_),
    .A2(net171),
    .B1(_n0295_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0296_));
 sky130_fd_sc_hd__nand2b_1 _comb_0257_ (.A_N(\u_uart_rx.rx_prev ),
    .B(net76),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0297_));
 sky130_fd_sc_hd__o21ai_1 _comb_0258_ (.A1(\u_apb_regs.cfg_reg[3] ),
    .A2(_n0287_),
    .B1(dft_hf_1_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0298_));
 sky130_fd_sc_hd__a21oi_1 _comb_0259_ (.A1(_n0152_),
    .A2(_n0287_),
    .B1(_n0298_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0299_));
 sky130_fd_sc_hd__nand2_1 _comb_0260_ (.A(\u_apb_regs.cfg_reg[4] ),
    .B(net171),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0300_));
 sky130_fd_sc_hd__o21ai_1 _comb_0261_ (.A1(_n0062_),
    .A2(net171),
    .B1(_n0300_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0301_));
 sky130_fd_sc_hd__nand2_1 _comb_0262_ (.A(\u_spi2apb.data_sr[5] ),
    .B(dft_hf_1_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0302_));
 sky130_fd_sc_hd__inv_1 _comb_0263_ (.A(_n0302_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0303_));
 sky130_fd_sc_hd__nand2_1 _comb_0264_ (.A(\u_apb_regs.cfg_reg[5] ),
    .B(_n0288_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0304_));
 sky130_fd_sc_hd__o21ai_1 _comb_0265_ (.A1(_n0288_),
    .A2(_n0302_),
    .B1(_n0304_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0305_));
 sky130_fd_sc_hd__nor2_1 _comb_0266_ (.A(\u_spi2apb.bit_cnt[3] ),
    .B(_n0076_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0306_));
 sky130_fd_sc_hd__inv_1 _comb_0267_ (.A(_n0306_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0307_));
 sky130_fd_sc_hd__nand3_2 _comb_0268_ (.A(_n0141_),
    .B(_n0205_),
    .C(_n0297_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0308_));
 sky130_fd_sc_hd__a32o_1 _comb_0269_ (.A1(_n0074_),
    .A2(_n0077_),
    .A3(_n0307_),
    .B1(net40),
    .B2(\u_spi2apb.bit_cnt[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0309_));
 sky130_fd_sc_hd__and2_1 _comb_0270_ (.A(\u_uart_rx.data_work[7] ),
    .B(dft_hf_1_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0310_));
 sky130_fd_sc_hd__mux2_1 _comb_0271_ (.A0(\u_spi2apb.addr_idx_reg[3] ),
    .A1(\u_spi2apb.data_sr[2] ),
    .S(net44),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0311_));
 sky130_fd_sc_hd__xor2_1 _comb_0272_ (.A(\u_spi2apb.bit_cnt[5] ),
    .B(\u_spi2apb.bit_cnt[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0312_));
 sky130_fd_sc_hd__nand2b_1 _comb_0273_ (.A_N(\u_spi2apb.u_sync_sclk.sync_out ),
    .B(\u_spi2apb.sclk_prev ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0313_));
 sky130_fd_sc_hd__nor2_1 _comb_0274_ (.A(\u_spi2apb.u_sync_cs.sync_out ),
    .B(_n0313_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0314_));
 sky130_fd_sc_hd__nor2_1 _comb_0275_ (.A(\u_spi2apb.cmd_err_reg ),
    .B(\u_spi2apb.rw_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0315_));
 sky130_fd_sc_hd__nand4_1 _comb_0276_ (.A(\u_spi2apb.data_sr[31] ),
    .B(_n0312_),
    .C(_n0314_),
    .D(_n0315_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0316_));
 sky130_fd_sc_hd__nor2b_2 _comb_0277_ (.A(\u_spi2apb.u_sync_cs.sync_out ),
    .B_N(\u_spi2apb.miso_q ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(net63));
 sky130_fd_sc_hd__mux2i_1 _comb_0278_ (.A0(\u_spi2apb.cmd_err_reg ),
    .A1(\u_spi2apb.pslverr_lat ),
    .S(\u_spi2apb.bit_cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0317_));
 sky130_fd_sc_hd__or3_1 _comb_0279_ (.A(\u_apb_regs.rx_done_reg ),
    .B(\u_apb_regs.cfg_reg[6] ),
    .C(\u_uart_rx.rts_n_rst ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_uo_raw_1));
 sky130_fd_sc_hd__nand4b_1 _comb_0280_ (.A_N(\u_spi2apb.bit_cnt[3] ),
    .B(_n0314_),
    .C(\u_spi2apb.bit_cnt[1] ),
    .D(\u_spi2apb.bit_cnt[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0318_));
 sky130_fd_sc_hd__nor3_1 _comb_0281_ (.A(_n0072_),
    .B(_n0317_),
    .C(_n0318_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0319_));
 sky130_fd_sc_hd__a21oi_1 _comb_0282_ (.A1(_n0313_),
    .A2(net63),
    .B1(_n0319_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0320_));
 sky130_fd_sc_hd__nand2_1 _comb_0283_ (.A(_n0316_),
    .B(_n0320_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0321_));
 sky130_fd_sc_hd__nor2_1 _comb_0284_ (.A(\u_spi2apb.rw_reg ),
    .B(_n0085_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0322_));
 sky130_fd_sc_hd__nor2_1 _comb_0285_ (.A(\u_spi2apb.data_sr[6] ),
    .B(_n0086_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0323_));
 sky130_fd_sc_hd__nor3_2 _comb_0286_ (.A(\u_spi2apb.u_sync_cs.sync_out ),
    .B(_n0322_),
    .C(_n0323_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0324_));
 sky130_fd_sc_hd__nand2_1 _comb_0287_ (.A(\u_spi2apb.bit_cnt[5] ),
    .B(_n0079_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0325_));
 sky130_fd_sc_hd__nand2_1 _comb_0288_ (.A(\u_spi2apb.bit_cnt[4] ),
    .B(_n0080_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0326_));
 sky130_fd_sc_hd__o21ai_1 _comb_0289_ (.A1(\u_spi2apb.bit_cnt[5] ),
    .A2(_n0326_),
    .B1(_n0325_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0327_));
 sky130_fd_sc_hd__and3_1 _comb_0290_ (.A(\u_baud_gen.cnt[2] ),
    .B(\u_baud_gen.cnt[0] ),
    .C(\u_baud_gen.cnt[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0328_));
 sky130_fd_sc_hd__nand2_1 _comb_0291_ (.A(net44),
    .B(net66),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0329_));
 sky130_fd_sc_hd__o31ai_1 _comb_0292_ (.A1(\u_spi2apb.psel ),
    .A2(\u_spi2apb.data_sr[6] ),
    .A3(_n0329_),
    .B1(\u_spi2apb.pwrite ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0330_));
 sky130_fd_sc_hd__nor2b_1 _comb_0293_ (.A(\u_spi2apb.cmd_err_reg ),
    .B_N(\u_spi2apb.rw_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0331_));
 sky130_fd_sc_hd__nand4b_1 _comb_0294_ (.A_N(\u_spi2apb.bit_cnt[4] ),
    .B(_n0080_),
    .C(_n0331_),
    .D(\u_spi2apb.bit_cnt[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0332_));
 sky130_fd_sc_hd__o21ai_1 _comb_0295_ (.A1(\u_spi2apb.psel ),
    .A2(_n0332_),
    .B1(_n0330_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0333_));
 sky130_fd_sc_hd__nor2_1 _comb_0296_ (.A(_n0334_),
    .B(\u_spi2apb.penable ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0335_));
 sky130_fd_sc_hd__nor2_1 _comb_0297_ (.A(\u_spi2apb.cmd_err_reg ),
    .B(net44),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0336_));
 sky130_fd_sc_hd__a211oi_1 _comb_0298_ (.A1(net44),
    .A2(net66),
    .B1(_n0336_),
    .C1(net144),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0337_));
 sky130_fd_sc_hd__o211a_1 _comb_0299_ (.A1(\u_spi2apb.data_sr[6] ),
    .A2(_n0329_),
    .B1(_n0332_),
    .C1(_n0334_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0338_));
 sky130_fd_sc_hd__nor2_1 _comb_0300_ (.A(_n0087_),
    .B(_n0338_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0339_));
 sky130_fd_sc_hd__and3_1 _comb_0301_ (.A(\u_baud_gen.cnt[3] ),
    .B(\u_baud_gen.cnt[4] ),
    .C(_n0328_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0340_));
 sky130_fd_sc_hd__nand2_1 _comb_0302_ (.A(\u_spi2apb.pslverr_lat ),
    .B(dft_hf_2_b1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0341_));
 sky130_fd_sc_hd__nand2_1 _comb_0303_ (.A(dft_rst_n_leaf_14),
    .B(_n0087_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0342_));
 sky130_fd_sc_hd__o22ai_1 _comb_0304_ (.A1(\u_spi2apb.u_sync_cs.sync_out ),
    .A2(_n0341_),
    .B1(_n0342_),
    .B2(net35),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0343_));
 sky130_fd_sc_hd__mux2i_1 _comb_0305_ (.A0(\u_apb_regs.ier_reg[2] ),
    .A1(\u_spi2apb.data_sr[2] ),
    .S(_n0170_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0344_));
 sky130_fd_sc_hd__nor2_1 _comb_0306_ (.A(dft_hf_0_b2),
    .B(_n0344_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0345_));
 sky130_fd_sc_hd__a21o_1 _comb_0307_ (.A1(\u_apb_regs.rx_done_reg ),
    .A2(\u_uart_rx.rx_valid ),
    .B1(\u_apb_regs.overrun_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0346_));
 sky130_fd_sc_hd__nand2_1 _comb_0308_ (.A(_n0281_),
    .B(_n0346_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0347_));
 sky130_fd_sc_hd__nor2_1 _comb_0309_ (.A(dft_hf_0_b3),
    .B(_n0347_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0348_));
 sky130_fd_sc_hd__nand2_1 _comb_0310_ (.A(\u_spi2apb.data_sr[6] ),
    .B(dft_hf_1_b5),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0349_));
 sky130_fd_sc_hd__inv_1 _comb_0311_ (.A(_n0349_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0350_));
 sky130_fd_sc_hd__a21oi_1 _comb_0312_ (.A1(\u_baud_gen.cnt[3] ),
    .A2(_n0328_),
    .B1(\u_baud_gen.cnt[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0351_));
 sky130_fd_sc_hd__nand2_1 _comb_0313_ (.A(net74),
    .B(net13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0352_));
 sky130_fd_sc_hd__o21ai_1 _comb_0314_ (.A1(net13),
    .A2(_n0349_),
    .B1(_n0352_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0353_));
 sky130_fd_sc_hd__a21oi_1 _comb_0315_ (.A1(net54),
    .A2(net47),
    .B1(_n0282_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0354_));
 sky130_fd_sc_hd__a22oi_1 _comb_0316_ (.A1(net122),
    .A2(net39),
    .B1(_n0354_),
    .B2(\u_apb_regs.parity_err_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0355_));
 sky130_fd_sc_hd__nor2_1 _comb_0317_ (.A(dft_hf_0_b2),
    .B(net123),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0356_));
 sky130_fd_sc_hd__a22o_1 _comb_0318_ (.A1(\u_apb_regs.rxdata_reg[7] ),
    .A2(net173),
    .B1(_n0284_),
    .B2(net109),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0357_));
 sky130_fd_sc_hd__and2_1 _comb_0319_ (.A(\u_spi2apb.data_sr[7] ),
    .B(dft_hf_1_b5),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0358_));
 sky130_fd_sc_hd__a22o_1 _comb_0320_ (.A1(\u_spi2apb.data_sr[7] ),
    .A2(_n0274_),
    .B1(net15),
    .B2(\u_apb_regs.txdata_reg[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0359_));
 sky130_fd_sc_hd__a22oi_1 _comb_0321_ (.A1(net124),
    .A2(net39),
    .B1(_n0354_),
    .B2(\u_apb_regs.frame_err_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0360_));
 sky130_fd_sc_hd__a31oi_1 _comb_0322_ (.A1(_n0347_),
    .A2(_n0355_),
    .A3(_n0360_),
    .B1(_n0344_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0361_));
 sky130_fd_sc_hd__or2_1 _comb_0323_ (.A(_n0340_),
    .B(_n0351_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0059_));
 sky130_fd_sc_hd__a21oi_1 _comb_0324_ (.A1(\u_apb_regs.rx_done_reg ),
    .A2(_n0281_),
    .B1(net119),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0362_));
 sky130_fd_sc_hd__nand2_1 _comb_0325_ (.A(_n0170_),
    .B(_n0291_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0363_));
 sky130_fd_sc_hd__o21ai_1 _comb_0326_ (.A1(\u_apb_regs.ier_reg[1] ),
    .A2(net24),
    .B1(_n0363_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0364_));
 sky130_fd_sc_hd__o32ai_1 _comb_0327_ (.A1(_n0365_),
    .A2(_n0144_),
    .A3(_n0173_),
    .B1(_n0362_),
    .B2(_n0364_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0366_));
 sky130_fd_sc_hd__nor2_1 _comb_0328_ (.A(_n0361_),
    .B(_n0366_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0367_));
 sky130_fd_sc_hd__nor2_1 _comb_0329_ (.A(dft_hf_0_b4),
    .B(_n0367_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0368_));
 sky130_fd_sc_hd__nor2_1 _comb_0330_ (.A(dft_hf_0_b4),
    .B(net120),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0369_));
 sky130_fd_sc_hd__nor2_1 _comb_0331_ (.A(dft_hf_0_b3),
    .B(net125),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0370_));
 sky130_fd_sc_hd__a21oi_1 _comb_0332_ (.A1(_n0047_),
    .A2(_n0269_),
    .B1(\u_baud_gen.acc[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0371_));
 sky130_fd_sc_hd__xor2_1 _comb_0333_ (.A(\u_apb_regs.baud_reg[15] ),
    .B(\u_baud_gen.acc[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0372_));
 sky130_fd_sc_hd__inv_1 _comb_0334_ (.A(\u_spi2apb.psel ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0334_));
 sky130_fd_sc_hd__nand2_1 _comb_0335_ (.A(\u_baud_gen.cnt[5] ),
    .B(_n0340_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0373_));
 sky130_fd_sc_hd__xnor2_1 _comb_0336_ (.A(_n0374_),
    .B(_n0372_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0375_));
 sky130_fd_sc_hd__a211oi_1 _comb_0337_ (.A1(_n0270_),
    .A2(_n0375_),
    .B1(_n0371_),
    .C1(dft_hf_0_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0376_));
 sky130_fd_sc_hd__or4b_1 _comb_0338_ (.A(\u_baud_gen.cnt[3] ),
    .B(\u_baud_gen.cnt[8] ),
    .C(\u_baud_gen.cnt[9] ),
    .D_N(\u_baud_gen.cnt[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0377_));
 sky130_fd_sc_hd__or3b_1 _comb_0339_ (.A(_n0377_),
    .B(\u_baud_gen.cnt[0] ),
    .C_N(\u_baud_gen.cnt[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0378_));
 sky130_fd_sc_hd__or4_1 _comb_0340_ (.A(\u_baud_gen.cnt[6] ),
    .B(\u_baud_gen.cnt[7] ),
    .C(\u_baud_gen.cnt[4] ),
    .D(\u_baud_gen.cnt[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0379_));
 sky130_fd_sc_hd__or4_1 _comb_0341_ (.A(\u_baud_gen.cnt[10] ),
    .B(\u_baud_gen.cnt[11] ),
    .C(\u_baud_gen.tick ),
    .D(_n0379_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0380_));
 sky130_fd_sc_hd__or4_2 _comb_0342_ (.A(dft_hf_0_b4),
    .B(net38),
    .C(_n0378_),
    .D(_n0380_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0381_));
 sky130_fd_sc_hd__and3_1 _comb_0343_ (.A(dft_hf_1_b5),
    .B(_n0047_),
    .C(_n0055_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0382_));
 sky130_fd_sc_hd__nand2_1 _comb_0344_ (.A(dft_hf_1_b0),
    .B(_n0150_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0383_));
 sky130_fd_sc_hd__o21ai_1 _comb_0345_ (.A1(net68),
    .A2(_n0383_),
    .B1(_n0153_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0384_));
 sky130_fd_sc_hd__nand3_1 _comb_0346_ (.A(\u_baud_gen.cnt[6] ),
    .B(\u_baud_gen.cnt[5] ),
    .C(_n0340_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0385_));
 sky130_fd_sc_hd__nand2_1 _comb_0347_ (.A(\u_uart_tx.stop2_r ),
    .B(_n0384_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0386_));
 sky130_fd_sc_hd__nand3_1 _comb_0348_ (.A(\u_apb_regs.cfg_reg[2] ),
    .B(dft_hf_1_b1),
    .C(_n0150_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0387_));
 sky130_fd_sc_hd__o21ai_1 _comb_0349_ (.A1(_n0384_),
    .A2(_n0387_),
    .B1(_n0386_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0388_));
 sky130_fd_sc_hd__nand2_1 _comb_0350_ (.A(\u_apb_regs.cfg_reg[0] ),
    .B(\u_apb_regs.txdata_reg[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0389_));
 sky130_fd_sc_hd__nand3_1 _comb_0351_ (.A(\u_apb_regs.cfg_reg[0] ),
    .B(\u_apb_regs.cfg_reg[1] ),
    .C(\u_apb_regs.txdata_reg[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0390_));
 sky130_fd_sc_hd__nand2_1 _comb_0352_ (.A(\u_uart_tx.shreg[7] ),
    .B(net169),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0391_));
 sky130_fd_sc_hd__o31ai_1 _comb_0353_ (.A1(_n0246_),
    .A2(net169),
    .A3(_n0390_),
    .B1(_n0391_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0392_));
 sky130_fd_sc_hd__a21oi_1 _comb_0354_ (.A1(net22),
    .A2(_n0252_),
    .B1(_n0239_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0393_));
 sky130_fd_sc_hd__a41o_1 _comb_0355_ (.A1(\u_uart_tx.bit_idx[1] ),
    .A2(\u_uart_tx.bit_idx[0] ),
    .A3(_n0239_),
    .A4(net18),
    .B1(_n0393_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0394_));
 sky130_fd_sc_hd__xor2_1 _comb_0356_ (.A(\u_apb_regs.cfg_reg[4] ),
    .B(\u_apb_regs.txdata_reg[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0395_));
 sky130_fd_sc_hd__nor2_1 _comb_0357_ (.A(_n0017_),
    .B(_n0385_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0019_));
 sky130_fd_sc_hd__xnor2_1 _comb_0358_ (.A(_n0262_),
    .B(_n0395_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0396_));
 sky130_fd_sc_hd__nand3_1 _comb_0359_ (.A(\u_apb_regs.cfg_reg[1] ),
    .B(\u_apb_regs.txdata_reg[6] ),
    .C(_n0389_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0397_));
 sky130_fd_sc_hd__o21ai_1 _comb_0360_ (.A1(\u_apb_regs.txdata_reg[6] ),
    .A2(_n0390_),
    .B1(_n0397_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0398_));
 sky130_fd_sc_hd__xor2_1 _comb_0361_ (.A(\u_apb_regs.txdata_reg[2] ),
    .B(\u_apb_regs.txdata_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0399_));
 sky130_fd_sc_hd__xor2_1 _comb_0362_ (.A(\u_apb_regs.txdata_reg[0] ),
    .B(\u_apb_regs.txdata_reg[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0400_));
 sky130_fd_sc_hd__xnor2_1 _comb_0363_ (.A(_n0399_),
    .B(_n0400_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0401_));
 sky130_fd_sc_hd__xnor2_1 _comb_0364_ (.A(_n0398_),
    .B(_n0401_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0402_));
 sky130_fd_sc_hd__xnor2_1 _comb_0365_ (.A(_n0396_),
    .B(_n0402_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0403_));
 sky130_fd_sc_hd__a22o_1 _comb_0366_ (.A1(\u_uart_tx.parity_bit ),
    .A2(_n0202_),
    .B1(_n0403_),
    .B2(net12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0404_));
 sky130_fd_sc_hd__nor2_1 _comb_0367_ (.A(_n0167_),
    .B(_n0243_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0405_));
 sky130_fd_sc_hd__nand3_1 _comb_0368_ (.A(\u_baud_gen.cnt[8] ),
    .B(\u_baud_gen.cnt[9] ),
    .C(_n0019_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0021_));
 sky130_fd_sc_hd__nor2_1 _comb_0369_ (.A(\u_uart_tx.state[2] ),
    .B(net11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0406_));
 sky130_fd_sc_hd__a31oi_1 _comb_0370_ (.A1(_n0156_),
    .A2(_n0242_),
    .A3(net11),
    .B1(_n0406_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0407_));
 sky130_fd_sc_hd__a21oi_1 _comb_0371_ (.A1(_n0365_),
    .A2(_n0158_),
    .B1(_n0201_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0408_));
 sky130_fd_sc_hd__a21oi_1 _comb_0372_ (.A1(net176),
    .A2(net48),
    .B1(\u_uart_tx.shreg[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0409_));
 sky130_fd_sc_hd__nand2_1 _comb_0373_ (.A(\u_uart_tx.par_en_r ),
    .B(net176),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0410_));
 sky130_fd_sc_hd__nor2_1 _comb_0374_ (.A(\u_uart_tx.parity_bit ),
    .B(_n0410_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0411_));
 sky130_fd_sc_hd__a211oi_1 _comb_0375_ (.A1(_n0240_),
    .A2(_n0411_),
    .B1(_n0409_),
    .C1(_n0162_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0412_));
 sky130_fd_sc_hd__nor2_1 _comb_0376_ (.A(_n0154_),
    .B(_n0412_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0413_));
 sky130_fd_sc_hd__nor2_1 _comb_0377_ (.A(\u_uart_tx.tx ),
    .B(_n0166_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0414_));
 sky130_fd_sc_hd__a21oi_1 _comb_0378_ (.A1(_n0166_),
    .A2(_n0413_),
    .B1(_n0414_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0415_));
 sky130_fd_sc_hd__nand4_1 _comb_0379_ (.A(\u_baud_gen.cnt[8] ),
    .B(\u_baud_gen.cnt[9] ),
    .C(\u_baud_gen.cnt[10] ),
    .D(_n0019_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0416_));
 sky130_fd_sc_hd__a22o_1 _comb_0380_ (.A1(\u_apb_regs.cfg_reg[3] ),
    .A2(net12),
    .B1(_n0202_),
    .B2(\u_uart_tx.par_en_r ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0417_));
 sky130_fd_sc_hd__nand2_1 _comb_0381_ (.A(\u_uart_rx.parity_acc ),
    .B(net19),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0418_));
 sky130_fd_sc_hd__xnor2_1 _comb_0382_ (.A(\u_uart_rx.parity_acc ),
    .B(_n0182_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0419_));
 sky130_fd_sc_hd__o31ai_1 _comb_0383_ (.A1(_n0210_),
    .A2(net19),
    .A3(_n0419_),
    .B1(_n0418_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0420_));
 sky130_fd_sc_hd__a31oi_1 _comb_0384_ (.A1(net177),
    .A2(\u_uart_rx.bit_index[1] ),
    .A3(net178),
    .B1(_n0210_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0421_));
 sky130_fd_sc_hd__o21ai_1 _comb_0385_ (.A1(net19),
    .A2(_n0421_),
    .B1(\u_uart_rx.data_work[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0422_));
 sky130_fd_sc_hd__nand2_1 _comb_0386_ (.A(_n0182_),
    .B(_n0234_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0423_));
 sky130_fd_sc_hd__nand3_1 _comb_0387_ (.A(net178),
    .B(_n0182_),
    .C(_n0234_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0424_));
 sky130_fd_sc_hd__o21ai_1 _comb_0388_ (.A1(_n0226_),
    .A2(_n0424_),
    .B1(_n0422_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0425_));
 sky130_fd_sc_hd__a22o_1 _comb_0389_ (.A1(\u_uart_rx.stop_two_q ),
    .A2(_n0197_),
    .B1(net23),
    .B2(\u_apb_regs.cfg_reg[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0426_));
 sky130_fd_sc_hd__xnor2_1 _comb_0390_ (.A(\u_baud_gen.cnt[10] ),
    .B(_n0021_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0037_));
 sky130_fd_sc_hd__nand2_1 _comb_0391_ (.A(net71),
    .B(_n0219_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0427_));
 sky130_fd_sc_hd__xnor2_1 _comb_0392_ (.A(_n0042_),
    .B(_n0226_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0428_));
 sky130_fd_sc_hd__o21ai_1 _comb_0393_ (.A1(_n0220_),
    .A2(_n0428_),
    .B1(_n0427_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0429_));
 sky130_fd_sc_hd__nor3_1 _comb_0394_ (.A(_n0091_),
    .B(_n0195_),
    .C(_n0211_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0430_));
 sky130_fd_sc_hd__nand3_1 _comb_0395_ (.A(\u_uart_rx.tick_count[2] ),
    .B(\u_uart_rx.tick_count[3] ),
    .C(_n0430_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0431_));
 sky130_fd_sc_hd__nor3b_1 _comb_0396_ (.A(_n0431_),
    .B(\u_uart_rx.tick_count[0] ),
    .C_N(\u_uart_rx.tick_count[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0432_));
 sky130_fd_sc_hd__nor2_1 _comb_0397_ (.A(net76),
    .B(dft_hf_0_b0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0433_));
 sky130_fd_sc_hd__nor3_1 _comb_0398_ (.A(\u_uart_rx.sample_d1 ),
    .B(dft_hf_0_b0),
    .C(_n0432_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0434_));
 sky130_fd_sc_hd__a21oi_1 _comb_0399_ (.A1(_n0432_),
    .A2(_n0433_),
    .B1(_n0434_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0435_));
 sky130_fd_sc_hd__a22o_1 _comb_0400_ (.A1(\u_uart_rx.parity_type_q ),
    .A2(_n0197_),
    .B1(net23),
    .B2(\u_apb_regs.cfg_reg[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0436_));
 sky130_fd_sc_hd__inv_1 _comb_0401_ (.A(_n0037_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0185_));
 sky130_fd_sc_hd__nor3b_1 _comb_0402_ (.A(\u_uart_rx.tick_count[1] ),
    .B(_n0431_),
    .C_N(\u_uart_rx.tick_count[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0437_));
 sky130_fd_sc_hd__nor3_1 _comb_0403_ (.A(\u_uart_rx.sample_d2 ),
    .B(dft_hf_0_b0),
    .C(_n0437_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0438_));
 sky130_fd_sc_hd__a21oi_1 _comb_0404_ (.A1(_n0433_),
    .A2(_n0437_),
    .B1(_n0438_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0439_));
 sky130_fd_sc_hd__o21ai_1 _comb_0405_ (.A1(net28),
    .A2(_n0207_),
    .B1(\u_uart_rx.tick_count[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0440_));
 sky130_fd_sc_hd__nand2_1 _comb_0406_ (.A(_n0187_),
    .B(_n0194_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0441_));
 sky130_fd_sc_hd__o21ai_1 _comb_0407_ (.A1(_n0095_),
    .A2(_n0441_),
    .B1(_n0440_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0442_));
 sky130_fd_sc_hd__a22o_1 _comb_0408_ (.A1(\u_uart_rx.parity_en_q ),
    .A2(net31),
    .B1(net23),
    .B2(\u_apb_regs.cfg_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0443_));
 sky130_fd_sc_hd__and3_1 _comb_0409_ (.A(_n0098_),
    .B(\u_uart_rx.stop_two_q ),
    .C(_n0052_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0444_));
 sky130_fd_sc_hd__o21a_1 _comb_0410_ (.A1(_n0210_),
    .A2(_n0444_),
    .B1(_n0215_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0445_));
 sky130_fd_sc_hd__nand2_1 _comb_0411_ (.A(_n0209_),
    .B(_n0445_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0446_));
 sky130_fd_sc_hd__nand2_1 _comb_0412_ (.A(\u_baud_gen.acc[1] ),
    .B(\u_apb_regs.baud_reg[13] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0447_));
 sky130_fd_sc_hd__o22ai_1 _comb_0413_ (.A1(_n0183_),
    .A2(_n0445_),
    .B1(_n0446_),
    .B2(_n0182_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0448_));
 sky130_fd_sc_hd__o21ai_1 _comb_0414_ (.A1(_n0098_),
    .A2(_n0445_),
    .B1(_n0446_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0449_));
 sky130_fd_sc_hd__a2111o_1 _comb_0415_ (.A1(_n0187_),
    .A2(_n0097_),
    .B1(_n0211_),
    .C1(_n0218_),
    .D1(_n0444_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0450_));
 sky130_fd_sc_hd__a21oi_1 _comb_0416_ (.A1(net34),
    .A2(_n0450_),
    .B1(net28),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0451_));
 sky130_fd_sc_hd__and3_1 _comb_0417_ (.A(\u_uart_rx.state[1] ),
    .B(\u_uart_rx.parity_en_q ),
    .C(_n0048_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0452_));
 sky130_fd_sc_hd__nor3b_1 _comb_0418_ (.A(_n0093_),
    .B(_n0452_),
    .C_N(_n0051_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0453_));
 sky130_fd_sc_hd__mux2_1 _comb_0419_ (.A0(\u_uart_rx.state[2] ),
    .A1(_n0453_),
    .S(net21),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0454_));
 sky130_fd_sc_hd__nand3b_1 _comb_0420_ (.A_N(\u_uart_rx.state[2] ),
    .B(\u_uart_rx.state[0] ),
    .C(_n0214_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0455_));
 sky130_fd_sc_hd__and2_1 _comb_0421_ (.A(\u_uart_rx.parity_err_work ),
    .B(dft_hf_1_b1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0456_));
 sky130_fd_sc_hd__o21ai_1 _comb_0422_ (.A1(\u_uart_rx.parity_type_q ),
    .A2(_n0419_),
    .B1(_n0209_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0457_));
 sky130_fd_sc_hd__nand2_1 _comb_0423_ (.A(\u_baud_gen.acc[0] ),
    .B(\u_apb_regs.baud_reg[12] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0458_));
 sky130_fd_sc_hd__a211oi_1 _comb_0424_ (.A1(\u_uart_rx.parity_type_q ),
    .A2(_n0419_),
    .B1(_n0455_),
    .C1(_n0457_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0459_));
 sky130_fd_sc_hd__a21o_1 _comb_0425_ (.A1(_n0455_),
    .A2(_n0456_),
    .B1(_n0459_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0460_));
 sky130_fd_sc_hd__nor3_2 _comb_0426_ (.A(dft_hf_0_b1),
    .B(net69),
    .C(_n0111_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0461_));
 sky130_fd_sc_hd__xnor2_1 _comb_0427_ (.A(\u_uart_tx.tick_cnt[3] ),
    .B(_n0148_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0462_));
 sky130_fd_sc_hd__a22o_1 _comb_0428_ (.A1(\u_uart_tx.tick_cnt[3] ),
    .A2(_n0113_),
    .B1(net26),
    .B2(_n0462_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0463_));
 sky130_fd_sc_hd__a22o_1 _comb_0429_ (.A1(\u_apb_regs.cfg_reg[1] ),
    .A2(net12),
    .B1(_n0202_),
    .B2(\u_uart_tx.last_idx[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0464_));
 sky130_fd_sc_hd__a22o_1 _comb_0430_ (.A1(\u_uart_rx.last_bit[1] ),
    .A2(net31),
    .B1(_n0198_),
    .B2(\u_apb_regs.cfg_reg[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0465_));
 sky130_fd_sc_hd__mux2_1 _comb_0431_ (.A0(net26),
    .A1(_n0113_),
    .S(\u_uart_tx.tick_cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0466_));
 sky130_fd_sc_hd__a21oi_1 _comb_0432_ (.A1(_n0147_),
    .A2(net26),
    .B1(_n0113_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0467_));
 sky130_fd_sc_hd__a21oi_1 _comb_0433_ (.A1(\u_uart_tx.tick_cnt[0] ),
    .A2(net26),
    .B1(\u_uart_tx.tick_cnt[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0468_));
 sky130_fd_sc_hd__inv_1 _comb_0434_ (.A(_n0458_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0272_));
 sky130_fd_sc_hd__nor2_1 _comb_0435_ (.A(_n0467_),
    .B(_n0468_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0469_));
 sky130_fd_sc_hd__a21oi_1 _comb_0436_ (.A1(_n0146_),
    .A2(net26),
    .B1(\u_uart_tx.tick_cnt[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0470_));
 sky130_fd_sc_hd__a21oi_1 _comb_0437_ (.A1(\u_uart_tx.tick_cnt[2] ),
    .A2(_n0467_),
    .B1(_n0470_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0471_));
 sky130_fd_sc_hd__o211ai_1 _comb_0438_ (.A1(_n0163_),
    .A2(_n0452_),
    .B1(_n0451_),
    .C1(dft_hf_1_b1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0472_));
 sky130_fd_sc_hd__o22ai_1 _comb_0439_ (.A1(_n0016_),
    .A2(net21),
    .B1(_n0472_),
    .B2(net74),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0473_));
 sky130_fd_sc_hd__o211ai_1 _comb_0440_ (.A1(_n0192_),
    .A2(_n0452_),
    .B1(_n0451_),
    .C1(net34),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0474_));
 sky130_fd_sc_hd__o21ai_1 _comb_0441_ (.A1(_n0050_),
    .A2(net21),
    .B1(_n0474_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0475_));
 sky130_fd_sc_hd__nand2_1 _comb_0442_ (.A(\u_uart_rx.tick_count[0] ),
    .B(net28),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0476_));
 sky130_fd_sc_hd__o21ai_1 _comb_0443_ (.A1(\u_uart_rx.tick_count[0] ),
    .A2(_n0095_),
    .B1(_n0476_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0477_));
 sky130_fd_sc_hd__nand2_1 _comb_0444_ (.A(\u_uart_rx.tick_count[1] ),
    .B(net27),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0478_));
 sky130_fd_sc_hd__inv_1 _comb_0445_ (.A(\u_uart_rx.second_stop ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0098_));
 sky130_fd_sc_hd__xnor2_1 _comb_0446_ (.A(\u_baud_gen.acc[1] ),
    .B(\u_apb_regs.baud_reg[13] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0479_));
 sky130_fd_sc_hd__xnor2_1 _comb_0447_ (.A(\u_uart_rx.tick_count[0] ),
    .B(\u_uart_rx.tick_count[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0480_));
 sky130_fd_sc_hd__o21ai_1 _comb_0448_ (.A1(_n0095_),
    .A2(_n0480_),
    .B1(_n0478_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0481_));
 sky130_fd_sc_hd__nand2_1 _comb_0449_ (.A(\u_uart_rx.bit_index[1] ),
    .B(_n0219_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0482_));
 sky130_fd_sc_hd__o21ai_1 _comb_0450_ (.A1(_n0220_),
    .A2(_n0227_),
    .B1(_n0482_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0483_));
 sky130_fd_sc_hd__a21oi_1 _comb_0451_ (.A1(_n0042_),
    .A2(net64),
    .B1(net174),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0484_));
 sky130_fd_sc_hd__o21ai_1 _comb_0452_ (.A1(net19),
    .A2(_n0484_),
    .B1(\u_uart_rx.data_work[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0485_));
 sky130_fd_sc_hd__o21ai_1 _comb_0453_ (.A1(_n0232_),
    .A2(_n0423_),
    .B1(_n0485_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0486_));
 sky130_fd_sc_hd__nor2_1 _comb_0454_ (.A(net177),
    .B(_n0227_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0487_));
 sky130_fd_sc_hd__a21oi_1 _comb_0455_ (.A1(_n0042_),
    .A2(_n0487_),
    .B1(net37),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0488_));
 sky130_fd_sc_hd__o21ai_1 _comb_0456_ (.A1(net19),
    .A2(_n0488_),
    .B1(\u_uart_rx.data_work[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0489_));
 sky130_fd_sc_hd__o21ai_1 _comb_0457_ (.A1(_n0458_),
    .A2(_n0479_),
    .B1(_n0447_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0490_));
 sky130_fd_sc_hd__nand2_1 _comb_0458_ (.A(_n0182_),
    .B(_n0487_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0491_));
 sky130_fd_sc_hd__o21ai_1 _comb_0459_ (.A1(_n0235_),
    .A2(_n0491_),
    .B1(_n0489_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0492_));
 sky130_fd_sc_hd__a31oi_1 _comb_0460_ (.A1(net177),
    .A2(\u_uart_rx.bit_index[1] ),
    .A3(_n0042_),
    .B1(net174),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0493_));
 sky130_fd_sc_hd__o21ai_1 _comb_0461_ (.A1(net19),
    .A2(_n0493_),
    .B1(\u_uart_rx.data_work[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0494_));
 sky130_fd_sc_hd__o31ai_1 _comb_0462_ (.A1(net71),
    .A2(_n0226_),
    .A3(_n0423_),
    .B1(_n0494_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0495_));
 sky130_fd_sc_hd__a21oi_1 _comb_0463_ (.A1(net178),
    .A2(_n0225_),
    .B1(net37),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0496_));
 sky130_fd_sc_hd__o21ai_1 _comb_0464_ (.A1(net19),
    .A2(_n0496_),
    .B1(\u_uart_rx.data_work[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0497_));
 sky130_fd_sc_hd__o31ai_1 _comb_0465_ (.A1(\u_uart_rx.bit_index[0] ),
    .A2(\u_uart_rx.bit_index[1] ),
    .A3(_n0424_),
    .B1(_n0497_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0498_));
 sky130_fd_sc_hd__a21oi_1 _comb_0466_ (.A1(net178),
    .A2(_n0228_),
    .B1(net174),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0499_));
 sky130_fd_sc_hd__o21ai_1 _comb_0467_ (.A1(net19),
    .A2(_n0499_),
    .B1(\u_uart_rx.data_work[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0500_));
 sky130_fd_sc_hd__xor2_1 _comb_0468_ (.A(\u_baud_gen.acc[2] ),
    .B(\u_apb_regs.baud_reg[14] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0501_));
 sky130_fd_sc_hd__or3_1 _comb_0469_ (.A(net174),
    .B(_n0224_),
    .C(_n0233_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0502_));
 sky130_fd_sc_hd__o21ai_1 _comb_0470_ (.A1(_n0231_),
    .A2(_n0502_),
    .B1(_n0500_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0503_));
 sky130_fd_sc_hd__a21oi_1 _comb_0471_ (.A1(\u_uart_rx.bit_index[2] ),
    .A2(_n0487_),
    .B1(net174),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0504_));
 sky130_fd_sc_hd__o21ai_1 _comb_0472_ (.A1(_n0224_),
    .A2(_n0504_),
    .B1(\u_uart_rx.data_work[6] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0505_));
 sky130_fd_sc_hd__o21ai_1 _comb_0473_ (.A1(_n0491_),
    .A2(_n0502_),
    .B1(_n0505_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0506_));
 sky130_fd_sc_hd__a21oi_1 _comb_0474_ (.A1(_n0161_),
    .A2(_n0410_),
    .B1(_n0108_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0507_));
 sky130_fd_sc_hd__o21ai_1 _comb_0475_ (.A1(dft_hf_0_b1),
    .A2(_n0507_),
    .B1(_n0405_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0508_));
 sky130_fd_sc_hd__o21a_1 _comb_0476_ (.A1(net176),
    .A2(_n0405_),
    .B1(_n0508_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0509_));
 sky130_fd_sc_hd__a21oi_1 _comb_0477_ (.A1(\u_uart_tx.state[0] ),
    .A2(\u_uart_tx.state[1] ),
    .B1(_n0154_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0510_));
 sky130_fd_sc_hd__mux2_1 _comb_0478_ (.A0(\u_uart_tx.state[1] ),
    .A1(_n0510_),
    .S(net11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0511_));
 sky130_fd_sc_hd__maj3_1 _comb_0479_ (.A(\u_baud_gen.acc[2] ),
    .B(\u_apb_regs.baud_reg[14] ),
    .C(_n0490_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0374_));
 sky130_fd_sc_hd__a22oi_1 _comb_0480_ (.A1(\u_uart_tx.shreg[2] ),
    .A2(net32),
    .B1(_n0245_),
    .B2(\u_apb_regs.txdata_reg[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0512_));
 sky130_fd_sc_hd__nand2_1 _comb_0481_ (.A(\u_uart_tx.shreg[1] ),
    .B(net17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0513_));
 sky130_fd_sc_hd__o21ai_1 _comb_0482_ (.A1(net17),
    .A2(_n0512_),
    .B1(_n0513_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0514_));
 sky130_fd_sc_hd__a221oi_1 _comb_0483_ (.A1(\u_uart_tx.shreg[3] ),
    .A2(net32),
    .B1(net30),
    .B2(\u_apb_regs.txdata_reg[2] ),
    .C1(net17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0515_));
 sky130_fd_sc_hd__a21oi_1 _comb_0484_ (.A1(_n0058_),
    .A2(net17),
    .B1(_n0515_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0516_));
 sky130_fd_sc_hd__a22oi_1 _comb_0485_ (.A1(\u_uart_tx.shreg[4] ),
    .A2(net32),
    .B1(net30),
    .B2(\u_apb_regs.txdata_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0517_));
 sky130_fd_sc_hd__nand2_1 _comb_0486_ (.A(\u_uart_tx.shreg[3] ),
    .B(net16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0518_));
 sky130_fd_sc_hd__o21ai_1 _comb_0487_ (.A1(net16),
    .A2(_n0517_),
    .B1(_n0518_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0519_));
 sky130_fd_sc_hd__xnor2_1 _comb_0488_ (.A(_n0458_),
    .B(_n0479_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0520_));
 sky130_fd_sc_hd__a21oi_1 _comb_0489_ (.A1(_n0047_),
    .A2(_n0269_),
    .B1(\u_baud_gen.acc[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0521_));
 sky130_fd_sc_hd__maj3_1 _comb_0490_ (.A(\u_apb_regs.baud_reg[15] ),
    .B(\u_baud_gen.acc[3] ),
    .C(_n0374_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0522_));
 sky130_fd_sc_hd__a211oi_1 _comb_0491_ (.A1(_n0270_),
    .A2(_n0520_),
    .B1(_n0521_),
    .C1(dft_hf_0_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0523_));
 sky130_fd_sc_hd__xnor2_1 _comb_0492_ (.A(_n0490_),
    .B(_n0501_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0524_));
 sky130_fd_sc_hd__a21oi_1 _comb_0493_ (.A1(_n0047_),
    .A2(_n0269_),
    .B1(\u_baud_gen.acc[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0525_));
 sky130_fd_sc_hd__a211oi_1 _comb_0494_ (.A1(_n0270_),
    .A2(_n0524_),
    .B1(_n0525_),
    .C1(dft_hf_0_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0526_));
 sky130_fd_sc_hd__nand2_1 _comb_0495_ (.A(\u_apb_regs.txdata_reg[0] ),
    .B(net170),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0527_));
 sky130_fd_sc_hd__o21ai_1 _comb_0496_ (.A1(_n0171_),
    .A2(net170),
    .B1(_n0527_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0528_));
 sky130_fd_sc_hd__nand2_1 _comb_0497_ (.A(\u_apb_regs.txdata_reg[1] ),
    .B(net170),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0529_));
 sky130_fd_sc_hd__o21ai_1 _comb_0498_ (.A1(net170),
    .A2(_n0291_),
    .B1(_n0529_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0530_));
 sky130_fd_sc_hd__nand2_1 _comb_0499_ (.A(\u_apb_regs.txdata_reg[4] ),
    .B(net170),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0531_));
 sky130_fd_sc_hd__o21ai_1 _comb_0500_ (.A1(_n0062_),
    .A2(net14),
    .B1(_n0531_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0532_));
 sky130_fd_sc_hd__and2_1 _comb_0501_ (.A(\u_apb_regs.baud_reg[1] ),
    .B(\u_apb_regs.baud_reg[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0533_));
 sky130_fd_sc_hd__nand2_1 _comb_0502_ (.A(\u_apb_regs.txdata_reg[5] ),
    .B(net15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0534_));
 sky130_fd_sc_hd__o21ai_1 _comb_0503_ (.A1(net15),
    .A2(_n0302_),
    .B1(_n0534_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0535_));
 sky130_fd_sc_hd__nand2_1 _comb_0504_ (.A(\u_apb_regs.txdata_reg[6] ),
    .B(net14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0536_));
 sky130_fd_sc_hd__o21ai_1 _comb_0505_ (.A1(net170),
    .A2(_n0349_),
    .B1(_n0536_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0537_));
 sky130_fd_sc_hd__a22o_1 _comb_0506_ (.A1(\u_apb_regs.rxdata_reg[0] ),
    .A2(net173),
    .B1(_n0284_),
    .B2(net111),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0538_));
 sky130_fd_sc_hd__a22o_1 _comb_0507_ (.A1(\u_apb_regs.rxdata_reg[1] ),
    .A2(net29),
    .B1(_n0284_),
    .B2(net115),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0539_));
 sky130_fd_sc_hd__a22o_1 _comb_0508_ (.A1(\u_apb_regs.rxdata_reg[2] ),
    .A2(net29),
    .B1(_n0284_),
    .B2(net102),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0540_));
 sky130_fd_sc_hd__a22o_1 _comb_0509_ (.A1(\u_apb_regs.rxdata_reg[5] ),
    .A2(net29),
    .B1(_n0284_),
    .B2(net113),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0541_));
 sky130_fd_sc_hd__a22o_1 _comb_0510_ (.A1(\u_apb_regs.rxdata_reg[6] ),
    .A2(net29),
    .B1(_n0284_),
    .B2(net107),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0542_));
 sky130_fd_sc_hd__mux2_1 _comb_0511_ (.A0(\u_spi2apb.addr_idx_reg[1] ),
    .A1(\u_spi2apb.data_sr[0] ),
    .S(net44),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0543_));
 sky130_fd_sc_hd__and4_1 _comb_0512_ (.A(\u_apb_regs.baud_reg[2] ),
    .B(\u_apb_regs.baud_reg[3] ),
    .C(_n0522_),
    .D(_n0533_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0544_));
 sky130_fd_sc_hd__nor3_1 _comb_0513_ (.A(\u_spi2apb.bit_cnt[1] ),
    .B(\u_spi2apb.bit_cnt[2] ),
    .C(\u_spi2apb.bit_cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0545_));
 sky130_fd_sc_hd__nand4b_1 _comb_0514_ (.A_N(\u_spi2apb.miso_q ),
    .B(_n0083_),
    .C(_n0315_),
    .D(_n0545_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0546_));
 sky130_fd_sc_hd__a21oi_1 _comb_0515_ (.A1(\u_spi2apb.u_sync_cs.sync_out ),
    .A2(_n0546_),
    .B1(\u_spi2apb.penable ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0547_));
 sky130_fd_sc_hd__nand4_1 _comb_0516_ (.A(_n0069_),
    .B(_n0313_),
    .C(_n0338_),
    .D(_n0547_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0548_));
 sky130_fd_sc_hd__and2_1 _comb_0517_ (.A(\u_uart_rx.data_work[3] ),
    .B(dft_hf_1_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0549_));
 sky130_fd_sc_hd__and2_1 _comb_0518_ (.A(\u_uart_rx.data_work[2] ),
    .B(dft_hf_1_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0550_));
 sky130_fd_sc_hd__and2_1 _comb_0519_ (.A(\u_uart_rx.data_work[5] ),
    .B(dft_hf_1_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0551_));
 sky130_fd_sc_hd__and2_1 _comb_0520_ (.A(\u_uart_rx.data_work[0] ),
    .B(dft_hf_1_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0552_));
 sky130_fd_sc_hd__o21a_1 _comb_0521_ (.A1(_n0553_),
    .A2(_n0047_),
    .B1(net38),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0554_));
 sky130_fd_sc_hd__nor2_1 _comb_0522_ (.A(dft_hf_0_b2),
    .B(_n0554_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0555_));
 sky130_fd_sc_hd__nand2_1 _comb_0523_ (.A(\u_apb_regs.baud_reg[4] ),
    .B(_n0544_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0556_));
 sky130_fd_sc_hd__nor2_1 _comb_0524_ (.A(_n0557_),
    .B(net10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0558_));
 sky130_fd_sc_hd__and2_1 _comb_0525_ (.A(net145),
    .B(dft_hf_2_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0559_));
 sky130_fd_sc_hd__and2_1 _comb_0526_ (.A(\u_uart_rx.data_work[6] ),
    .B(dft_hf_1_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0560_));
 sky130_fd_sc_hd__and2_1 _comb_0527_ (.A(net151),
    .B(dft_hf_2_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0561_));
 sky130_fd_sc_hd__nand2b_1 _comb_0528_ (.A_N(_n0100_),
    .B(_n0430_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0562_));
 sky130_fd_sc_hd__nand2_1 _comb_0529_ (.A(dft_hf_1_b1),
    .B(_n0562_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0563_));
 sky130_fd_sc_hd__and2_1 _comb_0530_ (.A(net57),
    .B(net47),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0564_));
 sky130_fd_sc_hd__a22o_1 _comb_0531_ (.A1(\u_spi2apb.data_sr[14] ),
    .A2(dft_hf_2_b0),
    .B1(net41),
    .B2(\u_apb_regs.baud_reg[15] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0565_));
 sky130_fd_sc_hd__and2_1 _comb_0532_ (.A(net143),
    .B(dft_hf_2_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0566_));
 sky130_fd_sc_hd__nor2_1 _comb_0533_ (.A(_n0022_),
    .B(net10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0567_));
 sky130_fd_sc_hd__and4_1 _comb_0534_ (.A(\u_apb_regs.baud_reg[5] ),
    .B(\u_apb_regs.baud_reg[4] ),
    .C(\u_apb_regs.baud_reg[6] ),
    .D(_n0544_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0023_));
 sky130_fd_sc_hd__nand2_1 _comb_0535_ (.A(_n0152_),
    .B(dft_hf_1_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0568_));
 sky130_fd_sc_hd__and2_1 _comb_0536_ (.A(\u_spi2apb.data_sr[8] ),
    .B(dft_hf_1_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0569_));
 sky130_fd_sc_hd__nand2b_1 _comb_0537_ (.A_N(\u_spi2apb.data_sr[0] ),
    .B(dft_hf_1_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0570_));
 sky130_fd_sc_hd__and2_1 _comb_0538_ (.A(\u_spi2apb.data_sr[13] ),
    .B(dft_hf_1_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0571_));
 sky130_fd_sc_hd__nand2b_1 _comb_0539_ (.A_N(\u_spi2apb.data_sr[2] ),
    .B(dft_hf_1_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0572_));
 sky130_fd_sc_hd__and2_1 _comb_0540_ (.A(\u_spi2apb.data_sr[9] ),
    .B(dft_hf_1_b5),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0573_));
 sky130_fd_sc_hd__and2_1 _comb_0541_ (.A(\u_spi2apb.data_sr[11] ),
    .B(dft_hf_1_b5),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0574_));
 sky130_fd_sc_hd__o31ai_1 _comb_0542_ (.A1(_n0116_),
    .A2(_n0117_),
    .A3(_n0143_),
    .B1(dft_hf_1_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0575_));
 sky130_fd_sc_hd__nor2_1 _comb_0543_ (.A(dft_hf_0_b4),
    .B(_n0364_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0576_));
 sky130_fd_sc_hd__and2_1 _comb_0544_ (.A(\u_uart_rx.data_work[1] ),
    .B(dft_hf_1_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0577_));
 sky130_fd_sc_hd__nand2_1 _comb_0545_ (.A(\u_apb_regs.baud_reg[7] ),
    .B(_n0023_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0578_));
 sky130_fd_sc_hd__and2_1 _comb_0546_ (.A(\u_spi2apb.data_sr[25] ),
    .B(dft_hf_2_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0579_));
 sky130_fd_sc_hd__nor2_1 _comb_0547_ (.A(_n0580_),
    .B(net10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0581_));
 sky130_fd_sc_hd__nand4b_1 _comb_0548_ (.A_N(\u_uart_rx.rx_valid ),
    .B(net15),
    .C(_n0281_),
    .D(_n0288_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0582_));
 sky130_fd_sc_hd__a211oi_1 _comb_0549_ (.A1(\u_apb_regs.irq ),
    .A2(_n0367_),
    .B1(_n0582_),
    .C1(net24),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0583_));
 sky130_fd_sc_hd__o21ai_2 _comb_0550_ (.A1(\u_apb_regs.irq ),
    .A2(_n0367_),
    .B1(_n0583_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0584_));
 sky130_fd_sc_hd__nor2_1 _comb_0551_ (.A(_n0585_),
    .B(net10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0586_));
 sky130_fd_sc_hd__and2_1 _comb_0552_ (.A(net167),
    .B(dft_hf_2_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0587_));
 sky130_fd_sc_hd__and2_1 _comb_0553_ (.A(net146),
    .B(dft_hf_2_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0588_));
 sky130_fd_sc_hd__mux2_1 _comb_0554_ (.A0(net45),
    .A1(net40),
    .S(\u_spi2apb.bit_cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0589_));
 sky130_fd_sc_hd__xor2_1 _comb_0555_ (.A(\u_spi2apb.bit_cnt[1] ),
    .B(\u_spi2apb.bit_cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0590_));
 sky130_fd_sc_hd__inv_1 _comb_0556_ (.A(\u_uart_tx.tx_done ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0365_));
 sky130_fd_sc_hd__and4_1 _comb_0557_ (.A(\u_apb_regs.baud_reg[8] ),
    .B(\u_apb_regs.baud_reg[9] ),
    .C(\u_apb_regs.baud_reg[7] ),
    .D(_n0023_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0025_));
 sky130_fd_sc_hd__a22o_1 _comb_0558_ (.A1(\u_spi2apb.bit_cnt[1] ),
    .A2(_n0075_),
    .B1(_n0590_),
    .B2(net45),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0591_));
 sky130_fd_sc_hd__and2_1 _comb_0559_ (.A(net142),
    .B(dft_hf_2_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0592_));
 sky130_fd_sc_hd__and2_1 _comb_0560_ (.A(net141),
    .B(dft_hf_2_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0593_));
 sky130_fd_sc_hd__and2_1 _comb_0561_ (.A(net140),
    .B(dft_hf_2_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0594_));
 sky130_fd_sc_hd__a22oi_1 _comb_0562_ (.A1(_n0082_),
    .A2(_n0306_),
    .B1(_n0312_),
    .B2(_n0331_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0595_));
 sky130_fd_sc_hd__o21ai_1 _comb_0563_ (.A1(_n0071_),
    .A2(_n0595_),
    .B1(dft_hf_2_b1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0596_));
 sky130_fd_sc_hd__a31o_1 _comb_0564_ (.A1(_n0312_),
    .A2(_n0314_),
    .A3(_n0315_),
    .B1(_n0596_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0597_));
 sky130_fd_sc_hd__and2_1 _comb_0565_ (.A(net131),
    .B(dft_hf_2_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0598_));
 sky130_fd_sc_hd__and2_1 _comb_0566_ (.A(net152),
    .B(dft_hf_2_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0599_));
 sky130_fd_sc_hd__a22o_1 _comb_0567_ (.A1(\u_spi2apb.data_sr[10] ),
    .A2(dft_hf_2_b2),
    .B1(net41),
    .B2(net128),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0600_));
 sky130_fd_sc_hd__xnor2_1 _comb_0568_ (.A(\u_apb_regs.baud_reg[10] ),
    .B(_n0025_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0038_));
 sky130_fd_sc_hd__a22o_1 _comb_0569_ (.A1(\u_spi2apb.data_sr[9] ),
    .A2(dft_hf_2_b1),
    .B1(_n0564_),
    .B2(\u_apb_regs.baud_reg[10] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0601_));
 sky130_fd_sc_hd__a22o_1 _comb_0570_ (.A1(\u_spi2apb.data_sr[8] ),
    .A2(dft_hf_2_b1),
    .B1(_n0564_),
    .B2(net127),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0602_));
 sky130_fd_sc_hd__a22o_1 _comb_0571_ (.A1(\u_spi2apb.data_sr[7] ),
    .A2(dft_hf_2_b1),
    .B1(_n0564_),
    .B2(net139),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0603_));
 sky130_fd_sc_hd__a22oi_1 _comb_0572_ (.A1(\u_apb_regs.overrun_reg ),
    .A2(net52),
    .B1(net51),
    .B2(\u_apb_regs.txdata_reg[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0604_));
 sky130_fd_sc_hd__a22oi_1 _comb_0573_ (.A1(\u_apb_regs.baud_reg[7] ),
    .A2(net57),
    .B1(net54),
    .B2(\u_apb_regs.rxdata_reg[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0605_));
 sky130_fd_sc_hd__nand2_1 _comb_0574_ (.A(_n0604_),
    .B(_n0605_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0606_));
 sky130_fd_sc_hd__a22o_1 _comb_0575_ (.A1(\u_spi2apb.data_sr[6] ),
    .A2(dft_hf_2_b1),
    .B1(net47),
    .B2(_n0606_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0607_));
 sky130_fd_sc_hd__a22oi_1 _comb_0576_ (.A1(\u_apb_regs.rxdata_reg[6] ),
    .A2(net54),
    .B1(net53),
    .B2(\u_apb_regs.frame_err_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0608_));
 sky130_fd_sc_hd__nand2_1 _comb_0577_ (.A(\u_apb_regs.baud_reg[6] ),
    .B(net57),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0609_));
 sky130_fd_sc_hd__a22oi_1 _comb_0578_ (.A1(net74),
    .A2(_n0120_),
    .B1(net50),
    .B2(\u_apb_regs.txdata_reg[6] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0610_));
 sky130_fd_sc_hd__nor2_1 _comb_0579_ (.A(_n0611_),
    .B(_n0416_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0043_));
 sky130_fd_sc_hd__nand3_1 _comb_0580_ (.A(_n0608_),
    .B(_n0609_),
    .C(_n0610_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0612_));
 sky130_fd_sc_hd__a22o_1 _comb_0581_ (.A1(\u_spi2apb.data_sr[5] ),
    .A2(dft_hf_2_b2),
    .B1(net47),
    .B2(_n0612_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0613_));
 sky130_fd_sc_hd__nand2_1 _comb_0582_ (.A(net74),
    .B(net53),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0614_));
 sky130_fd_sc_hd__a22oi_1 _comb_0583_ (.A1(\u_apb_regs.rxdata_reg[5] ),
    .A2(net54),
    .B1(net50),
    .B2(\u_apb_regs.txdata_reg[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0615_));
 sky130_fd_sc_hd__a22oi_1 _comb_0584_ (.A1(\u_apb_regs.baud_reg[5] ),
    .A2(net57),
    .B1(net55),
    .B2(\u_apb_regs.cfg_reg[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0616_));
 sky130_fd_sc_hd__nand3_1 _comb_0585_ (.A(_n0614_),
    .B(_n0615_),
    .C(_n0616_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0617_));
 sky130_fd_sc_hd__a22o_1 _comb_0586_ (.A1(\u_spi2apb.data_sr[4] ),
    .A2(dft_hf_2_b0),
    .B1(net47),
    .B2(_n0617_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0618_));
 sky130_fd_sc_hd__a22oi_1 _comb_0587_ (.A1(\u_apb_regs.cfg_reg[5] ),
    .A2(net52),
    .B1(net51),
    .B2(\u_apb_regs.txdata_reg[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0619_));
 sky130_fd_sc_hd__nand2_1 _comb_0588_ (.A(\u_apb_regs.rxdata_reg[4] ),
    .B(net54),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0620_));
 sky130_fd_sc_hd__a22oi_1 _comb_0589_ (.A1(\u_apb_regs.baud_reg[4] ),
    .A2(net57),
    .B1(net55),
    .B2(\u_apb_regs.cfg_reg[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0621_));
 sky130_fd_sc_hd__xnor2_1 _comb_0590_ (.A(\u_baud_gen.cnt[11] ),
    .B(_n0416_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0034_));
 sky130_fd_sc_hd__nand3_1 _comb_0591_ (.A(_n0619_),
    .B(_n0620_),
    .C(_n0621_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0622_));
 sky130_fd_sc_hd__a22o_1 _comb_0592_ (.A1(\u_spi2apb.data_sr[3] ),
    .A2(dft_hf_2_b0),
    .B1(net47),
    .B2(_n0622_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0623_));
 sky130_fd_sc_hd__nand2b_1 _comb_0593_ (.A_N(_n0053_),
    .B(net53),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0624_));
 sky130_fd_sc_hd__a22oi_1 _comb_0594_ (.A1(\u_apb_regs.baud_reg[3] ),
    .A2(net57),
    .B1(net55),
    .B2(\u_apb_regs.cfg_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0625_));
 sky130_fd_sc_hd__a22oi_1 _comb_0595_ (.A1(\u_apb_regs.rxdata_reg[3] ),
    .A2(net54),
    .B1(net50),
    .B2(\u_apb_regs.txdata_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0626_));
 sky130_fd_sc_hd__nand3_1 _comb_0596_ (.A(_n0624_),
    .B(_n0625_),
    .C(_n0626_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0627_));
 sky130_fd_sc_hd__a22o_1 _comb_0597_ (.A1(\u_spi2apb.data_sr[2] ),
    .A2(dft_hf_2_b0),
    .B1(net47),
    .B2(_n0627_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0628_));
 sky130_fd_sc_hd__a22oi_1 _comb_0598_ (.A1(\u_apb_regs.cfg_reg[1] ),
    .A2(net56),
    .B1(_n0127_),
    .B2(\u_apb_regs.txdata_reg[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0629_));
 sky130_fd_sc_hd__a22oi_1 _comb_0599_ (.A1(\u_apb_regs.rxdata_reg[1] ),
    .A2(net54),
    .B1(_n0124_),
    .B2(\u_apb_regs.rx_done_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0630_));
 sky130_fd_sc_hd__a22oi_1 _comb_0600_ (.A1(\u_apb_regs.baud_reg[1] ),
    .A2(_n0118_),
    .B1(_n0169_),
    .B2(\u_apb_regs.ier_reg[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0631_));
 sky130_fd_sc_hd__inv_1 _comb_0601_ (.A(_n0034_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0065_));
 sky130_fd_sc_hd__nand3_1 _comb_0602_ (.A(_n0629_),
    .B(_n0630_),
    .C(_n0631_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0632_));
 sky130_fd_sc_hd__a22o_1 _comb_0603_ (.A1(\u_spi2apb.data_sr[0] ),
    .A2(dft_hf_2_b1),
    .B1(net47),
    .B2(_n0632_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0633_));
 sky130_fd_sc_hd__a22oi_1 _comb_0604_ (.A1(\u_apb_regs.cfg_reg[0] ),
    .A2(net56),
    .B1(net54),
    .B2(\u_apb_regs.rxdata_reg[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0634_));
 sky130_fd_sc_hd__a22oi_1 _comb_0605_ (.A1(\u_apb_regs.txdata_reg[0] ),
    .A2(_n0127_),
    .B1(_n0169_),
    .B2(\u_apb_regs.ier_reg[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0635_));
 sky130_fd_sc_hd__a22oi_1 _comb_0606_ (.A1(\u_apb_regs.baud_reg[0] ),
    .A2(_n0118_),
    .B1(net52),
    .B2(\u_uart_tx.tx_done ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0636_));
 sky130_fd_sc_hd__nand3_1 _comb_0607_ (.A(_n0634_),
    .B(_n0635_),
    .C(_n0636_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0637_));
 sky130_fd_sc_hd__nor3_1 _comb_0608_ (.A(_n0087_),
    .B(_n0071_),
    .C(_n0595_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0638_));
 sky130_fd_sc_hd__a22o_1 _comb_0609_ (.A1(_n0280_),
    .A2(_n0637_),
    .B1(_n0638_),
    .B2(net98),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0639_));
 sky130_fd_sc_hd__a22oi_1 _comb_0610_ (.A1(\u_apb_regs.cfg_reg[2] ),
    .A2(net56),
    .B1(_n0169_),
    .B2(\u_apb_regs.ier_reg[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0640_));
 sky130_fd_sc_hd__a22oi_1 _comb_0611_ (.A1(\u_apb_regs.baud_reg[2] ),
    .A2(_n0118_),
    .B1(net51),
    .B2(\u_apb_regs.txdata_reg[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0641_));
 sky130_fd_sc_hd__nand3_1 _comb_0612_ (.A(\u_apb_regs.baud_reg[10] ),
    .B(\u_apb_regs.baud_reg[11] ),
    .C(_n0025_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0044_));
 sky130_fd_sc_hd__a22oi_1 _comb_0613_ (.A1(\u_apb_regs.rxdata_reg[2] ),
    .A2(_n0123_),
    .B1(net52),
    .B2(\u_apb_regs.parity_err_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0642_));
 sky130_fd_sc_hd__nand3_1 _comb_0614_ (.A(_n0640_),
    .B(_n0641_),
    .C(_n0642_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0643_));
 sky130_fd_sc_hd__a22o_1 _comb_0615_ (.A1(\u_spi2apb.data_sr[1] ),
    .A2(dft_hf_2_b0),
    .B1(net47),
    .B2(_n0643_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0644_));
 sky130_fd_sc_hd__and2_1 _comb_0616_ (.A(net150),
    .B(dft_hf_2_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0645_));
 sky130_fd_sc_hd__and2_1 _comb_0617_ (.A(net134),
    .B(dft_hf_2_b4),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0646_));
 sky130_fd_sc_hd__and2_1 _comb_0618_ (.A(\u_spi2apb.data_sr[14] ),
    .B(dft_hf_1_b3),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0647_));
 sky130_fd_sc_hd__a22o_1 _comb_0619_ (.A1(\u_spi2apb.data_sr[13] ),
    .A2(dft_hf_2_b0),
    .B1(net41),
    .B2(net138),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0648_));
 sky130_fd_sc_hd__a22o_1 _comb_0620_ (.A1(\u_spi2apb.data_sr[12] ),
    .A2(dft_hf_2_b2),
    .B1(net41),
    .B2(net133),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0649_));
 sky130_fd_sc_hd__a22o_1 _comb_0621_ (.A1(\u_spi2apb.data_sr[11] ),
    .A2(dft_hf_2_b2),
    .B1(net41),
    .B2(\u_apb_regs.baud_reg[12] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0650_));
 sky130_fd_sc_hd__and2_1 _comb_0622_ (.A(\u_spi2apb.data_sr[15] ),
    .B(dft_hf_2_b2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0651_));
 sky130_fd_sc_hd__a21o_1 _comb_0623_ (.A1(\u_apb_regs.baud_reg[10] ),
    .A2(_n0025_),
    .B1(\u_apb_regs.baud_reg[11] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0652_));
 sky130_fd_sc_hd__buf_1 _comb_0624_ (.A(net94),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0653_));
 sky130_fd_sc_hd__buf_1 _comb_0625_ (.A(net76),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0654_));
 sky130_fd_sc_hd__nand2_1 _comb_0626_ (.A(_n0044_),
    .B(_n0652_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0035_));
 sky130_fd_sc_hd__a22oi_1 _comb_0627_ (.A1(_n0037_),
    .A2(_n0038_),
    .B1(net175),
    .B2(_n0035_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0040_));
 sky130_fd_sc_hd__a21oi_1 _comb_0628_ (.A1(\u_baud_gen.cnt[0] ),
    .A2(\u_baud_gen.cnt[1] ),
    .B1(\u_baud_gen.cnt[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0655_));
 sky130_fd_sc_hd__inv_1 _comb_0629_ (.A(\u_uart_tx.bit_idx[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0239_));
 sky130_fd_sc_hd__or2_1 _comb_0630_ (.A(_n0328_),
    .B(_n0655_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0189_));
 sky130_fd_sc_hd__xor2_1 _comb_0631_ (.A(\u_baud_gen.cnt[0] ),
    .B(\u_baud_gen.cnt[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0656_));
 sky130_fd_sc_hd__inv_1 _comb_0632_ (.A(_n0656_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0553_));
 sky130_fd_sc_hd__o21ai_1 _comb_0633_ (.A1(\u_apb_regs.baud_reg[0] ),
    .A2(_n0522_),
    .B1(\u_baud_gen.cnt[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0657_));
 sky130_fd_sc_hd__a22oi_1 _comb_0634_ (.A1(\u_apb_regs.baud_reg[0] ),
    .A2(_n0522_),
    .B1(_n0553_),
    .B2(\u_apb_regs.baud_reg[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0658_));
 sky130_fd_sc_hd__a2bb2oi_1 _comb_0635_ (.A1_N(\u_apb_regs.baud_reg[1] ),
    .A2_N(_n0553_),
    .B1(_n0657_),
    .B2(_n0658_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0659_));
 sky130_fd_sc_hd__a22o_1 _comb_0636_ (.A1(_n0522_),
    .A2(_n0533_),
    .B1(_n0189_),
    .B2(\u_apb_regs.baud_reg[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0660_));
 sky130_fd_sc_hd__o22ai_1 _comb_0637_ (.A1(\u_apb_regs.baud_reg[2] ),
    .A2(_n0189_),
    .B1(_n0659_),
    .B2(_n0660_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0661_));
 sky130_fd_sc_hd__xnor2_1 _comb_0638_ (.A(\u_baud_gen.cnt[3] ),
    .B(_n0328_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0585_));
 sky130_fd_sc_hd__nand2_1 _comb_0639_ (.A(\u_apb_regs.baud_reg[3] ),
    .B(_n0585_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0662_));
 sky130_fd_sc_hd__inv_1 _comb_0640_ (.A(\u_uart_rx.frame_err_work ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0183_));
 sky130_fd_sc_hd__o22ai_1 _comb_0641_ (.A1(\u_apb_regs.baud_reg[4] ),
    .A2(_n0059_),
    .B1(_n0585_),
    .B2(\u_apb_regs.baud_reg[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0663_));
 sky130_fd_sc_hd__a211oi_1 _comb_0642_ (.A1(_n0661_),
    .A2(_n0662_),
    .B1(_n0663_),
    .C1(_n0544_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0664_));
 sky130_fd_sc_hd__o21ai_1 _comb_0643_ (.A1(\u_apb_regs.baud_reg[4] ),
    .A2(_n0544_),
    .B1(_n0059_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0665_));
 sky130_fd_sc_hd__a21oi_1 _comb_0644_ (.A1(\u_apb_regs.baud_reg[4] ),
    .A2(_n0544_),
    .B1(_n0665_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0666_));
 sky130_fd_sc_hd__xor2_1 _comb_0645_ (.A(\u_apb_regs.baud_reg[5] ),
    .B(_n0556_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0667_));
 sky130_fd_sc_hd__xor2_1 _comb_0646_ (.A(\u_baud_gen.cnt[5] ),
    .B(_n0340_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0668_));
 sky130_fd_sc_hd__inv_1 _comb_0647_ (.A(_n0668_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0067_));
 sky130_fd_sc_hd__a2bb2oi_1 _comb_0648_ (.A1_N(_n0664_),
    .A2_N(_n0666_),
    .B1(_n0667_),
    .B2(_n0668_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0669_));
 sky130_fd_sc_hd__xnor2_1 _comb_0649_ (.A(\u_baud_gen.cnt[6] ),
    .B(_n0373_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0670_));
 sky130_fd_sc_hd__inv_1 _comb_0650_ (.A(_n0670_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0557_));
 sky130_fd_sc_hd__inv_1 _comb_0651_ (.A(\u_baud_gen.cnt[11] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0611_));
 sky130_fd_sc_hd__a31oi_1 _comb_0652_ (.A1(\u_apb_regs.baud_reg[5] ),
    .A2(\u_apb_regs.baud_reg[4] ),
    .A3(_n0544_),
    .B1(\u_apb_regs.baud_reg[6] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0671_));
 sky130_fd_sc_hd__or2_1 _comb_0653_ (.A(_n0023_),
    .B(_n0671_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0672_));
 sky130_fd_sc_hd__o22ai_1 _comb_0654_ (.A1(_n0667_),
    .A2(_n0668_),
    .B1(_n0670_),
    .B2(_n0672_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0673_));
 sky130_fd_sc_hd__nand2_1 _comb_0655_ (.A(_n0670_),
    .B(_n0672_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0674_));
 sky130_fd_sc_hd__xor2_1 _comb_0656_ (.A(\u_apb_regs.baud_reg[7] ),
    .B(_n0023_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(_n0675_));
 sky130_fd_sc_hd__xnor2_1 _comb_0657_ (.A(_n0017_),
    .B(_n0385_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0580_));
 sky130_fd_sc_hd__o221ai_1 _comb_0658_ (.A1(_n0669_),
    .A2(_n0673_),
    .B1(_n0675_),
    .B2(_n0580_),
    .C1(_n0674_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0030_));
 sky130_fd_sc_hd__xnor2_1 _comb_0659_ (.A(\u_baud_gen.cnt[8] ),
    .B(_n0019_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0027_));
 sky130_fd_sc_hd__xnor2_1 _comb_0660_ (.A(\u_apb_regs.baud_reg[8] ),
    .B(_n0578_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0028_));
 sky130_fd_sc_hd__a22oi_1 _comb_0661_ (.A1(_n0675_),
    .A2(_n0580_),
    .B1(_n0027_),
    .B2(_n0028_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Y(_n0031_));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_clk (.A(clk),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_clk));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_clk_regs (.A(clk_regs),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_clk_regs));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_dft_icg_gclk_00 (.A(dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_dft_icg_gclk_00));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_dft_icg_gclk_01 (.A(dft_icg_gclk_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_dft_icg_gclk_01));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_dft_icg_gclk_02 (.A(dft_icg_gclk_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_dft_icg_gclk_02));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_dft_icg_gclk_03 (.A(dft_icg_gclk_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_dft_icg_gclk_03));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_dft_icg_gclk_04 (.A(dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_dft_icg_gclk_04));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_dft_icg_gclk_05 (.A(dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_dft_icg_gclk_05));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_dft_icg_gclk_06 (.A(dft_icg_gclk_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_dft_icg_gclk_06));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_0_dft_icg_gclk_07 (.A(dft_icg_gclk_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_0_dft_icg_gclk_07));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_0__f_clk (.A(clknet_0_clk),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_0__leaf_clk));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_0__f_clk_regs (.A(clknet_0_clk_regs),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_0__leaf_clk_regs));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_0__f_dft_icg_gclk_01 (.A(clknet_0_dft_icg_gclk_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_0__leaf_dft_icg_gclk_01));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_0__f_dft_icg_gclk_02 (.A(clknet_0_dft_icg_gclk_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_0__leaf_dft_icg_gclk_02));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_0__f_dft_icg_gclk_06 (.A(clknet_0_dft_icg_gclk_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_0__leaf_dft_icg_gclk_06));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_0__f_dft_icg_gclk_07 (.A(clknet_0_dft_icg_gclk_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_0__leaf_dft_icg_gclk_07));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_1__f_clk (.A(clknet_0_clk),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_1__leaf_clk));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_1__f_clk_regs (.A(clknet_0_clk_regs),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_1__leaf_clk_regs));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_1__f_dft_icg_gclk_01 (.A(clknet_0_dft_icg_gclk_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_1__leaf_dft_icg_gclk_01));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_1__f_dft_icg_gclk_02 (.A(clknet_0_dft_icg_gclk_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_1__leaf_dft_icg_gclk_02));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_1__f_dft_icg_gclk_06 (.A(clknet_0_dft_icg_gclk_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_1__leaf_dft_icg_gclk_06));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_1_1__f_dft_icg_gclk_07 (.A(clknet_0_dft_icg_gclk_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_1_1__leaf_dft_icg_gclk_07));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_0__f_dft_icg_gclk_00 (.A(clknet_0_dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_0__leaf_dft_icg_gclk_00));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_0__f_dft_icg_gclk_03 (.A(clknet_0_dft_icg_gclk_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_0__leaf_dft_icg_gclk_03));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_0__f_dft_icg_gclk_04 (.A(clknet_0_dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_0__leaf_dft_icg_gclk_04));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_0__f_dft_icg_gclk_05 (.A(clknet_0_dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_0__leaf_dft_icg_gclk_05));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_1__f_dft_icg_gclk_00 (.A(clknet_0_dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_1__leaf_dft_icg_gclk_00));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_1__f_dft_icg_gclk_03 (.A(clknet_0_dft_icg_gclk_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_1__leaf_dft_icg_gclk_03));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_1__f_dft_icg_gclk_04 (.A(clknet_0_dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_1__leaf_dft_icg_gclk_04));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_1__f_dft_icg_gclk_05 (.A(clknet_0_dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_1__leaf_dft_icg_gclk_05));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_2__f_dft_icg_gclk_00 (.A(clknet_0_dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_2__leaf_dft_icg_gclk_00));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_2__f_dft_icg_gclk_03 (.A(clknet_0_dft_icg_gclk_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_2__leaf_dft_icg_gclk_03));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_2__f_dft_icg_gclk_04 (.A(clknet_0_dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_2__leaf_dft_icg_gclk_04));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_2__f_dft_icg_gclk_05 (.A(clknet_0_dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_2__leaf_dft_icg_gclk_05));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_3__f_dft_icg_gclk_00 (.A(clknet_0_dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_3__leaf_dft_icg_gclk_00));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_3__f_dft_icg_gclk_03 (.A(clknet_0_dft_icg_gclk_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_3__leaf_dft_icg_gclk_03));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_3__f_dft_icg_gclk_04 (.A(clknet_0_dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_3__leaf_dft_icg_gclk_04));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_2_3__f_dft_icg_gclk_05 (.A(clknet_0_dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clknet_2_3__leaf_dft_icg_gclk_05));
 sky130_fd_sc_hd__clkbuf_2 clkbuf_regs_0_clk (.A(delaynet_2_clk),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(clk_regs));
 sky130_fd_sc_hd__clkbuf_4 clkload0 (.A(clknet_1_0__leaf_clk_regs),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_4 clkload1 (.A(clknet_1_1__leaf_dft_icg_gclk_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_8 clkload10 (.A(clknet_1_1__leaf_dft_icg_gclk_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__inv_1 clkload11 (.A(clknet_1_1__leaf_dft_icg_gclk_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_8 clkload12 (.A(clknet_2_1__leaf_dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__inv_1 clkload13 (.A(clknet_2_2__leaf_dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__inv_1 clkload14 (.A(clknet_2_3__leaf_dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_4 clkload2 (.A(clknet_1_0__leaf_dft_icg_gclk_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_4 clkload3 (.A(clknet_2_0__leaf_dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__inv_1 clkload4 (.A(clknet_2_1__leaf_dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_8 clkload5 (.A(clknet_2_3__leaf_dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_4 clkload6 (.A(clknet_2_0__leaf_dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_4 clkload7 (.A(clknet_2_1__leaf_dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_8 clkload8 (.A(clknet_2_3__leaf_dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_4 clkload9 (.A(clknet_2_3__leaf_dft_icg_gclk_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR));
 sky130_fd_sc_hd__clkbuf_2 delaybuf_0_clk (.A(clk),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(delaynet_0_clk));
 sky130_fd_sc_hd__clkbuf_2 delaybuf_1_clk (.A(delaynet_0_clk),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(delaynet_1_clk));
 sky130_fd_sc_hd__clkbuf_2 delaybuf_2_clk (.A(delaynet_1_clk),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(delaynet_2_clk));
 sky130_fd_sc_hd__buf_1 fanout13 (.A(_n0288_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net13));
 sky130_fd_sc_hd__buf_1 fanout14 (.A(_n0275_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net14));
 sky130_fd_sc_hd__buf_1 fanout15 (.A(_n0275_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net15));
 sky130_fd_sc_hd__buf_1 fanout16 (.A(_n0255_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net16));
 sky130_fd_sc_hd__buf_1 fanout17 (.A(_n0255_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net17));
 sky130_fd_sc_hd__clkbuf_2 fanout19 (.A(_n0224_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net19));
 sky130_fd_sc_hd__buf_1 fanout37 (.A(_n0210_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net37));
 sky130_fd_sc_hd__clkbuf_2 fanout47 (.A(_n0280_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net47));
 sky130_fd_sc_hd__clkbuf_2 fanout54 (.A(_n0123_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net54));
 sky130_fd_sc_hd__buf_1 fanout71 (.A(\u_uart_rx.bit_index[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net71));
 sky130_fd_sc_hd__buf_1 fanout72 (.A(\u_uart_rx.bit_index[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net72));
 sky130_fd_sc_hd__buf_1 fanout73 (.A(\u_uart_tx.state[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net73));
 sky130_fd_sc_hd__clkbuf_2 fanout74 (.A(\u_apb_regs.cfg_reg[6] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net74));
 sky130_fd_sc_hd__buf_2 hold100 (.A(net162),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net100));
 sky130_fd_sc_hd__buf_2 hold101 (.A(net163),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net101));
 sky130_fd_sc_hd__buf_2 hold102 (.A(\u_uart_rx.rx_data[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net102));
 sky130_fd_sc_hd__buf_2 hold103 (.A(_n0540_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net103));
 sky130_fd_sc_hd__buf_2 hold104 (.A(net164),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net104));
 sky130_fd_sc_hd__buf_2 hold105 (.A(\u_uart_rx.rx_data[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net105));
 sky130_fd_sc_hd__buf_2 hold106 (.A(_n0286_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net106));
 sky130_fd_sc_hd__buf_2 hold107 (.A(\u_uart_rx.rx_data[6] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net107));
 sky130_fd_sc_hd__buf_2 hold108 (.A(_n0542_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net108));
 sky130_fd_sc_hd__buf_2 hold109 (.A(\u_uart_rx.rx_data[7] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net109));
 sky130_fd_sc_hd__buf_2 hold110 (.A(_n0357_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net110));
 sky130_fd_sc_hd__buf_2 hold111 (.A(\u_uart_rx.rx_data[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net111));
 sky130_fd_sc_hd__buf_2 hold112 (.A(_n0538_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net112));
 sky130_fd_sc_hd__buf_2 hold113 (.A(\u_uart_rx.rx_data[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net113));
 sky130_fd_sc_hd__buf_2 hold114 (.A(_n0541_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net114));
 sky130_fd_sc_hd__buf_2 hold115 (.A(\u_uart_rx.rx_data[1] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net115));
 sky130_fd_sc_hd__buf_2 hold116 (.A(_n0539_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net116));
 sky130_fd_sc_hd__buf_2 hold117 (.A(\u_uart_rx.rx_data[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net117));
 sky130_fd_sc_hd__buf_2 hold118 (.A(_n0285_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net118));
 sky130_fd_sc_hd__buf_2 hold119 (.A(\u_uart_rx.rx_valid ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net119));
 sky130_fd_sc_hd__buf_2 hold120 (.A(_n0362_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net120));
 sky130_fd_sc_hd__buf_2 hold121 (.A(\u_uart_rx.frame_err_work ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net121));
 sky130_fd_sc_hd__buf_2 hold122 (.A(\u_uart_rx.parity_err ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net122));
 sky130_fd_sc_hd__buf_2 hold123 (.A(_n0355_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net123));
 sky130_fd_sc_hd__buf_2 hold124 (.A(\u_uart_rx.frame_err ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net124));
 sky130_fd_sc_hd__buf_2 hold125 (.A(_n0360_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net125));
 sky130_fd_sc_hd__buf_2 hold126 (.A(\u_baud_gen.cnt[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net126));
 sky130_fd_sc_hd__buf_2 hold127 (.A(\u_apb_regs.baud_reg[9] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net127));
 sky130_fd_sc_hd__buf_2 hold128 (.A(\u_apb_regs.baud_reg[11] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net128));
 sky130_fd_sc_hd__buf_2 hold129 (.A(\u_spi2apb.data_sr[23] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net129));
 sky130_fd_sc_hd__buf_2 hold130 (.A(\u_uart_tx.stop2_r ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net130));
 sky130_fd_sc_hd__buf_2 hold131 (.A(\u_spi2apb.data_sr[27] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net131));
 sky130_fd_sc_hd__buf_2 hold132 (.A(\u_uart_tx.shreg[5] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net132));
 sky130_fd_sc_hd__buf_2 hold133 (.A(\u_apb_regs.baud_reg[13] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net133));
 sky130_fd_sc_hd__buf_2 hold134 (.A(\u_spi2apb.data_sr[22] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net134));
 sky130_fd_sc_hd__buf_2 hold135 (.A(\u_uart_rx.second_stop ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net135));
 sky130_fd_sc_hd__buf_2 hold136 (.A(\u_uart_rx.tick_count[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net136));
 sky130_fd_sc_hd__buf_2 hold137 (.A(\u_uart_rx.last_bit[0] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net137));
 sky130_fd_sc_hd__buf_2 hold138 (.A(\u_apb_regs.baud_reg[14] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net138));
 sky130_fd_sc_hd__buf_2 hold139 (.A(\u_apb_regs.baud_reg[8] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net139));
 sky130_fd_sc_hd__buf_2 hold140 (.A(\u_spi2apb.data_sr[16] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net140));
 sky130_fd_sc_hd__buf_2 hold141 (.A(\u_spi2apb.data_sr[26] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net141));
 sky130_fd_sc_hd__buf_2 hold142 (.A(\u_spi2apb.data_sr[29] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net142));
 sky130_fd_sc_hd__buf_2 hold143 (.A(\u_spi2apb.data_sr[18] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net143));
 sky130_fd_sc_hd__buf_2 hold144 (.A(\u_spi2apb.u_sync_cs.sync_out ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net144));
 sky130_fd_sc_hd__buf_2 hold145 (.A(\u_spi2apb.data_sr[20] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net145));
 sky130_fd_sc_hd__buf_2 hold146 (.A(\u_spi2apb.data_sr[19] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net146));
 sky130_fd_sc_hd__buf_2 hold147 (.A(\u_uart_rx.parity_err_work ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net147));
 sky130_fd_sc_hd__buf_2 hold148 (.A(\u_uart_tx.bit_idx[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net148));
 sky130_fd_sc_hd__buf_2 hold149 (.A(\u_uart_tx.shreg[6] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net149));
 sky130_fd_sc_hd__buf_2 hold150 (.A(\u_spi2apb.data_sr[21] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net150));
 sky130_fd_sc_hd__buf_2 hold151 (.A(\u_spi2apb.data_sr[24] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net151));
 sky130_fd_sc_hd__buf_2 hold152 (.A(\u_spi2apb.data_sr[28] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net152));
 sky130_fd_sc_hd__buf_2 hold153 (.A(\u_uart_rx.data_work[4] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net153));
 sky130_fd_sc_hd__buf_2 hold154 (.A(\u_uart_tx.par_en_r ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net154));
 sky130_fd_sc_hd__buf_2 hold155 (.A(\u_uart_rx.data_work[2] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net155));
 sky130_fd_sc_hd__buf_2 hold156 (.A(\u_spi2apb.penable ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net156));
 sky130_fd_sc_hd__buf_2 hold157 (.A(\u_apb_regs.irq ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net157));
 sky130_fd_sc_hd__buf_2 hold158 (.A(\u_spi2apb.data_sr[17] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net158));
 sky130_fd_sc_hd__buf_2 hold159 (.A(\u_spi2apb.data_sr[30] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net159));
 sky130_fd_sc_hd__buf_2 hold160 (.A(\u_spi2apb.u_sync_mosi.meta_q ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net160));
 sky130_fd_sc_hd__buf_2 hold161 (.A(\u_spi2apb.u_sync_sclk.meta_q ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net161));
 sky130_fd_sc_hd__buf_2 hold162 (.A(\u_spi2apb.u_sync_cs.meta_q ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net162));
 sky130_fd_sc_hd__buf_2 hold163 (.A(\u_sync_cts.meta_q ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net163));
 sky130_fd_sc_hd__buf_2 hold164 (.A(\u_sync_rx.meta_q ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net164));
 sky130_fd_sc_hd__buf_2 hold165 (.A(\u_uart_rx.rx_data[3] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net165));
 sky130_fd_sc_hd__buf_2 hold166 (.A(\u_spi2apb.data_sr[17] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net166));
 sky130_fd_sc_hd__buf_2 hold167 (.A(\u_spi2apb.data_sr[30] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net167));
 sky130_fd_sc_hd__buf_2 hold168 (.A(\u_spi2apb.data_sr[27] ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net168));
 sky130_fd_sc_hd__buf_2 hold92 (.A(net97),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net92));
 sky130_fd_sc_hd__buf_2 hold93 (.A(_n0639_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net93));
 sky130_fd_sc_hd__buf_2 hold94 (.A(\u_spi2apb.u_sync_sclk.sync_out ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net94));
 sky130_fd_sc_hd__buf_2 hold95 (.A(_n0653_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net95));
 sky130_fd_sc_hd__buf_2 hold96 (.A(net161),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net96));
 sky130_fd_sc_hd__buf_2 hold97 (.A(\u_spi2apb.u_sync_mosi.sync_out ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net97));
 sky130_fd_sc_hd__buf_2 hold98 (.A(net92),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net98));
 sky130_fd_sc_hd__buf_2 hold99 (.A(net160),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net99));
 sky130_fd_sc_hd__buf_2 input1 (.A(ui_in[0]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net1));
 sky130_fd_sc_hd__buf_2 input2 (.A(ui_in[1]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net2));
 sky130_fd_sc_hd__buf_2 input3 (.A(ui_in[2]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net3));
 sky130_fd_sc_hd__buf_2 input4 (.A(ui_in[3]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net4));
 sky130_fd_sc_hd__buf_2 input5 (.A(ui_in[4]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net5));
 sky130_fd_sc_hd__buf_2 input6 (.A(ui_in[5]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net6));
 sky130_fd_sc_hd__buf_2 input7 (.A(ui_in[6]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net7));
 sky130_fd_sc_hd__buf_2 input8 (.A(ui_in[7]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net8));
 sky130_fd_sc_hd__buf_2 input9 (.A(uio_in[0]),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net9));
 sky130_fd_sc_hd__clkbuf_2 max_cap10 (.A(_n0057_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net10));
 sky130_fd_sc_hd__buf_1 max_cap11 (.A(_n0405_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net11));
 sky130_fd_sc_hd__clkbuf_2 max_cap169 (.A(net16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net169));
 sky130_fd_sc_hd__buf_2 max_cap170 (.A(net14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net170));
 sky130_fd_sc_hd__buf_2 max_cap171 (.A(net13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net171));
 sky130_fd_sc_hd__buf_1 max_cap172 (.A(_n0548_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net172));
 sky130_fd_sc_hd__buf_1 max_cap173 (.A(_n0283_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net173));
 sky130_fd_sc_hd__buf_2 max_cap174 (.A(net37),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net174));
 sky130_fd_sc_hd__buf_1 max_cap175 (.A(_n0034_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net175));
 sky130_fd_sc_hd__buf_2 max_cap176 (.A(net73),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net176));
 sky130_fd_sc_hd__clkbuf_2 max_cap177 (.A(net72),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net177));
 sky130_fd_sc_hd__clkbuf_2 max_cap178 (.A(net71),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net178));
 sky130_fd_sc_hd__buf_1 max_cap18 (.A(_n0248_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net18));
 sky130_fd_sc_hd__buf_1 max_cap20 (.A(_n0575_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net20));
 sky130_fd_sc_hd__buf_1 max_cap21 (.A(_n0451_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net21));
 sky130_fd_sc_hd__buf_1 max_cap23 (.A(_n0198_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net23));
 sky130_fd_sc_hd__buf_1 max_cap24 (.A(_n0170_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net24));
 sky130_fd_sc_hd__buf_1 max_cap27 (.A(net28),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net27));
 sky130_fd_sc_hd__clkbuf_2 max_cap28 (.A(_n0205_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net28));
 sky130_fd_sc_hd__clkbuf_2 max_cap29 (.A(_n0283_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net29));
 sky130_fd_sc_hd__buf_1 max_cap30 (.A(_n0245_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net30));
 sky130_fd_sc_hd__clkbuf_2 max_cap31 (.A(_n0197_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net31));
 sky130_fd_sc_hd__clkbuf_2 max_cap32 (.A(_n0164_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net32));
 sky130_fd_sc_hd__clkbuf_2 max_cap33 (.A(_n0143_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net33));
 sky130_fd_sc_hd__buf_1 max_cap34 (.A(_n0092_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net34));
 sky130_fd_sc_hd__buf_1 max_cap35 (.A(net36),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net35));
 sky130_fd_sc_hd__buf_1 max_cap39 (.A(_n0282_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net39));
 sky130_fd_sc_hd__buf_1 max_cap40 (.A(_n0075_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net40));
 sky130_fd_sc_hd__clkbuf_2 max_cap41 (.A(_n0564_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net41));
 sky130_fd_sc_hd__buf_1 max_cap42 (.A(_n0061_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net42));
 sky130_fd_sc_hd__buf_1 max_cap43 (.A(_n0061_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net43));
 sky130_fd_sc_hd__buf_2 max_cap44 (.A(_n0085_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net44));
 sky130_fd_sc_hd__clkbuf_2 max_cap48 (.A(_n0240_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net48));
 sky130_fd_sc_hd__buf_1 max_cap49 (.A(_n0149_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net49));
 sky130_fd_sc_hd__clkbuf_2 max_cap50 (.A(net51),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net50));
 sky130_fd_sc_hd__buf_1 max_cap51 (.A(_n0127_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net51));
 sky130_fd_sc_hd__buf_1 max_cap52 (.A(_n0124_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net52));
 sky130_fd_sc_hd__buf_1 max_cap53 (.A(_n0124_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net53));
 sky130_fd_sc_hd__buf_1 max_cap55 (.A(_n0120_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net55));
 sky130_fd_sc_hd__buf_1 max_cap56 (.A(_n0120_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net56));
 sky130_fd_sc_hd__clkbuf_2 max_cap57 (.A(_n0118_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net57));
 sky130_fd_sc_hd__clkbuf_2 max_cap64 (.A(_n0225_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net64));
 sky130_fd_sc_hd__buf_1 max_cap65 (.A(_n0163_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net65));
 sky130_fd_sc_hd__buf_1 max_cap66 (.A(_n0136_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net66));
 sky130_fd_sc_hd__buf_1 max_cap67 (.A(net68),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net67));
 sky130_fd_sc_hd__buf_1 max_cap68 (.A(_n0114_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net68));
 sky130_fd_sc_hd__buf_1 max_cap69 (.A(net70),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net69));
 sky130_fd_sc_hd__buf_1 max_cap70 (.A(_n0105_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net70));
 sky130_fd_sc_hd__clkbuf_4 max_cap75 (.A(\u_baud_gen.tick ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net75));
 sky130_fd_sc_hd__buf_2 max_cap76 (.A(\u_sync_rx.sync_out ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net76));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_77 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net77));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_78 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net78));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_79 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net79));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_80 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net80));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_81 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net81));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_82 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net82));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_83 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net83));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_84 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net84));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_85 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net85));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_86 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net86));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_87 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net87));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_88 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net88));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_89 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net89));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_90 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net90));
 sky130_fd_sc_hd__conb_1 tt_um_hust_apb_uart_91 (.VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .LO(net91));
 sky130_fd_sc_hd__dfstp_1 u_cdc_sync_cs_meta_q (.CLK(clknet_1_1__leaf_clk_regs),
    .D(net3),
    .SET_B(dft_rst_n_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.u_sync_cs.meta_q ));
 sky130_fd_sc_hd__dfstp_1 u_cdc_sync_cs_sync_out (.CLK(clknet_1_1__leaf_clk_regs),
    .D(net100),
    .SET_B(dft_rst_n_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.u_sync_cs.sync_out ));
 sky130_fd_sc_hd__dfstp_1 u_cdc_sync_cts_meta_q (.CLK(clknet_1_0__leaf_clk_regs),
    .D(net2),
    .SET_B(dft_rst_n_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_sync_cts.meta_q ));
 sky130_fd_sc_hd__dfstp_1 u_cdc_sync_cts_sync_out (.CLK(clknet_1_0__leaf_clk_regs),
    .D(net101),
    .SET_B(dft_rst_n_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_sync_cts.sync_out ));
 sky130_fd_sc_hd__dfrtp_1 u_cdc_sync_mosi_meta_q (.CLK(clknet_1_0__leaf_clk_regs),
    .D(net5),
    .RESET_B(dft_rst_n_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.u_sync_mosi.meta_q ));
 sky130_fd_sc_hd__dfrtp_1 u_cdc_sync_mosi_sync_out (.CLK(clknet_1_1__leaf_clk_regs),
    .D(net99),
    .RESET_B(dft_rst_n_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.u_sync_mosi.sync_out ));
 sky130_fd_sc_hd__dfstp_1 u_cdc_sync_rx_meta_q (.CLK(clknet_1_0__leaf_clk_regs),
    .D(net1),
    .SET_B(dft_rst_n_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_sync_rx.meta_q ));
 sky130_fd_sc_hd__dfstp_1 u_cdc_sync_rx_sync_out (.CLK(clknet_1_0__leaf_clk_regs),
    .D(net104),
    .SET_B(dft_rst_n_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_sync_rx.sync_out ));
 sky130_fd_sc_hd__dfrtp_1 u_cdc_sync_sclk_meta_q (.CLK(clknet_1_1__leaf_clk_regs),
    .D(net4),
    .RESET_B(dft_rst_n_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.u_sync_sclk.meta_q ));
 sky130_fd_sc_hd__dfrtp_1 u_cdc_sync_sclk_sync_out (.CLK(clknet_1_1__leaf_clk_regs),
    .D(net96),
    .RESET_B(dft_rst_n_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.u_sync_sclk.sync_out ));
 sky130_fd_sc_hd__and2_1 u_dft_icg_loc_en (.A(net8),
    .B(net9),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_loc_icg_en));
 sky130_fd_sc_hd__or2_1 u_dft_icg_sce_c0 (.A(dft_sce_l1_0),
    .B(dft_loc_icg_en),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_icg_sce_c0));
 sky130_fd_sc_hd__or2_1 u_dft_icg_sce_c1 (.A(dft_sce_l1_1),
    .B(dft_loc_icg_en),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_icg_sce_c1));
 sky130_fd_sc_hd__or2_1 u_dft_iso_uo_0 (.A(\u_uart_tx.tx ),
    .B(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net62));
 sky130_fd_sc_hd__or2_1 u_dft_iso_uo_1 (.A(dft_uo_raw_1),
    .B(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net46));
 sky130_fd_sc_hd__and2b_1 u_dft_iso_uo_3 (.A_N(dft_sce_l1_1),
    .B(\u_uart_tx.tx_done ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net61));
 sky130_fd_sc_hd__and2b_1 u_dft_iso_uo_4 (.A_N(dft_sce_l1_1),
    .B(\u_apb_regs.rx_done_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net60));
 sky130_fd_sc_hd__and2b_1 u_dft_iso_uo_5 (.A_N(dft_sce_l1_2),
    .B(\u_apb_regs.parity_err_reg ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net59));
 sky130_fd_sc_hd__and2b_1 u_dft_iso_uo_6 (.A_N(dft_sce_l1_2),
    .B(\u_apb_regs.irq ),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net58));
 sky130_fd_sc_hd__dlxtn_1 u_dft_lockup_00 (.D(net156),
    .GATE_N(clknet_1_0__leaf_dft_icg_gclk_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(dft_lockup_q_00));
 sky130_fd_sc_hd__dlxtn_1 u_dft_lockup_01 (.D(\u_spi2apb.data_sr[7] ),
    .GATE_N(clknet_2_1__leaf_dft_icg_gclk_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(dft_lockup_q_01));
 sky130_fd_sc_hd__dlxtn_1 u_dft_lockup_02 (.D(\u_apb_regs.baud_reg[1] ),
    .GATE_N(clknet_1_0__leaf_dft_icg_gclk_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(dft_lockup_q_02));
 sky130_fd_sc_hd__dlxtn_1 u_dft_lockup_03 (.D(net157),
    .GATE_N(clknet_2_3__leaf_dft_icg_gclk_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(dft_lockup_q_03));
 sky130_fd_sc_hd__dlxtn_1 u_dft_lockup_04 (.D(net132),
    .GATE_N(clknet_2_0__leaf_dft_icg_gclk_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(dft_lockup_q_04));
 sky130_fd_sc_hd__dlxtn_1 u_dft_lockup_05 (.D(\u_uart_rx.state[2] ),
    .GATE_N(clknet_2_1__leaf_dft_icg_gclk_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(dft_lockup_q_05));
 sky130_fd_sc_hd__dlxtn_1 u_dft_lockup_06 (.D(net113),
    .GATE_N(clknet_1_1__leaf_dft_icg_gclk_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(dft_lockup_q_06));
 sky130_fd_sc_hd__dlxtn_1 u_dft_lockup_07 (.D(net126),
    .GATE_N(clknet_1_0__leaf_dft_icg_gclk_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(dft_lockup_q_07));
 sky130_fd_sc_hd__xor2_2 u_dft_obs_xor_00 (.A(net172),
    .B(_n0597_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_obs_x_00));
 sky130_fd_sc_hd__xor2_2 u_dft_obs_xor_01 (.A(net20),
    .B(_n0381_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_obs_x_01));
 sky130_fd_sc_hd__xor2_2 u_dft_obs_xor_02 (.A(_n0563_),
    .B(_n0308_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_obs_x_02));
 sky130_fd_sc_hd__xor2_2 u_dft_obs_xor_03 (.A(_n0168_),
    .B(_n0584_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_obs_x_03));
 sky130_fd_sc_hd__xor2_2 u_dft_obs_xor_04 (.A(dft_obs_x_00),
    .B(dft_obs_x_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_obs_x_04));
 sky130_fd_sc_hd__xor2_2 u_dft_obs_xor_05 (.A(dft_obs_x_02),
    .B(dft_obs_x_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_obs_x_05));
 sky130_fd_sc_hd__xor2_2 u_dft_obs_xor_06 (.A(dft_obs_x_04),
    .B(dft_obs_x_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_obs_x_06));
 sky130_fd_sc_hd__buf_2 u_dft_rst_l1_0 (.A(dft_rst_n_root),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_l1_0));
 sky130_fd_sc_hd__buf_2 u_dft_rst_l1_1 (.A(dft_rst_n_root),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_l1_1));
 sky130_fd_sc_hd__buf_2 u_dft_rst_l1_2 (.A(dft_rst_n_root),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_l1_2));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_00 (.A(dft_rst_n_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_00));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_01 (.A(dft_rst_n_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_01));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_02 (.A(dft_rst_n_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_02));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_03 (.A(dft_rst_n_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_03));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_04 (.A(dft_rst_n_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_04));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_05 (.A(dft_rst_n_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_05));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_06 (.A(dft_rst_n_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_06));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_07 (.A(dft_rst_n_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_07));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_08 (.A(dft_rst_n_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_08));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_09 (.A(dft_rst_n_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_09));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_10 (.A(dft_rst_n_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_10));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_11 (.A(dft_rst_n_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_11));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_12 (.A(dft_rst_n_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_12));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_13 (.A(dft_rst_n_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_13));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_14 (.A(dft_rst_n_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_14));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_15 (.A(dft_rst_n_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_15));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_16 (.A(dft_rst_n_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_16));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_17 (.A(dft_rst_n_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_17));
 sky130_fd_sc_hd__buf_4 u_dft_rst_leaf_18 (.A(dft_rst_n_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_18));
 sky130_fd_sc_hd__buf_2 u_dft_rst_leaf_19 (.A(dft_rst_n_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_leaf_19));
 sky130_fd_sc_hd__buf_4 u_dft_rst_root (.A(rst_n),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_rst_n_root));
 sky130_fd_sc_hd__and2_2 u_dft_sce_gate (.A(net8),
    .B(net6),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_scan_shift_en));
 sky130_fd_sc_hd__buf_2 u_dft_sce_l1_0 (.A(dft_scan_shift_en),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_l1_0));
 sky130_fd_sc_hd__buf_2 u_dft_sce_l1_1 (.A(dft_scan_shift_en),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_l1_1));
 sky130_fd_sc_hd__buf_2 u_dft_sce_l1_2 (.A(dft_scan_shift_en),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_l1_2));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_00 (.A(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_00));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_01 (.A(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_01));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_02 (.A(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_02));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_03 (.A(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_03));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_04 (.A(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_04));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_05 (.A(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_05));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_06 (.A(dft_sce_l1_0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_06));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_07 (.A(dft_sce_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_07));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_08 (.A(dft_sce_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_08));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_09 (.A(dft_sce_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_09));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_10 (.A(dft_sce_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_10));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_11 (.A(dft_sce_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_11));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_12 (.A(dft_sce_l1_1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_12));
 sky130_fd_sc_hd__clkbuf_2 u_dft_sce_leaf_13 (.A(dft_sce_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_13));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_14 (.A(dft_sce_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_14));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_15 (.A(dft_sce_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_15));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_16 (.A(dft_sce_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_16));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_17 (.A(dft_sce_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_17));
 sky130_fd_sc_hd__buf_2 u_dft_sce_leaf_18 (.A(dft_sce_l1_2),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_sce_leaf_18));
 sky130_fd_sc_hd__and2_4 u_dft_so_gate (.A(net8),
    .B(dft_so_mux_out),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(uo_out[7]));
 sky130_fd_sc_hd__mux2_1 u_dft_so_mux (.A0(dft_obs_x_06),
    .A1(\u_uart_rx.rts_n_rst ),
    .S(dft_scan_shift_en),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_so_mux_out));
 sky130_fd_sc_hd__buf_2 u_hf_buf_0_0 (.A(_n0056_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_0_b0));
 sky130_fd_sc_hd__buf_2 u_hf_buf_0_1 (.A(_n0056_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_0_b1));
 sky130_fd_sc_hd__buf_2 u_hf_buf_0_2 (.A(_n0056_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_0_b2));
 sky130_fd_sc_hd__buf_2 u_hf_buf_0_3 (.A(_n0056_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_0_b3));
 sky130_fd_sc_hd__buf_2 u_hf_buf_0_4 (.A(_n0056_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_0_b4));
 sky130_fd_sc_hd__buf_2 u_hf_buf_1_0 (.A(net43),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_1_b0));
 sky130_fd_sc_hd__buf_2 u_hf_buf_1_1 (.A(net43),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_1_b1));
 sky130_fd_sc_hd__buf_2 u_hf_buf_1_2 (.A(net42),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_1_b2));
 sky130_fd_sc_hd__buf_2 u_hf_buf_1_3 (.A(net42),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_1_b3));
 sky130_fd_sc_hd__buf_2 u_hf_buf_1_4 (.A(_n0061_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_1_b4));
 sky130_fd_sc_hd__buf_2 u_hf_buf_1_5 (.A(net42),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_1_b5));
 sky130_fd_sc_hd__buf_2 u_hf_buf_2_0 (.A(_n0088_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_2_b0));
 sky130_fd_sc_hd__buf_2 u_hf_buf_2_1 (.A(_n0088_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_2_b1));
 sky130_fd_sc_hd__buf_2 u_hf_buf_2_2 (.A(_n0088_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_2_b2));
 sky130_fd_sc_hd__buf_2 u_hf_buf_2_3 (.A(_n0088_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_2_b3));
 sky130_fd_sc_hd__buf_2 u_hf_buf_2_4 (.A(_n0088_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(dft_hf_2_b4));
 sky130_fd_sc_hd__sdlclkp_2 u_icg_00 (.CLK(clknet_1_1__leaf_clk),
    .GATE(_n0597_),
    .SCE(dft_icg_sce_c1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .GCLK(dft_icg_gclk_00));
 sky130_fd_sc_hd__sdlclkp_2 u_icg_01 (.CLK(clknet_1_1__leaf_clk),
    .GATE(_n0575_),
    .SCE(dft_icg_sce_c1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .GCLK(dft_icg_gclk_01));
 sky130_fd_sc_hd__sdlclkp_2 u_icg_02 (.CLK(clknet_1_0__leaf_clk),
    .GATE(_n0563_),
    .SCE(dft_icg_sce_c0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .GCLK(dft_icg_gclk_02));
 sky130_fd_sc_hd__sdlclkp_2 u_icg_03 (.CLK(clknet_1_0__leaf_clk),
    .GATE(_n0584_),
    .SCE(dft_icg_sce_c0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .GCLK(dft_icg_gclk_03));
 sky130_fd_sc_hd__sdlclkp_2 u_icg_04 (.CLK(clknet_1_0__leaf_clk),
    .GATE(_n0308_),
    .SCE(dft_icg_sce_c0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .GCLK(dft_icg_gclk_04));
 sky130_fd_sc_hd__sdlclkp_2 u_icg_05 (.CLK(clknet_1_0__leaf_clk),
    .GATE(_n0168_),
    .SCE(dft_icg_sce_c0),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .GCLK(dft_icg_gclk_05));
 sky130_fd_sc_hd__sdlclkp_2 u_icg_06 (.CLK(clknet_1_1__leaf_clk),
    .GATE(_n0548_),
    .SCE(dft_icg_sce_c1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .GCLK(dft_icg_gclk_06));
 sky130_fd_sc_hd__sdlclkp_2 u_icg_07 (.CLK(clknet_1_1__leaf_clk),
    .GATE(_n0381_),
    .SCE(dft_icg_sce_c1),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .GCLK(dft_icg_gclk_07));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_000_u_spi2apb_sclk_prev (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(net95),
    .RESET_B(dft_rst_n_leaf_16),
    .SCD(net7),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.sclk_prev ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_001_u_spi2apb_psel (.CLK(clknet_1_0__leaf_dft_icg_gclk_06),
    .D(_n0339_),
    .RESET_B(dft_rst_n_leaf_16),
    .SCD(\u_spi2apb.addr_idx_reg[0] ),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.psel ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_002_u_spi2apb_penable (.CLK(clknet_1_0__leaf_dft_icg_gclk_06),
    .D(_n0335_),
    .RESET_B(dft_rst_n_leaf_16),
    .SCD(\u_spi2apb.psel ),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.penable ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_003_u_spi2apb_pwrite (.CLK(clknet_1_0__leaf_dft_icg_gclk_06),
    .D(_n0333_),
    .RESET_B(dft_rst_n_leaf_16),
    .SCD(\u_spi2apb.addr_idx_reg[2] ),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.pwrite ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_004_u_spi2apb_bit_cnt_0 (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(_n0589_),
    .RESET_B(dft_rst_n_leaf_16),
    .SCD(\u_spi2apb.miso_q ),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.bit_cnt[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_005_u_spi2apb_bit_cnt_1 (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(_n0591_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(\u_spi2apb.bit_cnt[2] ),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.bit_cnt[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_006_u_spi2apb_bit_cnt_2 (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(_n0179_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(\u_spi2apb.bit_cnt[0] ),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.bit_cnt[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_007_u_spi2apb_bit_cnt_3 (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(_n0309_),
    .RESET_B(dft_rst_n_leaf_16),
    .SCD(\u_spi2apb.bit_cnt[1] ),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.bit_cnt[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_008_u_spi2apb_bit_cnt_4 (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(_n0081_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(\u_spi2apb.bit_cnt[5] ),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.bit_cnt[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_009_u_spi2apb_bit_cnt_5 (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(_n0327_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(\u_spi2apb.bit_cnt[3] ),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.bit_cnt[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_010_u_spi2apb_rw_reg (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(_n0324_),
    .RESET_B(dft_rst_n_leaf_14),
    .SCD(\u_spi2apb.bit_cnt[4] ),
    .SCE(dft_sce_leaf_14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.rw_reg ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_011_u_spi2apb_addr_idx_reg_0 (.CLK(clknet_1_0__leaf_dft_icg_gclk_06),
    .D(_n0180_),
    .RESET_B(dft_rst_n_leaf_17),
    .SCD(\u_spi2apb.addr_idx_reg[1] ),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.addr_idx_reg[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_012_u_spi2apb_addr_idx_reg_1 (.CLK(clknet_1_0__leaf_dft_icg_gclk_06),
    .D(_n0543_),
    .RESET_B(dft_rst_n_leaf_17),
    .SCD(\u_spi2apb.addr_idx_reg[3] ),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.addr_idx_reg[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_013_u_spi2apb_addr_idx_reg_2 (.CLK(clknet_1_0__leaf_dft_icg_gclk_06),
    .D(_n0104_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(\u_spi2apb.cmd_err_reg ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.addr_idx_reg[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_014_u_spi2apb_addr_idx_reg_3 (.CLK(clknet_1_0__leaf_dft_icg_gclk_06),
    .D(_n0311_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(\u_spi2apb.pwrite ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.addr_idx_reg[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_015_u_spi2apb_cmd_err_reg (.CLK(clknet_1_0__leaf_dft_icg_gclk_06),
    .D(_n0337_),
    .RESET_B(dft_rst_n_leaf_14),
    .SCD(\u_spi2apb.rw_reg ),
    .SCE(dft_sce_leaf_14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.cmd_err_reg ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_016_u_spi2apb_data_sr_0 (.CLK(clknet_2_1__leaf_dft_icg_gclk_00),
    .D(net93),
    .RESET_B(dft_rst_n_leaf_17),
    .SCD(dft_lockup_q_00),
    .SCE(dft_sce_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_017_u_spi2apb_data_sr_1 (.CLK(clknet_2_1__leaf_dft_icg_gclk_00),
    .D(_n0633_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(\u_spi2apb.data_sr[0] ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_018_u_spi2apb_data_sr_2 (.CLK(clknet_2_1__leaf_dft_icg_gclk_00),
    .D(_n0644_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(\u_spi2apb.data_sr[1] ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_019_u_spi2apb_data_sr_3 (.CLK(clknet_2_1__leaf_dft_icg_gclk_00),
    .D(_n0628_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(\u_spi2apb.data_sr[2] ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_020_u_spi2apb_data_sr_4 (.CLK(clknet_2_1__leaf_dft_icg_gclk_00),
    .D(_n0623_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(\u_spi2apb.data_sr[3] ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_021_u_spi2apb_data_sr_5 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0618_),
    .RESET_B(dft_rst_n_leaf_06),
    .SCD(\u_spi2apb.data_sr[6] ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_022_u_spi2apb_data_sr_6 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0613_),
    .RESET_B(dft_rst_n_leaf_06),
    .SCD(\u_spi2apb.data_sr[4] ),
    .SCE(dft_sce_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[6] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_023_u_spi2apb_data_sr_7 (.CLK(clknet_2_1__leaf_dft_icg_gclk_00),
    .D(_n0607_),
    .RESET_B(dft_rst_n_leaf_14),
    .SCD(\u_spi2apb.data_sr[8] ),
    .SCE(dft_sce_leaf_14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[7] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_024_u_spi2apb_data_sr_8 (.CLK(clknet_2_3__leaf_dft_icg_gclk_00),
    .D(_n0603_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(\u_spi2apb.data_sr[25] ),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[8] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_025_u_spi2apb_data_sr_9 (.CLK(clknet_2_2__leaf_dft_icg_gclk_00),
    .D(_n0602_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(net129),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[9] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_026_u_spi2apb_data_sr_10 (.CLK(clknet_2_3__leaf_dft_icg_gclk_00),
    .D(_n0601_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(net141),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[10] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_027_u_spi2apb_data_sr_11 (.CLK(clknet_2_2__leaf_dft_icg_gclk_00),
    .D(_n0600_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(net140),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[11] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_028_u_spi2apb_data_sr_12 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0650_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(\u_spi2apb.data_sr[11] ),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[12] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_029_u_spi2apb_data_sr_13 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0649_),
    .RESET_B(dft_rst_n_leaf_06),
    .SCD(\u_spi2apb.data_sr[5] ),
    .SCE(dft_sce_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[13] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_030_u_spi2apb_data_sr_14 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0648_),
    .RESET_B(dft_rst_n_leaf_07),
    .SCD(\u_spi2apb.data_sr[13] ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[14] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_031_u_spi2apb_data_sr_15 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0565_),
    .RESET_B(dft_rst_n_leaf_06),
    .SCD(\u_spi2apb.data_sr[14] ),
    .SCE(dft_sce_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[15] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_032_u_spi2apb_data_sr_16 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0651_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(\u_spi2apb.data_sr[15] ),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[16] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_033_u_spi2apb_data_sr_17 (.CLK(clknet_2_2__leaf_dft_icg_gclk_00),
    .D(_n0594_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(net143),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[17] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_034_u_spi2apb_data_sr_18 (.CLK(clknet_2_2__leaf_dft_icg_gclk_00),
    .D(_n0176_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(\u_spi2apb.data_sr[12] ),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[18] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_035_u_spi2apb_data_sr_19 (.CLK(clknet_2_2__leaf_dft_icg_gclk_00),
    .D(_n0566_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(net166),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[19] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_036_u_spi2apb_data_sr_20 (.CLK(clknet_2_2__leaf_dft_icg_gclk_00),
    .D(_n0588_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(net146),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[20] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_037_u_spi2apb_data_sr_21 (.CLK(clknet_2_2__leaf_dft_icg_gclk_00),
    .D(_n0559_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(net145),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[21] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_038_u_spi2apb_data_sr_22 (.CLK(clknet_2_2__leaf_dft_icg_gclk_00),
    .D(_n0645_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(net150),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[22] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_039_u_spi2apb_data_sr_23 (.CLK(clknet_2_3__leaf_dft_icg_gclk_00),
    .D(_n0646_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(net151),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[23] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_040_u_spi2apb_data_sr_24 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0089_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(net134),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[24] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_041_u_spi2apb_data_sr_25 (.CLK(clknet_2_0__leaf_dft_icg_gclk_00),
    .D(_n0561_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(\u_spi2apb.data_sr[10] ),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[25] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_042_u_spi2apb_data_sr_26 (.CLK(clknet_2_3__leaf_dft_icg_gclk_00),
    .D(_n0579_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(net168),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[26] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_043_u_spi2apb_data_sr_27 (.CLK(clknet_2_3__leaf_dft_icg_gclk_00),
    .D(_n0593_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(net142),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[27] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_044_u_spi2apb_data_sr_28 (.CLK(clknet_2_1__leaf_dft_icg_gclk_00),
    .D(_n0598_),
    .RESET_B(dft_rst_n_leaf_14),
    .SCD(\u_spi2apb.data_sr[9] ),
    .SCE(dft_sce_leaf_14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[28] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_045_u_spi2apb_data_sr_29 (.CLK(clknet_2_3__leaf_dft_icg_gclk_00),
    .D(_n0599_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(net159),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[29] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_046_u_spi2apb_data_sr_30 (.CLK(clknet_2_3__leaf_dft_icg_gclk_00),
    .D(_n0592_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(\u_spi2apb.data_sr[31] ),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[30] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_047_u_spi2apb_data_sr_31 (.CLK(clknet_2_3__leaf_dft_icg_gclk_00),
    .D(_n0587_),
    .RESET_B(dft_rst_n_leaf_15),
    .SCD(net152),
    .SCE(dft_sce_leaf_15),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.data_sr[31] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_048_u_spi2apb_pslverr_lat (.CLK(clknet_1_1__leaf_clk_regs),
    .D(_n0343_),
    .RESET_B(dft_rst_n_leaf_14),
    .SCD(net75),
    .SCE(dft_sce_leaf_14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.pslverr_lat ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_049_u_spi2apb_miso_q (.CLK(clknet_1_1__leaf_dft_icg_gclk_06),
    .D(_n0321_),
    .RESET_B(dft_rst_n_leaf_16),
    .SCD(\u_spi2apb.sclk_prev ),
    .SCE(dft_sce_leaf_16),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_spi2apb.miso_q ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_050_u_apb_regs_txdata_reg_0 (.CLK(clknet_2_3__leaf_dft_icg_gclk_03),
    .D(_n0528_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.cfg_reg[2] ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.txdata_reg[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_051_u_apb_regs_txdata_reg_1 (.CLK(clknet_2_2__leaf_dft_icg_gclk_03),
    .D(_n0530_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.ier_reg[2] ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.txdata_reg[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_052_u_apb_regs_txdata_reg_2 (.CLK(clknet_2_2__leaf_dft_icg_gclk_03),
    .D(_n0278_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.txdata_reg[6] ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.txdata_reg[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_053_u_apb_regs_txdata_reg_3 (.CLK(clknet_2_3__leaf_dft_icg_gclk_03),
    .D(_n0279_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(dft_lockup_q_02),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.txdata_reg[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_054_u_apb_regs_txdata_reg_4 (.CLK(clknet_2_2__leaf_dft_icg_gclk_03),
    .D(_n0532_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(\u_apb_regs.txdata_reg[7] ),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.txdata_reg[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_055_u_apb_regs_txdata_reg_5 (.CLK(clknet_2_0__leaf_dft_icg_gclk_03),
    .D(_n0535_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(\u_apb_regs.parity_err_reg ),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.txdata_reg[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_056_u_apb_regs_txdata_reg_6 (.CLK(clknet_2_2__leaf_dft_icg_gclk_03),
    .D(_n0537_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.cfg_reg[4] ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.txdata_reg[6] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_057_u_apb_regs_txdata_reg_7 (.CLK(clknet_2_0__leaf_dft_icg_gclk_03),
    .D(_n0359_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.overrun_reg ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.txdata_reg[7] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_058_u_apb_regs_rxdata_reg_0 (.CLK(clknet_2_1__leaf_dft_icg_gclk_03),
    .D(net112),
    .RESET_B(dft_rst_n_leaf_07),
    .SCD(\u_apb_regs.rxdata_reg[3] ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rxdata_reg[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_059_u_apb_regs_rxdata_reg_1 (.CLK(clknet_2_1__leaf_dft_icg_gclk_03),
    .D(net116),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(\u_apb_regs.rxdata_reg[0] ),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rxdata_reg[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_060_u_apb_regs_rxdata_reg_2 (.CLK(clknet_2_1__leaf_dft_icg_gclk_03),
    .D(net103),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(\u_apb_regs.rxdata_reg[1] ),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rxdata_reg[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_061_u_apb_regs_rxdata_reg_3 (.CLK(clknet_2_1__leaf_dft_icg_gclk_03),
    .D(net118),
    .RESET_B(dft_rst_n_leaf_07),
    .SCD(\u_apb_regs.frame_err_reg ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rxdata_reg[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_062_u_apb_regs_rxdata_reg_4 (.CLK(clknet_2_0__leaf_dft_icg_gclk_03),
    .D(net106),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(\u_apb_regs.rxdata_reg[7] ),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rxdata_reg[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_063_u_apb_regs_rxdata_reg_5 (.CLK(clknet_2_1__leaf_dft_icg_gclk_03),
    .D(net114),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(\u_apb_regs.rxdata_reg[6] ),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rxdata_reg[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_064_u_apb_regs_rxdata_reg_6 (.CLK(clknet_2_1__leaf_dft_icg_gclk_03),
    .D(net108),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(\u_apb_regs.rxdata_reg[2] ),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rxdata_reg[6] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_065_u_apb_regs_rxdata_reg_7 (.CLK(clknet_2_1__leaf_dft_icg_gclk_03),
    .D(net110),
    .RESET_B(dft_rst_n_leaf_07),
    .SCD(\u_apb_regs.rxdata_reg[5] ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rxdata_reg[7] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_066_u_apb_regs_cfg_reg_0 (.CLK(clknet_2_2__leaf_dft_icg_gclk_03),
    .D(_n0290_),
    .RESET_B(dft_rst_n_leaf_18),
    .SCD(\u_apb_regs.txdata_reg[1] ),
    .SCE(dft_sce_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.cfg_reg[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_067_u_apb_regs_cfg_reg_1 (.CLK(clknet_2_2__leaf_dft_icg_gclk_03),
    .D(_n0294_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.txdata_reg[2] ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.cfg_reg[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_068_u_apb_regs_cfg_reg_2 (.CLK(clknet_2_2__leaf_dft_icg_gclk_03),
    .D(_n0296_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.cfg_reg[0] ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.cfg_reg[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_069_u_apb_regs_cfg_reg_3 (.CLK(clknet_2_1__leaf_dft_icg_gclk_03),
    .D(_n0299_),
    .RESET_B(dft_rst_n_leaf_07),
    .SCD(\u_apb_regs.rxdata_reg[4] ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.cfg_reg[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_070_u_apb_regs_cfg_reg_4 (.CLK(clknet_2_0__leaf_dft_icg_gclk_03),
    .D(_n0301_),
    .RESET_B(dft_rst_n_leaf_09),
    .SCD(net74),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.cfg_reg[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_071_u_apb_regs_cfg_reg_5 (.CLK(clknet_2_0__leaf_dft_icg_gclk_03),
    .D(_n0305_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(\u_apb_regs.txdata_reg[4] ),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.cfg_reg[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_072_u_apb_regs_cfg_reg_6 (.CLK(clknet_2_0__leaf_dft_icg_gclk_03),
    .D(_n0353_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(\u_apb_regs.txdata_reg[5] ),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.cfg_reg[6] ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_073_u_apb_regs_baud_reg_0 (.CLK(clknet_1_1__leaf_dft_icg_gclk_01),
    .D(_n0570_),
    .SCD(\u_apb_regs.baud_reg[2] ),
    .SCE(dft_sce_leaf_14),
    .SET_B(dft_rst_n_leaf_14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_074_u_apb_regs_baud_reg_1 (.CLK(clknet_1_0__leaf_dft_icg_gclk_01),
    .D(_n0292_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(\u_apb_regs.baud_reg[5] ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[1] ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_075_u_apb_regs_baud_reg_2 (.CLK(clknet_1_0__leaf_dft_icg_gclk_01),
    .D(_n0572_),
    .SCD(dft_lockup_q_01),
    .SCE(dft_sce_leaf_14),
    .SET_B(dft_rst_n_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[2] ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_076_u_apb_regs_baud_reg_3 (.CLK(clknet_1_0__leaf_dft_icg_gclk_01),
    .D(_n0568_),
    .SCD(\u_apb_regs.baud_reg[7] ),
    .SCE(dft_sce_leaf_07),
    .SET_B(dft_rst_n_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_077_u_apb_regs_baud_reg_4 (.CLK(clknet_1_0__leaf_dft_icg_gclk_01),
    .D(_n0063_),
    .RESET_B(dft_rst_n_leaf_07),
    .SCD(\u_apb_regs.baud_reg[3] ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_078_u_apb_regs_baud_reg_5 (.CLK(clknet_1_0__leaf_dft_icg_gclk_01),
    .D(_n0303_),
    .RESET_B(dft_rst_n_leaf_06),
    .SCD(\u_apb_regs.baud_reg[6] ),
    .SCE(dft_sce_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_079_u_apb_regs_baud_reg_6 (.CLK(clknet_1_1__leaf_dft_icg_gclk_01),
    .D(_n0350_),
    .RESET_B(dft_rst_n_leaf_06),
    .SCD(\u_apb_regs.baud_reg[10] ),
    .SCE(dft_sce_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[6] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_080_u_apb_regs_baud_reg_7 (.CLK(clknet_1_1__leaf_dft_icg_gclk_01),
    .D(_n0358_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(\u_apb_regs.baud_reg[9] ),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[7] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_081_u_apb_regs_baud_reg_8 (.CLK(clknet_1_1__leaf_dft_icg_gclk_01),
    .D(_n0569_),
    .RESET_B(dft_rst_n_leaf_14),
    .SCD(\u_apb_regs.baud_reg[0] ),
    .SCE(dft_sce_leaf_14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[8] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_082_u_apb_regs_baud_reg_9 (.CLK(clknet_1_1__leaf_dft_icg_gclk_01),
    .D(_n0573_),
    .RESET_B(dft_rst_n_leaf_05),
    .SCD(\u_apb_regs.baud_reg[8] ),
    .SCE(dft_sce_leaf_05),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[9] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_083_u_apb_regs_baud_reg_10 (.CLK(clknet_1_0__leaf_dft_icg_gclk_01),
    .D(_n0103_),
    .RESET_B(dft_rst_n_leaf_06),
    .SCD(\u_apb_regs.baud_reg[11] ),
    .SCE(dft_sce_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[10] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_084_u_apb_regs_baud_reg_11 (.CLK(clknet_1_1__leaf_dft_icg_gclk_01),
    .D(_n0574_),
    .RESET_B(dft_rst_n_leaf_06),
    .SCD(\u_apb_regs.baud_reg[12] ),
    .SCE(dft_sce_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[11] ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_085_u_apb_regs_baud_reg_12 (.CLK(clknet_1_1__leaf_dft_icg_gclk_01),
    .D(_n0102_),
    .SCD(\u_apb_regs.baud_reg[15] ),
    .SCE(dft_sce_leaf_06),
    .SET_B(dft_rst_n_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[12] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_086_u_apb_regs_baud_reg_13 (.CLK(clknet_1_0__leaf_dft_icg_gclk_01),
    .D(_n0571_),
    .RESET_B(dft_rst_n_leaf_07),
    .SCD(\u_apb_regs.baud_reg[4] ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[13] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_087_u_apb_regs_baud_reg_14 (.CLK(clknet_1_0__leaf_dft_icg_gclk_01),
    .D(_n0647_),
    .RESET_B(dft_rst_n_leaf_07),
    .SCD(\u_apb_regs.baud_reg[13] ),
    .SCE(dft_sce_leaf_07),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[14] ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_088_u_apb_regs_baud_reg_15 (.CLK(clknet_1_1__leaf_dft_icg_gclk_01),
    .D(_n0064_),
    .SCD(\u_apb_regs.baud_reg[14] ),
    .SCE(dft_sce_leaf_06),
    .SET_B(dft_rst_n_leaf_06),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.baud_reg[15] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_089_u_apb_regs_ier_reg_0 (.CLK(clknet_2_3__leaf_dft_icg_gclk_03),
    .D(_n0175_),
    .RESET_B(dft_rst_n_leaf_17),
    .SCD(\u_apb_regs.ier_reg[1] ),
    .SCE(dft_sce_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.ier_reg[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_090_u_apb_regs_ier_reg_1 (.CLK(clknet_2_3__leaf_dft_icg_gclk_03),
    .D(_n0576_),
    .RESET_B(dft_rst_n_leaf_13),
    .SCD(\u_apb_regs.txdata_reg[0] ),
    .SCE(dft_sce_leaf_13),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.ier_reg[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_091_u_apb_regs_ier_reg_2 (.CLK(clknet_2_3__leaf_dft_icg_gclk_03),
    .D(_n0345_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.cfg_reg[1] ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.ier_reg[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_092_u_apb_regs_rx_done_reg (.CLK(clknet_2_3__leaf_dft_icg_gclk_03),
    .D(_n0369_),
    .RESET_B(dft_rst_n_leaf_18),
    .SCD(\u_apb_regs.ier_reg[0] ),
    .SCE(dft_sce_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.rx_done_reg ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_093_u_apb_regs_parity_err_reg (.CLK(clknet_2_0__leaf_dft_icg_gclk_03),
    .D(_n0356_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(\u_apb_regs.cfg_reg[3] ),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.parity_err_reg ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_094_u_apb_regs_frame_err_reg (.CLK(clknet_2_0__leaf_dft_icg_gclk_03),
    .D(_n0370_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(\u_apb_regs.cfg_reg[5] ),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.frame_err_reg ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_095_u_apb_regs_overrun_reg (.CLK(clknet_2_2__leaf_dft_icg_gclk_03),
    .D(_n0348_),
    .RESET_B(dft_rst_n_leaf_12),
    .SCD(\u_apb_regs.txdata_reg[3] ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.overrun_reg ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_096_u_apb_regs_irq (.CLK(clknet_2_3__leaf_dft_icg_gclk_03),
    .D(_n0368_),
    .RESET_B(dft_rst_n_leaf_18),
    .SCD(\u_apb_regs.rx_done_reg ),
    .SCE(dft_sce_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_apb_regs.irq ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_097_u_baud_gen_cnt_0 (.CLK(clknet_1_0__leaf_dft_icg_gclk_07),
    .D(_n0181_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.acc[3] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_098_u_baud_gen_cnt_1 (.CLK(clknet_1_0__leaf_dft_icg_gclk_07),
    .D(_n0555_),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(\u_baud_gen.acc[1] ),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_099_u_baud_gen_cnt_2 (.CLK(clknet_1_0__leaf_dft_icg_gclk_07),
    .D(_n0191_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.cnt[0] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_100_u_baud_gen_cnt_3 (.CLK(clknet_1_0__leaf_dft_icg_gclk_07),
    .D(_n0586_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.cnt[2] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_101_u_baud_gen_cnt_4 (.CLK(clknet_1_1__leaf_dft_icg_gclk_07),
    .D(_n0060_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.cnt[5] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_102_u_baud_gen_cnt_5 (.CLK(clknet_1_1__leaf_dft_icg_gclk_07),
    .D(_n0068_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.cnt[11] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_103_u_baud_gen_cnt_6 (.CLK(clknet_1_1__leaf_dft_icg_gclk_07),
    .D(_n0558_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.cnt[3] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[6] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_104_u_baud_gen_cnt_7 (.CLK(clknet_1_1__leaf_dft_icg_gclk_07),
    .D(_n0581_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.cnt[6] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[7] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_105_u_baud_gen_cnt_8 (.CLK(clknet_1_1__leaf_dft_icg_gclk_07),
    .D(_n0188_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(\u_baud_gen.cnt[9] ),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[8] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_106_u_baud_gen_cnt_9 (.CLK(clknet_1_1__leaf_dft_icg_gclk_07),
    .D(_n0567_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.cnt[7] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[9] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_107_u_baud_gen_cnt_10 (.CLK(clknet_1_1__leaf_dft_icg_gclk_07),
    .D(_n0186_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(\u_baud_gen.cnt[8] ),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[10] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_108_u_baud_gen_cnt_11 (.CLK(clknet_1_1__leaf_dft_icg_gclk_07),
    .D(_n0066_),
    .RESET_B(dft_rst_n_leaf_04),
    .SCD(\u_baud_gen.cnt[10] ),
    .SCE(dft_sce_leaf_04),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.cnt[11] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_109_u_baud_gen_acc_0 (.CLK(clknet_1_0__leaf_dft_icg_gclk_07),
    .D(_n0273_),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(dft_lockup_q_06),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.acc[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_110_u_baud_gen_acc_1 (.CLK(clknet_1_0__leaf_dft_icg_gclk_07),
    .D(_n0523_),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(\u_baud_gen.acc[0] ),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.acc[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_111_u_baud_gen_acc_2 (.CLK(clknet_1_0__leaf_dft_icg_gclk_07),
    .D(_n0526_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.cnt[1] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.acc[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_112_u_baud_gen_acc_3 (.CLK(clknet_1_0__leaf_dft_icg_gclk_07),
    .D(_n0376_),
    .RESET_B(dft_rst_n_leaf_03),
    .SCD(\u_baud_gen.acc[2] ),
    .SCE(dft_sce_leaf_03),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.acc[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_113_u_baud_gen_tick (.CLK(clknet_1_1__leaf_clk_regs),
    .D(_n0382_),
    .RESET_B(dft_rst_n_leaf_14),
    .SCD(dft_lockup_q_07),
    .SCE(dft_sce_leaf_14),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_baud_gen.tick ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_114_u_uart_tx_state_0 (.CLK(clknet_2_2__leaf_dft_icg_gclk_05),
    .D(_n0509_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(\u_uart_tx.bit_idx[0] ),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.state[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_115_u_uart_tx_state_1 (.CLK(clknet_2_3__leaf_dft_icg_gclk_05),
    .D(_n0511_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(\u_uart_tx.tx_done ),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.state[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_116_u_uart_tx_state_2 (.CLK(clknet_2_3__leaf_dft_icg_gclk_05),
    .D(_n0407_),
    .RESET_B(dft_rst_n_leaf_18),
    .SCD(\u_uart_tx.state[1] ),
    .SCE(dft_sce_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.state[2] ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_117_u_uart_tx_tx (.CLK(clknet_2_3__leaf_dft_icg_gclk_05),
    .D(_n0415_),
    .SCD(net130),
    .SCE(dft_sce_leaf_17),
    .SET_B(dft_rst_n_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.tx ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_118_u_uart_tx_tx_done (.CLK(clknet_2_3__leaf_dft_icg_gclk_05),
    .D(_n0408_),
    .SCD(\u_uart_tx.tx ),
    .SCE(dft_sce_leaf_17),
    .SET_B(dft_rst_n_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.tx_done ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_119_u_uart_tx_tick_cnt_0 (.CLK(clknet_2_1__leaf_dft_icg_gclk_05),
    .D(_n0466_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(\u_uart_tx.tick_cnt[2] ),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.tick_cnt[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_120_u_uart_tx_tick_cnt_1 (.CLK(clknet_2_1__leaf_dft_icg_gclk_05),
    .D(_n0469_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(\u_uart_tx.tick_cnt[3] ),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.tick_cnt[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_121_u_uart_tx_tick_cnt_2 (.CLK(clknet_2_1__leaf_dft_icg_gclk_05),
    .D(_n0471_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(\u_uart_tx.tick_cnt[1] ),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.tick_cnt[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_122_u_uart_tx_tick_cnt_3 (.CLK(clknet_2_3__leaf_dft_icg_gclk_05),
    .D(_n0463_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(\u_uart_tx.state[2] ),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.tick_cnt[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_123_u_uart_tx_bit_idx_0 (.CLK(clknet_2_1__leaf_dft_icg_gclk_05),
    .D(_n0250_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(\u_uart_tx.tick_cnt[0] ),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.bit_idx[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_124_u_uart_tx_bit_idx_1 (.CLK(clknet_2_2__leaf_dft_icg_gclk_05),
    .D(_n0254_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(net176),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.bit_idx[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_125_u_uart_tx_bit_idx_2 (.CLK(clknet_2_1__leaf_dft_icg_gclk_05),
    .D(_n0394_),
    .RESET_B(dft_rst_n_leaf_19),
    .SCD(\u_uart_tx.bit_idx[1] ),
    .SCE(dft_sce_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.bit_idx[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_126_u_uart_tx_shreg_0 (.CLK(clknet_2_2__leaf_dft_icg_gclk_05),
    .D(_n0257_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(net154),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.shreg[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_127_u_uart_tx_shreg_1 (.CLK(clknet_2_2__leaf_dft_icg_gclk_05),
    .D(_n0514_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(\u_uart_tx.shreg[0] ),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.shreg[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_128_u_uart_tx_shreg_2 (.CLK(clknet_2_2__leaf_dft_icg_gclk_05),
    .D(_n0516_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(\u_uart_tx.shreg[1] ),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.shreg[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_129_u_uart_tx_shreg_3 (.CLK(clknet_2_2__leaf_dft_icg_gclk_05),
    .D(_n0519_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(\u_uart_tx.shreg[2] ),
    .SCE(dft_sce_leaf_12),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.shreg[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_130_u_uart_tx_shreg_4 (.CLK(clknet_2_0__leaf_dft_icg_gclk_05),
    .D(_n0260_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(\u_uart_tx.shreg[3] ),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.shreg[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_131_u_uart_tx_shreg_5 (.CLK(clknet_2_0__leaf_dft_icg_gclk_05),
    .D(_n0264_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_tx.shreg[7] ),
    .SCE(dft_sce_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.shreg[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_132_u_uart_tx_shreg_6 (.CLK(clknet_2_0__leaf_dft_icg_gclk_05),
    .D(_n0268_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_tx.last_idx[1] ),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.shreg[6] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_133_u_uart_tx_shreg_7 (.CLK(clknet_2_2__leaf_dft_icg_gclk_05),
    .D(_n0392_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(net149),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.shreg[7] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_134_u_uart_tx_par_en_r (.CLK(clknet_2_0__leaf_dft_icg_gclk_05),
    .D(_n0417_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(\u_uart_tx.last_idx[0] ),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.par_en_r ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_135_u_uart_tx_parity_bit (.CLK(clknet_2_0__leaf_dft_icg_gclk_05),
    .D(_n0404_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(\u_uart_tx.shreg[4] ),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.parity_bit ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_136_u_uart_tx_stop2_r (.CLK(clknet_2_3__leaf_dft_icg_gclk_05),
    .D(_n0388_),
    .RESET_B(dft_rst_n_leaf_18),
    .SCD(dft_lockup_q_03),
    .SCE(dft_sce_leaf_17),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.stop2_r ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_137_u_uart_tx_last_idx_0 (.CLK(clknet_2_1__leaf_dft_icg_gclk_05),
    .D(_n0203_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(net148),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.last_idx[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_138_u_uart_tx_last_idx_1 (.CLK(clknet_2_0__leaf_dft_icg_gclk_05),
    .D(_n0464_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_tx.parity_bit ),
    .SCE(dft_sce_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_tx.last_idx[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_139_u_uart_rx_state_0 (.CLK(clknet_2_3__leaf_dft_icg_gclk_04),
    .D(_n0473_),
    .RESET_B(dft_rst_n_leaf_09),
    .SCD(\u_uart_rx.state[1] ),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.state[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_140_u_uart_rx_state_1 (.CLK(clknet_2_1__leaf_dft_icg_gclk_04),
    .D(_n0475_),
    .RESET_B(dft_rst_n_leaf_09),
    .SCD(net147),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.state[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_141_u_uart_rx_state_2 (.CLK(clknet_2_3__leaf_dft_icg_gclk_04),
    .D(_n0454_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(\u_uart_rx.state[0] ),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.state[2] ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_142_u_uart_rx_rx_prev (.CLK(clknet_2_3__leaf_dft_icg_gclk_04),
    .D(_n0654_),
    .SCD(net137),
    .SCE(dft_sce_leaf_09),
    .SET_B(dft_rst_n_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_prev ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_143_u_uart_rx_rts_n_rst (.CLK(clknet_1_0__leaf_clk_regs),
    .D(dft_hf_0_b4),
    .SCD(\u_uart_rx.rx_valid ),
    .SCE(dft_sce_leaf_17),
    .SET_B(dft_rst_n_leaf_18),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rts_n_rst ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_144_u_uart_rx_tick_count_0 (.CLK(clknet_2_2__leaf_dft_icg_gclk_04),
    .D(_n0477_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_rx.last_bit[1] ),
    .SCE(dft_sce_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.tick_count[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_145_u_uart_rx_tick_count_1 (.CLK(clknet_2_2__leaf_dft_icg_gclk_04),
    .D(_n0481_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_rx.sample_d1 ),
    .SCE(dft_sce_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.tick_count[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_146_u_uart_rx_tick_count_2 (.CLK(clknet_2_2__leaf_dft_icg_gclk_04),
    .D(_n0208_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_rx.tick_count[3] ),
    .SCE(dft_sce_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.tick_count[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_147_u_uart_rx_tick_count_3 (.CLK(clknet_2_2__leaf_dft_icg_gclk_04),
    .D(_n0442_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_rx.tick_count[0] ),
    .SCE(dft_sce_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.tick_count[3] ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_148_u_uart_rx_sample_d2 (.CLK(clknet_2_0__leaf_dft_icg_gclk_04),
    .D(_n0439_),
    .SCD(net121),
    .SCE(dft_sce_leaf_00),
    .SET_B(dft_rst_n_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.sample_d2 ));
 sky130_fd_sc_hd__sdfstp_1 u_scan_149_u_uart_rx_sample_d1 (.CLK(clknet_2_3__leaf_dft_icg_gclk_04),
    .D(_n0435_),
    .SCD(net136),
    .SCE(dft_sce_leaf_10),
    .SET_B(dft_rst_n_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.sample_d1 ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_150_u_uart_rx_bit_index_0 (.CLK(clknet_2_0__leaf_dft_icg_gclk_04),
    .D(_n0222_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(\u_uart_rx.bit_index[1] ),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.bit_index[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_151_u_uart_rx_bit_index_1 (.CLK(clknet_2_0__leaf_dft_icg_gclk_04),
    .D(_n0483_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(\u_uart_rx.sample_d2 ),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.bit_index[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_152_u_uart_rx_bit_index_2 (.CLK(clknet_2_0__leaf_dft_icg_gclk_04),
    .D(_n0429_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(net72),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.bit_index[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_153_u_uart_rx_data_work_0 (.CLK(clknet_2_0__leaf_dft_icg_gclk_04),
    .D(_n0486_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(net71),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.data_work[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_154_u_uart_rx_data_work_1 (.CLK(clknet_2_1__leaf_dft_icg_gclk_04),
    .D(_n0236_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(\u_uart_rx.data_work[3] ),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.data_work[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_155_u_uart_rx_data_work_2 (.CLK(clknet_2_1__leaf_dft_icg_gclk_04),
    .D(_n0492_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(\u_uart_rx.data_work[5] ),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.data_work[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_156_u_uart_rx_data_work_3 (.CLK(clknet_2_0__leaf_dft_icg_gclk_04),
    .D(_n0495_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(\u_uart_rx.data_work[0] ),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.data_work[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_157_u_uart_rx_data_work_4 (.CLK(clknet_2_0__leaf_dft_icg_gclk_04),
    .D(_n0498_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(net155),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.data_work[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_158_u_uart_rx_data_work_5 (.CLK(clknet_2_1__leaf_dft_icg_gclk_04),
    .D(_n0503_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(\u_uart_rx.data_work[6] ),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.data_work[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_159_u_uart_rx_data_work_6 (.CLK(clknet_2_1__leaf_dft_icg_gclk_04),
    .D(_n0506_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(\u_uart_rx.data_work[1] ),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.data_work[6] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_160_u_uart_rx_data_work_7 (.CLK(clknet_2_1__leaf_dft_icg_gclk_04),
    .D(_n0425_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(net153),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.data_work[7] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_161_u_uart_rx_parity_acc (.CLK(clknet_2_0__leaf_dft_icg_gclk_04),
    .D(_n0420_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(\u_uart_rx.data_work[7] ),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.parity_acc ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_162_u_uart_rx_parity_err_work (.CLK(clknet_2_1__leaf_dft_icg_gclk_04),
    .D(_n0460_),
    .RESET_B(dft_rst_n_leaf_09),
    .SCD(\u_uart_rx.parity_acc ),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.parity_err_work ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_163_u_uart_rx_frame_err_work (.CLK(clknet_2_3__leaf_dft_icg_gclk_04),
    .D(_n0448_),
    .RESET_B(dft_rst_n_leaf_00),
    .SCD(net135),
    .SCE(dft_sce_leaf_00),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.frame_err_work ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_164_u_uart_rx_parity_en_q (.CLK(clknet_2_3__leaf_dft_icg_gclk_04),
    .D(_n0443_),
    .RESET_B(dft_rst_n_leaf_09),
    .SCD(\u_uart_rx.parity_type_q ),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.parity_en_q ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_165_u_uart_rx_parity_type_q (.CLK(clknet_2_3__leaf_dft_icg_gclk_04),
    .D(_n0436_),
    .RESET_B(dft_rst_n_leaf_09),
    .SCD(\u_uart_rx.stop_two_q ),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.parity_type_q ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_166_u_uart_rx_stop_two_q (.CLK(clknet_2_2__leaf_dft_icg_gclk_04),
    .D(_n0426_),
    .RESET_B(dft_rst_n_leaf_09),
    .SCD(\u_uart_rx.rx_prev ),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.stop_two_q ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_167_u_uart_rx_second_stop (.CLK(clknet_2_2__leaf_dft_icg_gclk_04),
    .D(_n0449_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_rx.tick_count[1] ),
    .SCE(dft_sce_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.second_stop ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_168_u_uart_rx_rx_data_0 (.CLK(clknet_1_0__leaf_dft_icg_gclk_02),
    .D(_n0552_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(net105),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_data[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_169_u_uart_rx_rx_data_1 (.CLK(clknet_1_1__leaf_dft_icg_gclk_02),
    .D(_n0577_),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(net102),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_data[1] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_170_u_uart_rx_rx_data_2 (.CLK(clknet_1_0__leaf_dft_icg_gclk_02),
    .D(_n0550_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(net111),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_data[2] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_171_u_uart_rx_rx_data_3 (.CLK(clknet_1_1__leaf_dft_icg_gclk_02),
    .D(_n0549_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(net115),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_data[3] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_172_u_uart_rx_rx_data_4 (.CLK(clknet_1_0__leaf_dft_icg_gclk_02),
    .D(_n0090_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(net124),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_data[4] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_173_u_uart_rx_rx_data_5 (.CLK(clknet_1_1__leaf_dft_icg_gclk_02),
    .D(_n0551_),
    .RESET_B(dft_rst_n_leaf_02),
    .SCD(net107),
    .SCE(dft_sce_leaf_02),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_data[5] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_174_u_uart_rx_rx_data_6 (.CLK(clknet_1_1__leaf_dft_icg_gclk_02),
    .D(_n0560_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(net165),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_data[6] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_175_u_uart_rx_rx_data_7 (.CLK(clknet_1_0__leaf_dft_icg_gclk_02),
    .D(_n0310_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(net122),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_data[7] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_176_u_uart_rx_rx_valid (.CLK(clknet_1_0__leaf_clk_regs),
    .D(_n0101_),
    .RESET_B(dft_rst_n_leaf_09),
    .SCD(\u_spi2apb.pslverr_lat ),
    .SCE(dft_sce_leaf_09),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.rx_valid ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_177_u_uart_rx_parity_err (.CLK(clknet_1_0__leaf_dft_icg_gclk_02),
    .D(_n0456_),
    .RESET_B(dft_rst_n_leaf_08),
    .SCD(dft_lockup_q_05),
    .SCE(dft_sce_leaf_08),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.parity_err ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_178_u_uart_rx_frame_err (.CLK(clknet_1_0__leaf_dft_icg_gclk_02),
    .D(_n0184_),
    .RESET_B(dft_rst_n_leaf_01),
    .SCD(net109),
    .SCE(dft_sce_leaf_01),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.frame_err ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_179_u_uart_rx_last_bit_0 (.CLK(clknet_2_2__leaf_dft_icg_gclk_04),
    .D(_n0199_),
    .RESET_B(dft_rst_n_leaf_11),
    .SCD(dft_lockup_q_04),
    .SCE(dft_sce_leaf_11),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.last_bit[0] ));
 sky130_fd_sc_hd__sdfrtp_1 u_scan_180_u_uart_rx_last_bit_1 (.CLK(clknet_2_2__leaf_dft_icg_gclk_04),
    .D(_n0465_),
    .RESET_B(dft_rst_n_leaf_10),
    .SCD(\u_uart_rx.parity_en_q ),
    .SCE(dft_sce_leaf_10),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .Q(\u_uart_rx.last_bit[1] ));
 sky130_fd_sc_hd__clkbuf_2 wire12 (.A(_n0201_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net12));
 sky130_fd_sc_hd__buf_1 wire22 (.A(_n0247_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net22));
 sky130_fd_sc_hd__buf_1 wire25 (.A(_n0144_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net25));
 sky130_fd_sc_hd__buf_1 wire26 (.A(_n0461_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net26));
 sky130_fd_sc_hd__buf_1 wire36 (.A(_n0142_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net36));
 sky130_fd_sc_hd__clkbuf_2 wire38 (.A(_n0055_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net38));
 sky130_fd_sc_hd__buf_1 wire45 (.A(_n0074_),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(net45));
 sky130_fd_sc_hd__clkbuf_4 wire46 (.A(net46),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(uo_out[1]));
 sky130_fd_sc_hd__clkbuf_4 wire58 (.A(net58),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(uo_out[6]));
 sky130_fd_sc_hd__clkbuf_4 wire59 (.A(net59),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(uo_out[5]));
 sky130_fd_sc_hd__clkbuf_4 wire60 (.A(net60),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(uo_out[4]));
 sky130_fd_sc_hd__clkbuf_4 wire61 (.A(net61),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(uo_out[3]));
 sky130_fd_sc_hd__clkbuf_4 wire62 (.A(net62),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(uo_out[0]));
 sky130_fd_sc_hd__clkbuf_4 wire63 (.A(net63),
    .VGND(VGND),
    .VNB(VGND),
    .VPB(VPWR),
    .VPWR(VPWR),
    .X(uo_out[2]));
 assign uio_oe[0] = net;
 assign uio_oe[1] = net77;
 assign uio_oe[2] = net78;
 assign uio_oe[3] = net79;
 assign uio_oe[4] = net80;
 assign uio_oe[5] = net81;
 assign uio_oe[6] = net82;
 assign uio_oe[7] = net83;
 assign uio_out[0] = net84;
 assign uio_out[1] = net85;
 assign uio_out[2] = net86;
 assign uio_out[3] = net87;
 assign uio_out[4] = net88;
 assign uio_out[5] = net89;
 assign uio_out[6] = net90;
 assign uio_out[7] = net91;
endmodule
