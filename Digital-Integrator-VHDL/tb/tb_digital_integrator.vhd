library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_digital_integrator is
end entity tb_digital_integrator;

architecture sim of tb_digital_integrator is
    constant CLK_PERIOD : time := 10 ns;

    signal clk             : std_logic := '0';
    signal reset           : std_logic := '0';
    signal enable          : std_logic := '0';
    signal data_in         : unsigned(7 downto 0) := (others => '0');
    signal accumulator_out : unsigned(15 downto 0);

begin
    dut : entity work.digital_integrator
        generic map (
            INPUT_WIDTH       => 8,
            ACCUMULATOR_WIDTH => 16
        )
        port map (
            clk             => clk,
            reset           => reset,
            enable          => enable,
            data_in         => data_in,
            accumulator_out => accumulator_out
        );

    clk <= not clk after CLK_PERIOD / 2;

    stimulus : process
        procedure tick is
        begin
            wait until rising_edge(clk);
            wait for 1 ns; -- allow signal updates to settle
        end procedure;
    begin
        -- Synchronous reset
        reset <= '1';
        enable <= '0';
        data_in <= to_unsigned(0, data_in'length);
        tick;
        assert accumulator_out = to_unsigned(0, accumulator_out'length)
            report "Reset test failed" severity error;
        reset <= '0';

        -- Accumulate 10 + 20 + 5 = 35
        enable <= '1';
        data_in <= to_unsigned(10, data_in'length);
        tick;
        assert accumulator_out = to_unsigned(10, accumulator_out'length)
            report "First accumulation failed" severity error;

        data_in <= to_unsigned(20, data_in'length);
        tick;
        assert accumulator_out = to_unsigned(30, accumulator_out'length)
            report "Second accumulation failed" severity error;

        data_in <= to_unsigned(5, data_in'length);
        tick;
        assert accumulator_out = to_unsigned(35, accumulator_out'length)
            report "Third accumulation failed" severity error;

        -- Disable and verify that the accumulator holds its value.
        enable <= '0';
        data_in <= to_unsigned(100, data_in'length);
        tick;
        assert accumulator_out = to_unsigned(35, accumulator_out'length)
            report "Enable hold test failed" severity error;

        -- Re-enable and verify accumulation resumes.
        enable <= '1';
        data_in <= to_unsigned(7, data_in'length);
        tick;
        assert accumulator_out = to_unsigned(42, accumulator_out'length)
            report "Re-enable test failed" severity error;

        -- Reset again, then verify 16-bit wraparound:
        -- 65530 + 10 = 65540 -> 4 modulo 65536.
        reset <= '1';
        tick;
        assert accumulator_out = to_unsigned(0, accumulator_out'length)
            report "Second reset failed" severity error;

        reset <= '0';
        data_in <= to_unsigned(250, data_in'length);
        for i in 1 to 262 loop
            tick;
        end loop;
        -- 262 * 250 = 65500
        assert accumulator_out = to_unsigned(65500, accumulator_out'length)
            report "Pre-overflow accumulation failed" severity error;

        data_in <= to_unsigned(36, data_in'length);
        tick;
        -- 65500 + 36 = 65536 -> 0
        assert accumulator_out = to_unsigned(0, accumulator_out'length)
            report "Overflow wraparound test failed" severity error;

        report "All digital integrator test cases passed." severity note;
        wait;
    end process;
end architecture sim;
