from django.shortcuts import render
from rest_framework import viewsets
from .models import Conductor
from .serializers import ConductorSerializer

# Create your views here.
class ConductorViewSet(viewsets.ModelViewSet):
    queryset = Conductor.objects.all()
    serializer_class = ConductorSerializer