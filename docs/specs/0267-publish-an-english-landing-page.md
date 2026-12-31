# SPEC: feat(site): publish an English landing page at the site root

## Problem

`https://lukesantossz.github.io/visiosoil-app/` answers 404. SPEC 0156's
workflow publishes `site/`, which holds only `privacidade.html` and
`excluir-conta.html`; neither is named `index.html`, so Pages has nothing to
serve at the root a visitor actually reaches.

## Design Decision

**Add `site/index.html`, a static English landing page, published by the
existing `pages.yml` workflow with no change to it.** It follows
`privacidade.html`'s pattern exactly: plain HTML, `lang="en"`, a small inline
stylesheet with the same `prefers-color-scheme` tokens, no script, and no
request to another origin.

The page states, in English:

- What VisioSoil is and does, one sentence, matching the repository
  description: an offline Flutter app that estimates soil texture class from a
  phone photo of a sample on an A4 sheet.
- That it was developed as an undergraduate thesis at Fatec Pompeia.
- The real app screenshot, reusing `docs/design/screenshots/onboarding-sample-photo.png`
  (the same file the README already shows), copied to
  `site/onboarding-sample-photo.png` so the published page carries no
  dependency outside `site/`.
- Four links: the GitHub repository; the v3.0.0 release, labelled and
  introduced as a release page, not a download, since it carries no assets;
  `privacidade.html`; `excluir-conta.html` — the last two as relative links,
  matching how the two existing pages already link each other.

No metric the repository does not already state elsewhere (no accuracy
figure, no download count, no user count).

## Alternatives Considered

- **Redirect `index.html` to the README on GitHub.** Rejected: a Pages root
  that immediately leaves Pages for a different host surprises a visitor who
  followed the Pages URL, and gives the project no page of its own to point
  the release or the store listing at later.
- **Reuse `docs/design/brand/readme-cover.svg` instead of a screenshot.** Rejected:
  the task asks for "the real app screenshot", and the cover is a drawing
  (SPEC 0258), not a photograph of the running app.
- **Present the v3.0.0 link as a download button.** Rejected: the release
  carries no assets, and a download affordance over an empty release
  misleads the visitor who clicks it.

## Scope

- Includes:
  - `site/index.html`.
  - `site/onboarding-sample-photo.png`, a copy of
    `docs/design/screenshots/onboarding-sample-photo.png`.
  - A test, `test/site/site_index_test.dart`, following
    `test/site/site_pages_test.dart`'s pattern.
- Does NOT include:
  - Any change to `privacidade.html`, `excluir-conta.html` or `pages.yml`;
    both pages stay byte-for-byte unchanged.
  - Any change to the README, the app, or the store listing.
  - A Portuguese version of the landing page.
  - Any accuracy figure, metric or result the repository does not already
    publish.

## Acceptance Criteria

- `index_names_what_the_app_does`: the page states VisioSoil is an offline
  Flutter app that estimates soil texture class from a phone photo of a
  sample on an A4 sheet.
- `index_names_the_thesis_origin`: the page says VisioSoil was developed as
  an undergraduate thesis at Fatec Pompeia.
- `index_scopes_the_offline_claim_to_the_analysis`: the page says the texture
  analysis runs on the device, and does not claim the app as a whole is
  network- or server-free — reverse geocoding and Google sign-in use the
  network, as `privacidade.html` already discloses.
- `index_shows_the_real_screenshot`: the page's `<img>` references a file
  under `site/` whose bytes match
  `docs/design/screenshots/onboarding-sample-photo.png`.
- `index_links_the_repository_and_the_release`: the page links
  `https://github.com/LukeSantossz/visiosoil-app` and
  `https://github.com/LukeSantossz/visiosoil-app/releases/tag/v3.0.0`, and
  the release link's visible text or surrounding copy names it as a release
  page rather than a download.
- `index_links_the_two_site_pages_relatively`: the page links
  `privacidade.html` and `excluir-conta.html` as relative `href`s.
- `index_loads_nothing_from_another_origin`: no `<script>`, and every `src`
  or stylesheet `href` is relative, as `pages_load_nothing_from_another_origin`
  already checks for the other two pages.
- `index_is_english`: declares `<html lang="en">` and UTF-8.
- `privacidade_and_excluir_conta_are_unchanged`: their SHA-256 matches the
  values recorded before this change.
- `flutter analyze`, the full suite and `mf check` pass.

## Reproducibility

```sh
flutter test test/site
flutter analyze && flutter test && mf check
# after merge and the next Pages deploy
curl -sI https://lukesantossz.github.io/visiosoil-app/
```

## Risks and Assumptions

- **Assumption: `pages.yml` needs no change.** It already uploads `site/` as
  a whole and GitHub Pages serves `index.html` at a directory's root by
  default; adding the file is enough.
- **Assumption: the v3.0.0 release staying asset-less is a known, accepted
  state**, not a gap this change should fill; the page presents it as a
  release page rather than implying a download exists.
- **Risk: the screenshot goes stale.** If the onboarding flow it depicts
  changes, this page and the README's copy should be updated together; the
  test pins the bytes equal to the README's copy, not to what the app
  currently renders.
