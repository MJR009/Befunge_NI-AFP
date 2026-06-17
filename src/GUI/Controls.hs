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
import qualified Data.Text as T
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
        labelTextSize = 11
     in hstack
            [ spacer,
              textField_ instruction [maxLength 1]
                `styleBasic` [width 30]
                `nodeEnabled` (model ^. mode == Edit),
              spacer,
              button "ENTER" EnteredInstruction
                `nodeEnabled` (model ^. mode == Edit),
              filler,
              button "Edit" EditModeButton
                `nodeEnabled` (model ^. mode /= Edit),
              spacer,
              button "Walk" StepModeButton
                `nodeEnabled` (model ^. mode /= Step),
              button "STEP" MakeStep
                `nodeEnabled` (model ^. mode == Step),
              spacer,
              vstack
                [ label
                    (" Program counter: " <> showt coordinates)
                    `styleBasic` [textSize labelTextSize],
                  label
                    (" Direction: " <> (T.singleton $ showStep model))
                    `styleBasic` [textSize labelTextSize],
                  label
                    (" Mode: " <> showMode model)
                    `styleBasic` [textSize labelTextSize]
                ],
              spacer
            ]

showStep :: AppModel -> Char
showStep model =
    if model ^. mode == Edit
        then placeholderChar
        else case model ^. direction of
            DirUp -> '^'
            DirDown -> 'v'
            DirLeft -> '<'
            DirRight -> '>'

showMode :: AppModel -> T.Text
showMode model =
    if model ^. mode == Edit
        then ""
        else
            if (model ^. interpreterMode) == NormalMode
                then "normal mode"
                else "string mode"
