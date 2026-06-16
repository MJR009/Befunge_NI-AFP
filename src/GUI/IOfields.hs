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

import Monomer
import Types

fieldWidth :: Double
fieldWidth = 300

fieldHeight :: Double
fieldHeight = 80

-- | TODO
--
-- TODO details
ioFieldsUI :: WidgetNode AppModel AppEvent
ioFieldsUI =
    hstack
        [ spacer,
          label "Input: ",
          textArea programInput
            `styleBasic` [width fieldWidth, height fieldHeight],
          spacer,
          label "Output: ",
          textArea programOutput
            `nodeEnabled` False
            `styleBasic` [width fieldWidth, height fieldHeight],
          spacer
        ]
