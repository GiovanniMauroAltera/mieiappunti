# mieiappunti

Appunti del gruppo, consultabili dall'help di R.

## Prima volta: collegare GitHub a R

Il repository è privato: accetta prima l'invito su GitHub, poi in R:

```r
install.packages(c("remotes", "usethis", "gitcreds"))
usethis::create_github_token()   # apre GitHub: genera il token e copialo
gitcreds::gitcreds_set()         # incolla qui il token
```

Serve Git installato sul computer.

## Installare o aggiornare

```r
remotes::install_github("GiovanniMauroAltera/mieiappunti",
                        auth_token = gitcreds::gitcreds_get()$password)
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
```

## Aggiungere o modificare una pagina

1. Fai Pull, poi modifica il file in `R/` (o creane uno nuovo).
2. Lancia `devtools::document()`.
3. Fai Commit (compresa la cartella `man/`) e Push.
