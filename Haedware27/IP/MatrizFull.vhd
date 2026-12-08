library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fpupack.all;
use work.matriz_types_pkg.all;

entity MatrizFull is
    Port ( reset   : in  STD_LOGIC;
           clk     : in  STD_LOGIC;
           startHD : in  STD_LOGIC;
           Ent     : in  array_0_5;
           readyHD : out STD_LOGIC;
           doneHD  : out STD_LOGIC;
           Saida   : out array_0_11);
end MatrizFull;

architecture Behavioral of MatrizFull is

    component multiplierfsm_v2 is
        port (reset : in std_logic; clk : in std_logic;
              op_a, op_b : in std_logic_vector(FP_WIDTH-1 downto 0);
              start_i : in std_logic;
              mul_out : out std_logic_vector(FP_WIDTH-1 downto 0);
              ready_mul : out std_logic);
    end component;

    component addsubfsm_v6 is
        port (reset : in std_logic; clk : in std_logic; op : in std_logic;
              op_a, op_b : in std_logic_vector(FP_WIDTH-1 downto 0);
              start_i : in std_logic;
              addsub_out : out std_logic_vector(FP_WIDTH-1 downto 0);
              ready_as : out std_logic);
    end component;

    component cordic_sincos is
        port(reset : in std_logic; clk : in std_logic; start : in std_logic;
             Ain : in std_logic_vector(FP_WIDTH-1 downto 0);
             sin, cos : out std_logic_vector(FP_WIDTH-1 downto 0);
             ready : out std_logic);
    end component;

    type estado_t is (Idle,
                      ConvDeg1, ConvDeg1_Wait,
                      ConvDeg2, ConvDeg2_Wait,
                      CordicTh, CordicTh_Wait,
                      CordicAlfa, CordicAlfa_Wait,
                      CordicBeta, CordicBeta_Wait,
                      MulStep1, MulStep1_Wait,
                      MulStep2, MulStep2_Wait,
                      MulStep3, MulStep3_Wait,
                      MulStep4, MulStep4_Wait,
                      MulStep5, MulStep5_Wait,
                      MulStep6, MulStep6_Wait,
                      MulStep7, MulStep7_Wait,
                      AddR01, AddR01_Wait,
                      AddR11, AddR11_Wait,
                      AddR02, AddR02_Wait,
                      AddR12, AddR12_Wait,
                      Done);
    signal estado_atual, proximo_estado : estado_t := Idle;

    signal cordic_start, cordic_ready : STD_LOGIC;
    signal cordic_ain, cordic_sin, cordic_cos : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal start_mul1, ready_mul1, start_mul2, ready_mul2 : STD_LOGIC;
    signal opA_mul1, opB_mul1, out_mul1 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal opA_mul2, opB_mul2, out_mul2 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal start_add, ready_add, add_op : STD_LOGIC;
    signal addA, addB, add_out : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal cT_r, sT_r, cA_r, sA_r, cB_r, sB_r : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal Th_rad_r, Alfa_rad_r, Beta_rad_r : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal cTcB_r, sTcB_r, sBsA_r, sBcA_r : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal cBsA_r, cBcA_r, sTcA_r, sTsA_r : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal cTcA_r, cTsA_r : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal cTsBsA_r, sTsBsA_r, cTsBcA_r, sTsBcA_r : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal Ent_r, Ent_buf : array_0_5;
    signal buf_valid : STD_LOGIC := '0';
    signal Saida_r : array_0_11;

begin

    U_CORDIC : cordic_sincos
        port map(reset=>reset, clk=>clk, start=>cordic_start,
                 Ain=>cordic_ain, sin=>cordic_sin, cos=>cordic_cos, ready=>cordic_ready);

    U_MUL1 : multiplierfsm_v2
        port map(reset=>reset, clk=>clk, op_a=>opA_mul1, op_b=>opB_mul1,
                 start_i=>start_mul1, mul_out=>out_mul1, ready_mul=>ready_mul1);

    U_MUL2 : multiplierfsm_v2
        port map(reset=>reset, clk=>clk, op_a=>opA_mul2, op_b=>opB_mul2,
                 start_i=>start_mul2, mul_out=>out_mul2, ready_mul=>ready_mul2);

    U_ADD : addsubfsm_v6
        port map(reset=>reset, clk=>clk, op=>add_op, op_a=>addA, op_b=>addB,
                 start_i=>start_add, addsub_out=>add_out, ready_as=>ready_add);

    process(clk, reset)
    begin
        if reset = '1' then
            estado_atual <= Idle;
        elsif rising_edge(clk) then
            estado_atual <= proximo_estado;
        end if;
    end process;

    process(estado_atual, startHD, cordic_ready, ready_mul1, ready_mul2, ready_add, buf_valid)
    begin
        proximo_estado <= estado_atual;
        cordic_start <= '0'; start_mul1 <= '0'; start_mul2 <= '0'; start_add <= '0';
        add_op <= '0';
        doneHD <= '0'; readyHD <= '0';

        case estado_atual is

            when Idle =>
                readyHD <= '1';
                if startHD = '1' then proximo_estado <= ConvDeg1; end if;

            when ConvDeg1 =>
                start_mul1<='1'; start_mul2<='1'; proximo_estado <= ConvDeg1_Wait;
            when ConvDeg1_Wait =>
                readyHD <= not buf_valid;
                if ready_mul1='1' and ready_mul2='1' then proximo_estado <= ConvDeg2; end if;

            when ConvDeg2 =>
                start_mul1<='1'; proximo_estado <= ConvDeg2_Wait;
            when ConvDeg2_Wait =>
                readyHD <= not buf_valid;
                if ready_mul1='1' then proximo_estado <= CordicTh; end if;

            when CordicTh =>
                cordic_start <= '1'; proximo_estado <= CordicTh_Wait;
            when CordicTh_Wait =>
                readyHD <= not buf_valid;
                if cordic_ready = '1' then proximo_estado <= CordicAlfa; end if;

            when CordicAlfa =>
                cordic_start <= '1'; proximo_estado <= CordicAlfa_Wait;
            when CordicAlfa_Wait =>
                readyHD <= not buf_valid;
                if cordic_ready = '1' then proximo_estado <= CordicBeta; end if;

            when CordicBeta =>
                cordic_start <= '1'; proximo_estado <= CordicBeta_Wait;
            when CordicBeta_Wait =>
                readyHD <= not buf_valid;
                if cordic_ready = '1' then proximo_estado <= MulStep1; end if;

            when MulStep1 =>
                start_mul1<='1'; start_mul2<='1'; proximo_estado <= MulStep1_Wait;
            when MulStep1_Wait =>
                readyHD <= not buf_valid;
                if ready_mul1='1' and ready_mul2='1' then proximo_estado <= MulStep2; end if;

            when MulStep2 =>
                start_mul1<='1'; start_mul2<='1'; proximo_estado <= MulStep2_Wait;
            when MulStep2_Wait =>
                readyHD <= not buf_valid;
                if ready_mul1='1' and ready_mul2='1' then proximo_estado <= MulStep3; end if;

            when MulStep3 =>
                start_mul1<='1'; start_mul2<='1'; proximo_estado <= MulStep3_Wait;
            when MulStep3_Wait =>
                if ready_mul1='1' and ready_mul2='1' then proximo_estado <= MulStep4; end if;

            when MulStep4 =>
                start_mul1<='1'; start_mul2<='1'; proximo_estado <= MulStep4_Wait;
            when MulStep4_Wait =>
                if ready_mul1='1' and ready_mul2='1' then proximo_estado <= MulStep5; end if;

            when MulStep5 =>
                start_mul1<='1'; start_mul2<='1'; proximo_estado <= MulStep5_Wait;
            when MulStep5_Wait =>
                if ready_mul1='1' and ready_mul2='1' then proximo_estado <= MulStep6; end if;

            when MulStep6 =>
                start_mul1<='1'; start_mul2<='1'; proximo_estado <= MulStep6_Wait;
            when MulStep6_Wait =>
                if ready_mul1='1' and ready_mul2='1' then proximo_estado <= MulStep7; end if;

            when MulStep7 =>
                start_mul1<='1'; start_mul2<='1'; proximo_estado <= MulStep7_Wait;
            when MulStep7_Wait =>
                if ready_mul1='1' and ready_mul2='1' then proximo_estado <= AddR01; end if;

            when AddR01 =>
                start_add <= '1'; add_op <= '1'; proximo_estado <= AddR01_Wait;
            when AddR01_Wait =>
                if ready_add = '1' then proximo_estado <= AddR11; end if;

            when AddR11 =>
                start_add <= '1'; add_op <= '0'; proximo_estado <= AddR11_Wait;
            when AddR11_Wait =>
                if ready_add = '1' then proximo_estado <= AddR02; end if;

            when AddR02 =>
                start_add <= '1'; add_op <= '0'; proximo_estado <= AddR02_Wait;
            when AddR02_Wait =>
                if ready_add = '1' then proximo_estado <= AddR12; end if;

            when AddR12 =>
                start_add <= '1'; add_op <= '1'; proximo_estado <= AddR12_Wait;
            when AddR12_Wait =>
                if ready_add = '1' then proximo_estado <= Done; end if;

            when Done =>
                doneHD <= '1';
                if buf_valid = '1' then proximo_estado <= ConvDeg1; else proximo_estado <= Idle; end if;

        end case;
    end process;

    process(estado_atual, Ent_r, cT_r, sT_r, cA_r, sA_r, cB_r, sB_r,
            sBsA_r, sBcA_r, cTsBsA_r, sTcA_r, sTsBsA_r, cTcA_r,
            cTsBcA_r, sTsA_r, sTsBcA_r, cTsA_r,
            Th_rad_r, Alfa_rad_r, Beta_rad_r)
    begin
        cordic_ain <= (others=>'0');
        opA_mul1 <= (others=>'0'); opB_mul1 <= (others=>'0');
        opA_mul2 <= (others=>'0'); opB_mul2 <= (others=>'0');
        addA <= (others=>'0'); addB <= (others=>'0');

        case estado_atual is
            when ConvDeg1 | ConvDeg1_Wait =>
                opA_mul1<=Ent_r(0); opB_mul1<=DEG2RAD;   -- Th
                opA_mul2<=Ent_r(1); opB_mul2<=DEG2RAD;   -- alfa
            when ConvDeg2 | ConvDeg2_Wait =>
                opA_mul1<=Ent_r(2); opB_mul1<=DEG2RAD;   -- beta

            when CordicTh | CordicTh_Wait     => cordic_ain <= Th_rad_r;
            when CordicAlfa | CordicAlfa_Wait => cordic_ain <= Alfa_rad_r;
            when CordicBeta | CordicBeta_Wait => cordic_ain <= Beta_rad_r;

            when MulStep1 | MulStep1_Wait =>
                opA_mul1<=cT_r; opB_mul1<=cB_r;
                opA_mul2<=sT_r; opB_mul2<=cB_r;
            when MulStep2 | MulStep2_Wait =>
                opA_mul1<=sB_r; opB_mul1<=sA_r;
                opA_mul2<=sB_r; opB_mul2<=cA_r;
            when MulStep3 | MulStep3_Wait =>
                opA_mul1<=cB_r; opB_mul1<=sA_r;
                opA_mul2<=cB_r; opB_mul2<=cA_r;
            when MulStep4 | MulStep4_Wait =>
                opA_mul1<=sT_r; opB_mul1<=cA_r;
                opA_mul2<=sT_r; opB_mul2<=sA_r;
            when MulStep5 | MulStep5_Wait =>
                opA_mul1<=cT_r; opB_mul1<=cA_r;
                opA_mul2<=cT_r; opB_mul2<=sA_r;
            when MulStep6 | MulStep6_Wait =>
                opA_mul1<=cT_r; opB_mul1<=sBsA_r;
                opA_mul2<=sT_r; opB_mul2<=sBsA_r;
            when MulStep7 | MulStep7_Wait =>
                opA_mul1<=cT_r; opB_mul1<=sBcA_r;
                opA_mul2<=sT_r; opB_mul2<=sBcA_r;

            when AddR01 | AddR01_Wait => addA <= cTsBsA_r; addB <= sTcA_r;
            when AddR11 | AddR11_Wait => addA <= sTsBsA_r; addB <= cTcA_r;
            when AddR02 | AddR02_Wait => addA <= cTsBcA_r; addB <= sTsA_r;
            when AddR12 | AddR12_Wait => addA <= sTsBcA_r; addB <= cTsA_r;

            when others => null;
        end case;
    end process;

    process(clk, reset)
    begin
        if reset = '1' then
            buf_valid <= '0';
        elsif rising_edge(clk) then

            case estado_atual is
                when Idle =>
                    if startHD = '1' then Ent_r <= Ent; end if;

                when ConvDeg1_Wait =>
                    if ready_mul1='1' then Th_rad_r   <= out_mul1; end if;
                    if ready_mul2='1' then Alfa_rad_r <= out_mul2; end if;
                    if startHD='1' and buf_valid='0' then Ent_buf<=Ent; buf_valid<='1'; end if;

                when ConvDeg2_Wait =>
                    if ready_mul1='1' then Beta_rad_r <= out_mul1; end if;
                    if startHD='1' and buf_valid='0' then Ent_buf<=Ent; buf_valid<='1'; end if;

                when CordicTh_Wait =>
                    if cordic_ready = '1' then cT_r <= cordic_cos; sT_r <= cordic_sin; end if;
                    if startHD='1' and buf_valid='0' then Ent_buf<=Ent; buf_valid<='1'; end if;

                when CordicAlfa_Wait =>
                    if cordic_ready = '1' then cA_r <= cordic_cos; sA_r <= cordic_sin; end if;
                    if startHD='1' and buf_valid='0' then Ent_buf<=Ent; buf_valid<='1'; end if;

                when CordicBeta_Wait =>
                    if cordic_ready = '1' then cB_r <= cordic_cos; sB_r <= cordic_sin; end if;
                    if startHD='1' and buf_valid='0' then Ent_buf<=Ent; buf_valid<='1'; end if;

                when MulStep1_Wait =>
                    if ready_mul1='1' then cTcB_r <= out_mul1; end if;
                    if ready_mul2='1' then sTcB_r <= out_mul2; end if;
                    if startHD='1' and buf_valid='0' then Ent_buf<=Ent; buf_valid<='1'; end if;

                when MulStep2_Wait =>
                    if ready_mul1='1' then sBsA_r <= out_mul1; end if;
                    if ready_mul2='1' then sBcA_r <= out_mul2; end if;

                when MulStep3_Wait =>
                    if ready_mul1='1' then cBsA_r <= out_mul1; end if;
                    if ready_mul2='1' then cBcA_r <= out_mul2; end if;

                when MulStep4_Wait =>
                    if ready_mul1='1' then sTcA_r <= out_mul1; end if;
                    if ready_mul2='1' then sTsA_r <= out_mul2; end if;

                when MulStep5_Wait =>
                    if ready_mul1='1' then cTcA_r <= out_mul1; end if;
                    if ready_mul2='1' then cTsA_r <= out_mul2; end if;

                when MulStep6_Wait =>
                    if ready_mul1='1' then cTsBsA_r <= out_mul1; end if;
                    if ready_mul2='1' then sTsBsA_r <= out_mul2; end if;

                when MulStep7_Wait =>
                    if ready_mul1='1' then cTsBcA_r <= out_mul1; end if;
                    if ready_mul2='1' then sTsBcA_r <= out_mul2; end if;

                when AddR01_Wait =>
                    if ready_add='1' then Saida_r(1) <= add_out; end if;

                when AddR11_Wait =>
                    if ready_add='1' then Saida_r(5) <= add_out; end if;

                when AddR02_Wait =>
                    if ready_add='1' then Saida_r(2) <= add_out; end if;

                when AddR12_Wait =>
                    if ready_add='1' then Saida_r(6) <= add_out; end if;

                when Done =>
                    Saida_r(0)  <= cTcB_r;
                    Saida_r(3)  <= Ent_r(3);   -- 'a' não é ângulo
                    Saida_r(4)  <= sTcB_r;
                    Saida_r(7)  <= Ent_r(4);   -- 'b' não é ângulo
                    Saida_r(8)  <= (not sB_r(FP_WIDTH-1)) & sB_r(FP_WIDTH-2 downto 0);
                    Saida_r(9)  <= cBsA_r;
                    Saida_r(10) <= cBcA_r;
                    Saida_r(11) <= Ent_r(5);   -- 'd' não é ângulo
                    if buf_valid = '1' then
                        Ent_r <= Ent_buf;
                        buf_valid <= '0';
                    end if;

                when others => null;
            end case;
        end if;
    end process;

    Saida <= Saida_r;

end Behavioral;