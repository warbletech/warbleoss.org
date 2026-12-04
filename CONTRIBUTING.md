# Contributing to warbleoss.org

Thanks for helping improve the Warble OSS site.

## Quick start

1. Fork the repository and create a branch from `main`.
2. Edit `index.html`, `404.html`, or files in `assets/`.
3. Preview locally with `python3 -m http.server 8080` and open
   <http://127.0.0.1:8080>.
4. Open a pull request with a short description and, for visual changes, a
   screenshot.

## Guidelines

- Keep the site static: plain HTML and CSS, no build step.
- Follow the speaking rules in [README.md](README.md). Do not claim CNCF or
  Linux Foundation project status before acceptance.
- Link to repositories under `github.com/warbletech`.
- Check links before submitting (for example with
  [lychee](https://github.com/lycheeverse/lychee)).

## Code of Conduct

This project follows our [Code of Conduct](CODE_OF_CONDUCT.md).

## Developer Certificate of Origin (DCO)

Contributions are accepted under the
[Developer Certificate of Origin 1.1](https://developercertificate.org/).
Sign off every commit to certify it:

```bash
git commit -s -m "docs: describe the change"
# adds: Signed-off-by: Your Name <you@example.com>
```

If you forgot, run `git commit --amend -s` (or `git rebase --signoff main`) and
force-push your branch. There is no CLA. Sign-off is separate from commit
*signing* (GPG/SSH). Automated sign-off checks may not be enabled in every
repository yet; maintainers will still ask for it in review.

## Governance

See [GOVERNANCE.md](GOVERNANCE.md), [MAINTAINERS.md](MAINTAINERS.md) and [ROADMAP.md](ROADMAP.md).

## License

By contributing, you agree that your contributions are licensed under the
[Apache License 2.0](LICENSE).
