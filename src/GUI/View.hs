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
        widgetTree =
            vstack
                [ buildPlayfield model,
                  spacer,
                  hstack
                    [ label $ "Click count: " <> showt ((show (model ^. posX)) ++ ", " ++ (show (model ^. posY))),
                      spacer,
                      button "x++" Increment,
                      spacer,
                      button "y++" Decrement
                    ]
                ]
                `styleBasic` [padding 10]
