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
module GUI.Playfield (buildPlayfield) where

import Control.Lens
import qualified Data.Map as Map
import qualified Data.Text as T
import Monomer
import Types

cellWidth :: Int
cellWidth = 10

cellHeight :: Int
cellHeight = 15

-- | TODO
--
-- TODO details
buildPlayfield ::
    AppModel ->
    WidgetNode AppModel AppEvent
buildPlayfield model =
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
                       bgColor $ getCellColor x y model,
                       border 0.5 darkGray
                     ]
    where
        c = getCell x y model
        cellText =
            label (T.singleton c)
                `styleBasic` [ textColor black,
                               textSize 12,
                               textCenter
                             ]

-- | TODO
--
-- TODO details
getCell :: Int -> Int -> AppModel -> Char
getCell x y model = case Map.lookup (x, y) (model ^. playfield) of
    Just c -> c
    Nothing -> placeholderChar

-- | TODO
--
-- TODO details
getCellColor :: Int -> Int -> AppModel -> Color
getCellColor x y model =
    if (x == model ^. posX) && (y == model ^. posY)
        then rgb 255 180 0
        else
            if (x == model ^. posX) || (y == model ^. posY)
                then rgb 180 170 160
                else gray
