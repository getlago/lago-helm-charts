#!/usr/bin/env bash
set -euo pipefail

REGISTRY="oci://ghcr.io/getlago/helm-charts"

# Ordered: base charts first, then dependents
CHARTS=(
  lago-config
  lago-data-config
  lago-rails
  lago-front
  lago-events-processor-worker
  lago-data-api
  lago-data-rev-rec
  lago-data-superset
  lago-mcp-server
  lago-billing-accounts
  lago-pdf
  lago-data
  lago
  lago-staging
)

validate_version() {
  local version="$1"
  if ! echo "$version" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    echo "::error::Invalid semver format: $version"
    exit 1
  fi
}

bump_versions() {
  local version="$1"
  local old_version
  old_version=$(grep '^version:' charts/lago/Chart.yaml | awk '{print $2}')

  if [ "$old_version" = "$version" ]; then
    echo "Charts already at version $version, skipping bump"
    return 0
  fi

  echo "Bumping chart versions: $old_version -> $version"
  find charts -name Chart.yaml -exec sed -i "s/version: $old_version/version: $version/g" {} +
}

update_deps() {
  # CHARTS order, not glob order: a file:// dependency is vendored as it
  # stands, so `lago` must fetch its leaves before `lago-staging` vendors it.
  local chart charts=()
  for chart in "${CHARTS[@]}"; do charts+=("charts/$chart/"); done
  for chart in charts/*/; do
    [[ " ${charts[*]} " == *" $chart "* ]] || charts+=("$chart")
  done
  for chart in "${charts[@]}"; do
    if [ -f "$chart/Chart.lock" ] || grep -q 'dependencies:' "$chart/Chart.yaml" 2>/dev/null; then
      rm -f "$chart/Chart.lock"
      helm dependency update "$chart"
    fi
  done
}

commit_and_tag() {
  local version="$1"

  git config user.name "github-actions[bot]"
  git config user.email "github-actions[bot]@users.noreply.github.com"

  if git diff --quiet; then
    echo "No changes to commit"
  else
    git add charts/
    git commit -m "chore: bump chart versions to $version"
    git push
  fi

  git tag -fa "v$version" -m "v$version"
  git push --force origin "v$version"
}

create_release() {
  local version="$1"

  if gh release view "v$version" &>/dev/null; then
    gh release delete "v$version" --yes
  fi
  gh release create "v$version" --title "v$version" --generate-notes
}

strip_nested_subdeps() {
  local chart_dir="$1"
  local charts_dir="$chart_dir/charts"

  [ -d "$charts_dir" ] || return 0

  # Helm 3 bug workaround: when the same subchart (e.g. lago-rails) appears
  # multiple times in the dependency list, Helm 3 fails to evaluate the
  # `condition` field for sub-dependencies on the last instance.
  #
  # After `helm dependency update`, subchart deps are tarballs (.tgz).
  # Extract each, remove nested charts/ dirs (sub-dependencies already
  # provided by the umbrella chart), and repack.
  local tmpdir tgz subchart
  for tgz in "$charts_dir"/*.tgz; do
    [ -f "$tgz" ] || continue
    tmpdir=$(mktemp -d)
    tar xzf "$tgz" -C "$tmpdir"

    local subchart_name
    subchart_name=$(ls "$tmpdir")
    if is_umbrella "$subchart_name"; then
      # An umbrella nested in an umbrella (lago in lago-staging) owns its
      # leaves: strip inside it, never drop its charts/.
      echo "  Recursing into nested umbrella $subchart_name"
      strip_nested_subdeps "$tmpdir/$subchart_name"
      COPYFILE_DISABLE=1 tar czf "$tgz" -C "$tmpdir" "$subchart_name"
    elif [ -d "$tmpdir/$subchart_name/charts" ]; then
      echo "  Stripping nested subdeps from $subchart_name"
      rm -rf "$tmpdir/$subchart_name/charts"
      COPYFILE_DISABLE=1 tar czf "$tgz" -C "$tmpdir" "$subchart_name"
    fi

    rm -rf "$tmpdir"
  done

  # `helm dependency update` resolves a file:// dependency into a directory
  # rather than a tarball, so the loop above never sees those. Same treatment.
  for subchart in "$charts_dir"/*/; do
    [ -d "$subchart/charts" ] || continue
    if is_umbrella "$(basename "$subchart")"; then
      echo "  Recursing into nested umbrella $(basename "$subchart")"
      strip_nested_subdeps "${subchart%/}"
      continue
    fi
    echo "  Stripping nested subdeps from $(basename "$subchart")"
    rm -rf "$subchart/charts"
  done
}

# Umbrella charts provide every leaf chart at top level, so the nested copies
# their subcharts carry are always redundant — and, because of the Helm 3 bug
# above, actively harmful.
is_umbrella() {
  case "$1" in
    lago | lago-data | lago-staging) return 0 ;;
    *) return 1 ;;
  esac
}

publish_oci() {
  local version

  mkdir -p .helm-packages .helm-build

  for chart in "${CHARTS[@]}"; do
    echo "::group::Publishing $chart"

    version=$(grep '^version:' "charts/$chart/Chart.yaml" | awk '{print $2}')

    rm -rf ".helm-build/$chart"
    cp -r "charts/$chart" .helm-build/

    # Transform file:// dependencies to OCI registry references
    sed -i "s|repository: *\"file://[^\"]*\"|repository: ${REGISTRY}|g" ".helm-build/$chart/Chart.yaml"
    rm -f ".helm-build/$chart/Chart.lock"

    helm dependency update ".helm-build/$chart"

    # Helm 3 bug workaround: when the same subchart (e.g. lago-rails) appears
    # multiple times in the dependency list, Helm 3 fails to evaluate the
    # `condition` field for sub-dependencies (e.g. lago-config inside lago-rails)
    # on the last instance. Strip nested sub-dependencies from umbrella charts
    # only — they already provide these deps at the top level. Leaf charts
    # (lago-rails, lago-front, etc.) must keep their nested deps intact for
    # standalone usage.
    if is_umbrella "$chart"; then
      strip_nested_subdeps ".helm-build/$chart"
    fi

    helm package ".helm-build/$chart" --destination .helm-packages
    helm push ".helm-packages/$chart-$version.tgz" "$REGISTRY"

    echo "Published $chart:$version"
    echo "::endgroup::"
  done

  rm -rf .helm-packages .helm-build
}

add_oci_links() {
  local version="$1"
  local ghcr_url="https://github.com/orgs/getlago/packages/container/helm-charts%2F"
  local notes_file
  notes_file=$(mktemp)

  gh release view "v$version" --json body -q .body > "$notes_file"

  cat >> "$notes_file" <<EOF

## OCI Packages

\`\`\`bash
helm pull oci://ghcr.io/getlago/helm-charts/lago --version $version
\`\`\`

| Chart | OCI | GHCR |
|-------|-----|------|
EOF

  for chart in "${CHARTS[@]}"; do
    echo "| $chart | \`oci://ghcr.io/getlago/helm-charts/$chart:$version\` | [Package](${ghcr_url}${chart}) |" >> "$notes_file"
  done

  gh release edit "v$version" --notes-file "$notes_file"
  rm -f "$notes_file"
}

package_charts() {
  mkdir -p .cr-release-packages .cr-build
  for chart in charts/*/; do
    local chart_name
    chart_name=$(basename "$chart")
    echo "::group::Packaging $chart_name"

    # Package from a copy: the umbrellas need their nested sub-dependencies
    # stripped exactly as publish_oci does, and the working tree is the tagged
    # commit — it must not be mutated here.
    rm -rf ".cr-build/$chart_name"
    cp -r "$chart" ".cr-build/$chart_name"
    if is_umbrella "$chart_name"; then
      strip_nested_subdeps ".cr-build/$chart_name"
    fi

    helm package ".cr-build/$chart_name" --destination .cr-release-packages
    echo "::endgroup::"
  done
  rm -rf .cr-build
  ls -lh .cr-release-packages/
}

upload_tarballs() {
  local version="$1"
  gh release upload "v$version" .cr-release-packages/*.tgz --clobber
}

update_repo_index() {
  local version="$1"

  git fetch origin gh-pages
  git worktree add /tmp/gh-pages gh-pages

  helm repo index .cr-release-packages \
    --url "https://github.com/getlago/lago-helm-charts/releases/download/v$version" \
    --merge /tmp/gh-pages/index.yaml

  mv .cr-release-packages/index.yaml /tmp/gh-pages/index.yaml
  rm -rf .cr-release-packages

  cd /tmp/gh-pages
  git add index.yaml
  git commit -m "Update Helm repo index for v$version"
  git push origin gh-pages
  cd -
  git worktree remove /tmp/gh-pages
}

# Dispatch subcommand
"$@"
