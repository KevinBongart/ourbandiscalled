module ApplicationHelper
  # Source URLs are built from pages this app scrapes, so only web addresses become
  # links. A `javascript:` URL, for one, would run in the visitor's browser.
  def link_to_source(text, url)
    link_to_if url.match?(%r{\Ahttps?://}i), text, url
  end
end
