{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/IOfields.hs
Description: Text areas for program input and output
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module GUI.IOfields (ioFieldsUI) where

import Control.Lens
import Monomer
import Types

fieldWidth :: Double
fieldWidth = 300

fieldHeight :: Double
fieldHeight = 72

-- | TODO
--
-- TODO details
ioFieldsUI ::
    AppModel ->
    WidgetNode AppModel AppEvent
ioFieldsUI model =
    hstack
        [ spacer,
          label "Input: ",
          textArea programInput
            `styleBasic` [width fieldWidth, height fieldHeight]
            `nodeEnabled` (model ^. mode == Edit && model ^. isInteractionActive == True),
          spacer,
          label "Output: ",
          textArea_ programOutput [readOnly]
            `styleBasic` [width fieldWidth, height fieldHeight]
            `nodeEnabled` (model ^. mode == Edit && model ^. isInteractionActive == True),
          spacer
        ]
