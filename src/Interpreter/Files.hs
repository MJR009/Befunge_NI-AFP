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
    T.unlines
        [ T.pack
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
    let newPf = undefined
    return $ UpdatePlayfield newPf
