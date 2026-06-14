import Test.Hspec

main :: IO ()
main = hspec spec

spec :: Spec
spec = do
    describe "TODO" $ do
        it "todo" $ do
            not False `shouldBe` True
