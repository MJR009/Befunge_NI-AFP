{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Model.hs
Description: Runtime representation of the applications internal state.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Model
    ( ProgramMode (..),
      Direction (..),
      InterpreterMode (..),
      AppModel (..),
      Playfield,
      playfield,
      posX,
      posY,
      programInput,
      programOutput,
      programStack,
      instruction,
      mode,
      direction,
      interpreterMode,
      originalInput,
      originalPlayfield,
      isTimerRunning,
      intervalSetting,
      isInteractionActive,
    )
where

import Control.Lens
import qualified Data.Map as Map
import Data.Text

-- | Enumeration of possible application states.
--
-- Persice control option of each of the modes can be viewed in README.md.
data ProgramMode
    = -- | Navigate the playfield, enter program input and run programs.
      Edit
    | -- | Step through the program one instruction at a time.
      Step
    | -- | Run program stepping through on a timer
      Run
    deriving (Eq, Show)

-- | Enumeration of possible program counter movement directions.
data Direction
    = DirUp
    | DirDown
    | DirLeft
    | DirRight
    deriving (Eq, Show)

-- | Possible interpratation modes.
data InterpreterMode
    = NormalMode
    | StringMode
    deriving (Eq, Show)

-- | Internal representation of the playfield.
--
-- Using Map allows very simple simulated indexing by using a key in the form
-- (x, y). The application ensures that all needed cells in the range of the
-- playfield are present.
type Playfield = Map.Map (Int, Int) Char

-- | Model representing runtime state of the application.
data AppModel = AppModel
    { -- | current playfield
      _playfield :: Playfield,
      -- | program counter column coordinate
      _posX :: Int,
      -- | program counter row coordinate
      _posY :: Int,
      -- | program input field contents
      _programInput :: Text,
      -- | program output field contents
      _programOutput :: Text,
      -- | runtime stack contents
      _programStack :: [Int],
      -- | buffer holding the currently written instruction to the playfield
      _instruction :: Text,
      -- | current application execution mode
      _mode :: ProgramMode,
      -- | current program counter movement direction
      _direction :: Direction,
      -- | currently active interpreter mode
      _interpreterMode :: InterpreterMode,
      -- | backup of the input field to be restored after the current interpretation run ends
      _originalInput :: Text,
      -- | playfield backup to be restored after the current interpretation run
      _originalPlayfield :: Playfield,
      -- | predicate used to check whether to continue creating stepping producer in run mode
      _isTimerRunning :: Bool,
      -- | currently chosen step interval length in run mode
      _intervalSetting :: Double,
      -- | toggle for all program interaction used when interacting with file system
      _isInteractionActive :: Bool
    }
    deriving (Eq, Show)

makeLenses ''AppModel
