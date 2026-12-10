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
- Update the roster in `_data/people.yml` and translated labels in `_data/locales.yml`. Put former members in `former_members` and list their past affiliations under `roles.en`, `roles.nb` and `roles.nn`. A profile can link to a public profile or thesis record. Add a local photo path once permission and credit are recorded.
- Add project details under `projects/` and the equivalent folder in each language. The Projects index uses each page's title, summary and order. Add funding and partner sources to the project's detail page.
- Update `_data/publications.json` with authors, original title and language, year, kind, and a DOI or stable archive URL. The supported kinds are `article`, `book`, `chapter`, `conference`, `preprint`, `doctoral`, `masters` and `bachelors`.
- The separate `publication-updater` repository exports reviewed records to `_data/updater_publications.json` and `_data/project_grants.json`. Jekyll includes those files when present. The curated bibliography and project pages can still be edited here.

## Editorial style

- Use sentence case for headings and labels. Preserve proper names and their preferred styling, including Smart Water Lab, Google Scholar, GitHub, NTNU and ALL4WASH.
- Use **NTNU Ålesund** in English. Use **NTNU Aalesund** where Norwegian characters cannot be used. In Bokmål and Nynorsk, use **NTNU Ålesund** or **NTNU i Ålesund**. Use spaces between the words.
- Update this README in the same change as any change to the editing or build workflow.

The site uses the [W3C Design System](https://design-system.w3.org/) as a reference for navigation, skip links and page structure. The lab's visual treatment and stylesheet are local to this repository.
