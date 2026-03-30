module Main where

import Control.Monad (replicateM)
import Control.Monad.State (State, evalState, state)
import Data.List (minimumBy, sortBy)
import Data.Ord (comparing)
import Numeric (showFFloat)
import System.Random (StdGen, mkStdGen, random, randomR)

type Bit = Bool

type Cromossomo = [Bit]

type RNG a = State StdGen a

data Individuo = Individuo {crom :: Cromossomo, aptidao :: Double}

tamPop, tamCrom, maxGeracoes :: Int
tamPop = 50
tamCrom = 12
maxGeracoes = 70

pc, pm :: Double
pc = 0.7 -- probabilidade de cruzamento
pm = 0.10 -- probabilidade de mutacao por bit

decodificar :: Cromossomo -> Double
decodificar c =
  fromIntegral (foldl (\a b -> 2 * a + fromEnum b) 0 c)
    / fromIntegral (2 ^ tamCrom - 1)
    * 512

-- f(X) = - |X * sin(sqrtX)|
objetivo :: Double -> Double
objetivo x = -(abs x * sin (sqrt (abs x)))

criarIndividuo :: Cromossomo -> Individuo
criarIndividuo c =
  let x = decodificar c
   in Individuo c (1 / (1 + abs (objetivo x)))

aleatorio :: RNG Double
aleatorio = state (randomR (0, 1))

bitAleatorio :: RNG Bit
bitAleatorio = state random

aleatorioInt :: Int -> Int -> RNG Int
aleatorioInt lo hi = state (randomR (lo, hi))

selecionar :: [Individuo] -> RNG Individuo
selecionar pop = do
  i1 <- aleatorioInt 0 (tamPop - 1)
  i2 <- aleatorioInt 0 (tamPop - 1)
  let a = pop !! i1
      b = pop !! i2
  return $ if aptidao a > aptidao b then a else b

cruzar :: Cromossomo -> Cromossomo -> RNG [Cromossomo]
cruzar a b = do
  r <- aleatorio
  if r > pc
    then return [a, b]
    else do
      k <- aleatorioInt 1 (tamCrom - 1)
      let (a1, a2) = splitAt k a
          (b1, b2) = splitAt k b
      return [a1 ++ b2, b1 ++ a2]

mutar :: Cromossomo -> RNG Cromossomo
mutar = mapM (\g -> (\r -> if r < pm then not g else g) <$> aleatorio)

passo :: [Individuo] -> RNG [Individuo]
passo pop = do
  let elite = melhor pop

  pais <- replicateM (tamPop - 1) (crom <$> selecionar pop)
  let pares = take (tamPop `div` 2) $ zip pais (drop 1 pais)

  filhos <- concat <$> mapM (uncurry cruzar) pares
  filhosMutados <- mapM mutar filhos

  let novaPop = map criarIndividuo filhosMutados

  return (elite : take (tamPop - 1) novaPop)

executar :: RNG [[Individuo]]
executar = do
  pop0 <- map criarIndividuo <$> replicateM tamPop (replicateM tamCrom bitAleatorio)
  evoluir pop0 maxGeracoes
  where
    evoluir pop 0 = return [pop]
    evoluir pop n = do
      pop' <- passo pop
      (pop :) <$> evoluir pop' (n - 1)

formatar :: Int -> Double -> String
formatar d x = showFFloat (Just d) x ""

mostrarBits :: Cromossomo -> String
mostrarBits = map (\b -> if b then '1' else '0')

melhor :: [Individuo] -> Individuo
melhor = minimumBy (comparing (objetivo . decodificar . crom))

imprimirLinha :: Int -> [Individuo] -> IO ()
imprimirLinha g pop =
  let b = melhor pop
      media = sum (map (objetivo . decodificar . crom) pop) / fromIntegral tamPop
   in putStrLn $
        pad 6 (show g)
          ++ pad 14 (formatar 5 (objetivo (decodificar (crom b))))
          ++ pad 14 (formatar 2 media)
          ++ pad 10 (formatar 2 (decodificar (crom b)))
  where
    pad n s = replicate (n - length s) ' ' ++ s

main :: IO ()
main = do
  let geracoes = evalState executar (mkStdGen 42)
      snapshots = [0, 3, 9, 18, 26, 36, 50, 69]
      melhorGlobal = melhor (concat geracoes)

  putStrLn "\n Minimização da função f(x) = -|x * sin(sqrt(x))|\n"
  putStrLn $ replicate 44 '-'
  putStrLn "   Ger         Melhor          Média         x"
  putStrLn $ replicate 44 '-'

  mapM_
    (uncurry imprimirLinha)
    [(g, pop) | (g, pop) <- zip [0 ..] geracoes, g `elem` snapshots]

  putStrLn $ replicate 44 '-'
  putStrLn "\nTop 5 soluções (última geração):"

  mapM_
    ( \i ->
        putStrLn $
          "  x="
            ++ formatar 2 (decodificar (crom i))
            ++ "  f(x)="
            ++ formatar 6 (objetivo (decodificar (crom i)))
            ++ "  "
            ++ mostrarBits (crom i)
    )
    (take 5 . sortBy (comparing (objetivo . decodificar . crom)) $ last geracoes)

  putStrLn $
    "\nMelhor de todas:  x="
      ++ formatar 4 (decodificar (crom melhorGlobal))
      ++ "  f(x)="
      ++ formatar 8 (objetivo (decodificar (crom melhorGlobal)))
