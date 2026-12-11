module EfficientSortSpec (spec) where

import Data.List (sort)
import EfficientSort
import Test.Hspec

-- Casos de la especificación 08_Efficient_Sort.md (tabla de 11 filas).
--
-- Haskell es inmutable: la entrada ausente se representa con `Nothing` por
-- restricción del lenguaje (distinta de `Just []`), y las propiedades de
-- identidad/aislamiento de contenedores mutables no aplican; se verifica el
-- contenido de entrada y salida (orden, longitud y frecuencias).

-- ---------------------------------------------------------------------------
-- Fixtures: (caso, standardInput, standardOutput)
-- ---------------------------------------------------------------------------

sortCases :: [(String, [Int], [Int])]
sortCases =
  [ ("unordered sequence", [12, 11, 13, 5, 6, 7], [5, 6, 7, 11, 12, 13])
  , ("sequence with duplicates", [4, 10, 3, 5, 1, 4], [1, 3, 4, 4, 5, 10])
  , ("all equal", [5, 5, 5], [5, 5, 5])
  , ("ascending", [1, 2, 3, 4, 5], [1, 2, 3, 4, 5])
  , ("reverse-ordered sequence", [9, 8, 7, 6, 5, 4], [4, 5, 6, 7, 8, 9])
  , ("odd size", [3, 1, 2], [1, 2, 3])
  , ("even size", [4, 2, 1, 3], [1, 2, 3, 4])
  , ("sequence with negatives", [0, -5, 7, -2, 3], [-5, -2, 0, 3, 7])
  , ("two elements unordered", [2, 1], [1, 2])
  , ("two elements ordered", [1, 2], [1, 2])
  , ("two elements equal", [1, 1], [1, 1])
  , ("repeated negatives", [-1, 0, -1], [-1, -1, 0])
  , ("single element", [1], [1])
  , ("empty sequence", [], [])
  ]

sorters :: [(String, Maybe [Int] -> Maybe [Int])]
sorters =
  [ ("quickSort", quickSort)
  , ("mergeSort", mergeSort)
  , ("heapSort", heapSort)
  , ("redBlackTreeSort", redBlackTreeSort)
  ]

absentCases :: [(String, Maybe [Int])]
absentCases =
  [ ("[]", Just [])
  , ("[0]", Just [0])
  , ("[-1]", Just [-1])
  ]

-- ---------------------------------------------------------------------------
-- Heap
-- ---------------------------------------------------------------------------

heapInputs :: [(String, [Int])]
heapInputs =
  [ ("odd size", [12, 11, 13, 5, 6, 7, 1])
  , ("even size", [12, 11, 13, 5, 6, 7])
  , ("duplicates", [4, 10, 3, 5, 1, 4])
  , ("negatives", [0, -5, 7, -2, 3])
  , ("reverse", [9, 8, 7, 6, 5, 4])
  ]

-- Cada padre >= sus hijos dentro del prefijo activo.
isMaxHeap :: Int -> [Int] -> Bool
isMaxHeap active xs = and
  [ x >= xs !! c
  | (i, x) <- zip [0 .. active - 1] xs
  , c <- [2 * i + 1, 2 * i + 2]
  , c < active
  ]

isNonDecreasing :: [Int] -> Bool
isNonDecreasing xs = and (zipWith (<=) xs (drop 1 xs))

swapAt :: Int -> Int -> [Int] -> [Int]
swapAt i j xs
  | i == j = xs
  | otherwise = [pick k x | (k, x) <- zip [0 ..] xs]
  where
    pick k x
      | k == i = xs !! j
      | k == j = xs !! i
      | otherwise = x

-- Un paso de extracción: mueve la raíz al final del prefijo activo y repara.
extractStep :: [Int] -> Int -> Maybe [Int]
extractStep xs active = siftDown (Just (swapAt 0 (active - 1) xs)) 0 (active - 1)

-- Estados tras construir y tras cada extracción: (activo, arreglo).
heapStates :: [Int] -> Maybe [(Int, [Int])]
heapStates input = do
  built <- heapBuild (Just input)
  go (length built) built [(length built, built)]
  where
    go active xs acc
      | active <= 1 = Just (reverse acc)
      | otherwise = do
          next <- extractStep xs active
          go (active - 1) next ((active - 1, next) : acc)

-- ---------------------------------------------------------------------------
-- Árbol rojo-negro (LLRB): comprobación independiente sobre el snapshot
-- ---------------------------------------------------------------------------

-- Orden ABB con límites de ancestros (claves distintas: los duplicados se
-- acumulan en el contador).
bstOk :: Maybe Int -> Maybe Int -> RBNode -> Bool
bstOk _ _ RBLeaf = True
bstOk lo hi (RBNode _ k _ l r) =
  maybe True (< k) lo && maybe True (k <) hi
    && bstOk lo (Just k) l && bstOk (Just k) hi r

noRedRed :: RBNode -> Bool
noRedRed RBLeaf = True
noRedRed (RBNode c _ _ l r) =
  (c /= Red || (colorOf l /= Red && colorOf r /= Red)) && noRedRed l && noRedRed r

noRedRight :: RBNode -> Bool
noRedRight RBLeaf = True
noRedRight (RBNode _ _ _ l r) = colorOf r /= Red && noRedRight l && noRedRight r

colorOf :: RBNode -> RBColor
colorOf RBLeaf = Black
colorOf (RBNode c _ _ _ _) = c

-- Altura negra, o Nothing si las ramas difieren.
blackHeight :: RBNode -> Maybe Int
blackHeight RBLeaf = Just 1
blackHeight (RBNode c _ _ l r) = do
  hl <- blackHeight l
  hr <- blackHeight r
  if hl /= hr then Nothing else Just (hl + if c == Black then 1 else 0)

countsOk :: RBNode -> Bool
countsOk RBLeaf = True
countsOk (RBNode _ _ n l r) = n > 0 && countsOk l && countsOk r

totalCount :: RBNode -> Int
totalCount RBLeaf = 0
totalCount (RBNode _ _ n l r) = n + totalCount l + totalCount r

treeSequences :: [(String, [Int])]
treeSequences =
  [ ("[1, 2] (left rotation)", [1, 2])
  , ("[3, 2, 1] (right rotation and colors)", [3, 2, 1])
  , ("[3, 1, 2] (combined rotations)", [3, 1, 2])
  , ("[1..7] (propagation)", [1 .. 7])
  , ("[7..1] (reverse propagation)", [7, 6 .. 1])
  , ("[2, 2, 1, 3, 2] (counts)", [2, 2, 1, 3, 2])
  ]

-- ---------------------------------------------------------------------------

spec :: Spec
spec = do
  describe "sorting (4 algorithms, all present-input rows)" $
    mapM_
      ( \(sorterName, sorter) ->
          describe sorterName $
            mapM_
              ( \(caseName, standardInput, standardOutput) ->
                  it (caseName ++ " should be sorted with all duplicates preserved") $ do
                    sorter (Just standardInput) `shouldBe` Just standardOutput
                    sorter (Just standardInput) `shouldBe` Just (sort standardInput)
              )
              sortCases
      )
      sorters

  describe "absent input" $
    mapM_
      ( \(sorterName, sorter) ->
          describe sorterName $ do
            it "absent should return absent" $
              sorter Nothing `shouldBe` Nothing
            mapM_
              ( \(presentName, present) ->
                  it ("absent should be distinct from present " ++ presentName) $
                    sorter present `shouldNotBe` sorter Nothing
              )
              absentCases
      )
      sorters

  describe "heap helpers" $ do
    it "heapBuild of absent should return absent" $
      heapBuild Nothing `shouldBe` Nothing
    it "siftDown of absent should return absent" $
      siftDown Nothing 0 0 `shouldBe` Nothing
    it "heapBuild should keep empty and singleton sequences" $ do
      heapBuild (Just []) `shouldBe` Just []
      heapBuild (Just [7]) `shouldBe` Just [7]
    it "siftDown should reject invalid bounds" $ do
      siftDown (Just [4, 2, 1, 3]) (-1) 4 `shouldBe` Nothing
      siftDown (Just [4, 2, 1, 3]) 4 4 `shouldBe` Nothing
      siftDown (Just [4, 2, 1, 3]) 2 2 `shouldBe` Nothing
      siftDown (Just [4, 2, 1, 3]) 0 5 `shouldBe` Nothing
    it "siftDown should repair a valid call into a max-heap" $
      fmap (isMaxHeap 3) (siftDown (Just [1, 5, 3]) 0 3) `shouldBe` Just True
    mapM_
      ( \(caseName, standardInput) -> describe caseName $ do
          it "heapBuild should keep a permutation of the input" $
            fmap sort (heapBuild (Just standardInput)) `shouldBe` Just (sort standardInput)
          it "heapBuild and every extraction should keep parent >= children" $
            fmap (all (\(a, xs) -> isMaxHeap a xs)) (heapStates standardInput)
              `shouldBe` Just True
          it "every extraction should keep a sorted suffix with prefix <= suffix" $
            fmap
              ( all
                  ( \(a, xs) ->
                      let (prefix, suffix) = splitAt a xs
                       in isNonDecreasing suffix
                            && (null prefix || null suffix || maximum prefix <= minimum suffix)
                  )
              )
              (heapStates standardInput)
              `shouldBe` Just True
          it "extractions should end with the sorted sequence" $
            fmap (snd . last) (heapStates standardInput) `shouldBe` Just (sort standardInput)
      )
      heapInputs

  describe "red-black tree" $ do
    it "rbEmpty should have no nodes and an empty sequence" $ do
      rbSnapshot rbEmpty `shouldBe` RBLeaf
      rbToSequence rbEmpty `shouldBe` []
    mapM_
      ( \(caseName, standardInput) ->
          describe caseName $ do
            let steps = scanl rbInsert rbEmpty standardInput
                inserted = drop 1 steps
            it "each insertion should keep BST order with ancestor bounds" $
              all (bstOk Nothing Nothing . rbSnapshot) inserted `shouldBe` True
            it "each insertion should keep a black root" $
              all ((== Black) . colorOf . rbSnapshot) inserted `shouldBe` True
            it "each insertion should have no red-red links" $
              all (noRedRed . rbSnapshot) inserted `shouldBe` True
            it "each insertion should keep equal black height" $
              all ((/= Nothing) . blackHeight . rbSnapshot) inserted `shouldBe` True
            it "each insertion should keep positive counts summing to the insertions" $
              [ countsOk (rbSnapshot t) && totalCount (rbSnapshot t) == n
              | (n, t) <- zip [1 :: Int ..] inserted
              ]
                `shouldBe` map (const True) inserted
            it "each insertion should have no red right links (LLRB)" $
              all (noRedRight . rbSnapshot) inserted `shouldBe` True
            it "rbToSequence should emit the sorted input in-order" $
              rbToSequence (foldl' rbInsert rbEmpty standardInput)
                `shouldBe` sort standardInput
      )
      treeSequences
