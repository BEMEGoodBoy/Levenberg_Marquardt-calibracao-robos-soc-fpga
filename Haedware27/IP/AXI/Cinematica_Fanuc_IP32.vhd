library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Cinematica_Fanuc_IP32 is
	generic (
		-- Users to add parameters here

		-- User parameters ends
		-- Do not modify the parameters beyond this line


		-- Parameters of Axi Slave Bus Interface S_AXI_CTRL
		C_S_AXI_CTRL_DATA_WIDTH	: integer	:= 32;
		C_S_AXI_CTRL_ADDR_WIDTH	: integer	:= 5;

		-- Parameters of Axi Master Bus Interface M_AXI_IN
		C_M_AXI_IN_TARGET_SLAVE_BASE_ADDR	: std_logic_vector	:= x"40000000";
		C_M_AXI_IN_BURST_LEN	: integer	:= 16;
		C_M_AXI_IN_ID_WIDTH	: integer	:= 1;
		C_M_AXI_IN_ADDR_WIDTH	: integer	:= 32;
		C_M_AXI_IN_DATA_WIDTH	: integer	:= 32;
		C_M_AXI_IN_AWUSER_WIDTH	: integer	:= 0;
		C_M_AXI_IN_ARUSER_WIDTH	: integer	:= 0;
		C_M_AXI_IN_WUSER_WIDTH	: integer	:= 0;
		C_M_AXI_IN_RUSER_WIDTH	: integer	:= 0;
		C_M_AXI_IN_BUSER_WIDTH	: integer	:= 0;

		-- Parameters of Axi Master Bus Interface M_AXI_OUT
		C_M_AXI_OUT_TARGET_SLAVE_BASE_ADDR	: std_logic_vector	:= x"40000000";
		C_M_AXI_OUT_BURST_LEN	: integer	:= 16;
		C_M_AXI_OUT_ID_WIDTH	: integer	:= 1;
		C_M_AXI_OUT_ADDR_WIDTH	: integer	:= 32;
		C_M_AXI_OUT_DATA_WIDTH	: integer	:= 32;
		C_M_AXI_OUT_AWUSER_WIDTH	: integer	:= 0;
		C_M_AXI_OUT_ARUSER_WIDTH	: integer	:= 0;
		C_M_AXI_OUT_WUSER_WIDTH	: integer	:= 0;
		C_M_AXI_OUT_RUSER_WIDTH	: integer	:= 0;
		C_M_AXI_OUT_BUSER_WIDTH	: integer	:= 0
	);
	port (
		-- Users to add ports here

		-- User ports ends
		-- Do not modify the ports beyond this line


		-- Ports of Axi Slave Bus Interface S_AXI_CTRL
		s_axi_ctrl_aclk	: in std_logic;
		s_axi_ctrl_aresetn	: in std_logic;
		s_axi_ctrl_awaddr	: in std_logic_vector(C_S_AXI_CTRL_ADDR_WIDTH-1 downto 0);
		s_axi_ctrl_awprot	: in std_logic_vector(2 downto 0);
		s_axi_ctrl_awvalid	: in std_logic;
		s_axi_ctrl_awready	: out std_logic;
		s_axi_ctrl_wdata	: in std_logic_vector(C_S_AXI_CTRL_DATA_WIDTH-1 downto 0);
		s_axi_ctrl_wstrb	: in std_logic_vector((C_S_AXI_CTRL_DATA_WIDTH/8)-1 downto 0);
		s_axi_ctrl_wvalid	: in std_logic;
		s_axi_ctrl_wready	: out std_logic;
		s_axi_ctrl_bresp	: out std_logic_vector(1 downto 0);
		s_axi_ctrl_bvalid	: out std_logic;
		s_axi_ctrl_bready	: in std_logic;
		s_axi_ctrl_araddr	: in std_logic_vector(C_S_AXI_CTRL_ADDR_WIDTH-1 downto 0);
		s_axi_ctrl_arprot	: in std_logic_vector(2 downto 0);
		s_axi_ctrl_arvalid	: in std_logic;
		s_axi_ctrl_arready	: out std_logic;
		s_axi_ctrl_rdata	: out std_logic_vector(C_S_AXI_CTRL_DATA_WIDTH-1 downto 0);
		s_axi_ctrl_rresp	: out std_logic_vector(1 downto 0);
		s_axi_ctrl_rvalid	: out std_logic;
		s_axi_ctrl_rready	: in std_logic;

		-- Ports of Axi Master Bus Interface M_AXI_IN
		-- m_axi_in_init_axi_txn	: in std_logic;
		-- m_axi_in_txn_done	: out std_logic;
		-- m_axi_in_error	: out std_logic;
		m_axi_in_aclk	: in std_logic;
		m_axi_in_aresetn	: in std_logic;
		m_axi_in_awid	: out std_logic_vector(C_M_AXI_IN_ID_WIDTH-1 downto 0);
		m_axi_in_awaddr	: out std_logic_vector(C_M_AXI_IN_ADDR_WIDTH-1 downto 0);
		m_axi_in_awlen	: out std_logic_vector(7 downto 0);
		m_axi_in_awsize	: out std_logic_vector(2 downto 0);
		m_axi_in_awburst	: out std_logic_vector(1 downto 0);
		m_axi_in_awlock	: out std_logic;
		m_axi_in_awcache	: out std_logic_vector(3 downto 0);
		m_axi_in_awprot	: out std_logic_vector(2 downto 0);
		m_axi_in_awqos	: out std_logic_vector(3 downto 0);
		m_axi_in_awuser	: out std_logic_vector(C_M_AXI_IN_AWUSER_WIDTH-1 downto 0);
		m_axi_in_awvalid	: out std_logic;
		m_axi_in_awready	: in std_logic;
		m_axi_in_wdata	: out std_logic_vector(C_M_AXI_IN_DATA_WIDTH-1 downto 0);
		m_axi_in_wstrb	: out std_logic_vector(C_M_AXI_IN_DATA_WIDTH/8-1 downto 0);
		m_axi_in_wlast	: out std_logic;
		m_axi_in_wuser	: out std_logic_vector(C_M_AXI_IN_WUSER_WIDTH-1 downto 0);
		m_axi_in_wvalid	: out std_logic;
		m_axi_in_wready	: in std_logic;
		m_axi_in_bid	: in std_logic_vector(C_M_AXI_IN_ID_WIDTH-1 downto 0);
		m_axi_in_bresp	: in std_logic_vector(1 downto 0);
		m_axi_in_buser	: in std_logic_vector(C_M_AXI_IN_BUSER_WIDTH-1 downto 0);
		m_axi_in_bvalid	: in std_logic;
		m_axi_in_bready	: out std_logic;
		m_axi_in_arid	: out std_logic_vector(C_M_AXI_IN_ID_WIDTH-1 downto 0);
		m_axi_in_araddr	: out std_logic_vector(C_M_AXI_IN_ADDR_WIDTH-1 downto 0);
		m_axi_in_arlen	: out std_logic_vector(7 downto 0);
		m_axi_in_arsize	: out std_logic_vector(2 downto 0);
		m_axi_in_arburst	: out std_logic_vector(1 downto 0);
		m_axi_in_arlock	: out std_logic;
		m_axi_in_arcache	: out std_logic_vector(3 downto 0);
		m_axi_in_arprot	: out std_logic_vector(2 downto 0);
		m_axi_in_arqos	: out std_logic_vector(3 downto 0);
		m_axi_in_aruser	: out std_logic_vector(C_M_AXI_IN_ARUSER_WIDTH-1 downto 0);
		m_axi_in_arvalid	: out std_logic;
		m_axi_in_arready	: in std_logic;
		m_axi_in_rid	: in std_logic_vector(C_M_AXI_IN_ID_WIDTH-1 downto 0);
		m_axi_in_rdata	: in std_logic_vector(C_M_AXI_IN_DATA_WIDTH-1 downto 0);
		m_axi_in_rresp	: in std_logic_vector(1 downto 0);
		m_axi_in_rlast	: in std_logic;
		m_axi_in_ruser	: in std_logic_vector(C_M_AXI_IN_RUSER_WIDTH-1 downto 0);
		m_axi_in_rvalid	: in std_logic;
		m_axi_in_rready	: out std_logic;

		-- Ports of Axi Master Bus Interface M_AXI_OUT
		-- m_axi_out_init_axi_txn	: in std_logic;
		-- m_axi_out_txn_done	: out std_logic;
		-- m_axi_out_error	: out std_logic;
		m_axi_out_aclk	: in std_logic;
		m_axi_out_aresetn	: in std_logic;
		m_axi_out_awid	: out std_logic_vector(C_M_AXI_OUT_ID_WIDTH-1 downto 0);
		m_axi_out_awaddr	: out std_logic_vector(C_M_AXI_OUT_ADDR_WIDTH-1 downto 0);
		m_axi_out_awlen	: out std_logic_vector(7 downto 0);
		m_axi_out_awsize	: out std_logic_vector(2 downto 0);
		m_axi_out_awburst	: out std_logic_vector(1 downto 0);
		m_axi_out_awlock	: out std_logic;
		m_axi_out_awcache	: out std_logic_vector(3 downto 0);
		m_axi_out_awprot	: out std_logic_vector(2 downto 0);
		m_axi_out_awqos	: out std_logic_vector(3 downto 0);
		m_axi_out_awuser	: out std_logic_vector(C_M_AXI_OUT_AWUSER_WIDTH-1 downto 0);
		m_axi_out_awvalid	: out std_logic;
		m_axi_out_awready	: in std_logic;
		m_axi_out_wdata	: out std_logic_vector(C_M_AXI_OUT_DATA_WIDTH-1 downto 0);
		m_axi_out_wstrb	: out std_logic_vector(C_M_AXI_OUT_DATA_WIDTH/8-1 downto 0);
		m_axi_out_wlast	: out std_logic;
		m_axi_out_wuser	: out std_logic_vector(C_M_AXI_OUT_WUSER_WIDTH-1 downto 0);
		m_axi_out_wvalid	: out std_logic;
		m_axi_out_wready	: in std_logic;
		m_axi_out_bid	: in std_logic_vector(C_M_AXI_OUT_ID_WIDTH-1 downto 0);
		m_axi_out_bresp	: in std_logic_vector(1 downto 0);
		m_axi_out_buser	: in std_logic_vector(C_M_AXI_OUT_BUSER_WIDTH-1 downto 0);
		m_axi_out_bvalid	: in std_logic;
		m_axi_out_bready	: out std_logic;
		m_axi_out_arid	: out std_logic_vector(C_M_AXI_OUT_ID_WIDTH-1 downto 0);
		m_axi_out_araddr	: out std_logic_vector(C_M_AXI_OUT_ADDR_WIDTH-1 downto 0);
		m_axi_out_arlen	: out std_logic_vector(7 downto 0);
		m_axi_out_arsize	: out std_logic_vector(2 downto 0);
		m_axi_out_arburst	: out std_logic_vector(1 downto 0);
		m_axi_out_arlock	: out std_logic;
		m_axi_out_arcache	: out std_logic_vector(3 downto 0);
		m_axi_out_arprot	: out std_logic_vector(2 downto 0);
		m_axi_out_arqos	: out std_logic_vector(3 downto 0);
		m_axi_out_aruser	: out std_logic_vector(C_M_AXI_OUT_ARUSER_WIDTH-1 downto 0);
		m_axi_out_arvalid	: out std_logic;
		m_axi_out_arready	: in std_logic;
		m_axi_out_rid	: in std_logic_vector(C_M_AXI_OUT_ID_WIDTH-1 downto 0);
		m_axi_out_rdata	: in std_logic_vector(C_M_AXI_OUT_DATA_WIDTH-1 downto 0);
		m_axi_out_rresp	: in std_logic_vector(1 downto 0);
		m_axi_out_rlast	: in std_logic;
		m_axi_out_ruser	: in std_logic_vector(C_M_AXI_OUT_RUSER_WIDTH-1 downto 0);
		m_axi_out_rvalid	: in std_logic;
		m_axi_out_rready	: out std_logic
	);
end Cinematica_Fanuc_IP32;

architecture arch_imp of Cinematica_Fanuc_IP32 is

	-- component declaration
	component Cinematica_Fanuc_IP32_slave_lite_v1_0_S_AXI_CTRL is
		generic (
		C_S_AXI_DATA_WIDTH	: integer	:= 32;
		C_S_AXI_ADDR_WIDTH	: integer	:= 5
		);
		port (
		ctrl_out      : out std_logic_vector(31 downto 0);
		ptr_theta_out : out std_logic_vector(31 downto 0);
		ptr_delta_out : out std_logic_vector(31 downto 0);
		ptr_out_out   : out std_logic_vector(31 downto 0);
		status_in     : in  std_logic_vector(31 downto 0);
		S_AXI_ACLK	: in std_logic;
		S_AXI_ARESETN	: in std_logic;
		S_AXI_AWADDR	: in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
		S_AXI_AWPROT	: in std_logic_vector(2 downto 0);
		S_AXI_AWVALID	: in std_logic;
		S_AXI_AWREADY	: out std_logic;
		S_AXI_WDATA	: in std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
		S_AXI_WSTRB	: in std_logic_vector((C_S_AXI_DATA_WIDTH/8)-1 downto 0);
		S_AXI_WVALID	: in std_logic;
		S_AXI_WREADY	: out std_logic;
		S_AXI_BRESP	: out std_logic_vector(1 downto 0);
		S_AXI_BVALID	: out std_logic;
		S_AXI_BREADY	: in std_logic;
		S_AXI_ARADDR	: in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
		S_AXI_ARPROT	: in std_logic_vector(2 downto 0);
		S_AXI_ARVALID	: in std_logic;
		S_AXI_ARREADY	: out std_logic;
		S_AXI_RDATA	: out std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
		S_AXI_RRESP	: out std_logic_vector(1 downto 0);
		S_AXI_RVALID	: out std_logic;
		S_AXI_RREADY	: in std_logic
		);
	end component Cinematica_Fanuc_IP32_slave_lite_v1_0_S_AXI_CTRL;

	component Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_IN is
		generic (
		C_M_TARGET_SLAVE_BASE_ADDR	: std_logic_vector	:= x"40000000";
		C_M_AXI_BURST_LEN	: integer	:= 16;
		C_M_AXI_ID_WIDTH	: integer	:= 1;
		C_M_AXI_ADDR_WIDTH	: integer	:= 32;
		C_M_AXI_DATA_WIDTH	: integer	:= 32;
		C_M_AXI_AWUSER_WIDTH	: integer	:= 0;
		C_M_AXI_ARUSER_WIDTH	: integer	:= 0;
		C_M_AXI_WUSER_WIDTH	: integer	:= 0;
		C_M_AXI_RUSER_WIDTH	: integer	:= 0;
		C_M_AXI_BUSER_WIDTH	: integer	:= 0
		);
		port (
		USER_READ_START : in  std_logic;
		USER_PTR_THETA  : in  std_logic_vector(31 downto 0);
		USER_PTR_DELTA  : in  std_logic_vector(31 downto 0);
		USER_THETA_FLAT : out std_logic_vector(161 downto 0);
		USER_DELTA_FLAT : out std_logic_vector(755 downto 0);
		USER_READ_DONE  : out std_logic;
		INIT_AXI_TXN	: in std_logic;
		TXN_DONE	: out std_logic;
		ERROR	: out std_logic;
		M_AXI_ACLK	: in std_logic;
		M_AXI_ARESETN	: in std_logic;
		M_AXI_AWID	: out std_logic_vector(C_M_AXI_ID_WIDTH-1 downto 0);
		M_AXI_AWADDR	: out std_logic_vector(C_M_AXI_ADDR_WIDTH-1 downto 0);
		M_AXI_AWLEN	: out std_logic_vector(7 downto 0);
		M_AXI_AWSIZE	: out std_logic_vector(2 downto 0);
		M_AXI_AWBURST	: out std_logic_vector(1 downto 0);
		M_AXI_AWLOCK	: out std_logic;
		M_AXI_AWCACHE	: out std_logic_vector(3 downto 0);
		M_AXI_AWPROT	: out std_logic_vector(2 downto 0);
		M_AXI_AWQOS	: out std_logic_vector(3 downto 0);
		M_AXI_AWUSER	: out std_logic_vector(C_M_AXI_AWUSER_WIDTH-1 downto 0);
		M_AXI_AWVALID	: out std_logic;
		M_AXI_AWREADY	: in std_logic;
		M_AXI_WDATA	: out std_logic_vector(C_M_AXI_DATA_WIDTH-1 downto 0);
		M_AXI_WSTRB	: out std_logic_vector(C_M_AXI_DATA_WIDTH/8-1 downto 0);
		M_AXI_WLAST	: out std_logic;
		M_AXI_WUSER	: out std_logic_vector(C_M_AXI_WUSER_WIDTH-1 downto 0);
		M_AXI_WVALID	: out std_logic;
		M_AXI_WREADY	: in std_logic;
		M_AXI_BID	: in std_logic_vector(C_M_AXI_ID_WIDTH-1 downto 0);
		M_AXI_BRESP	: in std_logic_vector(1 downto 0);
		M_AXI_BUSER	: in std_logic_vector(C_M_AXI_BUSER_WIDTH-1 downto 0);
		M_AXI_BVALID	: in std_logic;
		M_AXI_BREADY	: out std_logic;
		M_AXI_ARID	: out std_logic_vector(C_M_AXI_ID_WIDTH-1 downto 0);
		M_AXI_ARADDR	: out std_logic_vector(C_M_AXI_ADDR_WIDTH-1 downto 0);
		M_AXI_ARLEN	: out std_logic_vector(7 downto 0);
		M_AXI_ARSIZE	: out std_logic_vector(2 downto 0);
		M_AXI_ARBURST	: out std_logic_vector(1 downto 0);
		M_AXI_ARLOCK	: out std_logic;
		M_AXI_ARCACHE	: out std_logic_vector(3 downto 0);
		M_AXI_ARPROT	: out std_logic_vector(2 downto 0);
		M_AXI_ARQOS	: out std_logic_vector(3 downto 0);
		M_AXI_ARUSER	: out std_logic_vector(C_M_AXI_ARUSER_WIDTH-1 downto 0);
		M_AXI_ARVALID	: out std_logic;
		M_AXI_ARREADY	: in std_logic;
		M_AXI_RID	: in std_logic_vector(C_M_AXI_ID_WIDTH-1 downto 0);
		M_AXI_RDATA	: in std_logic_vector(C_M_AXI_DATA_WIDTH-1 downto 0);
		M_AXI_RRESP	: in std_logic_vector(1 downto 0);
		M_AXI_RLAST	: in std_logic;
		M_AXI_RUSER	: in std_logic_vector(C_M_AXI_RUSER_WIDTH-1 downto 0);
		M_AXI_RVALID	: in std_logic;
		M_AXI_RREADY	: out std_logic
		);
	end component Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_IN;

	component Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_OUT is
		generic (
		C_M_TARGET_SLAVE_BASE_ADDR	: std_logic_vector	:= x"40000000";
		C_M_AXI_BURST_LEN	: integer	:= 16;
		C_M_AXI_ID_WIDTH	: integer	:= 1;
		C_M_AXI_ADDR_WIDTH	: integer	:= 32;
		C_M_AXI_DATA_WIDTH	: integer	:= 32;
		C_M_AXI_AWUSER_WIDTH	: integer	:= 0;
		C_M_AXI_ARUSER_WIDTH	: integer	:= 0;
		C_M_AXI_WUSER_WIDTH	: integer	:= 0;
		C_M_AXI_RUSER_WIDTH	: integer	:= 0;
		C_M_AXI_BUSER_WIDTH	: integer	:= 0
		);
		port (
		USER_WRITE_START : in  std_logic;
		USER_PTR_OUT     : in  std_logic_vector(31 downto 0);
		USER_X_IN        : in  std_logic_vector(26 downto 0);
		USER_Y_IN        : in  std_logic_vector(26 downto 0);
		USER_Z_IN        : in  std_logic_vector(26 downto 0);
		USER_WRITE_DONE  : out std_logic;
		INIT_AXI_TXN	: in std_logic;
		TXN_DONE	: out std_logic;
		ERROR	: out std_logic;
		M_AXI_ACLK	: in std_logic;
		M_AXI_ARESETN	: in std_logic;
		M_AXI_AWID	: out std_logic_vector(C_M_AXI_ID_WIDTH-1 downto 0);
		M_AXI_AWADDR	: out std_logic_vector(C_M_AXI_ADDR_WIDTH-1 downto 0);
		M_AXI_AWLEN	: out std_logic_vector(7 downto 0);
		M_AXI_AWSIZE	: out std_logic_vector(2 downto 0);
		M_AXI_AWBURST	: out std_logic_vector(1 downto 0);
		M_AXI_AWLOCK	: out std_logic;
		M_AXI_AWCACHE	: out std_logic_vector(3 downto 0);
		M_AXI_AWPROT	: out std_logic_vector(2 downto 0);
		M_AXI_AWQOS	: out std_logic_vector(3 downto 0);
		M_AXI_AWUSER	: out std_logic_vector(C_M_AXI_AWUSER_WIDTH-1 downto 0);
		M_AXI_AWVALID	: out std_logic;
		M_AXI_AWREADY	: in std_logic;
		M_AXI_WDATA	: out std_logic_vector(C_M_AXI_DATA_WIDTH-1 downto 0);
		M_AXI_WSTRB	: out std_logic_vector(C_M_AXI_DATA_WIDTH/8-1 downto 0);
		M_AXI_WLAST	: out std_logic;
		M_AXI_WUSER	: out std_logic_vector(C_M_AXI_WUSER_WIDTH-1 downto 0);
		M_AXI_WVALID	: out std_logic;
		M_AXI_WREADY	: in std_logic;
		M_AXI_BID	: in std_logic_vector(C_M_AXI_ID_WIDTH-1 downto 0);
		M_AXI_BRESP	: in std_logic_vector(1 downto 0);
		M_AXI_BUSER	: in std_logic_vector(C_M_AXI_BUSER_WIDTH-1 downto 0);
		M_AXI_BVALID	: in std_logic;
		M_AXI_BREADY	: out std_logic;
		M_AXI_ARID	: out std_logic_vector(C_M_AXI_ID_WIDTH-1 downto 0);
		M_AXI_ARADDR	: out std_logic_vector(C_M_AXI_ADDR_WIDTH-1 downto 0);
		M_AXI_ARLEN	: out std_logic_vector(7 downto 0);
		M_AXI_ARSIZE	: out std_logic_vector(2 downto 0);
		M_AXI_ARBURST	: out std_logic_vector(1 downto 0);
		M_AXI_ARLOCK	: out std_logic;
		M_AXI_ARCACHE	: out std_logic_vector(3 downto 0);
		M_AXI_ARPROT	: out std_logic_vector(2 downto 0);
		M_AXI_ARQOS	: out std_logic_vector(3 downto 0);
		M_AXI_ARUSER	: out std_logic_vector(C_M_AXI_ARUSER_WIDTH-1 downto 0);
		M_AXI_ARVALID	: out std_logic;
		M_AXI_ARREADY	: in std_logic;
		M_AXI_RID	: in std_logic_vector(C_M_AXI_ID_WIDTH-1 downto 0);
		M_AXI_RDATA	: in std_logic_vector(C_M_AXI_DATA_WIDTH-1 downto 0);
		M_AXI_RRESP	: in std_logic_vector(1 downto 0);
		M_AXI_RLAST	: in std_logic;
		M_AXI_RUSER	: in std_logic_vector(C_M_AXI_RUSER_WIDTH-1 downto 0);
		M_AXI_RVALID	: in std_logic;
		M_AXI_RREADY	: out std_logic
		);
	end component Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_OUT;

	-- User component and signals
	component Cinematica_HW_Test is
		Port (
			clk        : in  STD_LOGIC;
			reset      : in  STD_LOGIC;
			start      : in  STD_LOGIC;
			theta_flat : in  STD_LOGIC_VECTOR(161 downto 0);
			delta_flat : in  STD_LOGIC_VECTOR(755 downto 0);
			X_out      : out STD_LOGIC_VECTOR(26 downto 0);
			Y_out      : out STD_LOGIC_VECTOR(26 downto 0);
			Z_out      : out STD_LOGIC_VECTOR(26 downto 0);
			done       : out STD_LOGIC
		);
	end component;

	signal u_ctrl       : std_logic_vector(31 downto 0);
	signal u_status     : std_logic_vector(31 downto 0) := (others => '0');
	signal u_ptr_theta  : std_logic_vector(31 downto 0);
	signal u_ptr_delta  : std_logic_vector(31 downto 0);
	signal u_ptr_out    : std_logic_vector(31 downto 0);

	signal u_rd_start   : std_logic := '0';
	signal u_rd_done    : std_logic;
	signal u_theta      : std_logic_vector(161 downto 0);
	signal u_delta      : std_logic_vector(755 downto 0);

	signal u_core_rst   : std_logic;
	signal u_core_start : std_logic := '0';
	signal u_core_done  : std_logic;
	signal u_x, u_y, u_z : std_logic_vector(26 downto 0);

	signal u_wr_start   : std_logic := '0';
	signal u_wr_done    : std_logic;

begin

-- Instantiation of Axi Bus Interface S_AXI_CTRL
Cinematica_Fanuc_IP32_slave_lite_v1_0_S_AXI_CTRL_inst : Cinematica_Fanuc_IP32_slave_lite_v1_0_S_AXI_CTRL
	generic map (
		C_S_AXI_DATA_WIDTH	=> C_S_AXI_CTRL_DATA_WIDTH,
		C_S_AXI_ADDR_WIDTH	=> C_S_AXI_CTRL_ADDR_WIDTH
	)
	port map (
		ctrl_out      => u_ctrl,
		ptr_theta_out => u_ptr_theta,
		ptr_delta_out => u_ptr_delta,
		ptr_out_out   => u_ptr_out,
		status_in     => u_status,
		S_AXI_ACLK	=> s_axi_ctrl_aclk,
		S_AXI_ARESETN	=> s_axi_ctrl_aresetn,
		S_AXI_AWADDR	=> s_axi_ctrl_awaddr,
		S_AXI_AWPROT	=> s_axi_ctrl_awprot,
		S_AXI_AWVALID	=> s_axi_ctrl_awvalid,
		S_AXI_AWREADY	=> s_axi_ctrl_awready,
		S_AXI_WDATA	=> s_axi_ctrl_wdata,
		S_AXI_WSTRB	=> s_axi_ctrl_wstrb,
		S_AXI_WVALID	=> s_axi_ctrl_wvalid,
		S_AXI_WREADY	=> s_axi_ctrl_wready,
		S_AXI_BRESP	=> s_axi_ctrl_bresp,
		S_AXI_BVALID	=> s_axi_ctrl_bvalid,
		S_AXI_BREADY	=> s_axi_ctrl_bready,
		S_AXI_ARADDR	=> s_axi_ctrl_araddr,
		S_AXI_ARPROT	=> s_axi_ctrl_arprot,
		S_AXI_ARVALID	=> s_axi_ctrl_arvalid,
		S_AXI_ARREADY	=> s_axi_ctrl_arready,
		S_AXI_RDATA	=> s_axi_ctrl_rdata,
		S_AXI_RRESP	=> s_axi_ctrl_rresp,
		S_AXI_RVALID	=> s_axi_ctrl_rvalid,
		S_AXI_RREADY	=> s_axi_ctrl_rready
	);

-- Instantiation of Axi Bus Interface M_AXI_IN
Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_IN_inst : Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_IN
	generic map (
		C_M_TARGET_SLAVE_BASE_ADDR	=> C_M_AXI_IN_TARGET_SLAVE_BASE_ADDR,
		C_M_AXI_BURST_LEN	=> C_M_AXI_IN_BURST_LEN,
		C_M_AXI_ID_WIDTH	=> C_M_AXI_IN_ID_WIDTH,
		C_M_AXI_ADDR_WIDTH	=> C_M_AXI_IN_ADDR_WIDTH,
		C_M_AXI_DATA_WIDTH	=> C_M_AXI_IN_DATA_WIDTH,
		C_M_AXI_AWUSER_WIDTH	=> C_M_AXI_IN_AWUSER_WIDTH,
		C_M_AXI_ARUSER_WIDTH	=> C_M_AXI_IN_ARUSER_WIDTH,
		C_M_AXI_WUSER_WIDTH	=> C_M_AXI_IN_WUSER_WIDTH,
		C_M_AXI_RUSER_WIDTH	=> C_M_AXI_IN_RUSER_WIDTH,
		C_M_AXI_BUSER_WIDTH	=> C_M_AXI_IN_BUSER_WIDTH
	)
	port map (
		USER_READ_START => u_rd_start,
		USER_PTR_THETA  => u_ptr_theta,
		USER_PTR_DELTA  => u_ptr_delta,
		USER_THETA_FLAT => u_theta,
		USER_DELTA_FLAT => u_delta,
		USER_READ_DONE  => u_rd_done,
		INIT_AXI_TXN	=> '0',
		TXN_DONE	=> open,
		ERROR	=> open,
		M_AXI_ACLK	=> m_axi_in_aclk,
		M_AXI_ARESETN	=> m_axi_in_aresetn,
		M_AXI_AWID	=> m_axi_in_awid,
		M_AXI_AWADDR	=> m_axi_in_awaddr,
		M_AXI_AWLEN	=> m_axi_in_awlen,
		M_AXI_AWSIZE	=> m_axi_in_awsize,
		M_AXI_AWBURST	=> m_axi_in_awburst,
		M_AXI_AWLOCK	=> m_axi_in_awlock,
		M_AXI_AWCACHE	=> m_axi_in_awcache,
		M_AXI_AWPROT	=> m_axi_in_awprot,
		M_AXI_AWQOS	=> m_axi_in_awqos,
		M_AXI_AWUSER	=> m_axi_in_awuser,
		M_AXI_AWVALID	=> m_axi_in_awvalid,
		M_AXI_AWREADY	=> m_axi_in_awready,
		M_AXI_WDATA	=> m_axi_in_wdata,
		M_AXI_WSTRB	=> m_axi_in_wstrb,
		M_AXI_WLAST	=> m_axi_in_wlast,
		M_AXI_WUSER	=> m_axi_in_wuser,
		M_AXI_WVALID	=> m_axi_in_wvalid,
		M_AXI_WREADY	=> m_axi_in_wready,
		M_AXI_BID	=> m_axi_in_bid,
		M_AXI_BRESP	=> m_axi_in_bresp,
		M_AXI_BUSER	=> m_axi_in_buser,
		M_AXI_BVALID	=> m_axi_in_bvalid,
		M_AXI_BREADY	=> m_axi_in_bready,
		M_AXI_ARID	=> m_axi_in_arid,
		M_AXI_ARADDR	=> m_axi_in_araddr,
		M_AXI_ARLEN	=> m_axi_in_arlen,
		M_AXI_ARSIZE	=> m_axi_in_arsize,
		M_AXI_ARBURST	=> m_axi_in_arburst,
		M_AXI_ARLOCK	=> m_axi_in_arlock,
		M_AXI_ARCACHE	=> m_axi_in_arcache,
		M_AXI_ARPROT	=> m_axi_in_arprot,
		M_AXI_ARQOS	=> m_axi_in_arqos,
		M_AXI_ARUSER	=> m_axi_in_aruser,
		M_AXI_ARVALID	=> m_axi_in_arvalid,
		M_AXI_ARREADY	=> m_axi_in_arready,
		M_AXI_RID	=> m_axi_in_rid,
		M_AXI_RDATA	=> m_axi_in_rdata,
		M_AXI_RRESP	=> m_axi_in_rresp,
		M_AXI_RLAST	=> m_axi_in_rlast,
		M_AXI_RUSER	=> m_axi_in_ruser,
		M_AXI_RVALID	=> m_axi_in_rvalid,
		M_AXI_RREADY	=> m_axi_in_rready
	);

-- Instantiation of Axi Bus Interface M_AXI_OUT
Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_OUT_inst : Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_OUT
	generic map (
		C_M_TARGET_SLAVE_BASE_ADDR	=> C_M_AXI_OUT_TARGET_SLAVE_BASE_ADDR,
		C_M_AXI_BURST_LEN	=> C_M_AXI_OUT_BURST_LEN,
		C_M_AXI_ID_WIDTH	=> C_M_AXI_OUT_ID_WIDTH,
		C_M_AXI_ADDR_WIDTH	=> C_M_AXI_OUT_ADDR_WIDTH,
		C_M_AXI_DATA_WIDTH	=> C_M_AXI_OUT_DATA_WIDTH,
		C_M_AXI_AWUSER_WIDTH	=> C_M_AXI_OUT_AWUSER_WIDTH,
		C_M_AXI_ARUSER_WIDTH	=> C_M_AXI_OUT_ARUSER_WIDTH,
		C_M_AXI_WUSER_WIDTH	=> C_M_AXI_OUT_WUSER_WIDTH,
		C_M_AXI_RUSER_WIDTH	=> C_M_AXI_OUT_RUSER_WIDTH,
		C_M_AXI_BUSER_WIDTH	=> C_M_AXI_OUT_BUSER_WIDTH
	)
	port map (
		USER_WRITE_START => u_wr_start,
		USER_PTR_OUT     => u_ptr_out,
		USER_X_IN        => u_x,
		USER_Y_IN        => u_y,
		USER_Z_IN        => u_z,
		USER_WRITE_DONE  => u_wr_done,
		INIT_AXI_TXN	=> '0',
		TXN_DONE	=> open,
		ERROR	=> open,
		M_AXI_ACLK	=> m_axi_out_aclk,
		M_AXI_ARESETN	=> m_axi_out_aresetn,
		M_AXI_AWID	=> m_axi_out_awid,
		M_AXI_AWADDR	=> m_axi_out_awaddr,
		M_AXI_AWLEN	=> m_axi_out_awlen,
		M_AXI_AWSIZE	=> m_axi_out_awsize,
		M_AXI_AWBURST	=> m_axi_out_awburst,
		M_AXI_AWLOCK	=> m_axi_out_awlock,
		M_AXI_AWCACHE	=> m_axi_out_awcache,
		M_AXI_AWPROT	=> m_axi_out_awprot,
		M_AXI_AWQOS	=> m_axi_out_awqos,
		M_AXI_AWUSER	=> m_axi_out_awuser,
		M_AXI_AWVALID	=> m_axi_out_awvalid,
		M_AXI_AWREADY	=> m_axi_out_awready,
		M_AXI_WDATA	=> m_axi_out_wdata,
		M_AXI_WSTRB	=> m_axi_out_wstrb,
		M_AXI_WLAST	=> m_axi_out_wlast,
		M_AXI_WUSER	=> m_axi_out_wuser,
		M_AXI_WVALID	=> m_axi_out_wvalid,
		M_AXI_WREADY	=> m_axi_out_wready,
		M_AXI_BID	=> m_axi_out_bid,
		M_AXI_BRESP	=> m_axi_out_bresp,
		M_AXI_BUSER	=> m_axi_out_buser,
		M_AXI_BVALID	=> m_axi_out_bvalid,
		M_AXI_BREADY	=> m_axi_out_bready,
		M_AXI_ARID	=> m_axi_out_arid,
		M_AXI_ARADDR	=> m_axi_out_araddr,
		M_AXI_ARLEN	=> m_axi_out_arlen,
		M_AXI_ARSIZE	=> m_axi_out_arsize,
		M_AXI_ARBURST	=> m_axi_out_arburst,
		M_AXI_ARLOCK	=> m_axi_out_arlock,
		M_AXI_ARCACHE	=> m_axi_out_arcache,
		M_AXI_ARPROT	=> m_axi_out_arprot,
		M_AXI_ARQOS	=> m_axi_out_arqos,
		M_AXI_ARUSER	=> m_axi_out_aruser,
		M_AXI_ARVALID	=> m_axi_out_arvalid,
		M_AXI_ARREADY	=> m_axi_out_arready,
		M_AXI_RID	=> m_axi_out_rid,
		M_AXI_RDATA	=> m_axi_out_rdata,
		M_AXI_RRESP	=> m_axi_out_rresp,
		M_AXI_RLAST	=> m_axi_out_rlast,
		M_AXI_RUSER	=> m_axi_out_ruser,
		M_AXI_RVALID	=> m_axi_out_rvalid,
		M_AXI_RREADY	=> m_axi_out_rready
	);

	-- Add user logic here
	u_core_rst <= (not s_axi_ctrl_aresetn) or u_ctrl(1);

	U_CORE_FANUC : Cinematica_HW_Test
		port map (
			clk        => s_axi_ctrl_aclk,
			reset      => u_core_rst,
			start      => u_core_start,
			theta_flat => u_theta,
			delta_flat => u_delta,
			X_out      => u_x,
			Y_out      => u_y,
			Z_out      => u_z,
			done       => u_core_done
		);

	process(s_axi_ctrl_aclk)
		type top_fsm_t is (T_IDLE, T_READ, T_CALC, T_WRITE);
		variable t_state    : top_fsm_t := T_IDLE;
		variable prev_go    : std_logic := '0';
		variable done_flag  : std_logic := '0';
		variable busy_flag  : std_logic := '0';
		variable state_code : std_logic_vector(1 downto 0) := "00";
	begin
		if rising_edge(s_axi_ctrl_aclk) then
			if s_axi_ctrl_aresetn = '0' or u_ctrl(1) = '1' then
				t_state      := T_IDLE;
				prev_go      := '0';
				done_flag    := '0';
				busy_flag    := '0';
				state_code   := "00";
				u_rd_start   <= '0';
				u_core_start <= '0';
				u_wr_start   <= '0';
			else
				case t_state is
					when T_IDLE =>
						busy_flag    := '0';
						state_code   := "00";
						u_rd_start   <= '0';
						u_core_start <= '0';
						u_wr_start   <= '0';
						if u_ctrl(0) = '1' and prev_go = '0' then
							done_flag  := '0';
							busy_flag  := '1';
							u_rd_start <= '1';
							t_state    := T_READ;
						end if;

					when T_READ =>
						state_code := "01";
						u_rd_start <= '1';
						if u_rd_done = '1' then
							u_rd_start   <= '0';
							u_core_start <= '1';
							t_state      := T_CALC;
						end if;

					when T_CALC =>
						state_code   := "10";
                        u_core_start <= '0'; 
                        if u_core_done = '1' then
                            u_wr_start <= '1';
                            t_state    := T_WRITE;
                        end if;

					when T_WRITE =>
						state_code := "11";
						u_wr_start <= '1';
						if u_wr_done = '1' then
							u_wr_start <= '0';
							done_flag  := '1';
							busy_flag  := '0';
							t_state    := T_IDLE;
						end if;
				end case;

				prev_go  := u_ctrl(0);
				u_status <= (
					0 => done_flag,
					1 => busy_flag,
					4 => state_code(0),
					5 => state_code(1),
					6 => u_rd_done,
					7 => u_core_done,
					8 => u_wr_done,
					others => '0'
				);
			end if;
		end if;
	end process;
	-- User logic ends

end arch_imp;