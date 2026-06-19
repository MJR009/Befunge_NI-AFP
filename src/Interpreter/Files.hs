{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Interpreter/Files.hs
Description: TODO
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module Interpreter.Files (processFileSave, processFileOpen) where

import Data.List (dropWhileEnd)
import qualified Data.Map as Map
import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import Model
import Types

-- | TODO
--
-- TODO details
processFileSave :: T.Text -> Playfield -> IO AppEvent
processFileSave path pf = do
    TIO.writeFile (T.unpack path) $ playfieldToText pf
    return $ Nop

-- | TODO
--
-- TODO details
playfieldToText :: Playfield -> T.Text
playfieldToText pf =
    T.unlines $
        dropWhileEnd (== T.empty) $ -- shave off empty lines
            [ T.stripEnd $
                T.pack -- shave off empty collumns
                    [ Map.findWithDefault placeholderChar (x, y) pf | x <- [0 .. (playfieldWidth - 1)]
                    ]
              | y <- [0 .. (playfieldHeight - 1)]
            ]

-- | TODO
--
-- TODO details
processFileOpen :: T.Text -> IO AppEvent
processFileOpen path = do
    fileContents <- TIO.readFile $ T.unpack path
    let newPf = textToPlayfield fileContents
    return $ UpdatePlayfield newPf

-- | TODO
--
-- TODO details
textToPlayfield :: T.Text -> Playfield
textToPlayfield fileContents =
    Map.fromList
        [ ((x, y), (((textToCharGrid fileContents) !! y) !! x)) | x <- [0 .. (playfieldWidth - 1)], y <- [0 .. (playfieldHeight - 1)]
        ]

-- | TODO
--
-- This guarantees correct dimensions, making the Playfield creation easy, allowing the usage of (!!)
textToCharGrid :: T.Text -> [String]
textToCharGrid fileContents =
    gridHead ++ gridRemainingRows
    where
        gridHead =
            map T.unpack
                . map (T.justifyLeft playfieldWidth placeholderChar)
                . map (T.take playfieldWidth)
                . take playfieldHeight
                . T.lines
                $ fileContents
        gridHeadLength = length gridHead
        gridRemainingRows = replicate (playfieldHeight - gridHeadLength) (replicate playfieldWidth placeholderChar)
