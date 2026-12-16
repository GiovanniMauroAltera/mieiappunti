#' Classwork 03, Question 2a: dalla serie temporale al vettore W
#'
#' Come passare dalle serie temporali BOLD di ogni persona al suo vettore di
#' connettività W, con riassunti numerici, boxplot e PCA.
#'
#' @details
#'
#' Prima esegui il blocco "Struttura dei file" in [classwork03].
#'
#' # Basi
#'
#' Livelli DIVERSI, da non confondere:
#'
#' * gli ISTANTI di tempo servono a stimare la correlazione DENTRO una persona (e
#'   non sono indipendenti: istanti vicini si somigliano);
#' * le PERSONE sono le unità indipendenti per confrontare i GRUPPI.
#'
#' La correlazione di Pearson r sta in \[-1, 1\]; Fisher `h(r) = atanh(r)` la
#' "stira" su tutta la retta reale e la rende circa normale (vedi Classwork 2).
#'
#' # Passo 2a.1: un soggetto, guardo due segnali e la sua matrice
#'
#' ```r
#' one <- x[x$file_id == w$file_id[1], ]          # le 40 righe del soggetto T01
#' dim(one)
#' plot(one$time_index, one[, roi[1]], type = "l", col = "blue",
#'      xlab = "tempo", ylab = "BOLD (standardizzato)",
#'      main = paste("Soggetto", w$file_id[1]))
#' lines(one$time_index, one[, roi[2]], col = "red")
#' legend("topright", roi[1:2], col = c("blue", "red"), lty = 1, bty = "n")
#'
#' C <- cor(one[, roi])                           # matrice p x p
#' round(C, 2)
#' length(C[upper.tri(C)])                        # 6 coppie distinte
#'
#' h <- function(x) 0.5*log((1 + x)/(1 - x))      # Fisher, come nel lab11 (= atanh)
#'
#' # ATTENZIONE all'ORDINE delle coppie: nel file le colonne sono
#' #   z_01_08, z_01_15, z_01_22, z_08_15, z_08_22, z_15_22   (ordine di combn)
#' # Questo ordine si ottiene con C[lower.tri(C)]  (NON con upper.tri!).
#' varpairs  <- t(combn(roi, 2))                  # come nel lab del prof
#' namepairs <- apply(varpairs, 1, paste, collapse = "-")
#' namepairs
#' z_one <- h(C[lower.tri(C)])
#' names(z_one) <- namepairs
#' round(z_one, 4)
#' round(unlist(w[1, zc]), 4)                     # stessi numeri del file!
#' ```
#'
#' # Passo 2a.2: tutti i soggetti, ricostruisco W da solo
#'
#' ```r
#' ids <- unique(x$file_id)
#' W <- matrix(NA, nrow = length(ids), ncol = choose(p, 2),
#'             dimnames = list(ids, namepairs))
#' for (u in 1:length(ids)){
#'   sub_u <- x[x$file_id == ids[u], roi]         # matrice T x p del soggetto u
#'   C_u   <- cor(sub_u)                          # correlazioni dentro la persona
#'   W[u, ] <- h(C_u[lower.tri(C_u)])             # vettore di connettivita'
#' }
#' round(W, 3)
#' # Controllo: coincide con il file (differenza ~ 0)
#' max(abs(W - as.matrix(w[match(ids, w$file_id), zc])))
#'
#' # D'ora in poi uso la matrice soggetti x feature (dal file):
#' Wm    <- as.matrix(w[, zc])
#' group <- w$group
#' site  <- w$site
#' ```
#'
#' # Passo 2a.3: riassunti grafici e numerici
#'
#' ```r
#' # Boxplot: una scatola per ogni feature (colonna), tutte le persone insieme
#' boxplot(Wm, las = 2, main = "Feature di connettivita' (z = atanh r)")
#' abline(h = 0, lty = 3)
#' # Media delle feature per gruppo e per sito
#' round(apply(Wm, 2, tapply, group, mean), 3)
#' round(apply(Wm, 2, tapply, site,  mean), 3)
#'
#' # Connettivita' media di ogni persona (1 numero per persona)
#' mean_conn <- rowMeans(Wm)
#' boxplot(mean_conn ~ group, main = "Connettivita' media per persona")
#' boxplot(mean_conn ~ site,  main = "...e per sito")
#'
#' # PCA (prcomp): riassume i vettori W in 2 dimensioni
#' pc <- prcomp(Wm)
#' summary(pc)                                    # % di varianza spiegata
#' # GENERICO: factor() trasforma le etichette in 1, 2, 3, ... qualunque siano
#' # i loro nomi e quanti siti ci siano -> un colore per gruppo, una forma per sito
#' plot(pc$x[, 1:2], col = as.numeric(factor(group)), pch = as.numeric(factor(site)),
#'      cex = 1.5, main = "PCA dei vettori W (colore = gruppo, forma = sito)")
#' legend("topright", c(levels(factor(group)), levels(factor(site))),
#'        col = c(1:nlevels(factor(group)), rep("gray", nlevels(factor(site)))),
#'        pch = c(rep(15, nlevels(factor(group))), 1:nlevels(factor(site))), bty = "n")
#' ```
#'
#' # Risposta Q2a
#'
#' **Unità osservazionale** indipendente = la PERSONA. Gli istanti BOLD sono
#' ripetuti dentro la stessa persona (e autocorrelati); le ROI sono le
#' variabili/coordinate. Quindi n = numero di soggetti, non 8 x 40 = 320.
#'
#' **Una correlazione grande** dice che due ROI CO-FLUTTUANO nel tempo in quella
#' persona (associazione lineare dei segnali BOLD). NON dice: che esista un
#' collegamento neurale diretto, la direzione, la causalità; può venire da una
#' causa comune (respiro, battito, movimento, terza regione), dal
#' preprocessing/atlante scelti, ed è stimata con rumore (T piccolo).
#'
#' @seealso [classwork03], [cw03_q1], [cw03_q2b]
#' @name cw03_q2a
#' @aliases fisher pca_connettivita
NULL
