module EfficientSort
  ( RBTree
  , RBColor(..)
  , RBNode(..)
  , quickSort
  , mergeSort
  , heapSort
  , redBlackTreeSort
  , heapBuild
  , siftDown
  , rbEmpty
  , rbInsert
  , rbToSequence
  , rbSnapshot
  ) where

data RBColor = Red | Black
  deriving (Eq, Show)

data RBNode
  = RBLeaf
  | RBNode RBColor Int Int RBNode RBNode
  deriving (Eq, Show)

newtype RBTree = RBTree RBNode
  deriving (Eq, Show)

quickSort :: Maybe [Int] -> Maybe [Int]
quickSort _ = Nothing

mergeSort :: Maybe [Int] -> Maybe [Int]
mergeSort _ = Nothing

heapSort :: Maybe [Int] -> Maybe [Int]
heapSort _ = Nothing

redBlackTreeSort :: Maybe [Int] -> Maybe [Int]
redBlackTreeSort _ = Nothing

-- Test surface: heapBuild returns a rebuilt heap; siftDown requires
-- 0 <= root < active <= length of the present sequence.
heapBuild :: Maybe [Int] -> Maybe [Int]
heapBuild _ = Nothing

siftDown :: Maybe [Int] -> Int -> Int -> Maybe [Int]
siftDown _ _ _ = Nothing

rbEmpty :: RBTree
rbEmpty = RBTree RBLeaf

rbInsert :: RBTree -> Int -> RBTree
rbInsert _ _ = rbEmpty

rbToSequence :: RBTree -> [Int]
rbToSequence _ = []

-- An immutable snapshot permits independent checks of every node's
-- color, key, count and children without exposing the tree constructor.
rbSnapshot :: RBTree -> RBNode
rbSnapshot _ = RBLeaf
