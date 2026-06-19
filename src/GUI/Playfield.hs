{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/Playfield.hs
Description: The view of the Befunge playfield grid
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

The playifield is an 80x25 grid of individual cells, each holding one instruction of the program.
-}
module GUI.Playfield (playfieldUI) where

import Control.Lens
import qualified Data.Map as Map
import qualified Data.Text as T
import Monomer
import TextShow
import Types

cellWidth :: Int
cellWidth = 10

cellHeight :: Int
cellHeight = 15

-- | TODO
--
-- TODO details
playfieldUI ::
    AppModel ->
    WidgetNode AppModel AppEvent
playfieldUI model =
    box (vgrid rows)
        `styleBasic` [ width $ fromIntegral (playfieldWidth * cellWidth),
                       height $ fromIntegral (playfieldHeight * cellHeight),
                       border 1.5 black
                     ]
    where
        rows = map row [0 .. (playfieldHeight - 1)]
        row y = hgrid [buildCell x y model | x <- [0 .. (playfieldWidth - 1)]]

-- | TODO
--
-- TODO details
buildCell ::
    Int ->
    Int ->
    AppModel ->
    WidgetNode AppModel AppEvent
buildCell x y model =
    box_ [onClick (SetPos x y)] cellText
        `styleBasic` [ width $ fromIntegral cellWidth,
                       height $ fromIntegral cellHeight,
                       bgColor $ cellColor x y model,
                       border 0.5 darkGray
                     ]
    where
        c = Map.findWithDefault placeholderChar (x, y) (model ^. playfield)
        cellText =
            if x == (model ^. posX) && y == (model ^. posY) && (model ^. mode) == Edit
                then
                    zstack [writableField, shownCharacter]
                else
                    shownCharacter
            where
                writableField =
                    textField_ instruction [onChange UpdateEnteredCharacter]
                        `nodeEnabled` (model ^. isInteractionActive == True)
                        `styleBasic` [textSize 4, bgColor transparent, border 0 transparent]
                        `nodeKey` ("cell_" <> showt x <> "_" <> showt y <> "_key")
                shownCharacter =
                    label (T.singleton c)
                        `styleBasic` [ textColor black,
                                       textSize 12,
                                       textCenter
                                     ]

-- | TODO
--
-- TODO details
cellColor :: Int -> Int -> AppModel -> Color
cellColor x y model =
    if (x == model ^. posX) && (y == model ^. posY)
        then rgb 255 180 0
        else
            if (x == model ^. posX) || (y == model ^. posY)
                then rgb 180 170 160
                else gray
