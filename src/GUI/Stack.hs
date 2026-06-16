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
import Data.Char (ord)
import qualified Data.Text as T
import Monomer
import TextShow
import Types

itemWidth :: Double
itemWidth = 80

itemHeight :: Double
itemHeight = 40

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
            if (model ^. programStack) == []
                then [emptyStackIndicator]
                else Prelude.map stackItem (model ^. programStack)

-- | TODO
--
-- TODO details
stackItem :: Char -> WidgetNode AppModel AppEvent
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
            if (ord c) < 32
                then showt $ ord c
                else showt (ord c) <> " (" <> T.singleton c <> ")"

emptyStackIndicator :: WidgetNode AppModel AppEvent
emptyStackIndicator =
    label (T.singleton ' ')
        `styleBasic` [ padding 8,
                       border 2 gray,
                       width (itemWidth / 2),
                       height itemHeight
                     ]
