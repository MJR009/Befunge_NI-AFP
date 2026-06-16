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
      placeholderChar,
      playfieldWidth,
      playfieldHeight,
    )
where

import Model

-- | Events used to pass messages between GUI and the interpreter
data AppEvent
    = AppInit
    | Increment
    | Decrement
    deriving (Eq, Show)

placeholderChar :: Char
placeholderChar = ' '

playfieldWidth :: Int
playfieldWidth = 80

playfieldHeight :: Int
playfieldHeight = 25
