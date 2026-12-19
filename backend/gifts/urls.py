from django.urls import path

from . import views

urlpatterns = [
    path("health/", views.health),
    path("gifts/", views.create_gift),
    path("gifts/<str:slug>/", views.gift_detail),
]
