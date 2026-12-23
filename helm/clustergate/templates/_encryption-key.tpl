{{/*
ENCRYPTION_KEY handling.

Route secrets in the database are encrypted with this key, and there is no way
to re-encrypt them. Using a different key makes them unreadable, so the chart
  - never generates a key and ships no default,
  - keeps the key a running installation already uses, wherever it was set,
  - refuses to render when the configured key differs from that one.

Reading the running installation needs `lookup`, which returns nothing under
`helm template` and client-side dry runs (and so under Argo CD). There, the
Secret managed by the chart is still protected by being immutable.
*/}}

{{/*
Resolve an environment variable of a live container.
Input:  dict "container" <container> "namespace" <ns> "name" <variable>
Output: JSON {referenced, literal, source, value}, where value is base64 and
        empty when the variable points at an object that no longer exists.
*/}}
{{- define "clustergate.liveEnv" -}}
{{- $result := dict "referenced" false "literal" false "source" "" "value" "" -}}
{{- $ns := .namespace -}}
{{- $name := .name -}}
{{- range (.container.envFrom | default list) -}}
  {{- $prefix := .prefix | default "" -}}
  {{- if hasPrefix $prefix $name -}}
    {{- $key := trimPrefix $prefix $name -}}
    {{- $kind := ternary "Secret" "ConfigMap" (hasKey . "secretRef") -}}
    {{- $ref := .secretRef | default .configMapRef -}}
    {{- $data := (lookup "v1" $kind $ns $ref.name).data | default dict -}}
    {{- if hasKey $data $key -}}
      {{- $value := index $data $key -}}
      {{- $_ := set $result "referenced" true -}}
      {{- $_ := set $result "source" (printf "%s %q, key %q" $kind $ref.name $key) -}}
      {{- $_ := set $result "value" (ternary $value ($value | b64enc) (eq $kind "Secret")) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- /* env entries win over envFrom, as in Kubernetes */ -}}
{{- range (.container.env | default list) -}}
  {{- if eq .name $name -}}
    {{- $_ := set $result "referenced" true -}}
    {{- $from := .valueFrom | default dict -}}
    {{- if or $from.secretKeyRef $from.configMapKeyRef -}}
      {{- $kind := ternary "Secret" "ConfigMap" (hasKey $from "secretKeyRef") -}}
      {{- $ref := $from.secretKeyRef | default $from.configMapKeyRef -}}
      {{- $data := (lookup "v1" $kind $ns $ref.name).data | default dict -}}
      {{- $value := index $data $ref.key | default "" -}}
      {{- $_ := set $result "literal" false -}}
      {{- $_ := set $result "source" (printf "%s %q, key %q" $kind $ref.name $ref.key) -}}
      {{- $_ := set $result "value" (ternary $value ($value | b64enc) (eq $kind "Secret")) -}}
    {{- else if .value -}}
      {{- $_ := set $result "literal" true -}}
      {{- $_ := set $result "source" "a plain env value" -}}
      {{- $_ := set $result "value" (.value | b64enc) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- $result | toJson -}}
{{- end }}

{{/*
Decide which key the backend gets.
Output: JSON {secretName, secretKey, value, clearLiteral}. value is base64 and
        only set when the chart manages the Secret itself.
*/}}
{{- define "clustergate.encryptionKey" -}}
{{- $ns := .Release.Namespace -}}
{{- $deployName := printf "%s-backend" .Release.Name -}}
{{- $managedName := printf "%s-encryption-key" .Release.Name -}}
{{- $legacyName := printf "%s-secrets" .Release.Name -}}
{{- $envKey := "ENCRYPTION_KEY" -}}
{{- $minLength := 32 -}}

{{- /* 1. What is configured? Values may predate these settings (--reuse-values). */ -}}
{{- $secrets := .Values.backend.secrets | default dict -}}
{{- $existing := $secrets.existingEncryptionKeySecret | default dict -}}
{{- $existingName := $existing.name | default "" -}}
{{- $existingKey := $existing.key | default $envKey -}}
{{- $settings := list -}}
{{- $configured := "" -}}
{{- if $existingName -}}
  {{- $settings = append $settings "backend.secrets.existingEncryptionKeySecret.name" -}}
{{- end -}}
{{- $plain := dict
      "backend.secrets.encryptionKey" $secrets.encryptionKey
      "backend.env.ENCRYPTION_KEY" (index (.Values.backend.env | default dict) $envKey) -}}
{{- range $setting, $value := $plain -}}
  {{- if $value -}}
    {{- if not (kindIs "string" $value) -}}
      {{- fail (printf "\n\n%s must be a string. Put it in quotes, or use --set-string." $setting) -}}
    {{- end -}}
    {{- if hasPrefix "CHANGE_ME" $value -}}
      {{- fail (printf "\n\n%s still holds a placeholder. Generate a key with: openssl rand -hex 32" $setting) -}}
    {{- end -}}
    {{- $settings = append $settings $setting -}}
    {{- $configured = $value | b64enc -}}
  {{- end -}}
{{- end -}}
{{- if gt (len $settings) 1 -}}
  {{- fail (printf "\n\nENCRYPTION_KEY is configured more than once: %s.\nKeep exactly one of them." (join ", " $settings)) -}}
{{- end -}}

{{- /* 2. What does the running installation use? */ -}}
{{- $live := dict "referenced" false "literal" false "source" "" "value" "" -}}
{{- $derived := false -}}
{{- $deploy := lookup "apps/v1" "Deployment" $ns $deployName -}}
{{- if $deploy -}}
  {{- range $deploy.spec.template.spec.containers -}}
    {{- if eq .name "backend" -}}
      {{- $live = include "clustergate.liveEnv" (dict "container" . "namespace" $ns "name" $envKey) | fromJson -}}
      {{- /* Healthy without a key: the backend derives it from JWT_SECRET
             (before v1.9.0, or NODE_ENV other than production). */ -}}
      {{- if and (not $live.referenced) (gt (int (($deploy.status | default dict).readyReplicas | default 0)) 0) -}}
        {{- $jwt := include "clustergate.liveEnv" (dict "container" . "namespace" $ns "name" "JWT_SECRET") | fromJson -}}
        {{- if $jwt.value -}}
          {{- $live = $jwt -}}
          {{- $derived = true -}}
        {{- end -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- /* Not wired into a Deployment: kept after `helm uninstall`, or added by hand */ -}}
{{- range $name := list $managedName $legacyName -}}
  {{- if not $live.value -}}
    {{- $value := index ((lookup "v1" "Secret" $ns $name).data | default dict) $envKey | default "" -}}
    {{- if $value -}}
      {{- $_ := set $live "value" $value -}}
      {{- $_ := set $live "source" (printf "Secret %q, key %q" $name $envKey) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- /* 3. An existing Secret must exist and hold the key, as far as we can see */ -}}
{{- if $existingName -}}
  {{- $secret := lookup "v1" "Secret" $ns $existingName -}}
  {{- if $secret -}}
    {{- $configured = index ($secret.data | default dict) $existingKey | default "" -}}
    {{- if not $configured -}}
      {{- fail (printf "\n\nSecret %q in namespace %q has no key %q.\nSet backend.secrets.existingEncryptionKeySecret.key to the entry that holds ENCRYPTION_KEY." $existingName $ns $existingKey) -}}
    {{- end -}}
  {{- else if or $deploy (lookup "v1" "ServiceAccount" $ns "default") -}}
    {{- fail (printf "\n\nSecret %q (backend.secrets.existingEncryptionKeySecret.name) does not exist in namespace %q.\nCreate it first. New installation:\n  kubectl create secret generic %s -n %s --from-literal=%s=\"$(openssl rand -hex 32)\"\nIf this installation already has data, use its current key instead of a new one." $existingName $ns $existingName $ns $existingKey) -}}
  {{- end -}}
{{- end -}}

{{- /* 4. Never change a key that is in use */ -}}
{{- if and $derived (ne $configured $live.value) -}}
  {{- fail (printf "\n\nThe running backend has no ENCRYPTION_KEY, so its stored secrets are encrypted with JWT_SECRET (%s).\nA different ENCRYPTION_KEY would make them unreadable. Carry the current value over:\n  kubectl create secret generic %s-encryption -n %s \\\n    --from-file=ENCRYPTION_KEY=<(kubectl get secret %s -n %s -o jsonpath='{.data.JWT_SECRET}' | base64 -d)\nand set backend.secrets.existingEncryptionKeySecret.name=%s-encryption.\nJWT_SECRET can be rotated independently afterwards." $live.source .Release.Name $ns $legacyName $ns .Release.Name) -}}
{{- end -}}
{{- if and $configured $live.value (ne $configured $live.value) -}}
  {{- fail (printf "\n\nRefusing to change ENCRYPTION_KEY: %s differs from the key this installation uses (%s).\nSecrets already stored in the database would become unreadable.\nRemove the setting to keep the current key. See \"Encryption key\" in the README to replace it on purpose." (first $settings) $live.source) -}}
{{- end -}}

{{- /* 5. Result */ -}}
{{- $value := $configured | default $live.value -}}
{{- if and (not $value) (not $existingName) -}}
  {{- fail (printf "\n\nENCRYPTION_KEY is missing. The backend needs it to encrypt stored secrets and does not start without it.\n\nNew installation: generate a key, store it in a Secret and keep a backup of it:\n  kubectl create secret generic %s-encryption -n %s --from-literal=ENCRYPTION_KEY=\"$(openssl rand -hex 32)\"\nthen set backend.secrets.existingEncryptionKeySecret.name=%s-encryption.\nAlternatively set backend.secrets.encryptionKey.\n\nExisting installation: use the key it already has, not a new one, or stored secrets become unreadable.\nIf it never had one, that is its JWT_SECRET. See \"Encryption key\" in the README." .Release.Name $ns .Release.Name) -}}
{{- end -}}
{{- if and $value (lt (len ($value | b64dec)) $minLength) -}}
  {{- fail (printf "\n\nENCRYPTION_KEY must be at least %d characters long (from %s)." $minLength (first $settings | default $live.source)) -}}
{{- end -}}
{{- dict
      "secretName" ($existingName | default $managedName)
      "secretKey" (ternary $existingKey $envKey (ne $existingName ""))
      "value" (ternary "" $value (ne $existingName ""))
      "clearLiteral" (and $live.literal (not $derived))
    | toJson -}}
{{- end }}
