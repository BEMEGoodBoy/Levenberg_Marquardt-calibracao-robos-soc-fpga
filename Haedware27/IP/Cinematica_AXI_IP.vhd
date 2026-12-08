library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.fpupack.all;
use work.matriz_types_pkg.all;

entity Cinematica_AXI_IP is
    generic (
        C_S_AXI_ADDR_WIDTH : integer := 12;
        C_M_AXI_DATA_WIDTH : integer := 32;
        C_M_AXI_ADDR_WIDTH : integer := 32
    );
    port (
        -- 1) SINAIS GLOBAIS DE CLOCK E RESET
        ap_clk   : in  std_logic;
        ap_rst_n : in  std_logic;

        -- 2) INTERFACE DE CONTROLE (AXI4-Lite Slave - s_axi_control)
        s_axi_control_awaddr  : in  std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
        s_axi_control_awvalid : in  std_logic;
        s_axi_control_awready : out std_logic;
        s_axi_control_wdata   : in  std_logic_vector(31 downto 0);
        s_axi_control_wvalid  : in  std_logic;
        s_axi_control_wready  : out std_logic;
        s_axi_control_bresp   : out std_logic_vector(1 downto 0);
        s_axi_control_bvalid  : out std_logic;
        s_axi_control_bready  : in  std_logic;
        s_axi_control_araddr  : in  std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
        s_axi_control_arvalid : in  std_logic;
        s_axi_control_arready : out std_logic;
        s_axi_control_rdata   : out std_logic_vector(31 downto 0);
        s_axi_control_rresp   : out std_logic_vector(1 downto 0);
        s_axi_control_rvalid  : out std_logic;
        s_axi_control_rready  : in  std_logic;

        -- 3) INTERFACE MASTER DE LEITURA (AXI4 Master - m_axi_gmem0)
        m_axi_gmem0_awaddr  : out std_logic_vector(C_M_AXI_ADDR_WIDTH-1 downto 0) := (others => '0');
        m_axi_gmem0_awlen   : out std_logic_vector(7 downto 0) := (others => '0');
        m_axi_gmem0_awsize  : out std_logic_vector(2 downto 0) := (others => '0');
        m_axi_gmem0_awburst : out std_logic_vector(1 downto 0) := (others => '0');
        m_axi_gmem0_awvalid : out std_logic := '0';
        m_axi_gmem0_awready : in  std_logic;
        m_axi_gmem0_wdata   : out std_logic_vector(C_M_AXI_DATA_WIDTH-1 downto 0) := (others => '0');
        m_axi_gmem0_wstrb   : out std_logic_vector(3 downto 0) := (others => '0');
        m_axi_gmem0_wlast   : out std_logic := '0';
        m_axi_gmem0_wvalid  : out std_logic := '0';
        m_axi_gmem0_wready  : in  std_logic;
        m_axi_gmem0_bresp   : in  std_logic_vector(1 downto 0);
        m_axi_gmem0_bvalid  : in  std_logic;
        m_axi_gmem0_bready  : out std_logic := '0';
        m_axi_gmem0_araddr  : out std_logic_vector(C_M_AXI_ADDR_WIDTH-1 downto 0);
        m_axi_gmem0_arlen   : out std_logic_vector(7 downto 0);
        m_axi_gmem0_arsize  : out std_logic_vector(2 downto 0);
        m_axi_gmem0_arburst : out std_logic_vector(1 downto 0);
        m_axi_gmem0_arvalid : out std_logic;
        m_axi_gmem0_arready : in  std_logic;
        m_axi_gmem0_rdata   : in  std_logic_vector(C_M_AXI_DATA_WIDTH-1 downto 0);
        m_axi_gmem0_rresp   : in  std_logic_vector(1 downto 0);
        m_axi_gmem0_rlast   : in  std_logic;
        m_axi_gmem0_rvalid  : in  std_logic;
        m_axi_gmem0_rready  : out std_logic;

        -- 4) INTERFACE MASTER DE ESCRITA (AXI4 Master - m_axi_gmem1)
        m_axi_gmem1_awaddr  : out std_logic_vector(C_M_AXI_ADDR_WIDTH-1 downto 0);
        m_axi_gmem1_awlen   : out std_logic_vector(7 downto 0);
        m_axi_gmem1_awsize  : out std_logic_vector(2 downto 0);
        m_axi_gmem1_awburst : out std_logic_vector(1 downto 0);
        m_axi_gmem1_awvalid : out std_logic;
        m_axi_gmem1_awready : in  std_logic;
        m_axi_gmem1_wdata   : out std_logic_vector(C_M_AXI_DATA_WIDTH-1 downto 0);
        m_axi_gmem1_wstrb   : out std_logic_vector(3 downto 0);
        m_axi_gmem1_wlast   : out std_logic;
        m_axi_gmem1_wvalid  : out std_logic;
        m_axi_gmem1_wready  : in  std_logic;
        m_axi_gmem1_bresp   : in  std_logic_vector(1 downto 0);
        m_axi_gmem1_bvalid  : in  std_logic;
        m_axi_gmem1_bready  : out std_logic;
        m_axi_gmem1_araddr  : out std_logic_vector(C_M_AXI_ADDR_WIDTH-1 downto 0) := (others => '0');
        m_axi_gmem1_arlen   : out std_logic_vector(7 downto 0) := (others => '0');
        m_axi_gmem1_arsize  : out std_logic_vector(2 downto 0) := (others => '0');
        m_axi_gmem1_arburst : out std_logic_vector(1 downto 0) := (others => '0');
        m_axi_gmem1_arvalid : out std_logic := '0';
        m_axi_gmem1_arready : in  std_logic;
        m_axi_gmem1_rdata   : in  std_logic_vector(C_M_AXI_DATA_WIDTH-1 downto 0) := (others => '0');
        m_axi_gmem1_rresp   : in  std_logic_vector(1 downto 0) := (others => '0');
        m_axi_gmem1_rlast   : in  std_logic := '0';
        m_axi_gmem1_rvalid  : in  std_logic := '0';
        m_axi_gmem1_rready  : out std_logic := '0';

        -- 5) PORTA DE INTERRUPÇÃO
        interrupt : out std_logic
    );

    attribute X_INTERFACE_INFO : string;
    attribute X_INTERFACE_PARAMETER : string;

    attribute X_INTERFACE_INFO of ap_clk : signal is "xilinx.com:signal:clock:1.0 ap_clk CLK";
    attribute X_INTERFACE_PARAMETER of ap_clk : signal is "ASSOCIATED_BUSIF s_axi_control:m_axi_gmem0:m_axi_gmem1, ASSOCIATED_RESET ap_rst_n";
    attribute X_INTERFACE_INFO of ap_rst_n : signal is "xilinx.com:signal:reset:1.0 ap_rst_n RST";
    attribute X_INTERFACE_PARAMETER of ap_rst_n : signal is "POLARITY ACTIVE_LOW";
    attribute X_INTERFACE_INFO of interrupt : signal is "xilinx.com:signal:interrupt:1.0 interrupt INTERRUPT";
    attribute X_INTERFACE_PARAMETER of interrupt : signal is "SENSITIVITY LEVEL_HIGH";

end Cinematica_AXI_IP;

architecture rtl of Cinematica_AXI_IP is

    component Cinematica_HW_Test is
        Port (
            clk        : in  STD_LOGIC;
            reset      : in  STD_LOGIC;
            start      : in  STD_LOGIC;
            theta_flat : in  STD_LOGIC_VECTOR(6*FP_WIDTH - 1 downto 0);
            delta_flat : in  STD_LOGIC_VECTOR(28*FP_WIDTH - 1 downto 0);
            X_out      : out STD_LOGIC_VECTOR(FP_WIDTH - 1 downto 0);
            Y_out      : out STD_LOGIC_VECTOR(FP_WIDTH - 1 downto 0);
            Z_out      : out STD_LOGIC_VECTOR(FP_WIDTH - 1 downto 0);
            done       : out STD_LOGIC
        );
    end component;

    signal core_reset : std_logic;
    signal core_start : std_logic := '0';
    signal core_done  : std_logic;
    signal core_theta : std_logic_vector(191 downto 0) := (others => '0');
    signal core_delta : std_logic_vector(895 downto 0) := (others => '0');
    signal core_x, core_y, core_z : std_logic_vector(31 downto 0);

    signal reg_ctrl      : std_logic_vector(31 downto 0) := (others => '0');
    signal reg_status    : std_logic_vector(31 downto 0) := (others => '0');
    signal reg_ptr_theta : std_logic_vector(31 downto 0) := (others => '0');
    signal reg_ptr_delta : std_logic_vector(31 downto 0) := (others => '0');
    signal reg_ptr_out   : std_logic_vector(31 downto 0) := (others => '0');

    type state_t is (Idle, ReqDelta, ReadDelta, ReqTheta, ReadTheta, CalcStart, CalcWait, ReqWrite, WriteData, WriteResp);
    signal state : state_t := Idle;

    signal cnt_delta : integer range 0 to 27 := 0;
    signal cnt_theta : integer range 0 to 5  := 0;
    signal cnt_write : integer range 0 to 2  := 0;

    -- Sinais síncronos do barramento AXI4-Lite Slave
    signal awready_i  : std_logic := '0';
    signal wready_i   : std_logic := '0';
    signal arready_i  : std_logic := '0';
    signal bvalid_i   : std_logic := '0';
    signal rvalid_i   : std_logic := '0';
    signal aw_en      : std_logic := '1';
    signal rdata_i    : std_logic_vector(31 downto 0) := (others => '0');
    signal axi_awaddr : std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0) := (others => '0');
    signal axi_araddr : std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0) := (others => '0');

    signal irq_en      : std_logic := '0';
    signal interrupt_i : std_logic := '0';

begin

    core_reset <= not ap_rst_n;
    interrupt  <= interrupt_i and irq_en;

    m_axi_gmem0_wstrb <= "1111";
    m_axi_gmem1_wstrb <= "1111";

    U_SEU_CORE : Cinematica_HW_Test
        port map (
            clk        => ap_clk,
            reset      => core_reset,
            start      => core_start,
            theta_flat => core_theta,
            delta_flat => core_delta,
            X_out      => core_x,
            Y_out      => core_y,
            Z_out      => core_z,
            done       => core_done
        );

    -- Saídas AXI4-Lite registradas
    s_axi_control_awready <= awready_i;
    s_axi_control_wready  <= wready_i;
    s_axi_control_arready <= arready_i;
    s_axi_control_bvalid  <= bvalid_i;
    s_axi_control_bresp   <= "00";
    s_axi_control_rvalid  <= rvalid_i;
    s_axi_control_rresp   <= "00";
    s_axi_control_rdata   <= rdata_i;

    process(ap_clk)
        variable widx : integer range 0 to 15;
        variable ridx : integer range 0 to 15;
    begin
        if rising_edge(ap_clk) then
            if ap_rst_n = '0' then
                state               <= Idle;
                core_start          <= '0';
                reg_ctrl            <= (others => '0');
                reg_status          <= (others => '0');
                reg_ptr_theta       <= (others => '0');
                reg_ptr_delta       <= (others => '0');
                reg_ptr_out         <= (others => '0');
                awready_i           <= '0';
                wready_i            <= '0';
                arready_i           <= '0';
                bvalid_i            <= '0';
                rvalid_i            <= '0';
                aw_en               <= '1';
                axi_awaddr          <= (others => '0');
                axi_araddr          <= (others => '0');
                rdata_i             <= (others => '0');
                irq_en              <= '0';
                interrupt_i         <= '0';
                m_axi_gmem0_arvalid <= '0';
                m_axi_gmem0_rready  <= '0';
                m_axi_gmem1_awvalid <= '0';
                m_axi_gmem1_wvalid  <= '0';
                m_axi_gmem1_bready  <= '0';
            else
                core_start <= '0';

                if state = Idle then
                    reg_status(0) <= '0';
                else
                    reg_status(0) <= '1';
                end if;

                ----------------------------------------------------------------
                -- HANDSHAKE DE ESCRITA SÍNCRONO (AXI4-Lite)
                ----------------------------------------------------------------
                if (awready_i = '0' and s_axi_control_awvalid = '1' and s_axi_control_wvalid = '1' and aw_en = '1') then
                    awready_i  <= '1';
                    aw_en      <= '0';
                    axi_awaddr <= s_axi_control_awaddr;
                elsif (s_axi_control_bready = '1' and bvalid_i = '1') then
                    aw_en      <= '1';
                    awready_i  <= '0';
                else
                    awready_i  <= '0';
                end if;

                if (wready_i = '0' and s_axi_control_wvalid = '1' and s_axi_control_awvalid = '1' and aw_en = '1') then
                    wready_i <= '1';
                else
                    wready_i <= '0';
                end if;

                if (awready_i = '1' and s_axi_control_awvalid = '1' and wready_i = '1' and s_axi_control_wvalid = '1' and bvalid_i = '0') then
                    bvalid_i <= '1';
                    widx := to_integer(unsigned(axi_awaddr(5 downto 2)));
                    case widx is
                        when 0 =>
                            reg_ctrl <= s_axi_control_wdata;
                            irq_en   <= s_axi_control_wdata(1);
                        when 1 =>
                            if s_axi_control_wdata(1) = '1' then
                                interrupt_i <= '0';
                            end if;
                        when 2 => reg_ptr_theta <= s_axi_control_wdata;
                        when 3 => reg_ptr_delta <= s_axi_control_wdata;
                        when 4 => reg_ptr_out   <= s_axi_control_wdata;
                        when others => null;
                    end case;
                elsif (s_axi_control_bready = '1' and bvalid_i = '1') then
                    bvalid_i <= '0';
                end if;

                ----------------------------------------------------------------
                -- HANDSHAKE DE LEITURA SÍNCRONO (AXI4-Lite)
                ----------------------------------------------------------------
                if (arready_i = '0' and s_axi_control_arvalid = '1') then
                    arready_i  <= '1';
                    axi_araddr <= s_axi_control_araddr;
                else
                    arready_i  <= '0';
                end if;

                if (arready_i = '1' and s_axi_control_arvalid = '1' and rvalid_i = '0') then
                    rvalid_i <= '1';
                    ridx := to_integer(unsigned(axi_araddr(5 downto 2)));
                    case ridx is
                        when 0 => rdata_i <= reg_ctrl;
                        when 1 =>
                            rdata_i    <= reg_status;
                            rdata_i(1) <= interrupt_i;
                        when 2 => rdata_i <= reg_ptr_theta;
                        when 3 => rdata_i <= reg_ptr_delta;
                        when 4 => rdata_i <= reg_ptr_out;
                        when others => rdata_i <= (others => '0');
                    end case;
                elsif (rvalid_i = '1' and s_axi_control_rready = '1') then
                    rvalid_i <= '0';
                end if;

                ----------------------------------------------------------------
                -- BURST MASTER MACHINE (gmem0 e gmem1 - 32 BITS COMPLETOS)
                ----------------------------------------------------------------
                case state is
                    when Idle =>
                        if reg_ctrl(0) = '1' then
                            reg_ctrl(0) <= '0';
                            cnt_delta   <= 0;
                            state       <= ReqDelta;
                        end if;

                    when ReqDelta =>
                        m_axi_gmem0_araddr  <= reg_ptr_delta;
                        m_axi_gmem0_arlen   <= std_logic_vector(to_unsigned(27, 8));
                        m_axi_gmem0_arsize  <= "010";
                        m_axi_gmem0_arburst <= "01";
                        m_axi_gmem0_arvalid <= '1';
                        if m_axi_gmem0_arready = '1' then
                            m_axi_gmem0_arvalid <= '0';
                            m_axi_gmem0_rready  <= '1';
                            state               <= ReadDelta;
                        end if;

                    when ReadDelta =>
                        if m_axi_gmem0_rvalid = '1' then
                            core_delta(895 - (cnt_delta*32) downto 896 - ((cnt_delta+1)*32)) <= m_axi_gmem0_rdata;
                            if m_axi_gmem0_rlast = '1' then
                                m_axi_gmem0_rready <= '0';
                                cnt_theta          <= 0;
                                state              <= ReqTheta;
                            else
                                cnt_delta <= cnt_delta + 1;
                            end if;
                        end if;

                    when ReqTheta =>
                        m_axi_gmem0_araddr  <= reg_ptr_theta;
                        m_axi_gmem0_arlen   <= std_logic_vector(to_unsigned(5, 8));
                        m_axi_gmem0_arsize  <= "010";
                        m_axi_gmem0_arburst <= "01";
                        m_axi_gmem0_arvalid <= '1';
                        if m_axi_gmem0_arready = '1' then
                            m_axi_gmem0_arvalid <= '0';
                            m_axi_gmem0_rready  <= '1';
                            state               <= ReadTheta;
                        end if;

                    when ReadTheta =>
                        if m_axi_gmem0_rvalid = '1' then
                            core_theta(191 - (cnt_theta*32) downto 192 - ((cnt_theta+1)*32)) <= m_axi_gmem0_rdata;
                            if m_axi_gmem0_rlast = '1' then
                                m_axi_gmem0_rready <= '0';
                                state              <= CalcStart;
                            else
                                cnt_theta <= cnt_theta + 1;
                            end if;
                        end if;

                    when CalcStart =>
                        core_start <= '1';
                        state      <= CalcWait;

                    when CalcWait =>
                        if core_done = '1' then
                            state <= ReqWrite;
                        end if;

                    when ReqWrite =>
                        m_axi_gmem1_awaddr  <= reg_ptr_out;
                        m_axi_gmem1_awlen   <= std_logic_vector(to_unsigned(2, 8));
                        m_axi_gmem1_awsize  <= "010";
                        m_axi_gmem1_awburst <= "01";
                        m_axi_gmem1_awvalid <= '1';
                        if m_axi_gmem1_awready = '1' then
                            m_axi_gmem1_awvalid <= '0';
                            m_axi_gmem1_wvalid  <= '1';
                            cnt_write           <= 0;
                            state               <= WriteData;
                        end if;

                    when WriteData =>
                        case cnt_write is
                            when 0 => m_axi_gmem1_wdata <= core_x; m_axi_gmem1_wlast <= '0';
                            when 1 => m_axi_gmem1_wdata <= core_y; m_axi_gmem1_wlast <= '0';
                            when 2 => m_axi_gmem1_wdata <= core_z; m_axi_gmem1_wlast <= '1';
                            when others => null;
                        end case;

                        if m_axi_gmem1_wready = '1' then
                            if cnt_write = 2 then
                                m_axi_gmem1_wvalid <= '0';
                                m_axi_gmem1_wlast  <= '0';
                                m_axi_gmem1_bready <= '1';
                                state              <= WriteResp;
                            else
                                cnt_write <= cnt_write + 1;
                            end if;
                        end if;

                    when WriteResp =>
                        if m_axi_gmem1_bvalid = '1' then
                            m_axi_gmem1_bready <= '0';
                            interrupt_i        <= '1';
                            state              <= Idle;
                        end if;

                    when others => state <= Idle;
                end case;
            end if;
        end if;
    end process;
end rtl;