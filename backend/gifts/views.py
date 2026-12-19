import json

from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods

from .models import Gift, GiftPhoto

MAX_PHOTOS = 8
MAX_REASONS = 8


def serialize(gift, request):
    return {
        "slug": gift.slug,
        "recipient_name": gift.recipient_name,
        "sender_name": gift.sender_name,
        "age": gift.age,
        "letter": gift.letter,
        "reasons": gift.reasons,
        "photos": [request.build_absolute_uri(p.image.url) for p in gift.photos.all()],
    }


def health(request):
    return JsonResponse({"ok": True})


@csrf_exempt
@require_http_methods(["POST"])
def create_gift(request):
    """multipart/form-data: recipient_name, sender_name, age?, letter?, reasons_json (JSON list) or reasons (repeated), photos (files)"""
    recipient = request.POST.get("recipient_name", "").strip()
    sender = request.POST.get("sender_name", "").strip()
    if not recipient or not sender:
        return JsonResponse({"error": "recipient_name and sender_name are required"}, status=400)

    age_raw = request.POST.get("age", "").strip()
    age = int(age_raw) if age_raw.isdigit() and 0 < int(age_raw) < 150 else None

    raw_reasons = request.POST.getlist("reasons")
    if request.POST.get("reasons_json"):
        try:
            parsed = json.loads(request.POST["reasons_json"])
            raw_reasons = [str(x) for x in parsed] if isinstance(parsed, list) else []
        except ValueError:
            raw_reasons = []
    reasons = [r.strip()[:140] for r in raw_reasons if r.strip()][:MAX_REASONS]

    gift = Gift.objects.create(
        recipient_name=recipient[:60],
        sender_name=sender[:60],
        age=age,
        letter=request.POST.get("letter", "").strip()[:2000],
        reasons=reasons,
    )
    for i, f in enumerate(request.FILES.getlist("photos")[:MAX_PHOTOS]):
        if f.content_type and f.content_type.startswith("image/") and f.size <= 8 * 1024 * 1024:
            GiftPhoto.objects.create(gift=gift, image=f, order=i)

    return JsonResponse(serialize(gift, request), status=201)


@require_http_methods(["GET"])
def gift_detail(request, slug):
    try:
        gift = Gift.objects.prefetch_related("photos").get(slug=slug.lower())
    except Gift.DoesNotExist:
        return JsonResponse({"error": "Gift not found"}, status=404)
    return JsonResponse(serialize(gift, request))
