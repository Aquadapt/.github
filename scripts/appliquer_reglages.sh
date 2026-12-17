#!/usr/bin/env bash
# Applique les réglages communs de fusion aux dépôts de l'organisation Aquadapt.
#
#   scripts/appliquer_reglages.sh                 # tous les dépôts (sauf exclus), avec confirmation
#   scripts/appliquer_reglages.sh <dépôt> [...]   # seulement les dépôts nommés
#   scripts/appliquer_reglages.sh --essai         # affiche ce qui serait fait, sans rien changer
#
# Réglages appliqués (Settings → General → Pull Requests) :
#   - fusion par « squash » seulement (ni merge commit, ni rebase) : un commit par pull request sur main ;
#   - titre du commit = titre de la pull request (qui suit déjà la convention <type>(<portée>): …) ;
#   - suppression automatique de la branche après fusion.
#
# Prérequis : gh connecté avec un compte administrateur de l'organisation (gh auth login).
# Dépôts exclus par défaut : aquadapt-web (Replit publie depuis develop et gère ses propres fusions).
# Pour l'inclure quand même : le nommer explicitement.
set -euo pipefail

ORG=Aquadapt
EXCLUS=(aquadapt-web)
ESSAI=0
DEPOTS=()

for a in "$@"; do
  case "$a" in
    --essai) ESSAI=1 ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) DEPOTS+=("$a") ;;
  esac
done

if [ ${#DEPOTS[@]} -eq 0 ]; then
  LISTE=$(gh api "orgs/$ORG/repos?per_page=100" --jq '.[] | select(.archived | not) | .name') \
    || { echo "Impossible de lister les dépôts de $ORG (droits ou connexion gh ?)." >&2; exit 1; }
  mapfile -t TOUS <<< "$LISTE"
  for d in "${TOUS[@]}"; do
    [[ " ${EXCLUS[*]} " == *" $d "* ]] && { echo "ignoré : $d (exclu)"; continue; }
    DEPOTS+=("$d")
  done
  echo "Dépôts concernés : ${DEPOTS[*]}"
  if [ $ESSAI -eq 0 ]; then
    read -r -p "Appliquer les réglages à ces ${#DEPOTS[@]} dépôts ? [o/N] " rep
    [[ "$rep" =~ ^[oOyY]$ ]] || { echo "Annulé."; exit 1; }
  fi
fi

for d in "${DEPOTS[@]}"; do
  if [ $ESSAI -eq 1 ]; then
    gh api "repos/$ORG/$d" --jq '"\(.name) : squash=\(.allow_squash_merge) merge=\(.allow_merge_commit) rebase=\(.allow_rebase_merge) suppression_branche=\(.delete_branch_on_merge)"'
    continue
  fi
  gh api -X PATCH "repos/$ORG/$d" \
    -F allow_squash_merge=true \
    -F allow_merge_commit=false \
    -F allow_rebase_merge=false \
    -F delete_branch_on_merge=true \
    -f squash_merge_commit_title=PR_TITLE \
    -f squash_merge_commit_message=PR_BODY \
    --jq '"\(.name) : ok (squash seul, branche supprimée après fusion)"'
done
