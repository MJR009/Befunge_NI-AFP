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
      clickCount,
    )
where

import Control.Lens

-- | Model desription
--
-- TODO details
newtype AppModel = AppModel
    { _clickCount :: Int
    }
    deriving (Eq, Show)

makeLenses ''AppModel
