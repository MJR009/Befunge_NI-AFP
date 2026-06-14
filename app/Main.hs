{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

module Main (main) where

import Control.Lens
-- import Lib -- TODO
import Monomer
import TextShow

newtype AppModel = AppModel
    { _clickCount :: Int
    }
    deriving (Eq, Show)

data AppEvent
    = AppInit
    | AppIncrease
    deriving (Eq, Show)

makeLenses 'AppModel

buildUI ::
    WidgetEnv AppModel AppEvent ->
    AppModel ->
    WidgetNode AppModel AppEvent
buildUI _ model = widgetTree
    where
        widgetTree =
            vstack
                [ label "Hello world.",
                  spacer,
                  hstack
                    [ label $ "Click count: " <> showt (model ^. clickCount),
                      spacer,
                      button "Increase count" AppIncrease
                    ]
                ]
                `styleBasic` [padding 10]

handleEvent ::
    WidgetEnv AppModel AppEvent ->
    WidgetNode AppModel AppEvent ->
    AppModel ->
    AppEvent ->
    [AppEventResponse AppModel AppEvent]
handleEvent _ _ model evt = case evt of
    AppInit -> []
    AppIncrease -> [Model (model & clickCount +~ 1)]

main :: IO ()
main = do
    startApp model handleEvent buildUI config
    where
        config =
            [ appWindowTitle "Hello world!",
              appTheme lightTheme,
              appFontDef "Regular" "./assets/fonts/Roboto-Regular.ttf",
              appInitEvent AppInit
            ]
        model = AppModel 0
