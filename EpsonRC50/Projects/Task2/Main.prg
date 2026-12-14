' ============================================================
' Task 2 - Alternating stack of tokens and blocks
'
' Picks tokens and blocks straight from their infeed stacks and
' builds ONE stack on a free spot of the plate (point Stack_Pos),
' alternating block / token / block / token ...
'
' Gripper: On 8 = grip, Off 8 = release (same as Task1v3)
'
' BEFORE FIRST RUN: teach point Stack_Pos in the Robot Manager
' (Points tab, label "Stack_Pos"): pick up a block, jog to any free
' spot on the plate and lower it until the block just rests on the
' plate, then teach. Same orientation (U) as at the infeed.
'
' Settings to check before running are marked >>>
' ============================================================

' --- Settings ----------------------------------------------
Integer Pairs            ' number of block+token pairs to stack
Boolean StartWithToken   ' False: block at the bottom of the stack
Double TokenHeight       ' thickness of one token [mm]
Double BlockHeight       ' thickness of one block [mm]
Double PlaceClear        ' release this far above the resting height [mm]
Double ApproachZ         ' approach / retract height above the stack top [mm]

' --- State -------------------------------------------------
Integer TokensLeft       ' items still on the token infeed
Integer BlocksLeft       ' items still on the block infeed
Double StackTop          ' current stack height above the plate [mm]

Function main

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
	Pairs = 3              ' items per infeed (Task1v3: 3 each, index 2..0)
	StartWithToken = False ' block at the bottom, as in the reference photo
	TokenHeight = 6.0
	BlockHeight = 6.0
	PlaceClear = 0.5
	ApproachZ = 30.0

	TokensLeft = Pairs
	BlocksLeft = Pairs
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
			Pick_Infeed_Token(TokensLeft - 1)
			Place_Stack(TokenHeight)
			TokensLeft = TokensLeft - 1
		Else
			Print "Level ", Level, ": block"
			Pick_Infeed_Block(BlocksLeft - 1)
			Place_Stack(BlockHeight)
			BlocksLeft = BlocksLeft - 1
		EndIf
	Next Level

	Go Retract_Safe
	Print "Stack done: ", Levels, " parts, height ", StackTop, " mm"

Fend

' ------------------------------------------------------------
' Pick the top part from an infeed stack (motions from Task1v3).
' Idx = index of the top part (0 = bottom one).
' ------------------------------------------------------------
Function Pick_Infeed_Token(Idx As Integer)
	Print "  Picking token from infeed, index ", Idx
	Go Infeed_Token +Z(50 + (Idx * TokenHeight)) CP
	Move Infeed_Token +Z(Idx * TokenHeight)
	On 8
	Wait .5
	Move Infeed_Token +X(-1) +Z(50 + (Idx * TokenHeight)) CP
Fend

Function Pick_Infeed_Block(Idx As Integer)
	Print "  Picking block from infeed, index ", Idx
	Go Infeed_Block +Z(50 + (Idx * BlockHeight)) CP
	Move Infeed_Block +Z(Idx * BlockHeight)
	On 8
	Wait .5
	Move Infeed_Block +X(-1) +Y(1) +Z(50 + (Idx * BlockHeight)) CP
Fend

' ------------------------------------------------------------
' Put the held part on top of the stack.
' Height = thickness of this part, added to the stack afterwards
' ------------------------------------------------------------
Function Place_Stack(Height As Double)
	Print "  Placing on stack at height ", StackTop
	Go Stack_Pos +Z(StackTop + ApproachZ) CP
	SpeedS 100
	Move Stack_Pos +Z(StackTop + PlaceClear)
	Off 8
	Wait .5
	Move Stack_Pos +Z(StackTop + ApproachZ) CP
	SpeedS 500
	StackTop = StackTop + Height
Fend
