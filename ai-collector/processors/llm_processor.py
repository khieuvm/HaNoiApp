import os
import json
from openai import OpenAI
from dotenv import load_dotenv

load_dotenv()

client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))
MODEL = os.getenv("OPENAI_MODEL", "gpt-4o-mini")


def _ask_json(prompt: str) -> dict | None:
    """Send prompt to OpenAI and parse JSON response."""
    try:
        response = client.chat.completions.create(
            model=MODEL,
            messages=[{"role": "user", "content": prompt}],
            response_format={"type": "json_object"},
            temperature=0.2,
        )
        return json.loads(response.choices[0].message.content)
    except Exception as e:
        print(f"[LLM] OpenAI error: {e}")
        return None


def classify_and_enrich_event(raw: dict) -> dict | None:
    prompt = f"""Bạn là trợ lý xử lý dữ liệu sự kiện Hà Nội.

Raw data:
{json.dumps(raw, ensure_ascii=False, indent=2)}

Trích xuất và trả về JSON:
{{
  "title": "tên sự kiện bằng tiếng Anh",
  "titleVi": "tên sự kiện bằng tiếng Việt",
  "description": "mô tả ngắn (2-3 câu) tiếng Việt",
  "startDate": "ISO 8601 datetime hoặc null",
  "endDate": "ISO 8601 datetime hoặc null",
  "location": "tên địa điểm",
  "address": "địa chỉ đầy đủ tại Hà Nội",
  "price": "Free hoặc giá (ví dụ 50.000đ)",
  "category": "arts|music|food|sports|culture|community|other",
  "imageUrl": "URL ảnh hoặc null",
  "sourceUrl": "URL bài viết gốc"
}}
Chỉ trả JSON, không giải thích."""
    return _ask_json(prompt)


def classify_and_enrich_offer(raw: dict) -> dict | None:
    prompt = f"""Bạn là trợ lý xử lý dữ liệu khuyến mãi tại Hà Nội.

Raw data:
{json.dumps(raw, ensure_ascii=False, indent=2)}

Trích xuất và trả về JSON:
{{
  "title": "tên ưu đãi tiếng Anh",
  "titleVi": "tên ưu đãi tiếng Việt",
  "description": "mô tả ngắn tiếng Việt",
  "discount": "% hoặc số tiền giảm",
  "merchant": "tên thương hiệu/cửa hàng",
  "validFrom": "ISO 8601 hoặc null",
  "validTo": "ISO 8601 hoặc null",
  "promoCode": "mã khuyến mãi hoặc null",
  "imageUrl": "URL ảnh hoặc null",
  "sourceUrl": "URL gốc"
}}
Chỉ trả JSON, không giải thích."""
    return _ask_json(prompt)


def classify_and_enrich_directory(raw: dict) -> dict | None:
    prompt = f"""Bạn là trợ lý xử lý dữ liệu địa điểm tại Hà Nội.

Raw data:
{json.dumps(raw, ensure_ascii=False, indent=2)}

Trích xuất và trả về JSON:
{{
  "name": "tên địa điểm tiếng Anh",
  "nameVi": "tên địa điểm tiếng Việt",
  "description": "mô tả ngắn tiếng Việt",
  "address": "địa chỉ đầy đủ tại Hà Nội",
  "phone": "số điện thoại hoặc null",
  "website": "URL website hoặc null",
  "category": "restaurant|cafe|hotel|hospital|school|shopping|park|museum|other",
  "imageUrl": "URL ảnh hoặc null",
  "sourceUrl": "URL gốc"
}}
Chỉ trả JSON, không giải thích."""
    return _ask_json(prompt)
