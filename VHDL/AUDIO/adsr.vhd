library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity adsr is
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        sample_tick  : in  std_logic;
        gate          : in  std_logic;
        retrigger     : in  std_logic;
        attack_sel    : in  std_logic_vector(1 downto 0);
        decay_sel     : in  std_logic_vector(1 downto 0);
        sustain_sel   : in  std_logic_vector(1 downto 0);
        release_sel   : in  std_logic_vector(1 downto 0);
        envelope      : out unsigned(15 downto 0)
    );
end entity;

architecture rtl of adsr is
    type env_state_t is (IDLE, ATTACK, DECAY, SUSTAIN, RELEASE);
    signal state : env_state_t := IDLE;
    signal env_level : integer range 0 to 32767 := 0;
    signal release_step_reg : integer range 1 to 32767 := 1;

    function attack_samples(sel : std_logic_vector(1 downto 0)) return integer is
    begin
        case sel is
            when "00" => return 240;    -- 5 ms
            when "01" => return 960;    -- 20 ms
            when "10" => return 2400;   -- 50 ms
            when others => return 4800; -- 100 ms
        end case;
    end function;

    function decay_samples(sel : std_logic_vector(1 downto 0)) return integer is
    begin
        case sel is
            when "00" => return 480;    -- 10 ms
            when "01" => return 1440;   -- 30 ms
            when "10" => return 2880;   -- 60 ms
            when others => return 4800; -- 100 ms
        end case;
    end function;

    function release_samples(sel : std_logic_vector(1 downto 0)) return integer is
    begin
        case sel is
            when "00" => return 480;     -- 10 ms
            when "01" => return 2400;    -- 50 ms
            when "10" => return 4800;    -- 100 ms
            when others => return 12000; -- 250 ms
        end case;
    end function;

    function sustain_level(sel : std_logic_vector(1 downto 0)) return integer is
    begin
        case sel is
            when "00" => return 8192;   -- 25 %
            when "01" => return 16384;  -- 50 %
            when "10" => return 24576;  -- 75 %
            when others => return 32767;-- 100 %
        end case;
    end function;
begin
    envelope <= to_unsigned(env_level, 16);

    process(clk, reset_n)
        variable target_v : integer;
        variable step_v   : integer;
        variable n_v      : integer;
    begin
        if reset_n = '0' then
            state <= IDLE;
            env_level <= 0;
            release_step_reg <= 1;
        elsif rising_edge(clk) then
            if retrigger = '1' then
                state <= ATTACK;
                env_level <= 0;
            elsif gate = '1' and state = IDLE then
                state <= ATTACK;
            elsif gate = '0' and (state = ATTACK or state = DECAY or state = SUSTAIN) then
                n_v := release_samples(release_sel);
                step_v := (env_level + n_v - 1) / n_v;
                if step_v < 1 then step_v := 1; end if;
                release_step_reg <= step_v;
                state <= RELEASE;
            end if;

            if sample_tick = '1' and retrigger = '0' then
                case state is
                    when IDLE =>
                        env_level <= 0;

                    when ATTACK =>
                        n_v := attack_samples(attack_sel);
                        step_v := (32767 + n_v - 1) / n_v;
                        if step_v < 1 then step_v := 1; end if;
                        if env_level >= 32767 - step_v then
                            env_level <= 32767;
                            state <= DECAY;
                        else
                            env_level <= env_level + step_v;
                        end if;

                    when DECAY =>
                        target_v := sustain_level(sustain_sel);
                        if env_level <= target_v then
                            env_level <= target_v;
                            state <= SUSTAIN;
                        else
                            n_v := decay_samples(decay_sel);
                            step_v := (32767 - target_v + n_v - 1) / n_v;
                            if step_v < 1 then step_v := 1; end if;
                            if env_level <= target_v + step_v then
                                env_level <= target_v;
                                state <= SUSTAIN;
                            else
                                env_level <= env_level - step_v;
                            end if;
                        end if;

                    when SUSTAIN =>
                        env_level <= sustain_level(sustain_sel);
                        if gate = '0' then
                            state <= RELEASE;
                        end if;

                    when RELEASE =>
                        if env_level <= release_step_reg then
                            env_level <= 0;
                            state <= IDLE;
                        else
                            env_level <= env_level - release_step_reg;
                        end if;
                end case;
            end if;
        end if;
    end process;
end architecture;
