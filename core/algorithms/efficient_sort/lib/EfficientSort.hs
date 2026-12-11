-- | Módulo 08: ordenación eficiente (quick, merge, heap y árbol rojo-negro).
--
-- Contrato: @Nothing@ es la secuencia ausente y @Just []@ la presente vacía, de modo que se
-- distinguen. Las listas de Haskell son inmutables, así que ninguno de los cuatro algoritmos
-- puede mutar la entrada: todos devuelven una secuencia nueva (la propiedad física del
-- contenedor no es observable).
--
-- Costes reales de esta adaptación (familia F5, sin escritura O(1) sobre listas):
--
--   * Quick: tres grupos con pivote central obtenido por recorrido. Cada nivel cuesta O(n) en
--     tamaño, acceso al medio, partición y concatenación, y se hacen dos llamadas recursivas,
--     así que no se hereda la pila O(log n) del buffer mutable: partes equilibradas dan
--     O(n log n) y el peor caso O(n²). Todos iguales termina tras una partición.
--   * Merge: top-down con @div n 2@, mitades por recorrido lineal y fusión que prefiere la
--     izquierda en los empates; O(n log n) y estable.
--   * Heap: buffer mutable local (@STArray@) con lectura y escritura O(1) reales; construir
--     cuesta O(n), cada descenso O(log n) y ordenar O(n log n), con O(n) de buffer y nada más.
--     La conversión lista ↔ array es O(n) y se contabiliza aparte.
--   * Árbol: LLRB 2-3 persistente, con reconstrucción del camino y compartición de los
--     subárboles intactos; la emisión encadena la clave @count@ veces en Θ(n).
--
-- Superficie de prueba (Vía B, no API de dominio): @heapBuild@, @siftDown@, @rbEmpty@,
-- @rbInsert@, @rbToSequence@ y @rbSnapshot@. Las invariantes las comprueba @test/@; aquí no hay
-- un @isValid@ opaco. Una llamada inválida devuelve @Nothing@.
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

import Control.Monad.ST (ST, runST)
import Data.Array.ST (STArray, newListArray, readArray, writeArray)

-- | Color del enlace entrante de un nodo LLRB: la hoja ausente es negra.
data RBColor = Red | Black
  deriving (Eq, Show)

-- | Nodo propio del módulo: color, clave, multiplicidad y sus dos subárboles. La hoja ausente
-- es @RBLeaf@ y el contador pertenece a la clave, no al tamaño del subárbol.
data RBNode
  = RBLeaf
  | RBNode RBColor Int Int RBNode RBNode
  deriving (Eq, Show)

-- | Árbol rojo-negro opaco; se inspecciona con 'rbSnapshot'.
newtype RBTree = RBTree RBNode
  deriving (Eq, Show)

-- ---------------------------------------------------------------------------
-- Quick sort: tres grupos con pivote central
-- ---------------------------------------------------------------------------

-- | Valor del índice central obtenido por recorrido; el pivote es un valor existente de la
-- lista y se elige de nuevo en cada subproblema.
middlePivot :: [Int] -> Int
middlePivot xs = xs !! (length xs `div` 2)

-- | Un solo recorrido que reparte en menores, iguales y mayores. El grupo igual no se vuelve a
-- comparar y conserva todas sus apariciones.
quickSortHelper :: [Int] -> [Int]
quickSortHelper [] = []
quickSortHelper [x] = [x]
quickSortHelper xs =
  let pivot = middlePivot xs
      less = filter (< pivot) xs
      equal = filter (== pivot) xs
      greater = filter (> pivot) xs
  in quickSortHelper less ++ equal ++ quickSortHelper greater

quickSort :: Maybe [Int] -> Maybe [Int]
quickSort Nothing = Nothing
quickSort (Just xs) = Just (quickSortHelper xs)

-- ---------------------------------------------------------------------------
-- Merge sort: top-down y estable
-- ---------------------------------------------------------------------------

-- | Fusiona dos secuencias ordenadas prefiriendo la izquierda en los empates.
merge :: [Int] -> [Int] -> [Int]
merge [] ys = ys
merge xs [] = xs
merge (x : xs) (y : ys)
  | x <= y = x : merge xs (y : ys)
  | otherwise = y : merge (x : xs) ys

mergeSortHelper :: [Int] -> [Int]
mergeSortHelper [] = []
mergeSortHelper [x] = [x]
mergeSortHelper xs =
  let mid = length xs `div` 2
      left = mergeSortHelper (take mid xs)
      right = mergeSortHelper (drop mid xs)
  in merge left right

mergeSort :: Maybe [Int] -> Maybe [Int]
mergeSort Nothing = Nothing
mergeSort (Just xs) = Just (mergeSortHelper xs)

-- ---------------------------------------------------------------------------
-- Heap sort: max-heap plano sobre un buffer mutable local
-- ---------------------------------------------------------------------------

-- | Intercambia dos posiciones del buffer.
swapArray :: STArray s Int Int -> Int -> Int -> ST s ()
swapArray arr i j = do
  vi <- readArray arr i
  vj <- readArray arr j
  writeArray arr i vj
  writeArray arr j vi

-- | Valor del hijo si está dentro de la parte activa del heap.
childCandidate :: STArray s Int Int -> Int -> Int -> ST s (Maybe (Int, Int))
childCandidate arr active child
  | child < active = do
      value <- readArray arr child
      pure (Just (child, value))
  | otherwise = pure Nothing

-- | Restaura la propiedad de max-heap en @[0, active)@ desde @root@. Precondición interna:
-- @0 <= root < active <= n@.
siftArray :: STArray s Int Int -> Int -> Int -> ST s ()
siftArray arr active root0 = go root0
  where
    go current = do
      currentValue <- readArray arr current
      leftChild <- childCandidate arr active (2 * current + 1)
      rightChild <- childCandidate arr active (2 * current + 2)
      let (largest, _) =
            foldl1 bigger ((current, currentValue) : [c | Just c <- [leftChild, rightChild]])
      if largest == current
        then pure ()
        else swapArray arr current largest >> go largest

    bigger a b = if snd b > snd a then b else a

-- | Construcción bottom-up del max-heap: O(n).
buildArray :: STArray s Int Int -> Int -> ST s ()
buildArray arr n = mapM_ (siftArray arr n) [n `div` 2 - 1, n `div` 2 - 2 .. 0]

-- | Extrae el máximo repetidamente dejando el sufijo ordenado.
extractAll :: STArray s Int Int -> Int -> ST s ()
extractAll arr n = go (n - 1)
  where
    go end
      | end < 1 = pure ()
      | otherwise = do
          swapArray arr 0 end
          siftArray arr end 0
          go (end - 1)

-- | Secuencia plana del buffer, sin exponerlo al llamador.
bufferToList :: STArray s Int Int -> Int -> ST s [Int]
bufferToList arr n = mapM (readArray arr) [0 .. n - 1]

heapSort :: Maybe [Int] -> Maybe [Int]
heapSort Nothing = Nothing
heapSort (Just xs)
  | length xs <= 1 = Just xs
  | otherwise = Just $ runST $ do
      arr <- newListArray (0, n - 1) xs
      buildArray arr n
      extractAll arr n
      bufferToList arr n
  where
    n = length xs

-- | Construye el max-heap y devuelve la secuencia plana resultante.
heapBuild :: Maybe [Int] -> Maybe [Int]
heapBuild Nothing = Nothing
heapBuild (Just xs) = Just $ runST $ do
  arr <- newListArray (0, n - 1) xs
  buildArray arr n
  bufferToList arr n
  where
    n = length xs

-- | Repara el heap desde @root@ dentro de las primeras @active@ posiciones. Exige
-- @0 <= root < active <= longitud@ y devuelve @Nothing@ sin tocar la secuencia si la llamada
-- es inválida.
siftDown :: Maybe [Int] -> Int -> Int -> Maybe [Int]
siftDown Nothing _ _ = Nothing
siftDown (Just xs) root active
  | root < 0 || root >= active || active > length xs = Nothing
  | otherwise = Just $ runST $ do
      arr <- newListArray (0, n - 1) xs
      siftArray arr active root
      bufferToList arr n
  where
    n = length xs

-- ---------------------------------------------------------------------------
-- Árbol rojo-negro LLRB 2-3 persistente
-- ---------------------------------------------------------------------------

isRed :: RBNode -> Bool
isRed RBLeaf = False
isRed (RBNode color _ _ _ _) = color == Red

leftOf :: RBNode -> RBNode
leftOf RBLeaf = RBLeaf
leftOf (RBNode _ _ _ left _) = left

rightOf :: RBNode -> RBNode
rightOf RBLeaf = RBLeaf
rightOf (RBNode _ _ _ _ right) = right

leftLeftRed :: RBNode -> Bool
leftLeftRed node = isRed (leftOf (leftOf node))

-- | El hijo hereda el color del enlace y el nodo pasa a rojo: el contador viaja con su clave.
rotateLeft :: RBNode -> RBNode
rotateLeft (RBNode color key count left right) =
  case right of
    RBLeaf -> RBNode color key count left right
    RBNode _ childKey childCount childLeft childRight ->
      RBNode
        color
        childKey
        childCount
        (RBNode Red key count left childLeft)
        childRight
rotateLeft RBLeaf = RBLeaf

rotateRight :: RBNode -> RBNode
rotateRight (RBNode color key count left right) =
  case left of
    RBLeaf -> RBNode color key count left right
    RBNode _ childKey childCount childLeft childRight ->
      RBNode
        color
        childKey
        childCount
        childLeft
        (RBNode Red key count childRight right)
rotateRight RBLeaf = RBLeaf

-- | Presupone ambos hijos presentes y rojos, garantizado por la inserción.
flipColors :: RBNode -> RBNode
flipColors RBLeaf = RBLeaf
flipColors (RBNode color key count left right) =
  RBNode
    (if color == Red then Black else Red)
    key
    count
    (recolor left)
    (recolor right)
  where
    recolor RBLeaf = RBLeaf
    recolor (RBNode c k n l r) = RBNode (if c == Red then Black else Red) k n l r

-- | Las tres reglas en orden: una rotación puede exponer la siguiente.
repair :: RBNode -> RBNode
repair node =
  let afterLeft =
        if isRed (rightOf node) && not (isRed (leftOf node))
          then rotateLeft node
          else node
      afterRight =
        if isRed (leftOf afterLeft) && leftLeftRed afterLeft
          then rotateRight afterLeft
          else afterLeft
  in if isRed (leftOf afterRight) && isRed (rightOf afterRight)
       then flipColors afterRight
       else afterRight

-- | Un duplicado solo incrementa el contador del nodo.
insertNode :: RBNode -> Int -> RBNode
insertNode RBLeaf value = RBNode Red value 1 RBLeaf RBLeaf
insertNode (RBNode color key count left right) value
  | value < key = repair (RBNode color key count (insertNode left value) right)
  | value > key = repair (RBNode color key count left (insertNode right value))
  | otherwise = RBNode color key (count + 1) left right

blacken :: RBNode -> RBNode
blacken RBLeaf = RBLeaf
blacken (RBNode _ key count left right) = RBNode Black key count left right

rbEmpty :: RBTree
rbEmpty = RBTree RBLeaf

-- | Inserción completa: repara el camino recorrido y pinta la raíz de negro.
rbInsert :: RBTree -> Int -> RBTree
rbInsert (RBTree root) value = RBTree (blacken (insertNode root value))

-- | Emisión in-order encadenando la clave @count@ veces sobre la cola: Θ(n).
emit :: RBNode -> [Int] -> [Int]
emit RBLeaf rest = rest
emit (RBNode _ key count left right) rest =
  emit left (replicate count key ++ emit right rest)

rbToSequence :: RBTree -> [Int]
rbToSequence (RBTree root) = emit root []

-- | Instantánea estructural de solo lectura para las comprobaciones de invariantes.
rbSnapshot :: RBTree -> RBNode
rbSnapshot (RBTree root) = root

redBlackTreeSort :: Maybe [Int] -> Maybe [Int]
redBlackTreeSort Nothing = Nothing
redBlackTreeSort (Just xs) = Just (rbToSequence (foldl rbInsert rbEmpty xs))
