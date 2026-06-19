{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Model.hs
Description: Runtime representation of the applications internal state
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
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

-- | TODO
--
-- TODO details
data ProgramMode
    = Edit
    | Step
    | Run
    deriving (Eq, Show)

-- | TODO
--
-- TODO details
data Direction
    = DirUp
    | DirDown
    | DirLeft
    | DirRight
    deriving (Eq, Show)

-- | TODO
--
-- TODO details
data InterpreterMode
    = NormalMode
    | StringMode
    deriving (Eq, Show)

-- | TODO
type Playfield = Map.Map (Int, Int) Char

-- | Model desription
--
-- TODO details
data AppModel = AppModel
    { -- | TODO
      _playfield :: Playfield,
      -- | TODO
      _posX :: Int,
      _posY :: Int,
      _programInput :: Text,
      _programOutput :: Text,
      _programStack :: [Int],
      _instruction :: Text,
      _mode :: ProgramMode,
      _direction :: Direction,
      _interpreterMode :: InterpreterMode,
      _originalInput :: Text,
      _originalPlayfield :: Playfield,
      _isTimerRunning :: Bool,
      _intervalSetting :: Double,
      _isInteractionActive :: Bool
    }
    deriving (Eq, Show)

makeLenses ''AppModel
