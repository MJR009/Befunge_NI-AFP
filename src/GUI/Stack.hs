{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

{- |
Module: src/GUI/Stack.hs
Description: Visualization for program stack.
Copyright: (c) 2026 Martin Jabůrek
License: MIT
Maintainer: Martin Jabůrek, jaburma1@fit.cvut.cz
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

-- | The main element for stack visualization.
stackUI ::
    AppModel ->
    WidgetNode AppModel AppEvent
stackUI model =
    hstack
        [ spacer,
          label $ "Stack: ",
          stackContents model
        ]

-- | Definition of the visual representation of the array of items in the stack.
--
-- The stack is terminated by a "top" indicator. When it becomes to long for the
-- screen to hold, it becomes scrollable.
stackContents ::
    AppModel ->
    WidgetNode AppModel AppEvent
stackContents model =
    scroll $
        hstack $
            ( if (model ^. programStack) /= []
                then map stackItem (reverse $ model ^. programStack)
                else []
            )
                ++ [emptyStackIndicator]

-- | Visualization logic for a single stack item.
--
-- Normally the values are represented numerically. If an ASCII chracter is loaded
-- it also gets an indication what character it actually is beside the numeric value.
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
