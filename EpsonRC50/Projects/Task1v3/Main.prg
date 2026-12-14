Integer Tokens
Integer Blocks
Double TokenHeight
Double BlockHeight
' --- Task 2 (main1) settings / state ---
Integer Pairs            ' number of block+token pairs to stack
Boolean StartWithToken   ' False: block at the bottom of the stack
Double PlaceClear        ' release this far above the resting height [mm]
Double ApproachZ         ' approach / retract height above the stack top [mm]
Double StackTop          ' current stack height above the plate [mm]
Function main

Motor On
Power High
Speed 30
Accel 30, 30
SpeedS 500
AccelS 5000
Tool 1

Tokens = 2
Blocks = 2
TokenHeight = 6.0
BlockHeight = 6.0
Integer TokenID
Integer BlockID

Go Retract_Safe

For TokenID = Tokens To 0 Step -1
	Pick_Infeed_Token()
	Alignment_Token()
	Place_Tray_Token()
Next TokenID

For BlockID = Blocks To 0 Step -1
	Pick_Infeed_Block()
	Alignment_Block()
	' To test the new block alignment: comment the line above, uncomment this one
	'Alignment_Block2()
	Place_Tray_Block()
Next BlockID

Go Retract_Safe

Fend

Function Pick_Infeed_Token
	'Pick Token from Infeed
	Print "Picking Token from Infeed. Token ID = ", Tokens
	Go Infeed_Token +Z(50 + (Tokens * TokenHeight)) CP
	Move Infeed_Token +Z(Tokens * TokenHeight)
	On 8
	Wait .5
	Move Infeed_Token +X(-1) +Z(50 + (Tokens * TokenHeight)) CP
	'Tokens = Tokens - 1
Fend

Function Pick_Infeed_Block
	'Pick Block from Infeed
	Print "Picking Block from Infeed. Block ID = ", Blocks
	Go Infeed_Block +Z(50 + (Blocks * BlockHeight)) CP
	Move Infeed_Block +Z(Blocks * BlockHeight)
	On 8
	Wait .5
	Move Infeed_Block +X(-1) +Y(1) +Z(50 + (Blocks * BlockHeight)) CP
	'Blocks = Blocks - 1
Fend

Function Alignment_Token
	'Alignment Token
	Print "Aligning Token. Token ID = ", Tokens
	Go Align_Token +Z(20) CP
	Move Align_Token
	Off 8
	Move Align_Token +Y(5)
	Move Align_Token +Y(5) +Z(5) CP
	Go Align_Token +Z(5) CP
	Move Align_Token
	On 8
	Wait .5
	Move Align_Token +Z(20) CP
Fend

Function Alignment_Block
	'Alignment Block
	Print "Aligning Block. Block ID = ", Blocks
	Go Align_Block +Z(20) CP
	Move Align_Block
	Off 8
	Move Align_Block -X(5)
	Move Align_Block +Y(5) -X(6) CP
	Move Align_Block +Y(5) -X(6) +Z(20) CP
	Go Align_Block +Z(40) CP
	Move Align_Block
	On 8
	Wait .5
	Move Align_Block +Z(20) CP
Fend

' ------------------------------------------------------------
' Alignment_Block2 - test version (see video at 27-32 s: the block
' turned ~45 deg in the fixture, the regrip missed it, and the robot
' went to the tray empty).
' Changes vs. Alignment_Block:
'  - set the block down slowly instead of dropping it in
'  - push one axis at a time, small steps, instead of a diagonal drag
'  - regrip where the block was pushed to, not at the original point
' Tune PushX / PushY: they should just bring the block against the pins.
' If the block still turns, check the U angle of Align_Block (Robot
' Manager): it must line up with the fixture edges.
' ------------------------------------------------------------
Function Alignment_Block2
	Double PushX
	Double PushY
	PushX = 3.0   ' toward the pin in -X [mm]
	PushY = 3.0   ' toward the pin in +Y [mm]

	Print "Aligning Block (v2). Block ID = ", Blocks
	Go Align_Block +Z(20) CP
	SpeedS 50
	Move Align_Block +Z(2)
	Move Align_Block
	Off 8
	Wait .3

	' Push one axis at a time
	Move Align_Block -X(PushX)
	Move Align_Block -X(PushX) +Y(PushY)

	' Regrip right where we are, then lift straight up
	On 8
	Wait .5
	' If the gripper has a vacuum switch, stop when the block is lost:
	'If Sw(12) = Off Then
	'	Print "Block lost in alignment fixture!"
	'	Quit All
	'EndIf
	Move Align_Block -X(PushX) +Y(PushY) +Z(20) CP
	SpeedS 500
Fend

Function Place_Tray_Token
	'Tray Token
	Print "Placing Token in Tray. Tray Position ID = ", Tokens
	Go Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens) +Z(20) CP
	Move Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens)
	Off 8
	Wait .5
	Move Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens) +Z(50) CP
	Tokens = Tokens - 1
Fend

Function Place_Tray_Block
	'Tray Block
	Print "Placing Block in Tray. Block Position ID = ", Blocks
	Move Tray_Block +X(-.05 * Blocks) +Y(-30. * Blocks) +Z(20) CP
	Move Tray_Block +X(-.05 * Blocks) +Y(-30. * Blocks)
	Off 8
	Wait .5
	Move Tray_Block +X(-.05 * Blocks) +Y(-30. * Blocks) +Z(50) CP
	Blocks = Blocks - 1
Fend

' ============================================================
' TASK 2 - Program 1 (main1): alternating stack of blocks and tokens
'
' Start it as "Program 1" in the Run window / Operator window
' (Task 1 is still "Program 0" = main).
'
' Picks straight from the infeed stacks (no alignment) and builds
' one stack on a free spot of the plate: block / token / block ...
' Reuses Pick_Infeed_Token / Pick_Infeed_Block from Task 1.
'
' BEFORE FIRST RUN: teach point number 20 (label it Stack_Pos) in the
' Robot Manager: pick up a block, jog to a free spot on the plate,
' lower it until the block just rests on the plate, teach as P20.
' ============================================================
Function main1

	Integer Level
	Integer Levels
	Boolean IsToken

	Motor On
	Power High
	Speed 30
	Accel 30, 30
	SpeedS 500
	AccelS 5000
	Tool 1

	' >>> Settings
	Pairs = 3              ' items per infeed stack
	StartWithToken = False ' block at the bottom, as in the reference photo
	TokenHeight = 6.0      ' measure the real part thickness!
	BlockHeight = 6.0
	PlaceClear = 0.5
	ApproachZ = 30.0

	' Pick_Infeed_* use Tokens / Blocks as the index of the top part
	Tokens = Pairs - 1
	Blocks = Pairs - 1
	StackTop = 0.0
	Levels = Pairs * 2

	Go Retract_Safe

	For Level = 0 To Levels - 1
		' Even levels get the starting type, odd levels the other one
		If (Level Mod 2 = 0) Then
			IsToken = StartWithToken
		Else
			IsToken = Not StartWithToken
		EndIf

		If IsToken Then
			Print "Level ", Level, ": token"
			Pick_Infeed_Token()
			Place_Stack(TokenHeight)
			Tokens = Tokens - 1
		Else
			Print "Level ", Level, ": block"
			Pick_Infeed_Block()
			Place_Stack(BlockHeight)
			Blocks = Blocks - 1
		EndIf
	Next Level

	Go Retract_Safe
	Print "Stack done: ", Levels, " parts, height ", StackTop, " mm"

Fend

' Put the held part on top of the stack (P20 = Stack_Pos).
' Height = thickness of this part, added to the stack afterwards
Function Place_Stack(Height As Double)
	Print "  Placing on stack at height ", StackTop
	Go P20 +Z(StackTop + ApproachZ) CP
	SpeedS 100
	Move P20 +Z(StackTop + PlaceClear)
	Off 8
	Wait .5
	Move P20 +Z(StackTop + ApproachZ) CP
	SpeedS 500
	StackTop = StackTop + Height
Fend
