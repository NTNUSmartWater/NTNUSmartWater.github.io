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
- Update the roster in `_data/people.yml` and translated labels in `_data/locales.yml`. Put individual titles and former roles under `roles.en`, `roles.nb` and `roles.nn`. List completed PhDs under `phd_graduates` and lab master’s graduates under `masters_alumni`, with links to their theses and no description of later roles. List eligible bachelor’s theses in Publications. Add a local photo path once permission and credit are recorded.
- Add project details under `projects/` and the equivalent folder in each language. The Projects index shows each project as a card with its title, `period`, `summary` and order (`project_order`). List `funding` and `partners` in the project's front matter, translated on each language's page. They appear as External funding and Partners on the card and the detail page, and only when the project has entries. A funding entry can name a `grant` id from `_data/project_grants.json`, which adds the project number and NVA link. For an award that is not in NVA, give `award` and `award_url` instead, linking the funder's public record of the award. Never list a funder or partner without a project page: write the project page first.
- The menu shows Home first and the other pages in alphabetical order of their label in each language. Paths are in `_data/navigation.yml` and labels under `navigation` in `_data/locales.yml`, so a new page only needs an entry in both.
- Each project page follows one template: the description, then External funding, Partners, Selected publications, Media coverage and Additional resources. A section appears only when it has entries. Give `publications` as URLs of entries in the publication data, `news` as URLs of items in `_data/news.yml`, and `resources` as links (label, url, language) to tools, equipment and other sites. Give `language` only when a reader could not tell it from the label: leave it out for software and documentation that is plainly in English. Write only prose in the page body, and do not repeat a link that one of these sections gives, such as the NVA record behind a grant.
- Update `_data/publications.json` with authors, original title and language, year, kind, and a DOI or stable archive URL. The supported kinds are `article`, `book`, `chapter`, `conference`, `preprint`, `doctoral`, `masters` and `bachelors`.
- The Publications page shows one tab per publication kind. `assets/js/tabs.js` adds the tabs. Without JavaScript, the page lists every kind with links to each section.
- Add News & outreach items to `_data/news.yml`, newest first, with one entry per story or event announcement and summaries in all three languages. The page is one list without sub-headings. Project reports belong on the project's page, not here. Link the original publisher's public page. List reposts and other outlets' versions of the same story under `also`. If a source page disappears, link an archived copy and set `archived: true`.
- The separate `publication-updater` repository exports eligible records to `_data/updater_publications.json` and `_data/project_grants.json`. Review them on the local site, record exclusions in the updater, and export again. A grant appears only under a project page whose `funding` names its id. The curated bibliography and project pages can still be edited here.
- Resources lists facilities, equipment and tools as cards. Add each one under `blurbs` in the page's front matter. Every card uses the same template: a title, linked only to the item's own page (`url`, with that page's `language` unless it is plainly English software); a facts line from `maker` and `maker_url`, `model`, `licence` and `projects` (project permalinks without the language prefix); a short `text`; optional `photos`; and optional `publications` and `resources`, shown as Selected publications and Additional resources in the same form as on a project page. A link appears once per card: do not list the title's URL, a project from `projects` or a link from the page's introduction again. The language of a linked page is shown from `language`, so do not write it in a note. Each card gets an anchor from its title, such as `/resources/digital-tools/#digih2o-platform`. A URL that starts with `/` is a page on this site and gets the language prefix. Pages under `resources/` in each language, such as monitoring systems and digital tools, set `parent: resources` for the back link and menu highlight, and use the same cards. The Resources index sets `sort_blurbs: true`, so its cards appear in alphabetical order of title in each language.
- Photos live in `assets/images/resources/`. Each photo has a full-size copy (`name.jpg`, at most 1600 px on the long side) and a thumbnail (`name-small.jpg`, at most 720 px); a card lists them under `photos` with `file: name` and an `alt` text that says what the photo shows, in the page's language; each photo's `credit` names the photographer and year and is shown under it (a `banner` takes `credit` too), and the same credit is written into each file's Artist and Copyright metadata. A page can show a wide `banner` image (`file`, `alt`) above its text. Make the copies with `python tools/export_photos.py` (needs Pillow): list the photo in its `PHOTOS` table, with an optional crop box, and run it from the repository root. It drops location and camera metadata, and when the camera is listed in `CAMERAS` it writes the photographer and year into the file and prints the `credit` to give in the front matter (the name alone if the photo records no date); a photo from another camera gets no credit unless you give one in the script's `CREDITS` table. The source photos and equipment manuals in `resource_content/` are git-ignored and excluded from the Jekyll build, so they are never published.
- The lab logo in the header is `assets/images/logo.png` (192 px). The favicon (`favicon.ico`, 16–48 px) and `assets/images/apple-touch-icon.png` (180 px) are made from the same image.
- List only current programmes and courses on the Teaching page. A course that is in NTNU's course registry but not taught this year stays. Remove a course once its page says it is no longer taught. Link programmes and courses to their pages on ntnu.edu and ntnu.no.
- The footer contact comes from `contact` in `_config.yml`. Copy the name and email from the person's public NTNU profile.

## Licences

The code is licensed under the MIT License in [LICENSE](LICENSE). The site's text is licensed under CC BY 4.0, as described in [LICENSE-CONTENT.md](LICENSE-CONTENT.md). The footer states the text licence. NTNU's name and marks, bibliographic records and material from linked sources are not covered. The Open Sans font files in `assets/fonts/` are under the SIL Open Font License in [assets/fonts/OFL.txt](assets/fonts/OFL.txt).

## Editorial style

- Use sentence case for headings and labels. Preserve proper names and their preferred styling, including Smart Water Lab, Google Scholar, GitHub, NTNU and ALL4WASH.
- Use **NTNU Ålesund** in English. Use **NTNU Aalesund** where Norwegian characters cannot be used. In Bokmål and Nynorsk, use **NTNU Ålesund** or **NTNU i Ålesund**. Use spaces between the words.
- Update this README in the same change as any change to the editing or build workflow.

The site uses the [W3C Design System](https://design-system.w3.org/) as a reference for navigation, skip links and page structure. The visual treatment follows NTNU's graphic profile: the Open Sans typeface with Arial as fallback, NTNU blue (`#00509e`) with the grey scale, and tints of the blue support colour. All pages use the same content width. The fonts are served from `assets/fonts/` rather than a font service.
