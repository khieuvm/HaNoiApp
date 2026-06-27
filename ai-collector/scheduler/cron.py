import os
import httpx
import schedule
import time
from datetime import datetime
from dotenv import load_dotenv

load_dotenv()

BACKEND_URL = os.getenv("BACKEND_URL", "http://localhost:3001/api/v1")
ADMIN_EMAIL = os.getenv("BACKEND_ADMIN_EMAIL", "")
ADMIN_PASSWORD = os.getenv("BACKEND_ADMIN_PASSWORD", "")
INTERVAL_HOURS = int(os.getenv("SCRAPE_INTERVAL_HOURS", "24"))

_token: str | None = None


def _log(msg: str):
    ts = datetime.now().strftime("%H:%M:%S")
    print(f"[{ts}] {msg}")


def _get_token() -> str | None:
    global _token
    try:
        res = httpx.post(
            f"{BACKEND_URL}/auth/login",
            json={"email": ADMIN_EMAIL, "password": ADMIN_PASSWORD},
            timeout=10,
        )
        res.raise_for_status()
        _token = res.json()["accessToken"]
        return _token
    except Exception as e:
        _log(f"Auth failed: {e}")
        return None


def _get_existing_source_urls(endpoint: str) -> set[str]:
    """Fetch existing sourceUrls to avoid duplicates."""
    token = _token or _get_token()
    if not token:
        return set()
    try:
        res = httpx.get(
            f"{BACKEND_URL}/{endpoint}",
            params={"limit": 200},
            headers={"Authorization": f"Bearer {token}"},
            timeout=15,
        )
        res.raise_for_status()
        data = res.json().get("data", [])
        return {item.get("sourceUrl") for item in data if item.get("sourceUrl")}
    except Exception:
        return set()


def post_to_backend(endpoint: str, data: dict) -> bool:
    token = _token or _get_token()
    if not token:
        return False
    try:
        res = httpx.post(
            f"{BACKEND_URL}/{endpoint}",
            json={**data, "source": "ai-collector"},
            headers={"Authorization": f"Bearer {token}"},
            timeout=15,
        )
        res.raise_for_status()
        return True
    except httpx.HTTPStatusError as e:
        _log(
            f"POST {endpoint} failed ({e.response.status_code}): {e.response.text[:200]}"
        )
        return False
    except Exception as e:
        _log(f"POST {endpoint} error: {e}")
        return False


def _collect_events():
    from scrapers import HanoiEventsScraper, VietnamPlusScraper
    from processors import classify_and_enrich_event

    _log("Collecting events...")
    existing = _get_existing_source_urls("events")

    all_raw = []
    for ScraperClass in [HanoiEventsScraper, VietnamPlusScraper]:
        scraper = ScraperClass()
        try:
            items = scraper.scrape()
            _log(f"  {ScraperClass.__name__}: {len(items)} raw items")
            all_raw.extend(items)
        except Exception as e:
            _log(f"  {ScraperClass.__name__} error: {e}")

    success = 0
    skipped = 0
    for raw in all_raw:
        url = raw.get("url", "")
        if url and url in existing:
            skipped += 1
            continue
        enriched = classify_and_enrich_event(raw)
        if enriched and enriched.get("title"):
            if post_to_backend("events", enriched):
                success += 1
                if enriched.get("sourceUrl"):
                    existing.add(enriched["sourceUrl"])

    _log(f"  Events: {success} created, {skipped} duplicates skipped")


def _collect_offers():
    from scrapers import VNExpressOffersScraper
    from processors import classify_and_enrich_offer

    _log("Collecting offers...")
    existing = _get_existing_source_urls("offers")

    scraper = VNExpressOffersScraper()
    try:
        all_raw = scraper.scrape()
        _log(f"  VNExpressOffersScraper: {len(all_raw)} raw items")
    except Exception as e:
        _log(f"  VNExpressOffersScraper error: {e}")
        return

    success = 0
    skipped = 0
    for raw in all_raw:
        url = raw.get("url", "")
        if url and url in existing:
            skipped += 1
            continue
        enriched = classify_and_enrich_offer(raw)
        if enriched and enriched.get("title"):
            if post_to_backend("offers", enriched):
                success += 1
                if enriched.get("sourceUrl"):
                    existing.add(enriched["sourceUrl"])

    _log(f"  Offers: {success} created, {skipped} duplicates skipped")


def _collect_directory():
    from scrapers import HanoiDirectoryScraper
    from processors import classify_and_enrich_directory

    _log("Collecting directory items...")
    existing = _get_existing_source_urls("directory")

    scraper = HanoiDirectoryScraper()
    try:
        all_raw = scraper.scrape()
        _log(f"  HanoiDirectoryScraper: {len(all_raw)} raw items")
    except Exception as e:
        _log(f"  HanoiDirectoryScraper error: {e}")
        return

    success = 0
    skipped = 0
    for raw in all_raw:
        url = raw.get("url", "")
        if url and url in existing:
            skipped += 1
            continue
        enriched = classify_and_enrich_directory(raw)
        if enriched and enriched.get("name"):
            if post_to_backend("directory", enriched):
                success += 1
                if enriched.get("sourceUrl"):
                    existing.add(enriched["sourceUrl"])

    _log(f"  Directory: {success} created, {skipped} duplicates skipped")


def run_collection_job():
    _log("=" * 50)
    _log("Starting AI data collection job")
    _log("=" * 50)

    if not _get_token():
        _log("Cannot authenticate — aborting.")
        return

    _collect_events()
    _collect_offers()
    _collect_directory()

    _log("Collection job complete.")
    _log("=" * 50)


def start():
    _log(f"AI Collector starting — runs every {INTERVAL_HOURS}h")
    run_collection_job()
    schedule.every(INTERVAL_HOURS).hours.do(run_collection_job)
    while True:
        schedule.run_pending()
        time.sleep(60)
