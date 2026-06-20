{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/Interpreter/Timer.hs
Description: Timer triggered action for stepping in regular interpretation.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
-}
module Interpreter.Timer (runTimerProducer) where

import Control.Concurrent (threadDelay)
import Types

uSecInSecond :: Double
uSecInSecond = 1e6

-- | Generate an event after a given delay.
runTimerProducer :: Double -> (AppEvent -> IO ()) -> IO ()
runTimerProducer interval sendMsg = do
    threadDelay $ round (correctedInterval * uSecInSecond)
    sendMsg RunModeTimerStep
    where
        correctedInterval =
            if interval < 0.01 then 0.01 else interval
