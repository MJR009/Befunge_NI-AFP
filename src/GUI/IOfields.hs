{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/IOfields.hs
Description: Text areas for program input and output.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

The input field is designed to be generally interactive. The output field
is the same with the exception that it is read only. It can nontheless still be
scrolled, copied from and generally interacted with.
-}
module GUI.IOfields (ioFieldsUI) where

import Control.Lens
import Monomer
import Types

fieldWidth :: Double
fieldWidth = 300

fieldHeight :: Double
fieldHeight = 72

-- | Definition of IO field visuals.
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
          textArea_
            programOutput
            [readOnly]
            `styleBasic` [width fieldWidth, height fieldHeight]
            `nodeEnabled` (model ^. mode == Edit && model ^. isInteractionActive == True),
          spacer
        ]
