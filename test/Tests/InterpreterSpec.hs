{- |
Module: test/Tests/InterpreterSpec.hs
Description: Smaller tests from parts not categorised otherwise
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Tests.InterpreterSpec (spec) where

import Control.Lens
import qualified Data.Map as Map
import qualified Data.Text as T
import Interpreter.Files
import Interpreter.Interpret
import Model
import Monomer
import Test.Hspec
import Types
import Data.Char (chr, ord)

initialModel :: AppModel
initialModel = AppModel emptyPlayfield 0 0 T.empty T.empty [] T.empty Edit DirRight NormalMode T.empty emptyPlayfield False 0.5 True

singleInstructionModel :: Char -> AppModel
singleInstructionModel c = playfield %~ Map.insert (0, 0) c $ initialModel

spec :: Spec
spec = do
    describe "Model update functions" $ do
        -- move
        it "moves correctly" $ do
            let model = move initialModel
            model ^. posX `shouldBe` 1
            model ^. posY `shouldBe` 0

            let model' = move (direction .~ DirDown $ initialModel)
            model' ^. posX `shouldBe` 0
            model' ^. posY `shouldBe` 1
        -- move
        it "wraps around on movement correctly" $ do
            let model = move (direction .~ DirLeft $ initialModel)
            model ^. posX `shouldBe` (playfieldWidth - 1)
            model ^. posY `shouldBe` 0

            let model' = move (direction .~ DirUp $ initialModel)
            model' ^. posX `shouldBe` 0
            model' ^. posY `shouldBe` (playfieldHeight - 1)
    describe "Rudementary interpretation aspects" $ do
        -- interpret
        it "moves upon interpretation" $ do
            let response = interpret $ initialModel
            case response of
                [Model model] -> model ^. posX `shouldNotBe` 0
                _ -> False `shouldBe` True
        it "changes direction correctly" $ do
            let response = interpret $ singleInstructionModel 'v'
            case response of
                [Model model] -> model ^. direction `shouldBe` DirDown
                _ -> False `shouldBe` True -- fallback for invalid result
        it "pushes values to stack" $ do
            let response = interpret $ singleInstructionModel '5'
            case response of
                [Model model] -> model ^. programStack `shouldBe` [5]
                _ -> False `shouldBe` True
        it "has working trampoline (#)" $ do
            let response = interpret $ singleInstructionModel '#'
            case response of
                [Model model] -> model ^. posX `shouldBe` 2
                _ -> False `shouldBe` True
    describe "Interpretation cases" $ do
        it "has binary operations behaving correctly even for missing values" $ do
            let pf1 = textToPlayfield $ T.pack "11+"
            let model1' = playfield .~ pf1 $ initialModel
            let model1 = advanceModel 3 model1'
            model1 ^. programStack `shouldBe` [2]

            let pf2 = textToPlayfield $ T.pack "1+"
            let model2' = playfield .~ pf2 $ initialModel
            let model2 = advanceModel 3 model2'
            model2 ^. programStack `shouldBe` [1]

            let response = interpret $ singleInstructionModel '+'
            case response of
                [Model model] -> model ^. programStack `shouldBe` [0]
                _ -> False `shouldBe` True
        it "does not fail on division by zero" $ do
            let pf = textToPlayfield $ T.pack "00/"
            let model' = playfield .~ pf $ initialModel
            let model = advanceModel 3 model'
            model ^. programStack `shouldBe` [0]

        it "can evaluate a condition" $ do
            let pf1 = textToPlayfield $ T.pack "0_"
            let model1' = playfield .~ pf1 $ initialModel
            let model1 = advanceModel 2 model1'
            model1 ^. posX `shouldBe` 2
            model1 ^. posY `shouldBe` 0

            let pf2 = textToPlayfield $ T.pack "5|"
            let model2' = playfield .~ pf2 $ initialModel
            let model2 = advanceModel 2 model2'
            model2 ^. posX `shouldBe` 1
            model2 ^. posY `shouldBe` (playfieldHeight - 1)

        it "can pop from the stack" $ do
            let pf = textToPlayfield $ T.pack "123$"
            let model' = playfield .~ pf $ initialModel
            let model = advanceModel 4 model'
            model ^. programStack `shouldBe` [2, 1]

            let response = interpret $ singleInstructionModel '$'
            case response of
                [Model m] -> m ^. programStack `shouldBe` []
                _ -> False `shouldBe` True
        it "has a stack correctly abstracting \"infinite 0\" contents when empty" $ do
            let pf1 = textToPlayfield $ T.pack "1:"
            let model1' = playfield .~ pf1 $ initialModel
            let model1 = advanceModel 2 model1'
            model1 ^. programStack `shouldBe` [1, 1]

            let pf2 = textToPlayfield $ T.pack "1\\"
            let model2' = playfield .~ pf2 $ initialModel
            let model2 = advanceModel 2 model2'
            model2 ^. programStack `shouldBe` [0, 1]

            let response = interpret $ singleInstructionModel ':'
            case response of
                [Model m] -> m ^. programStack `shouldBe` [0, 0]
                _ -> False `shouldBe` True

            let response' = interpret $ singleInstructionModel '\\'
            case response' of
                [Model m'] -> m' ^. programStack `shouldBe` [0, 0]
                _ -> False `shouldBe` True
        it "can output" $ do
            let pf1 = textToPlayfield $ T.pack "1."
            let model1' = playfield .~ pf1 $ initialModel
            let model1 = advanceModel 2 model1'
            model1 ^. programOutput `shouldBe` T.pack "1"

            let pf2 = textToPlayfield $ T.pack "9,"
            let model2' = playfield .~ pf2 $ initialModel
            let model2 = advanceModel 2 model2'
            model2 ^. programOutput `shouldBe` T.pack [chr 9]

            let response = interpret $ singleInstructionModel '.'
            case response of
                [Model m] -> m ^. programOutput `shouldBe` T.pack "0"
                _ -> False `shouldBe` True

            let response' = interpret $ singleInstructionModel ','
            case response' of
                [Model m'] -> m' ^. programOutput `shouldBe` T.pack [chr 0]
                _ -> False `shouldBe` True

        it "can take input" $ do
            let pf1 = textToPlayfield $ T.pack "&"
            let model1' = programInput .~ T.pack "-12345ab" $ playfield .~ pf1 $ initialModel
            let model1 = advanceModel 1 model1'
            model1 ^. programStack `shouldBe` [-12345]

            let pf2 = textToPlayfield $ T.pack "~"
            let model2' = programInput .~ T.pack "ABC" $ playfield .~ pf2 $ initialModel
            let model2 = advanceModel 1 model2'
            model2 ^. programStack `shouldBe` [ord 'A']

            let response = interpret $ singleInstructionModel '&'
            case response of
                [Model m] -> m ^. programStack `shouldBe` [-1]
                _ -> False `shouldBe` True

            let response' = interpret $ singleInstructionModel '~'
            case response' of
                [Model m'] -> m' ^. programStack `shouldBe` [-1]
                _ -> False `shouldBe` True

        it "can get values from the playfield" $ do
            let pf1 = textToPlayfield $ T.pack "00g"
            let model1' = playfield .~ pf1 $ initialModel
            let model1 = advanceModel 3 model1'
            model1 ^. programStack `shouldBe` [ord '0']

            let pf2 = textToPlayfield $ T.pack "11g"
            let model2' = playfield .~ pf2 $ initialModel
            let model2 = advanceModel 3 model2'
            model2 ^. programStack `shouldBe` [ord placeholderChar]

            let response = interpret $ singleInstructionModel 'g'
            case response of
                [Model m] -> m ^. programStack `shouldBe` [ord 'g']
                _ -> False `shouldBe` True

        it "can write values to the playfield" $ do
            let pf1 = textToPlayfield $ T.pack "101p\n1"
            let model1' = playfield .~ pf1 $ initialModel
            let model1 = advanceModel 4 model1'
            Map.lookup (0, 0) (model1 ^. playfield) `shouldBe` Just '1'
            Map.lookup (1, 0) (model1 ^. playfield) `shouldBe` Just '0'
            Map.lookup (2, 0) (model1 ^. playfield) `shouldBe` Just '1'
            Map.lookup (3, 0) (model1 ^. playfield) `shouldBe` Just 'p'
            Map.lookup (0, 1) (model1 ^. playfield) `shouldBe` Just (chr 1)
            Map.lookup (1, 1) (model1 ^. playfield) `shouldBe` Just placeholderChar

            let pf2 = textToPlayfield $ T.pack "11p"
            let model2' = playfield .~ pf2 $ initialModel
            let model2 = advanceModel 3 model2'
            Map.lookup (1, 1) (model2 ^. playfield) `shouldBe` Just (chr 0)

            let response = interpret $ singleInstructionModel 'p'
            case response of
                [Model m] -> Map.lookup (0, 0) (m ^. playfield) `shouldBe` Just '\0'
                _ -> False `shouldBe` True

-- | Move the model forward the given number of steps.
advanceModel :: Int -> AppModel -> AppModel
advanceModel 0 m = m
advanceModel n m =
    let modelStep = interpret m
     in case modelStep of
            [Model m'] -> advanceModel (n - 1) m'
            _ -> initialModel
