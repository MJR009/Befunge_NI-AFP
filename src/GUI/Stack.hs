{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/Stack.hs
Description: Visualization for program stack
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz

TODO details
-}
module GUI.Stack (stackUI) where

import Control.Lens
import Data.Char (chr)
import qualified Data.Text as T
import Monomer
import TextShow
import Types

itemWidth :: Double
itemWidth = 100

itemHeight :: Double
itemHeight = 20

-- | TODO
--
-- TODO details
stackUI ::
    AppModel ->
    WidgetNode AppModel AppEvent
stackUI model =
    hstack
        [ spacer,
          label $ "Stack: ",
          stackContents model
        ]

-- | TODO
--
-- TODO details
stackContents ::
    AppModel ->
    WidgetNode AppModel AppEvent
stackContents model =
    scroll $
        hstack $
            ( if (model ^. programStack) /= []
                then Prelude.map stackItem (reverse $ model ^. programStack)
                else []
            )
                ++ [emptyStackIndicator]

-- | TODO
--
-- TODO details
stackItem :: Int -> WidgetNode AppModel AppEvent
stackItem c =
    label labelText
        `styleBasic` [ padding 8,
                       border 2 gray,
                       width itemWidth,
                       height itemHeight,
                       textCenter
                     ]
    where
        labelText =
            if (c < 32) || (c > 126)
                then showt c
                else showt c <> " (" <> T.singleton (chr c) <> ")"

emptyStackIndicator :: WidgetNode AppModel AppEvent
emptyStackIndicator =
    label (T.singleton ' ')
        `styleBasic` [ padding 8,
                       border 2 gray,
                       width 10,
                       height itemHeight,
                       bgColor gray
                     ]
