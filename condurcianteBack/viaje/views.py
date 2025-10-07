from django.shortcuts import render
from rest_framework import viewsets
from .models import ViajeModel
from .serializers import ViajeSerializer

# Create your views here.
class ViajeViewSet(viewsets.ModelViewSet):
    queryset = ViajeModel.objects.all()
    serializer_class = ViajeSerializer

