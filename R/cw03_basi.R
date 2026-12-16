#' Classwork 03, basi: fMRI, ROI e connettività funzionale
#'
#' Basi generali, da leggere prima di iniziare il Classwork 03.
#'
#' @details
#'
#' # I concetti
#'
#' * **fMRI**: lo scanner misura il segnale BOLD (ossigenazione del sangue), una
#'   misura INDIRETTA e rumorosa dell'attività dei neuroni.
#' * **Voxel**: un "cubetto" dell'immagine 3D.
#' * **ROI** (region of interest): un gruppo di voxel scelto con un atlante (es.
#'   AAL, 116 regioni). Per ogni ROI si fa la media dei voxel ad ogni istante:
#'   UNA serie temporale per ROI.
#' * Per ogni persona quindi abbiamo una matrice T x p (tempo x ROI).
#' * **Connettività funzionale**: correlazione tra le serie temporali di due ROI
#'   ("si accendono e spengono insieme"). NON è un cavo/percorso neurale.
#'
#' # La pipeline
#'
#' 1. Serie temporali.
#' 2. Matrice di correlazione p x p (per persona).
#' 3. Prendo le `choose(p,2)` coppie.
#' 4. Applico Fisher `atanh`.
#' 5. Ottengo il VETTORE W (una riga per persona).
#'
#' Con p = 4 sono 6 numeri; con p = 10 sono 45 numeri.
#'
#' @seealso [classwork03], [cw03_q2a]
#' @name cw03_basi
#' @aliases fMRI BOLD ROI connettivita
NULL
