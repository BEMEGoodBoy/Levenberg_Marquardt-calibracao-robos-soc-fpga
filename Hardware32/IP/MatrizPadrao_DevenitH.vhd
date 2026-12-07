library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fpupack.all;
use work.matriz_types_pkg.all;

entity MatrizPadrao_DevenitH is
    Port ( reset   : in  STD_LOGIC;
           clk     : in  STD_LOGIC;
           startHD : in  STD_LOGIC;
           Ent     : in  array_0_3;
           readyHD : out STD_LOGIC;
           doneHD  : out STD_LOGIC;
           Saida   : out array_0_11);
end MatrizPadrao_DevenitH;

architecture Behavioral of MatrizPadrao_DevenitH is

    component multiplierfsm_v2 is
        port (reset : in std_logic; clk : in std_logic;
              op_a, op_b : in std_logic_vector(FP_WIDTH-1 downto 0);
              start_i : in std_logic;
              mul_out : out std_logic_vector(FP_WIDTH-1 downto 0);
              ready_mul : out std_logic);
    end component;

    component cordic_sincos is
        port(reset : in std_logic; clk : in std_logic; start : in std_logic;
             Ain : in std_logic_vector(FP_WIDTH-1 downto 0);
             sin, cos : out std_logic_vector(FP_WIDTH-1 downto 0);
             ready : out std_logic);
    end component;

    type estado_t is (Idle,
                      ConvDeg, ConvDeg_Wait,
                      CordicTh, CordicTh_Wait,
                      CordicAlfa, CordicAlfa_Wait,
                      MulRow1, MulRow1_Wait,
                      MulRow2, MulRow2_Wait,
                      MulTrans, MulTrans_Wait,
                      Done);
    signal estado_atual, proximo_estado : estado_t := Idle;

    signal cordic_start, cordic_ready : STD_LOGIC;
    signal cordic_ain, cordic_sin, cordic_cos : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal start_mul1, ready_mul1, start_mul2, ready_mul2 : STD_LOGIC;
    signal opA_mul1, opB_mul1, out_mul1 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal opA_mul2, opB_mul2, out_mul2 : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);

    signal cT_r, sT_r, cA_r, sA_r : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    signal Th_rad_r, Alfa_rad_r : STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);  -- ângulos já em radianos

    signal Ent_r, Ent_buf : array_0_3;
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

    process(clk, reset)
    begin
        if reset = '1' then
            estado_atual <= Idle;
        elsif rising_edge(clk) then
            estado_atual <= proximo_estado;
        end if;
    end process;

    process(estado_atual, startHD, cordic_ready, ready_mul1, ready_mul2, buf_valid)
    begin
        proximo_estado <= estado_atual;
        cordic_start <= '0';
        start_mul1   <= '0';
        start_mul2   <= '0';
        doneHD       <= '0';
        readyHD      <= '0';

        case estado_atual is

            when Idle =>
                readyHD <= '1';
                if startHD = '1' then
                    proximo_estado <= ConvDeg;
                end if;

            when ConvDeg =>
                start_mul1 <= '1'; start_mul2 <= '1';
                proximo_estado <= ConvDeg_Wait;

            when ConvDeg_Wait =>
                readyHD <= not buf_valid;
                if ready_mul1 = '1' and ready_mul2 = '1' then
                    proximo_estado <= CordicTh;
                end if;

            when CordicTh =>
                cordic_start <= '1';
                proximo_estado <= CordicTh_Wait;

            when CordicTh_Wait =>
                readyHD <= not buf_valid;
                if cordic_ready = '1' then
                    proximo_estado <= CordicAlfa;
                end if;

            when CordicAlfa =>
                cordic_start <= '1';
                proximo_estado <= CordicAlfa_Wait;

            when CordicAlfa_Wait =>
                readyHD <= not buf_valid;
                if cordic_ready = '1' then
                    proximo_estado <= MulRow1;
                end if;

            when MulRow1 =>
                start_mul1 <= '1'; start_mul2 <= '1';
                proximo_estado <= MulRow1_Wait;

            when MulRow1_Wait =>
                readyHD <= not buf_valid;
                if ready_mul1 = '1' and ready_mul2 = '1' then
                    proximo_estado <= MulRow2;
                end if;

            when MulRow2 =>
                start_mul1 <= '1'; start_mul2 <= '1';
                proximo_estado <= MulRow2_Wait;

            when MulRow2_Wait =>
                if ready_mul1 = '1' and ready_mul2 = '1' then
                    proximo_estado <= MulTrans;
                end if;

            when MulTrans =>
                start_mul1 <= '1'; start_mul2 <= '1';
                proximo_estado <= MulTrans_Wait;

            when MulTrans_Wait =>
                if ready_mul1 = '1' and ready_mul2 = '1' then
                    proximo_estado <= Done;
                end if;

            when Done =>
                doneHD <= '1';
                if buf_valid = '1' then
                    proximo_estado <= ConvDeg;
                else
                    proximo_estado <= Idle;
                end if;

        end case;
    end process;

    -- Mux combinacional de operandos por estado
    process(estado_atual, Ent_r, cT_r, sT_r, cA_r, sA_r, Th_rad_r, Alfa_rad_r)
    begin
        cordic_ain <= (others => '0');
        opA_mul1 <= (others => '0'); opB_mul1 <= (others => '0');
        opA_mul2 <= (others => '0'); opB_mul2 <= (others => '0');
        case estado_atual is
            when ConvDeg | ConvDeg_Wait =>
                opA_mul1<=Ent_r(0); opB_mul1<=DEG2RAD;   -- Th * DEG2RAD
                opA_mul2<=Ent_r(1); opB_mul2<=DEG2RAD;   -- alfa * DEG2RAD
            when CordicTh | CordicTh_Wait     => cordic_ain <= Th_rad_r;
            when CordicAlfa | CordicAlfa_Wait => cordic_ain <= Alfa_rad_r;
            when MulRow1 | MulRow1_Wait =>
                opA_mul1<=sT_r; opB_mul1<=cA_r;
                opA_mul2<=sT_r; opB_mul2<=sA_r;
            when MulRow2 | MulRow2_Wait =>
                opA_mul1<=cT_r; opB_mul1<=cA_r;
                opA_mul2<=cT_r; opB_mul2<=sA_r;
            when MulTrans | MulTrans_Wait =>
                opA_mul1<=Ent_r(2); opB_mul1<=cT_r;
                opA_mul2<=Ent_r(2); opB_mul2<=sT_r;
            when others => null;
        end case;
    end process;

    -- Captura registrada dos resultados
    process(clk, reset)
    begin
        if reset = '1' then
            buf_valid <= '0';
        elsif rising_edge(clk) then

            case estado_atual is
                when Idle =>
                    if startHD = '1' then
                        Ent_r <= Ent;
                    end if;

                when ConvDeg_Wait =>
                    if ready_mul1 = '1' then Th_rad_r   <= out_mul1; end if;
                    if ready_mul2 = '1' then Alfa_rad_r <= out_mul2; end if;
                    if startHD = '1' and buf_valid = '0' then
                        Ent_buf <= Ent; buf_valid <= '1';
                    end if;

                when CordicTh_Wait =>
                    if cordic_ready = '1' then
                        cT_r <= cordic_cos;
                        sT_r <= cordic_sin;
                    end if;
                    if startHD = '1' and buf_valid = '0' then
                        Ent_buf <= Ent; buf_valid <= '1';
                    end if;

                when CordicAlfa_Wait =>
                    if cordic_ready = '1' then
                        cA_r <= cordic_cos;
                        sA_r <= cordic_sin;
                    end if;
                    if startHD = '1' and buf_valid = '0' then
                        Ent_buf <= Ent; buf_valid <= '1';
                    end if;

                when MulRow1_Wait =>
                    if ready_mul1 = '1' then
                        Saida_r(1) <= (not out_mul1(FP_WIDTH-1)) & out_mul1(FP_WIDTH-2 downto 0);
                    end if;
                    if ready_mul2 = '1' then
                        Saida_r(2) <= out_mul2;
                    end if;
                    if startHD = '1' and buf_valid = '0' then
                        Ent_buf <= Ent; buf_valid <= '1';
                    end if;

                when MulRow2_Wait =>
                    if ready_mul1 = '1' then
                        Saida_r(5) <= out_mul1;
                    end if;
                    if ready_mul2 = '1' then
                        Saida_r(6) <= (not out_mul2(FP_WIDTH-1)) & out_mul2(FP_WIDTH-2 downto 0);
                    end if;

                when MulTrans_Wait =>
                    if ready_mul1 = '1' then
                        Saida_r(3) <= out_mul1;
                    end if;
                    if ready_mul2 = '1' then
                        Saida_r(7) <= out_mul2;
                    end if;

                when Done =>
                    Saida_r(0)  <= cT_r;
                    Saida_r(4)  <= sT_r;
                    Saida_r(8)  <= (others => '0');
                    Saida_r(9)  <= sA_r;
                    Saida_r(10) <= cA_r;
                    Saida_r(11) <= Ent_r(3);   -- d, não é ângulo, não converte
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