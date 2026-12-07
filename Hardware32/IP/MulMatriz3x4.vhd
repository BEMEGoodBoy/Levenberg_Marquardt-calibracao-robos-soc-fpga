library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fpupack.all;
use work.matriz_types_pkg.all;

entity MulMatriz3x4 is
    Port ( reset : in STD_LOGIC;
           clk   : in STD_LOGIC;
           start : in STD_LOGIC;
           A     : in array_0_11;
           B     : in array_0_11;
           C     : out array_0_11;
           done  : out STD_LOGIC);
end MulMatriz3x4;

architecture Behavioral of MulMatriz3x4 is

    component multiplierfsm_v2 is
        port (reset : in std_logic; clk : in std_logic; op_a, op_b : in std_logic_vector(FP_WIDTH-1 downto 0); start_i : in std_logic; mul_out : out std_logic_vector(FP_WIDTH-1 downto 0); ready_mul : out std_logic);
    end component;
    component addsubfsm_v6 is
        port (reset : in std_logic; clk : in std_logic; op : in std_logic; op_a, op_b : in std_logic_vector(FP_WIDTH-1 downto 0); start_i : in std_logic; addsub_out : out std_logic_vector(FP_WIDTH-1 downto 0); ready_as : out std_logic);
    end component;

    type state_t is (Idle, Load_Operands, Calc_WaitMuls, Calc_StartAdd1, Calc_WaitAdd1, Calc_StartAdd2, Calc_WaitAdd2, Calc_StartAdd3, Calc_WaitAdd3, NextElement, Finalize);
    signal estado, prox_estado : state_t := Idle;

    signal elem_idx : integer range 0 to 11 := 0;
    signal start_muls, rdy_m0, rdy_m1, rdy_m2 : STD_LOGIC;
    signal start_add, rdy_add : STD_LOGIC;
    signal out_m0, out_m1, out_m2, out_add : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal res_M0, res_M1, res_M2, res_A0 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal C_int : array_0_11;

    signal opA_m0_mux, opB_m0_mux, opA_m1_mux, opB_m1_mux, opA_m2_mux, opB_m2_mux : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal opA_add_mux, opB_add_mux : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal is_trans : STD_LOGIC;
    signal val_trans : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

begin

    U_M0 : multiplierfsm_v2 port map(reset=>reset, clk=>clk, op_a=>opA_m0_mux, op_b=>opB_m0_mux, start_i=>start_muls, mul_out=>out_m0, ready_mul=>rdy_m0);
    U_M1 : multiplierfsm_v2 port map(reset=>reset, clk=>clk, op_a=>opA_m1_mux, op_b=>opB_m1_mux, start_i=>start_muls, mul_out=>out_m1, ready_mul=>rdy_m1);
    U_M2 : multiplierfsm_v2 port map(reset=>reset, clk=>clk, op_a=>opA_m2_mux, op_b=>opB_m2_mux, start_i=>start_muls, mul_out=>out_m2, ready_mul=>rdy_m2);
    U_ADD : addsubfsm_v6    port map(reset=>reset, clk=>clk, op=>'0', op_a=>opA_add_mux, op_b=>opB_add_mux, start_i=>start_add, addsub_out=>out_add, ready_as=>rdy_add);

    process(elem_idx, A, B)
    begin
        is_trans <= '0'; val_trans <= (others => '0');
        case elem_idx is
            when 0 =>  opA_m0_mux<=A(0); opB_m0_mux<=B(0); opA_m1_mux<=A(1); opB_m1_mux<=B(4); opA_m2_mux<=A(2); opB_m2_mux<=B(8);
            when 1 =>  opA_m0_mux<=A(0); opB_m0_mux<=B(1); opA_m1_mux<=A(1); opB_m1_mux<=B(5); opA_m2_mux<=A(2); opB_m2_mux<=B(9);
            when 2 =>  opA_m0_mux<=A(0); opB_m0_mux<=B(2); opA_m1_mux<=A(1); opB_m1_mux<=B(6); opA_m2_mux<=A(2); opB_m2_mux<=B(10);
            when 3 =>  opA_m0_mux<=A(0); opB_m0_mux<=B(3); opA_m1_mux<=A(1); opB_m1_mux<=B(7); opA_m2_mux<=A(2); opB_m2_mux<=B(11); is_trans<='1'; val_trans<=A(3);
            when 4 =>  opA_m0_mux<=A(4); opB_m0_mux<=B(0); opA_m1_mux<=A(5); opB_m1_mux<=B(4); opA_m2_mux<=A(6); opB_m2_mux<=B(8);
            when 5 =>  opA_m0_mux<=A(4); opB_m0_mux<=B(1); opA_m1_mux<=A(5); opB_m1_mux<=B(5); opA_m2_mux<=A(6); opB_m2_mux<=B(9);
            when 6 =>  opA_m0_mux<=A(4); opB_m0_mux<=B(2); opA_m1_mux<=A(5); opB_m1_mux<=B(6); opA_m2_mux<=A(6); opB_m2_mux<=B(10);
            when 7 =>  opA_m0_mux<=A(4); opB_m0_mux<=B(3); opA_m1_mux<=A(5); opB_m1_mux<=B(7); opA_m2_mux<=A(6); opB_m2_mux<=B(11); is_trans<='1'; val_trans<=A(7);
            when 8 =>  opA_m0_mux<=A(8); opB_m0_mux<=B(0); opA_m1_mux<=A(9); opB_m1_mux<=B(4); opA_m2_mux<=A(10);opB_m2_mux<=B(8);
            when 9 =>  opA_m0_mux<=A(8); opB_m0_mux<=B(1); opA_m1_mux<=A(9); opB_m1_mux<=B(5); opA_m2_mux<=A(10);opB_m2_mux<=B(9);
            when 10 => opA_m0_mux<=A(8); opB_m0_mux<=B(2); opA_m1_mux<=A(9); opB_m1_mux<=B(6); opA_m2_mux<=A(10);opB_m2_mux<=B(10);
            when 11 => opA_m0_mux<=A(8); opB_m0_mux<=B(3); opA_m1_mux<=A(9); opB_m1_mux<=B(7); opA_m2_mux<=A(10);opB_m2_mux<=B(11); is_trans<='1'; val_trans<=A(11);
        end case;
    end process;

    process(estado, res_M0, res_M1, res_M2, res_A0, val_trans)
    begin
        opA_add_mux <= (others=>'0'); opB_add_mux <= (others=>'0');
        case estado is
            when Calc_StartAdd1 | Calc_WaitAdd1 => opA_add_mux <= res_M0; opB_add_mux <= res_M1;
            when Calc_StartAdd2 | Calc_WaitAdd2 => opA_add_mux <= res_A0; opB_add_mux <= res_M2;
            when Calc_StartAdd3 | Calc_WaitAdd3 => opA_add_mux <= res_A0; opB_add_mux <= val_trans;
            when others => null;
        end case;
    end process;

    process(clk, reset)
    begin
        if reset = '1' then
            estado <= Idle; elem_idx <= 0;
        elsif rising_edge(clk) then
            estado <= prox_estado;
            if estado = Idle and start = '1' then elem_idx <= 0; end if;
            if estado = Calc_WaitMuls and rdy_m0='1' and rdy_m1='1' and rdy_m2='1' then
                res_M0 <= out_m0; res_M1 <= out_m1; res_M2 <= out_m2;
            end if;
            if estado = Calc_WaitAdd1 and rdy_add='1' then res_A0 <= out_add; end if;
            if estado = Calc_WaitAdd2 and rdy_add='1' then
                res_A0 <= out_add;
                if is_trans = '0' then C_int(elem_idx) <= out_add; end if;
            end if;
            if estado = Calc_WaitAdd3 and rdy_add='1' then C_int(elem_idx) <= out_add; end if;
            if estado = NextElement and elem_idx < 11 then elem_idx <= elem_idx + 1; end if;
        end if;
    end process;

    process(estado, start, rdy_m0, rdy_m1, rdy_m2, rdy_add, elem_idx, is_trans)
    begin
        prox_estado <= estado; start_muls <= '0'; start_add <= '0'; done <= '0';
        case estado is
            when Idle =>           if start = '1' then prox_estado <= Load_Operands; end if;
            when Load_Operands =>  start_muls <= '1'; prox_estado <= Calc_WaitMuls;
            when Calc_WaitMuls =>  if rdy_m0='1' and rdy_m1='1' and rdy_m2='1' then prox_estado <= Calc_StartAdd1; end if;
            when Calc_StartAdd1 => start_add <= '1'; prox_estado <= Calc_WaitAdd1;
            when Calc_WaitAdd1 =>  if rdy_add = '1' then prox_estado <= Calc_StartAdd2; end if;
            when Calc_StartAdd2 => start_add <= '1'; prox_estado <= Calc_WaitAdd2;
            when Calc_WaitAdd2 =>  if rdy_add = '1' then
                                       if is_trans = '1' then prox_estado <= Calc_StartAdd3;
                                       else prox_estado <= NextElement; end if;
                                   end if;
            when Calc_StartAdd3 => start_add <= '1'; prox_estado <= Calc_WaitAdd3;
            when Calc_WaitAdd3 =>  if rdy_add = '1' then prox_estado <= NextElement; end if;
            when NextElement =>    if elem_idx = 11 then prox_estado <= Finalize; else prox_estado <= Load_Operands; end if;
            when Finalize =>       done <= '1'; prox_estado <= Idle;
        end case;
    end process;
    
    C <= C_int;
end Behavioral;