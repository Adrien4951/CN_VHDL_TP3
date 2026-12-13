# Compte Rendu TP 3 CN : Pilote SPI pour l'ADC MCP3002

**Adrien MICHEL--JEANNIN - Léni Landais - SEC1** — 04/12/2026

## Question 1 : Signaux SPI et entité VHDL

| Signal SPI | Broche MCP3002 | Sens (FPGA) | Port VHDL | Broche PMOD JB |
|---|---|---|---|---|
| CS | `CS/SHDN` (actif à 0) | sortie | `JB_not_CS` | A15 |
| MOSI | `DIN` | sortie | `JB_D_IN` | A17 |
| MISO | `DOUT` | entrée | `JB_D_OUT` | C15 |
| SCLK | `CLK` | sortie | `JB_SCLK` | C16 |

```vhdl
entity source_file1 is
    Port (
        clk       : in  std_logic;                     -- horloge 100 MHz
        JB_not_CS : out std_logic;
        JB_D_IN   : out std_logic;
        JB_D_OUT  : in  std_logic;
        JB_SCLK   : out std_logic;
        led       : out std_logic_vector(10 downto 0);
        sw        : in  std_logic_vector(3 downto 0);
        an        : out std_logic_vector(3 downto 0);  -- anodes des afficheurs
        seg       : out std_logic_vector(6 downto 0)   -- segments
    );
end source_file1;
```

Le FPGA est le maître : il produit SCLK et CS. Pour la simulation, `TEST_SPI_CLK` a la même architecture, avec les noms de ports attendus par `main_sim.vhd` (`not_cs`, `d_in`, `d_out`, `sclk`).

## Question 2 : Fréquences et diviseur de fréquence

- BASYS 3 : **100 MHz** (10 ns).
- MCP3002 à $V_{DD}$ = 2,7 V : $f_{CLK}$ max = **1,2 MHz**.

$\dfrac{100\text{ MHz}}{1{,}2\text{ MHz}} = 83{,}3$, donc SCLK doit changer d'état au plus toutes les 41,7 périodes : on prend **N = 42**.

$$f_{SCLK} = \dfrac{100\text{ MHz}}{2 \times 42} = 1{,}19\text{ MHz} \leq 1{,}2\text{ MHz}$$

```vhdl
process(clk)
    variable divFreq : unsigned(5 downto 0) := (others => '0');
begin
    if rising_edge(clk) then
        if divFreq = "101010" then          -- 42
            divFreq := (others => '0');
            sclk_i <= not sclk_i;           -- SCLK change d'état toutes les 42 périodes
            count_cycle <= count_cycle + 1; -- étape suivante de la trame
        end if;
        divFreq := divFreq + 1;
    end if;
end process;
```

`sclk_i` est une copie interne de SCLK (`JB_SCLK <= sclk_i`), car on ne peut pas relire un port `out`.

## Question 3 : Simulation de l'horloge et du diviseur

```vhdl
generateClk: process
begin
    wait for 5 ns;
    clk <= not clk;     -- 100 MHz
end process;
```

![Simulation du diviseur de fréquence](./TP3-SPI-Adrien_Leni/Q3.PNG)

Les curseurs sont placés sur deux fronts montants successifs de `sclk` (1,265 µs et 2,105 µs) : la période est de **0,84 µs**, soit **1,19 MHz**, comme calculé.

## Question 4 : Génération de CS et DIN

Mode Single-Ended sur CH0, MSB first (figure 5-1 de la datasheet) :

| Bit | Start | SGL/DIFF | ODD/SIGN | MSBF |
|---|---|---|---|---|
| Valeur | 1 | 1 | 0 (CH0) | 1 |

`count_cycle` (5 bits) avance à chaque changement d'état de SCLK : 32 étapes, soit 16 périodes de SCLK par trame. On écrit aux étapes paires (fronts descendants) et on lit aux étapes impaires (fronts montants). Le compteur démarre à 30 pour que la trame commence avec CS à 1.

```vhdl
acquisition: process(count_cycle)
begin
    case count_cycle is
        when "00000" => JB_D_IN <= '1';         -- Start
                        JB_not_CS <= '0';       -- début de trame
        when "00001" => JB_D_IN <= '1';
        when "00010" | "00011" => JB_D_IN <= mode(1);   -- SGL/DIFF = 1
        when "00100" | "00101" => JB_D_IN <= mode(2);   -- ODD/SIGN = 0
        when "00110" | "00111" => JB_D_IN <= mode(3);   -- MSBF = 1
        when "11110" | "11111" => JB_not_CS <= '1';     -- fin de trame
        when others => NULL;
    end case;
end process;
```

*(Extrait regroupé : dans le code, chaque étape a sa ligne `when`. `mode = "1011"`.)*

Timings de la datasheet respectés :

- $t_{SUCS}$ : 420 ns entre la descente de CS et le premier front montant (minimum 100 ns) ;
- $t_{CSH}$ : CS reste à 1 pendant 840 ns entre deux trames (minimum 310 ns) ;
- trame de $32 \times 420\text{ ns} = 13{,}44\text{ µs}$, soit environ 74 000 conversions par seconde (maximum 75 ksps à 2,7 V).

## Question 5 : Vérification de la trame en simulation

![Trame CS / DIN et réponse sur DOUT](./TP3-SPI-Adrien_Leni/Q5.PNG)

Pendant que `not_cs` est à 0, `d_in` envoie 1-1-0-1 (Start, SGL/DIFF, CH0, MSBF). Le simulateur accepte la commande et répond sur `d_out` par le bit nul puis 1011001010.

## Question 6 : Lecture de DOUT

![Simulation avec main_sim.vhd](./TP3-SPI-Adrien_Leni/Q6.PNG)

`error` reste à FALSE : les noms des ports correspondent et la commande est correcte. Le MCP3002 envoie le bit nul à l'étape 8, puis B9 à l'étape 10. On lit donc B9 à l'étape 11, puis un bit toutes les 2 étapes jusqu'à B0 à l'étape 29 :

```vhdl
when "01011" => led(9) <= JB_D_OUT; data_i(9) <= JB_D_OUT;   -- B9
when "01101" => led(8) <= JB_D_OUT; data_i(8) <= JB_D_OUT;   -- B8
-- ...
when "11101" => led(0) <= JB_D_OUT; data_i(0) <= JB_D_OUT;   -- B0
```

## Question 7 : Affichage sur les LED

Chaque bit lu est recopié sur la LED de même rang (code de la question 6).

![Simulation : bits lus sur les LED](./TP3-SPI-Adrien_Leni/Q7.PNG)

On voit la trame complète (`not_cs`, `d_in`, `d_out`, `sclk`) et les 10 LED, qui gardent les bits de la dernière trame lue.

## Question 9 : Affichage de la tension

D'après la datasheet, avec $V_{REF} = V_{DD}$ = 3,3 V :

$$V_{IN} = \dfrac{Code \times 3{,}3}{1024}$$

On calcule la tension en dixièmes de volt pour rester en entiers :

```vhdl
val_i    <= resize((data_i * 33) / 1023, 10);   -- dixièmes de volt (0 à 33)
unite    <= val_i mod 10;                       -- dixièmes
dizaine  <= (val_i mod 100) / 10;               -- volts
centaine <= val_i / 100;
```

Par exemple, pour `data` = 0x2CA = 714 : $714 \times 33 / 1023 = 23$, soit **2,3 V**.

Les 4 afficheurs sont multiplexés : `AFF` avance toutes les $2^{18} \times 10\text{ ns} = 2{,}62\text{ ms}$. `an` sélectionne l'afficheur (actif à 0) et un décodeur `with DI select` donne les segments. Les zéros non significatifs sont éteints.

![Simulation de l'affichage](./TP3-SPI-Adrien_Leni/Q9.png)

On voit le balayage des anodes (`an` = d → b → 7 → e, un afficheur à la fois, toutes les 2,6 ms environ). `val_i` correspond bien à `data_i × 33 / 1023`, et `seg` affiche les chiffres de `val_i` sur les deux afficheurs de droite. Les deux afficheurs de gauche sont éteints.

## Question 10 : Simulation avec main_sim.vhd

On a décommenté les ports `seg` et `an` dans `main_sim.vhd` :

```vhdl
MainMap: TEST_SPI_CLK port map (clk, not_cs, d_in, d_out, sclk, seg, an);
```

La capture de la question 9 est le résultat de cette simulation : la trame SPI, la conversion en volts et le balayage des afficheurs fonctionnent ensemble.

## Question 11 : Test sur la carte

Le design (`source_file1`) a été synthétisé puis chargé sur la BASYS 3, avec la carte MCP3002 sur le PMOD JB. Le voltmètre a bien fonctionné sur la carte.

## Conclusion

Le pilote SPI respecte le protocole et les timings du MCP3002, et le voltmètre fonctionne en simulation comme sur la carte. Le code peut encore être amélioré sur deux points :

- le process `acquisition` est combinatoire, donc Vivado crée des latchs ; il vaudrait mieux l'écrire dans le process synchrone sur `clk` ;
- il manque le point décimal : 2,3 V s'affiche « 23 ».

Le zip joint contient `source_file1.vhd`, `TEST_SPI_CLK.vhd`, `main_sim.vhd` et `Basys3_Master.xdc`.
