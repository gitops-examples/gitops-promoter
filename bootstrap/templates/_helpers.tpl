{{- define "github.org" -}}
{{- $path := .Values.repoUrl | trimPrefix "https://github.com/" -}}
{{- $org := index (splitList "/" $path) 0 -}}
{{- printf "%s" $org -}}
{{- end -}}
