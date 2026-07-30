library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Streaming, six-position spectral demodulator.
-- Four consecutive ADC samples form one polarization cycle. A simplified
-- Hadamard demodulation matrix produces I, Q, U and V. A real instrument
-- would replace these coefficients with its calibrated matrix.
entity spectral_stokes_demod is
    generic (
        SAMPLE_WIDTH       : positive := 12;
        SPECTRAL_POSITIONS : positive := 6
    );
    port (
        clk           : in  std_logic;
        rst_n         : in  std_logic;
        sample_valid  : in  std_logic;
        sample_in     : in  std_logic_vector(SAMPLE_WIDTH-1 downto 0);

        result_valid  : out std_logic;
        spectral_idx : out integer range 0 to SPECTRAL_POSITIONS-1;
        stokes_i      : out std_logic_vector(SAMPLE_WIDTH-1 downto 0);
        stokes_q      : out std_logic_vector(SAMPLE_WIDTH downto 0);
        stokes_u      : out std_logic_vector(SAMPLE_WIDTH downto 0);
        stokes_v      : out std_logic_vector(SAMPLE_WIDTH downto 0);
        frame_valid   : out std_logic
    );
end entity;

architecture rtl of spectral_stokes_demod is
    signal state_idx    : unsigned(1 downto 0);
    signal spectral_cnt : integer range 0 to SPECTRAL_POSITIONS-1;
    signal s0, s1, s2   : unsigned(SAMPLE_WIDTH-1 downto 0);
begin
    process (clk, rst_n)
    begin
        if rst_n = '0' then
            state_idx    <= (others => '0');
            spectral_cnt <= 0;
            s0            <= (others => '0');
            s1            <= (others => '0');
            s2            <= (others => '0');
            result_valid  <= '0';
            frame_valid   <= '0';
            spectral_idx  <= 0;
            stokes_i      <= (others => '0');
            stokes_q      <= (others => '0');
            stokes_u      <= (others => '0');
            stokes_v      <= (others => '0');

        elsif rising_edge(clk) then
            result_valid <= '0';
            frame_valid  <= '0';

            if sample_valid = '1' then
                case state_idx is
                    when "00" =>
                        s0 <= unsigned(sample_in);
                    when "01" =>
                        s1 <= unsigned(sample_in);
                    when "10" =>
                        s2 <= unsigned(sample_in);
                    when others =>
                        stokes_i <= std_logic_vector(resize(shift_right(
                            resize(s0, SAMPLE_WIDTH+2) +
                            resize(s1, SAMPLE_WIDTH+2) +
                            resize(s2, SAMPLE_WIDTH+2) +
                            resize(unsigned(sample_in), SAMPLE_WIDTH+2), 2),
                            SAMPLE_WIDTH));
                        stokes_q <= std_logic_vector(resize(shift_right(
                            signed("00" & std_logic_vector(s0)) +
                            signed("00" & std_logic_vector(s1)) -
                            signed("00" & std_logic_vector(s2)) -
                            signed("00" & sample_in), 2), SAMPLE_WIDTH+1));
                        stokes_u <= std_logic_vector(resize(shift_right(
                            signed("00" & std_logic_vector(s0)) -
                            signed("00" & std_logic_vector(s1)) +
                            signed("00" & std_logic_vector(s2)) -
                            signed("00" & sample_in), 2), SAMPLE_WIDTH+1));
                        stokes_v <= std_logic_vector(resize(shift_right(
                            signed("00" & std_logic_vector(s0)) -
                            signed("00" & std_logic_vector(s1)) -
                            signed("00" & std_logic_vector(s2)) +
                            signed("00" & sample_in), 2), SAMPLE_WIDTH+1));
                        spectral_idx <= spectral_cnt;
                        result_valid <= '1';

                        if spectral_cnt = SPECTRAL_POSITIONS-1 then
                            spectral_cnt <= 0;
                            frame_valid  <= '1';
                        else
                            spectral_cnt <= spectral_cnt + 1;
                        end if;
                end case;

                state_idx <= state_idx + 1;
            end if;
        end if;
    end process;
end architecture;
