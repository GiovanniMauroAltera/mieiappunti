#' Controlli, errori comuni in R e adattamento ai dati veri
#'
#' Passi 12-14: controlli rapidi, errori comuni in R con la soluzione, e cosa
#' cambiare nel codice passando dai dati toy ai dati veri.
#'
#' @details
#'
#' # Passo 12: controlli rapidi
#'
#' *Cosa risolve*: adattare il codice ai dati veri ed evitare gli errori più
#' comuni.
#'
#' * **Prima di tutto**: `getwd()`; nome vero dei file (o
#'   `read.csv(file.choose())`); `names(x)`; `names(w)`: le colonne si chiamano
#'   `file_id`, `group`, `site`, `ROI_..`, `z_..`? Se no, sostituisci ovunque (R
#'   distingue maiuscole/minuscole; `grep(..., ignore.case = TRUE)`).
#' * `length(roi)` = p, `length(zc)` = `choose(p, 2)`; `table(w$group)`,
#'   `table(w$site)`: quanti gruppi e siti (con > 2 siti il test "effetto sito"
#'   con `T_energy` ne usa solo 2).
#' * Mai ID o nomi scritti a mano (`"T01"`, `"ASD"`, `"Site_A"`): usa
#'   `w$file_id[1]`, `unique(group)[1]`, `factor(...)`.
#' * Controllo W: `max(abs(W - file))` deve essere circa 0; se no hai usato
#'   `upper.tri` invece di `lower.tri`.
#' * "object not found" / "could not find function": riesegui dall'inizio in
#'   ordine (`h`, `T_mean`, `T_energy`, `T_cov` vanno definite prima di usarle).
#' * I numeri "toy" nei commenti non valgono sui dati veri: nelle risposte scrivi
#'   quelli ottenuti, con il p-value minimo possibile accanto.
#' * **Tilde** (non c'è sulla tastiera italiana): vedi il Passo 13.
#'
#' # Passo 13: errori comuni in R e come risolverli
#'
#' * **"cannot open file / no such file"**: il file non è nella cartella di
#'   lavoro. Controlla con `getwd()`; poi `setwd("...")` oppure
#'   `read.csv(file.choose())`.
#' * **"object 'X' not found"**: non hai eseguito la riga che crea X (o l'hai
#'   scritta diversa). Riesegui lo script dall'inizio in ordine (Ctrl+A, poi
#'   Ctrl+Invio).
#' * **"could not find function 'h'"**: la funzione non è stata definita in questa
#'   sessione: esegui prima il blocco `h <- function(...)` (o usa `atanh`).
#' * **Controllo W diverso da 0**: se `max(abs(W - file))` non è circa 0 hai usato
#'   `upper.tri` al posto di `lower.tri` (coppie in ordine diverso).
#' * **Nomi delle colonne**: possono cambiare. Controlla `names(x)`, `names(w)` e
#'   i valori di `table(w$site)`, `table(w$group)` prima di scrivere `"Site_A"` o
#'   `"ASD"` a mano; usa `w$file_id[1]` invece di un ID scritto a mano.
#' * **Grafici**: se un grafico non si vede, `dev.off()` e riprova; le frecce del
#'   pannello Plots scorrono i grafici precedenti.
#' * **Tilde sulla tastiera italiana**: (1) tieni premuto Alt, digita 1 2 6 sul
#'   tastierino numerico (Bloc Num acceso), rilascia; sui portatili senza
#'   tastierino a volte con Fn; (2) su alcune tastiere AltGr + ì; (3) evitala con
#'   `split()`, che dà lo stesso grafico:
#'
#' ```r
#' boxplot(split(mc, w$group))                            # = boxplot(mc ~ w$group)
#' boxplot(split(mc, list(w$group, w$site)), las = 2)     # = boxplot(mc ~ w$group + w$site)
#' boxplot(split(W_sim, D_sim))                           # = boxplot(W_sim ~ D_sim)
#' boxplot(split(W_sim, list(D_sim, S_sim)), las = 2)     # = boxplot(W_sim ~ D_sim + S_sim)
#' boxplot(split(mean_conn, group))                       # = boxplot(mean_conn ~ group)
#' ```
#'
#' `split(valori, gruppi)` divide i valori in un pezzo per gruppo; `boxplot`
#' disegna una scatola per pezzo.
#'
#' # Passo 14: adattare il codice ai dati VERI
#'
#' *Cosa risolve*: il codice è scritto sui dati toy: cosa si adatta da solo e cosa
#' va controllato.
#'
#' **Si adatta da solo (non toccare):**
#'
#' * `roi <- grep("^ROI_", ...)`, `zc <- grep("^z_", ...)`, `p <- length(roi)`,
#'   `m <- choose(p, 2)`: contano da soli le colonne (10 ROI, quindi 45 coppie),
#'   *se* i nomi seguono la stessa convenzione.
#' * `i1 <- which(L == unique(L)[1])`, `i2 <- ...[2]`: prendono i due gruppi
#'   qualunque sia il loro nome. Idem `w$file_id[1]` (primo soggetto),
#'   `factor(group)`/`factor(site)` nella PCA, `unique(site)` nella permutazione
#'   stratificata.
#'
#' **Da controllare / cambiare:**
#'
#' 1. **Nomi dei file**: `".._timeseries.csv"` è un segnaposto: metti il nome vero
#'    del file (lo vedi nella cartella dati), oppure `read.csv(file.choose())`.
#' 2. **Nomi delle colonne di metadati**: il codice usa `file_id`, `group`,
#'    `site`. Subito `names(x); names(w)`: se si chiamano diversamente (es.
#'    `subject_id`, `diagnosis`) sostituisci *ovunque*.
#' 3. **Prefissi nei grep**: `"^ROI_"` e `"^z_"` devono combaciare esattamente; R
#'    distingue maiuscole/minuscole (`"roi_01"` vuole `"^roi_"`, oppure
#'    `grep(..., ignore.case = TRUE)`). Controlla `length(roi)` = p e
#'    `length(zc)` = `choose(p, 2)`.
#' 4. **Soggetto di esempio**: mai `"T01"` scritto a mano (nei dati veri non
#'    esiste): usa `x$file_id == w$file_id[1]`.
#' 5. **Quanti gruppi e siti**: `table(w$group)`, `table(w$site)`. Le statistiche
#'    `T_mean`/`T_energy`/`T_cov` confrontano *2* gruppi (ok per la diagnosi). Il
#'    test "effetto sito" con `T_energy(Wm, site)` usa solo i primi 2 siti: con
#'    più siti confronta coppie di siti o limitati al confronto dentro i siti.
#' 6. **Valori numerici**: tutti i commenti `# toy: ...` (p-value, 70
#'    permutazioni, 0.51, ...) valgono solo per i toy; nelle risposte scrivi i
#'    numeri che escono *dopo* aver eseguito il codice sui dati veri.
#'
#' @seealso [cw03_sintesi], [classwork03]
#' @name cw03_controlli
#' @aliases errori_comuni tilde
NULL
