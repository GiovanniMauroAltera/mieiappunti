# mieiappunti

Appunti del gruppo, consultabili dall'help di R.

## Installare o aggiornare

```r
install.packages("remotes")   # solo la prima volta
remotes::install_github("GiovanniMauroAltera/mieiappunti")
```

Dopo un aggiornamento riavvia R (Session > Restart R).

## Leggere gli appunti

```r
library(mieiappunti)
help(package = "mieiappunti")   # indice di tutte le pagine
?classwork03                    # Classwork 03: da qui si parte
?cw03_basi
?cw03_q1
?cw03_q2a
?cw03_q2b
?cw03_sintesi                   # versione breve, passi 0-7
?cw03_formule
?cw03_controlli                 # errori comuni e dati veri
?cw02_strumenti                 # Classwork 2
```

## Aggiungere o modificare una pagina

1. Fai Pull, poi modifica il file in `R/` (o creane uno nuovo).
2. Lancia `devtools::document()`.
3. Fai Commit (compresa la cartella `man/`) e Push.
