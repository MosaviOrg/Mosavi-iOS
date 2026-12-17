# Contributing to Mosavi iOS

Thank you for contributing to Mosavi iOS. Code comments, README files, repository
metadata, commit messages, pull request titles and descriptions are written in
English.

## Code of Conduct

Everyone taking part in this project is expected to follow the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Trademarks

Contributions are welcome, but the Mosavi name, logo, and icons are not
licensed for reuse. See [TRADEMARKS.md](TRADEMARKS.md) before publishing a
fork.

## Getting Started

Follow the setup steps in [README.md](README.md): open `MOSS.xcworkspace`, copy
`MOSS/Resource/Config/AppConfig.example.plist` to `AppConfig.plist` and fill in
your own service configuration. Never commit `AppConfig.plist`, real keys,
tokens, or user data.

## Commit Messages

Use the Conventional Commits format:

```text
<type>(<optional-scope>): <imperative summary>
```

Allowed types:

- `feat`: a new user-visible capability
- `fix`: a bug fix
- `refactor`: a code change without a behavior change
- `test`: test additions or corrections
- `docs`: documentation-only changes
- `build`: package or build-system changes
- `ci`: continuous-integration changes
- `chore`: repository maintenance
- `perf`: a performance improvement

Requirements:

- Write the subject and body in English.
- Keep the subject at 72 characters or fewer.
- Use an imperative summary and do not end it with a period.
- Use `!` before `:` for a breaking change and explain the impact in the body.
- Keep each commit focused on one logical change.

## Pull Requests

Pull request titles follow the same Conventional Commits format because the
title becomes the commit subject when the pull request is squash-merged.

Every pull request must:

- use an English title and description;
- complete every section in the pull request template;
- explain what changed and why;
- list the validation that was performed;
- update documentation and tests when behavior changes;
- disclose new dependencies or third-party source material.

## Validation

Before requesting review, run:

```bash
xcodebuild build \
  -workspace MOSS.xcworkspace \
  -scheme Mosavi \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO

xcodebuild test \
  -workspace MOSS.xcworkspace \
  -scheme Mosavi \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO
```

SwiftLint runs as a build tool plugin and in CI. If a check was not run,
explain why in the pull request's `Testing` section.

## Merge Policy

- Changes to `main` must be made through a pull request.
- Required checks and review discussions must be resolved before merging.
- Pull requests are squash-merged to keep a linear repository history.
- Force pushes and direct commits to `main` are not allowed.
