{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Interpreter/Update.hs
Description: Event handling and model update functionality
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module Interpreter.Update (handleEvent) where

import Control.Lens
import Model
import Monomer
import Types

-- | Standard event handle for Monomer application
--
-- TODO details
handleEvent ::
    WidgetEnv AppModel AppEvent ->
    WidgetNode AppModel AppEvent ->
    AppModel ->
    AppEvent ->
    [AppEventResponse AppModel AppEvent]
handleEvent _ _ model evt = case evt of
    AppInit -> []
    AppIncrease -> [Model (model & clickCount +~ 1)]
    AppDecrease -> [Model (model & clickCount -~ 1)]
