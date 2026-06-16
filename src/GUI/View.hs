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
import GUI.Playfield (buildPlayfield)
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
        widgetTree =
            keyboardInteract $
                vstack
                    [ buildPlayfield model,
                      spacer,
                      hstack
                        [ label $ "Position: " <> showt coordinates
                        ]
                    ]
                    `styleBasic` [padding 10]

-- | TODO
--
-- TODO details
keyboardInteract :: WidgetNode s AppEvent -> WidgetNode s AppEvent
keyboardInteract =
    keystroke
        [ ("Up", ShiftPos MoveUp),
          ("Down", ShiftPos MoveDown),
          ("Left", ShiftPos MoveLeft),
          ("Right", ShiftPos MoveRight)
        ]
