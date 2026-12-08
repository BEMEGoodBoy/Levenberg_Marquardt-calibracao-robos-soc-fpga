library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fpupack.all;

package matriz_types_pkg is

    constant DEG2RAD : std_logic_vector(FP_WIDTH-1 downto 0) := "001111001000111011111010001"; -- pi/180

    type array_0_3  is array (0 to 3)  of STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    type array_0_5  is array (0 to 5)  of STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    type array_0_11 is array (0 to 11) of STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    type array_0_27 is array (0 to 27) of STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
    type array_A_9  is array (0 to 8)  of array_0_11;
end package matriz_types_pkg;