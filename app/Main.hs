{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: app/Main.hs
Description: Entry point for the Befunge interpreter application
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

The application implements an interpreter of the two dimensional esoteric
programming language Befunge according to its Befunge-93 version.

For functionality description, refer to the included README.md and PROJECT.md files.
For examples, refer to the TODO
-}
module Main (main) where

import qualified Data.Map as Map
import GUI.View (buildUI)
import Interpreter.Update (handleEvent)
import Model
import Monomer
import Types

-- | Original application entry point
--
-- The app needs elements analogical to the Elm MVU architecture
-- to run. Additionally, details are described in the `config`
-- structure, most importantly the initialization function.
--
-- The font used was taken from:
-- https://fonts.google.com/specimen/Courier+Prime?query=courier&preview.script=Latn
main :: IO ()
main = startApp model handleEvent buildUI config
    where
        config =
            [ appWindowTitle "Befunge Interpreter",
              appWindowResizable False,
              appTheme darkTheme,
              appFontDef "Regular" "./assets/fonts/CourierPrime-Regular.ttf",
              appInitEvent AppInit
            ]
        model = initialModel

-- | The form of the model upon application start. For meaing of each argument, refer to the AppModel.
initialModel :: AppModel
initialModel = AppModel emptyPlayfield 0 0 "" "" [] "" Edit DirRight NormalMode "" emptyPlayfield False 0.5 True

-- | Initial playfield.
emptyPlayfield :: Playfield
emptyPlayfield =
    Map.fromList
        [ ((x, y), placeholderChar) | x <- [0 .. (playfieldWidth - 1)], y <- [0 .. (playfieldHeight - 1)]
        ]
