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
import qualified Tests.GeneralSpec as GeneralSpec
import qualified Tests.InterpreterSpec as InterpreterSpec

main :: IO ()
main = hspec specs

specs :: Spec
specs = do
    describe "General" GeneralSpec.spec
    describe "Files" FilesSpec.spec
    describe "Interpreter" InterpreterSpec.spec
