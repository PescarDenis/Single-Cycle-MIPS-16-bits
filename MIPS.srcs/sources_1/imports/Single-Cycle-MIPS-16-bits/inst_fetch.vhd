library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_arith.all;
  use ieee.std_logic_unsigned.all;

entity inst_fetch is
  port (
    -- inputs
    clk                   : in  std_logic;
    branch_target_address : in  std_logic_vector(15 downto 0);
    jump_address          : in  std_logic_vector(15 downto 0);
    pc_en                 : in  std_logic;
    pc_reset              : in  std_logic;
    -- control signals
    ctrl_jump             : in  std_logic;
    ctrl_pc_src           : in  std_logic;
    -- outputs
    instruction           : out std_logic_vector(15 downto 0);
    pc_plus_one           : out std_logic_vector(15 downto 0)
  );
end inst_fetch;

architecture behavioral of inst_fetch is
    
  signal s_pc_out : std_logic_vector(15 downto 0) :=(others=>'0');
  signal s_mux_jump_out : std_logic_vector(15 downto 0):=(others=>'0');
  signal s_adder_out : std_logic_vector(15 downto 0):=(others=>'0');
  signal s_mux_branch_out : std_logic_vector(15 downto 0):=(others=>'0');
  signal s_data : std_logic_vector(15 downto 0) :=(others=>'0');
    
  type t_rom is array (0 to 255) of std_logic_vector(15 downto 0);
  signal s_rom : t_rom := (
  --R type instructions DONE
        --  opc rs  rt  rd sa func
    b"000_001_010_011_0_000", -- #x0 x"0530" add  $3 <= $1 + $2 x0b02 + x0c03 = x1705
    b"000_110_100_010_0_001", -- #x1 x"1a21" sub  $2 <= $6 - $4 x123f - x0e05 = x043a
    b"000_000_000_111_1_010", -- #x2 x"007a" sll  $7 <= $0 << 1 x0a01 <<   1  = x1402
    b"000_000_000_111_1_011", -- #x3 x"007b" srl  $7 <= $0 >> 1 x0a01 >>   1  = x0500
    b"000_101_010_110_0_100", -- #x4 x"1564" and  $6 <= $5 & $2 x0f06 & x043a = x0402
    b"000_101_010_110_0_101", -- #x5 x"1565" or   $6 <= $5 | $2 x0f06 | x043a = x0f3e 
    b"000_001_011_110_0_110", -- #x6 x"0576" xor  $6 <= $1 xor $3  x"0b02" xor x"0c03" = x"0701" asa zice chatty,daca nu verific eu sa fie xoru ok
    b"000_101_111_011_0_111", -- #x7 x"17b7" slt  $3 <= '1' if $5 < $7 else '0'
    
    --I type instruction
       --  opc rs  rt  imm    
    b"001_111_001_0000101",   -- #x8 x"3c85" addi $1 <= $7 + 5  x0500 + x0005 = x0505
    b"010_000_100_0000000",   -- #x9 x"4200" lw   $4 <= MEM[$0 + 0] x0005 + 0 = x0005
    b"011_000_101_0000000",   -- #xa x"6280" sw   MEM[$0 + 0] <= $5 x0005 + 0 = x0005
    b"100_000_100_0000010",   -- #xb x"8202" beq  $4 == $0 x0005 == x0005 PC + 2
    b"101_000_100_0000010",   -- #xc skip to implement : sb store byte de implementat da mi prea lene
    b"110_111_000_0000011",   -- #xd x"dc03" bgez if $7 > 0  x0005 == x0005 PC + 3
    
    
   -- J Type
  --  opc addr
    b"111_0000000000011",     -- #xe x"e003" j    0003
    b"111_0000000000011",     -- #xe x"e003" j    0003
    b"111_0000000000011",     -- #xe x"e003" j    0003
    b"111_0000000000011",     -- #xe x"e003" j    0003
    b"111_0000000000011",     -- #xe x"e003" j    0003
    others => (others => '1')
  );
  
 
begin

--PC counter implementation

process(clk)
    begin
        if(rising_edge(clk)) then
            if(pc_reset = '1') then
                s_pc_out<= x"0000";
            elsif(pc_en ='1') then
                s_pc_out<= s_mux_jump_out;
             end if;
        end if;
end process;

s_adder_out<= s_pc_out + 1;
s_mux_branch_out<= s_adder_out when ctrl_pc_src = '0' else branch_target_address;
s_mux_jump_out<=s_mux_branch_out when ctrl_jump ='0' else jump_address;

s_data<=s_rom(conv_integer(s_pc_out));
pc_plus_one<=s_adder_out;
instruction<=s_data;


end behavioral;
