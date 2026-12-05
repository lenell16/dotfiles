# 1Password references for shell API keys. mise bootstrap links this to
# ~/.config/op/env.fish.tpl; scripts/inject-op-env.sh (on `mise run apply`) and the
# refresh_api_keys fish function resolve it into ~/.config/op/env.fish.
set -gx GHCR_PAT "{{ op://Personal/GHCR_PAT/credential }}"
set -gx AI_GATEWAY_API_KEY "{{ op://Personal/AI_GATEWAY_API_KEY/credential }}"
set -gx CURSOR_API_KEY "{{ op://Personal/CURSOR_API_KEY/credential }}"
set -gx TRIBBLE_PROD_DB_PASSWORD "{{ op://Personal/Tribble DB Prod/password }}"
set -gx TRIBBLE_STAGING_DB_PASSWORD "{{ op://Personal/Tribble DB Staging/password }}"
set -gx TRIBBLE_TEST_DB_PASSWORD "{{ op://Personal/Tribble DB Test/password }}"
set -gx TRIBBLE_LOCAL_DB_PASSWORD "{{ op://Personal/Tribble DB Local/password }}"
set -gx PRESENTON_PROD_DATABASE_URL "{{ op://Personal/Presenton DB Prod/credential }}"
set -gx PRESENTON_STAGING_DATABASE_URL "{{ op://Personal/Presenton DB Staging/credential }}"
set -gx PRESENTON_TEST_DATABASE_URL "{{ op://Personal/Presenton DB Test/credential }}"
