{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/View.hs
Description: User interface logic
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module GUI.View (buildUI) where

import GUI.Controls (controlUI)
import GUI.IOfields (ioFieldsUI)
import GUI.Playfield (buildPlayfield)
import GUI.Stack (stackUI)
import Monomer
import Types

-- | Standard interface builder for a Monomer application
--
-- TODO details
buildUI ::
    WidgetEnv AppModel AppEvent ->
    AppModel ->
    WidgetNode AppModel AppEvent
buildUI _ model = widgetTree
    where
        windowLayout =
            vstack
                [ buildPlayfield model,
                  spacer,
                  ioFieldsUI model,
                  spacer,
                  stackUI model,
                  spacer `styleBasic` [height 16], -- workaround padding to make the stack scrollable
                  filler,
                  controlUI model,
                  spacer
                ]
                `styleBasic` [padding 10]
        widgetTree = keystroke keyboardInteract windowLayout
