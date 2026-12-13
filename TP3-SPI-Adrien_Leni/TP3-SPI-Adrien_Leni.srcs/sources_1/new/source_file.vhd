----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.11.2026 09:03:29
-- Design Name: 
-- Module Name: source_file - Behavioral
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

entity source_file is
    Port ( clk : in STD_LOGIC;                      --initialisation de l'horloge
           led : out std_logic_vector (7 DOWNTO 0);   --initialisation des ports de sorties sur les leds 
           sw : in std_logic_vector (3 DOWNTO 0);  --initialisation des ports de sorties sur les leds 
           an : out std_logic_vector (3 DOWNTO 0);  --initialisation des écrans
           seg : out std_logic_vector (6 DOWNTO 0);  --initialisation des segments
           JB_SCLK : out std_logic;
           JB_D_IN : out std_logic;
           JB_D_OUT : in std_logic;
           JB_not_CS : out std_logic
            );
end source_file;


architecture Behavioral of source_file is  
--signal AFF : unsigned(1 DOWNTO 0);  --déclaration du signal AFF en unsigned pour faire des calculs numériques
--signal DI : unsigned(3 DOWNTO 0);       --déclaration du signal DI en unsigned pour faire des calculs numériques
--signal unite : unsigned(7 DOWNTO 0):=(OTHERS=>'0');      --déclaration du signal temp en unsigned pour faire des calculs numériques
--signal dizaine : unsigned(7 DOWNTO 0):=(OTHERS=>'0');      --déclaration du signal temp en unsigned pour faire des calculs numériques
--signal centaine : unsigned(7 DOWNTO 0):=(OTHERS=>'0');      --déclaration du signal temp en unsigned pour faire des calculs numériques



begin
    
    
    
 --   led <= std_logic_vector(unite);
   
 ---------------------------------------------------------------------------------------
 --                     GESTIOON DE L'AFFICHAGE DES ECRANS
 ---------------------------------------------------------------------------------------  
--    with AFF select                         --décodeur pour sélectionner l'écran 
--        an <= "1110" when "00",
--              "1101" when "01",
--              "1011" when "10",
--              "0111" when "11";
    
--    with DI select                          --décodeur pour sélectionner les segments
--        seg <= "1000000" when "0000",
--               "1111001" when "0001",
--               "0100100" when "0010",
--               "0110000" when "0011",
--               "0011001" when "0100",
--               "0010010" when "0101",
--               "0000010" when "0110",
--               "1111000" when "0111",
--               "0000000" when "1000",
--               "0010000" when "1001",
--               "1111111" when others;
--    unite   <= unsigned(Encoder mod 10);  --temps prend la valeur de Z-10 pour afficher les unités sur l'écran 1
--    dizaine <= unsigned((Encoder mod 100)/10);  --temps prend la valeur de Z-10 pour afficher les unités sur l'écran 
--    centaine <= unsigned(Encoder / 100);
--    --gestion de l'affichage des écrans    
--    DI <= unite(3 DOWNTO 0)         when (AFF = "00") else                                --si 16>z>9 alors on affiche z mod 10 sur l'écran 1 (unité)
--          "1111"                    when (AFF = "01" and Encoder<"00001010") else         --si z<10 alors on affiche rien sur l'écran 2 (dizaine)
--          dizaine(3 DOWNTO 0)       when (AFF = "01") else                                 --sinon affiche dizaine sur l'écran 2 (dizaine)
--          "1111"                    when (AFF = "10" and Encoder<"01100100") else         --si z<100 alors on affiche rien sur l'écran 2 (dizaine)
--          centaine(3 DOWNTO 0)       when (AFF = "10") else                                  --sinon on affiche dizaine sur l'écran 2 (dizaine)
--          "1111";       --sinon on affiche rien.
   
 ---------------------------------------------------------------------------------------
 --                                     PROCESS()
 --------------------------------------------------------------------------------------- 
     
    process(clk)     -- process pour le rafraichissement de l'écran                                               
        variable divFreq : unsigned(5 DOWNTO 0):=(OTHERS=>'0');
--        variable divFreqAFF : unsigned(17 DOWNTO 0):=(OTHERS=>'0');
       begin
       
        if rising_edge(clk) then
            if divFreq = 0 then
                JB_SCLK <= not JB_SCLK;
            end if;
            
--            if divFreqAFF  = 0 then  
--                AFF <= AFF + 1;
--            end if;
--            divFreqAFF := divFreqAFF + 1;
            
           
            divFreq := divFreq + 1;
        end if;
    end process; 
    

end Behavioral;
