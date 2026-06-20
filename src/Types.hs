{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Types.hs
Description: Type descriptions for the application
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Types
    ( module Model,
      AppEvent (..),
      MoveDirection (..),
      keyboardInteract,
      placeholderChar,
      playfieldWidth,
      playfieldHeight,
      emptyPlayfield,
    )
where

import qualified Data.Map as Map
import Data.Text
import Model

-- | Events used to pass messages between GUI and the interpreter.
data AppEvent
    = -- | Event occuring when the program is started, setting focus to the playfield.
      AppInit
    | -- | Placeholder event. Also used when saving a file, which only has a side effect.
      Nop
    | -- | Set program counter to the playfield coordinate clicked.
      SetPos Int Int
    | -- | Shift program counter according to the arrow key or other special key pressed.
      ShiftPos MoveDirection
    | -- | Same as ShiftPos, but also defaults the previously selected cell. Used for backspace and delete.
      ShiftAndErase MoveDirection
    | -- | Transform the model into an editable state, ready to be ran from the start.
      StopInterpretation
    | -- | Transform the model into a state allowing the program to be stepped through.
      InterpreterStepMode
    | -- | Transform the model into a state allowing the program to be stepped on a timer.
      InterpreterRunMode
    | -- | Event which actually performs the currently selected instruction, advancing program execution.
      MakeStep
    | -- | When running, this event is used to make step and prepare the next one after the given time.
      RunModeTimerStep
    | -- | Changes the execution direction randomly. This is need for the '?' instruction.
      RandomDirection Int
    | -- | Updates the selected position in the playfield the written character.
      UpdateEnteredCharacter Text
    | -- | Opens the tinyfiledialogs "Save as" window.
      SaveAsDialog
    | -- | Actually processes the file saving to the path gotten from the previous SaveAsDialog event.
      SaveFile (Maybe Text)
    | -- | Opens the tinyfiledialogs "Open" window.
      OpenDialog
    | -- | Loads a program from the path gotten from OpenDialog event.
      OpenFile (Maybe [Text])
    | -- | After opening a file, this event updates the playfield to the new one.
      UpdatePlayfield Playfield
    deriving (Eq, Show)

-- | Parameters used to desribe the direction a certain action occurs (like shift or move during interpretation).
data MoveDirection
    = MoveUp
    | MoveDown
    | MoveLeft
    | MoveRight
    deriving (Eq, Show)

-- | Special keayboard interactions and their associated monomer events they invoke.
keyboardInteract :: [(Text, AppEvent)]
keyboardInteract =
    [ ("Up", ShiftPos MoveUp),
      ("Down", ShiftPos MoveDown),
      ("Left", ShiftPos MoveLeft),
      ("Right", ShiftPos MoveRight),
      ("Backspace", ShiftAndErase MoveLeft),
      ("Delete", ShiftAndErase MoveRight),
      ("Enter", ShiftPos MoveDown)
    ]

-- | Character denoting the default state of a cell.
placeholderChar :: Char
placeholderChar = ' '

playfieldWidth :: Int
playfieldWidth = 80

playfieldHeight :: Int
playfieldHeight = 25

-- | Initial playfield.
emptyPlayfield :: Playfield
emptyPlayfield =
    Map.fromList
        [ ((x, y), placeholderChar) | x <- [0 .. (playfieldWidth - 1)], y <- [0 .. (playfieldHeight - 1)]
        ]
