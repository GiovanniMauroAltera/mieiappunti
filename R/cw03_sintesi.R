#' Classwork 03, sintesi: passi 0-7
#'
#' Versione breve del Classwork 03 (fMRI), un passo alla volta: cosa risolve,
#' l'idea, il codice e cosa scrivere. I commenti `# toy: ...` sono i risultati
#' sui dati toy.
#'
#' @details
#'
#' La versione estesa è in [cw03_q1], [cw03_q2a] e [cw03_q2b]. Esegui i passi in
#' ordine: ognuno usa gli oggetti creati prima.
#'
#' # Passo 0: leggere i dati
#'
#' *Cosa risolve*: capire cosa è una riga in ogni file.
#'
#' *Idea*: fMRI misura il segnale BOLD (ossigenazione del sangue): proxy indiretta
#' dei neuroni. ROI = regione del cervello (gruppo di voxel da un atlante); ogni
#' ROI ha una serie temporale. File 1: 1 riga = 1 istante di 1 persona. File 2:
#' 1 riga = 1 persona, colonne `z_` = correlazioni già trasformate.
#'
#' Il Passo 13 è in [cw03_controlli].
#'
#' ```r
#' x <- read.csv("..._timeseries.csv")    # istanti (nome VERO del file! vedi Passo 13)
#' w <- read.csv("..._connectivity.csv") # persone (o read.csv(file.choose()))
#' names(x); names(w)                     # PRIMA controlla i nomi delle colonne
#' dim(x); dim(w); head(w); table(x$file_id)
#' table(w$group); table(w$site)          # quanti gruppi / siti e come si chiamano
#' roi <- grep("^ROI_", names(x), value = TRUE)
#' zc <- grep("^z_",    names(w), value = TRUE)
#' p <- length(roi); m <- choose(p, 2)    # p=10 -> m=45
#' ```
#'
#' # Passo 1, Q1: il sito come confondente (misture, Simpson)
#'
#' *Cosa risolve*: cosa si guadagna / cosa va storto mettendo insieme siti
#' diversi.
#'
#' *Idea*: la distribuzione di W in un gruppo è una **mistura** dei siti (legge
#' delle probabilità totali):
#'
#' ```
#' f(w | D=d) = sum_s f(w | D=d, S=s) * P(S=s | D=d)
#' ```
#'
#' cioè una media pesata, con pesi = da quale sito vengono le persone del gruppo
#' d. Se il sito cambia W (scanner, protocollo) *e* i gruppi sono distribuiti
#' diversamente tra i siti, il sito è un **confondente** (DAG: S -> W, S -> D).
#' **Simpson**: nei dati messi insieme vedo una differenza che dentro ogni sito
#' non c'è (o è opposta).
#'
#' **1.1 Pesi della mistura (dati veri).** `prop.table(tab, 2)`: proporzioni per
#' *colonna* (ogni colonna somma a 1) = `P(S|D)`. Toy: ASD 0.75 sito A / 0.25 sito
#' B; TD 0.25 / 0.75, quindi gruppi sbilanciati tra siti.
#'
#' ```r
#' tab <- table(w$site, w$group); tab        # 3-1 / 1-3
#' prop.table(tab, margin = 2)               # P(S | D): pesi della mistura
#' mc <- rowMeans(as.matrix(w[, zc]))        # connettivita' media: 1 numero per persona
#' boxplot(mc ~ w$group)                     # confronto "pooled" (tutti insieme)
#' boxplot(mc ~ w$group + w$site, las = 2)   # confronto DENTRO i siti
#' tapply(mc, list(w$site, w$group), mean)   # medie sito x gruppo
#' ```
#'
#' **1.2 Simulazione (mostra Simpson).** Mondo finto di 400 persone: la diagnosi
#' *non* ha effetto, il sito A aggiunge +0.3 (scanner diverso), reclutamento
#' sbilanciato come nei toy. `runif(n) < soglia` = "ASD con prob. 0.75 nel sito A,
#' 0.25 nel B"; `tapply(valori, gruppi, mean)` = media per gruppo; con
#' `list(S, D)` = tabella sito x diagnosi.
#'
#' ```r
#' set.seed(123); n_sim <- 400
#' S_sim <- sample(c("Site_A", "Site_B"), n_sim, replace = TRUE)
#' D_sim <- ifelse(runif(n_sim) < ifelse(S_sim == "Site_A", 0.75, 0.25), "ASD", "TD")
#' W_sim <- rnorm(n_sim, mean = ifelse(S_sim == "Site_A", 0.3, 0), sd = 0.2) # D non c'e'!
#' tapply(W_sim, D_sim, mean)                  # pooled: ASD 0.23 vs TD 0.08 (FALSA differenza)
#' tapply(W_sim, list(S_sim, D_sim), mean)     # dentro i siti: A 0.29 vs 0.27, B 0.05 vs 0.00
#' boxplot(W_sim ~ D_sim)                      # 2 scatole: ASD sembra piu' alto
#' boxplot(W_sim ~ D_sim + S_sim, las = 2)     # 4 scatole: a parita' di sito sono uguali
#' ```
#'
#' *Lettura*: la differenza "pooled" è tutta dovuta al sito, perché gli ASD
#' vengono soprattutto dal sito "alto" = **paradosso di Simpson**.
#'
#' *Cosa scrivere*:
#'
#' * *Guadagni*: più persone, quindi stime più precise, più potenza, risultati più
#'   generali.
#' * *Rischi*: effetto sito scambiato per effetto diagnosi (confondente/Simpson)
#'   se `P(S|D)` è diverso tra gruppi; mistura con più "gobbe" e varianza
#'   gonfiata; misure non omogenee.
#' * *Rimedi*: confrontare dentro i siti, bilanciare il design, permutare dentro i
#'   siti (Passo 7).
#'
#' # Passo 2, Q2a: una persona, dalla serie temporale alla correlazione
#'
#' *Cosa risolve*: vedere come nasce una "connessione".
#'
#' *Idea*: per una persona: matrice tempo x ROI, poi `cor`, poi matrice p x p
#' (simmetrica, diagonale 1), poi `choose(p, 2)` coppie distinte. Correlazione r
#' tra -1 e 1 = quanto due ROI si "accendono e spengono" insieme.
#'
#' ```r
#' one <- x[x$file_id == w$file_id[1], ]          # righe di 1 persona
#' dim(one)                                       # toy: 40 8
#' plot(one$time_index, one[, roi[1]], type = "l", col = "blue",
#'      xlab = "tempo", ylab = "BOLD")            # due segnali nel tempo
#' lines(one$time_index, one[, roi[2]], col = "red")
#' legend("topright", roi[1:2], col = c("blue", "red"), lty = 1, bty = "n")
#' C <- cor(one[, roi]); round(C, 2)              # matrice p x p
#' length(C[upper.tri(C)])                        # = choose(p, 2)
#' ```
#'
#' # Passo 3, Q2a: tutte le persone, il vettore W (Fisher)
#'
#' *Cosa risolve*: trasformare ogni persona in UNA riga di numeri.
#'
#' *Idea*: Fisher `h(r) = atanh(r) = 1/2 * log((1+r)/(1-r))` "stira" (-1, 1) su
#' tutta la retta e rende la stima circa normale. **Ordine delle coppie**:
#' `C[lower.tri(C)]` dà 01-02, 01-03, ... come `combn` e come le colonne `z_`
#' (`upper.tri` no!).
#'
#' ```r
#' h <- function(x) 0.5*log((1 + x)/(1 - x))   # come nel lab11
#' varpairs <- t(combn(roi, 2))                   # come nel lab del prof
#' namepairs <- apply(varpairs, 1, paste, collapse = "-")
#' z_one <- h(C[lower.tri(C)]); names(z_one) <- namepairs    # 1a persona
#' round(z_one, 4); round(unlist(w[1, zc]), 4)    # stessi numeri del file
#' ids <- unique(x$file_id)
#' W <- matrix(NA, nrow = length(ids), ncol = choose(p, 2),
#'             dimnames = list(ids, namepairs))
#' for (u in 1:length(ids)){
#'   sub_u <- x[x$file_id == ids[u], roi]      # matrice T x p della persona u
#'   C_u    <- cor(sub_u)                      # correlazioni dentro la persona
#'   W[u, ] <- h(C_u[lower.tri(C_u)])           # vettore di connettivita'
#' }
#' round(W, 3)
#' max(abs(W - as.matrix(w[match(ids, w$file_id), zc]))) # ~0: = file
#' Wm <- as.matrix(w[, zc]); group <- w$group; site <- w$site
#' ```
#'
#' # Passo 4, Q2a: guardare W e capire l'unità
#'
#' *Cosa risolve*: riassunti grafici e: chi è l'unità indipendente?
#'
#' ```r
#' boxplot(Wm, las = 2); abline(h = 0, lty = 3) # una scatola per feature
#' round(apply(Wm, 2, tapply, group, mean), 3)   # medie per gruppo
#' round(apply(Wm, 2, tapply, site, mean), 3)    # ...e per sito (stessa direzione?)
#' mean_conn <- rowMeans(Wm)                     # 1 numero per persona
#' boxplot(mean_conn ~ group); boxplot(mean_conn ~ site)
#' pc <- prcomp(Wm); summary(pc)                 # PCA (toy: PC1+PC2 = 79%)
#' plot(pc$x[, 1:2], col = as.numeric(factor(group)), # colore = gruppo
#'      pch = as.numeric(factor(site)))                # forma = sito (generico)
#' legend("topright", c(levels(factor(group)), levels(factor(site))),
#'        col = c(1:nlevels(factor(group)), rep("gray", nlevels(factor(site)))),
#'        pch = c(rep(15, nlevels(factor(group))), 1:nlevels(factor(site))))
#' ```
#'
#' *Cosa scrivere*: l'unità indipendente è la **persona**. Gli istanti BOLD sono
#' misure ripetute nella stessa persona (e simili tra loro nel tempo): servono
#' solo a stimare la correlazione *dentro* la persona. Le ROI sono le variabili.
#' Quindi n = numero di persone, non persone x istanti. Una correlazione grande
#' dice che due ROI *co-fluttuano*; **non** dice che c'è un collegamento neurale
#' diretto, né la direzione o la causa (cause comuni: respiro, movimento
#' `mean_fd`, terza regione; atlante e preprocessing la cambiano, Luppi et al.).
#'
#' # Passo 5, Q2b: una distanza tra i due gruppi
#'
#' *Cosa risolve*: confrontare i gruppi su TUTTO il vettore con un solo numero.
#'
#' *Idea*: `H0: F_ASD = F_TD` (stessa distribuzione) contro `H1`: diverse. Serve
#' una **statistica test** T: grande = gruppi lontani.
#'
#' * *Media*: `T1 = ||mean(W_A) - mean(W_B)||` (distanza tra i vettori medi).
#' * *Energy*: `T2 = 2E||X-Y|| - E||X-X'|| - E||Y-Y'||`, vale 0 solo se le
#'   distribuzioni sono uguali (guarda tutta la distribuzione, non solo la media);
#'   si calcola con `dist()`. (Parente: distance covariance, Topic 08.)
#' * *Covarianze*: `T3 = sqrt(sum_jk (S_A,jk - S_B,jk)^2)` = distanza tra le
#'   matrici di covarianza dei due gruppi ("covariance distance"): guarda se le
#'   feature *variano/co-variano* in modo diverso, non la media.
#'
#' Tre statistiche = tre domande diverse.
#'
#' ```r
#' T_mean <- function(Z, L){
#'   m1 <- colMeans(Z[L == unique(L)[1], , drop = FALSE])
#'   m2 <- colMeans(Z[L == unique(L)[2], , drop = FALSE])
#'   sqrt(sum((m1 - m2)^2)) }
#' T_energy <- function(Z, L){
#'   D <- as.matrix(dist(Z))                      # distanze tra persone
#'   i1 <- which(L == unique(L)[1]); i2 <- which(L == unique(L)[2])
#'   2*mean(D[i1, i2]) - mean(D[i1, i1]) - mean(D[i2, i2]) }
#' T_cov <- function(Z, L){
#'   S1 <- cov(Z[L == unique(L)[1], , drop = FALSE])
#'   S2 <- cov(Z[L == unique(L)[2], , drop = FALSE])
#'   sqrt(sum((S1 - S2)^2)) }                     # differenza cella per cella
#' L <- group                                    # etichette osservate
#' t_obs_mean   <- T_mean(Wm, L);   t_obs_mean   # toy: 0.547
#' t_obs_energy <- T_energy(Wm, L); t_obs_energy # toy: 0.506
#' t_obs_cov    <- T_cov(Wm, L);    t_obs_cov    # toy: 0.198
#' ```
#'
#' # Passo 6, Q2b: test di permutazione
#'
#' *Cosa risolve*: decidere se T osservato è "troppo grande" per essere caso.
#'
#' *Idea* (slide Topic 15): se H0 è vera le etichette ASD/TD sono
#' **scambiabili**: rimescolarle non cambia la distribuzione di T. Quindi
#' rimescolo le etichette R volte e ricalcolo `T*`: ottengo la distribuzione di T
#' "sotto H0". **p-value** = frazione di `T* >= t_obs` = quanto è raro un valore
#' così se H0 è vera. Rifiuto H0 se p-value <= alpha (0.05). Nessuna ipotesi di
#' normalità.
#'
#' ```r
#' set.seed(2026); R <- 5000                      # numero di permutazioni
#' perm_mean    <- rep(NA, R)
#' perm_energy <- rep(NA, R)
#' for (r in 1:R){
#'   L_star <- sample(L)                          # rimescolo le etichette
#'   perm_mean[r]    <- T_mean(Wm, L_star)
#'   perm_energy[r] <- T_energy(Wm, L_star)
#' }
#' p_mean    <- mean(perm_mean   >= t_obs_mean);  p_mean     # toy: 0.15
#' p_energy <- mean(perm_energy >= t_obs_energy); p_energy   # toy: 0.15
#' # stesso test per T_cov con replicate() (= il ciclo for in una riga)
#' set.seed(2026)
#' perm_cov <- replicate(R, T_cov(Wm, sample(L)))
#' p_cov <- mean(perm_cov >= t_obs_cov); p_cov               # toy: 0.89
#' hist(perm_energy, breaks = 30); abline(v = t_obs_energy, col = "red", lwd = 3)
#' choose(nrow(Wm), sum(L == unique(L)[1]))       # n. perm. distinte (toy: 70)
#' ```
#'
#' *Cosa scrivere*: p-value piccolo = distribuzioni diverse (non dice *perché*);
#' grande = nessuna evidenza (non prova che siano uguali).
#'
#' **Limite inferiore**: l'etichettatura osservata è sempre tra le permutazioni,
#' quindi il p-value esatto è almeno 1/(numero di permutazioni distinte). Con
#' Monte Carlo, `mean(perm >= t_obs)` può uscire 0: in quel caso usa la versione
#' con il +1, che è sempre almeno 1/(R + 1):
#'
#' ```r
#' (1 + sum(perm_energy >= t_obs_energy)) / (R + 1)
#' ```
#'
#' Toy 4 vs 4: 2/70 = 0.029, non 1/70: T è simmetrica e i gruppi sono uguali,
#' quindi anche lo scambio completo ASD/TD è tra le 70 e ogni valore compare
#' almeno 2 volte. Se il minimo è > alpha non si può *mai* rifiutare.
#'
#' # Passo 7, Q2b: il design conta, permutare dentro i siti
#'
#' *Cosa risolve*: evitare che il sito "finga" una differenza tra gruppi.
#'
#' *Idea*: se i gruppi sono sbilanciati tra siti, rimescolare tra siti diversi
#' mescola anche l'effetto sito. **Permutazione stratificata**: rimescolo le
#' etichette solo tra persone dello *stesso* sito.
#'
#' ```r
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
#' p_strat <- mean(perm_strat >= t_obs_energy); p_strat   # toy: 0.25
#' # il SITO da solo separa le persone?
#' t_obs_site <- T_energy(Wm, site)                       # toy: 0.67
#' perm_site <- replicate(R, T_energy(Wm, sample(site)))
#' mean(perm_site >= t_obs_site)                          # toy: 0.055
#' ```
#'
#' *Cosa scrivere*: il test è credibile solo se le unità sono indipendenti (1 riga
#' = 1 persona) e scambiabili sotto H0. Siti/scanner diversi, età, sesso,
#' movimento possono confondere: confronto dentro i siti o design bilanciato. **Ma
#' con pochi soggetti per sito l'aggiustamento per sito ha limiti severi**: toy
#' sito A = 3 ASD + 1 TD, sito B = 1 + 3, quindi permutazioni stratificate
#' distinte = `choose(4,1) * choose(4,1)` = 16 e p-value minimo 1/16 = 0.0625 >
#' 0.05: a livello 5% il test stratificato **non può mai rifiutare** (toy: p
#' esatto = 4/16 = 0.25). I toy servono a capire la *struttura* dei dati (persone,
#' gruppi, siti), non a fare inferenza affidabile.
#'
#' ```r
#' n_strat <- prod(sapply(split(group, site),      # per ogni sito: choose(n_sito, n_gruppo1)
#'                 function(g) choose(length(g), sum(g == unique(group)[1]))))
#' n_strat; 1 / n_strat                 # toy: 16 permutazioni -> p minimo 0.0625
#' ```
#'
#' @seealso [classwork03], [cw03_formule], [cw03_controlli]
#' @name cw03_sintesi
#' @aliases sintesi
NULL
