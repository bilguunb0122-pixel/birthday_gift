import secrets
import string

from django.db import models


def make_slug():
    alphabet = string.ascii_lowercase + string.digits
    return "".join(secrets.choice(alphabet) for _ in range(7))


class Gift(models.Model):
    slug = models.CharField(max_length=16, unique=True, default=make_slug, editable=False)
    recipient_name = models.CharField(max_length=60)
    sender_name = models.CharField(max_length=60)
    age = models.PositiveSmallIntegerField(null=True, blank=True)
    letter = models.TextField(blank=True)
    # list of short strings shown when balloons are popped
    reasons = models.JSONField(default=list, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.recipient_name} ({self.slug})"


class GiftPhoto(models.Model):
    gift = models.ForeignKey(Gift, related_name="photos", on_delete=models.CASCADE)
    image = models.ImageField(upload_to="gifts/%Y/%m/")
    order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["order", "id"]
