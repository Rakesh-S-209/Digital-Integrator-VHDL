library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity digital_integrator is
    generic (
        INPUT_WIDTH       : positive := 8;
        ACCUMULATOR_WIDTH : positive := 16
    );
    port (
        clk              : in  std_logic;
        reset            : in  std_logic; -- synchronous, active high
        enable           : in  std_logic;
        data_in          : in  unsigned(INPUT_WIDTH - 1 downto 0);
        accumulator_out  : out unsigned(ACCUMULATOR_WIDTH - 1 downto 0)
    );
end entity digital_integrator;

architecture rtl of digital_integrator is
    signal accumulator_reg : unsigned(ACCUMULATOR_WIDTH - 1 downto 0) :=
        (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                accumulator_reg <= (others => '0');
            elsif enable = '1' then
                -- Resize input to accumulator width before addition.
                -- Unsigned overflow naturally wraps modulo 2**ACCUMULATOR_WIDTH.
                accumulator_reg <= accumulator_reg + resize(data_in, ACCUMULATOR_WIDTH);
            end if;
        end if;
    end process;

    accumulator_out <= accumulator_reg;
end architecture rtl;
