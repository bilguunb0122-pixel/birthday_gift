from django.contrib import admin

from .models import Gift, GiftPhoto


class PhotoInline(admin.TabularInline):
    model = GiftPhoto
    extra = 1


@admin.register(Gift)
class GiftAdmin(admin.ModelAdmin):
    list_display = ("recipient_name", "sender_name", "slug", "created_at")
    readonly_fields = ("slug",)
    inlines = [PhotoInline]
