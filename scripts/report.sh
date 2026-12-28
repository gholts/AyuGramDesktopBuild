gh issue create --title "Build failed: $1 $3 ($2)" \
  --body "$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID

Scheduled builds skip this commit while this issue is open."
