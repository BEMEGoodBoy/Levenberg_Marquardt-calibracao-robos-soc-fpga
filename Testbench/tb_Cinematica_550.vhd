library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
use STD.TEXTIO.ALL;
use work.fpupack.all;
use work.matriz_types_pkg.all;

entity tb_Cinematica_550 is
end tb_Cinematica_550;

architecture Behavioral of tb_Cinematica_550 is

    component CinematicaDireta_Top is
        Port ( reset : in STD_LOGIC; clk : in STD_LOGIC; start : in STD_LOGIC; theta : in array_0_5; delta : in array_0_27; X, Y, Z : out STD_LOGIC_VECTOR(31 downto 0); done : out STD_LOGIC);
    end component;

    signal clk, reset, start, done : STD_LOGIC := '0';
    signal theta : array_0_5 := (others => (others => '0'));
    signal delta : array_0_27 := (others => (others => '0'));
    signal X, Y, Z : STD_LOGIC_VECTOR(31 downto 0);

    constant clk_period : time := 5.55 ns;

begin

    UUT: CinematicaDireta_Top port map (reset=>reset, clk=>clk, start=>start, theta=>theta, delta=>delta, X=>X, Y=>Y, Z=>Z, done=>done);

    clk_process: process
    begin
        clk <= '0'; wait for clk_period/2;
        clk <= '1'; wait for clk_period/2;
    end process;

    stim_proc: process
        -- CAMINHOS CORRIGIDOS PARA O SEU LINUX
        file file_delta : text open read_mode is "/home/hilda/Downloads/Bienvenido/TUDO/Cinematica_Direta_Fanuc200i/Matlab/deltas.txt";
        file file_poses : text open read_mode is "/home/hilda/Downloads/Bienvenido/TUDO/Cinematica_Direta_Fanuc200i/Matlab/poses.txt";
        file file_out   : text open write_mode is "/home/hilda/Downloads/Bienvenido/TUDO/Cinematica_Direta_Fanuc200i/Matlab/saida_vivado.txt";
        
        variable v_line_in  : line;
        variable v_line_out : line;
        variable v_val      : STD_LOGIC_VECTOR(31 downto 0);
        variable pose_count : integer := 0;
    begin
        reset <= '1';
        wait for 100 ns;
        reset <= '0';
        wait for clk_period * 2;

        -- 1. Lê os 28 deltas do arquivo independente
        for i in 0 to 27 loop
            readline(file_delta, v_line_in);
            read(v_line_in, v_val);
            delta(i) <= v_val;
        end loop;

        -- 2. Loop das Poses (Lê do segundo arquivo até o fim)
        while not endfile(file_poses) loop
            readline(file_poses, v_line_in);
            next when v_line_in'length = 0; -- Pula linha vazia, se houver

            for i in 0 to 5 loop
                read(v_line_in, v_val);
                theta(i) <= v_val;
            end loop;

            start <= '1';
            wait for clk_period;
            start <= '0';

            wait until done = '1';
            wait for clk_period; 

            -- Escreve X, Y e Z separados por espaco no arquivo de saida
            write(v_line_out, X);
            write(v_line_out, string'(" "));
            write(v_line_out, Y);
            write(v_line_out, string'(" "));
            write(v_line_out, Z);
            writeline(file_out, v_line_out);
            
            pose_count := pose_count + 1;
        end loop;

        report "SIMULACAO CONCLUIDA! Total de Poses: " & integer'image(pose_count) severity failure;
    end process;

end Behavioral;