library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fpupack.all;
use work.matriz_types_pkg.all;

entity GeraMatrizes is
    Port ( reset : in  STD_LOGIC;
           clk   : in  STD_LOGIC;
           start : in  STD_LOGIC;
           theta : in  array_0_5;
           delta : in  array_0_27;
           A_out : out array_A_9;
           done  : out STD_LOGIC);
end GeraMatrizes;

architecture Behavioral of GeraMatrizes is

    component MatrizFull is
        Port ( reset : in STD_LOGIC; clk : in STD_LOGIC; startHD : in STD_LOGIC; Ent : in array_0_5; readyHD : out STD_LOGIC; doneHD : out STD_LOGIC; Saida : out array_0_11);
    end component;
    component MatrizPadrao_DevenitH is
        Port ( reset : in STD_LOGIC; clk : in STD_LOGIC; startHD : in STD_LOGIC; Ent : in array_0_3; readyHD : out STD_LOGIC; doneHD : out STD_LOGIC; Saida : out array_0_11);
    end component;
    component MatrizHayati is
        Port ( reset : in STD_LOGIC; clk : in STD_LOGIC; startHD : in STD_LOGIC; Ent : in array_0_3; readyHD : out STD_LOGIC; doneHD : out STD_LOGIC; Saida : out array_0_11);
    end component;
    component addsubfsm_v6 is
        port (reset : in std_logic; clk : in std_logic; op : in std_logic; op_a, op_b : in std_logic_vector(FP_WIDTH-1 downto 0); start_i : in std_logic; addsub_out : out std_logic_vector(FP_WIDTH-1 downto 0); ready_as : out std_logic);
    end component;

    -- Constantes em formato IEEE-754 Single Precision (32 bits: EW=8, FW=23)
    constant C_90   : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "01000010101101000000000000000000"; --   90.0
    constant C_M90  : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "11000010101101000000000000000000"; --  -90.0
    constant C_180  : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "01000011001101000000000000000000"; --  180.0

    constant C_150  : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "01000011000101100000000000000000"; --  150.0
    constant C_250  : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "01000011011110100000000000000000"; --  250.0
    constant C_75   : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "01000010100101100000000000000000"; --   75.0
    constant C_M290 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "11000011100100010000000000000000"; -- -290.0
    constant C_M80  : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "11000010101000000000000000000000"; --  -80.0

    constant C_UM   : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "00111111100000000000000000000000"; --    1.0
    constant C_M_UM : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "10111111100000000000000000000000"; --   -1.0
    constant C_ZERO : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := (others => '0');

    constant C_A7_T0 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "00111101101010001110101010101000"; --  0.082479
    constant C_A7_T1 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "10111110100000001010010000000000"; -- -0.251255
    constant C_A7_T2 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0) := "01000011000011101100000110000000"; -- 142.757 

    type estado_t is (
        Idle, CallA0, WaitA0, StoreA0,
        AddA1_alfa, WaitAddA1_alfa, AddA1_a, WaitAddA1_a, CallA1, WaitA1, StoreA1,
        AddA2_Th, WaitAddA2_Th, AddA2_alfa, WaitAddA2_alfa, AddA2_a, WaitAddA2_a, CallA2, WaitA2, StoreA2,
        AddA3_Th, WaitAddA3_Th, AddA3_alfa, WaitAddA3_alfa, AddA3_a, WaitAddA3_a, CallA3, WaitA3, StoreA3,
        AddA4_Th, WaitAddA4_Th, AddA4_alfa, WaitAddA4_alfa, AddA4_d, WaitAddA4_d, CallA4, WaitA4, StoreA4,
        AddA5_Th, WaitAddA5_Th, AddA5_alfa, WaitAddA5_alfa, CallA5, WaitA5, StoreA5,
        AddA6_alfa, WaitAddA6_alfa, AddA6_d, WaitAddA6_d, CallA6, WaitA6, StoreA6,
        AddA7_d, WaitAddA7_d, ConstA7, Pronto
    );
    signal estado_atual, proximo_estado : estado_t := Idle;

    signal start_full, done_full : STD_LOGIC;
    signal start_std,  done_std  : STD_LOGIC;
    signal start_hay,  done_hay  : STD_LOGIC;
    signal Ent_full : array_0_5;
    signal Ent_std  : array_0_3;
    signal calib_reg : array_0_3;
    signal Saida_full, Saida_std, Saida_hay : array_0_11;
    signal add_a, add_b, add_out : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal add_op, add_start, add_ready : STD_LOGIC;
    signal A_regs : array_A_9;
    
    signal reg_A7_Z : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

begin

    U_FULL : MatrizFull port map(reset=>reset, clk=>clk, startHD=>start_full, Ent=>Ent_full, readyHD=>open, doneHD=>done_full, Saida=>Saida_full);
    U_STD  : MatrizPadrao_DevenitH port map(reset=>reset, clk=>clk, startHD=>start_std, Ent=>Ent_std, readyHD=>open, doneHD=>done_std, Saida=>Saida_std);
    U_HAY  : MatrizHayati port map(reset=>reset, clk=>clk, startHD=>start_hay, Ent=>Ent_std, readyHD=>open, doneHD=>done_hay, Saida=>Saida_hay);
    U_ADD  : addsubfsm_v6 port map(reset=>reset, clk=>clk, op=>add_op, op_a=>add_a, op_b=>add_b, start_i=>add_start, addsub_out=>add_out, ready_as=>add_ready);

    process(clk, reset)
    begin
        if reset = '1' then estado_atual <= Idle;
        elsif rising_edge(clk) then estado_atual <= proximo_estado; end if;
    end process;

    process(estado_atual, start, done_full, done_std, done_hay, add_ready)
    begin
        proximo_estado <= estado_atual; start_full <= '0'; start_std <= '0'; start_hay <= '0'; add_start <= '0'; done <= '0';
        case estado_atual is
            when Idle => if start = '1' then proximo_estado <= CallA0; end if;
            when CallA0 => start_full <= '1'; proximo_estado <= WaitA0;
            when WaitA0 => if done_full = '1' then proximo_estado <= StoreA0; end if;
            when StoreA0 => proximo_estado <= AddA1_alfa;
            when AddA1_alfa => add_start <= '1'; proximo_estado <= WaitAddA1_alfa;
            when WaitAddA1_alfa => if add_ready = '1' then proximo_estado <= AddA1_a; end if;
            when AddA1_a => add_start <= '1'; proximo_estado <= WaitAddA1_a;
            when WaitAddA1_a => if add_ready = '1' then proximo_estado <= CallA1; end if;
            when CallA1 => start_std <= '1'; proximo_estado <= WaitA1;
            when WaitA1 => if done_std = '1' then proximo_estado <= StoreA1; end if;
            when StoreA1 => proximo_estado <= AddA2_Th;
            when AddA2_Th => add_start <= '1'; proximo_estado <= WaitAddA2_Th;
            when WaitAddA2_Th => if add_ready = '1' then proximo_estado <= AddA2_alfa; end if;
            when AddA2_alfa => add_start <= '1'; proximo_estado <= WaitAddA2_alfa;
            when WaitAddA2_alfa => if add_ready = '1' then proximo_estado <= AddA2_a; end if;
            when AddA2_a => add_start <= '1'; proximo_estado <= WaitAddA2_a;
            when WaitAddA2_a => if add_ready = '1' then proximo_estado <= CallA2; end if;
            when CallA2 => start_hay <= '1'; proximo_estado <= WaitA2;
            when WaitA2 => if done_hay = '1' then proximo_estado <= StoreA2; end if;
            when StoreA2 => proximo_estado <= AddA3_Th;
            when AddA3_Th => add_start <= '1'; proximo_estado <= WaitAddA3_Th;
            when WaitAddA3_Th => if add_ready = '1' then proximo_estado <= AddA3_alfa; end if;
            when AddA3_alfa => add_start <= '1'; proximo_estado <= WaitAddA3_alfa;
            when WaitAddA3_alfa => if add_ready = '1' then proximo_estado <= AddA3_a; end if;
            when AddA3_a => add_start <= '1'; proximo_estado <= WaitAddA3_a;
            when WaitAddA3_a => if add_ready = '1' then proximo_estado <= CallA3; end if;
            when CallA3 => start_std <= '1'; proximo_estado <= WaitA3;
            when WaitA3 => if done_std = '1' then proximo_estado <= StoreA3; end if;
            when StoreA3 => proximo_estado <= AddA4_Th;
            when AddA4_Th => add_start <= '1'; proximo_estado <= WaitAddA4_Th;
            when WaitAddA4_Th => if add_ready = '1' then proximo_estado <= AddA4_alfa; end if;
            when AddA4_alfa => add_start <= '1'; proximo_estado <= WaitAddA4_alfa;
            when WaitAddA4_alfa => if add_ready = '1' then proximo_estado <= AddA4_d; end if;
            when AddA4_d => add_start <= '1'; proximo_estado <= WaitAddA4_d;
            when WaitAddA4_d => if add_ready = '1' then proximo_estado <= CallA4; end if;
            when CallA4 => start_std <= '1'; proximo_estado <= WaitA4;
            when WaitA4 => if done_std = '1' then proximo_estado <= StoreA4; end if;
            when StoreA4 => proximo_estado <= AddA5_Th;
            when AddA5_Th => add_start <= '1'; proximo_estado <= WaitAddA5_Th;
            when WaitAddA5_Th => if add_ready = '1' then proximo_estado <= AddA5_alfa; end if;
            when AddA5_alfa => add_start <= '1'; proximo_estado <= WaitAddA5_alfa;
            when WaitAddA5_alfa => if add_ready = '1' then proximo_estado <= CallA5; end if;
            when CallA5 => start_std <= '1'; proximo_estado <= WaitA5;
            when WaitA5 => if done_std = '1' then proximo_estado <= StoreA5; end if;
            when StoreA5 => proximo_estado <= AddA6_alfa;
            when AddA6_alfa => add_start <= '1'; proximo_estado <= WaitAddA6_alfa;
            when WaitAddA6_alfa => if add_ready = '1' then proximo_estado <= AddA6_d; end if;
            when AddA6_d => add_start <= '1'; proximo_estado <= WaitAddA6_d;
            when WaitAddA6_d => if add_ready = '1' then proximo_estado <= CallA6; end if;
            when CallA6 => start_std <= '1'; proximo_estado <= WaitA6;
            when WaitA6 => if done_std = '1' then proximo_estado <= StoreA6; end if;
            
            when StoreA6 => proximo_estado <= AddA7_d;
            when AddA7_d => add_start <= '1'; proximo_estado <= WaitAddA7_d;
            when WaitAddA7_d => if add_ready = '1' then proximo_estado <= ConstA7; end if;
            when ConstA7 => proximo_estado <= Pronto;
            when Pronto => done <= '1'; proximo_estado <= Idle;
        end case;
    end process;

    process(estado_atual, theta, delta, calib_reg)
    begin
        add_a <= (others=>'0'); add_b <= (others=>'0'); add_op <= '0';
        Ent_full <= (others=>(others=>'0')); Ent_std <= (others=>(others=>'0'));
        case estado_atual is
            when CallA0 | WaitA0 =>
                Ent_full(0)<=delta(0); Ent_full(1)<=delta(1); Ent_full(2)<=delta(2);
                Ent_full(3)<=delta(3); Ent_full(4)<=delta(4); Ent_full(5)<=delta(5);
            when AddA1_alfa | WaitAddA1_alfa => add_a <= C_M90; add_b <= delta(7);
            when AddA1_a    | WaitAddA1_a    => add_a <= C_150; add_b <= delta(6);
            when CallA1 | WaitA1 => Ent_std(0) <= theta(0); Ent_std(1) <= calib_reg(1); Ent_std(2) <= calib_reg(2); Ent_std(3) <= C_ZERO;
            when AddA2_Th   | WaitAddA2_Th   => add_a <= theta(1); add_b <= delta(8);
            when AddA2_alfa | WaitAddA2_alfa => add_a <= C_180;    add_b <= delta(10);
            when AddA2_a    | WaitAddA2_a    => add_a <= C_250;    add_b <= delta(9);
            when CallA2 | WaitA2 => Ent_std(0) <= calib_reg(0); Ent_std(1) <= calib_reg(1); Ent_std(2) <= delta(11); Ent_std(3) <= calib_reg(3);
            when AddA3_Th   | WaitAddA3_Th   => add_a <= theta(2); add_b <= delta(12);
            when AddA3_alfa | WaitAddA3_alfa => add_a <= C_M90;    add_b <= delta(15);
            when AddA3_a    | WaitAddA3_a    => add_a <= C_75;     add_b <= delta(14);
            when CallA3 | WaitA3 => Ent_std(0) <= calib_reg(0); Ent_std(1) <= calib_reg(1); Ent_std(2) <= calib_reg(2); Ent_std(3) <= delta(13);
            when AddA4_Th   | WaitAddA4_Th   => add_a <= theta(3); add_b <= delta(16);
            when AddA4_alfa | WaitAddA4_alfa => add_a <= C_90;     add_b <= delta(19);
            when AddA4_d    | WaitAddA4_d    => add_a <= C_M290;   add_b <= delta(17);
            when CallA4 | WaitA4 => Ent_std(0) <= calib_reg(0); Ent_std(1) <= calib_reg(1); Ent_std(2) <= delta(18); Ent_std(3) <= calib_reg(3);
            when AddA5_Th   | WaitAddA5_Th   => add_a <= theta(4); add_b <= delta(20);
            when AddA5_alfa | WaitAddA5_alfa => add_a <= C_M90;    add_b <= delta(23);
            when CallA5 | WaitA5 => Ent_std(0) <= calib_reg(0); Ent_std(1) <= calib_reg(1); Ent_std(2) <= delta(22); Ent_std(3) <= delta(21);
            when AddA6_alfa | WaitAddA6_alfa => add_a <= C_180;    add_b <= delta(26);
            when AddA6_d    | WaitAddA6_d    => add_a <= C_M80;    add_b <= delta(24);
            when CallA6 | WaitA6 => Ent_std(0) <= theta(5); Ent_std(1) <= calib_reg(1); Ent_std(2) <= delta(25); Ent_std(3) <= calib_reg(3);
            
            when AddA7_d | WaitAddA7_d => add_a <= C_A7_T2; add_b <= delta(27);
            
            when others => null;
        end case;
    end process;

    process(clk)
    begin
        if rising_edge(clk) then
            if estado_atual = WaitAddA1_alfa and add_ready='1' then calib_reg(1) <= add_out; end if;
            if estado_atual = WaitAddA1_a    and add_ready='1' then calib_reg(2) <= add_out; end if;
            if estado_atual = WaitAddA2_Th   and add_ready='1' then calib_reg(0) <= add_out; end if;
            if estado_atual = WaitAddA2_alfa and add_ready='1' then calib_reg(1) <= add_out; end if;
            if estado_atual = WaitAddA2_a    and add_ready='1' then calib_reg(3) <= add_out; end if;
            if estado_atual = WaitAddA3_Th   and add_ready='1' then calib_reg(0) <= add_out; end if;
            if estado_atual = WaitAddA3_alfa and add_ready='1' then calib_reg(1) <= add_out; end if;
            if estado_atual = WaitAddA3_a    and add_ready='1' then calib_reg(2) <= add_out; end if;
            if estado_atual = WaitAddA4_Th   and add_ready='1' then calib_reg(0) <= add_out; end if;
            if estado_atual = WaitAddA4_alfa and add_ready='1' then calib_reg(1) <= add_out; end if;
            if estado_atual = WaitAddA4_d    and add_ready='1' then calib_reg(3) <= add_out; end if;
            if estado_atual = WaitAddA5_Th   and add_ready='1' then calib_reg(0) <= add_out; end if;
            if estado_atual = WaitAddA5_alfa and add_ready='1' then calib_reg(1) <= add_out; end if;
            if estado_atual = WaitAddA6_alfa and add_ready='1' then calib_reg(1) <= add_out; end if;
            if estado_atual = WaitAddA6_d    and add_ready='1' then calib_reg(3) <= add_out; end if;
            
            if estado_atual = WaitAddA7_d    and add_ready='1' then reg_A7_Z <= add_out; end if;

            if estado_atual = StoreA0 then A_regs(0) <= Saida_full; end if;
            if estado_atual = StoreA1 then A_regs(1) <= Saida_std; end if;
            if estado_atual = StoreA2 then A_regs(2) <= Saida_hay; end if;
            if estado_atual = StoreA3 then A_regs(3) <= Saida_std; end if;
            if estado_atual = StoreA4 then A_regs(4) <= Saida_std; end if;
            if estado_atual = StoreA5 then A_regs(5) <= Saida_std; end if;
            if estado_atual = StoreA6 then A_regs(6) <= Saida_std; end if;

            if estado_atual = ConstA7 then
                A_regs(7) <= ( C_ZERO, C_UM, C_ZERO, C_A7_T0, C_M_UM, C_ZERO, C_ZERO, C_A7_T1, C_ZERO, C_ZERO, C_UM, reg_A7_Z );
            end if;
        end if;
    end process;
    A_out <= A_regs;
end Behavioral;