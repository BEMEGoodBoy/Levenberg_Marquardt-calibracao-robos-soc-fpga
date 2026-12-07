-------------------------------------------------
-- Company:       GRACO-UnB
-- Engineer:      DANIEL MAURICIO MUÑOZ ARBOLEDA
-- 
-- Create Date:   29-Oct-2026 
-- Design name:   Cordic 
-- Module name:   Cordic - behavioral
-- Description:   Circular Cordic for computing sin/cos
--                using floating-point arithmetics (32-bit IEEE-754)
-------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use work.fpupack.all;

entity cordic_sincos is
	port(reset	:  in std_logic;
	     clk	:  in std_logic;
		 start	:  in std_logic;
		 Ain	:  in std_logic_vector(FP_WIDTH-1 downto 0);
		 sin    : out std_logic_vector(FP_WIDTH-1 downto 0);
		 cos	: out std_logic_vector(FP_WIDTH-1 downto 0);
		 ready  : out std_logic);
end cordic_sincos;

architecture Behavioral of cordic_sincos is

type RAM is array (FP_WIDTH-1 downto 0) of std_logic;
type RRAM is array (0 to 26) of RAM;
constant MEM : RRAM := ("00111111010010010000111111011011", -- 0.78539816
                        "00111110111011010110001100111000", -- 0.46364761
                        "00111110011110101101101110110000", -- 0.24497866
                        "00111101111111101010101011011000", -- 0.12435499
                        "00111101011111111101010101101011", -- 0.06241881
                        "00111100111111111110101010101110", -- 0.03123983
                        "00111100011111111111110101010110", -- 0.01562373
                        "00111011111111111111010101010110", -- 0.00781234
                        "00111011011111111111111010101011", -- 0.00390623
                        "00111010111111111111111111010101", -- 0.00195312
                        "00111010011111111111111111111011", -- 0.000976562
                        "00111001111111111111111111111111", -- 0.000488281
                        "00111001100000000000000000000000", -- 0.000244141
                        "00111001000000000000000000000000", -- 0.000122070
                        "00111000100000000000000000000000", -- 6.10352e-05
                        "00111000000000000000000000000000", -- 3.05176e-05
                        "00110111100000000000000000000000", -- 1.52588e-05
                        "00110111000000000000000000000000", -- 7.62939e-06
                        "00110110100000000000000000000000", -- 3.81470e-06
                        "00110110000000000000000000000000", -- 1.90735e-06
                        "00110101100000000000000000000000", -- 9.53674e-07
                        "00110101000000000000000000000000", -- 4.76837e-07
                        "00110100100000000000000000000000", -- 2.38419e-07
                        "00110100000000000000000000000000", -- 1.19209e-07
                        "00110011100000000000000000000000", -- 5.96046e-08
                        "00110011000000000000000000000000", -- 2.98023e-08
                        "00110010100000000000000000000000");-- 1.49012e-08

component addsubfsm_v6 is
	port (reset      :  in std_logic;
		  clk        :  in std_logic;
		  op         :  in std_logic;
		  op_a       :  in std_logic_vector(FP_WIDTH-1 downto 0);
		  op_b       :  in std_logic_vector(FP_WIDTH-1 downto 0);
		  start_i    :  in std_logic;
		  addsub_out : out std_logic_vector(FP_WIDTH-1 downto 0);
		  ready_as   : out std_logic);
end component;

component multiplierfsm_v2 is
	port (reset     :  in std_logic;
		  clk       :  in std_logic;
		  op_a      :  in std_logic_vector(FP_WIDTH-1 downto 0);
		  op_b      :  in std_logic_vector(FP_WIDTH-1 downto 0);
		  start_i   :  in std_logic;
		  mul_out   : out std_logic_vector(FP_WIDTH-1 downto 0);
		  ready_mul : out std_logic);
end component;

component decFP is
	port (reset :  in std_logic;
		  clk   :  in std_logic;
		  start :  in std_logic;
		  Xin   :  in std_logic_vector(FP_WIDTH-1 downto 0);
		  quad  : out std_logic_vector(1 downto 0);
		  decX  : out std_logic_vector(FP_WIDTH-1 downto 0);
		  ready : out std_logic);
end component;

signal start_as1: std_logic := '0';
signal op_as1 	 : std_logic := '0';
signal opA_as1  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal opB_as1  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal out_as1  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal ready_as1: std_logic := '0';

signal start_as2: std_logic := '0';
signal op_as2 	 : std_logic := '0';
signal opA_as2  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal opB_as2  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal out_as2  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal ready_as2: std_logic := '0';

signal start_as3: std_logic := '0';
signal op_as3 	 : std_logic := '0';
signal opA_as3  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal opB_as3  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal out_as3  : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal ready_as3: std_logic := '0';

signal start_mul1 : std_logic := '0';
signal opA_mul1 : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal opB_mul1 : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal out_mul1 : std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal ready_mul1 : std_logic := '0';

signal start_decX  : std_logic := '0';
signal quad 	  	: std_logic_vector(1 downto 0) := (others=> '0');
signal decX		: std_logic_vector(FP_WIDTH-1 downto 0) := (others=> '0');
signal ready_decX  : std_logic := '0';
signal quadrant    : std_logic_vector(2 downto 0) := "000";
signal ready_cordic: std_logic := '0';

type   t_state is (waiting,cordicmul1,cordicdec1,cordicmul2,cordicrot);
signal state : t_state;

begin

   adsb1: addsubfsm_v6
   port map (reset         => reset,
             clk           => clk,
             op            => op_as1,
             op_a          => opA_as1,
             op_b          => opB_as1,
             start_i       => start_as1,
             addsub_out    => out_as1,
             ready_as      => ready_as1);

   adsb2: addsubfsm_v6
   port map (reset         => reset,
             clk           => clk,
             op            => op_as2,
             op_a          => opA_as2,
             op_b          => opB_as2,
             start_i       => start_as2,
             addsub_out    => out_as2,
             ready_as      => ready_as2);

   adsb3: addsubfsm_v6
   port map (reset         => reset,
             clk           => clk,
             op            => op_as3,
             op_a          => opA_as3,
             op_b          => opB_as3,
             start_i       => start_as3,
             addsub_out    => out_as3,
             ready_as      => ready_as3);

   mul1: multiplierfsm_v2
   port map (reset         => reset,
             clk           => clk,
             op_a          => opA_mul1,
             op_b          => opB_mul1,
             start_i       => start_mul1,
             mul_out       => out_mul1,
             ready_mul     => ready_mul1);

   CdecX1: decFP
   port map(reset  => reset,
            clk    => clk,
   		 start  => start_decX,
   		 Xin	=> out_mul1,
   		 quad	=> quad,
   		 decX	=> decX,
   		 ready 	=> ready_decX);

process(reset,clk)
variable Iter : std_logic_vector(4 downto 0) := "00000";
begin
   if rising_edge(clk) then
       if reset='1' then
           Iter		:= "00000";
           quadrant 	<= "000";

           start_as1  <= '0';
           start_as2  <= '0';
           start_as3  <= '0';
           start_mul1 <= '0';
           start_decX <= '0';

           op_as1   <= '0';
           op_as2   <= '0';
           op_as3   <= '0';

           sin      <= (others => '0');
           cos      <= (others => '0');

           ready    <= '0';
           state    <= waiting;
       else
           case state is 
               when waiting =>
                   start_as1  	<= '0';
                   start_as2  	<= '0';
                   start_as3  	<= '0';
                   start_mul1 	<= '0';
                   start_decX  <= '0';

                   ready   <= '0';
                   quadrant	<= "000";
                   Iter		:= "00000";
                   if start = '1' then
                       opA_mul1 	<= Ain;
                       opB_mul1 	<= s_2dpi;
                       start_mul1 	<= '1';
                       state   	<= cordicmul1;
                   else
                       state <= waiting;
                   end if;

               when cordicmul1 =>
                   Iter	:= "00000";
                   start_mul1 <= '0';
                   ready   <= '0';
                   if ready_mul1 = '1' then
                       start_decX  <= '1';
                       state    	<= cordicdec1;
                   else
                       state <= cordicmul1;
                   end if;

               when cordicdec1 =>
                   Iter	:= "00000";
                   start_decX <= '0';
                   ready   <= '0';
                   if ready_decX = '1' then
                       quadrant 	<= Ain(FP_WIDTH-1) & quad(1 downto 0);
                       opA_mul1  	<= decX;
                       opB_mul1  	<= s_pid2;
                       start_mul1	<= '1';
                       state 		<= cordicmul2;
                   else 
                       state <= cordicdec1;
                   end if;

               when cordicmul2 =>
                   start_mul1 <= '0';
                   ready   <= '0';
                   if ready_mul1 = '1' then
                       op_as1 	<= not Ain(FP_WIDTH-1);
                       opA_as1 	<= P(FP_WIDTH-1 downto 0);
                       opB_as1(FP_WIDTH-1) <= Zero(FP_WIDTH-1);
                       opB_as1(FP_WIDTH-2 DOWNTO FRAC_WIDTH) <= (Zero(FP_WIDTH-2 DOWNTO FRAC_WIDTH) - Iter);
                       opB_as1(FRAC_WIDTH-1  DOWNTO 0) <= Zero(FRAC_WIDTH-1  DOWNTO 0);
                       start_as1 <= '1';

                       op_as2 	<= Ain(FP_WIDTH-1);
                       opA_as2 	<= Zero;
                       opB_as2(FP_WIDTH-1) <= P(FP_WIDTH-1);
                       opB_as2(FP_WIDTH-2 DOWNTO FRAC_WIDTH) <= (P(FP_WIDTH-2 DOWNTO FRAC_WIDTH) - Iter);
                       opB_as2(FRAC_WIDTH-1  DOWNTO 0) <= P(FRAC_WIDTH-1  DOWNTO 0);
                       start_as2 <= '1';

                       op_as3 	<= not Ain(FP_WIDTH-1);
                       opA_as3 	<= out_mul1;
                       opB_as3  <= STD_LOGIC_VECTOR(MEM(conv_integer(Iter)));
                       start_as3 <= '1';

                       state <= cordicrot;
                   else 
                       state <= cordicmul2;
                   end if;

               when cordicrot =>
                   start_as1 <= '0';
                   start_as2 <= '0';
                   start_as3 <= '0';
                   if ready_as1='1' and ready_as2='1' and ready_as3='1' then
                       Iter := Iter+'1';
                       op_as1  <= not out_as3(FP_WIDTH-1);
                       opA_as1 <= out_as1;
                       opB_as1(FP_WIDTH-1) <= out_as2(FP_WIDTH-1);
                       opB_as1(FP_WIDTH-2 DOWNTO FRAC_WIDTH) <= (out_as2(FP_WIDTH-2 DOWNTO FRAC_WIDTH) - Iter);
                       opB_as1(FRAC_WIDTH-1  DOWNTO 0) <= out_as2(FRAC_WIDTH-1  DOWNTO 0);

                       op_as2  <= out_as3(FP_WIDTH-1);
                       opA_as2 <= out_as2;
                       opB_as2(FP_WIDTH-1) <= out_as1(FP_WIDTH-1);
                       opB_as2(FP_WIDTH-2 DOWNTO FRAC_WIDTH) <= (out_as1(FP_WIDTH-2 DOWNTO FRAC_WIDTH) - Iter);
                       opB_as2(FRAC_WIDTH-1 DOWNTO 0) <= out_as1(FRAC_WIDTH-1  DOWNTO 0);

                       op_as3  <= not out_as3(FP_WIDTH-1);
                       opA_as3 <= out_as3;
                       opB_as3 <= STD_LOGIC_VECTOR(MEM(conv_integer(Iter))); --atan;
                       if Iter = MAX_ITER_CORDIC then
                           if Ain(FP_WIDTH-2 DOWNTO FRAC_WIDTH) <= bias_MIN then
                               sin <= Zero;
                               cos <= s_one;
                           else
                               if quadrant = "000" then
                                   sin <= out_as2;
                                   cos <= out_as1;
                               elsif quadrant = "001" then
                                   sin <= out_as1;
                                   cos <= not(out_as2(FP_WIDTH-1)) & out_as2(FP_WIDTH-2 downto 0);
                               elsif quadrant = "010" then
                                   sin <= not(out_as2(FP_WIDTH-1)) & out_as2(FP_WIDTH-2 downto 0);
                                   cos <= not(out_as1(FP_WIDTH-1)) & out_as1(FP_WIDTH-2 downto 0);
                               elsif quadrant = "011" then
                                   sin <= not(out_as1(FP_WIDTH-1)) & out_as1(FP_WIDTH-2 downto 0);
                                   cos <= out_as2;
                               elsif quadrant = "100" then
                                   sin <= out_as2;
                                   cos <= out_as1;
                               elsif quadrant = "101" then
                                   sin <= not(out_as1(FP_WIDTH-1)) & out_as1(FP_WIDTH-2 downto 0);
                                   cos <= out_as2;
                               elsif quadrant = "110" then
                                   sin <= not(out_as2(FP_WIDTH-1)) & out_as2(FP_WIDTH-2 downto 0);
                                   cos <= not(out_as1(FP_WIDTH-1)) & out_as1(FP_WIDTH-2 downto 0);
                               else
                                   sin <= out_as1;
                                   cos <= not(out_as2(FP_WIDTH-1)) & out_as2(FP_WIDTH-2 downto 0);
                               end if;
                           end if;
                           ready <= '1';
                           state <= waiting;
                       else
                           start_as1 <= '1';
                           start_as2 <= '1';
                           start_as3 <= '1';
                           ready <= '0';
                           state <= cordicrot;
                       end if;
                   else
                       state <= cordicrot;
                   end if;

               when others => state <= waiting;
           end case;
       end if;
	end if;
end process;

end Behavioral;