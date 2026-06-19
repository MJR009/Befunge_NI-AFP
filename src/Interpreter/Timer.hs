{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Interpreter/Timer.hs
Description: TODO
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module Interpreter.Timer (runTimerProducer) where

import Control.Concurrent (threadDelay)
import Types

uSecInSecond :: Double
uSecInSecond = 1e6

-- | TODO
--
-- TODO details
runTimerProducer :: Double -> (AppEvent -> IO ()) -> IO ()
runTimerProducer interval sendMsg = do
    threadDelay $ Prelude.round (correctedInterval * uSecInSecond)
    sendMsg RunModeTimerStep
    where
        correctedInterval =
            if interval < 0.01 then 0.01 else interval
