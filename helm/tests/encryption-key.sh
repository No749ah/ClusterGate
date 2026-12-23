#!/usr/bin/env bash
# Checks that the chart requires ENCRYPTION_KEY and never changes one in use.
# Needs a disposable cluster in the current kubectl context (e.g. kind), helm,
# and the v1.12.9 tag, which is the last chart without ENCRYPTION_KEY.
# Every scenario runs in its own namespace, which is also the release name.
set -euo pipefail
cd "$(dirname "$0")/../.."

HELM=${HELM:-helm}
CHART=helm/clustergate
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
git archive v1.12.9 "$CHART" | tar -x -C "$WORK"
OLD_CHART=$WORK/$CHART

KEY_A=$(openssl rand -hex 32)
KEY_B=$(openssl rand -hex 32)
JWT=$(openssl rand -base64 64) # contains a line break, as in the README command
NAME=backend.secrets.existingEncryptionKeySecret.name
# Nothing but the API objects matters here, so run no pods
SMALL=(--set backend.replicaCount=0 --set frontend.replicaCount=0 --set postgres.enabled=false)
# Helm 4 applies server-side and stops at fields that kubectl changed
FORCE=()
if $HELM upgrade --help | grep -q -- --force-conflicts; then FORCE=(--force-conflicts); fi

die() { echo "FAILED: $*" >&2; exit 1; }
old() { $HELM install "$NS" "$OLD_CHART" -n "$NS" "${SMALL[@]}" --set-string "backend.secrets.jwtSecret=$JWT" "$@"; }
new() { $HELM upgrade --install "$NS" "$CHART" -n "$NS" "${FORCE[@]}" "${SMALL[@]}" --set-string "backend.secrets.jwtSecret=$JWT" "$@"; }
# refused "<expected message>" <command...>
refused() {
  local expected=$1 out; shift
  if out=$("$@" 2>&1); then die "should have been refused: $*"; fi
  grep -qF -- "$expected" <<<"$out" || die "expected '$expected', got: $out"
}
secret() { kubectl create secret generic "$1" -n "$NS" --from-literal="${3:-ENCRYPTION_KEY}=$2"; }
# The key the backend pods would get, which must come from a Secret
key_is() {
  local ref name key actual
  ref=$(kubectl get deploy "$NS-backend" -n "$NS" -o jsonpath='{range .spec.template.spec.containers[0].env[?(@.name=="ENCRYPTION_KEY")]}{.value}|{.valueFrom.secretKeyRef.name}|{.valueFrom.secretKeyRef.key}{"\n"}{end}')
  [ "$(wc -l <<<"$ref")" = 1 ] || die "ENCRYPTION_KEY set more than once: $ref"
  IFS='|' read -r literal name key <<<"$ref"
  [ -z "$literal" ] || die "ENCRYPTION_KEY is still a plain value"
  actual=$(kubectl get secret "$name" -n "$NS" -o go-template="{{index .data \"$key\" | base64decode}}")
  [ "$actual" = "$1" ] || die "the backend would get a different key"
}

t_render() {
  refused "ENCRYPTION_KEY is missing" $HELM template x "$CHART"
  refused "at least 32 characters" $HELM template x "$CHART" --set backend.secrets.encryptionKey=short
  refused "placeholder" $HELM template x "$CHART" --set backend.secrets.encryptionKey=CHANGE_ME_CHANGE_ME_CHANGE_ME_CHANGE_ME
  refused "more than once" $HELM template x "$CHART" --set $NAME=s --set backend.secrets.encryptionKey="$KEY_A"
  $HELM template x "$CHART" --set $NAME=mine > "$WORK/existing.yaml"
  grep -q "name: mine" "$WORK/existing.yaml" || die "existing Secret not used"
  ! grep -q "name: x-encryption-key" "$WORK/existing.yaml" || die "Secret rendered next to an existing one"
}

t_new_existing_secret() {
  refused "ENCRYPTION_KEY is missing" new
  refused "does not exist" new --set $NAME=mine
  secret mine "$KEY_A" other
  refused 'has no key "ENCRYPTION_KEY"' new --set $NAME=mine
  [ -z "$(kubectl get deploy -n "$NS" -o name)" ] || die "a refused install left objects behind"
  new --set $NAME=mine --set backend.secrets.existingEncryptionKeySecret.key=other; key_is "$KEY_A"
  secret wrong "$KEY_B"
  refused "Refusing to change" new --set $NAME=wrong
  refused "Refusing to change" new --set backend.secrets.encryptionKey="$KEY_B"
  new; key_is "$KEY_A" # setting dropped by accident
}

t_new_managed_secret() {
  new --set backend.secrets.encryptionKey="$KEY_A"; key_is "$KEY_A"
  new --set backend.secrets.encryptionKey="$KEY_A"; key_is "$KEY_A"
  new; key_is "$KEY_A"
  refused "Refusing to change" new --set backend.secrets.encryptionKey="$KEY_B"
  # Without lookup (Argo CD) the API server is what protects the key
  $HELM template "$NS" "$CHART" -n "$NS" --set backend.secrets.encryptionKey="$KEY_B" \
    -s templates/encryption-key-secret.yaml > "$WORK/argo.yaml"
  refused "immutable" kubectl apply -f "$WORK/argo.yaml"
  $HELM uninstall "$NS" -n "$NS"
  refused "Refusing to change" new --set backend.secrets.encryptionKey="$KEY_B"
  new; key_is "$KEY_A"
  # Move to an own Secret with the same key
  secret mine "$KEY_A"
  new --set $NAME=mine; key_is "$KEY_A"
}

t_old_env_value() {
  old --set backend.env.ENCRYPTION_KEY="$KEY_A"
  refused "Refusing to change" new --set backend.env.ENCRYPTION_KEY="$KEY_B"
  $HELM upgrade "$NS" "$CHART" -n "$NS" --reuse-values; key_is "$KEY_A"
  new; key_is "$KEY_A"
}

t_old_kubectl_env() {
  old; kubectl set env "deploy/$NS-backend" -n "$NS" -c backend ENCRYPTION_KEY="$KEY_A"
  refused "Refusing to change" new --set backend.secrets.encryptionKey="$KEY_B"
  new; key_is "$KEY_A"
  new; key_is "$KEY_A"
}

t_old_patched_secret() {
  old; kubectl patch secret "$NS-secrets" -n "$NS" -p "{\"stringData\":{\"ENCRYPTION_KEY\":\"$KEY_A\"}}"
  kubectl set env "deploy/$NS-backend" -n "$NS" -c backend --from="secret/$NS-secrets" --keys=ENCRYPTION_KEY
  refused "Refusing to change" new --set backend.secrets.encryptionKey="$KEY_B"
  new; key_is "$KEY_A"
}

t_old_envfrom() {
  old; secret extra "$KEY_A"
  kubectl patch deploy "$NS-backend" -n "$NS" -p '{"spec":{"template":{"spec":{"containers":[{"name":"backend","envFrom":[{"secretRef":{"name":"extra"}}]}]}}}}'
  refused "Refusing to change" new --set backend.secrets.encryptionKey="$KEY_B"
  new; key_is "$KEY_A"
}

t_old_never_started() {
  old
  refused "ENCRYPTION_KEY is missing" new
  new --set backend.secrets.encryptionKey="$KEY_A"; key_is "$KEY_A"
}

# A healthy backend without the variable encrypts with JWT_SECRET
t_old_jwt_derived() {
  old
  kubectl patch deploy "$NS-backend" -n "$NS" --type=json -p '[
    {"op":"remove","path":"/spec/template/spec/initContainers"},
    {"op":"remove","path":"/spec/template/spec/containers/0/livenessProbe"},
    {"op":"remove","path":"/spec/template/spec/containers/0/readinessProbe"},
    {"op":"replace","path":"/spec/template/spec/containers/0/image","value":"registry.k8s.io/pause:3.10"},
    {"op":"replace","path":"/spec/replicas","value":1}]'
  kubectl rollout status "deploy/$NS-backend" -n "$NS" --timeout=90s
  refused "encrypted with JWT_SECRET" new
  refused "encrypted with JWT_SECRET" new --set backend.secrets.encryptionKey="$KEY_A"
  kubectl create secret generic mine -n "$NS" \
    --from-file=ENCRYPTION_KEY=<(kubectl get secret "$NS-secrets" -n "$NS" -o jsonpath='{.data.JWT_SECRET}' | base64 -d)
  new --set $NAME=mine; key_is "$JWT"
}

run() {
  NS=cg-$(tr _ - <<<"${1#t_}")
  kubectl create namespace "$NS"
  until kubectl get serviceaccount default -n "$NS" >/dev/null 2>&1; do sleep 0.2; done
  "$1"
  kubectl delete namespace "$NS" --wait=false
}

tests=$(declare -F | awk '$3 ~ /^t_/ {print $3}')
for t in $tests; do
  ( set -x; run "$t" ) > "$WORK/$t.log" 2>&1 &
  echo $! > "$WORK/$t.pid"
done
failed=0
for t in $tests; do
  if wait "$(cat "$WORK/$t.pid")"; then echo "ok   $t"; else
    failed=1; echo "FAIL $t"; tail -15 "$WORK/$t.log"
  fi
done
exit $failed
