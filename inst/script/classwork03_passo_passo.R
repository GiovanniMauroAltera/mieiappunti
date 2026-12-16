# *********************************************************************** #
#            Fundamentals of Statistical Learning -- Classwork 03          #
#              "It's a wrap" | Same Brains, Different Stories              #
#                   VERSIONE "PASSO PASSO" (didattica)                     #
# *********************************************************************** #
#
# COME USARLO
#  - Esegui UNA riga alla volta (Ctrl+Invio) e guarda l'output.
#  - Ogni passo ha: BASI (il concetto) -> codice -> RISPOSTA.
#  - Solo R base. Stile del prof:
#      * correlazioni / Fisher h()        -> lab11 "00 - In class.R"
#      * loop Monte Carlo con sample()    -> lab11 (bootstrap)
#      * test di permutazione             -> slide Topic 15 (Permutation Test)
#      * distance covariance/correlation  -> slide Topic 08 (slide 73-74)
#  - A casa usiamo i dati TOY (8 soggetti finti, 4 ROI -> 6 feature).
#    In classe: stessi passi, ma p = 10 ROI -> 45 feature e soggetti veri.
#    Cambia SOLO i nomi dei file qui sotto.

file_ts   <- "CW03_toy data/CW03_toy data/toy_roi_timeseries.csv"  # serie temporali
file_conn <- "CW03_toy data/CW03_toy data/toy_connectivity.csv"    # 1 riga = 1 soggetto

getwd()   # deve essere la cartella "Classwork 2"


# ========================================================================= #
#                    BASI GENERALI (leggi prima di iniziare)                #
# ========================================================================= #
# fMRI: lo scanner misura il segnale BOLD (ossigenazione del sangue), una
#   misura INDIRETTA e rumorosa dell'attivita' dei neuroni.
# VOXEL: un "cubetto" dell'immagine 3D. ROI (region of interest): un gruppo
#   di voxel scelto con un atlante (es. AAL, 116 regioni). Per ogni ROI si fa
#   la media dei voxel ad ogni istante -> UNA serie temporale per ROI.
# Per ogni persona quindi abbiamo una matrice T x p (tempo x ROI).
# CONNETTIVITA' FUNZIONALE = correlazione tra le serie temporali di due ROI
#   ("si accendono e spengono insieme"). NON e' un cavo/percorso neurale.
# Pipeline: serie temporali -> matrice di correlazione p x p (per persona)
#   -> prendo le choose(p,2) coppie -> applico Fisher atanh -> VETTORE W
#   (una riga per persona). p = 4 -> 6 numeri; p = 10 -> 45 numeri.


# ========================================================================= #
#                     STRUTTURA DEI FILE (esperimento "5 minuti")           #
# ========================================================================= #

x <- read.csv(file_ts)      # 1 riga = 1 ISTANTE di tempo di 1 soggetto
w <- read.csv(file_conn)    # 1 riga = 1 SOGGETTO

dim(x)                      # 320 righe = 8 soggetti x 40 istanti
dim(w)                      # 8 righe = 8 soggetti
head(x)
head(w)

table(x$file_id)            # 40 righe per soggetto (ripetute!)
table(w$site, w$group)      # quanti soggetti per sito e gruppo
#         ASD TD
# Site_A    3  1     <- attenzione: i gruppi NON sono bilanciati tra i siti
# Site_B    1  3        (il sito e' "mescolato" con la diagnosi)

roi <- grep("^ROI_", names(x), value = TRUE)   # nomi delle colonne ROI
roi
zc  <- grep("^z_",   names(w), value = TRUE)   # nomi delle feature di W
zc
p <- length(roi); choose(p, 2)                 # 4 ROI -> 6 coppie


# ========================================================================= #
#                QUESTION 1 | (Latent) mixtures strike back!                #
# ========================================================================= #

# BASI
# Distribuzione MARGINALE vs CONDIZIONATA:
#   f(W | D = d)          = come e' distribuito W tra le persone con diagnosi d
#   f(W | D = d, S = s)   = come e' distribuito W tra le persone con diagnosi d
#                           misurate nel sito s
# Legge delle probabilita' totali -> MISTURA:
#   f(W | D=d) = sum_s f(W | D=d, S=s) * P(S=s | D=d)
#   cioe' la distribuzione "pooled" e' una MEDIA PESATA delle distribuzioni
#   dei vari siti, con pesi = quanta parte del gruppo d viene da ogni sito.
#
# DAG:      S (sito) ----> W (connettivita')
#           |              ^
#           v              |
#           D (diagnosi) --+      S influenza sia D (chi viene reclutato
#                                 dove) sia W (scanner/protocollo diverso):
#                                 S e' un CONFONDENTE.
#
# PARADOSSO DI SIMPSON: un confronto fatto sui dati "pooled" puo' dare un
# risultato diverso (anche opposto) da quello dentro ogni sito, perche' i
# pesi P(S=s | D=d) sono diversi tra i gruppi.

# PASSO 1.1 | Pesi della mistura nei dati toy: P(S = s | D = d) -------------
tab <- table(w$site, w$group)
prop.table(tab, margin = 2)     # colonne sommano a 1: P(S | D)
#           ASD   TD
# Site_A   0.75  0.25   -> gli ASD vengono soprattutto dal sito A,
# Site_B   0.25  0.75      i TD dal sito B

# Stesso confronto sui dati veri: connettivita' media di ogni persona
# (1 numero per persona = media delle sue colonne z_)
mc <- rowMeans(as.matrix(w[, zc]))
boxplot(mc ~ w$group, main = "Toy: tutti insieme (pooled)")
boxplot(mc ~ w$group + w$site, las = 2, main = "Toy: dentro i siti")
tapply(mc, list(w$site, w$group), mean)   # medie sito x gruppo
# (con 8 persone si vede poco: per questo sotto facciamo una simulazione)

# PASSO 1.2 | Simulazione: un effetto "sito" crea una falsa differenza ------
# Costruiamo un mondo in cui la diagnosi NON ha alcun effetto su W,
# ma il sito si' (es. scanner diverso: +0.3 sul sito A).
set.seed(123)
n_sim <- 400
S_sim <- sample(c("Site_A", "Site_B"), n_sim, replace = TRUE)
# reclutamento sbilanciato: nel sito A il 75% e' ASD, nel sito B il 25%
D_sim <- ifelse(runif(n_sim) < ifelse(S_sim == "Site_A", 0.75, 0.25), "ASD", "TD")
W_sim <- rnorm(n_sim, mean = ifelse(S_sim == "Site_A", 0.3, 0), sd = 0.2)

# Confronto POOLED (ignoro il sito): sembra che ASD abbia W piu' alto!
tapply(W_sim, D_sim, mean)
# Confronto DENTRO ogni sito (condiziono su S): nessuna differenza
tapply(W_sim, list(S_sim, D_sim), mean)

boxplot(W_sim ~ D_sim, main = "Pooled: differenza apparente", ylab = "W")
boxplot(W_sim ~ D_sim + S_sim, main = "Dentro i siti: nessuna differenza",
        ylab = "W", las = 2)

# RISPOSTA Q1
# GUADAGNI del pooling: piu' soggetti -> stime piu' precise, piu' potenza,
#   risultati piu' generalizzabili (piu' popolazioni/scanner).
# COSA PUO' ANDARE STORTO: f(W | D) diventa una MISTURA con pesi
#   P(S | D) diversi tra i gruppi. Se il sito sposta W (scanner, protocollo,
#   eta', movimento...) e i gruppi sono distribuiti diversamente tra i siti,
#   una differenza "ASD vs TD" puo' essere solo un effetto SITO (confondente,
#   Simpson). Inoltre la mistura puo' essere multimodale / con varianza
#   gonfiata, e lo stesso "W" non e' misurato nello stesso modo ovunque.
#   Rimedi: confrontare DENTRO i siti (stratificare), bilanciare il design,
#   permutare le etichette solo dentro lo stesso sito (vedi Q2b).


# ========================================================================= #
#          QUESTION 2a | Dalla serie temporale al vettore W                 #
# ========================================================================= #

# BASI
# Livelli DIVERSI, da non confondere:
#   - gli ISTANTI di tempo servono a stimare la correlazione DENTRO una
#     persona (e non sono indipendenti: istanti vicini si somigliano);
#   - le PERSONE sono le unita' indipendenti per confrontare i GRUPPI.
# Correlazione di Pearson r in [-1,1]; Fisher h(r) = atanh(r) la "stira"
# su tutta la retta reale e la rende circa normale (vedi Classwork 2).

# PASSO 2a.1 | Un soggetto: guardo due segnali e la sua matrice ------------
one <- x[x$file_id == w$file_id[1], ]          # le 40 righe del soggetto T01
dim(one)
plot(one$time_index, one[, roi[1]], type = "l", col = "blue",
     xlab = "tempo", ylab = "BOLD (standardizzato)",
     main = paste("Soggetto", w$file_id[1]))
lines(one$time_index, one[, roi[2]], col = "red")
legend("topright", roi[1:2], col = c("blue", "red"), lty = 1, bty = "n")

C <- cor(one[, roi])                           # matrice p x p
round(C, 2)
length(C[upper.tri(C)])                        # 6 coppie distinte

h <- function(x) 0.5*log((1 + x)/(1 - x))      # Fisher, come nel lab11 (= atanh)

# ATTENZIONE all'ORDINE delle coppie: nel file le colonne sono
#   z_01_08, z_01_15, z_01_22, z_08_15, z_08_22, z_15_22   (ordine di combn)
# Questo ordine si ottiene con C[lower.tri(C)]  (NON con upper.tri!).
varpairs  <- t(combn(roi, 2))                  # come nel lab del prof
namepairs <- apply(varpairs, 1, paste, collapse = "-")
namepairs
z_one <- h(C[lower.tri(C)])
names(z_one) <- namepairs
round(z_one, 4)
round(unlist(w[1, zc]), 4)                     # stessi numeri del file!

# PASSO 2a.2 | Tutti i soggetti: ricostruisco W da solo ---------------------
ids <- unique(x$file_id)
W <- matrix(NA, nrow = length(ids), ncol = choose(p, 2),
            dimnames = list(ids, namepairs))
for (u in 1:length(ids)){
  sub_u <- x[x$file_id == ids[u], roi]         # matrice T x p del soggetto u
  C_u   <- cor(sub_u)                          # correlazioni dentro la persona
  W[u, ] <- h(C_u[lower.tri(C_u)])             # vettore di connettivita'
}
round(W, 3)
# Controllo: coincide con il file (differenza ~ 0)
max(abs(W - as.matrix(w[match(ids, w$file_id), zc])))

# D'ora in poi uso la matrice soggetti x feature (dal file):
Wm    <- as.matrix(w[, zc])
group <- w$group
site  <- w$site

# PASSO 2a.3 | Riassunti grafici e numerici ---------------------------------
# Boxplot: una scatola per ogni feature (colonna), tutte le persone insieme
boxplot(Wm, las = 2, main = "Feature di connettivita' (z = atanh r)")
abline(h = 0, lty = 3)
# Media delle feature per gruppo e per sito
round(apply(Wm, 2, tapply, group, mean), 3)
round(apply(Wm, 2, tapply, site,  mean), 3)

# Connettivita' media di ogni persona (1 numero per persona)
mean_conn <- rowMeans(Wm)
boxplot(mean_conn ~ group, main = "Connettivita' media per persona")
boxplot(mean_conn ~ site,  main = "...e per sito")

# PCA (prcomp): riassume i vettori W in 2 dimensioni
pc <- prcomp(Wm)
summary(pc)                                    # % di varianza spiegata
# GENERICO: factor() trasforma le etichette in 1, 2, 3, ... qualunque siano
# i loro nomi e quanti siti ci siano -> un colore per gruppo, una forma per sito
plot(pc$x[, 1:2], col = as.numeric(factor(group)), pch = as.numeric(factor(site)),
     cex = 1.5, main = "PCA dei vettori W (colore = gruppo, forma = sito)")
legend("topright", c(levels(factor(group)), levels(factor(site))),
       col = c(1:nlevels(factor(group)), rep("gray", nlevels(factor(site)))),
       pch = c(rep(15, nlevels(factor(group))), 1:nlevels(factor(site))), bty = "n")

# RISPOSTA Q2a
# Unita' osservazionale indipendente = la PERSONA. Gli istanti BOLD sono
#   ripetuti dentro la stessa persona (e autocorrelati); le ROI sono le
#   variabili/coordinate. Quindi n = numero di soggetti, non 8 x 40 = 320.
# Una correlazione grande dice che due ROI CO-FLUTTUANO nel tempo in quella
#   persona (associazione lineare dei segnali BOLD). NON dice: che esista un
#   collegamento neurale diretto, la direzione, la causalita'; puo' venire da
#   una causa comune (respiro, battito, movimento, terza regione), dal
#   preprocessing/atlante scelti, ed e' stimata con rumore (T piccolo).


# ========================================================================= #
#        QUESTION 2b | Confronto multivariato + test di permutazione        #
# ========================================================================= #

# BASI
# Domanda: i vettori W del gruppo ASD e del gruppo TD vengono dalla STESSA
# distribuzione?  H0: F_ASD = F_TD   vs   H1: F_ASD != F_TD
# Invece di guardare una feature alla volta, uso una DISTANZA tra i due
# campioni di vettori (una sola statistica T per tutte le feature):
#   T1 = distanza euclidea tra i vettori medi dei due gruppi
#   T2 = energy distance: 2*E|X-Y| - E|X-X'| - E|Y-Y'|  (con dist())
#        = 0 se e solo se le due distribuzioni sono uguali (parente stretto
#        della distance covariance della slide Topic 08).
# Quanto deve essere grande T per essere "sorprendente"? Non serve una
# formula: lo calibro con il TEST DI PERMUTAZIONE (slide Topic 15):
#   - metto insieme i dati Z e le etichette L;
#   - se H0 e' vera le etichette sono "intercambiabili": rimescolarle non
#     cambia la distribuzione di T;
#   - rimescolo le etichette R volte (Monte Carlo), ricalcolo T ogni volta;
#   - p-value = proporzione di T* >= T_osservato.
#   - rifiuto H0 se p-value <= alpha (test di livello alpha).
# Non usa approssimazioni asintotiche ne' ipotesi di normalita'.

# PASSO 2b.1 | Le statistiche test ------------------------------------------

# T1: distanza tra le medie dei due gruppi (g(L, Z) nella slide)
T_mean <- function(Z, L){
  m1 <- colMeans(Z[L == unique(L)[1], , drop = FALSE])
  m2 <- colMeans(Z[L == unique(L)[2], , drop = FALSE])
  sqrt(sum((m1 - m2)^2))
}

# T2: energy distance, calcolata con la matrice delle distanze dist()
T_energy <- function(Z, L){
  D  <- as.matrix(dist(Z))                     # distanze tra TUTTE le persone
  i1 <- which(L == unique(L)[1]); i2 <- which(L == unique(L)[2])
  2*mean(D[i1, i2]) - mean(D[i1, i1]) - mean(D[i2, i2])
}

L <- group                                     # etichette osservate
t_obs_mean   <- T_mean(Wm, L);   t_obs_mean
t_obs_energy <- T_energy(Wm, L); t_obs_energy

# T3: distanza tra le MATRICI DI COVARIANZA dei due gruppi ("covariance
# distance"): guarda se le feature variano/co-variano in modo diverso,
# non la media. = radice della somma dei quadrati delle differenze cella
# per cella (norma di Frobenius).
T_cov <- function(Z, L){
  S1 <- cov(Z[L == unique(L)[1], , drop = FALSE])
  S2 <- cov(Z[L == unique(L)[2], , drop = FALSE])
  sqrt(sum((S1 - S2)^2))
}
t_obs_cov <- T_cov(Wm, L); t_obs_cov

# PASSO 2b.2 | Test di permutazione (Monte Carlo) ---------------------------
set.seed(2026)
R <- 5000                                      # numero di permutazioni
perm_mean   <- rep(NA, R)
perm_energy <- rep(NA, R)
for (r in 1:R){
  L_star <- sample(L)                          # rimescolo le etichette
  perm_mean[r]   <- T_mean(Wm, L_star)
  perm_energy[r] <- T_energy(Wm, L_star)
}
# p-value = proporzione di statistiche permutate >= quella osservata
p_mean   <- mean(perm_mean   >= t_obs_mean);   p_mean
p_energy <- mean(perm_energy >= t_obs_energy); p_energy

# Stesso test per T_cov, scritto con replicate() (= il ciclo for in una riga)
set.seed(2026)
perm_cov <- replicate(R, T_cov(Wm, sample(L)))
p_cov <- mean(perm_cov >= t_obs_cov); p_cov
# (versione "conservativa" spesso usata: (1 + #{T* >= t_obs}) / (R + 1))
# ATTENZIONE: con mean(...) il p-value Monte Carlo puo' uscire 0. In quel caso
# non scrivere "p = 0": usa la versione con il +1, che e' sempre >= 1/(R + 1).
# Vale anche per perm_strat e perm_site piu' sotto.
(1 + sum(perm_mean   >= t_obs_mean))   / (R + 1)
(1 + sum(perm_energy >= t_obs_energy)) / (R + 1)
(1 + sum(perm_cov    >= t_obs_cov))    / (R + 1)

hist(perm_energy, breaks = 30, col = "orchid", border = "white",
     main = "Distribuzione di permutazione (energy distance)",
     xlab = "T*")
abline(v = t_obs_energy, col = "red", lwd = 3)

# Con 8 soggetti (4 vs 4) le permutazioni DISTINTE sono solo choose(8,4) = 70:
choose(nrow(Wm), sum(L == unique(L)[1]))   # generico: n. persone del 1o gruppo
# Con gruppi UGUALI (4 vs 4) scambiare del tutto i due gruppi lascia T identica:
# ogni valore di T compare (almeno) 2 volte tra le 70 permutazioni.
# -> il p-value piu' piccolo possibile e' 2/70 = 0.029 (non 1/70): pochissima
#    informazione. In classe, con piu' soggetti, il test e' molto piu' utile.

# PASSO 2b.3 | Il design conta: permutare DENTRO i siti ---------------------
# Se il sito e' un confondente, rimescolare le etichette tra siti diversi
# rompe anche il legame sito-diagnosi: il test risponde alla domanda
# sbagliata ("ASD+sito A vs TD+sito B"). Soluzione: permutazione
# STRATIFICATA = rimescolo le etichette SOLO tra persone dello stesso sito.
set.seed(2026)
perm_strat <- rep(NA, R)
for (r in 1:R){
  L_star <- L
  for (s in unique(site)){
    idx <- which(site == s)
    L_star[idx] <- L[idx][sample(length(idx))] # rimescolo dentro il sito s
  }
  perm_strat[r] <- T_energy(Wm, L_star)
}
p_strat <- mean(perm_strat >= t_obs_energy); p_strat

# LIMITE: quante permutazioni stratificate DISTINTE esistono?
# Per ogni sito: choose(n. persone del sito, n. persone del 1o gruppo nel sito),
# poi si moltiplicano. Toy: sito A choose(4,3)=4, sito B choose(4,1)=4 -> 16.
n_strat <- prod(sapply(split(group, site),
                function(g) choose(length(g), sum(g == unique(group)[1]))))
n_strat
1 / n_strat    # p-value MINIMO possibile = 0.0625 > 0.05:
# a livello 5% il test stratificato NON puo' MAI rifiutare H0, qualunque
# siano i dati. I toy servono a capire la struttura, non per l'inferenza.

# Anche il SITO da solo separa i soggetti? (stessa macchina, altre etichette)
t_obs_site <- T_energy(Wm, site)
perm_site  <- replicate(R, T_energy(Wm, sample(site)))
mean(perm_site >= t_obs_site)                  # p-value "effetto sito"

# RISPOSTA Q2b
# Si', si possono confrontare i campioni come oggetti multivariati senza un
# modello parametrico: scelgo una distanza tra campioni (medie, energy
# distance, distance covariance...) e la calibro con il test di permutazione
# (sotto H0 le etichette sono scambiabili; la distribuzione di T* e' la
# distribuzione nulla; p-value = frazione di T* >= T_obs).
# CREDIBILITA': il test e' valido solo se sotto H0 le etichette sono
#   davvero scambiabili. Con siti/scanner diversi e gruppi sbilanciati tra
#   siti (come nel toy: 3-1 e 1-3), una differenza puo' essere un effetto
#   sito (Q1): bisogna permutare dentro i siti / bilanciare il design.
#   Altri problemi: i soggetti devono essere indipendenti (1 riga = 1
#   persona!), covariate come eta', sesso, movimento (mean_fd) possono
#   confondere; il test dice "distribuzioni diverse", non PERCHE'
#   (non e' prova di un meccanismo neurale); scelte della pipeline
#   (atlante, preprocessing: Luppi et al.) cambiano W stesso.
