library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fpupack.all;
use work.matriz_types_pkg.all;

entity CinematicaDireta_Top is
    Port ( reset : in STD_LOGIC;
           clk   : in STD_LOGIC;
           start : in STD_LOGIC;
           theta : in array_0_5;
           delta : in array_0_27;
           X     : out STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
           Y     : out STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
           Z     : out STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
           done  : out STD_LOGIC);
end CinematicaDireta_Top;

architecture Behavioral of CinematicaDireta_Top is

    component GeraMatrizes is
        Port ( reset : in STD_LOGIC; clk : in STD_LOGIC; start : in STD_LOGIC; theta : in array_0_5; delta : in array_0_27; A_out : out array_A_9; done : out STD_LOGIC);
    end component;

    component MulMatriz3x4 is
        Port ( reset : in STD_LOGIC; clk : in STD_LOGIC; start : in STD_LOGIC; A : in array_0_11; B : in array_0_11; C : out array_0_11; done : out STD_LOGIC);
    end component;

    type state_t is (Idle, CallGera, WaitGera, CallMult, WaitMult, NextMult, Finalize);
    signal estado, prox_estado : state_t := Idle;

    signal start_gera, done_gera : STD_LOGIC;
    signal A_regs : array_A_9;
    
    signal start_mul, done_mul : STD_LOGIC;
    signal mul_A, mul_B, mul_C : array_0_11;
    signal T_acc : array_0_11;
    
    -- Limitado agora de 1 a 7 (Matriz 8 foi absorvida)
    signal mat_idx : integer range 1 to 7 := 1; 
    
    signal done_int : STD_LOGIC := '0';

begin

    U_GERA : GeraMatrizes port map(reset=>reset, clk=>clk, start=>start_gera, theta=>theta, delta=>delta, A_out=>A_regs, done=>done_gera);
    U_MUL_MAT : MulMatriz3x4 port map(reset=>reset, clk=>clk, start=>start_mul, A=>mul_A, B=>mul_B, C=>mul_C, done=>done_mul);

    mul_A <= T_acc; 
    mul_B <= A_regs(mat_idx);

    process(clk, reset)
    begin
        if reset = '1' then
            estado <= Idle; mat_idx <= 1; done_int <= '0';
            X <= (others => '0'); Y <= (others => '0'); Z <= (others => '0');
        elsif rising_edge(clk) then
            estado <= prox_estado;
            
            if done_int = '1' then done_int <= '0'; end if;

            if estado = WaitGera and done_gera = '1' then
                T_acc <= A_regs(0); mat_idx <= 1;
            end if;

            if estado = WaitMult and done_mul = '1' then
                T_acc <= mul_C; 
            end if;

            if estado = NextMult then
                mat_idx <= mat_idx + 1;
            end if;

            if estado = Finalize then
                X <= T_acc(3);
                Y <= T_acc(7);
                Z <= T_acc(11);
                done_int <= '1';
            end if;
        end if;
    end process;

    process(estado, start, done_gera, done_mul, mat_idx)
    begin
        prox_estado <= estado; start_gera <= '0'; start_mul <= '0'; 

        case estado is
            when Idle =>      if start = '1' then prox_estado <= CallGera; end if;
            when CallGera =>  start_gera <= '1'; prox_estado <= WaitGera;
            when WaitGera =>  if done_gera = '1' then prox_estado <= CallMult; end if;
            when CallMult =>  start_mul <= '1'; prox_estado <= WaitMult;
            when WaitMult =>  if done_mul = '1' then
                                  -- Parada agora acontece ao concluir a Matriz 7 (A7+A8)
                                  if mat_idx = 7 then prox_estado <= Finalize; 
                                  else prox_estado <= NextMult; end if;
                              end if;
            when NextMult =>  prox_estado <= CallMult;
            when Finalize =>  prox_estado <= Idle;
        end case;
    end process;
    
    done <= done_int;
end Behavioral;