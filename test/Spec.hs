{- |
Module: test/Spec.hs
Description: Top level file for unit tests.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Main (main) where

import Test.Hspec

main :: IO ()
main = hspec spec

spec :: Spec
spec = do
    describe "TODO" $ do
        it "todo" $ do
            not False `shouldBe` True
