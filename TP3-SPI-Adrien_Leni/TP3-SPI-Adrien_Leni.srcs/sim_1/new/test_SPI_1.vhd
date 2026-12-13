----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 08:38:23
-- Design Name: 
-- Module Name: test_SPI_1 - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity test_SPI_1 is
--  Port ( );
end test_SPI_1;

architecture Behavioral of test_SPI_1 is
    
    component main is
        Port (
            clk : in std_logic;
            not_cs : out std_logic;
            d_in : out std_logic;
            d_out : in std_logic;
            sclk : out std_logic;
            -------------------------------------------------------------
            -- ADD THE TWO FOLLOWING LINES IF YOU HAVE DONE THE DISPLAYER
   --         seg : out std_logic_vector (6 downto 0);
   --         an : out std_logic_vector (3 downto 0);
   --         led : out std_logic_vector (9 downto 0)
            -------------------------------------------------------------
         );
    end component;
    

    -------------------------------------------------------------
    -- ADD THE TWO FOLLOWING LINES IF YOU HAVE DONE THE DISPLAYER
    -- signal seg : std_logic_vector (6 downto 0);
    -- signal an : std_logic_vector (3 downto 0);
    -------------------------------------------------------------


    signal clk : std_logic := '0';
    signal not_cs : std_logic := '0';
    signal d_in : std_logic := '0';
    signal d_out : std_logic := 'Z';
    signal sclk : std_logic := '0';
    signal data : std_logic_vector(9 downto 0) := "1011001010";
    signal enable, error : boolean := False;
    signal mode : std_logic_vector(3 downto 0) := "1101";
    signal cnt_cycle: unsigned (4 downto 0) := (others => '0');
    
    signal led :std_logic_vector (9 downto 0);

begin

    --------------------------------------------------------------------
    -- REPLACE THIS LINE BY THE FOLLOWING IF YOU HAVE DONE THE DISPLAYER
    MainMap: main port map (clk, not_cs, d_in, d_out, sclk);
    -- MainMap: main port map (clk, not_cs, d_in, d_out, sclk, seg, an);
    --------------------------------------------------------------------


    --------------------------------------------------------------------
    -- DO NOT MODIFY THE FOLLOWING
    
    -- generate clock at 100 MHz
    generateClk: process
    begin
        wait for 5 ns;
        clk <= not clk;
    end process;
    
    
    -- start the frame when not_cs is down
    enable <= (not_cs = '0');
    
    -- increment the counter of cycle
    counter: process(sclk, enable)
    begin
        if (enable = True) then
            if (falling_edge(sclk)) then
                cnt_cycle <= cnt_cycle + 1; -- 32 cycles
            end if;
            if (rising_edge(sclk)) then
                cnt_cycle <= cnt_cycle + 1; -- 32 cycles
            end if;
        else
            cnt_cycle <= (others => '0');
        end if;
    end process;
    
    -- main frame process
    -- writing is done on falling edge (even value of cnt_cycle)
    -- reading is done on rising edge (odd value of cnt_cycle)
    acquisition: process(cnt_cycle)
    begin
        case cnt_cycle is
            -- reading d_in
            when "00001" => error <= (error or (d_in /= '1')); -- Start
            when "00011" => error <= (error or (d_in /= '1')); -- Single-Ended Mode
            when "00101" => error <= (error or (d_in /= '0')); -- Select Channel 0
            when "00111" => error <= (error or (d_in /= '1')); -- MSB First
            -- sending data to d_out
            when "01000" => d_out <= '0'; -- Null Bit
            when "01010" => d_out <= data(9);
            when "01100" => d_out <= data(8);
            when "01110" => d_out <= data(7);
            when "10000" => d_out <= data(6);
            when "10010" => d_out <= data(5);
            when "10100" => d_out <= data(4);
            when "10110" => d_out <= data(3);
            when "11000" => d_out <= data(2);
            when "11010" => d_out <= data(1);
            when "11100" => d_out <= data(0);
            when "11110" => d_out <= 'Z';
            when others  => NULL;
        end case;        
    end process;
    
    catch_error: process(error)
    begin
        if error then
            data <= "0000000000";
        end if;
    end process;

    --------------------------------------------------------------------

end Behavioral;
