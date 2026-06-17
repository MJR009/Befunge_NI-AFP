{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE ViewPatterns #-}

{- |
Module: src/Interpreter/Interpret.hs
Description: The actual instruction interpreteation functionality
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module Interpreter.Interpret
    ( interpret,
      shiftUp,
      shiftDown,
      shiftLeft,
      shiftRight,
    )
where

import Control.Lens
import Data.Char (ord)
import qualified Data.Map as Map
import Model
import Monomer
import Types

asciiDigitOffest :: Int
asciiDigitOffest = 0x30

-- | TODO
--
-- TODO details
--
-- TODO "make it work" way of programming, empty stack -> get 0, /0 -> skip, ...
interpret ::
    AppModel ->
    [AppEventResponse AppModel AppEvent]
interpret model =
    let x = model ^. posX
        y = model ^. posY
        inst = Map.findWithDefault '\0' (x, y) (model ^. playfield)
     in case inst of
            '+' -> [Model (move $ over programStack (stackBinOperation (+)) $ model)]
            '-' -> [Model (move $ over programStack (stackBinOperation (-)) $ model)]
            '*' -> [Model (move $ over programStack (stackBinOperation (*)) $ model)]
            '/' -> [Model (move $ over programStack (stackBinOperationSafe div) $ model)]
            '%' -> [Model (move $ over programStack (stackBinOperationSafe mod) $ model)]
            '!' -> []
            '`' -> [Model (move $ over programStack (stackBinOperation ((fromEnum .) . (>))) $ model)]
            '>' -> [Model (move $ direction .~ DirRight $ model)]
            '<' -> [Model (move $ direction .~ DirLeft $ model)]
            '^' -> [Model (move $ direction .~ DirUp $ model)]
            'v' -> [Model (move $ direction .~ DirDown $ model)]
            '?' -> []
            '_' -> []
            '|' -> []
            '\"' -> []
            ':' -> []
            '\\' -> []
            '$' -> []
            '.' -> []
            ',' -> []
            '#' -> []
            'g' -> []
            'p' -> []
            '&' -> []
            '~' -> []
            '@' -> []
            ((`elem` ['0' .. '9']) -> True) -> [Model (move $ over programStack ((ord inst - asciiDigitOffest) :) $ model)]
            _ -> [Model (move $ model)]

-- | TODO
move :: AppModel -> AppModel
move model =
    let dir = model ^. direction
     in case dir of
            DirUp -> over posY shiftUp $ model
            DirDown -> over posY shiftDown $ model
            DirLeft -> over posX shiftLeft $ model
            DirRight -> over posX shiftRight $ model

-- | TODO
stackBinOperation :: (Int -> Int -> Int) -> [Int] -> [Int]
stackBinOperation _ [] = [0] -- 0 <> 0
stackBinOperation _ [a] = [a] -- x <> 0
stackBinOperation oper (a : b : xs) = (b `oper` a) : xs

-- | TODO
stackBinOperationSafe :: (Int -> Int -> Int) -> [Int] -> [Int]
stackBinOperationSafe _ [] = [0]
stackBinOperationSafe _ [a] = [a]
stackBinOperationSafe oper (a : b : xs) = if a == 0 then 0 : xs else (b `oper` a) : xs

shiftUp :: Int -> Int
shiftUp y = if y == 0 then playfieldHeight - 1 else y - 1

shiftDown :: Int -> Int
shiftDown y = if y == (playfieldHeight - 1) then 0 else y + 1

shiftLeft :: Int -> Int
shiftLeft x = if x == 0 then playfieldWidth - 1 else x - 1

shiftRight :: Int -> Int
shiftRight x = if x == (playfieldWidth - 1) then 0 else x + 1
