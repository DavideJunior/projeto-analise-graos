from django.urls import path
from .views import HelloProtectedView, AnalyzeGrainsView, RegisterView

urlpatterns = [
    path('hello/', HelloProtectedView.as_view(), name='hello_protected'),
    path('register/', RegisterView.as_view(), name='register'),
    path('analisar-graos/', AnalyzeGrainsView.as_view(), name='analisar_graos'),
]
