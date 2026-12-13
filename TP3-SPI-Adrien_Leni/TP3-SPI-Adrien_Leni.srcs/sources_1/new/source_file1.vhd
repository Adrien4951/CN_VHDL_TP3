----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 09.12.2026 11:57:07
-- Design Name: 
-- Module Name: source_file1 - Behavioral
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
-- arithmetic functions with Signed or Unsigned architecture
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity source_file1 is
    Port ( 
            clk : in std_logic;
            JB_not_CS : out std_logic;
            JB_D_IN : out std_logic;
            JB_D_OUT : in std_logic;
            JB_SCLK : out std_logic;
            led : out std_logic_vector(10 downto 0);
            sw : in std_logic_vector(3 downto 0);
            an : out std_logic_vector (3 DOWNTO 0);  --initialisation des écrans
            seg : out std_logic_vector (6 DOWNTO 0)  --initialisation des segments
        );
end source_file1;

architecture Behavioral of source_file1 is
    signal mode : std_logic_vector(3 downto 0) := "1011";
    signal count_cycle: unsigned (4 downto 0) := "11110";     -- trames de 16 bits donc 16 cycles 
    signal sclk_i : std_logic := '0';                               -- MODIF : copie interne de sclk (lisible)
    signal data_i : unsigned(9 downto 0) := (OTHERS=>'0');                               -- data_i récupère les valeurs de la trames de JB_JB_JB_D_OUT
    signal val_i : unsigned(9 downto 0) := (OTHERS=>'0');                               -- data_i récupère les valeurs de la trames de JB_JB_JB_D_OUT
       
    signal AFF : unsigned(1 DOWNTO 0) := "00";  --déclaration du signal AFF en unsigned pour faire des calculs numériques
    signal DI : unsigned(3 DOWNTO 0);       --déclaration du signal DI en unsigned pour faire des calculs numériques
    signal unite : unsigned(9 DOWNTO 0):=(OTHERS=>'0');      --déclaration du signal unite en unsigned pour faire des calculs numériques
    signal dizaine : unsigned(9 DOWNTO 0):=(OTHERS=>'0');      --déclaration du signal dizaine en unsigned pour faire des calculs numériques
    signal centaine : unsigned(9 DOWNTO 0):=(OTHERS=>'0');      --déclaration du signal centaine en unsigned pour faire des calculs numériques
    

begin

    JB_SCLK <= sclk_i;                                                 -- MODIF
    val_i <= resize((data_i * 33) / 1023, 10);
    
   with AFF select                         --décodeur pour sélectionner l'écran 
        an <= "1110" when "00",
              "1101" when "01",
              "1011" when "10",
              "0111" when others;
    
    with DI select                          --décodeur pour sélectionner les segments
        seg <= "1000000" when "0000",
               "1111001" when "0001",
               "0100100" when "0010",
               "0110000" when "0011",
               "0011001" when "0100",
               "0010010" when "0101",
               "0000010" when "0110",
               "1111000" when "0111",
               "0000000" when "1000",
               "0010000" when "1001",
               "1111111" when others;
    
    unite   <= unsigned(val_i mod 10);  --temps prend la valeur de Z-10 pour afficher les unités sur l'écran 1
    dizaine <= unsigned((val_i mod 100)/10);  --temps prend la valeur de Z-10 pour afficher les unités sur l'écran 
    centaine <= unsigned(val_i / 100);
    
    --gestion de l'affichage des écrans 
    DI <= unite(3 DOWNTO 0)     when (AFF = "00") else                                --si 16>z>9 alors on affiche z mod 10 sur l'écran 1 (unité)
      "1111"                    when (AFF = "01" and val_i<"0000001010") else         --si z<10 alors on affiche rien sur l'écran 2 (dizaine)
      dizaine(3 DOWNTO 0)       when (AFF = "01") else                                 --sinon affiche dizaine sur l'écran 2 (dizaine)
      "1111"                    when (AFF = "10" and val_i<"0001100100") else         --si z<100 alors on affiche rien sur l'écran 2 (dizaine)
      centaine(3 DOWNTO 0)      when (AFF = "10") else                                  --sinon on affiche dizaine sur l'écran 2 (dizaine)
      "1111";       --sinon on affiche rien.
   
    process(clk)     -- process pour le rafraichissement de l'écran                                               
        variable divFreq : unsigned(5 DOWNTO 0):=(OTHERS=>'0');
        variable divFreqAFF : unsigned(17 DOWNTO 0):=(OTHERS=>'0');
        
       begin
        if rising_edge(clk) then
        
            if divFreq = "101010" then
                    divFreq :=(OTHERS=>'0');
                    sclk_i <= not sclk_i;
                   count_cycle <= count_cycle + 1; -- 32 cycles
              end if;                          -- MODIF    
          divFreq := divFreq + 1;
          
          if divFreqAFF  = 0 then  
                AFF <= AFF + 1;
            end if;
            divFreqAFF := divFreqAFF + 1;
            
        end if;
    end process; 
    
    -- main frame process
    -- writing is done on falling edge (even value of cnt_cycle)
    -- reading is done on rising edge (odd value of cnt_cycle)
    acquisition: process(count_cycle)
    begin
        case count_cycle is
                        -- reading JB_D_OUT
            when "01011" => led(9) <= JB_D_OUT; data_i(9) <= JB_D_OUT;
            when "01101" => led(8) <= JB_D_OUT; data_i(8) <= JB_D_OUT;
            when "01111" => led(7) <= JB_D_OUT; data_i(7) <= JB_D_OUT;
            when "10001" => led(6) <= JB_D_OUT; data_i(6) <= JB_D_OUT;
            when "10011" => led(5) <= JB_D_OUT; data_i(5) <= JB_D_OUT;
            when "10101" => led(4) <= JB_D_OUT; data_i(4) <= JB_D_OUT;
            when "10111" => led(3) <= JB_D_OUT; data_i(3) <= JB_D_OUT;
            when "11001" => led(2) <= JB_D_OUT; data_i(2) <= JB_D_OUT;
            when "11011" => led(1) <= JB_D_OUT; data_i(1) <= JB_D_OUT;
            when "11101" => led(0) <= JB_D_OUT; data_i(0) <= JB_D_OUT;
            
            -- sending data to JB_D_IN
            when "00000" => JB_D_IN <= '1';     
                            JB_not_CS <= '0';                  
            when "00001" => JB_D_IN <= '1';                       
            when "00010" => JB_D_IN <= mode(1);
            when "00011" => JB_D_IN <= mode(1);                       
            when "00100" => JB_D_IN <= mode(2);
            when "00101" => JB_D_IN <= mode(2);
            when "00110" => JB_D_IN <= mode(3);
            when "00111" => JB_D_IN <= mode(3);
            when "11110" => JB_not_CS <= '1';
            when "11111" => JB_not_CS <= '1';
            when others => NULL;
        end case;        
    end process;
    

end Behavioral;
