library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fsm_spi is
port(
    clk, rst, tx_enable : in  std_logic;
    mosi, ss, sclk      : out std_logic
);
end entity;

architecture logic_flow of fsm_spi is

type state is (st_idle, st_txmt);
signal present_state, next_state : state;
signal spi_sclk: std_logic:='0';

-- 24-bit words
type data_array is array (0 to 11) of std_logic_vector(23 downto 0);

constant tx_data : data_array := (
    x"000081",      
    x"000018",
    x"040055",
    x"003860",
    x"002F7F",
    x"00362D",
    x"003706",
    x"003142",
    x"001C00",
    x"002036",
    x"002135",
    x"002802"
);

signal bit_index  : integer range 0 to 23 := 0;
signal word_index : integer range 0 to 11 := 0;

begin

-- SPI clock
---sclk <= clk;

------------------------------------------------
-- State Register
------------------------------------------------

p_cdiv : process(clk, rst)
begin
    if rst = '0' then
        spi_sclk <= '0';

    elsif rising_edge(clk) then
        spi_sclk <= not spi_sclk;
    end if;
end process;

sclk <= spi_sclk;















p1 : process(spi_sclk, rst)
begin
    if rst = '0' then
        present_state <= st_idle;
        bit_index     <= 0;
        word_index    <= 0;

    elsif falling_edge(spi_sclk) then
        present_state <= next_state;

        if present_state = st_txmt then

            if bit_index = 23 then
                bit_index <= 0;

                if word_index = 11 then
                    word_index <= 0;   -- loop
                else
                    word_index <= word_index + 1;
                end if;

            else
                bit_index <= bit_index + 1;
            end if;

        end if;
    end if;
end process;

------------------------------------------------
-- Output & Next State Logic
------------------------------------------------
p2 : process(present_state, tx_enable, bit_index, word_index)
begin
    case present_state is

        when st_idle =>
            ss   <= '1';
            mosi <= '0';

            if tx_enable = '1' then
                next_state <= st_txmt;
            else
                next_state <= st_idle;
            end if;

        when st_txmt =>
            ss <= '0';

            -- MSB first (bit23 ? bit0)
            mosi <= tx_data(word_index)(23 - bit_index);

            if bit_index = 23 then
                next_state <= st_idle;
            else
                next_state <= st_txmt;
            end if;

    end case;
end process;

end logic_flow;
