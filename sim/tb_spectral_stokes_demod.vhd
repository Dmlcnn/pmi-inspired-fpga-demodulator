library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_spectral_stokes_demod is
end entity;

architecture sim of tb_spectral_stokes_demod is
    constant SAMPLE_WIDTH       : positive := 12;
    constant SPECTRAL_POSITIONS : positive := 6;

    signal clk           : std_logic := '0';
    signal rst_n         : std_logic := '0';
    signal sample_valid  : std_logic := '0';
    signal sample_in     : std_logic_vector(SAMPLE_WIDTH-1 downto 0) := (others => '0');
    signal result_valid  : std_logic;
    signal spectral_idx : integer range 0 to SPECTRAL_POSITIONS-1;
    signal stokes_i      : std_logic_vector(SAMPLE_WIDTH-1 downto 0);
    signal stokes_q      : std_logic_vector(SAMPLE_WIDTH downto 0);
    signal stokes_u      : std_logic_vector(SAMPLE_WIDTH downto 0);
    signal stokes_v      : std_logic_vector(SAMPLE_WIDTH downto 0);
    signal frame_valid   : std_logic;

    procedure send_sample(
        signal clk_s  : in  std_logic;
        signal data_s : out std_logic_vector(SAMPLE_WIDTH-1 downto 0);
        signal valid_s: out std_logic;
        value         : in  natural
    ) is
    begin
        wait until falling_edge(clk_s);
        data_s  <= std_logic_vector(to_unsigned(value, SAMPLE_WIDTH));
        valid_s <= '1';
        wait until falling_edge(clk_s);
        valid_s <= '0';
    end procedure;

    procedure send_cycle(
        signal clk_s  : in  std_logic;
        signal data_s : out std_logic_vector(SAMPLE_WIDTH-1 downto 0);
        signal valid_s: out std_logic;
        i_value        : in  natural;
        q_value        : in  natural;
        u_value        : in  natural;
        v_value        : in  natural
    ) is
    begin
        send_sample(clk_s, data_s, valid_s, i_value + q_value + u_value + v_value);
        send_sample(clk_s, data_s, valid_s, i_value + q_value - u_value - v_value);
        send_sample(clk_s, data_s, valid_s, i_value - q_value + u_value - v_value);
        send_sample(clk_s, data_s, valid_s, i_value - q_value - u_value + v_value);
    end procedure;
begin
    dut : entity work.spectral_stokes_demod
        generic map (
            SAMPLE_WIDTH       => SAMPLE_WIDTH,
            SPECTRAL_POSITIONS => SPECTRAL_POSITIONS
        )
        port map (
            clk           => clk,
            rst_n         => rst_n,
            sample_valid  => sample_valid,
            sample_in     => sample_in,
            result_valid  => result_valid,
            spectral_idx => spectral_idx,
            stokes_i      => stokes_i,
            stokes_q      => stokes_q,
            stokes_u      => stokes_u,
            stokes_v      => stokes_v,
            frame_valid   => frame_valid
        );

    clk <= not clk after 5 ns;

    stimulus : process
        variable i_expected : natural;
    begin
        rst_n <= '0';
        wait for 20 ns;
        rst_n <= '1';

        for channel in 0 to SPECTRAL_POSITIONS-1 loop
            i_expected := 1000 + channel * 100;
            send_cycle(clk, sample_in, sample_valid,
                       i_expected, 100, 50, 25);
            wait for 0 ns;

            assert result_valid = '1'
                report "result_valid missing" severity failure;
            assert spectral_idx = channel
                report "wrong spectral index" severity failure;
            assert to_integer(unsigned(stokes_i)) = i_expected
                report "wrong I result" severity failure;
            assert to_integer(signed(stokes_q)) = 100
                report "wrong Q result" severity failure;
            assert to_integer(signed(stokes_u)) = 50
                report "wrong U result" severity failure;
            assert to_integer(signed(stokes_v)) = 25
                report "wrong V result" severity failure;

            if channel = SPECTRAL_POSITIONS-1 then
                assert frame_valid = '1'
                    report "frame_valid missing at frame end" severity failure;
            else
                assert frame_valid = '0'
                    report "early frame_valid" severity failure;
            end if;
        end loop;

        report "PASS: six-position spectral frame verified";
        wait;
    end process;
end architecture;
