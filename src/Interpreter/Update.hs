{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Interpreter/Update.hs
Description: Event handling and model update functionality.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

The handleEvent function is standard for Monomer and processes all
changes to the application model and other interaction triggered actions.
-}
module Interpreter.Update (handleEvent) where

import Control.Lens
import qualified Data.Map as Map
import qualified Data.Text as T
import Graphics.UI.TinyFileDialogs (openFileDialog, saveFileDialog)
import Interpreter.Files (processFileOpen, processFileSave)
import Interpreter.Interpret (interpret, move, shiftDown, shiftLeft, shiftRight, shiftUp)
import Interpreter.Timer (runTimerProducer)
import Model
import Monomer
import TextShow
import Types

-- | Standard event handle for Monomer application
--
-- Possible events are defined in Types.hs.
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
    Nop -> [] -- do nothing, triggered after file save
    SetPos x y ->
        let cellKey = "cell_" <> showt x <> "_" <> showt y <> "_key"
         in if model ^. mode == Edit && model ^. isInteractionActive == True
                then
                    [ Model (posX .~ x $ posY .~ y $ model),
                      SetFocusOnKey (WidgetKey cellKey)
                    ]
                else []
    ShiftPos d ->
        if model ^. mode == Edit && model ^. isInteractionActive == True
            then
                let newModel =
                        case d of
                            MoveUp -> posY %~ shiftUp $ model
                            MoveDown -> posY %~ shiftDown $ model
                            MoveLeft -> posX %~ shiftLeft $ model
                            MoveRight -> posX %~ shiftRight $ model
                    cellKey = "cell_" <> showt (newModel ^. posX) <> "_" <> showt (newModel ^. posY) <> "_key"
                 in [ Model newModel,
                      SetFocusOnKey (WidgetKey cellKey)
                    ]
            else []
    ShiftAndErase d ->
        if model ^. mode == Edit && model ^. isInteractionActive == True
            then
                let oldX = model ^. posX
                    oldY = model ^. posY
                    newModel =
                        playfield %~ Map.insert (oldX, oldY) placeholderChar -- additional erasure functionality
                            $ ( case d of
                                    MoveUp -> posY %~ shiftUp
                                    MoveDown -> posY %~ shiftDown
                                    MoveLeft -> posX %~ shiftLeft
                                    MoveRight -> posX %~ shiftRight
                              )
                            $ model
                    cellKey = "cell_" <> showt (newModel ^. posX) <> "_" <> showt (newModel ^. posY) <> "_key"
                 in [ Model newModel,
                      SetFocusOnKey (WidgetKey cellKey)
                    ]
            else []
    StopInterpretation ->
        [ Model
            ( mode .~ Edit $
                interpreterMode .~ NormalMode $
                    programInput .~ (model ^. originalInput) $
                        playfield .~ (model ^. originalPlayfield) $
                            programStack .~ [] $
                                direction .~ DirRight $
                                    isTimerRunning .~ False $
                                        model
            )
        ]
    InterpreterStepMode ->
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
    InterpreterRunMode ->
        [ Model
            ( mode .~ Run $
                originalInput .~ (model ^. programInput) $
                    originalPlayfield .~ (model ^. playfield) $
                        posX .~ 0 $
                            posY .~ 0 $
                                programOutput .~ T.empty $
                                    isTimerRunning .~ True $
                                        model
            ),
          Producer (runTimerProducer (model ^. intervalSetting))
        ]
    MakeStep ->
        interpret model
    RunModeTimerStep ->
        if model ^. isTimerRunning -- if running was stopped, do not trigger the next jump
            then interpret model ++ [Producer (runTimerProducer (model ^. intervalSetting))]
            else []
    RandomDirection idx -> [Model (move $ direction .~ [DirUp, DirDown, DirLeft, DirRight] !! idx $ model)] -- '?' instruction processing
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
    SaveAsDialog ->
        [ Task $ do
            saveResult <- saveFileDialog "Save as" "" [] "text files"
            return $ SaveFile saveResult
        ]
            ++ [Model (isInteractionActive .~ False $ model)]
    SaveFile (Just path) ->
        [ Model (isInteractionActive .~ True $ model),
          Task $ processFileSave path (model ^. playfield)
        ]
    SaveFile _ ->
        [ Model (isInteractionActive .~ True $ model)
        ] -- cancel, do nothing
    OpenDialog ->
        [ Task $ do
            openResult <- openFileDialog "Open" "" [] "" False
            return $ OpenFile openResult
        ]
            ++ [Model (isInteractionActive .~ False $ model)]
    OpenFile (Just [path]) ->
        [ Model (isInteractionActive .~ True $ model),
          Task $ processFileOpen path
        ] -- force to open only one file
    OpenFile _ ->
        [ Model (isInteractionActive .~ True $ model)
        ] -- cancel
    UpdatePlayfield pf ->
        [ Model (playfield .~ pf $ model)
        ]
