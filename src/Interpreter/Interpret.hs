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
      move,
      shiftUp,
      shiftDown,
      shiftLeft,
      shiftRight,
    )
where

import Control.Lens
import Data.Char (ord, chr)
import qualified Data.Map as Map
import qualified Data.Text as T
import Model
import Monomer
import System.Random
import TextShow
import Types

asciiDigitOffest :: Int
asciiDigitOffest = 0x30

-- | TODO
--
-- TODO details
--
-- TODO "make it work" way of programming, empty stack -> result is 0, /0 -> skip, missing output -> do 0, ...
interpret ::
    AppModel ->
    [AppEventResponse AppModel AppEvent]
interpret model =
    let x = model ^. posX
        y = model ^. posY
        inst = Map.findWithDefault '\0' (x, y) (model ^. playfield)
     in if (model ^. interpreterMode) == StringMode
            then stringMode model inst
            else case inst of
                '+' -> [Model (move $ programStack %~ (stackBinaryOperation (+)) $ model)]
                '-' -> [Model (move $ programStack %~ (stackBinaryOperation (-)) $ model)]
                '*' -> [Model (move $ programStack %~ (stackBinaryOperation (*)) $ model)]
                '/' -> [Model (move $ programStack %~ (stackBinaryOperationSafe div) $ model)]
                '%' -> [Model (move $ programStack %~ (stackBinaryOperationSafe mod) $ model)]
                '!' -> [Model (move $ programStack %~ (stackUnaryOperation (fromEnum . (== 0))) $ model)]
                '`' -> [Model (move $ programStack %~ (stackBinaryOperation ((fromEnum .) . (>))) $ model)]
                '>' -> [Model (move $ direction .~ DirRight $ model)]
                '<' -> [Model (move $ direction .~ DirLeft $ model)]
                '^' -> [Model (move $ direction .~ DirUp $ model)]
                'v' -> [Model (move $ direction .~ DirDown $ model)]
                '?' -> [Task $ RandomDirection <$> randomRIO (0, 3)]
                '_' -> [Model (move $ programStack %~ (drop 1) $ direction .~ horizontalIf (model ^. programStack) $ model)]
                '|' -> [Model (move $ programStack %~ (drop 1) $ direction .~ verticalIf (model ^. programStack) $ model)]
                '\"' -> [Model (move $ interpreterMode %~ flipMode $ model)]
                ':' -> [Model (move $ programStack %~ duplicate $ model)]
                '\\' -> [Model (move $ programStack %~ swap $ model)]
                '$' -> [Model (move $ programStack %~ (drop 1) $ model)]
                '.' -> [Model (move $ programStack %~ (drop 1) $ programOutput %~ outputInt (model ^. programStack) $ model)]
                ',' -> [Model (move $ programStack %~ (drop 1) $ programOutput %~ outputChar (model ^. programStack) $ model)]
                '#' -> [Model (move $ move $ model)]
                'g' -> []
                'p' -> []
                '&' -> []
                '~' -> []
                '@' -> [Model (mode .~ Edit $ interpreterMode .~ NormalMode $ programStack .~ [] $ direction .~ DirRight $ model)]
                ((`elem` ['0' .. '9']) -> True) -> [Model (move $ programStack %~ ((ord inst - asciiDigitOffest) :) $ model)]
                _ -> [Model (move $ model)]

-- | TODO
--
-- TODO details
stringMode :: AppModel -> Char -> [AppEventResponse AppModel AppEvent]
stringMode model c =
    if c == '\"'
        then [Model (move $ interpreterMode %~ flipMode $ model)]
        else [Model (move $ programStack %~ ((ord c) :) $ model)]

-- | TODO
move :: AppModel -> AppModel
move model =
    let dir = model ^. direction
     in case dir of
            DirUp -> posY %~ shiftUp $ model
            DirDown -> posY %~ shiftDown $ model
            DirLeft -> posX %~ shiftLeft $ model
            DirRight -> posX %~ shiftRight $ model

-- | TODO
stackBinaryOperation :: (Int -> Int -> Int) -> [Int] -> [Int]
stackBinaryOperation _ [] = [0] -- 0 <> 0
stackBinaryOperation _ [a] = [a] -- x <> 0
stackBinaryOperation oper (a : b : xs) = (b `oper` a) : xs

-- | TODO
stackBinaryOperationSafe :: (Int -> Int -> Int) -> [Int] -> [Int]
stackBinaryOperationSafe _ [] = [0]
stackBinaryOperationSafe _ [a] = [a]
stackBinaryOperationSafe oper (a : b : xs) = if a == 0 then 0 : xs else (b `oper` a) : xs

stackUnaryOperation :: (Int -> Int) -> [Int] -> [Int]
stackUnaryOperation _ [] = [0]
stackUnaryOperation oper (a : xs) = oper a : xs

duplicate :: [Int] -> [Int]
duplicate [] = [0]
duplicate (a : xs) = a : a : xs

swap :: [Int] -> [Int]
swap [] = []
swap [a] = [0, a]
swap (a : b : xs) = b : a : xs

-- | TODO
horizontalIf :: [Int] -> Direction
horizontalIf stack =
    if length stack == 0
        then DirRight
        else
            if (stack !! 0) == 0
                then DirRight
                else DirLeft

-- | TODO
verticalIf :: [Int] -> Direction
verticalIf stack =
    if length stack == 0
        then DirDown
        else
            if (stack !! 0) == 0
                then DirDown
                else DirUp

-- | TODO
flipMode :: InterpreterMode -> InterpreterMode
flipMode NormalMode = StringMode
flipMode StringMode = NormalMode

-- | TODO
outputInt :: [Int] -> T.Text -> T.Text
outputInt [] output = T.append output (showt (0 :: Int))
outputInt (x : _) output = T.append output (showt x)

-- | TODO
outputChar :: [Int] -> T.Text -> T.Text
outputChar [] output = T.append output (showt (0 :: Int))
outputChar (x : _) output = T.append output (T.singleton $ chr x)

shiftUp :: Int -> Int
shiftUp y = if y == 0 then playfieldHeight - 1 else y - 1

shiftDown :: Int -> Int
shiftDown y = if y == (playfieldHeight - 1) then 0 else y + 1

shiftLeft :: Int -> Int
shiftLeft x = if x == 0 then playfieldWidth - 1 else x - 1

shiftRight :: Int -> Int
shiftRight x = if x == (playfieldWidth - 1) then 0 else x + 1
