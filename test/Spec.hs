{- |
Module: test/Spec.hs
Description: Top level file for unit tests.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Main (main) where

import Test.Hspec
import qualified Tests.FilesSpec as FilesSpec

main :: IO ()
main = hspec specs

specs :: Spec
specs = do
    describe "Files" FilesSpec.spec
