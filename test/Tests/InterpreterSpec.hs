{- |
Module: test/Tests/InterpreterSpec.hs
Description: Smaller tests from parts not categorised otherwise
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Tests.InterpreterSpec (spec) where

import Control.Lens
import Interpreter.Interpret
import Model
import Test.Hspec
import Types
import qualified Data.Text as T
import qualified Data.Map as Map
import Monomer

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
        -- interpret
        it "changes direction correctly" $ do
            let events = interpret $ singleInstructionModel 'v'
            case events of
                [Model model] -> model ^. direction `shouldBe` DirDown
                _ -> False `shouldBe` True -- fallback for invalid result
