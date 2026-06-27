from .base_scraper import BaseScraper


class VietnamPlusScraper(BaseScraper):
    """Scrape sự kiện văn hoá từ VNExpress Văn hoá section."""

    SOURCE_URL = "https://vnexpress.net/giai-tri"
    SOURCE_NAME = "vnexpress-culture"

    def scrape(self) -> list[dict]:
        html = self.fetch_html(self.SOURCE_URL)
        if not html:
            return []

        soup = self.parse(html)
        raw_items = []

        for article in soup.select("article.item-news, article"):
            title_el = article.select_one(".title-news a, h3 a, h2 a")
            if not title_el:
                continue
            title = title_el.get_text(strip=True)
            if not title or len(title) < 10:
                continue

            # Filter: keep articles about Hanoi or cultural events
            text_lower = title.lower()
            keywords = [
                "hà nội",
                "ha noi",
                "hanoi",
                "thủ đô",
                "triển lãm",
                "festival",
                "lễ hội",
                "sự kiện",
                "phố cổ",
                "hoàn kiếm",
                "tây hồ",
                "concert",
                "biểu diễn",
                "nhạc",
            ]
            if not any(kw in text_lower for kw in keywords):
                continue

            link = title_el.get("href", "")
            desc_el = article.select_one("p.description a, p.description, p")
            image_el = article.select_one("img[data-src], img[src]")
            image_url = ""
            if image_el:
                image_url = image_el.get("data-src") or image_el.get("src", "")

            raw_items.append(
                {
                    "title": title,
                    "description": desc_el.get_text(strip=True) if desc_el else "",
                    "url": link,
                    "image_url": image_url,
                    "source": self.SOURCE_NAME,
                }
            )

        return raw_items[:15]
