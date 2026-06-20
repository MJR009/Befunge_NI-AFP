{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE ViewPatterns #-}

{- |
Module: src/Interpreter/Interpret.hs
Description: The actual instruction interpreteation functionality.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

Each instruction modifies the model in some way. Possible instructions
are patter matched.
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
import Data.Char (chr, ord)
import qualified Data.Map as Map
import qualified Data.Text as T
import qualified Data.Text.Read as TR
import Model
import Monomer
import System.Random
import TextShow
import Types

asciiDigitOffest :: Int
asciiDigitOffest = 0x30

-- | Process one instruction at the position of the program counter and advance the model.
--
-- The Befunge language works under a "make it work" convention. This means that
-- unless explicitly terminated, the program should not fail. When there is a value
-- missing, it it typically replaced by 0. This includes missing stack values,
-- division by 0, etc.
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
                '?' -> [Task $ RandomDirection <$> randomRIO (0, 3)] -- randomness is generated via a task, as it is not pure
                '_' -> [Model (move $ programStack %~ (drop 1) $ direction .~ horizontalIf (model ^. programStack) $ model)]
                '|' -> [Model (move $ programStack %~ (drop 1) $ direction .~ verticalIf (model ^. programStack) $ model)]
                '\"' -> [Model (move $ interpreterMode %~ flipMode $ model)]
                ':' -> [Model (move $ programStack %~ duplicate $ model)]
                '\\' -> [Model (move $ programStack %~ swap $ model)]
                '$' -> [Model (move $ programStack %~ (drop 1) $ model)]
                '.' -> [Model (move $ programStack %~ (drop 1) $ programOutput %~ outputInt (model ^. programStack) $ model)]
                ',' -> [Model (move $ programStack %~ (drop 1) $ programOutput %~ outputChar (model ^. programStack) $ model)]
                '#' -> [Model (move $ move $ model)]
                'g' -> [Model (move $ programStack %~ readPlayfield (model ^. playfield) $ model)]
                'p' ->
                    let (newPlayfield, newStack) = updatePlayfield (model ^. playfield) (model ^. programStack)
                     in [Model (move $ playfield .~ newPlayfield $ programStack .~ newStack $ model)]
                '&' ->
                    let (newInput, newStack) = getInt (model ^. programInput) (model ^. programStack)
                     in [Model (move $ programInput .~ newInput $ programStack .~ newStack $ model)]
                '~' ->
                    let (newInput, newStack) = getCharacter (model ^. programInput) (model ^. programStack)
                     in [Model (move $ programInput .~ newInput $ programStack .~ newStack $ model)]
                '@' ->
                    -- functionally equivalent to switching to "edit" mode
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
                ((`elem` ['0' .. '9']) -> True) -> [Model (move $ programStack %~ ((ord inst - asciiDigitOffest) :) $ model)]
                _ -> [Model (move $ model)]

-- | Method for interpretation when string mode is active.
stringMode :: AppModel -> Char -> [AppEventResponse AppModel AppEvent]
stringMode model c =
    if c == '\"'
        then [Model (move $ interpreterMode %~ flipMode $ model)]
        else [Model (move $ programStack %~ ((ord c) :) $ model)]

-- | Advance the control flow by one step according to the current direction.
move :: AppModel -> AppModel
move model =
    let dir = model ^. direction
     in case dir of
            DirUp -> posY %~ shiftUp $ model
            DirDown -> posY %~ shiftDown $ model
            DirLeft -> posX %~ shiftLeft $ model
            DirRight -> posX %~ shiftRight $ model

-- | General function to apply a binary operation to the top two stack items.
stackBinaryOperation :: (Int -> Int -> Int) -> [Int] -> [Int]
stackBinaryOperation _ [] = [0] -- 0 <> 0
stackBinaryOperation _ [a] = [a] -- x <> 0
stackBinaryOperation oper (a : b : xs) = (b `oper` a) : xs

-- | Similar to stackBinaryOperation, but checks for second argument being 0 in case of 0 division.
stackBinaryOperationSafe :: (Int -> Int -> Int) -> [Int] -> [Int]
stackBinaryOperationSafe _ [] = [0]
stackBinaryOperationSafe _ [a] = [a]
stackBinaryOperationSafe oper (a : b : xs) = if a == 0 then 0 : xs else (b `oper` a) : xs

-- | General function to apply an unary operation to the top stack item.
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

-- | Change program counter direction according to the top stack value horizontally.
horizontalIf :: [Int] -> Direction
horizontalIf stack =
    if length stack == 0
        then DirRight
        else
            if (stack !! 0) == 0
                then DirRight
                else DirLeft

-- | Change program counter direction according to the top stack value vertically.
verticalIf :: [Int] -> Direction
verticalIf stack =
    if length stack == 0
        then DirDown
        else
            if (stack !! 0) == 0
                then DirDown
                else DirUp

flipMode :: InterpreterMode -> InterpreterMode
flipMode NormalMode = StringMode
flipMode StringMode = NormalMode

outputInt :: [Int] -> T.Text -> T.Text
outputInt [] output = T.append output (showt (0 :: Int))
outputInt (x : _) output = T.append output (showt x)

outputChar :: [Int] -> T.Text -> T.Text
outputChar [] output = T.append output (showt (0 :: Int))
outputChar (x : _) output = T.append output (T.singleton $ chr x)

getInt :: T.Text -> [Int] -> (T.Text, [Int])
getInt "" stack = ("", 0 : stack)
getInt input stack =
    case TR.decimal input of
        Right (n, remainder) -> (remainder, n : stack)
        Left _ -> (input, 0 : stack)

getCharacter :: T.Text -> [Int] -> (T.Text, [Int])
getCharacter "" stack = ("", 0 : stack)
getCharacter input stack =
    let c = T.head input
     in (T.tail input, (ord c) : stack)

-- | Used for the 'g' instruction.
readPlayfield :: Playfield -> [Int] -> [Int]
readPlayfield pf [] = [ord $ Map.findWithDefault '\0' (0, 0) pf]
readPlayfield pf [y] =
    if y > (playfieldHeight - 1) || y < 0
        then [0]
        else [ord $ Map.findWithDefault '\0' (0, y) pf]
readPlayfield pf (y : x : xs) =
    if y > (playfieldHeight - 1) || y < 0 || x > (playfieldWidth - 1) || x < 0
        then 0 : xs
        else (ord $ Map.findWithDefault '\0' (x, y) pf) : xs

-- | Used for the 'p' self modification instruction.
updatePlayfield :: Playfield -> [Int] -> (Playfield, [Int])
updatePlayfield pf [] = (Map.insert (0, 0) '\0' pf, [])
updatePlayfield pf [y] =
    if y > (playfieldHeight - 1) || y < 0
        then (pf, [])
        else (Map.insert (0, y) '\0' pf, [])
updatePlayfield pf [y, x] =
    if y > (playfieldHeight - 1) || y < 0 || x > (playfieldWidth - 1) || x < 0
        then (pf, [])
        else (Map.insert (x, y) '\0' pf, [])
updatePlayfield pf (y : x : v : xs) =
    if y > (playfieldHeight - 1) || y < 0 || x > (playfieldWidth - 1) || x < 0
        then (pf, xs)
        else (Map.insert (x, y) (chr v) pf, xs)

shiftUp :: Int -> Int
shiftUp y = if y == 0 then playfieldHeight - 1 else y - 1

shiftDown :: Int -> Int
shiftDown y = if y == (playfieldHeight - 1) then 0 else y + 1

shiftLeft :: Int -> Int
shiftLeft x = if x == 0 then playfieldWidth - 1 else x - 1

shiftRight :: Int -> Int
shiftRight x = if x == (playfieldWidth - 1) then 0 else x + 1
