# Quote a single-line YAML scalar, including single quotes in credentials and paths.
yaml_sq() {
    printf "'%s'" "$(printf '%s' "$1" | sed "s/'/''/g")"
}

# Shared by up.sh and env-sync.sh inside the chart's secrets values block.
write_runtime_env_values() {
    local env_file="$1" key value
    printf '  runtimeEnv:\n'
    for key in CLAUDE_1_OAUTH_TOKEN CODEX_1_AUTH_JSON CODEX_1_ACCESS_TOKEN \
        AGENTOS_PROACTIVE_CHANNEL AGENTCORE_RUNTIME_ARN AGENTCORE_CHECKPOINT_BUCKET \
        AGENTCORE_CHECKPOINT_PREFIX AWS_REGION AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN GH_TOKEN; do
        # Only deploy values explicitly set in the app env file.
        value=""
        if [[ -f "$env_file" ]] && grep -q "^${key}=" "$env_file"; then
            value="${!key:-}"
        fi
        # Empty entries clear previously managed values on helm upgrade --reuse-values.
        printf '    %s: %s\n' "$key" "$(yaml_sq "$value")"
    done
}
