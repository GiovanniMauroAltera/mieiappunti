#' Classwork 03, Question 1: misture, confondenti e paradosso di Simpson
#'
#' (Latent) mixtures strike back! Cosa si guadagna e cosa può andare storto
#' mettendo insieme (pooling) i dati di siti diversi.
#'
#' @details
#'
#' Prima esegui il blocco "Struttura dei file" in [classwork03].
#'
#' # Basi
#'
#' Distribuzione MARGINALE vs CONDIZIONATA:
#'
#' * `f(W | D = d)`: come è distribuito W tra le persone con diagnosi d
#' * `f(W | D = d, S = s)`: come è distribuito W tra le persone con diagnosi d
#'   misurate nel sito s
#'
#' Legge delle probabilità totali, cioè una MISTURA:
#'
#' ```
#' f(W | D=d) = sum_s f(W | D=d, S=s) * P(S=s | D=d)
#' ```
#'
#' La distribuzione "pooled" è una MEDIA PESATA delle distribuzioni dei vari
#' siti, con pesi = quanta parte del gruppo d viene da ogni sito.
#'
#' DAG:
#'
#' ```
#' S (sito) ----> W (connettivita')
#' |              ^
#' v              |
#' D (diagnosi) --+
#' ```
#'
#' S influenza sia D (chi viene reclutato dove) sia W (scanner/protocollo
#' diverso): S è un CONFONDENTE.
#'
#' **Paradosso di Simpson**: un confronto fatto sui dati "pooled" può dare un
#' risultato diverso (anche opposto) da quello dentro ogni sito, perché i pesi
#' `P(S=s | D=d)` sono diversi tra i gruppi.
#'
#' # Passo 1.1: pesi della mistura nei dati toy, P(S = s | D = d)
#'
#' ```r
#' tab <- table(w$site, w$group)
#' prop.table(tab, margin = 2)     # colonne sommano a 1: P(S | D)
#' #           ASD   TD
#' # Site_A   0.75  0.25   -> gli ASD vengono soprattutto dal sito A,
#' # Site_B   0.25  0.75      i TD dal sito B
#'
#' # Stesso confronto sui dati veri: connettivita' media di ogni persona
#' # (1 numero per persona = media delle sue colonne z_)
#' mc <- rowMeans(as.matrix(w[, zc]))
#' boxplot(mc ~ w$group, main = "Toy: tutti insieme (pooled)")
#' boxplot(mc ~ w$group + w$site, las = 2, main = "Toy: dentro i siti")
#' tapply(mc, list(w$site, w$group), mean)   # medie sito x gruppo
#' # (con 8 persone si vede poco: per questo sotto facciamo una simulazione)
#' ```
#'
#' # Passo 1.2: simulazione, un effetto "sito" crea una falsa differenza
#'
#' ```r
#' # Costruiamo un mondo in cui la diagnosi NON ha alcun effetto su W,
#' # ma il sito si' (es. scanner diverso: +0.3 sul sito A).
#' set.seed(123)
#' n_sim <- 400
#' S_sim <- sample(c("Site_A", "Site_B"), n_sim, replace = TRUE)
#' # reclutamento sbilanciato: nel sito A il 75% e' ASD, nel sito B il 25%
#' D_sim <- ifelse(runif(n_sim) < ifelse(S_sim == "Site_A", 0.75, 0.25), "ASD", "TD")
#' W_sim <- rnorm(n_sim, mean = ifelse(S_sim == "Site_A", 0.3, 0), sd = 0.2)
#'
#' # Confronto POOLED (ignoro il sito): sembra che ASD abbia W piu' alto!
#' tapply(W_sim, D_sim, mean)
#' # Confronto DENTRO ogni sito (condiziono su S): nessuna differenza
#' tapply(W_sim, list(S_sim, D_sim), mean)
#'
#' boxplot(W_sim ~ D_sim, main = "Pooled: differenza apparente", ylab = "W")
#' boxplot(W_sim ~ D_sim + S_sim, main = "Dentro i siti: nessuna differenza",
#'         ylab = "W", las = 2)
#' ```
#'
#' # Risposta Q1
#'
#' **Guadagni del pooling**: più soggetti, quindi stime più precise, più potenza,
#' risultati più generalizzabili (più popolazioni/scanner).
#'
#' **Cosa può andare storto**: `f(W | D)` diventa una MISTURA con pesi `P(S | D)`
#' diversi tra i gruppi. Se il sito sposta W (scanner, protocollo, età,
#' movimento...) e i gruppi sono distribuiti diversamente tra i siti, una
#' differenza "ASD vs TD" può essere solo un effetto SITO (confondente, Simpson).
#' Inoltre la mistura può essere multimodale / con varianza gonfiata, e lo stesso
#' "W" non è misurato nello stesso modo ovunque.
#'
#' **Rimedi**: confrontare DENTRO i siti (stratificare), bilanciare il design,
#' permutare le etichette solo dentro lo stesso sito (vedi [cw03_q2b]).
#'
#' @seealso [classwork03], [cw03_q2a], [cw03_q2b]
#' @name cw03_q1
#' @aliases mistura simpson confondente pooling
NULL
