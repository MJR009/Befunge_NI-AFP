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
    ( AppModel (..),
      playfield,
      posX,
      posY,
      programInput,
      programOutput,
      programStack,
      getCell,
    )
where

import Control.Lens
import qualified Data.Map as Map
import Data.Text

-- | Model desription
--
-- TODO details
data AppModel = AppModel
    { _playfield :: Map.Map (Int, Int) Char,
      _posX :: Int,
      _posY :: Int,
      _programInput :: Text,
      _programOutput :: Text,
      _programStack :: [Char]
    }
    deriving (Eq, Show)

makeLenses ''AppModel

-- | TODO
--
-- TODO details
getCell :: Int -> Int -> AppModel -> Char
getCell x y model = case Map.lookup (x, y) (model ^. playfield) of
    Just c -> c
    Nothing -> '\0'
