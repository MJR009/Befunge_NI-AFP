{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/Controls.hs
Description: Bar with interactive elements for programs
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module GUI.Controls (controlUI) where

import Control.Lens
import Monomer
import TextShow
import Types

-- | TODO
--
-- TODO details
controlUI ::
    AppModel ->
    WidgetNode AppModel AppEvent
controlUI model =
    let coordinates = (show (model ^. posX)) ++ ", " ++ (show (model ^. posY))
     in hstack
            [ spacer,
              textField_ instruction [maxLength 1]
                `styleBasic` [width 30]
                `nodeEnabled` (model ^. mode == Edit),
              spacer,
              button "ENTER" EnteredInstruction
                `nodeEnabled` (model ^. mode == Edit),
              filler,
              button "Edit" EditButton
                `nodeEnabled` (model ^. mode /= Edit),
              spacer,
              button "Step" StepButton
                `nodeEnabled` (model ^. mode /= Step),
              spacer,
              label $ " Program counter: " <> showt coordinates,
              spacer
            ]
