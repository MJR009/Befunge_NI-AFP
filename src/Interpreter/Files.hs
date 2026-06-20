{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Interpreter/Files.hs
Description: File system interaction for saving and opening files.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

To get the file path, tinyfiledialogs were used for better usability.
The actual processing is then done manually fromthe path.
-}
module Interpreter.Files
    ( processFileSave,
      processFileOpen,
      playfieldToText,
      textToPlayfield,
      textToCharGrid,
    )
where

import Data.List (dropWhileEnd)
import qualified Data.Map as Map
import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import Model
import Types

-- | Write into the selected file.
processFileSave :: T.Text -> Playfield -> IO AppEvent
processFileSave path pf = do
    TIO.writeFile (T.unpack path) $ playfieldToText pf
    return $ Nop -- writing triggers no application action, the file was already written

-- | Transform the playfield map representation to textual file.
--
-- To create a sensical output, unnecessary empty parts are shaved off.
playfieldToText :: Playfield -> T.Text
playfieldToText pf =
    T.unlines $
        dropWhileEnd (== T.empty) $ -- shave off empty lines
            [ T.stripEnd $ -- shave off empty columns
                T.pack
                    [ Map.findWithDefault placeholderChar (x, y) pf | x <- [0 .. (playfieldWidth - 1)]
                    ]
              | y <- [0 .. (playfieldHeight - 1)]
            ]

-- | Open selected file and load the playfield from it.
processFileOpen :: T.Text -> IO AppEvent
processFileOpen path = do
    fileContents <- TIO.readFile $ T.unpack path
    let newPf = textToPlayfield fileContents
    return $ UpdatePlayfield newPf

-- | Transform textual lattice representation into a playfield map.
textToPlayfield :: T.Text -> Playfield
textToPlayfield fileContents =
    Map.fromList
        [ ((x, y), (((textToCharGrid fileContents) !! y) !! x)) | x <- [0 .. (playfieldWidth - 1)], y <- [0 .. (playfieldHeight - 1)]
        ]

-- | Align the loaded file to the playfield dimensions.
--
-- This guarantees correct dimensions, making the Playfield creation easy, allowing the usage of (!!).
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
