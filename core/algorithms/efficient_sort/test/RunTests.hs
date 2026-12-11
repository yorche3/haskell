module Main (main) where

import qualified EfficientSortSpec
import Test.Hspec (hspec)

main :: IO ()
main = hspec EfficientSortSpec.spec
