from .base_scraper import BaseScraper


class VNExpressOffersScraper(BaseScraper):
    """Scrape tin khuyến mãi/ưu đãi từ VNExpress Đời sống."""

    SOURCE_URL = "https://vnexpress.net/doi-song"
    SOURCE_NAME = "vnexpress"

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

            # Filter for offer/deal related content
            text_lower = title.lower()
            offer_keywords = [
                "giảm giá",
                "khuyến mãi",
                "ưu đãi",
                "sale",
                "deal",
                "miễn phí",
                "voucher",
                "coupon",
                "khai trương",
                "buffet",
                "combo",
                "hà nội",
                "quán",
                "nhà hàng",
                "cà phê",
                "cafe",
                "check-in",
                "ẩm thực",
            ]
            if not any(kw in text_lower for kw in offer_keywords):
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
