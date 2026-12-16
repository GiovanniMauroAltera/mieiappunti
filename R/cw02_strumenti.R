#' Classwork 02, strumenti: proporzioni, grafi e intervalli di Fisher
#'
#' Gli strumenti del Classwork 2 (passi 8-10): dati composizionali e CLR, grafi
#' top-K con gradi e Jaccard, intervalli di confidenza di Fisher con Bonferroni.
#'
#' @details
#'
#' Attenzione: il Passo 8 ridefinisce `p`, `m`, `site` e `namepairs`, usati anche
#' nel Classwork 03. Eseguilo in una sessione separata, oppure dopo rilancia il
#' Classwork 03 dall'inizio.
#'
#' # Passo 8: proporzioni e correlazioni "finte"
#'
#' *Cosa risolve*: dati che sommano a 1 (composizionali).
#'
#' *Idea*: `P_j = Y_j / N` somma a 1: se una fetta cresce le altre si
#' restringono. Da `sum_j P_j = 1`:
#'
#' ```
#' 0 = Cov(P_k, sum_j P_j) = Var(P_k) + sum_{j != k} Cov(P_k, P_j)
#' ```
#'
#' quindi le covarianze di `P_k` sommano a `-Var(P_k)`: almeno una negativa (non
#' tutte). Con p = 2: rho = -1.
#'
#' CLR: `Z_j = log(Y_j + c) - (1/p) * sum_k log(Y_k + c)`, somma 0: resta
#' vincolata.
#'
#' ```r
#' d <- read.csv("microbiome_counts_teaching.csv")           # dati CW2
#' Y <- as.matrix(d[, grep("^Taxon_", names(d))]); N <- d$depth; site <- d$site
#' p <- ncol(Y); m <- choose(p, 2)                            # 12 taxa -> 66 coppie
#' namepairs <- apply(t(combn(colnames(Y), 2)), 1, paste, collapse = "-")
#' all(rowSums(Y) == N); P <- sweep(Y, 1, N, "/"); mean(Y == 0); range(N)
#' corA <- cor(P[site == "Site_A", ]); vA <- corA[lower.tri(corA)]; names(vA) <- namepairs
#' mean(vA < 0); vA[order(abs(vA), decreasing = TRUE)][1:2] # 0.62; T01-T06, T01-T05
#' rowSums(cov(P[site == "Site_A", ]))                        # ~0 (somma cov = -var)
#' Lg <- log(Y + 0.5); Z <- Lg - rowMeans(Lg); range(rowSums(Z))   # CLR, somma ~0
#' ```
#'
#' # Passo 9: grafi top-K, gradi, Jaccard
#'
#' *Cosa risolve*: costruire e confrontare reti.
#'
#' *Idea*: adiacenza A: 1 se arco, simmetrica, diagonale 0. Grado = `rowSums(A)`.
#' Jaccard = (archi in comune) / (archi in almeno una delle due reti). Top-K ha
#' sempre K archi anche con puro rumore.
#'
#' Prima definisci `K` (numero di archi). `B` è la matrice di adiacenza dell'altro
#' gruppo, costruita come `A` ma con `vB`.
#'
#' ```r
#' yes_edge <- rep(0, m); yes_edge[order(abs(vA), decreasing = TRUE)[1:K]] <- 1
#' A <- matrix(0, p, p, dimnames = dimnames(corA))
#' A[lower.tri(A)] <- yes_edge; A <- A + t(A); rowSums(A)
#' eA <- A[lower.tri(A)]; eB <- B[lower.tri(B)]; sum(eA & eB)/sum(eA | eB)
#' ```
#'
#' # Passo 10: IC di Fisher per differenze + Bonferroni
#'
#' *Cosa risolve*: quali differenze tra due gruppi sono supportate.
#'
#' *Idea*:
#'
#' ```
#' theta = h(rho_B) - h(rho_A)
#' se    = sqrt(1/(n_B - 3) + 1/(n_A - 3))
#' IC    = theta +/- z * se
#' ```
#'
#' Se l'IC esclude 0, allora `rho_A != rho_B`. Con m intervalli circa 0.05m falsi
#' per caso, quindi **Bonferroni**: alpha/m, intervalli più larghi, tutti giusti
#' insieme con prob >= 95%.
#'
#' `vB` è come `vA` ma per l'altro gruppo; `nA` e `nB` sono i numeri di persone
#' dei due gruppi.
#'
#' ```r
#' h <- function(x) 0.5*log((1 + x)/(1 - x))   # se non gia' definita (= atanh)
#' th <- h(vB) - h(vA); se <- sqrt(1/(nB - 3) + 1/(nA - 3))
#' CI <- rbind(th - qnorm(1 - 0.05/2)*se,      th + qnorm(1 - 0.05/2)*se)
#' CIb <- rbind(th - qnorm(1 - 0.05/(2*m))*se, th + qnorm(1 - 0.05/(2*m))*se)
#' int_chk <- function(interval, thr) (interval[2] < -thr) | (interval[1] > +thr)
#' sum(apply(CI, 2, int_chk, 0)); namepairs[apply(CIb, 2, int_chk, 0)]
#' ```
#'
#' *Cosa scrivere*: associazione non vuol dire interazione diretta: una
#' correlazione marginale somma tutti i percorsi (causa comune, denominatore
#' comune, sito). Limiti: misura/trasformazione (BOLD indiretto, proporzioni,
#' pseudocount) e ipotesi (indipendenza, normalità per Fisher, n piccolo).
#'
#' @seealso [cw03_formule], [classwork03]
#' @name cw02_strumenti
#' @aliases classwork02 composizionali clr jaccard bonferroni
NULL
