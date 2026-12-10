# Smart Water Lab

Source for the Smart Water Lab website at NTNU Ålesund. Jekyll builds static HTML for GitHub Pages using Markdown, Liquid and a local stylesheet.

## Preview locally

Use Ruby 3.3 and Bundler. On Windows, install Ruby with the RubyInstaller DevKit.

```sh
bundle config set --local path vendor/bundle
bundle install
bundle exec jekyll serve
```

Open `http://localhost:4000`. To build without serving, run `bundle exec jekyll build --strict_front_matter`.

## Edit content

- English pages are at the root, with Bokmål in `nb/` and Nynorsk in `nn/`. Use the same route in all three languages after the language prefix. The layout uses those matching routes for language links.
- Update the roster in `_data/people.yml` and translated labels in `_data/locales.yml`. Put individual titles and former roles under `roles.en`, `roles.nb` and `roles.nn`. List lab master’s graduates with links to their theses. List eligible bachelor’s theses in Publications. Add a local photo path once permission and credit are recorded.
- Add project details under `projects/` and the equivalent folder in each language. The Projects index uses each page's title, summary and order. Add funding and partner sources to the project's detail page.
- Update `_data/publications.json` with authors, original title and language, year, kind, and a DOI or stable archive URL. The supported kinds are `article`, `book`, `chapter`, `conference`, `preprint`, `doctoral`, `masters` and `bachelors`.
- The Publications page shows one tab per publication kind. `assets/js/tabs.js` adds the tabs. Without JavaScript, the page lists every kind with links to each section.
- Add News & outreach items to `_data/news.yml`, with one entry per story and summaries in all three languages. Link the original publisher's public page. List reposts and other outlets' versions of the same story under `also`. If a source page disappears, link an archived copy and set `archived: true`.
- The separate `publication-updater` repository exports eligible records to `_data/updater_publications.json` and `_data/project_grants.json`. Review them on the local site, record exclusions in the updater, and export again. The curated bibliography and project pages can still be edited here.
- List only current programmes and courses on the Teaching page. A course that is in NTNU's course registry but not taught this year stays. Remove a course once its page says it is no longer taught. Link programmes and courses to their pages on ntnu.edu and ntnu.no.
- The footer contact comes from `contact` in `_config.yml`. Copy the name and email from the person's public NTNU profile.

## Licences

The code is licensed under the MIT License in [LICENSE](LICENSE). The site's text is licensed under CC BY 4.0, as described in [LICENSE-CONTENT.md](LICENSE-CONTENT.md). The footer states the text licence. NTNU's name and marks, bibliographic records and material from linked sources are not covered.

## Editorial style

- Use sentence case for headings and labels. Preserve proper names and their preferred styling, including Smart Water Lab, Google Scholar, GitHub, NTNU and ALL4WASH.
- Use **NTNU Ålesund** in English. Use **NTNU Aalesund** where Norwegian characters cannot be used. In Bokmål and Nynorsk, use **NTNU Ålesund** or **NTNU i Ålesund**. Use spaces between the words.
- Update this README in the same change as any change to the editing or build workflow.

The site uses the [W3C Design System](https://design-system.w3.org/) as a reference for navigation, skip links and page structure. The lab's visual treatment and stylesheet are local to this repository.
