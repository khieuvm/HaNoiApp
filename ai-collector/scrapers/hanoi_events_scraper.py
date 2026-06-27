from .base_scraper import BaseScraper


class HanoiEventsScraper(BaseScraper):
    """Scrape sự kiện từ Hanoitimes.vn (English Hanoi news)."""

    SOURCE_URL = "https://hanoitimes.vn/"
    SOURCE_NAME = "hanoitimes"

    def scrape(self) -> list[dict]:
        html = self.fetch_html(self.SOURCE_URL)
        if not html:
            return []

        soup = self.parse(html)
        raw_items = []
        seen_hrefs = set()

        for article in soup.select("article"):
            # Find the first meaningful link with text
            for a_tag in article.select("a[href]"):
                title = a_tag.get_text(strip=True)
                href = a_tag.get("href", "")
                if not title or len(title) < 15 or href in seen_hrefs:
                    continue

                seen_hrefs.add(href)
                if not href.startswith("http"):
                    href = f"https://hanoitimes.vn{href}"

                image_el = article.select_one("img[src], img[data-src]")
                image_url = ""
                if image_el:
                    image_url = image_el.get("data-src") or image_el.get("src", "")
                    if image_url and not image_url.startswith("http"):
                        image_url = f"https://hanoitimes.vn{image_url}"

                desc_el = article.select_one("p, .desc, .summary")

                raw_items.append(
                    {
                        "title": title,
                        "description": desc_el.get_text(strip=True) if desc_el else "",
                        "url": href,
                        "image_url": image_url,
                        "source": self.SOURCE_NAME,
                    }
                )
                break  # one item per article

        return raw_items[:20]
