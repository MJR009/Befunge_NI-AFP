{- |
Module: test/Tests/GeneralSpec.hs
Description: Smaller tests from parts not categorised otherwise
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Tests.GeneralSpec (spec) where

import qualified Data.Map as Map
import Test.Hspec
import Types

spec :: Spec
spec = do
    describe "Initial playfield" $ do
        -- emptyPlayfield
        it "has the correct size" $ do
            Map.size emptyPlayfield `shouldBe` 2000
        it "is empty" $ do
            all (== placeholderChar) emptyPlayfield `shouldBe` True
