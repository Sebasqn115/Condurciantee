from django.shortcuts import render
from rest_framework import viewsets
from .models import ConductorM
from .serializers import ConductorSerializer


################################################
##  ConductorViewSet
##Se creo la ConductorViewSet (get,post,put,delete
## de los conductores)
##Se están manejando todas las operaciones CRUD.
################################################

class ConductorViewSet(viewsets.ModelViewSet):
    queryset = ConductorM.objects.all()
    serializer_class = ConductorSerializer