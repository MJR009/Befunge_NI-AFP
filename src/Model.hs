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
    )
where

import Control.Lens
import Data.Map (Map)

-- | Model desription
--
-- TODO details
data AppModel = AppModel
    { _playfield :: Map (Int, Int) Char,
      _posX :: Int,
      _posY :: Int
    }
    deriving (Eq, Show)

makeLenses ''AppModel
