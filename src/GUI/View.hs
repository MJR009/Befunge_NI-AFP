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

import Control.Lens
import GUI.IOfields (ioFieldsUI)
import GUI.Playfield (buildPlayfield)
import GUI.Stack (stackUI)
import Monomer
import TextShow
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
        coordinates = (show (model ^. posX)) ++ ", " ++ (show (model ^. posY))
        windowLayout =
            vstack
                [ buildPlayfield model,
                  spacer,
                  ioFieldsUI,
                  spacer,
                  stackUI model,
                  spacer `styleBasic` [height 34], -- workaround to make the stack scrollable
                  filler,
                  label $ " Program counter: " <> showt coordinates,
                  spacer
                ]
                `styleBasic` [padding 10]
        widgetTree = keystroke keyboardInteract windowLayout
