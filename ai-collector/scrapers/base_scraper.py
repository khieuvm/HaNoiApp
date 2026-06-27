from abc import ABC, abstractmethod
from typing import Optional
import httpx
from bs4 import BeautifulSoup


class BaseScraper(ABC):
    def __init__(self):
        self.headers = {
            "User-Agent": (
                "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
                "AppleWebKit/537.36 (KHTML, like Gecko) "
                "Chrome/124.0.0.0 Safari/537.36"
            )
        }

    def fetch_html(self, url: str, timeout: int = 15) -> Optional[str]:
        try:
            response = httpx.get(
                url,
                headers={
                    **self.headers,
                    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
                },
                timeout=timeout,
                follow_redirects=True,
            )
            response.raise_for_status()
            return response.text
        except Exception as e:
            print(f"[BaseScraper] Error fetching {url}: {e}")
            return None

    def parse(self, html: str) -> BeautifulSoup:
        return BeautifulSoup(html, "html.parser")

    @abstractmethod
    def scrape(self) -> list[dict]:
        pass
