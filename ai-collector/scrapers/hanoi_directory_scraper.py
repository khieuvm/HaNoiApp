from .base_scraper import BaseScraper


class HanoiDirectoryScraper(BaseScraper):
    """Scrape địa điểm Hà Nội từ VNExpress Du lịch."""

    SOURCES = [
        {
            "url": "https://vnexpress.net/du-lich/dia-diem-an-uong",
            "name": "vnexpress-food",
        },
        {
            "url": "https://vnexpress.net/du-lich/diem-den",
            "name": "vnexpress-travel",
        },
    ]

    def scrape(self) -> list[dict]:
        all_items = []
        for source in self.SOURCES:
            items = self._scrape_source(source["url"], source["name"])
            all_items.extend(items)
        return all_items[:20]

    def _scrape_source(self, url: str, source_name: str) -> list[dict]:
        html = self.fetch_html(url)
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

            # Filter: only keep articles related to Hanoi places
            text_lower = title.lower()
            keywords = [
                "hà nội",
                "ha noi",
                "hanoi",
                "thủ đô",
                "phố cổ",
                "hoàn kiếm",
                "tây hồ",
                "ba đình",
                "long biên",
                "quán",
                "nhà hàng",
                "cà phê",
                "cafe",
                "khách sạn",
                "chùa",
                "đền",
                "bảo tàng",
                "công viên",
                "hồ",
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
                    "name": title,
                    "description": desc_el.get_text(strip=True) if desc_el else "",
                    "url": link,
                    "image_url": image_url,
                    "source": source_name,
                }
            )

        return raw_items
