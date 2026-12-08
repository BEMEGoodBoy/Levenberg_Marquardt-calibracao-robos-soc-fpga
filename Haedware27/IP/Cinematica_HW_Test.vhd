library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fpupack.all;
use work.matriz_types_pkg.all;

entity Cinematica_HW_Test is
    Port (
        clk        : in STD_LOGIC;
        reset      : in STD_LOGIC;
        start      : in STD_LOGIC;
        theta_flat : in STD_LOGIC_VECTOR(6*FP_WIDTH - 1 downto 0); 
        delta_flat : in STD_LOGIC_VECTOR(28*FP_WIDTH - 1 downto 0); 
        X_out      : out STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
        Y_out      : out STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
        Z_out      : out STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0);
        done       : out STD_LOGIC
    );
end Cinematica_HW_Test;

architecture Behavioral of Cinematica_HW_Test is
    component CinematicaDireta_Top is
        Port ( reset : in STD_LOGIC; clk : in STD_LOGIC; start : in STD_LOGIC; theta : in array_0_5; delta : in array_0_27; X, Y, Z : out STD_LOGIC_VECTOR(FP_WIDTH-1 downto 0); done : out STD_LOGIC);
    end component;

    signal theta_array : array_0_5;
    signal delta_array : array_0_27;
begin
    GEN_THETA: for i in 0 to 5 generate
        theta_array(i) <= theta_flat(((6-i)*FP_WIDTH) - 1 downto (5-i)*FP_WIDTH);
    end generate;

    GEN_DELTA: for i in 0 to 27 generate
        delta_array(i) <= delta_flat(((28-i)*FP_WIDTH) - 1 downto (27-i)*FP_WIDTH);
    end generate;

    UUT: CinematicaDireta_Top port map (
        clk => clk, reset => reset, start => start,
        theta => theta_array, delta => delta_array,
        X => X_out, Y => Y_out, Z => Z_out, done => done
    );
end Behavioral;