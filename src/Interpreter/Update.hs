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
import TextShow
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
    AppInit ->
        [ SetFocusOnKey "cell_0_0_key"
        ]
    SetPos x y ->
        let cellKey = "cell_" <> showt x <> "_" <> showt y <> "_key"
         in if model ^. mode == Edit
                then
                    [ Model (posX .~ x $ posY .~ y $ model),
                      SetFocusOnKey (WidgetKey cellKey)
                    ]
                else []
    ShiftPos d ->
        if model ^. mode == Edit
            then
                let newModel =
                        case d of
                            MoveUp -> posY %~ shiftUp $ model
                            MoveDown -> posY %~ shiftDown $ model
                            MoveLeft -> posX %~ shiftLeft $ model
                            MoveRight -> posX %~ shiftRight $ model
                    cellKey = "cell_" <> showt (newModel ^. posX) <> "_" <> showt (newModel ^. posY) <> "_key"
                 in [Model newModel, SetFocusOnKey (WidgetKey cellKey)]
            else []
    StopInterpretation ->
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
    InterpretationModeActivate newMode ->
        [ Model
            ( mode .~ newMode $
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
    UpdateEnteredCharacter input ->
        let x = model ^. posX
            y = model ^. posY
            newX = shiftRight x
            c =
                case T.uncons input of
                    Just (character, _) -> character
                    Nothing -> placeholderChar
            cellKey = "cell_" <> showt newX <> "_" <> showt y <> "_key"
         in [ Model
                ( playfield %~ Map.insert (x, y) c $
                    posX %~ shiftRight $
                        instruction .~ T.empty $
                            model
                ),
              SetFocusOnKey (WidgetKey cellKey)
            ]
    TMP -> []
