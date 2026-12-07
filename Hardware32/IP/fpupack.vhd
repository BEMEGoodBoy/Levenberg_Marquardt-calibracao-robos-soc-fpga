-------------------------------------------------
-- Company:       GRACO-UnB
-- Engineer:      DANIEL MAURICIO MU�OZ ARBOLEDA
-- 
-- Create Date:   29-Oct-2026 
-- Design name:   FPUs
-- Module name:   fpupack
-- Description:   This package defines types, subtypes and constants
-- Automatically generated using the vFPUgen.m v1.0
-------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

package fpupack is

constant FRAC_WIDTH : integer := 23;
constant EXP_WIDTH  : integer := 8;
constant FP_WIDTH   : integer := FRAC_WIDTH+EXP_WIDTH+1; -- 32 bits

constant bias     : std_logic_vector(EXP_WIDTH-1 downto 0) := "01111111"; -- 127
constant int_bias : integer := 127;
constant int_alin : integer := 255;
constant EXP_DF   : std_logic_vector(EXP_WIDTH-1 downto 0) := "10000010";
constant bias_MAX : std_logic_vector(EXP_WIDTH-1 downto 0) := "10000110";
constant bias_MIN : std_logic_vector(EXP_WIDTH-1 downto 0) := "01110101";
constant EXP_ONE  : std_logic_vector(EXP_WIDTH-1 downto 0) := (others => '1');
constant EXP_INF  : std_logic_vector(EXP_WIDTH-1 downto 0) := "11111111";

constant s_one     : std_logic_vector(FP_WIDTH-1 downto 0) := "00111111100000000000000000000000"; --  1.0
constant s_ten     : std_logic_vector(FP_WIDTH-1 downto 0) := "01000001001000000000000000000000"; -- 10.0
constant s_twn     : std_logic_vector(FP_WIDTH-1 downto 0) := "01000001101000000000000000000000"; -- 20.0
constant s_hundred : std_logic_vector(FP_WIDTH-1 downto 0) := "01000010110010000000000000000000"; -- 100.0
constant s_pi      : std_logic_vector(FP_WIDTH-1 downto 0) := "01000000010010010000111111011011"; -- pi
constant s_3pi2    : std_logic_vector(FP_WIDTH-1 downto 0) := "01000000100101101100101111100100"; -- 3*pi/2
constant s_2pi     : std_logic_vector(FP_WIDTH-1 downto 0) := "01000000110010010000111111011011"; -- 2*pi

constant P         : std_logic_vector(FP_WIDTH-1 downto 0) := "00111111000110110111010011101110"; -- 0.607252935 (ganho CORDIC)
constant s_pid2    : std_logic_vector(FP_WIDTH-1 downto 0) := "00111111110010010000111111011011"; -- pi/2
constant s_2dpi    : std_logic_vector(FP_WIDTH-1 downto 0) := "00111111001000101111100110000011"; -- 2/pi

constant Phyp      : std_logic_vector(FP_WIDTH-1 downto 0) := "00111111100110101000111101000100"; -- 1.20749706
constant log2e     : std_logic_vector(FP_WIDTH-1 downto 0) := "00111111101110001010101000111011"; -- log2(e)
constant ilog2e    : std_logic_vector(FP_WIDTH-1 downto 0) := "00111111001100010111001000011000"; -- ln(2)
constant d_043     : std_logic_vector(FP_WIDTH-1 downto 0) := "00111110110111100101101111011001"; -- log10(e)

constant MAX_ITER_CORDIC : std_logic_vector(4 downto 0) := "10111"; -- 23 iterações
constant MAX_POLY_MACKLR : std_logic_vector(3 downto 0) := "0100";

constant OneM : std_logic_vector(FRAC_WIDTH downto 0) := "100000000000000000000000";
constant Zero : std_logic_vector(FP_WIDTH-1 downto 0)   := (others => '0');
constant Inf  : std_logic_vector(FP_WIDTH-1 downto 0)   := "01111111100000000000000000000000";
constant NaN  : std_logic_vector(FP_WIDTH-1 downto 0)   := "01111111110000000000000000000000";
constant TSed : POSITIVE := 10;
constant Niter: POSITIVE := 3;

end fpupack;

package body fpupack is
end fpupack;
