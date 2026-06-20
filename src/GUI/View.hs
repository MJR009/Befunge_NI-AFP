{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/View.hs
Description: User interface logic.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

The buildUI function follows the standard format used in Monomer.
This function also resolves special keyboard interaction (arrow keys, etc.)
-}
module GUI.View (buildUI) where

import GUI.Controls (controlUI)
import GUI.IOfields (ioFieldsUI)
import GUI.Playfield (playfieldUI)
import GUI.Stack (stackUI)
import Monomer
import Types

-- | Standard interface builder for a Monomer application.
--
-- The user interface consists of vertically arranged elements defined in
-- separate files, together constituting all the applicationn functionality in
-- a single window.
buildUI ::
    WidgetEnv AppModel AppEvent ->
    AppModel ->
    WidgetNode AppModel AppEvent
buildUI _ model = widgetTree
    where
        windowLayout =
            vstack
                [ playfieldUI model,
                  spacer,
                  ioFieldsUI model,
                  spacer,
                  stackUI model,
                  spacer `styleBasic` [height 35], -- workaround padding to make the stack scrollable,
                  controlUI model,
                  spacer
                ]
                `styleBasic` [padding 10]
        -- keyboard interaction is caught in here
        widgetTree = keystroke keyboardInteract windowLayout
