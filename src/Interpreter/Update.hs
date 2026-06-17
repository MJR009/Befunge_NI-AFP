{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Interpreter/Update.hs
Description: Event handling and model update functionality
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module Interpreter.Update (handleEvent) where

import Control.Lens
import qualified Data.Map as Map
import qualified Data.Text as T
import Interpreter.Interpret
import Model
import Monomer
import Types

-- | Standard event handle for Monomer application
--
-- TODO details
handleEvent ::
    WidgetEnv AppModel AppEvent ->
    WidgetNode AppModel AppEvent ->
    AppModel ->
    AppEvent ->
    [AppEventResponse AppModel AppEvent]
handleEvent _ _ model evt = case evt of
    AppInit -> []
    SetPos x y -> if model ^. mode == Edit then [Model (posX .~ x $ posY .~ y $ model)] else []
    ShiftPos d ->
        if model ^. mode /= Edit
            then []
            else case d of
                MoveUp -> [Model (posY %~ shiftUp $ model)]
                MoveDown -> [Model (posY %~ shiftDown $ model)]
                MoveLeft -> [Model (posX %~ shiftLeft $ model)]
                MoveRight -> [Model (posX %~ shiftRight $ model)]
    EnteredInstruction ->
        let x = model ^. posX
            y = model ^. posY
            inst = model ^. instruction
            c = if T.null inst then placeholderChar else T.head inst
         in [ Model (playfield %~ Map.insert (x, y) c $ posX %~ shiftRight $ model)
            ]
    EditModeButton ->
        [ Model
            ( mode .~ Edit $
                interpreterMode .~ NormalMode $
                    programInput .~ (model ^. originalInput) $
                        playfield .~ (model ^. originalPlayfield) $
                            programStack .~ [] $
                                direction .~ DirRight $
                                    model
            )
        ]
    StepModeButton ->
        [ Model
            ( mode .~ Step $
                originalInput .~ (model ^. programInput) $
                    originalPlayfield .~ (model ^. playfield) $
                        posX .~ 0 $
                            posY .~ 0 $
                                programOutput .~ T.empty $
                                    model
            )
        ]
    MakeStep -> interpret model
    RandomDirection idx -> [Model (move $ direction .~ [DirUp, DirDown, DirLeft, DirRight] !! idx $ model)]
