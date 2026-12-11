# Efficient Sort — Haskell

Implementación de la especificación [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **Haskell**, con un enfoque funcional persistente y buffer mutable encapsulado (`STArray`) para el montículo.

**ES:** Implementa manualmente **Quick Sort**, **Merge Sort**, **Heap Sort** y **Red-Black Tree Sort** (LLRB 2-3 persistente con nodo propio `RBNode`), junto con la superficie de inspección de Vía B para pruebas. El proyecto se gestiona con **Cabal** y se verifica con **Hspec**.

**EN:** Manually implements **Quick Sort**, **Merge Sort**, **Heap Sort**, and **Red-Black Tree Sort** (persistent 2-3 LLRB with its own `RBNode` type), together with the Path B inspection surface for testing. The package is managed with **Cabal** and verified with **Hspec**.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| `lib/EfficientSort.hs` | Implementación de los cuatro algoritmos, `RBNode`/`RBTree` propios y helpers de inspección Vía B / Implementation of the four algorithms, own `RBNode`/`RBTree`, and Path B inspection helpers |
| `test/EfficientSortSpec.hs` | Suite Hspec: 140 ejemplos cubriendo ordenamiento, ausencia, invariantes del heap y del LLRB / Hspec suite: 140 examples covering sorting, absence, heap invariants, and LLRB invariants |
| `test/RunTests.hs` | Punto de entrada del runner que ejecuta `EfficientSortSpec.spec` / Runner entry point executing `EfficientSortSpec.spec` |
| `efficient-sort.cabal` | Manifiesto Cabal: librería (`EfficientSort`), suite (`efficient-sort-test`), dependencias y `-Wall` / Cabal manifest: library, test suite, dependencies, and `-Wall` |
| `CHANGELOG.md` | Historial de cambios del paquete / Package changelog |
| `.gitignore` | Exclusión de `dist-newstyle/` y artefactos de GHC / Excludes `dist-newstyle/` and GHC build artifacts |

**ES:** Desviación respecto a la ubicación esperada por la especificación (`src/efficient_sort.ext`, `test/efficient_sort_test.ext`, `test/run_tests.ext`): Cabal 3.16 y las convenciones de Haskell usan `lib/` con módulos en `PascalCase` (`lib/EfficientSort.hs`), `test/EfficientSortSpec.hs` y `test/RunTests.hs` (siguiendo la segunda base homologada `numbers`, mientras que la primera base `data_structures_basics` usó `src/`). Se justifica también en _Adaptaciones idiomáticas_.

**EN:** Deviation from the specification's expected layout (`src/efficient_sort.ext`, `test/efficient_sort_test.ext`, `test/run_tests.ext`): Cabal 3.16 and Haskell conventions use `lib/` with `PascalCase` module names (`lib/EfficientSort.hs`), `test/EfficientSortSpec.hs`, and `test/RunTests.hs` (following the second homologated reference `numbers`, whereas the first reference `data_structures_basics` used `src/`). Also justified under _Idiomatic adaptations_.

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El paquete se inicializó manualmente siguiendo la estructura estándar de Cabal (`cabal-version: 3.16`, `Haskell2010`), con `ghc-options: -Wall` en un bloque `common warnings` compartido por librería y pruebas. Solo depende de `base`, `array` (para `STArray` local en `heapSort`) y `hspec` en el target de pruebas.

**EN:** The package was initialized manually following standard Cabal layout (`cabal-version: 3.16`, `Haskell2010`), with `ghc-options: -Wall` in a `common warnings` stanza shared by library and tests. It depends only on `base`, `array` (for local `STArray` in `heapSort`), and `hspec` in the test target.

## 📄 Configuración clave / Key Configuration

| Elemento / Item | Detalle / Detail |
|---|---|
| `efficient-sort.cabal` | Declara `library` (`hs-source-dirs: lib`, `exposed-modules: EfficientSort`, `build-depends: base ^>=4.20.2.0, array ^>=0.5.8.0`) y `test-suite efficient-sort-test` (`type: exitcode-stdio-1.0`, `main-is: RunTests.hs`, `other-modules: EfficientSortSpec`, `build-depends: base, efficient-sort, hspec ^>=2.11.0`). |
| `common warnings` | Activa `ghc-options: -Wall` tanto en la librería como en la suite de pruebas. |

## 🚀 Compilación y ejecución / Build & Run

```bash
cd haskell/core/algorithms/efficient_sort
cabal build
cabal test
```

**Salida real / Actual output:**

```text
Up to date
Build profile: -w ghc-9.10.3 -O1
In order, the following will be built (use -v for more details):
 - efficient-sort-0.1.0.0 (test:efficient-sort-test) (first run)
Preprocessing test suite 'efficient-sort-test' for efficient-sort-0.1.0.0...
Building test suite 'efficient-sort-test' for efficient-sort-0.1.0.0...
Running 1 test suites...
Test suite efficient-sort-test: RUNNING...
... (140 examples across sorting, absent input, heap helpers, and red-black tree) ...
Finished in 0.0058 seconds
140 examples, 0 failures
Test suite efficient-sort-test: PASS
Test suite logged to:
~/programming_languages/haskell/core/algorithms/efficient_sort/./dist-newstyle/build/x86_64-linux/ghc-9.10.3/efficient-sort-0.1.0.0/t/efficient-sort-test/test/efficient-sort-0.1.0.0-efficient-sort-test.log
1 of 1 test suites (1 of 1 test cases) passed.
```

**ES:** La salida completa de la ejecución de verificación se encuentra en el acta de evidencia [`docs/evidence/algorithms/efficient_sort/haskell.md`](../../../../docs/evidence/algorithms/efficient_sort/haskell.md).

**EN:** The full output of the verification run is recorded in the evidence file [`docs/evidence/algorithms/efficient_sort/haskell.md`](../../../../docs/evidence/algorithms/efficient_sort/haskell.md).

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quickSort` | `Maybe [Int] → Maybe [Int]` | $O(n \log n)$ promedio / average, $O(n^2)$ peor / worst; espacio $O(n)$ / space $O(n)$ | Partición funcional en 3 grupos (`<`, `==`, `>`) con pivote central; devuelve lista nueva sin mutar entrada / Functional 3-way partition with middle pivot; returns new list without mutating input |
| `mergeSort` | `Maybe [Int] → Maybe [Int]` | $O(n \log n)$ en todos los casos / all cases; espacio $O(n)$ / space $O(n)$ | Top-down por mitades (`take`/`drop`) y fusión estable (`x <= y` prefiere izquierda) / Top-down halving and stable merge (`x <= y` prefers left) |
| `heapSort` | `Maybe [Int] → Maybe [Int]` | $O(n \log n)$ peor / worst; espacio $O(n)$ / space $O(n)$ | Max-heap plano sobre `STArray` mutable local (`O(1)` lectura/escritura) dentro de `runST`; conversión lista ↔ array `O(n)` / Flat max-heap on local mutable `STArray` (`O(1)` read/write) inside `runST`; list ↔ array conversion `O(n)` |
| `redBlackTreeSort` | `Maybe [Int] → Maybe [Int]` | $O(n \log(d+1))$ construcción + $\Theta(n)$ emisión / build + emit; espacio $O(n)$ / space $O(n)$ | LLRB 2-3 persistente con `RBNode` propio (`count` por clave) y emisión in-order lineal / Persistent 2-3 LLRB with own `RBNode` (per-key `count`) and linear in-order emission |
| `heapBuild` | `Maybe [Int] → Maybe [Int]` | $O(n)$ tiempo y espacio / time & space | Helper Vía B: construye max-heap bottom-up en `STArray` y devuelve la secuencia plana / Path B helper: bottom-up max-heap build in `STArray` returning flat list |
| `siftDown` | `Maybe [Int] → Int → Int → Maybe [Int]` | $O(\log n)$ tiempo, $O(n)$ copia / time, copy | Helper Vía B: repara desde `root` en `[0, active)`; valida `0 <= root < active <= length xs` / Path B helper: sifts down from `root` in `[0, active)`; validates bounds |
| `rbEmpty`, `rbInsert`, `rbToSequence`, `rbSnapshot` | API de inspección Vía B / Path B inspection API | `O(1)`, `O(log d)`, `Θ(n)`, `O(1)` | Superficie de solo lectura para que `test/` verifique invariantes LLRB tras cada inserción / Read-only surface so `test/` verifies LLRB invariants after each insertion |

### Explicación teórica y ejemplos razonados / Theoretical explanation & worked examples

1. **Quick Sort (`quickSort`)**
   - **Idea y pasos / Idea & steps:** Elige el pivote del índice central (`xs !! (length xs `div` 2)`), reparte la lista en tres sublistas (`less`, `equal`, `greater`) en recorridos lineales y concatena `quickSortHelper less ++ equal ++ quickSortHelper greater`.
   - **Invariante y terminación / Invariant & termination:** Todo elemento en `less` es `< pivot`, todo elemento en `equal` es `== pivot` y todo elemento en `greater` es `> pivot`. Como `pivot` pertenece a `xs`, `equal` tiene al menos un elemento, así que `length less < length xs` y `length greater < length xs`; las llamadas recursivas operan sobre listas estrictamente menores hasta `[]` o `[x]`.
   - **Coste y propiedad / Cost & ownership:** Cada nivel cuesta $O(n)$ en longitud, acceso al medio, tres filtros y concatenación. Particiones equilibradas dan $O(n \log n)$; pivotes extremos repetidos dan $O(n^2)$ (pero entradas con todos iguales terminan en una sola partición en $O(n)$). Al usar listas inmutables y dos llamadas recursivas, el espacio auxiliar/pila es $O(n)$ en el peor caso y la salida es una lista nueva.
   - **Ejemplo razonado / Worked example:** Para `[4, 10, 3, 5, 1, 4]` (longitud 6, índice medio 3 → pivote `5`): `less = [4, 3, 1, 4]`, `equal = [5]`, `greater = [10]`. En `[4, 3, 1, 4]` (índice medio 2 → pivote `1`): `less = []`, `equal = [1]`, `greater = [4, 3, 4]`, que con pivote `3` separa `[]`, `[3]` y `[4, 4]`. Resultado: `[1, 3, 4, 4, 5, 10]`.

2. **Merge Sort (`mergeSort`)**
   - **Idea y pasos / Idea & steps:** Divide la lista en dos mitades (`take mid xs`, `drop mid xs` con `mid = length xs `div` 2`), ordena recursivamente ambas y las combina en `merge` comparando solo las dos cabezas.
   - **Invariante y terminación / Invariant & termination:** En `merge`, las listas pendientes están ordenadas; elegir `x` cuando `x <= y` garantiza que cada elemento emitido es `<=` todos los restantes y conserva el orden relativo de iguales (estabilidad). Para `length xs >= 2`, `0 < mid < length xs`, por lo que ambas mitades son estrictamente más cortas y la recursión alcanza `[]` o `[x]`.
   - **Coste y propiedad / Cost & ownership:** $\log_2 n$ niveles de profundidad con trabajo $O(n)$ por nivel (división + fusión), resultando $O(n \log n)$ en todos los casos y $O(n)$ de espacio auxiliar. Preserva intacta la lista de entrada.
   - **Ejemplo razonado / Worked example:** `[4, 1, 3, 2]` se divide en `[4, 1]` y `[3, 2]`, que producen `[1, 4]` y `[2, 3]`. Al fusionar: `1 <= 2` → `1`; `4 > 2` → `2`; `4 > 3` → `3`; resta `[4]` → `[1, 2, 3, 4]`.

3. **Heap Sort (`heapSort`)**
   - **Idea y pasos / Idea & steps:** Copia la lista a un buffer mutable local `STArray s Int Int` de índices `[0, n-1]`, construye un max-heap bottom-up aplicando `siftArray` desde `n `div` 2 - 1` hasta `0`, y luego extrae `n - 1` veces intercambiando la raíz máxima (`0`) con el final activo `end` y reparando `[0, end)` con `siftArray`.
   - **Invariante y terminación / Invariant & termination:** En `siftArray`, los subárboles hijos ya son max-heaps; intercambiar con el hijo mayor restaura el nivel actual y solo puede violar el subárbol elegido, descendiendo estrictamente hasta una hoja o un padre `>=` sus hijos. Durante la extracción, el prefijo `[0, end]` es un max-heap, el sufijo `[end+1, n-1]` está ordenado y todo elemento del prefijo es `<=` todo elemento del sufijo.
   - **Coste y propiedad / Cost & ownership:** El acceso e intercambio en `STArray` son $O(1)$ reales: construir cuesta $O(n)$, cada extracción $O(\log n)$ y ordenar $O(n \log n)$ peor caso. La conversión inicial lista → `STArray` y final `bufferToList` cuestan $O(n)$ y asignan $O(n)$ memoria local encapsulada en `runST` (sin exponer mutabilidad al llamador).
   - **Ejemplo razonado / Worked example:** `[2, 1, 3]` en `STArray`: `buildArray` (`i = 0`) intercambia `2` con su mayor hijo `3` → `[3, 1, 2]`. Extracción `end = 2`: intercambia `3` y `2` → `[2, 1 | 3]`, `siftArray` mantiene `[2, 1]`. `end = 1`: intercambia `2` y `1` → `[1 | 2, 3]`. Resultado: `[1, 2, 3]`.

4. **Red-Black Tree Sort (`redBlackTreeSort`)**
   - **Idea y pasos / Idea & steps:** Inserta cada entero en un árbol LLRB 2-3 persistente (`RBNode color key count left right`) donde un enlace rojo izquierdo representa un nodo 3 lógico y las claves repetidas incrementan `count`. Luego recorre el árbol in-order con `emit` usando un acumulador de cola (`emit left (replicate count key ++ emit right rest)`).
   - **Invariante y terminación / Invariant & termination:** Tras cada inserción completa (`rbInsert`), el árbol mantiene orden ABB estricto por clave, raíz negra (`blacken`), ausencia de enlaces rojos derechos (`rotateLeft`), ausencia de dos rojos consecutivos a la izquierda (`rotateRight`), `flipColors` para dividir nodos 4 temporales, igual altura negra en todos los caminos y `count > 0` cuya suma iguala las inserciones. Cada paso de inserción desciende hacia una hoja `RBLeaf` y cada llamada de `emit` visita cada nodo una sola vez.
   - **Coste y propiedad / Cost & ownership:** Con $d$ claves distintas y $n$ elementos, la altura es $O(\log(d+1))$, la construcción cuesta $O(n \log(d+1))$ reconstruyendo solo el camino modificado (compartiendo subárboles intactos) y la emisión in-order cuesta $\Theta(n)$ al construir la lista por la derecha sin concatenaciones repetidas de prefijos.
   - **Ejemplo razonado / Worked example:** Insertar `1`, `2`, `3`: `1` crea nodo rojo que se ennegrece → `B(1)`. Insertar `2` a la derecha crea enlace rojo derecho → `rotateLeft` → `B(2, R(1), Leaf)`. Insertar `3` a la derecha crea `B(2, R(1), R(3))` → `flipColors` vuelve rojos ambos hijos a negros y la raíz a roja, y `blacken` la fija negra → `B(2, B(1), B(3))`.

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| `STArray s Int Int` encapsulado en `runST` para `heapSort` | Indexar listas `[Int]` (`O(n)`) o usar `Data.Sequence` (`O(log n)`) | Evita la degradación $O(n^2 \log n)$ de listas enlazadas y logra lectura/escritura $O(1)$ reales en un heap plano manteniendo pureza referencial externa |
| Partición de 3 vías (`less`, `equal`, `greater`) en `quickSort` | Simular Hoare con índices sobre `STArray` | En F5 (listas inmutables V2), el reparto funcional en 3 grupos expresa el algoritmo sin mutabilidad y además resuelve entradas con todos iguales en $O(n)$ |
| LLRB 2-3 persistente con `RBNode` propio (`count` por clave) | Árbol de Okasaki o rojo-negro convencional con punteros al padre | Sigue la variante de referencia de la especificación sin punteros al padre y comparte subárboles intactos en cada inserción |
| Superficie Vía B (`heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence`, `rbSnapshot`) | Exponer `isValid` booleano en `lib/` o tests internos | Mantiene la separación `lib/`–`test/` y permite que `EfficientSortSpec` compruebe independientemente todas las invariantes tras cada paso |

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `absent` frente a secuencia vacía `[]` | Uso de `Maybe [Int]` (`Nothing` = ausente, `Just []` = vacía presente) | En Haskell, `[Int]` no tiene un valor nulo nativo; sin `Maybe` sería imposible distinguir `absent` de `[]` (permitido en Fase 1 por restricción del lenguaje) |
| Quick y Heap *in-place* devolviendo la misma secuencia | `quickSort` y `heapSort` son funciones puras que devuelven una nueva lista `Maybe [Int]` | Las listas de Haskell son inmutables (familia F5 / V2); la mutación dentro de `heapSort` queda confinada a un `STArray` local en `runST` |
| Ubicación esperada `src/efficient_sort.ext` | `lib/EfficientSort.hs`, `test/EfficientSortSpec.hs`, `test/RunTests.hs` | Convención de Cabal 3.16 y nombres de módulo en `PascalCase`, alineada con la base `numbers` |
| `sift_down(arr, n, root)` de la especificación | `siftDown :: Maybe [Int] -> Int -> Int -> Maybe [Int]` (parámetros `(xs, root, active)`) | Adapta la firma a estilo Haskell curried devolviendo `Nothing` si `xs` es `Nothing` o si `root < 0 \|\| root >= active \|\| active > length xs` |

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort` | Entrada ausente (`absent`) | `Nothing` (distinto de `Just []`) | `quickSort Nothing == Nothing` |
| `heapBuild` | Entrada ausente (`absent`) | `Nothing` | `heapBuild Nothing == Nothing` |
| `siftDown` | Entrada ausente o límites inválidos (`root < 0`, `root >= active`, `active > length xs`) | `Nothing` | `siftDown (Just [4,2,1,3]) 0 5 == Nothing` |
| `rbEmpty`, `rbInsert`, `rbToSequence`, `rbSnapshot` | Tipos totales sobre `RBTree` y `Int` | No aplica (operaciones totales sin estado de fallo) | `rbToSequence rbEmpty == []` |

## ✅ Cobertura de pruebas / Test coverage

**ES:** Trazabilidad de la suite existente (`unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`):
- `{quickSort, mergeSort, heapSort, redBlackTreeSort}` → 14 filas de entrada presente + `Nothing` vs `Just []`/`Just [0]`/`Just [-1]` → grupos `"sorting (4 algorithms, all present-input rows)"` y `"absent input"` → `test/EfficientSortSpec.hs` (`efficient-sort-test`) → `test/RunTests.hs` (`cabal test`).
- `{heapBuild, siftDown}` → ausencia, vacío/singleton, límites inválidos y 5 entradas (impar, par, duplicados, negativos, inverso) verificando permutación, `padre >= hijos`, sufijo ordenado y `prefijo <= sufijo` tras construir y en cada extracción → grupo `"heap helpers"` → `test/EfficientSortSpec.hs` → `test/RunTests.hs`.
- `{rbEmpty, rbInsert, rbToSequence, rbSnapshot}` → árbol vacío y 6 secuencias de referencia verificando 6 invariantes LLRB tras cada inserción + emisión in-order → grupo `"red-black tree"` → `test/EfficientSortSpec.hs` → `test/RunTests.hs`.

**EN:** Traceability of the existing suite (`unit/variant → applicable cases → logical group → file/suite → runner`):
- `{quickSort, mergeSort, heapSort, redBlackTreeSort}` → 14 present-input rows + `Nothing` vs `Just []`/`Just [0]`/`Just [-1]` → `"sorting (4 algorithms, all present-input rows)"` and `"absent input"` → `test/EfficientSortSpec.hs` (`efficient-sort-test`) → `test/RunTests.hs` (`cabal test`).
- `{heapBuild, siftDown}` → absence, empty/singleton, invalid bounds, and 5 inputs verifying permutation, `parent >= children`, sorted suffix, and `prefix <= suffix` after build and every extraction → `"heap helpers"` → `test/EfficientSortSpec.hs` → `test/RunTests.hs`.
- `{rbEmpty, rbInsert, rbToSequence, rbSnapshot}` → empty tree and 6 reference sequences verifying 6 LLRB invariants after every insertion + in-order emission → `"red-black tree"` → `test/EfficientSortSpec.hs` → `test/RunTests.hs`.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence `[12, 11, 13, 5, 6, 7]` | Sí / Yes | `test/EfficientSortSpec.hs:17` | Ejecutado en los 4 algoritmos / Run on all 4 algorithms |
| Secuencia con duplicados / Sequence with duplicates `[4, 10, 3, 5, 1, 4]` | Sí / Yes | `test/EfficientSortSpec.hs:18` | Verifica conservación de multiplicidad / Checks multiplicity |
| Todos iguales / All equal `[5, 5, 5]` | Sí / Yes | `test/EfficientSortSpec.hs:19` | Ejecutado en los 4 algoritmos / Run on all 4 algorithms |
| Ascendente / Ascending `[1, 2, 3, 4, 5]` | Sí / Yes | `test/EfficientSortSpec.hs:20` | Ejecutado en los 4 algoritmos / Run on all 4 algorithms |
| Ordenada inversamente / Reverse-ordered `[9, 8, 7, 6, 5, 4]` | Sí / Yes | `test/EfficientSortSpec.hs:21` | Ejecutado en los 4 algoritmos / Run on all 4 algorithms |
| Tamaño impar y par / Odd and even sizes `[3, 1, 2]`, `[4, 2, 1, 3]` | Sí / Yes | `test/EfficientSortSpec.hs:22-23` | Cubre ambos tamaños / Covers both sizes |
| Secuencia con negativos / Negatives `[0, -5, 7, -2, 3]` | Sí / Yes | `test/EfficientSortSpec.hs:24` | Ejecutado en los 4 algoritmos / Run on all 4 algorithms |
| Dos elementos / Two elements `[2, 1]`, `[1, 2]`, `[1, 1]` | Sí / Yes | `test/EfficientSortSpec.hs:25-27` | Tres subcasos separados / Three separate subcases |
| Negativos repetidos / Repeated negatives `[-1, 0, -1]` | Sí / Yes | `test/EfficientSortSpec.hs:28` | Ejecutado en los 4 algoritmos / Run on all 4 algorithms |
| Un solo elemento y vacía / Single element and empty `[1]`, `[]` | Sí / Yes | `test/EfficientSortSpec.hs:29-30` | Dos subcasos separados / Two separate subcases |
| Entrada ausente / Absent input `Nothing` | Sí / Yes | `test/EfficientSortSpec.hs:161-174` | Verifica `Nothing` distinto de `Just []`, `Just [0]`, `Just [-1]` |
| Invariantes de Heap / Heap invariants | Sí / Yes | `test/EfficientSortSpec.hs:176-214` | Cubre `heapBuild`, `siftDown`, límites inválidos y extracciones |
| Invariantes de Rojo-Negro (LLRB) / Red-Black (LLRB) invariants | Sí / Yes | `test/EfficientSortSpec.hs:216-247` | Cubre 6 secuencias y 6 invariantes tras cada inserción |

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Ausencia de mutación observable en `[Int]` | `quickSort` y `heapSort` no mutan la entrada del llamador y `heapSort` requiere $O(n)$ de conversión lista ↔ `STArray` | Propio de listas inmutables en Haskell (F5); en `heapSort` se encapsula `STArray` para preservar $O(n \log n)$ peor caso |
| Pila $O(n)$ en `quickSort` y `mergeSort` | La recursión sobre listas enlazadas no acota la pila a $O(\log n)$ como el bucle sobre la partición mayor en V1 | Documentado como coste real de F5/V2 |

## 📝 Notas de implementación / Implementation Notes

- **Inmutabilidad y propiedad / Immutability & ownership:** Todas las listas `[Int]` y árboles `RBTree` son inmutables y persistentes; compartir listas vacías o subárboles intactos es seguro y no requiere copias profundas manuales.
- **Buffer mutable encapsulado / Encapsulated mutable buffer:** `heapSort`, `heapBuild` y `siftDown` usan `STArray s Int Int` dentro de `runST` para obtener acceso e intercambio `O(1)` reales sin filtrar estado mutable al exterior.
- **TCO y recursión / TCO & recursion:** `siftArray` (`go`) y `extractAll` (`go`) dentro de `ST` son auto-recursivas de cola; `quickSortHelper`, `mergeSortHelper` e `insertNode` realizan recursión estructural sobre árboles/listas finitas.
- **Vía B / Path B:** Las comprobaciones de invariantes (`bstOk`, `noRedRed`, `noRedRight`, `blackHeight`, `countsOk`, `isMaxHeap`) residen íntegramente en `test/EfficientSortSpec.hs`.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación (incluyendo `Option`/`Maybe` por restricción para `absent`) o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation (including `Option`/`Maybe` by restriction for `absent`), or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | [`data_structures_basics`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | [`numbers`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [GHC & Haskell 2010 / `Data.Array.ST`](https://hackage.haskell.org/package/array/docs/Data-Array-ST.html) |
