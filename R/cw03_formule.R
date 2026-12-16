#' Formule chiave (ripasso lampo)
#'
#' Passo 11: tutte le formule dei Classwork 2 e 3 in un posto solo.
#'
#' @details
#'
#' # Passo 11: formule chiave
#'
#' * **Coppie**: `m = choose(p, 2) = p(p-1)/2` (p = 4: 6, p = 10: 45, p = 12: 66).
#' * **Fisher**: `h(r) = atanh(r) = 1/2 * log((1+r)/(1-r))`; `h(rho_hat)` è circa
#'   normale con media `h(rho)` e varianza `1/(n-3)`.
#' * **Covarianza**: `Cov(X, c) = 0`; `Cov(X, Y+Z) = Cov(X, Y) + Cov(X, Z)`;
#'   `Cov(X, X) = Var(X)`; `Var(X-Y) = Var(X) + Var(Y) - 2Cov(X, Y)`
#'   (indipendenti: senza l'ultimo termine).
#' * **Mistura**: `f(w | D=d) = sum_s f(w | D=d, S=s) * P(S=s | D=d)`.
#' * **IC**: stima +/- `z_{1-alpha/2} * se`; `z_0.975 = 1.96` (`qnorm(0.975)`).
#'   Bonferroni: `alpha* = alpha/m`.
#' * **p-value di permutazione** = `#{T* >= t_obs} / R` (oppure
#'   `(1 + #{T* >= t_obs}) / (R + 1)`, da usare se la prima dà 0).
#' * **p-value minimo di permutazione** = 1/(numero di permutazioni distinte):
#'     * senza strati: `1/choose(n, n1)` (ma `2/choose(n, n1)` se `n1 = n2` e T
#'       simmetrica);
#'     * con strati: 1 diviso il prodotto, sui siti s, di `choose(n_s, n1_s)`.
#'
#'   Se è > alpha il test non può rifiutare.
#' * **Jaccard** = `|E intersecato F| / |E unito F|`; **grado** `d_j = sum_k A_jk`.
#'
#' @seealso [cw03_sintesi], [cw02_strumenti]
#' @name cw03_formule
#' @aliases formule
NULL
