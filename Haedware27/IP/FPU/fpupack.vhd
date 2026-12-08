-------------------------------------------------
-- Company:       GRACO-UnB
-- Engineer:      DANIEL MAURICIO MUÑOZ ARBOLEDA
-- 
-- Create Date:   29-Oct-2026 
-- Design name:   FPUs
-- Module name:   fpupack
-- Description:   This package defines types, subtypes and constants (27-bit FP: 1+8+18)
-- Automatically generated / adapted for 27-bit
-------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

package fpupack is

constant FRAC_WIDTH : integer := 18;
constant EXP_WIDTH  : integer := 8;
constant FP_WIDTH   : integer := FRAC_WIDTH+EXP_WIDTH+1; -- 27 bits

constant bias     : std_logic_vector(EXP_WIDTH-1 downto 0) := "01111111"; -- 127
constant int_bias : integer := 127;
constant int_alin : integer := 255;
constant EXP_DF   : std_logic_vector(EXP_WIDTH-1 downto 0) := "10000010";
constant bias_MAX : std_logic_vector(EXP_WIDTH-1 downto 0) := "10000110";
constant bias_MIN : std_logic_vector(EXP_WIDTH-1 downto 0) := "01110101";
constant EXP_ONE  : std_logic_vector(EXP_WIDTH-1 downto 0) := (others => '1');
constant EXP_INF  : std_logic_vector(EXP_WIDTH-1 downto 0) := "11111111";

constant s_one     : std_logic_vector(FP_WIDTH-1 downto 0) := "001111111000000000000000000"; --  1.0
constant s_ten     : std_logic_vector(FP_WIDTH-1 downto 0) := "010000010010000000000000000"; -- 10.0
constant s_twn     : std_logic_vector(FP_WIDTH-1 downto 0) := "010000011010000000000000000"; -- 20.0
constant s_hundred : std_logic_vector(FP_WIDTH-1 downto 0) := "010000101100100000000000000"; -- 100.0
constant s_pi      : std_logic_vector(FP_WIDTH-1 downto 0) := "010000000100100100001111111"; -- pi
constant s_3pi2    : std_logic_vector(FP_WIDTH-1 downto 0) := "010000001001011011001011111"; -- 3*pi/2
constant s_2pi     : std_logic_vector(FP_WIDTH-1 downto 0) := "010000001100100100001111111"; -- 2*pi

constant P         : std_logic_vector(FP_WIDTH-1 downto 0) := "001111110001101101110100111"; -- 0.607252935 (ganho CORDIC)
constant s_pid2    : std_logic_vector(FP_WIDTH-1 downto 0) := "001111111100100100001111111"; -- pi/2
constant s_2dpi    : std_logic_vector(FP_WIDTH-1 downto 0) := "001111110010001011111001100"; -- 2/pi

constant Phyp      : std_logic_vector(FP_WIDTH-1 downto 0) := "001111111001101010001111010"; -- 1.20749706
constant log2e     : std_logic_vector(FP_WIDTH-1 downto 0) := "001111111011100010101010010"; -- log2(e)
constant ilog2e    : std_logic_vector(FP_WIDTH-1 downto 0) := "001111110011000101110010001"; -- ln(2)
constant d_043     : std_logic_vector(FP_WIDTH-1 downto 0) := "001111101101111001011011111"; -- log10(e)

constant MAX_ITER_CORDIC : std_logic_vector(4 downto 0) := "10010"; -- 18 iterações (ajuste se usar outra ROM no CORDIC)
constant MAX_POLY_MACKLR : std_logic_vector(3 downto 0) := "0100";

constant OneM : std_logic_vector(FRAC_WIDTH downto 0) := "1000000000000000000"; -- 19 bits (1 + 18 zeros)
constant Zero : std_logic_vector(FP_WIDTH-1 downto 0)   := (others => '0');
constant Inf  : std_logic_vector(FP_WIDTH-1 downto 0)   := "011111111000000000000000000";
constant NaN  : std_logic_vector(FP_WIDTH-1 downto 0)   := "011111111100000000000000000";
constant TSed : POSITIVE := 10;
constant Niter: POSITIVE := 3;

end fpupack;

package body fpupack is
end fpupack;
