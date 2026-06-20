{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/Controls.hs
Description: Bar with interactive elements for programs
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

Most of the application interaction is done via button inputs in this bar.
-}
module GUI.Controls (controlUI) where

import Control.Lens
import qualified Data.Map as Map
import qualified Data.Text as T
import Monomer
import TextShow
import Types

-- | Interactive elements of the application control bar.
controlUI ::
    AppModel ->
    WidgetNode AppModel AppEvent
controlUI model =
    let coordinates = (show (model ^. posX)) ++ ", " ++ (show (model ^. posY))
        labelTextSize = 11
     in hstack
            [ spacer,
              -- zoom on the currently selected cell
              label (showCurrentChar model)
                `styleBasic` [ width 30,
                               bgColor darkGray,
                               border 1 gray,
                               textCenter
                             ]
                `nodeEnabled` False,
              spacer,
              -- file system interaction
              button "Save as" SaveAsDialog
                `styleBasic` [textSize 10]
                `nodeEnabled` (model ^. mode == Edit && model ^. isInteractionActive == True),
              spacer,
              button "Open" OpenDialog
                `styleBasic` [textSize 10, height 5]
                `nodeEnabled` (model ^. mode == Edit && model ^. isInteractionActive == True),
              spacer_ [width 65],
              -- program run mode triggers
              button "Edit" StopInterpretation
                `nodeEnabled` (model ^. mode /= Edit && model ^. mode /= Run && model ^. isInteractionActive == True),
              spacer,
              button "Walk" InterpreterStepMode
                `nodeEnabled` (model ^. mode /= Step && model ^. mode /= Run && model ^. isInteractionActive == True),
              button "STEP" MakeStep
                `styleBasic` [textSize 10, textCenter]
                `nodeEnabled` (model ^. mode == Step && model ^. isInteractionActive == True),
              spacer,
              button "Run" InterpreterRunMode
                `nodeEnabled` (model ^. mode /= Run && model ^. mode /= Step && model ^. isInteractionActive == True),
              button "STOP" StopInterpretation -- same functionality
                `styleBasic` [textSize 10]
                `nodeEnabled` (model ^. mode == Run && model ^. isInteractionActive == True),
              spacer_ [width 5],
              -- interval length setting
              numericField intervalSetting
                `styleBasic` [width 70]
                `nodeEnabled` (model ^. mode /= Run && model ^. mode /= Step && model ^. isInteractionActive == True),
              spacer_ [width 5],
              label "[s]" `styleBasic` [textColor gray],
              spacer_ [width 5],
              -- runtime information section
              vstack
                [ label
                    (" Program counter: " <> showt coordinates)
                    `styleBasic` [textSize labelTextSize],
                  label
                    (" Direction: " <> showStep model)
                    `styleBasic` [textSize labelTextSize],
                  label
                    (" Mode: " <> showMode model)
                    `styleBasic` [textSize labelTextSize]
                ],
              filler
            ]

showStep :: AppModel -> T.Text
showStep model =
    if model ^. mode == Edit
        then ""
        else case model ^. direction of
            DirUp -> "^"
            DirDown -> "v"
            DirLeft -> "<"
            DirRight -> ">"

showMode :: AppModel -> T.Text
showMode model =
    if model ^. mode == Edit
        then ""
        else
            if (model ^. interpreterMode) == NormalMode
                then "normal mode"
                else "string mode"

showCurrentChar :: AppModel -> T.Text
showCurrentChar model =
    let x = model ^. posX
        y = model ^. posY
        c = Map.findWithDefault ' ' (x, y) (model ^. playfield)
     in T.singleton c
