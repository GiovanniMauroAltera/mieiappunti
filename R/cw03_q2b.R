#' Classwork 03, Question 2b: confronto multivariato e test di permutazione
#'
#' Confronto tra i vettori W di due gruppi con una distanza tra campioni,
#' calibrata con un test di permutazione, anche stratificato per sito.
#'
#' @details
#'
#' Prima esegui il blocco "Struttura dei file" in [classwork03] e il passo 2a.2
#' in [cw03_q2a] (servono `Wm`, `group` e `site`).
#'
#' # Basi
#'
#' Domanda: i vettori W del gruppo ASD e del gruppo TD vengono dalla STESSA
#' distribuzione?
#'
#' ```
#' H0: F_ASD = F_TD   vs   H1: F_ASD != F_TD
#' ```
#'
#' Invece di guardare una feature alla volta, uso una DISTANZA tra i due campioni
#' di vettori (una sola statistica T per tutte le feature):
#'
#' * **T1** = distanza euclidea tra i vettori medi dei due gruppi
#' * **T2** = energy distance: `2*E|X-Y| - E|X-X'| - E|Y-Y'|` (con `dist()`)
#'   = 0 se e solo se le due distribuzioni sono uguali (parente stretto della
#'   distance covariance della slide Topic 08).
#'
#' Quanto deve essere grande T per essere "sorprendente"? Non serve una formula:
#' lo calibro con il TEST DI PERMUTAZIONE (slide Topic 15):
#'
#' 1. metto insieme i dati Z e le etichette L;
#' 2. se H0 è vera le etichette sono "intercambiabili": rimescolarle non cambia la
#'    distribuzione di T;
#' 3. rimescolo le etichette R volte (Monte Carlo), ricalcolo T ogni volta;
#' 4. p-value = proporzione di `T* >= T_osservato`;
#' 5. rifiuto H0 se p-value <= alpha (test di livello alpha).
#'
#' Non usa approssimazioni asintotiche né ipotesi di normalità.
#'
#' # Passo 2b.1: le statistiche test
#'
#' ```r
#' # T1: distanza tra le medie dei due gruppi (g(L, Z) nella slide)
#' T_mean <- function(Z, L){
#'   m1 <- colMeans(Z[L == unique(L)[1], , drop = FALSE])
#'   m2 <- colMeans(Z[L == unique(L)[2], , drop = FALSE])
#'   sqrt(sum((m1 - m2)^2))
#' }
#'
#' # T2: energy distance, calcolata con la matrice delle distanze dist()
#' T_energy <- function(Z, L){
#'   D  <- as.matrix(dist(Z))                     # distanze tra TUTTE le persone
#'   i1 <- which(L == unique(L)[1]); i2 <- which(L == unique(L)[2])
#'   2*mean(D[i1, i2]) - mean(D[i1, i1]) - mean(D[i2, i2])
#' }
#'
#' L <- group                                     # etichette osservate
#' t_obs_mean   <- T_mean(Wm, L);   t_obs_mean
#' t_obs_energy <- T_energy(Wm, L); t_obs_energy
#'
#' # T3: distanza tra le MATRICI DI COVARIANZA dei due gruppi ("covariance
#' # distance"): guarda se le feature variano/co-variano in modo diverso,
#' # non la media. = radice della somma dei quadrati delle differenze cella
#' # per cella (norma di Frobenius).
#' T_cov <- function(Z, L){
#'   S1 <- cov(Z[L == unique(L)[1], , drop = FALSE])
#'   S2 <- cov(Z[L == unique(L)[2], , drop = FALSE])
#'   sqrt(sum((S1 - S2)^2))
#' }
#' t_obs_cov <- T_cov(Wm, L); t_obs_cov
#' ```
#'
#' # Passo 2b.2: test di permutazione (Monte Carlo)
#'
#' ```r
#' set.seed(2026)
#' R <- 5000                                      # numero di permutazioni
#' perm_mean   <- rep(NA, R)
#' perm_energy <- rep(NA, R)
#' for (r in 1:R){
#'   L_star <- sample(L)                          # rimescolo le etichette
#'   perm_mean[r]   <- T_mean(Wm, L_star)
#'   perm_energy[r] <- T_energy(Wm, L_star)
#' }
#' # p-value = proporzione di statistiche permutate >= quella osservata
#' p_mean   <- mean(perm_mean   >= t_obs_mean);   p_mean
#' p_energy <- mean(perm_energy >= t_obs_energy); p_energy
#'
#' # Stesso test per T_cov, scritto con replicate() (= il ciclo for in una riga)
#' set.seed(2026)
#' perm_cov <- replicate(R, T_cov(Wm, sample(L)))
#' p_cov <- mean(perm_cov >= t_obs_cov); p_cov
#' # (versione "conservativa" spesso usata: (1 + #{T* >= t_obs}) / (R + 1))
#' # ATTENZIONE: con mean(...) il p-value Monte Carlo puo' uscire 0. In quel caso
#' # non scrivere "p = 0": usa la versione con il +1, che e' sempre >= 1/(R + 1).
#' # Vale anche per perm_strat e perm_site piu' sotto.
#' (1 + sum(perm_mean   >= t_obs_mean))   / (R + 1)
#' (1 + sum(perm_energy >= t_obs_energy)) / (R + 1)
#' (1 + sum(perm_cov    >= t_obs_cov))    / (R + 1)
#'
#' hist(perm_energy, breaks = 30, col = "orchid", border = "white",
#'      main = "Distribuzione di permutazione (energy distance)",
#'      xlab = "T*")
#' abline(v = t_obs_energy, col = "red", lwd = 3)
#'
#' # Con 8 soggetti (4 vs 4) le permutazioni DISTINTE sono solo choose(8,4) = 70:
#' choose(nrow(Wm), sum(L == unique(L)[1]))   # generico: n. persone del 1o gruppo
#' # Con gruppi UGUALI (4 vs 4) scambiare del tutto i due gruppi lascia T identica:
#' # ogni valore di T compare (almeno) 2 volte tra le 70 permutazioni.
#' # -> il p-value piu' piccolo possibile e' 2/70 = 0.029 (non 1/70): pochissima
#' #    informazione. In classe, con piu' soggetti, il test e' molto piu' utile.
#' ```
#'
#' # Passo 2b.3: il design conta, permutare DENTRO i siti
#'
#' ```r
#' # Se il sito e' un confondente, rimescolare le etichette tra siti diversi
#' # rompe anche il legame sito-diagnosi: il test risponde alla domanda
#' # sbagliata ("ASD+sito A vs TD+sito B"). Soluzione: permutazione
#' # STRATIFICATA = rimescolo le etichette SOLO tra persone dello stesso sito.
#' set.seed(2026)
#' perm_strat <- rep(NA, R)
#' for (r in 1:R){
#'   L_star <- L
#'   for (s in unique(site)){
#'     idx <- which(site == s)
#'     L_star[idx] <- L[idx][sample(length(idx))] # rimescolo dentro il sito s
#'   }
#'   perm_strat[r] <- T_energy(Wm, L_star)
#' }
#' p_strat <- mean(perm_strat >= t_obs_energy); p_strat
#'
#' # LIMITE: quante permutazioni stratificate DISTINTE esistono?
#' # Per ogni sito: choose(n. persone del sito, n. persone del 1o gruppo nel sito),
#' # poi si moltiplicano. Toy: sito A choose(4,3)=4, sito B choose(4,1)=4 -> 16.
#' n_strat <- prod(sapply(split(group, site),
#'                 function(g) choose(length(g), sum(g == unique(group)[1]))))
#' n_strat
#' 1 / n_strat    # p-value MINIMO possibile = 0.0625 > 0.05:
#' # a livello 5% il test stratificato NON puo' MAI rifiutare H0, qualunque
#' # siano i dati. I toy servono a capire la struttura, non per l'inferenza.
#'
#' # Anche il SITO da solo separa i soggetti? (stessa macchina, altre etichette)
#' t_obs_site <- T_energy(Wm, site)
#' perm_site  <- replicate(R, T_energy(Wm, sample(site)))
#' mean(perm_site >= t_obs_site)                  # p-value "effetto sito"
#' ```
#'
#' # Risposta Q2b
#'
#' Sì, si possono confrontare i campioni come oggetti multivariati senza un
#' modello parametrico: scelgo una distanza tra campioni (medie, energy distance,
#' distance covariance...) e la calibro con il test di permutazione (sotto H0 le
#' etichette sono scambiabili; la distribuzione di `T*` è la distribuzione nulla;
#' p-value = frazione di `T* >= T_obs`).
#'
#' **Credibilità**: il test è valido solo se sotto H0 le etichette sono davvero
#' scambiabili. Con siti/scanner diversi e gruppi sbilanciati tra siti (come nel
#' toy: 3-1 e 1-3), una differenza può essere un effetto sito (Q1): bisogna
#' permutare dentro i siti / bilanciare il design.
#'
#' **Altri problemi**: i soggetti devono essere indipendenti (1 riga = 1
#' persona!), covariate come età, sesso, movimento (`mean_fd`) possono confondere;
#' il test dice "distribuzioni diverse", non PERCHÉ (non è prova di un meccanismo
#' neurale); scelte della pipeline (atlante, preprocessing: Luppi et al.) cambiano
#' W stesso.
#'
#' @seealso [classwork03], [cw03_q1], [cw03_q2a]
#' @name cw03_q2b
#' @aliases permutazione energy_distance
NULL
