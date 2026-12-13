
XH    - player X position (0 - ?)
$09C3

YH   - player Y position (0 - ?)
$09C4

GUNPOS - gun X? left/right?
$08D6

PLACEIT (place dynamite)
$5366  (LDA STICKCOUNT)

EXPLO (explosion?)
$5218  (LDX LEVCH)

ITSLIT (dynamite lit?)
$53DF  (LDA #$80)

SHOOT1 (check if any bullets?)
       (LDA BULLETCOUNT)
SHOOT2 - actually fire
$1413  (LDA XH)


Temporary to auto launch patch at $0E/0000

stock:
0435: 2C 00 C0 BIT $C000
0438: 10 FB    BPL $0435

patch aztec disk file:
Byte $022035  Block 169D
0435: 22 00 00 0E   EA    JSL $0E/0000

try:
CLC XCE  18 FB 22 00 00 0E EA




OPNUM $8F5         =    monster type?     saw 9,8,6,1   6 = medium spider? C= Scorpion? B=cobra saw jaguar and ground snake on screen too




small snake
small spider
scorpion
cobra
big spider
alligator
cougar
t-rex
killer plant (4 segs?)
aztec warrior 1 
aztec warrior 2
moving floor
