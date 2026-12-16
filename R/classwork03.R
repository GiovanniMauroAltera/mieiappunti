#' Classwork 03: indice e struttura dei file
#'
#' Fundamentals of Statistical Learning, Classwork 03: "It's a wrap" | Same
#' Brains, Different Stories. Versione "passo passo" (didattica).
#'
#' * [cw03_basi]: basi generali, da leggere prima di iniziare
#' * [cw03_q1]: Question 1 | (Latent) mixtures strike back!
#' * [cw03_q2a]: Question 2a | Dalla serie temporale al vettore W
#' * [cw03_q2b]: Question 2b | Confronto multivariato + test di permutazione
#' * [cw03_sintesi]: versione breve, passi 0-7 con il codice e cosa scrivere
#' * [cw03_formule]: formule chiave
#' * [cw03_controlli]: controlli, errori comuni in R, adattamento ai dati veri
#' * [cw02_strumenti]: strumenti del Classwork 2 (CLR, grafi, Fisher, Bonferroni)
#'
#' @details
#'
#' # Come usarlo
#'
#' * Esegui UNA riga alla volta (Ctrl+Invio) e guarda l'output.
#' * Ogni passo ha: BASI (il concetto), poi il codice, poi la RISPOSTA.
#' * Solo R base. Stile del prof:
#'     * correlazioni / Fisher h(): lab11 "00 - In class.R"
#'     * loop Monte Carlo con sample(): lab11 (bootstrap)
#'     * test di permutazione: slide Topic 15 (Permutation Test)
#'     * distance covariance/correlation: slide Topic 08 (slide 73-74)
#' * A casa usiamo i dati TOY (8 soggetti finti, 4 ROI, quindi 6 feature). In
#'   classe: stessi passi, ma p = 10 ROI, quindi 45 feature e soggetti veri.
#'   Cambia SOLO i nomi dei file qui sotto.
#'
#' # Lo script completo
#'
#' Per copiare lo script completo nella tua cartella di lavoro:
#'
#' ```r
#' file.copy(system.file("script", "classwork03_passo_passo.R",
#'                       package = "mieiappunti"), ".")
#' ```
#'
#' # I file dei dati
#'
#' ```r
#' file_ts   <- "CW03_toy data/CW03_toy data/toy_roi_timeseries.csv"  # serie temporali
#' file_conn <- "CW03_toy data/CW03_toy data/toy_connectivity.csv"    # 1 riga = 1 soggetto
#'
#' getwd()   # deve essere la cartella "Classwork 2"
#' ```
#'
#' # Struttura dei file (esperimento "5 minuti")
#'
#' Questi oggetti (`x`, `w`, `roi`, `zc`, `p`) servono in tutte le altre pagine:
#' esegui prima questo blocco.
#'
#' ```r
#' x <- read.csv(file_ts)      # 1 riga = 1 ISTANTE di tempo di 1 soggetto
#' w <- read.csv(file_conn)    # 1 riga = 1 SOGGETTO
#'
#' dim(x)                      # 320 righe = 8 soggetti x 40 istanti
#' dim(w)                      # 8 righe = 8 soggetti
#' head(x)
#' head(w)
#'
#' table(x$file_id)            # 40 righe per soggetto (ripetute!)
#' table(w$site, w$group)      # quanti soggetti per sito e gruppo
#' #         ASD TD
#' # Site_A    3  1     <- attenzione: i gruppi NON sono bilanciati tra i siti
#' # Site_B    1  3        (il sito e' "mescolato" con la diagnosi)
#'
#' roi <- grep("^ROI_", names(x), value = TRUE)   # nomi delle colonne ROI
#' roi
#' zc  <- grep("^z_",   names(w), value = TRUE)   # nomi delle feature di W
#' zc
#' p <- length(roi); choose(p, 2)                 # 4 ROI -> 6 coppie
#' ```
#'
#' @name classwork03
#' @aliases cw03
NULL
