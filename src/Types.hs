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
    )
where

import Data.Text
import Model

-- | Events used to pass messages between GUI and the interpreter
data AppEvent
    = AppInit
    | Nop
    | SetPos Int Int
    | ShiftPos MoveDirection
    | StopInterpretation
    | InterpreterStepMode
    | InterpreterRunMode
    | MakeStep
    | RunModeTimerStep
    | RandomDirection Int
    | UpdateEnteredCharacter Text
    | SaveAsDialog
    | SaveFile (Maybe Text)
    | OpenDialog
    | OpenFile (Maybe [Text])
    | UpdatePlayfield Playfield
    deriving (Eq, Show)

-- | TODO
data MoveDirection
    = MoveUp
    | MoveDown
    | MoveLeft
    | MoveRight
    deriving (Eq, Show)

-- | TODO
--
-- TODO details
keyboardInteract :: [(Text, AppEvent)]
keyboardInteract =
    [ ("Up", ShiftPos MoveUp),
      ("Down", ShiftPos MoveDown),
      ("Left", ShiftPos MoveLeft),
      ("Right", ShiftPos MoveRight),
      ("Backspace", ShiftPos MoveLeft),
      ("Delete", ShiftPos MoveRight),
      ("Enter", ShiftPos MoveDown)
    ]

placeholderChar :: Char
placeholderChar = ' '

playfieldWidth :: Int
playfieldWidth = 80

playfieldHeight :: Int
playfieldHeight = 25
