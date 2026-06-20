{- |
Module: test/Tests/FilesSpec.hs
Description: Top level file for file interaction unit tests.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Tests.FilesSpec (spec) where

import qualified Data.Map as Map
import qualified Data.Text as T
import Interpreter.Files
import Model
import Test.Hspec
import Types

-- This is an invalid playfield as it has to have all the cells. Nontheless the type is the same.
-- This is only used to check even this edge in the tests.
oneCharMap :: Playfield
oneCharMap = Map.fromList [((0, 0), '<')]

-- From here there are actual playfields:

oneCharPlayfield :: Playfield
oneCharPlayfield = Map.insert (0, 0) '<' emptyPlayfield

fullPlayfield :: Playfield
fullPlayfield =
    Map.fromList
        [ ((x, y), '@') | x <- [0 .. (playfieldWidth - 1)], y <- [0 .. (playfieldHeight - 1)]
        ]

cornerPlayfield :: Playfield
cornerPlayfield =
    Map.insert (0, 0) '<' $
        Map.insert (0, playfieldHeight - 1) 'v' $
            Map.insert (playfieldWidth - 1, 0) '^' $
                Map.insert (playfieldWidth - 1, playfieldHeight - 1) '>' $
                    emptyPlayfield

cutoffPlayfield :: Playfield
cutoffPlayfield = Map.insert (1000, 1000) '?' emptyPlayfield

-- The following are the expected text representations:

fullPFText :: T.Text
fullPFText = T.unlines $ replicate playfieldHeight $ T.concat $ map T.pack $ replicate playfieldWidth "@"

cornerPFtext :: T.Text
cornerPFtext =
    T.unlines $
        map T.pack $
            [("<" ++ replicate (playfieldWidth - 2) placeholderChar ++ "^")]
                ++ replicate (playfieldHeight - 2) []
                ++ [("v" ++ replicate (playfieldWidth - 2) placeholderChar ++ ">")]

spec :: Spec
spec = do
    describe "Initial playfield" $ do
        -- emptyPlayfield
        it "has the correct size" $ do
            Map.size emptyPlayfield `shouldBe` 2000
    describe "File interaction" $ do
        -- playfieldToText
        it "transforms to text representation correctly" $ do
            playfieldToText emptyPlayfield
                `shouldBe` T.empty
            playfieldToText fullPlayfield
                `shouldBe` fullPFText
            playfieldToText oneCharPlayfield
                `shouldBe` (T.unlines $ map T.pack ["<"])
            playfieldToText cornerPlayfield
                `shouldBe` cornerPFtext
        -- playfieldToText
        it "transforms to text correctly even for incorrect playfield" $ do
            playfieldToText (Map.fromList [])
                `shouldBe` T.empty
            playfieldToText oneCharMap
                `shouldBe` (T.unlines $ map T.pack ["<"])
            playfieldToText cutoffPlayfield
                `shouldBe` T.empty
        -- textToCharGrid
        it "creates a correct grid of characters from playfield" $ do
            textToCharGrid T.empty
                `shouldBe` replicate (playfieldHeight) (replicate playfieldWidth placeholderChar)
            (length $ concat $ textToCharGrid T.empty)
                `shouldBe` 2000
        -- textToCharGrid
        it "correctly truncates characters that do not belong to the grid" $ do
            textToCharGrid (T.unlines $ map T.pack $ replicate 100 (replicate 100 '@'))
                `shouldBe` replicate playfieldHeight (replicate playfieldWidth '@')
            (length $ concat (textToCharGrid (T.unlines $ map T.pack $ replicate 100 (replicate 100 '@'))))
                `shouldBe` 2000
        -- textToPlayfield
        it "load sa playfield from text correctly" $ do
            textToPlayfield T.empty
                `shouldBe` emptyPlayfield
            textToPlayfield fullPFText
                `shouldBe` fullPlayfield
            textToPlayfield (T.unlines $ map T.pack ["<"])
                `shouldBe` oneCharPlayfield
            textToPlayfield cornerPFtext
                `shouldBe` cornerPlayfield
