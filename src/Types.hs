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
    )
where

import Model

-- | Events used to pass messages between GUI and the interpreter
data AppEvent
    = AppInit
    | AppIncrease
    | AppDecrease
    deriving (Eq, Show)
