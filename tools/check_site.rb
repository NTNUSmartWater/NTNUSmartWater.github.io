# Checks the site's sources and a built copy against the editing rules in README.md.
#
# Usage, from the repository root after a build:
#   bundle exec jekyll build
#   bundle exec ruby tools/check_site.rb [--site _site] [--base GIT_REF]
#
# Errors make the script exit with status 1. Warnings are printed and do not fail the check.
# With --base, an English page changed since GIT_REF without its Bokmål and Nynorsk versions
# gives a warning, so a translation is not forgotten. In GitHub Actions, messages are also shown
# as annotations on the files.
require "date"
require "json"
require "nokogiri"
require "optparse"
require "set"
require "uri"
require "yaml"

ROOT = File.expand_path("..", __dir__)
LANGS = %w[en nb nn].freeze
PREFIX = { "en" => "", "nb" => "nb/", "nn" => "nn/" }.freeze
KINDS = %w[article book chapter conference preprint doctoral masters bachelors].freeze
LINK_ORDER = %w[ntnu thesis doctoral_thesis orcid nva scholar].freeze
# A partner with one of these notes is the project owner, which is listed first.
OWNER_NOTES = ["project owner", "prosjektansvarlig", "prosjektansvarleg"].freeze
LANGUAGE_CODE = /\A[a-z]{2,3}\z/
# A lang or hreflang attribute may add a region, as the page's <html lang> does (en-GB).
LANGUAGE_TAG = /\A[a-z]{2,3}(-[A-Z]{2})?\z/

options = { site: File.join(ROOT, "_site"), base: nil }
OptionParser.new do |o|
  o.on("--site DIR", "Built site to check (default: _site)") { |v| options[:site] = File.expand_path(v) }
  o.on("--base REF", "Warn about English pages changed since REF without their translations") { |v| options[:base] = v }
end.parse!

$errors = 0
def report(level, file, message)
  $errors += 1 if level == :error
  puts "#{level == :error ? 'ERROR' : 'warning'}: #{file}: #{message}"
  puts "::#{level == :error ? 'error' : 'warning'} file=#{file}::#{message}" if ENV["GITHUB_ACTIONS"]
end
def error(file, message) = report(:error, file, message)
def warn_about(file, message) = report(:warning, file, message)

def read(path) = File.read(File.join(ROOT, path), encoding: "utf-8").gsub("\r\n", "\n")

def front_matter(path)
  YAML.safe_load(read(path)[/\A---\n(.*?)\n---/m, 1] || "", permitted_classes: [Date]) || {}
end

# Norwegian alphabetical order: Æ, Ø and Å after Z, and a letter with an accent filed under the plain letter.
def collate(text)
  text.to_s.downcase.tr("æøå", "{|}").unicode_normalize(:nfd).gsub(/\p{Mn}/, "")
end

def ordered?(values) = values.each_cons(2).all? { |a, b| (a <=> b) <= 0 }

def date_start(value)
  text = value.to_s
  case text
  when /\A\d{4}\z/ then Date.new(text.to_i, 1, 1)
  when /\A\d{4}-\d{2}\z/ then Date.new(text[0, 4].to_i, text[5, 2].to_i, 1)
  when /\A\d{4}-\d{2}-\d{2}\z/ then Date.iso8601(text)
  end
rescue Date::Error
  nil
end

# --- Data ----------------------------------------------------------------------------------
locales = YAML.safe_load(read("_data/locales.yml"))
news = YAML.safe_load(read("_data/news.yml"), permitted_classes: [Date])
people = YAML.safe_load(read("_data/people.yml"))
curated = JSON.parse(read("_data/publications.json"))
exported = File.exist?(File.join(ROOT, "_data/updater_publications.json")) ? JSON.parse(read("_data/updater_publications.json")) : []
grants = File.exist?(File.join(ROOT, "_data/project_grants.json")) ? JSON.parse(read("_data/project_grants.json")) : []
publication_urls = (curated + exported).map { |p| p["url"] }.to_set
news_dates = news.to_h { |n| [n["url"], (n["date"] || n["year"]).to_s] }
grant_ids = grants.map { |g| g["id"] }.to_set

LANGS.drop(1).each do |lang|
  flatten = ->(h, p = "") { h.flat_map { |k, v| v.is_a?(Hash) ? flatten.(v, "#{p}#{k}.") : ["#{p}#{k}"] } }
  missing = flatten.(locales["en"]) - flatten.(locales[lang])
  extra = flatten.(locales[lang]) - flatten.(locales["en"])
  error("_data/locales.yml", "#{lang} lacks #{missing.join(', ')}") unless missing.empty?
  error("_data/locales.yml", "#{lang} has keys English lacks: #{extra.join(', ')}") unless extra.empty?
end

# News: newest first, a summary in every language, a known language.
dates = news.map { |n| (n["date"] || n["year"]).to_s }
error("_data/news.yml", "items are not newest first") unless ordered?(dates.reverse)
news.each do |item|
  missing = LANGS - (item["summary"] || {}).keys
  error("_data/news.yml", "#{item['title']}: no summary in #{missing.join(', ')}") unless missing.empty?
  error("_data/news.yml", "#{item['title']}: language #{item['language'].inspect} is not en, nb or nn") unless LANGS.include?(item["language"])
  also = (item["also"] || []).map { |a| a["date"].to_s }
  error("_data/news.yml", "#{item['title']}: `also` is not in date order") unless ordered?(also)
end

# Publications: valid kind, date, year and language, and no future dates.
{ "_data/publications.json" => curated, "_data/updater_publications.json" => exported }.each do |file, rows|
  rows.each do |row|
    label = row["url"]
    error(file, "#{label}: unknown kind #{row['kind'].inspect}") unless KINDS.include?(row["kind"])
    error(file, "#{label}: URL must use https") unless row["url"].to_s.start_with?("https://")
    start = date_start(row["date"])
    if row["date"] && !start
      error(file, "#{label}: date #{row['date'].inspect} is not YYYY, YYYY-MM or YYYY-MM-DD")
    elsif start && start > Date.today
      error(file, "#{label}: date #{row['date']} is in the future")
    end
    error(file, "#{label}: year #{row['year']} does not match date #{row['date']}") if row["date"] && row["year"].to_s != row["date"].to_s[0, 4]
    if row["language"].to_s.empty?
      warn_about(file, "#{label}: no language, so its title is read as the page's language")
    elsif row["language"] !~ LANGUAGE_CODE
      error(file, "#{label}: language #{row['language'].inspect} is not a language code")
    end
  end
end
(curated + exported).group_by { |p| p["url"] }.each do |url, rows|
  warn_about("_data/publications.json", "#{url} appears #{rows.size} times") if rows.size > 1
end

# People: groups in order of family name, known link types in the documented order.
people["groups"].each do |group|
  members = people["members"].select { |m| m["group"] == group }
  keys = members.map { |m| collate(m["family_name"] || m["name"].split.last) }
  error("_data/people.yml", "#{group} is not in alphabetical order of family name") unless ordered?(keys)
end
people["members"].each do |m|
  error("_data/people.yml", "#{m['name']}: unknown group #{m['group']}") unless people["groups"].include?(m["group"])
  links = (m["links"] || {}).keys
  unknown = links - locales["en"]["links"].keys
  error("_data/people.yml", "#{m['name']}: unknown link types #{unknown.join(', ')}") unless unknown.empty?
  ranks = (links & LINK_ORDER).map { |k| LINK_ORDER.index(k) }
  error("_data/people.yml", "#{m['name']}: links are not in the order NTNU profile or thesis, ORCID, NVA, Google Scholar") unless ordered?(ranks)
  missing = m["roles"] ? LANGS - m["roles"].keys : []
  error("_data/people.yml", "#{m['name']}: no role in #{missing.join(', ')}") unless missing.empty?
end

# --- Pages ---------------------------------------------------------------------------------
english = Dir.chdir(ROOT) { Dir.glob("{*.md,projects/*.md,resources/*.md}") } - %w[README.md LICENSE-CONTENT.md]
translated = Dir.chdir(ROOT) { Dir.glob("{nb,nn}/**/*.md") }
translated.each do |path|
  error(path, "has no English page at #{path.sub(%r{\A(nb|nn)/}, '')}") unless english.include?(path.sub(%r{\A(nb|nn)/}, ""))
end

# A link to an NTNU page may go to the same page in each language's version of ntnu.edu or ntnu.no.
def neutral_url(url)
  host = (URI.parse(url.to_s).host rescue nil)
  %w[www.ntnu.edu www.ntnu.no].include?(host) ? "ntnu" : url
end

def neutral(fm)
  {
    "project_order" => fm["project_order"], "period" => fm["period"], "parent" => fm["parent"],
    "sort_blurbs" => fm["sort_blurbs"], "banner" => fm["banner"]&.slice("file", "width", "height", "credit"),
    "news" => fm["news"], "publications" => fm["publications"],
    "funding" => (fm["funding"] || []).map { |f| f.slice("grant", "award", "award_url", "url") }.sort_by(&:to_s),
    "partners" => (fm["partners"] || []).map { |p| p["url"] }.sort_by(&:to_s),
    "resources" => (fm["resources"] || []).map { |r| [neutral_url(r["url"]), r["language"]] }.sort_by(&:to_s),
    "blurbs" => (fm["blurbs"] || []).map do |b|
      b.slice("url", "language", "licence", "projects", "maker", "maker_url", "publications").merge(
        "photos" => (b["photos"] || []).map { |p| p.slice("file", "credit") },
        "resources" => (b["resources"] || []).map { |r| [neutral_url(r["url"]), r["language"]] })
    end
  }
end

pages = {}
english.each do |path|
  base = front_matter(path)
  LANGS.each do |lang|
    file = "#{PREFIX[lang]}#{path}"
    unless File.exist?(File.join(ROOT, file))
      error(file, "missing: every page needs an English, Bokmål and Nynorsk version")
      next
    end
    fm = lang == "en" ? base : front_matter(file)
    pages[file] = fm
    error(file, "lang is #{fm['lang'].inspect}, expected #{lang}") unless (fm["lang"] || "en") == lang
    expected = lang == "en" ? base["permalink"] : "/#{lang}#{base['permalink']}"
    error(file, "permalink #{fm['permalink']} should be #{expected}") unless fm["permalink"] == expected
    next if lang == "en"
    neutral(base).each do |key, value|
      error(file, "#{key} differs from the English page: keep URLs, IDs, photos and order the same in every language") unless neutral(fm)[key] == value
    end
  end
end

# Rules for project pages and Resources cards.
projects = pages.select { |_, fm| fm["project_order"] }
LANGS.each do |lang|
  mine = projects.select { |_, fm| (fm["lang"] || "en") == lang }
  orders = mine.map { |_, fm| fm["project_order"] }
  error("#{PREFIX[lang]}projects/", "project_order values repeat") if orders.uniq.size != orders.size
  by_order = mine.sort_by { |_, fm| fm["project_order"] }.map { |_, fm| fm["period"].to_s[/\d{4}/].to_i }
  error("#{PREFIX[lang]}projects/", "project_order does not follow the newest start year in period") unless ordered?(by_order.reverse)
end
projects.each do |file, fm|
  %w[funding partners].each do |list|
    entries = fm[list] || []
    names = entries.map { |e| e["funder"] || e["name"] }
    names = names.drop(1) if list == "partners" && OWNER_NOTES.include?(entries.first&.dig("note").to_s)
    error(file, "#{list} are not in alphabetical order (project owner first)") unless ordered?(names.map { |n| collate(n) })
  end
  labels = (fm["resources"] || []).map { |r| collate(r["label"]) }
  error(file, "resources are not in alphabetical order of label") unless ordered?(labels)
  story_dates = (fm["news"] || []).map { |url| news_dates[url] }
  error(file, "news is not newest first") unless story_dates.compact.size < 2 || ordered?(story_dates.compact.reverse)
end
pages.each do |file, fm|
  (fm["publications"] || []).each { |url| error(file, "publication not in the publication data: #{url}") unless publication_urls.include?(url) }
  (fm["news"] || []).each { |url| error(file, "news item not in _data/news.yml: #{url}") unless news_dates.key?(url) }
  (fm["funding"] || []).each { |f| error(file, "grant not in _data/project_grants.json: #{f['grant']}") if f["grant"] && !grant_ids.include?(f["grant"]) }
  (fm["blurbs"] || []).each do |card|
    (card["publications"] || []).each { |url| error(file, "#{card['title']}: publication not in the publication data: #{url}") unless publication_urls.include?(url) }
    (card["projects"] || []).each do |project|
      error(file, "#{card['title']}: no project page #{project}") unless projects.values.any? { |p| p["permalink"] == project }
    end
    (card["photos"] || []).each do |photo|
      %w[.jpg -small.jpg].each do |suffix|
        name = "assets/images/resources/#{photo['file']}#{suffix}"
        error(file, "#{card['title']}: photo file #{name} is missing") unless File.exist?(File.join(ROOT, name))
      end
      error(file, "#{card['title']}: photo #{photo['file']} has no alt text") if photo["alt"].to_s.strip.empty?
    end
  end
  if (banner = fm["banner"])
    image = File.join(ROOT, "assets/images/resources/#{banner['file']}.jpg")
    if !File.exist?(image)
      error(file, "banner file #{banner['file']}.jpg is missing")
    else
      bytes = File.binread(image)
      offset = 2
      size = nil
      while offset < bytes.size - 9
        marker, length = bytes.getbyte(offset + 1), bytes[offset + 2, 2].unpack1("n")
        if [0xC0, 0xC1, 0xC2].include?(marker)
          size = bytes[offset + 5, 4].unpack("nn").reverse
          break
        end
        offset += 2 + length
      end
      error(file, "banner width and height should be #{size.join(' and ')}") if size && size != [banner["width"], banner["height"]]
    end
  end
end

# Teaching: courses in order of course code within each list.
LANGS.each do |lang|
  file = "#{PREFIX[lang]}teaching.md"
  read(file).split(/^## /).each do |section|
    codes = section.scan(/^- \[([A-Z]{2,}\d{3,})/).flatten
    error(file, "courses are not in order of course code") unless ordered?(codes)
  end
end

# --- Built site ----------------------------------------------------------------------------
site = options[:site]
if Dir.exist?(site)
  documents = Dir.glob(File.join(site, "**", "*.html")).to_h { |f| [f, Nokogiri::HTML5(File.read(f, encoding: "utf-8"))] }
  ids = documents.transform_values { |doc| doc.css("[id]").map { |n| n["id"] }.to_set }
  documents.each do |path, doc|
    rel = path.delete_prefix("#{site}/").delete_prefix("#{site}\\")
    doc.css("a[href], link[href], img[src], script[src]").each do |node|
      ref = node["href"] || node["src"]
      error(rel, "javascript: link") if ref.start_with?("javascript:")
      warn_about(rel, "insecure link #{ref}") if ref.start_with?("http://")
      next if ref =~ %r{\A[a-z]+:}i || ref.start_with?("//")
      uri = URI.parse(ref) rescue (error(rel, "malformed link #{ref}"); next)
      target = uri.path.to_s.empty? ? path : File.join(site, URI.decode_www_form_component(uri.path))
      target = File.join(target, "index.html") if File.directory?(target)
      unless File.exist?(target)
        error(rel, "broken link #{ref}")
        next
      end
      if uri.fragment && ids.key?(target) && !ids[target].include?(uri.fragment)
        error(rel, "link to a missing anchor #{ref}")
      end
    end
    doc.css("[lang], [hreflang]").each do |node|
      %w[lang hreflang].each do |attribute|
        value = node[attribute]
        next if value.nil? || (attribute == "hreflang" && value == "x-default")
        error(rel, "#{attribute}=#{value.inspect} is not a language tag") unless value.match?(LANGUAGE_TAG)
      end
    end
    doc.css("img").each { |img| error(rel, "image without alt: #{img['src']}") unless img.key?("alt") }
  end
else
  warn_about(site, "no built site to check: run bundle exec jekyll build first")
end

# --- Translations --------------------------------------------------------------------------
if options[:base]
  changed = `git -C "#{ROOT}" diff --name-only #{options[:base]} HEAD`.split("\n")
  if $?.success?
    changed.select { |f| english.include?(f) }.each do |file|
      stale = %w[nb nn].reject { |lang| changed.include?("#{lang}/#{file}") }
      warn_about(file, "changed without #{stale.map { |l| "#{l}/#{file}" }.join(' and ')}: update the translations too") unless stale.empty?
    end
  else
    warn_about(".", "could not compare with #{options[:base]}")
  end
end

puts $errors.zero? ? "Site check passed." : "Site check failed with #{$errors} error(s)."
exit($errors.zero? ? 0 : 1)
